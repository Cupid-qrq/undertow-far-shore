"""Register two Godot captures on one 120 Hz clock for offline wipe and stepping.

Inputs come from dev/shore/film.py glide lapis. There is no optical flow or
frame interpolation. Both sides of a moment share a single H264 picture.
"""
from __future__ import annotations
from pathlib import Path
import sys,subprocess,re,json,hashlib
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from cut import pcm,envelope,gain,sf,QA,ROOT,MEDIA,METER,ff,METRICS

HZ=120
N=1584
SR=48000
OUT=MEDIA/'Motion'
TMP=QA.parent/'edit'/'Split'
# Clip boundaries, chosen still, printed title, notes for the action viewer.
CUTS=[
 (0,46,'初见','青光先划出一段圆弧，环心亮起，燕尾才收拢。'),
 (118,176,'反转','第二次切出，光迹换了方向，落回掌心也更早。'),
 (216,350,'轻挥','停稳后的第一次挥动。光带只在加速的那一小段出现。'),
 (413,480,'连挥','三个动作首尾相接。第三次伸展后，右手直接转入检视。'),
 (541,737,'检视','指环转到镜头前。松开，绕两圈，接住。'),
 (838,864,'回旋','回旋之后紧接一串连挥，最后的动作被回切打断。'),
 (980,1082,'抢拍','手刚刚接住潮刃，下一次挥动已经开始。'),
 (1294,1382,'往返','短促的几次来回，留意手腕怎样接住上一段动作。')]
FILES=['glide','lapis']


def align(clip):
    spec=json.loads((QA/(clip+'.json')).read_text(encoding='utf8'))
    assert spec['fps']==HZ
    log=(QA/(clip+'.log')).read_text(encoding='utf8')
    events=re.findall(r'^(GESTURE \d+ \S+|PETREL slash=\d) t=([.\d]+)',log,re.M)
    assert events[0][0]=='GESTURE 0 X'
    # The first rapid fall in the lower right marks the stow pose.
    gray=ff('-i',QA/(clip+'.mkv'),'-vf','scale=320:180','-frames:v','120','-pix_fmt','gray','-f','rawvideo','-',stdout=subprocess.PIPE)
    pix=np.frombuffer(gray.stdout,dtype='u1').reshape((-1,180,320)).astype('f4')
    energy=np.abs(np.diff(pix[:,87:,165:],axis=0)).mean(axis=(1,2))
    frame=int(np.where(energy[60:]>18)[0][0]+61)
    lead=frame-15
    assert 50<lead<76 and lead+N<spec['frames']
    print('CUE',clip,'stow',frame,'trim',lead)
    return lead,[(e,round(float(t)*HZ)-37) for e,t in events if round(float(t)*HZ)-37<N]


def stems(events):
    mix=np.zeros((N*400,2),dtype='f4')
    wavecache={}
    def sound(k,at,db,rate=1.):
        if (k,rate) not in wavecache:wavecache[k,rate]=pcm(k,speed=rate)
        start=int(at)*400
        if start>=len(mix):return
        x=wavecache[k,rate][:len(mix)-start]
        mix[start:start+len(x)]+=x*gain(db)
    sound('place_1',0,-18.)
    sound('place_0',0,-19.)
    # Replay the foley cues alone, without the two simultaneous conversations.
    for key,frame in events:
        if key.startswith('PETREL'):
            kind=int(key[-1])
            sound('petrel_edge%d'%kind,frame,-2.7 if kind==3 else -1.49)
            if kind==3:sound('petrel_catch',frame+27,-3.1)
            continue
        idx=int(key.split()[1])
        if idx in [0,2,4,11,16,18,20]:
            slow=idx in (0,4,16,20)
            sound('petrel_wake',frame,-2.1,1. if slow else 1.12)
            if idx!=18:sound('petrel_catch',frame+(42 if slow else 33),-3.1,1.141 if slow else .961)
        elif idx in [1,3,10,15,17,19]:sound('petrel_return',frame,-5.91)
        elif idx==7:
            sound('petrel_play',frame,-3.1,.88)
            sound('petrel_play',frame+167,-4.14,1.237)
            sound('petrel_catch',frame+228,-3.1)
    envelope(mix,1800,5200)
    mix*=min(.84/np.abs(mix).max(),gain(-17.7-METER.integrated_loudness(mix)))
    sf.write(TMP/'fx.wav',mix,SR,subtype='PCM_24')
    print('FOLEY',mix.shape,'peak',np.abs(mix).max(),'LUFS',round(METER.integrated_loudness(mix),2))
    vals=np.abs(mix).max(axis=1).reshape(-1,1600).max(axis=1)
    return np.rint((vals/np.max(vals))**.53*100).astype(int).tolist()


def main():
    OUT.mkdir(exist_ok=True,parents=True)
    TMP.mkdir(exist_ok=True,parents=True)
    a,events=align(FILES[0])
    b,events1=align(FILES[1])
    if events!=events1:raise RuntimeError('Action clocks do not match')
    levels=stems(events)
    name='Wings.mp4'
    path=OUT/name
    chain=';'.join(f'[{j}:v]trim=start_frame={start}:end_frame={start+N},settb=1/{HZ},setpts=N,scale=1280:720:flags=lanczos,setsar=1[{j}pic]' for j,start in enumerate((a,b)))
    chain+=';[0pic][1pic]hstack=2:shortest=1[out]'
    ff('-threads',4,'-i',QA/'glide.mkv','-threads',4,'-i',QA/'lapis.mkv','-i',TMP/'fx.wav','-filter_complex_threads',4,
       '-filter_complex',chain,'-map','[out]','-map','2:a:0','-r',HZ,'-g',10,'-keyint_min',10,'-sc_threshold',0,'-c:v','libx264',
       '-crf',16,'-preset','veryfast','-threads',8,'-pix_fmt','yuv420p','-level:v','5.2','-profile:v','high',
       '-c:a','aac','-b:a','256k','-movflags','+faststart','-video_track_timescale',12000,'-metadata','title=逆潮 · 远岸　/　潮刃  120 FPS',path)
    result=ff('-i',path,'-progress','pipe:1','-nostats','-f','null','-',stdout=subprocess.PIPE,text=True)
    n=int(re.findall(r'^frame=(\d+)',result.stdout,re.M)[-1])
    if n!=N:raise RuntimeError(f'Expected {N} frames, got {n}')
    # Contact strip uses alternating sides of the same take.
    select='+'.join('eq(n\\,%d)'%c[1] for c in CUTS)
    ff('-i',path,'-vf',f"select='{select}',crop=1280:720:'mod(n,2)*1280':0,scale=320:180:flags=lanczos,tile=4x2",
       '-frames:v',1,'-q:v',2,OUT/'Plates.jpg')
    obj={'rate':HZ,'frames':n,'source_starts':[a,b],'file':name,'width':2560,'height':720,'bytes':path.stat().st_size,
         'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'cuts':CUTS,'events':events,'levels':levels}
    (METRICS/'motion.json').write_text(json.dumps(obj,ensure_ascii=False,indent=2),encoding='utf8')
    print('READY',n,path.stat().st_size,'bytes')


if __name__=='__main__':main()
