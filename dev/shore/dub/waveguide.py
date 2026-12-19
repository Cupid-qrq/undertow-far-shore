"""Render short display envelopes from the actual delivery Ogg files."""
from __future__ import annotations
from lines import ROOT, WAVES, production
from pathlib import Path
import json
import soundfile as sf
import numpy as np

FRAGMENTS=['h02','b01','o06','o07','w02','d06','r01','o08','o10','s07','h05','w19']
TARGET=ROOT/'game/shore/audio/preview.gd'


def build():
    lines=['extends RefCounted','','# Generated from the mastered dialogue by dev/shore/dub/waveguide.py.',
           'const CUES='+json.dumps(FRAGMENTS,separators=(',',':')),'const LEVELS={']
    script=production()
    timings={}
    gaps={}
    for key,line in script.items():
        x,sr=sf.read(WAVES/f'vo_{key}.ogg',always_2d=True)
        timings[key]=round(len(x)/sr,5)
        gaps[key]={'close':.263,'talk':.185,'action':.129}[line.group]
        groups=np.array_split(x.mean(axis=1),92)
        r=np.array([np.sqrt(np.mean(q*q))for q in groups])
        v=np.rint((r/max(r.max(),1.e-6))**.73*100).astype(int).tolist()
        lines.append('    "'+key+'":'+json.dumps(v,separators=(',',':'))+',')
    lines.append('}')
    for label,data in [('SECONDS',timings),('BEATS',gaps)]:
        lines.append('const '+label+'={')
        for k,t in data.items():lines.append(f'    "{k}":{t},')
        lines.append('}')
    lines.append('')
    TARGET.write_text('\n'.join(lines),encoding='utf8')
    print(len(timings),'speech envelopes',TARGET)


if __name__=='__main__':build()
