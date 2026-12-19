"""Offline dialogue edit. Keep speech centred and send it to the scene's early reflections."""
from __future__ import annotations
from dataclasses import dataclass
from pathlib import Path
from functools import lru_cache
import argparse
import hashlib
import json
import math
import shutil
import warnings
from lines import ROOT, HERE, QA, WAVES, BANK, production, captions
import numpy as np
from scipy import signal
from scipy.ndimage import maximum_filter1d, uniform_filter1d
import pyloudnorm as pyln
import soundfile as sf
RATE=24000
METER=pyln.Meter(RATE)
DEMO=QA/'mix'
REFERENCE=HERE/'approved.json'


@dataclass(frozen=True)
class Space:
    low: float
    high: float
    reflection_db: float
    decay_sec: float
    taps_ms: tuple
    detail_db: float
    background_db: float = -100.


# Values are relative to the levelled dry voice. Reflections are never printed
# into the session master so a line can be re-edited for a different location.
ROOMS={
 'intimate':Space(61,11000,-34,.225,(11,17,24,38),.36),
 'near':Space(64,11000,-29,.314,(12,21,29,51),.82),
 'street':Space(74,10800,-23,.533,(26,39,55,87),.98),
 'intercom':Space(93,9890,-34,.158,(7,11,17,28),1.01),
 'receiver':Space(135,7620,-27,.229,(11,18,29,47),1.33,-51.),
 'letter':Space(84,9360,-24,.47,(16,26,38,62),.71,-53.),
 'tape':Space(86,8670,-26,.415,(13,28,43,75),.76,-49.5),
 'pa':Space(136,7850,-18,.79,(27,44,61,110),.92),
 'vault':Space(48,10700,-16,.973,(34,61,98,157),.66),
}
# Small level offsets retain the contrast of a child confiding in a parent,
# an intimate reply and a call heard over an engine.
TRIM_DB={'o01':-.6,'o03':-.66,'o04':-.27,'o14':-1.2,'o15':-.8,'o16':-1.44,
         'z20':-.87,'z21':-1.13,'z22':-.84,'d18':-1.41,'a11':-1.47,
         'final':-1.06,'e22':-1.07,'w11':-.68,'w14':-1.22,
         'b04':.57,'r01':.35,'l08':.25,'v02':-.44,'h09':-.43}


def amp(db):
    return 10**(db*.05)


def seconds(t):
    return round(RATE*t)


