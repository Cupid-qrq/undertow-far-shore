"""Dialogue-safe picture cuts, captions and source waveform checks for the films.

For each in-game bark, verify its location against the actual multichannel mix.
The engine frame counter constrains the search to the correct part of the file.
Cues outside the recorded take are never labelled as full performances.
"""
from pathlib import Path
import json,sys,re,math,subprocess
from functools import lru_cache
from hashlib import sha256
from lines import ROOT, WAVES, production, QA as ADR
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent))
from film import QA as FILM, ff, MEDIA
import numpy as np
import soundfile as sf
from scipy import signal

METRICS=ROOT/'qa/shore/metrics'
OUTPUT=MEDIA/'Subtitles'
ROWS=production()
HZ=8000
sos=signal.butter(3,[195.,3530.],btype='bandpass',fs=HZ,output='sos')
GAME=json.loads((ADR/'game/index.json').read_text(encoding='utf8')) if (ADR/'game/index.json').exists() else {}


@lru_cache(maxsize=300)
def voice(key):
    x,rate=sf.read(WAVES/('vo_'+key+'.ogg'),always_2d=True,dtype='f4')
    assert rate==24000
    x=signal.resample_poly(x.mean(axis=1),1,3)
    live=np.flatnonzero(abs(x)>max(abs(x).max()*.009,.00034))
    return signal.sosfilt(sos,x).astype('f4'),float(live[0]/HZ),float(live[-1]/HZ)


@lru_cache(maxsize=3)
def load_mix(path):
    raw=ff('-i',path,'-vn','-map','0:a:0','-ar',str(HZ),'-ac','1','-f','f32le','pipe:1',stdout=subprocess.PIPE).stdout
    return signal.sosfilt(sos,np.frombuffer(raw,dtype='f4')).astype('f4')


def locate(mix,key,rough,loose=.214):
    v,a,b=voice(key)
    begin=max(0,round((rough-loose)*HZ))
    end=min(len(mix),round((rough+loose)*HZ)+len(v))
    available=min(len(v),int(len(mix)-(rough+.062)*HZ))
    if available<840:return (rough,0.)
    ref=v[:available];near=mix[begin:end]
    if len(near)<=len(ref):return (rough,0.)
    weight=np.linalg.norm(ref)
    result=signal.correlate(near,ref,'valid',method='fft')
    power=np.cumsum(np.r_[.0,near*near],dtype='f8')
    result/=np.maximum(.000001,weight*np.sqrt(np.maximum(.0,power[available:]-power[:-available])))
    j=int(np.argmax(result))
    return (float((begin+j)/HZ),float(result[j]))


@lru_cache(maxsize=80)
def original(name):
    f=FILM/(name+'.json')
    spec=json.loads(f.read_text(encoding='utf8'))
    if 'fps' not in spec:raise RuntimeError('Please recapture this dialogue shot with film.py --redo: '+name)
    frames=spec['frames'];fps=spec['fps']
    cues=[]
    for note in spec['notes']:
        hit=re.match(r'DIALOGUE (\w+) frame=(\d+) length=([\d.]+)',note)
        if not hit:continue
        key=hit[1]
        rough=int(hit[2])/fps
        x,left,right=voice(key)
        assert abs(float(hit[3])-len(x)/HZ)<.007,(name,key)
        offset,score=locate(load_mix(FILM/(name+'.mkv')),key,rough)
        if score<.143:offset=rough
        cues.append(dict(key=key,at=round(offset,5),first=round(offset+left,5),last=round(offset+right,5),
                         end=round(offset+len(x)/HZ,5),score=round(score,4),scheduled=round(rough,5)))
    return dict(name=name,seconds=frames/fps,cues=cues)


def trim(name,start,duration):
    info=original(name)
    limit=info['seconds']-.03
    end=start+duration
    positions=[(v['first'],v['last']) for v in info['cues']]
    quiet=[]
    tail=.0
    for left,right in positions:
        if left-tail>.189:quiet.append((tail+.09,left-.098))
        tail=right
    if limit>tail+.091:quiet.append((tail+.09,limit))
    if not quiet:
        if not positions:return start,duration
        raise ValueError(name)
    # Retain a short head of ambient sound when dialogue starts a few
    # frames into the shot. Camera cuts need not coincide with phrasing.
    def candidates(t):
        return {round(min(j,max(i,t))*60)/60 for i,j in quiet}
    pairs=[(a,b)for a in candidates(start) for b in candidates(end) if b-a>=duration*.47]
    assert pairs,(info,start,duration)
    a,b=min(pairs,key=lambda pair:abs(pair[0]-start)+abs(pair[1]-end)+.163*abs(pair[1]-pair[0]-duration))
    print('CONFORM',name,round(start,3),round(end,3),'->',a,b,'cuts',len(positions),flush=True)
    return a,b-a


