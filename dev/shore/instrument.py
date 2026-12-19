"""Offline instrument design, orchestration and seamless adaptive music mixing.
The sequencer accepts fractional beat offsets. Pitch is calibrated to recorded
notes. Each layer wraps at an exact shared sample instead of fading at EOF.
"""
from __future__ import annotations
import os
os.environ["OPENBLAS_NUM_THREADS"]="1"
from pathlib import Path
from functools import lru_cache
from scipy import signal as dsp
import numpy as np
import json, math
from orchestra import SRC,LIST,BASE,sf

OUT=BASE/'game/audio'
CACHE=BASE/'.tools/score'
RATE=36000
TAU=np.pi*2
F32=np.float32
def at(s):return int(round(s*RATE))
def secs(s):return np.arange(max(at(s),1),dtype=np.float64)/RATE
def freq(m):return 440.*2.**((m-69)/12.)
def sine(t,f):return np.sin(TAU*t*f)
def curve(t,a,b,fall):return np.sin(TAU*(t*b+(a-b)*(1-np.exp(-t*fall))/fall))
def arc(t,attack,decay):return -np.expm1(-t/attack)*np.exp(-t/decay)
def band(x,lo=0,hi=16900,n=2):
    freq=[lo,hi] if lo else hi
    return dsp.sosfilt(dsp.butter(n,freq,fs=RATE,btype="bandpass" if lo else "lowpass",output="sos"),x,axis=0).astype(F32)

def noise(t,rng,lo=0,hi=15700):
    a=band(rng.standard_normal(len(t)),lo,hi)
    return a/max(.000001,np.std(a))

