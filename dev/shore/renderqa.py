"""Run visual acceptance on the extracted program. No writes to a real save."""
from __future__ import annotations
from pathlib import Path
from hashlib import sha256
import argparse, re, os, json, time, subprocess, struct

BASE=Path(__file__).resolve().parents[2]
HOME=BASE/'qa/shore/acceptance'
CHOICES={
    'interface':('mode=ui','INTERFACE DONE','1920x1080',12),
    'blade':('mode=blade chapter=1 camp=2 holdout three audio','WHEEL PASS drag click stick','1920x1080',60),
    'options':('mode=controls audio','CONTROL PASS count=36','1440x1080',10),
    'ultrawide':('mode=blade chapter=0 holdout','PETREL PASS','2520x1080',60),
    'narrow':('mode=ui','INTERFACE DONE','1024x768',12),
    'exercise':('mode=dance chapter=1 free','PAPER PASS practice','1920x1080',11),
    'concert':('mode=dance chapter=2 panel audio','PAPER PASS show=2','1920x1080',24),
    'atlas':('mode=vista chapter=10 fast audio','VISTA PASS','1920x1080',48),
    'museum':('mode=study','SURVEY PASS','1920x1080',16),
    'portrait':('mode=portraits chapter=0','CAMERA PASS','1920x1080',5),
    'harbour':('mode=convoy mix resonate','CHANNEL PASS','1600x900',30),
    'under':('mode=dive order=120 gear=2 easy gentle','DIVE PASS','1600x900',8),
    'realtime':('mode=dance chapter=1 audio livemix panel','PAPER PASS show=1','1600x900',0),
}


def digest(p):
    with p.open('rb') as f:
        h=sha256()
        while data:=f.read(1048576):h.update(data)
    return h.hexdigest()


def capture(name,exe,out,force,device=None):
    args,goal,res,min_images=CHOICES[name]
    size=list(map(int,res.split('x')))
    dest=out/name
    dest.mkdir(parents=True,exist_ok=True)
    log=dest/'render.log'
    realtime=name=='realtime'
    params=[exe,'--log-file',log,'--audio-driver','Dummy','--disable-vsync','--resolution',res,'--position','-5100,14']
    if device is not None:params+=['--gpu-index',str(device)]
    if not realtime:params+=['--fixed-fps','60']
    params+=['--quit-after','45500','--','farcheck' if realtime else 'farlook','dir='+str(dest),*args.split()]
    start=time.monotonic()
    print('BEGIN',name,res,flush=True)
    started=time.time()-2.
    if os.name=='nt':
        show=subprocess.STARTUPINFO()
        show.dwFlags|=subprocess.STARTF_USESHOWWINDOW
        show.wShowWindow=subprocess.SW_HIDE
    else:show=None
    try:
        job=subprocess.run([str(x) for x in params],cwd=exe.parent,creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0),
                           startupinfo=show,timeout=1050 if device is not None else 660)
        rc=job.returncode
    except subprocess.TimeoutExpired:rc=124
    logtext=log.read_text(encoding='utf8',errors='replace') if log.is_file() else ''
    bad=[s for s in logtext.splitlines() if re.search('ERROR:|^FAIL|WARNING:|CRASH|SCRIPT ERROR|SHADER ERROR|^BLOCK',s)]
    if goal not in logtext:bad.append('Missing completion marker '+goal)
    if 'Vulkan ' not in logtext or 'Forward+' not in logtext:bad.append('Expected Vulkan Forward+')
    adapter=re.search(r'Using Device #(\d+): ([^\n]+)',logtext)
    if device is not None and (not adapter or int(adapter.group(1))!=device):bad.append('Unexpected rendering device')
    images=[p for p in sorted(dest.glob('*.png')) if p.stat().st_mtime>=started]
    if len(images)<min_images:bad.append(f'Only {len(images)} frames, expected {min_images} or more')
    for p in images:
        with p.open('rb') as f:
            sig=f.read(24)
            if not sig.startswith(b'\x89PNG') or p.stat().st_size<1510:bad.append('Empty frame '+p.name)
            if p.stem!='shutter' and list(struct.unpack('>II',sig[16:24]))!=size:bad.append('Unexpected image size '+p.name)
    metric=re.findall(r'LIVE SONG (\d+) clock=([.\d]+) audio=([.\d]+) drift=([.\d]+)',logtext)
    if realtime and len(metric)<10:bad.append('Realtime audio clock never became active')
    ok=not bad and rc==0
    row={'ok':ok,'goal':goal,'rc':rc,'args':args,'images':len(images),'viewport':size,
         'elapsed':round(time.monotonic()-start,3),'errors':bad[:5],'stills':[p.name for p in images]}
    if adapter:row['renderer']=adapter.group(2).strip()
    if metric:
        row['clock_samples']=len(metric)
        row['max_delta_ms']=round(max(abs(float(x)-float(y))*1000 for n,x,y,_ in metric if int(n)>=16),3)
    print('OK' if ok else 'FAIL',name,'images',len(images),'seconds',row['elapsed'],bad[:3],flush=True)
    return row


def run():
    cli=argparse.ArgumentParser()
    cli.add_argument('--app',type=Path,default=BASE/'build/windows/UNDERTOW.exe')
    cli.add_argument('--out',type=Path,default=HOME/'visual')
    cli.add_argument('--only',nargs='+',choices=CHOICES)
    cli.add_argument('--device',type=int,help='Vulkan device index from Godot --verbose')
    cli.add_argument('--force',action='store_true')
    args=cli.parse_args()
    exe=args.app.resolve(strict=True)
    out=args.out.resolve()
    out.mkdir(parents=True,exist_ok=True)
    pack=digest(exe.with_suffix('.pck'))
    results=out/'summary.json'
    data=json.loads(results.read_text(encoding='utf8')) if results.exists() else {}
    if data.get('pack')!=pack:data={'pack':pack,'tests':{}}
    tests=data['tests']
    names=args.only or list(CHOICES)
    for name in names:
        if not args.force and tests.get(name,{}).get('ok'):continue
        tests[name]=capture(name,exe,out,args.force,args.device)
        data['passed']=sum(t['ok'] for t in tests.values())
        data['images']=sum(t['images'] for t in tests.values())
        results.write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf8')
    print('VISUAL',data['passed'],'/',len(tests),'frames',data['images'],flush=True)
    if any(not tests[k]['ok'] for k in names):raise SystemExit(1)


if __name__=='__main__':run()