def register_moves(tl):
    notes=[]
    t=0.
    for part in tl.parts:
        if part.gain>-75 and part.key not in ('solstice','salute','show'):
            assert part.speed==1.
            source=original(part.key)
            for cue in source['cues']:
                key=cue['key']
                a=cue['first']-part.start
                b=cue['last']-part.start
                if b<=.025 or a>=part.dur-.016:continue
                if a<-.072 or b>part.dur+.063:
                    raise ValueError(('Picture cuts speech',part.key,key,round(a,3),round(b,3),part.dur))
                notes.append(dict(key=key,scene=part.key,at=t+cue['at']-part.start,
                            show=t+max(.0,a-.119),hide=t+min(part.dur,b+.176),source_fit=cue['score']))
        t+=part.dur
    for item in tl.sound:
        if item['id'].startswith('vo_'):
            k=item['id'][3:]
            a=item['at']
            notes.append(dict(key=k,scene='edit',at=a,show=a,hide=a+len(voice(k)[0])/HZ-.115))
    return sorted(notes,key=lambda x:x['at'])


def timecode(at):
    seconds,milliseconds=divmod(round(max(.0,at)*1000.),1000)
    minutes,sec=divmod(seconds,60)
    hr,minute=divmod(minutes,60)
    return f'{hr:02}:{minute:02}:{sec:02},{milliseconds:03}'


def export(name,notes,seconds,file):
    assert len(notes)>0
    rendered=load_mix(file)
    group=[]
    for n,v in enumerate(notes):
        k=v['key']
        line=ROWS[k]
        start,correlation=locate(rendered,k,v['at'],.258)
        end=min(notes[n+1]['show']-.026 if n+1<len(notes) else seconds-.026,v['hide'])
        assert 0<=v['show']<end<seconds,(name,k,v)
        v['show']=round(v['show'],4);v['hide']=round(end,4)
        v['actor']=line.role;v['text']=line.text
        v['fit']=round(correlation,4);v['offset_ms']=round((start-v['at'])*1000,3)
        v['at']=round(v['at'],5)
        group.append(f"{n+1}\n{timecode(v['show'])} --> {timecode(end)}\n{line.role}　{line.text}\n")
    OUTPUT.mkdir(parents=True,exist_ok=True)
    target=OUTPUT/(name+'.zh-CN.srt')
    target.write_text('\n'.join(group)+'\n',encoding='utf-8-sig',newline='\r\n')
    meta=dict(id=name,seconds=seconds,captions=notes,count=len(notes),lowest_fit=min(v['fit'] for v in notes),
              largest_offset_ms=max(abs(v['offset_ms']) for v in notes),
              digest=sha256(target.read_bytes()).hexdigest(),source=sha256(file.read_bytes()).hexdigest())
    print(name,meta['count'],'lines, minimum correlation',meta['lowest_fit'],'max alignment ms',meta['largest_offset_ms'])
    for v in notes:
        if v['fit']<.21 or abs(v['offset_ms'])>40:print('LISTEN',v)
    return meta


def drama():
    short=json.loads((METRICS/'radio.json').read_text(encoding='utf8'))['short']
    assert short['sha256']==sha256((MEDIA/'Voices.mp3').read_bytes()).hexdigest()
    result=export('Voices',[dict(key=k,scene='drama',at=a,show=a,hide=b-.027) for k,a,b in short['events']],
                  short['seconds'],MEDIA/'Voices.mp3')
    lrc=[]
    for v in result['captions']:
        minute,sec=divmod(v['show'],60.)
        lrc.append('[%02d:%05.2f]%s　%s'%(minute,sec,v['actor'],v['text']))
    (MEDIA/'Voices.lrc').write_text('\n'.join(lrc)+'\n',encoding='utf8')
    return result


if __name__=='__main__':
    import argparse
    cli=argparse.ArgumentParser()
    cli.add_argument('--sources',nargs='+')
    cli.add_argument('--drama',action='store_true')
    opt=cli.parse_args()
    if opt.sources:
        for key in opt.sources:print(json.dumps(original(key),ensure_ascii=False))
    elif opt.drama:drama()
    else:
        from trailers import EDITS
        result={'Voices':drama()}
        for edit in EDITS.values():
            tl=edit()
            result[tl.name]=export(tl.name,register_moves(tl),tl.n/60.,MEDIA/(tl.name+'.mp4'))
        (METRICS/'dialogue-films.json').write_text(json.dumps(result,indent=1,ensure_ascii=False)+'\n',encoding='utf8')
