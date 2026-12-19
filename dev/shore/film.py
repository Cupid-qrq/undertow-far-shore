"""Frame-locked, offline Godot capture for the Far Shore films.
The packed release uses the same command-line hook as the standalone engine.
Intermediate clips keep uncompressed, synchronised stereo audio.
"""
from __future__ import annotations
import os, argparse, json, subprocess, shutil, time, re
from pathlib import Path

ROOT=Path(__file__).resolve().parents[2]
QA=ROOT/'qa/shore/film'
MEDIA=ROOT/'media/FarShore'
ENGINE=ROOT/'.tools/engine/Godot_v4.5.1-stable_win64.exe'
LOCAL_FFMPEG=ROOT/'.tools/ffmpeg.exe'
FF=LOCAL_FFMPEG if LOCAL_FFMPEG.is_file() else shutil.which('ffmpeg')
HIDDEN=getattr(subprocess,'CREATE_NO_WINDOW',0)
RAW={
    'glide':(16,'mode=blade chapter=1 camp=2 clean'),
    'lapis':(14,'mode=blade chapter=0 color=6 clean'),
    'show':(28,'mode=dance chapter=1'),
    'solstice':(23,'mode=dance chapter=0'),
    'salute':(23,'mode=dance chapter=2'),
    'petrel':(18,'mode=blade chapter=1 camp=2 clean'),
    'cyan':(18,'mode=blade chapter=0 color=6 clean'),
    'station':(18,'mode=blade chapter=2 camp=0 color=4 clean'),
    'helm':(34,'mode=convoy chapter=0 camp=0 gear=1'),
    'evening':(29,'mode=convoy chapter=0 camp=2 gear=4'),
    'fleet':(28,'mode=convoy camp=4 gear=5'),
    'shore':(29,'mode=convoy camp=1 gear=0 smooth human mix resonate'),
    'moon':(27,'mode=dive camp=3 gear=0 resonate mix'),
    'suit':(24,'chapter=0 cinema human smooth'),
    'railcar':(28,'chapter=2 camp=2 gear=4 human smooth resonate'),
    'cabin':(19,'mode=blade deck holdout three color=0'),
    'fisher':(36,'chapter=0 gear=0 smooth human resonate'),
    'koi':(32,'chapter=1 camp=2 gear=3 smooth human resonate'),
    'letter':(41,'chapter=0 gear=0 smooth human resonate'),
    'tickets':(39,'chapter=1 camp=2 gear=3 smooth human resonate'),
    'skyway':(37,'chapter=2 camp=1 gear=4 smooth human resonate'),
    'serpent':(29,'chapter=2 camp=4 gear=0 smooth human resonate'),
    'rush':(18,'chapter=2 camp=0 gear=5 smooth human'),
    'lift':(24,'chapter=3 camp=1 gear=1 smooth human resonate'),
    'winter':(27,'chapter=4 camp=1 gear=2 smooth human resonate'),
    'echo':(26,'chapter=5 camp=2 gear=5 smooth human resonate'),
    'deep':(32,'mode=dive order=102 gear=3 resonate'),
    'sakura':(23,'mode=patrol map=0 type=2 chips=3,5,7 gear=1 weather=1 resonate'),
    'neon':(28,'mode=patrol map=2 type=1 gear=5 weather=3 resonate'),
    'boss':(26,'mode=patrol map=3 stage=3 gear=4 weather=1 mix resonate'),
}
RAW['proof']=(6.7,'mode=director chapter=5')
RAW.update({'map%d'%i:(23,'mode=director chapter=%d'%i) for i in range(12)})

def run(command,**kw):
    if os.name=='nt' and 'startupinfo' not in kw:
        info=subprocess.STARTUPINFO()
        info.dwFlags|=subprocess.STARTF_USESHOWWINDOW
        info.wShowWindow=subprocess.SW_HIDE
        kw['startupinfo']=info
    return subprocess.run([str(x) for x in command],creationflags=HIDDEN,check=True,**kw)

def ff(*a,**kw):
    if not FF:raise FileNotFoundError('Install FFmpeg on PATH or copy it to .tools/ffmpeg.exe')
    return run([FF,'-hide_banner','-nostdin','-loglevel','error','-xerror','-y',*a],**kw)

def film(key,app=None,again=False,redo=False):
    seconds,args=RAW[key]
    rate=120 if key in ('glide','lapis') else 60
    QA.mkdir(parents=True,exist_ok=True)
    path=QA/(key+'.mkv')
    details=QA/(key+'.json')
    if not redo and not again and path.exists() and details.exists():return
    raw=QA/(key+'.avi')
    log=QA/(key+'.log')
    if not again:
        cmd=[app] if app else [ENGINE,'--path',ROOT/'game']
        cmd+=['--log-file',log,'--write-movie',raw,'--fixed-fps',str(rate),'--disable-vsync',
            '--quit-after',str(round(rate*seconds)+120),'--resolution','1920x1080','--position','-3200,12',
            '--','farfilm','dir='+str(QA),'wrap='+str(round(rate*seconds)),*args.split()]
        t=time.monotonic()
        print('RECORD',key,args,flush=True)
        run(cmd,cwd=ROOT,timeout=780)
        print('RAW',key,round(time.monotonic()-t,2),'s',round(raw.stat().st_size/1e6,2),'MB',flush=True)
    data=log.read_text(encoding='utf8',errors='replace')
    errors=[x for x in data.splitlines() if re.search('SCRIPT ERROR|SHADER ERROR|ERROR:|^FAIL |CRASH',x)]
    if errors:raise RuntimeError(str(errors[:3]))
    # A fresh AVI for each take stays within the movie writer's RIFF limit.
    ff('-i',raw,'-t',str(seconds),'-map','0:v','-map','0:a','-c:v','libx264','-crf','13','-preset','veryfast',
       '-pix_fmt','yuv420p','-threads','8','-g','60','-c:a','pcm_s16le','-ar','48000',path)
    res=ff('-i',path,'-progress','pipe:1','-nostats','-f','null','-',stdout=subprocess.PIPE,text=True)
    n=int(re.findall(r'^frame=(\d+)',res.stdout,re.M)[-1])
    notes=[x for x in data.splitlines() if re.search('^DIALOGUE|^STEP|^FAR SHORE|^ARRI|^SHOT [0-9]|^CAMERA CUT|^PATROL|^DIVE |^DIRECTOR|^GANTRY|^INTRO ',x)]
    native=re.search(r'^(\d+) frames at \d+ FPS',data,re.M)
    if n<rate*4:raise RuntimeError('Take too short '+key)
    manual=re.search(r'^CUT \d+ forced=(\d+)',data,re.M)
    if native and int(native.group(1))+(int(manual.group(1)) if manual else 0)<n-10:
        raise RuntimeError('Incomplete screen redraw in '+key+' '+native.group(1))
    details.write_text(json.dumps(dict(frames=n,fps=rate,notes=notes,flags=args),ensure_ascii=False,indent=2),encoding='utf8')
    print('READY',key,n,round(path.stat().st_size/1e6,2),'MB',flush=True)
    raw.unlink()

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('clips',nargs='+')
    p.add_argument('--app',type=Path)
    p.add_argument('--encode',action='store_true')
    p.add_argument('--redo',action='store_true')
    a=p.parse_args()
    for key in a.clips:
        film(key,a.app.resolve() if a.app else None,a.encode,a.redo)
