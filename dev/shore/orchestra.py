"""Small, pinned acoustic instrument palette for the Far Shore score.
This uses raw CC0 WAVs from the Versilian Studios community orchestra.
Only the mixed score ships with the game. Regenerate this cache before music.py.
"""
from pathlib import Path
import sys, subprocess, re, json, hashlib, time
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from scipy import signal
BASE=Path(__file__).resolve().parents[2]
import soundfile as sf
DIR=BASE/'.tools/score'
SRC=DIR/'vsco'
COMMIT='440300901dfe9275fd84e0b7763af1f8443ae62e'
REMOTE='https://github.com/sgossner/VSCO-2-CE.git'
LIST=Path(__file__).with_name('orchestra.json')
ORCH={
    'piano':('Keys/Upright Nr1',r'_pp_RR1|_mf_RR2'),
    'harp':('Strings/Harp','_mf'),
    'flute':('Woodwinds/Flute/susvib','_1.wav'),
    'reed':('Woodwinds/Clarinet/susLong','v2_rr1'),
    'bell':('Percussion/Glock','medium'),
    'wood':('Percussion/Marimba','loud'),
    'violin':('Strings/Violin Section/susVib','_v1|_v2'),
    'viola':('Strings/Viola Section/susvib','_v2'),
    'cello':('Strings/Cello Section/susvib','_v2|_v1'),
    'sub':('Strings/Solo Contrabass/SusVib','_v1_rr1'),
    'pizz':('Strings/Cello Section/pizzT','_v1_RR1|_v2_RR2'),
    'chop':('Strings/Cello Section/spic','_v2_RR'),
    'ost':('Strings/Violin Section/Spic','_v2_rr'),
    'trill':('Strings/Violin Section/Trem','_v2'),
    'horn':('Brass/F Horn/sus','_v2_|_v3_'),
    'lowbrass':('Brass/Tenor Trombone/sus','_v2_|_v3_'),
    'shortbrass':('Brass/F Horn/stac','_v2_rr1'),
}
PERC={
    'giant':('drums/other/ethnic/giant/mallet',r'_hit_(mf|ff)_'),
    'skin':('drums/other/ethnic/giant/hand',r'_hit_(mf|mp)_'),
    'rim':('drums/snare/OldSnare',r'(^snare_f.wav|rim|^snare_mf3)'),
    'bass':('drums/bass',r'bdrum_(unmuted_|muted_)?(mf|f|fff)_1|roll_short_1'),
    'box':('varWood/log_drum',r'slitdrum[12]_(f|mf|ff)_[12]'),
    'metal':('varMetal/Cymbals/susp',r'hit_(soft|wood)mall|hit_stick'),
    'crash':('varMetal/Cymbals/clash',r'_(ff|mp|pp)_loose'),
    'chimes':('varMetal/various','windchimes'),
    'tenor':('drums/tenor/tenor_lower',r'_(mf|ff|f)_[12]'),
}
def enumerate_parts():
    if not (SRC/'.git').exists():
        subprocess.run(['git','clone','--no-checkout','--depth','1','--filter=blob:none',REMOTE,str(SRC)],check=True)
    tree=subprocess.check_output(['git','-C',str(SRC),'ls-tree','-r','--name-only',COMMIT]).decode().splitlines()
    if LIST.exists():
        return {k:[t['path'] for t in v] for k,v in json.loads(LIST.read_text(encoding='utf8'))['samples'].items()}
    ro={}
    for name,(folder,pattern) in {**ORCH,**PERC}.items():
        if name in PERC:folder='VSCO 1 Percussion/'+folder
        hits=[s for s in tree if s.rsplit('/',1)[0]==folder and s.lower().endswith('.wav') and re.search(pattern,Path(s).name,re.I)]
        if not hits:print('EMPTY',name,flush=True)
        ro[name]=hits
    return ro


