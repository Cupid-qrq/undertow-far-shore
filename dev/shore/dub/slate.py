"""Locate performed lines in a noisy, edited stereo recording by waveform correlation.

Three separate voiced windows (early, middle, late) allow approximate cue and
trim checks. A pause is not treated as part of a word. This test is a match
against these specific renders, not a semantic or intelligibility test.
"""
from __future__ import annotations
from pathlib import Path
import argparse, hashlib, json, math, subprocess, sys
from lines import ROOT,QA,HERE,WAVES
sys.path.insert(0,str(HERE.parent))
import numpy as np
import soundfile as sf
from film import ff,MEDIA
from scipy import signal, fft
from scipy.ndimage import uniform_filter1d
from concurrent.futures import ThreadPoolExecutor
from collections import Counter

RATE=6000
SIZE=1860
FILTER=signal.butter(3,[267.,2470.],btype='bandpass',fs=RATE,output='sos')
STORE=ROOT/'qa/shore/slates'


def clean(x):
    return np.ascontiguousarray(signal.sosfilt(FILTER,x),dtype='f4')


def recording(group,key):
    folder=WAVES if group=='game' else QA/group
    x,sr=sf.read(folder/('vo_'+key+'.ogg'),dtype='float32',always_2d=True)
    d=math.gcd(sr,RATE)
    return clean(signal.resample_poly(x.mean(axis=1),RATE//d,sr//d))


def library(directories):
    tags=[]; refs=[]; frames=[]; timings={}
    for group in directories:
        folder=WAVES if group=='game' else QA/group
        if not any(folder.glob('vo_*.ogg')):
            raise FileNotFoundError(f'Cannot check a missing recording library: {folder}')
        for p in sorted(folder.glob('vo_*.ogg')):
            x=recording(group,p.stem[3:])
            if len(x)<SIZE:continue
            tag=group+'/'+p.stem[3:]
            power=uniform_filter1d(x*x,222)
            v=np.flatnonzero(power>max(.000001995,power.max()*.00096))
            if len(v)<220:continue
            left=v[0];right=v[-1]
            timings[tag]=[float(left/RATE),float(right/RATE),len(x)/RATE]
            rolling=uniform_filter1d(x*x,SIZE,origin=-(SIZE//2))
            top=0
            for k in [.12,.51,.88]:
                centre=(left+k*(right-left))-SIZE*.5
                near=max(0,int(centre-.111*RATE))
                far=min(len(x)-SIZE,int(centre+.111*RATE)+1)
                if near>=far:off=max(0,min(len(x)-SIZE,int(centre)))
                else:off=int(np.argmax(rolling[near:far]))+near
                clip=x[off:off+SIZE]
                if len(clip)!=SIZE:continue
                mag=np.linalg.norm(clip)
                if mag<.041:continue
                tags.append(tag);frames.append(off);refs.append(clip/mag)
    return np.array(tags),np.array(frames),np.stack(refs),timings


def match(file,bank,threads=3):
    raw=ff('-i',file,'-vn','-map','0:a:0','-ar',str(RATE),'-ac','1','-f','f32le','pipe:1',stdout=subprocess.PIPE).stdout
    field=clean(np.frombuffer(raw,dtype='f4'))
    tags,frames,refs,timings=bank
    n=len(field)
    energy=np.cumsum(np.concatenate((np.zeros(1),field*field)),dtype='f8')
    norm=np.sqrt(np.maximum(energy[SIZE:]-energy[:-SIZE],.001)).astype('f4')
    width=fft.next_fast_len(n+SIZE-1,real=True)
    original=fft.rfft(field,n=width)
    hits=[]
    def search(i):
        answer=fft.irfft(original*np.conj(fft.rfft(refs[i],n=width)),n=width)[:n-SIZE+1]
        answer/=norm
        # A line can recur in a later chapter. A single global maximum
        # would only report one take, or misalign its three windows.
        # Keep distinct peaks and suppress adjacent pitch-period aliases.
        peaks=[]
        while True:
            j=int(np.argmax(answer))
            value=answer[j]
            if not value>.355:break
            peaks.append((str(tags[i]),(j-int(frames[i]))/RATE,round(float(value),4),i%3))
            answer[max(0,j-RATE//8):j+RATE//8+1]=0.
        return peaks
    with ThreadPoolExecutor(max_workers=threads) as pool:
        for result in pool.map(search,range(len(tags))):
            hits.extend(result)
    found=[]
    for name,stamp,score,index in sorted(hits,key=lambda r:r[1]):
        same=next((r for r in found if r['key']==name and abs(stamp-r['start'])<.004),None)
        if same is None:
            head,end,duration=timings[name]
            same=dict(key=name,start=round(stamp,4),first=round(stamp+head,4),last=round(stamp+end,4),
                      length=round(duration,4),match=[None,None,None])
            found.append(same)
        same['match'][index]=score
    # Only accept the alignment of two distinct windows or a near-exact
    # voiced match. Voiced vowels alone can correlate strongly by chance.
    found=[row for row in found if max(v or 0 for v in row['match'])>=.935 or sum((v or 0)>.52 for v in row['match'])>=2]
    found=[r for r in found if not any(s!=r and abs(s['start']-r['start'])<.024 and
           sum(x or 0 for x in s['match'])>sum(x or 0 for x in r['match']) for s in found)]
    # A 310 ms window dominated by silence and one loud syllable can
    # match by chance. Verify each candidate over the entire utterance,
    # independent of the edit or any expected cue times. Keep a record of
    # the rejected peaks too, in case the edit used a partial recording.
    accepted=[];rejected=[]
    for e in found:
        ref=recording(*e['key'].split('/',1))
        pos=round(e['start']*RATE)
        begin=max(0,pos-72);end=min(len(field),pos+len(ref)+72)
        lo=max(0,-pos);hi=min(len(ref),len(field)-pos)
        ref=ref[lo:hi];near=field[begin:end]
        x=signal.correlate(near,ref,'valid',method='fft')
        energy=np.cumsum(np.r_[.0,near*near],dtype='f8')
        x/=np.maximum(1.e-7,np.linalg.norm(ref)*np.sqrt(np.maximum(0.,energy[len(ref):]-energy[:-len(ref)])))
        e['whole_fit']=round(float(np.max(x)),4)
        (accepted if e['whole_fit']>.21 else rejected).append(e)
        print('%-23s %7.2f  - %7.2f    %s  full=%.4f'%(e['key'],e['first'],e['last'],e['match'],e['whole_fit']))
    found=accepted
    STORE.mkdir(parents=True,exist_ok=True)
    coverage=Counter(k.split('/')[0] for k in set(tags))
    report=dict(name=file.name,sha=hashlib.sha256(file.read_bytes()).hexdigest(),seconds=round(n/RATE,4),
                banks=dict(sorted(coverage.items())),windows=len(tags),matched=found,rejected=rejected)
    (STORE/(file.stem+'.json')).write_text(json.dumps(report,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
    print('CUE MATCH',file.stem,len(found),'duration',report['seconds'],flush=True)
    return report


if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--banks',default='game')
    p.add_argument('--threads',type=int,default=3)
    p.add_argument('target',nargs='+')
    a=p.parse_args()
    bank=library(a.banks.split(','))
    for name in a.target:
        f=Path(name)
        if not f.exists():f=ROOT/'qa/shore/film'/(name+'.mkv')
        match(f,bank,a.threads)
