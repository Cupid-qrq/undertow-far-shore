"""Offline speech checks. A mismatch marks a line to listen to, not a verdict on acting."""
from __future__ import annotations
import argparse, collections, hashlib, json, math, os, re, time
from pathlib import Path
from lines import ROOT,HERE,QA,BANK,WAVES,production,existing

import numpy as np
import soundfile as sf
import sherpa_onnx as onnx
from scipy import signal
from scipy.ndimage import maximum_filter1d
from pypinyin import lazy_pinyin
from rapidfuzz.distance import Levenshtein
import pyloudnorm as pyln

MODELS=ROOT/'.tools/voice-quality'
ASR=MODELS/'model.int8.onnx'
VECTOR=MODELS/'campplus.onnx'
SR=16000
meter=pyln.Meter(SR)
phonemes={}
sos=signal.butter(3,[74,1080],fs=SR,btype='bandpass',output='sos')


def chinese(text):
    return ''.join(re.findall(r'[\u3400-\u9fff0-9a-z]',text.lower()))


def reading(text):
    letters=chinese(text)
    if letters not in phonemes:phonemes[letters]=lazy_pinyin(letters,errors='default')
    return phonemes[letters]


def deviation(target,heard):
    expected=chinese(target)
    actual=chinese(heard)
    a=reading(expected)
    b=reading(actual)
    chars=len(expected)
    units=max(1,len(a))
    mismatches=Levenshtein.distance(a,b)
    return {'chars':chars,'different':Levenshtein.distance(expected,actual),
            'units':units,'syllables':mismatches,'per':round(mismatches/units,4)}


def measure_hz(x):
    # Normalised autocorrelation with overlap compensation. Restrict the
    # analysis to voiced 46-ms windows. This is a pitch estimate, not a score.
    if len(x)<1050:return []
    y=signal.sosfilt(sos,x)
    section=np.lib.stride_tricks.sliding_window_view(y,736)[::176].copy()
    section-=section.mean(axis=1,keepdims=True)
    energy=np.sqrt(np.mean(section**2,axis=1))
    section=section[energy>max(np.max(energy)*.055,.001)]
    if not len(section):return []
    hann=np.hanning(736)
    f=np.fft.rfft(section*hann,n=1536,axis=1)
    c=np.fft.irfft((f*f.conj()).real,n=1536,axis=1)[:,:233]
    win=np.correlate(hann,hann,'full')[735:968]
    c=c/np.maximum(win,1.e-7)
    c=c/np.maximum(c[:,0:1],1.e-8)
    peaks=(c[:,1:-1]>c[:,:-2])&(c[:,1:-1]>c[:,2:])
    lags=np.arange(1,232)
    allowed=peaks&(lags>=32)&(lags<=223)&(c[:,1:-1]>.61)
    weight=c[:,1:-1]*allowed*(1-lags*.00041)
    pitch=SR/lags[np.argmax(weight,axis=1)]
    return pitch[weight.max(axis=1)>.58].tolist()