def checkout(items):
    from urllib.parse import quote
    tree=subprocess.check_output(['git','-C',str(SRC),'ls-tree','-r',COMMIT]).decode().splitlines()
    hashes={line.split('\t')[1]:line.split('\t')[0].split()[-1] for line in tree}
    files=[p for subset in items.values() for p in subset]
    print('Scores',[(n,len(t)) for n,t in items.items()],flush=True)
    def blob(data):
        return hashlib.sha1(b"blob %d\0"%len(data)+data).hexdigest()
    def receive(p):
        target=SRC/p
        if target.is_file() and blob(target.read_bytes())==hashes[p]:return True
        target.parent.mkdir(parents=True,exist_ok=True)
        for attempt in range(4):
            try:
                url=f'https://raw.githubusercontent.com/sgossner/VSCO-2-CE/{COMMIT}/'+quote(p)
                output=subprocess.run(['curl','-fsSL','--max-time','54',url],capture_output=True,check=False)
                if not output.returncode and blob(output.stdout)==hashes[p]:
                    target.write_bytes(output.stdout)
                    return True
            except OSError:pass
            time.sleep(attempt*.61)
        print('Unable to fetch',p,flush=True)
        return False
    ready=0
    with ThreadPoolExecutor(max_workers=6) as lanes:
        for j,r in enumerate(lanes.map(receive,files)):
            ready+=r
            if not (j+1)%20:print('Downloaded',ready,'/',len(files),flush=True)
    if ready!=len(files):raise ValueError(f'Missing {len(files)-ready} samples')


def note(key):
    letter,sharp,octave=re.search(r'_([A-G])(#?)([0-7])(?=_|\.)',key).groups()
    return int(octave)*12+12+[9,11,0,2,4,5,7][ord(letter)-65]+int(bool(sharp))


def pitch(path,kind):
    presumed=note(path.name)
    a,sr=sf.read(path,always_2d=True,frames=90000)
    x=a.mean(axis=1)
    attack=int(min(len(x)*.13,.15*sr))
    x=x[attack:attack+int(1.13*sr)]
    spectrum=abs(np.fft.rfft(x*np.hanning(len(x)),n=2**18))
    # Check both common octave conventions against the measured harmonic series.
    freq=np.arange(len(spectrum))*sr/(2**18)
    fits=[]
    for midi in [presumed,presumed+12,presumed-12,presumed+24]:
        f=440*2.**((midi-69.)/12)
        def measure(h):
            ix=np.searchsorted(freq,f*h)
            w=int(max(4.,freq[ix]*.029)*2**18/sr)
            peak=np.argmax(spectrum[max(0,ix-w):ix+w])+max(0,ix-w)
            return spectrum[peak],freq[peak]
        values=[measure(j) for j in range(1,7) if f*j<sr*.46]
        score=sum(v/(h+1)**.77 for h,(v,_) in enumerate(values))
        cents=np.array([12*np.log2(max(.001,q/f/(i+1))) for i,(_,q) in enumerate(values)])
        detune=np.average(cents,weights=np.array([v for v,_ in values])**1.4+1e-12)
        fits.append((score,midi,round(float(np.clip(detune,-.33,.33)),4)))
    # A strong overtone can dominate the FFT. Use the documented pitch class
    # and the octave convention of each microphone set for the final octave.
    expected=presumed+(0 if kind in ("harp","piano") else 12)
    return next(row[1:] for row in fits if row[1]==expected)


def stats(pair):
    name,sub=pair
    path=SRC/sub
    r={'path':sub,'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
    if name in ORCH:
        n,c=pitch(path,name)
        r['key']=n
        r['correction']=c
    return name,r


def generate():
    DIR.mkdir(parents=True,exist_ok=True)
    parts=enumerate_parts()
    checkout(parts)
    out={name:[] for name in parts}
    with ThreadPoolExecutor(max_workers=5) as staff:
        for name,r in staff.map(stats,[(name,p) for name,group in parts.items() for p in group]):out[name].append(r)
    for key in ORCH:
        print(key,[(p['key'],round(p['correction'],2)) for p in sorted(out[key],key=lambda r:r['key'])],flush=True)
    if LIST.exists():
        saved=json.loads(LIST.read_text('utf8'))['samples']
        for k,v in out.items():
            assert [p['sha256'] for p in v]==[p['sha256'] for p in saved[k]],k
    if not LIST.exists() or "--reindex" in sys.argv:
        LIST.write_text(json.dumps({'source':REMOTE,'revision':COMMIT,'license':'CC0-1.0','samples':out},indent=2),encoding='utf8')


if __name__=='__main__':generate()
