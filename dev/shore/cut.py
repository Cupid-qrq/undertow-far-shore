"""Picture lock, dialogue edit and offline stereo mastering for the Far Shore films.

Every image comes from an in-engine take, with the menu wordmark and the
subtitles overlaid in the edit. All source times are measured in seconds,
edit points are rounded to 60 Hz. 120 Hz material is used for half-speed
replays. The first two films do not time-stretch any gameplay.
"""
from __future__ import annotations
from dataclasses import dataclass, asdict, field
from pathlib import Path
import argparse, math, os, json, sys, subprocess, hashlib, shutil, re
from film import ROOT, QA, MEDIA, ff, FF, HIDDEN
import numpy as np
from scipy import signal
import soundfile as sf
import pyloudnorm as pyln
TMP=ROOT/'qa/shore/edit'
METRICS=ROOT/'qa/shore/metrics'
SFX=ROOT/'game/audio'
CUES={r[0]:r for r in json.loads((ROOT/'dev/shore/airwaves.json').read_text(encoding='utf8'))}
RATE=48000
FPS=60
METER=pyln.Meter(RATE)
SAMPLES=RATE//FPS
GOLD='FFD184'
MINT='8AF5E9'
CREAM='FFF4D8'
RED='FF5A34'
DARK='08161B'
SONG='Far Shore Book'
BRUSH='Far Shore Brush'
TALL='Barlow Condensed'
MONO='Space Mono'
LUNA='Far Shore Song'
LOGO='game/shore/pictures/current.png'
ASS=r"""[Script Info]
Title: UNDERTOW
ScriptType: v4.00+
PlayResX: 1920
PlayResY: 1080
WrapStyle: 2
ScaledBorderAndShadow: yes
YCbCr Matrix: TV.709
[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Flat,Far Shore Book,38,&H00FFFFFF,&H00FFFFFF,&HC0000508,&H83000507,0,0,0,0,100,100,0,0,1,1,0,5,0,0,0,1
[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""


def frames(s):return round(s*FPS)
def ms(s):
    n=round(s*100)
    return '%d:%02d:%02d.%02d'%(n//360000,n//6000%60,n//100%60,n%100)


def abgr(col):
    return '&H'+col[4:]+col[2:4]+col[:2]+'&'


@dataclass
class Take:
    key:str
    start:float
    n:int
    speed:float=1.
    gain:float=0.
    fadein:float=0.
    fadeout:float=0.
    style:str=''
    logo:bool=False
    captions:list=field(default_factory=list)
    @property
    def dur(self):return self.n/FPS
    @property
    def path(self):return QA/(self.key+'.mkv')
    @property
    def meta(self):return json.loads((QA/(self.key+'.json')).read_text(encoding='utf8'))
    def title(self,word,x,y,size,face=SONG,colour=CREAM,align=5,tracking=1.,start=.0,end=None,
              intro=250,exit=220,shadow=2.,layers=2,travel=0.,opacity=0,stroke=1.,graphic=False):
        end=self.dur if end is None else end
        xy=rf'\pos({x:.1f},{y:.1f})'
        if travel:xy=rf'\move({x:.1f},{y+travel:.1f},{x:.1f},{y:.1f},0,{max(500,intro)})'
        spec=rf'\an{align}'+xy+rf'\fn{face}\fs{size}\1c{abgr(colour)}\1a&H{opacity:02x}&\fad({intro},{exit})\bord{stroke}\shad{shadow}\fsp{tracking}'
        if graphic:spec+=r'\p1'
        self.captions.append(f'Dialogue: {layers},{ms(start)},{ms(end)},Flat,,0,0,0,,{{{spec}}}'+word)
        return self
    def plate(self,x,y,w,h,colour,opacity=0,start=0.,end=None,intro=250,exit=220,layer=0):
        return self.title(f'm 0 0 l {w} 0 {w} {h} 0 {h} 0 0',x,y,1,colour=colour,align=7,opacity=opacity,
                          shadow=0.,start=start,end=end,intro=intro,exit=exit,stroke=0.,graphic=True,layers=layer)
    def seal(self,x,y,start=.25,hold=None):
        self.plate(x,y,51,106,RED,0,start,hold,390)
        self.plate(x+4,y+4,43,98,CREAM,15,start,hold,390,layer=1)
        self.plate(x+6,y+6,39,94,RED,0,start,hold,390,layer=2)
        for i,t in enumerate('远岸'):
            self.title(t,x+25.5,y+31+i*43,39,SONG,CREAM,start=start,end=hold,intro=390,shadow=0,stroke=0,layers=3)
        return self
    def imprint(self,tag,line,sub='',ink=MINT,side=0,hold=3.1):
        e=min(self.dur-.08,hold)
        a=4 if not side else 6
        base=116 if not side else 1804
        self.plate(base if not side else base-46,121,46,4,ink,end=e)
        self.title(tag,base+66 if not side else base-66,121,28,TALL,ink,a,3.1,end=e)
        self.title(line,base,205,89,BRUSH,CREAM,a,3.5,end=e,travel=11)
        if sub:self.title(sub,base,291,31,SONG,CREAM,a,2.,end=e,start=.13)
        return self
    def credits(self,fade=True):
        self.logo=True
        self.seal(1298,466,.49)
        self.title('U N D E R T O W',915,707,46,TALL,CREAM,6,3.7,.57,intro=512,travel=11)
        self.plate(935,706,52,3,RED,0,.64,intro=481)
        self.title('F A R   S H O R E',1010,707,38,TALL,CREAM,4,3.,.64,intro=512,travel=11)
        if fade:self.fadeout=1.06
        return self


class Timeline:
    def __init__(self,name,title):
        self.name=name
        self.title=title
        self.parts=[]
        self.n=0
        self.sound=[]
        self.chapters=[]
    def add(self,key,src,duration,gain=0.,speed=1.,fi=0.,fo=0.,style=''):
        item=Take(key,src,frames(duration),speed,gain,fi,fo,style)
        self.parts.append(item)
        self.n+=item.n
        return item
    def to(self,key,src,end,**kw):
        return self.add(key,src,(frames(end)-self.n)/FPS,**kw)
    def chapter(self,name):
        self.chapters.append((self.n,name))
    def place(self,id,at,gain=0.,start=0.,len0=0.,fi=.033,fo=.048,duck=0.,reverse=False):
        self.sound.append(dict(id=id,at=at,gain=gain,start=start,len0=len0,fi=fi,fo=fo,duck=duck,reverse=reverse))
    def voice(self,key,at,gain=-7.):
        self.place('vo_'+key,at,gain,duck=7.)
        who,duration,_,words=CUES[key][1:]
        end0=at+duration-.15
        t=0.
        for it in self.parts:
            if end0>t+.02 and at<t+it.dur-.04:
                ss=max(0.,at-t)
                ee=min(it.dur,end0-t)
                it.title(words,960,978,44,SONG,CREAM,5,2.3,ss,ee,132 if at>=t else 0,176 if end0<=t+it.dur else 0,2.28,stroke=2.4)
            t+=it.dur


def pcm(key,offset=0.,seconds=0.,speed=1.):
    if key.startswith('master/'):
        name=key.split('/')[1]
        path=next((MEDIA/'Masters').glob(name+' -*.flac'))
    elif key=='motion/foley':path=MEDIA/'Motion/Wings.mp4'
    elif key.endswith('.mkv'):path=QA/key
    else:path=SFX/(key+'.ogg')
    cmd=['-ss',str(offset),'-i',path,'-map','0:a:0']
    if seconds:cmd+=['-t',str(seconds)]
    cmd+=['-vn','-ar',str(RATE),'-ac','2','-c:a','pcm_f32le','-f','f32le','pipe:1']
    x=np.frombuffer(ff(*cmd,stdout=subprocess.PIPE).stdout,dtype='f4').reshape((-1,2)).copy()
    if speed!=1.:x=signal.resample_poly(x,100,round(100*speed),axis=0)
    return x


def envelope(x,n,m):
    for count,view in ((n,x),(m,x[::-1])):
        if count<=0:continue
        a=np.linspace(0.,np.pi*.5,min(count,len(view)),dtype='f4')
        view[:len(a)]*=np.sin(a)[:,None]**2
    return x


def gain(v):
    return 10.**(v*.05)


def mix(tl,folder):
    path=folder/'stereo.wav'
    n=tl.n*SAMPLES
    bed=np.zeros((n,2),dtype='f4')
    start=0
    for cut in tl.parts:
        count=cut.n*SAMPLES
        if cut.gain>-75.:
            a=pcm(cut.key+'.mkv',cut.start,cut.dur*cut.speed,cut.speed)
            z=min(len(a),count)
            fade=round(RATE*min(.087,.11*cut.dur))
            taper=[max(fade,round(RATE*d)) for d in [cut.fadein,cut.fadeout]]
            bed[start:start+z]+=envelope(a[:z],*taper)*gain(cut.gain)
        start+=count
    for cue in sorted(tl.sound,key=lambda x:x['duck']):
        offset=round(cue['at']*RATE)
        x=pcm(cue['id'],cue['start'],cue['len0'])
        if cue['reverse']:x=x[::-1]
        x=x[:max(0,n-offset)]
        z=len(x)
        if z<480:continue
        if cue['duck']:
            pre=min(offset,int(RATE*.214))
            post=min(n-offset-z,int(RATE*.513))
            w=np.ones((pre+z+post,1),dtype='f4')
            envelope(w,pre,post)
            bed[offset-pre:offset+z+post]*=(1.-w*(1.-gain(-cue['duck'])))
        bed[offset:offset+z]+=gain(cue['gain'])*envelope(x,round(RATE*cue['fi']),round(RATE*cue['fo']))
    envelope(bed,round(.116*RATE),round(.47*RATE))
    # Treat linked stereo channels as one signal. A look-ahead envelope
    # preserves transients without disturbing a dialogue pan or stereo width.
    target=-15.7
    level=METER.integrated_loudness(bed)
    if not np.isfinite(level):raise RuntimeError('Silent master')
    bed*=gain(target-level+1.)
    from scipy.ndimage import maximum_filter1d,uniform_filter1d
    for _ in range(2):
        peak=maximum_filter1d(np.max(np.abs(bed),axis=1),size=5800)
        env=uniform_filter1d(np.minimum(.865/np.maximum(peak,1.e-5),1.),size=3350)
        bed*=env[:,None]
        if _==0:
            level=METER.integrated_loudness(bed)
            bed*=gain(min(2.,target-level))
    assert np.max(np.abs(bed))<=.866
    values={'peak':round(float(np.amax(np.abs(bed))),5),'LUFS':round(float(METER.integrated_loudness(bed)),2),'rate':RATE,'samples':n}
    sf.write(path,bed,RATE,subtype='PCM_24')
    print('SOUND',values,flush=True)
    return path,values


def video(cut,folder,i,poster=0,threads=6):
    info=cut.meta
    rate=info.get('fps',60)
    inp=cut.start+cut.dur*cut.speed
    if inp>info['frames']/rate+.023:raise ValueError(str((cut.key,inp,info['frames']/rate)))
    assert cut.n>0
    tag='v%03d'%i
    captions=ASS+'\n'.join(cut.captions)+'\n'
    file=folder/(tag+'.ass')
    file.write_text(captions,encoding='utf-8-sig')
    path=folder/(tag+'.mp4')
    args=['-ss','%.6f'%cut.start,'-threads','4','-i',cut.path]
    chain='[0:v]settb=1/60000,setpts=(PTS-STARTPTS)/%.6f,fps=60,tpad=stop_mode=clone:stop_duration=0.08,trim=end_frame=%d,scale=1920:1080:in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p'%(cut.speed,cut.n)
    if cut.style:chain+=','+cut.style
    if cut.logo:
        args+=['-loop','1','-framerate','60','-i',LOGO]
        chain+=',gblur=sigma=4.1:steps=2,drawbox=color=0x041216@0.49:t=fill[base];[1:v]scale=748:-2:flags=lanczos,format=rgba,fade=t=in:st=0:d=0.67:alpha=1[logo];[base][logo]overlay=x=563:y=320:shortest=1'
    if cut.captions:
        chain+=',ass=filename='+file.relative_to(ROOT).as_posix()+':fontsdir=game/fonts:shaping=complex'
    if cut.fadein>0:chain+=',fade=t=in:st=0:d=%.5f'%cut.fadein
    if cut.fadeout>0:chain+=',fade=t=out:st=%.5f:d=%.5f'%(max(.0,cut.dur-cut.fadeout),cut.fadeout)
    if poster:
        path=folder/(tag+'.jpg')
        t=min(cut.dur*.51,poster)
        chain+=",select='gte(t,%.6f)',scale=960:-2"%t
        args+=['-filter_complex',chain+'[v]','-map','[v]','-frames:v',1,'-q:v','2',path]
        ff(*args,cwd=ROOT)
        return path
    args+=['-filter_complex_threads','3','-filter_complex',chain+'[v]','-map','[v]','-an','-c:v','libx264',
            '-preset','veryfast','-crf','16','-profile:v','high','-level','4.2','-maxrate','38M','-bufsize','50M',
            '-pix_fmt','yuv420p','-g','120','-bf','3','-threads',str(threads),'-video_track_timescale','60000',
            '-colorspace','bt709','-color_range','tv','-color_primaries','bt709','-color_trc','bt709',path]
    ck=folder/(tag+'.stamp')
    key=(str(args)+str(cut.path.stat().st_mtime_ns)+captions+str(Path(__file__).stat().st_mtime_ns)).encode()
    digest=hashlib.sha256(key).hexdigest()
    if not ck.exists() or digest!=ck.read_text() or not path.exists():
        ff(*args,cwd=ROOT)
        ck.write_text(digest)
    return path


def verify(path,expected):
    r=ff('-threads','4','-i',path,'-progress','pipe:1','-nostats','-vf','scale=176:100,freezedetect=n=-54dB:d=0.42,metadata=print:file=-','-f','null','-',stdout=subprocess.PIPE,text=True)
    count=int(re.findall(r'^frame=(\d+)',r.stdout,re.M)[-1])
    if count!=expected:raise RuntimeError('Video duration error '+str((count,expected)))
    return {'decoded_frames':count,'freezes':[line for line in r.stdout.splitlines() if 'freeze_' in line]}


def publish(tl,opt):
    folder=TMP/tl.name
    folder.mkdir(parents=True,exist_ok=True)
    MEDIA.mkdir(parents=True,exist_ok=True)
    METRICS.mkdir(parents=True,exist_ok=True)
    plan=dict(title=tl.title,fps=FPS,frames=tl.n,seconds=round(tl.n/FPS,4),chapters=tl.chapters,parts=[asdict(x) for x in tl.parts],sound=tl.sound)
    print(tl.name,'frames',tl.n,'duration',tl.n/FPS,flush=True)
    (folder/'sequence.json').write_text(json.dumps(plan,ensure_ascii=False,indent=2),encoding='utf8')
    if opt.list:
        t=0.
        for i,part in enumerate(tl.parts):
            print('%02d   %7.2f - %7.2f    %-12s  %.3f   %.3f'%(i,t,t+part.dur,part.key,part.start,part.start+part.dur*part.speed))
            t+=part.dur
        return
    if opt.preview:
        for i in opt.preview:
            print(video(tl.parts[i],folder,i,opt.at))
        return
    if opt.verify:
        print(verify(MEDIA/(tl.name+'.mp4'),tl.n))
        return
    wav,sound=mix(tl,folder)
    if opt.sound:return
    paths=[]
    for i,part in enumerate(tl.parts):
        print('RENDER',i,part.key,part.n,flush=True)
        paths.append(video(part,folder,i,threads=opt.threads))
    src=folder/'lock.txt'
    src.write_text(''.join("file '"+p.name+"'\nduration %.7f\n"%a.dur for p,a in zip(paths,tl.parts)),encoding='ascii')
    chapterfile=folder/'chapters.txt'
    text=';FFMETADATA1\ntitle='+tl.title+'\nartist=UNDERTOW\n'
    for i,(t,title) in enumerate(tl.chapters):
        end=tl.chapters[i+1][0] if i+1<len(tl.chapters) else tl.n
        text+='[CHAPTER]\nTIMEBASE=1/60000\nSTART=%d\nEND=%d\ntitle=%s\n'%(t*1000,end*1000,title)
    chapterfile.write_text(text,encoding='utf8')
    tmp=folder/'screen.mp4'
    ff('-f','concat','-safe','0','-i',src,'-i',wav,'-f','ffmetadata','-i',chapterfile,'-map','0:v:0','-map','1:a:0','-map_metadata','2','-map_chapters','2',
       '-c:v','copy','-c:a','aac','-b:a','256k','-movflags','+faststart','-video_track_timescale','60000',tmp)
    result=verify(tmp,tl.n)
    result.update(name=tl.name+'.mp4',bytes=tmp.stat().st_size,rate=FPS,codec='AVC',channels=2,master=sound,
                  duration=tl.n/FPS,chapters=tl.chapters,shots=len(tl.parts))
    print('VERIFIED',result,flush=True)
    tmp.replace(MEDIA/(tl.name+'.mp4'))
    (METRICS/(tl.name+'.json')).write_text(json.dumps(result,indent=2,ensure_ascii=False),encoding='utf8')