def fingerprint(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def load(path):
    return json.loads(path.read_text(encoding='utf8'))


def save(path,rows):
    tmp=path.with_suffix('.partial')
    tmp.write_text(json.dumps(rows,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
    tmp.replace(path)


def integrated(x):
    if x.ndim==2:x=x.mean(axis=1)
    x=np.pad(x,(0,max(0,RATE//2-len(x))))
    n=METER.integrated_loudness(x)
    if not np.isfinite(n):raise ValueError('Unusable silent recording')
    return float(n)


def filter_audio(x,hz,kind='highpass',order=2):
    return signal.sosfilt(signal.butter(order,hz,btype=kind,fs=RATE,output='sos'),x)


def bell(x,hz,q,db):
    w=2*np.pi*hz/RATE
    a=np.sin(w)/(2*q)
    g=np.sqrt(amp(db))
    c=-2*np.cos(w)
    return signal.lfilter([1+a*g,c,1-a*g],[1+a/g,c,1-a/g],x)


def rms_window(x,t):
    return np.sqrt(np.maximum(uniform_filter1d(x*x,seconds(t),mode='constant'),1.e-14))


def edit(x,meta):
    # Cut excess digital padding. Preserve soft consonants and the breath leading
    # into some takes. Only trim inside a line on an explicit editor decision.
    x=np.asarray(x,dtype=np.float64)
    stop=seconds(meta.get('end',len(x)/RATE))
    x=x[seconds(meta.get('start',0)):stop].copy()
    if len(x)<seconds(.16) or not np.isfinite(x).all():raise ValueError('Short or broken take')
    e=rms_window(x,.014)
    peak=float(np.max(e))
    valid=np.flatnonzero(e>max(.000059,peak*.0047))
    if not len(valid) or peak<.002:raise ValueError('Inaudible take')
    a=max(0,int(valid[0])-seconds(.066))
    b=min(len(x),int(valid[-1])+seconds(.112))
    x=x[a:b]
    edge=min(seconds(.009),len(x)//4)
    x[:edge]*=np.sin(np.linspace(0,np.pi/2,edge))**2
    end=min(seconds(.041),len(x)//5)
    x[-end:]*=np.cos(np.linspace(0,np.pi/2,end))**2
    return x


def deess(x):
    s=filter_audio(x,5280,'highpass',2)
    broad=rms_window(x,.023)
    sib=rms_window(s,.017)
    fraction=sib/np.maximum(broad,.002)
    excess=np.clip((fraction-.237)/.47,0.,1.)*np.clip((sib-.014)/.053,.0,1.)
    return x-s*.35*uniform_filter1d(excess,seconds(.011))


def ride(x):
    # Soft-knee speech levelling with 31 ms of lookahead. Keep quieter phrases
    # intact and avoid saturating peaks or raising unvoiced consonants.
    env=20*np.log10(np.maximum(rms_window(x,.083),1.e-6))
    over=env+18.
    knee=10.
    reduction=np.where(over>=knee/2,over,np.maximum(over+knee/2,0.)**2/(2*knee))
    reduction=uniform_filter1d(reduction,seconds(.069))
    return x*amp(-.39*np.minimum(reduction,10.))


@lru_cache(maxsize=18)
def impulse(place,channel):
    room=ROOMS[place]
    seed=int(hashlib.sha256((place+str(channel)).encode()).hexdigest()[:8],16)
    rng=np.random.default_rng(seed)
    n=seconds(room.decay_sec)
    t=np.arange(n,dtype=np.float64)/RATE
    f=filter_audio(rng.standard_normal(n),[190,5650],'bandpass')
    start=.001*room.taps_ms[-2]
    f*=np.clip((t-start)/.019,.0,1.)*np.exp(-6.63*np.maximum(t-start,0)/room.decay_sec)
    f*=.715/max(np.linalg.norm(f),1.e-7)
    for ms,g in zip(room.taps_ms,[1.,-.61,.49,.315],strict=True):
        j=seconds(.001*ms*(.965+.07*rng.random()) + channel*.00094)
        f[j]+=g*(.86+.21*rng.random())
    f/=np.linalg.norm(f)
    return f*amp(room.reflection_db)


def space_send(x,part,place,key):
    room=ROOMS[place]
    tail=min(room.decay_sec*.67,.412)
    dry=np.pad(x,(seconds(.031 if place!='intimate' else .053),seconds(tail)))
    out=np.column_stack([dry,dry])
    narrow=filter_audio(dry,[162,5780],'bandpass')
    for c in range(2):
        out[:,c]+=signal.fftconvolve(narrow,impulse(place,c),mode='full')[:len(narrow)]
    if room.background_db>-85:
        gen=np.random.default_rng(int(hashlib.sha256(('deck-'+key).encode()).hexdigest()[:8],16))
        bed=filter_audio(gen.standard_normal(len(dry)),[478,6880],'bandpass',2)
        out+=(bed/np.std(bed))[:,None]*amp(room.background_db)*.134
    end=seconds(min(.084,tail*.72))
    out[:seconds(.016)]*=np.linspace(.0,1.,seconds(.016))[:,None]
    out[-end:]*=np.cos(np.linspace(.0,np.pi/2,end))[:,None]**2
    return out


def master(x,line,options):
    place=options.get('space',line.space)
    room=ROOMS[place]
    dry=edit(x,options)
    dry=filter_audio(dry,room.low,'highpass',2)
    dry=filter_audio(dry,room.high,'lowpass',3)
    dry*=amp(-19.-integrated(dry))
    dry=bell(dry,279.,.93,-.69)
    dry=bell(dry,2520.,.78,room.detail_db)
    dry=ride(deess(dry))
    rendered=space_send(dry,line.part,place,line.key)
    target={'close':-17.45,'talk':-16.81,'action':-15.96}[line.group]+TRIM_DB.get(line.key,.0)+options.get('trim',0.)
    rendered*=amp(target-integrated(rendered))
    # Linked stereo peak control, with room left for Vorbis reconstruction.
    peak=np.max(np.abs(rendered),axis=1)
    env=maximum_filter1d(peak,size=seconds(.035))
    limit=amp(-2.35)
    g=uniform_filter1d(np.minimum(1.,limit/np.maximum(env,1.e-7)),size=seconds(.022))
    rendered*=g[:,None]
    return rendered.astype('f4'),dict(space=place,ceiling=round(np.max(abs(rendered)).item(),4),
        limit_db=round(-20*math.log10(float(g.min())),3),target=target,dry_seconds=round(len(dry)/RATE,3),
        lufs=round(integrated(rendered),2))


@lru_cache(maxsize=1)
def serials():
    identity=HERE/'session.json'
    if not identity.is_file():return {}
    return {key:row.get('serial') for key,row in load(identity).items()}


@lru_cache(maxsize=1)
def checksum_table():
    # Xiph Ogg logical bitstream framing, section Page checksum.
    # https://www.xiph.org/ogg/doc/framing.html
    table=[]
    for octet in range(256):
        crc=octet<<24
        for _ in range(8):
            crc=((crc<<1)^(0x04c11db7 if crc&0x80000000 else 0))&0xffffffff
        table.append(crc)
    return table


def frame_audio(path,key):
    # libsndfile assigns a random stream ID. Retain the issued ID per cue.
    # No reference audio is read here. The encoded packet payload is untouched.
    serial=serials().get(key)
    if serial is None:return
    bits=bytearray(path.read_bytes())
    start=0
    table=checksum_table()
    while start<len(bits):
        assert bits[start:start+4]==b'OggS' and bits[start+4]==0
        header=start+27
        end=header+bits[start+26]
        end+=sum(bits[header:end])
        assert end<=len(bits)
        bits[start+14:start+18]=serial.to_bytes(4,'little')
        bits[start+22:start+26]=bytes(4)
        crc=0
        for byte in bits[start:end]:
            crc=((crc<<8)&0xffffffff)^table[(crc>>24)^byte]
        bits[start+22:start+26]=crc.to_bytes(4,'little')
        start=end
    path.write_bytes(bits)


def print_take(line,ref,target):
    src=(QA/ref['raw']).resolve()
    if not src.is_relative_to(QA.resolve()):raise ValueError(src)
    x,sr=sf.read(src)
    assert x.ndim==1 and sr==RATE
    meta=load(src.with_suffix('.json'))
    if meta['key']!=line.key or meta['text']!=line.text:raise ValueError('Out of date take '+str(src))
    y,summary=master(x,line,ref)
    output=target/('vo_'+line.key+'.ogg')
    tmp=output.with_suffix('.partial')
    for attempt in range(3):
        sf.write(tmp,y,sr,format='OGG',subtype='VORBIS',compression_level=.33)
        frame_audio(tmp,line.key)
        test,rate=sf.read(tmp,dtype='float32',always_2d=True)
        assert sr==rate and len(test)==len(y) and np.isfinite(test).all()
        peak=np.abs(signal.resample_poly(test,4,1,axis=0)).max()
        if peak<=.958:break
        y*=.903/peak
    if peak>.96:raise RuntimeError('Master peak '+line.key)
    tmp.replace(output)
    value=dict(key=line.key,role=line.role,text=line.text,seconds=round(len(y)/sr,4),
               rms=round(float(test.std()),5),peak=round(float(peak),5),
               decoded_lufs=round(integrated(test),2),sha=fingerprint(output),**summary)
    return value


def run(selection,target,commit=False):
    plan=load(selection)
    script=production()
    if commit:assert set(script)==set(plan) and len(plan)==299
    target.mkdir(parents=True,exist_ok=True)
    report={}
    for k,line in script.items():
        if k not in plan:continue
        item=plan[k]
        spec={'raw':item} if isinstance(item,str) else item
        report[k]=print_take(line,spec,target)
        if len(report)%25==0:print('MASTER',len(report),k,report[k]['decoded_lufs'],flush=True)
    save(target/'mix.json',report)
    if not report:raise RuntimeError('Empty selection')
    print('EDIT',len(report),'duration',sum(x['seconds'] for x in report.values()),
          'true peak',max(x['peak'] for x in report.values()))
    if commit:
        old=QA/'old'
        for k,rec in report.items():
            if (old/('vo_'+k+'.ogg')).exists():
                assert rec['sha']!=fingerprint(old/('vo_'+k+'.ogg')), k
        assert {p.stem[3:] for p in WAVES.glob('vo_*.ogg')}==set(report)
        for k in report:
            name='vo_'+k+'.ogg'
            f=WAVES/name
            if fingerprint(f)!=report[k]['sha']:shutil.copyfile(target/name,f)
        captions()
        index=[[k,t['role'],round(t['seconds'],3),round(t['rms'],3),t['text']] for k,t in report.items()]
        save(HERE.parent/'airwaves.json',[v for v in index if not script[v[0]].classic])
        save(HERE/'station.json',[v for v in index if script[v[0]].classic])
        print('MASTERED',len(report),'UPDATED SUBTITLES AND DURATION MANIFESTS')


if __name__=='__main__':
    cli=argparse.ArgumentParser()
    cli.add_argument('--plan',type=Path,default=REFERENCE)
    cli.add_argument('--out',type=Path,default=DEMO)
    cli.add_argument('--apply',action='store_true')
    opt=cli.parse_args()
    run(opt.plan,opt.out,opt.apply)