def level(x):
    peak=np.max(np.abs(x),initial=0.)
    freq=np.array(measure_hz(x))
    lo,med,hi=np.percentile(freq,[10,50,90]) if len(freq)>=4 else [0,0,0]
    cents=12*math.log2(hi/lo) if lo else 0
    valid=np.flatnonzero(np.abs(x)>max(peak*.007,.0008))
    if valid.size:
        head=int(valid[0]);tail=len(x)-int(valid[-1])-1
    else:head=tail=len(x)
    ap=np.pad(x,(0,max(0,SR//2-len(x))))
    loudness=float(meter.integrated_loudness(ap))
    if not np.isfinite(loudness):loudness=-100.
    return dict(seconds=round(len(x)/SR,4),peak=round(float(peak),4),loudness=round(loudness,2),
                lead=round(head/SR,3),tail=round(tail/SR,3),
                hertz=round(float(med),1),span=round(cents,2),voiced=len(freq))


class Judge:
    def __init__(self,n=3):
        self.engine=onnx.OfflineRecognizer.from_sense_voice(
                model=str(ASR),tokens=str(MODELS/'tokens.txt'),num_threads=n,language='zh',
                use_itn=False,provider='cpu')
        cfg=onnx.SpeakerEmbeddingExtractorConfig(model=str(VECTOR),num_threads=min(n,2),debug=False,provider='cpu')
        self.hasher=onnx.SpeakerEmbeddingExtractor(cfg)

    def listen(self,x):
        data=np.ascontiguousarray(x,dtype='float32')
        s=self.engine.create_stream()
        s.accept_waveform(SR,data)
        self.engine.decode_stream(s)
        speech=s.result
        rep=self.hasher.create_stream()
        rep.accept_waveform(SR,np.pad(data,(0,max(0,SR-len(data)))))
        rep.input_finished()
        fp=np.asarray(self.hasher.compute(rep),dtype='f4')
        fp/=max(np.linalg.norm(fp),1.e-7)
        return speech.text, [round(x,2) for x in speech.timestamps], fp

    def check(self,path,text):
        y,hz=sf.read(path,dtype='float32',always_2d=True)
        x=y.mean(axis=1)
        if not len(x) or not np.isfinite(x).all():raise ValueError('Empty/nonfinite audio '+str(path))
        if hz!=SR:
            gcd=math.gcd(hz,SR)
            x=signal.resample_poly(x,SR//gcd,hz//gcd)
        heard,times,fp=self.listen(x)
        stats=level(x)
        stats.update(deviation(text,heard))
        stats.update(heard=heard,cues=times,raw_peak=round(np.abs(y).max().item(),5),
                     channels=y.shape[1],sample_rate=hz,sha=hashlib.sha256(path.read_bytes()).hexdigest())
        stats['cps']=round(stats['chars']/max(stats['seconds']-stats['lead']-stats['tail'],.01),3)
        return stats,fp


def aggregate(rows):
    n=len(rows)
    total=lambda name:sum(r[name] for r in rows)
    mid=lambda name:round(float(np.median([r[name] for r in rows])),2)
    return dict(clips=n,seconds=round(total('seconds'),2),characters=total('chars'),
            text_edits=total('different'),syllable_edits=total('syllables'),syllables=total('units'),
            phonetic_distance=round(total('syllables')/max(1,total('units')),5),
            exact_readings=sum(r['per']==0 for r in rows),median_semitone_span=mid('span'),
            median_lufs=mid('loudness'),max_peak=round(max(r['raw_peak'] for r in rows),5),
            median_syllables_s=mid('cps'))


def report(rows):
    result=aggregate(list(rows.values()))
    cast=sorted({r['role'] for r in rows.values()})
    result['cast']={s:aggregate([row for row in rows.values() if row['role']==s]) for s in cast}
    return result


def dump(path,obj):
    path.parent.mkdir(exist_ok=True,parents=True)
    tmp=path.with_suffix('.tmp')
    tmp.write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    tmp.replace(path)


def read(path):
    return json.loads(path.read_text(encoding='utf8'))


def catalogue(root,files,force=False):
    judge=Judge()
    root.mkdir(exist_ok=True,parents=True)
    index=root/'index.json'
    cache=root/'analysis'
    cache.mkdir(exist_ok=True,parents=True)
    records={}
    vectors={}
    tic=time.perf_counter()
    for name,key,role,text,path in files:
        note=cache/(name+'.json')
        vec=cache/(name+'.npy')
        if note.exists() and vec.exists() and not force:
            j=read(note)
            if j['text']==text and j['role']==role and j['sha']==hashlib.sha256(path.read_bytes()).hexdigest():
                records[name]=j;vectors[name]=np.load(vec,allow_pickle=False);continue
        row,vect=judge.check(path,text)
        row.update(key=key,role=role,text=text)
        records[name]=row
        vectors[name]=vect
        np.save(vec,vect)
        dump(note,row)
        if len(records)%20==0:print('LISTEN',len(records),name,round(time.perf_counter()-tic,1),'s',flush=True)
    byname=collections.defaultdict(list)
    for name,r in records.items():byname[r['role']].append(vectors[name])
    cent={k:np.mean(v,axis=0) for k,v in byname.items()}
    cent={k:c/max(np.linalg.norm(c),1.e-7) for k,c in cent.items()}
    for name,r in records.items():
        r['similarity']=round(float(cent[r['role']]@vectors[name]),4)
    dump(index,records)
    np.savez_compressed(root/'vectors.npz',**vectors)
    stats=report(records)
    dump(root/'summary.json',stats)
    print('COMPLETE',root.name,{k:v for k,v in stats.items() if k!='cast'},flush=True)
    return records


def main():
    p=argparse.ArgumentParser()
    p.add_argument('area',help='old, game, or the name of a take directory')
    p.add_argument('--force',action='store_true')
    a=p.parse_args()
    dest=QA/a.area
    if a.area=='old':
        r,l=existing(dest/'logbook.gd',dest/'story.gd')
        files=[(k,k,role,text,dest/('vo_'+k+'.ogg')) for k,(role,text) in {**r,**l}.items()]
    elif a.area=='game':
        files=[(k,k,l.role,l.text,WAVES/('vo_'+k+'.ogg'))for k,l in production().items()]
    else:
        files=[]
        for file in sorted(dest.glob('*.wav')):
            meta=read(file.with_suffix('.json'))
            files.append((file.stem,meta['key'],meta['role'],meta['text'],file))
    if not files:raise ValueError('No recordings in '+str(dest))
    catalogue(dest,files,a.force)


if __name__=='__main__':main()