def close(x,att=.003,rel=.04):
    a=min(len(x)//2,at(att))
    b=min(len(x)-a,at(rel))
    shape=(1,)*(x.ndim-1)
    if a:x[:a]*=np.linspace(0,1,a).reshape((a,)+shape)
    if b:x[-b:]*=np.linspace(1,0,b).reshape((b,)+shape)
    return x

def rms(x):return float(np.sqrt(np.mean(np.square(x))))
def measure(x):
    v=x[:(len(x)//720)*720].reshape(-1,720)
    if len(v)<2:return rms(x)
    return float(np.percentile(np.sqrt(np.mean(v*v,axis=1)),91))

def impulse(rng,length,lo,hi,predelay,stereo=False):
    t=secs(length)
    h=noise(t,rng,lo,hi)*arc(t,.047,length*.139)
    h[:at(predelay)]=0.
    for b,f in ((.048,.163),(.081,.111),(.155,-.077),(.228,.05)):
        ix=at(b+rng.uniform(-.019,.019))
        if ix<len(h):h[ix]+=np.sqrt(h@h)*f
    return np.asarray(h/np.sqrt(h@h),dtype=F32)


def convolve(x,h,loop=True):
    y=dsp.oaconvolve(x,h)
    if loop:
        n=len(x)
        y[:len(y)-n]+=y[n:]
    return y[:len(x)]


def write(name,y,level=.88,folder=OUT,sr=RATE):
    if not np.isfinite(y).all():raise ValueError(name)
    if level:y=np.asarray(y*(level/max(.0000001,abs(y).max())),dtype=F32)
    with sf.SoundFile(folder/(name+'.ogg'),'w',samplerate=sr,channels=1 if y.ndim==1 else 2,format='OGG',subtype='VORBIS') as f:
        for piece in range(0,len(y),16384):f.write(y[piece:piece+16384])
    print('%s   %.3fs   RMS %.4f   peak %.4f'%(name,len(y)/sr,rms(y),abs(y).max()),flush=True)


def put(base,clip,n,pan=0.,gain=1.):
    n%=len(base)
    if clip.ndim==1:
        p=np.array([np.sqrt(1.-pan),np.sqrt(1.+pan)],dtype=F32)
        src=clip[:,None]*(p*gain)
    else:
        p=np.array([min(1.,1.-pan),min(1.,1.+pan)],dtype=F32)
        src=clip*(p*gain)
    k=min(len(base)-n,len(src))
    base[n:n+k]+=src[:k]
    if k<len(src):
        rest=src[k:]
        base[:len(rest)]+=rest


@lru_cache(196)
def raw(path,kind):
    data,sr=sf.read(SRC/path,dtype='float32',always_2d=True)
    if data.shape[1]>1:
        # Narrow recorded room ambience. The score has its own hall return.
        x=data.mean(axis=1)
        if rms(x)<.48*rms(data[:,0]):x=data[:,0]
    else:x=data[:,0]
    return x,sr


@lru_cache(256)
def pitched(path,change,kind):
    x,sr=raw(path,kind)
    ratio=(sr/RATE)*2**(change/12.)
    if ratio>1.03:
        # Prevent playback-rate aliasing in accents and bass samples.
        sos=dsp.butter(4,.91/ratio,output='sos')
        x=dsp.sosfilt(sos,x).astype(F32)
    y=np.interp(np.arange(0,len(x)-1,ratio),np.arange(len(x)),x).astype(F32)
    y=band(y,22 if kind in ('bass','giant','sub','lowbrass') else 56,15000)
    peak=np.max(np.abs(y))
    sounding=np.flatnonzero(abs(y)>peak*(.014 if kind in ('piano','bell','harp') else .032))
    if not len(sounding):raise ValueError(path)
    y=y[max(0,sounding[0]-at(.014)):min(len(y),sounding[-1]+at(.315))]
    window=measure(y[:at(1.35)])
    y/=max(window,peak*.105,.000003)
    return close(y,.003,.061)

SUSTAIN={'flute','reed','violin','viola','cello','sub','trill','horn','lowbrass'}
PERC={'giant','skin','tenor','bass','rim','box','metal','chimes','crash'}
PAN={'piano':-.12,'violin':-.45,'viola':-.21,'chop':.24,'cello':.37,'sub':.12,'flute':.18,'harp':.41,
     'reed':-.19,'horn':-.37,'lowbrass':.389,'ost':-.32,'wood':.37,'bell':-.421,'trill':-.46,'pizz':.21}
FADE={'piano':.41,'harp':.42,'horn':.21,'lowbrass':.16,'bell':.57,'flute':.12,'reed':.111,
      'violin':.26,'viola':.29,'cello':.25,'sub':.24,'wood':.181,'trill':.183}
@lru_cache(1)
def library():return json.loads(LIST.read_text('utf8'))['samples']


def sample(kind,note,length,rng,force=0,detune=0.):
    items=library()[kind]
    if kind in PERC:
        chosen=items[int(force)%len(items)]
        return pitched(chosen['path'],round(note+.5*detune,2),kind)
    tier=force if kind in ['violin','cello','piano','horn','lowbrass'] else 0
    possible=items
    if kind=='piano':possible=[it for it in items if ('_pp_' if tier==0 else '_mf_') in it['path']]
    elif kind in ('violin','cello','horn','lowbrass'):
        layer=tier+(2 if kind in ('horn','lowbrass') else 1)
        group=[it for it in items if '_v%d'%layer in it['path']]
        if len(group)>=6:possible=group
    d=min(abs(row['key']-note) for row in possible)
    candidates=[r for r in possible if abs(r['key']-note)<=d+.001]
    chosen=candidates[int(rng.integers(len(candidates)))]
    change=note-chosen['key']-.88*chosen['correction']+detune
    original=pitched(chosen['path'],round(change,3),kind)
    end=FADE.get(kind,.132)
    n=at(length+end*.76)
    if kind in SUSTAIN and len(original)<n and len(original)>at(.64):
        # Release-preserving overlap. Choose a loop correlated over one period.
        y=original
        fade=at(.099)
        peak=int(len(y)*.756)
        repeat=at(1./freq(note))
        loop=max(repeat,round((peak-len(y)*.267)/repeat)*repeat)
        front=peak-loop
        if front>fade:
            z=np.linspace(.0,1.,fade,dtype=F32)
            cross=np.sqrt(1.-z)*y[peak-fade:peak]+np.sqrt(z)*y[front-fade:front]
            part=np.r_[y[front:peak-fade],cross]
            original=np.r_[y[:front],np.tile(part,int(np.ceil(n/len(part)))+1)]
    y=original[:n].copy()
    if kind in SUSTAIN:
        t=np.linspace(.0,1.,len(y),dtype=F32)
        y*=.83+.19*np.sin(np.pi*t)
    close(y,min(.045 if kind in SUSTAIN else .0025,.18*length),min(length*.52+end*.5,end))
    return y


# Hand-built instruments. A bowed waveguide shimmer, muted plucked zither,
# phase-modulated bass, glass, drum synthesizers and airy reverses.
@lru_cache(310)
def synthetic(kind,n,length,force):
    t=secs(length)
    rng=np.random.default_rng(int((n+72)*47+int(length*113.)+force))
    f=freq(n)
    u=t/length
    phase=TAU*t*f
    if kind in ('veil','tape'):
        a=phase+.47*np.sin(t*4.13)+.09*np.sin(t*17.71)
        y=np.sin(a)+.53*np.sin(a*1.0037+.36)+.254*np.sin(.9951*a-.93)
        y+=np.sin(a*2.00047+.106)*(.32+.08*np.cos(4.*t))+.093*np.sin(3.009*a)
        if kind=='tape':y=np.tanh(y*.91+.35*np.sin(4*a))
        y*=np.sin(np.pi*u)**.781
    elif kind=='zither':
        # Dispersion, pitch fall and two quickly damping hammer contacts.
        p=phase+.16*np.sin(t*22.)*u+.16*(1.-np.exp(-19.*t))
        y=np.zeros_like(t)
        for h in range(1,min(14,int(14600/f))):
            z=np.sin(p*h*np.sqrt(1.+h*h*.000176)+.081*h)
            y+=z*np.sin(h*.81)/(h**.711)*np.exp(-t*(1.31+.116*h**1.458))
        y+=.117*noise(t,rng,1500,9860)*arc(t,.00171,.034)
    elif kind=='swell':
        y=noise(t,rng,217,6261)*u**3.2+.61*noise(t,rng,91,1387)*u**1.74
        y*=1.-np.exp(-(length-t)*23.)
    elif kind=='glass':
        y=(np.sin(phase+.117*np.sin(3.6*phase))+.281*np.sin(2.005*phase)+.18*np.sin(4.697*phase)) * arc(t,.0023,.491)
        y+=.34*np.sin(.998*phase)*arc(t,.006,.73)
    elif kind in ('motor','sine','pluck'):
        mod=1.461 if kind=='motor' else (.11 if kind=='sine' else 1.84)
        index=mod*(1.4 if force else 1.)
        p=phase+.16*(1.-np.exp(-36.*t))
        k=.16 if kind=='pluck' else .51
        y=np.sin(p+index*np.sin(p*2.)*np.exp(-t/k))
        y+=.58*np.sin(p*.9971+.31)+.28*np.sin(2.003*p)
        if kind=='motor':y=np.tanh(y*2.03+.251*np.sin(3.999*p))
        y*=arc(t,.0038,k*2.1)
    elif kind=='kick':
        y=curve(t,191,47.+force*4,46)*arc(t,.00068,.117)+.25*noise(t,rng,770,4200)*arc(t,.00061,.012)
        y+=.31*curve(t,397,64,51)*arc(t,.0017,.071)
        y=np.tanh(y*1.73)
    elif kind=='snare':
        y=.68*curve(t,276,170,51)*arc(t,.002,.096)+noise(t,rng,780,9200)*arc(t,.002,.111)
        y+=.57*noise(t,rng,453,2302)*arc(t,.002,.049)
    elif kind=='hat':
        y=(noise(t,rng,4812,14600)+.51*noise(t,rng,8700,11200))*arc(t,.00091,.124 if force else .024)
    elif kind=='air':
        y=(noise(t,rng,170,5800)+.67*noise(t,rng,310,1870))*arc(t,.177,.891)
    else:raise KeyError(kind)
    y=close(y.astype(F32),.0016 if kind not in ('tape','veil') else .116,min(.11,length*.22))
    return y/max(measure(y[:at(1.51)]),max(abs(y))*.14,.001)


class Cue:
    def __init__(self,key,bpm,bars,beats=4,seed=1,feel=.0):
        self.key=key
        self.bpm=bpm
        self.bars=bars
        self.beats=beats
        self.beat=60./bpm
        self.duration=self.beat*beats*bars
        self.rng=np.random.default_rng(9965+seed*317)
        self.N=at(self.duration)
        self.dry=np.zeros((self.N,2),F32)
        self.send=np.zeros_like(self.dry)
        self.events=[]
        self.feel=feel
    def note(self,kind,beat,note,duration=1.,vol=.301,pan=None,force=0,send=None,detune=.0,early=None):
        velocity=self.rng.uniform(.941,1.053)*vol
        length=max(.038,duration*self.beat)
        if pan is None:pan=PAN.get(kind,0.)
        pan=float(np.clip(pan+self.rng.normal()*.036,-.884,.884))
        if send is None:
            send=.463 if kind in SUSTAIN else .296
            if kind in ('bell','glass','harp','zither','piano','wood','swell'):send=.611
            if kind in ('motor','sine','snare','kick','sub','bass','hat'):send=.117
        if kind in PERC or kind in SUSTAIN or kind in ('piano','harp','bell','wood','pizz','ost','chop','shortbrass'):
            y=sample(kind,note,length,self.rng,force,detune)
        else:y=synthetic(kind,note,round(length,3),force)
        if early is None:early=.091 if kind in SUSTAIN else .009
        drift=self.rng.normal()*(.008 if kind not in ('kick','motor','sub') else .00183)
        swing=self.feel if int(round(beat*2))%2 else 0.
        n=at((beat+swing)*self.beat+drift-early)
        put(self.dry,y,n,pan,velocity)
        if send>0.:put(self.send,y,n,pan*.496,velocity*send)
        self.events.append((kind,beat,note,duration,vol))
    def drum(self,name,b,vol,variant=0,key=0,pan=.0,duration=None,send=None):
        self.note(name,b,key,(.632 if name in ('kick','hat','snare') else 1.5)/self.beat if duration is None else duration,
                  vol,pan,variant,send)
    def finish(self,level=.144,hall=2.8,echo=.154,delay=.75,high=14800):
        result=self.dry.copy()
        for i in range(2):
            wet=impulse(self.rng,hall,187,6520,.026)
            result[:,i]+=convolve(self.send[:,i],wet)*.825
            result[:,i]+=np.roll(self.send[:,1-i],at(self.beat*delay))*echo
            result[:,i]+=np.roll(self.send[:,i],at(self.beat*delay*2))*echo*.42
        # Filter with previous-loop history, remove DC and tame sibilance.
        result=band(np.r_[result[-RATE:],result],29.,high)[RATE:]
        result*=level/max(.0001,rms(result))
        result=np.tanh(result*1.33)*.661
        result*=level/rms(result)
        result=np.clip(result,-.949,.949)
        write(self.key,result,None)
        CACHE.mkdir(exist_ok=True,parents=True)
        sf.write(CACHE/(self.key+'.flac'),result,RATE,subtype='PCM_24')
        log={'track':self.key,'rate':RATE,'beats':self.bars*self.beats,'bpm':self.bpm,'samples':self.N,'rms':rms(result),'peak':float(abs(result).max()),'notes':len(self.events)}
        (CACHE/(self.key+'.json')).write_text(json.dumps(log),encoding='utf8')
        return log
