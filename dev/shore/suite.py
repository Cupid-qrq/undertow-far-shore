"""Drive end-to-end checks through the public input loop of the game.

The test paths never use the campaign's saved data. Every run writes a distinct
engine log to an isolated workspace directory. A final marker is mandatory.
"""
from __future__ import annotations
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor,as_completed
import argparse,subprocess,sys,re,time,json,os
root=Path(__file__).resolve().parents[2]
engine=root/".tools/engine/Godot_v4.5.1-stable_win64_console.exe"


def case(opt,case):
    name,args,needle=case
    output=root/'qa'/'shore'/opt.suite/name
    output.mkdir(parents=True,exist_ok=True)
    log=output/'sim.log'
    command=[str(opt.app or engine)]
    if not opt.app:command+=['--path',str(root/'game')]
    command+=['--headless','--fixed-fps',str(opt.rate),'--quit-after','162000',
              '--log-file',str(output/'engine.log'),'--','farcheck','dir='+str(output)]
    command+=args.split()
    started=time.perf_counter()
    with open(log,'wb') as stream:
        try:
            p=subprocess.run(command,stdout=stream,stderr=subprocess.STDOUT,cwd=root,timeout=opt.timeout,
                             creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0))
            rc=p.returncode
        except subprocess.TimeoutExpired:rc=124
    # The non-console release template uses --log-file as its primary output.
    text=log.read_text(encoding="utf8",errors="replace")
    if not text.strip() or not "ATLAS BOOT" in text:
        text=(output/'engine.log').read_text(encoding="utf8",errors="replace")
        log.write_text(text,encoding="utf8")
    bad=[l for l in text.splitlines() if re.search(r'ERROR:|WARNING:|^FAIL |^BLOCK |^DIVERSION |FATAL|CRASH|Assertion failed',l)]
    complete=re.findall(needle,text)
    success=rc==0 and bool(complete) and not bad
    row={"case":name,"args":args,"return":rc,"ok":success,"duration":round(time.perf_counter()-started,2),
         "markers":len(complete),"problems":bad[:4],"items":re.findall(r'^FOUND (\d+) ',text,re.M),
         "arrival":[s.split(" campaign=")[0] for s in text.splitlines() if s.startswith('ARRIVAL ')]}
    print("OK" if success else "FAIL",name,row["duration"],"s",row["items"],row["problems"],flush=True)
    return row


def plan(opt):
    clear="FAR SHORE CLEAR errors=0"
    tests=[]
    if opt.selection=="recital":
        tests+=[("ribbon%d"%i,"mode=dance chapter=%d"%i+(" panel" if i==0 else ""),"PAPER PASS") for i in range(3)]
        tests+=[("letgo","mode=dance chapter=1 free","PAPER PASS"),("mistime","mode=dance chapter=2 slip","PAPER PASS")]
    if opt.selection=="petrel":
        tests+=[("switch","mode=blade chapter=1 camp=2","PETREL PASS"),
                ("pair","mode=blade chapter=0 holdout","OUTFIT PASS"),
                ("trio","mode=blade chapter=1 camp=2 holdout three","OUTFIT PASS"),
                ("submerged","mode=blade diving","PETREL PASS"),
                ("deck","mode=blade deck","PETREL PASS"),
                ("duel","mode=duel chapter=0 camp=1","DUEL PASS")]
    if opt.selection=="rescue":
        tests+=[("strait","mode=convoy mix resonate hard","CHANNEL PASS"),
                ("rejoin","mode=convoy mix restore hull","CHANNEL PASS"),
                ("outbound","mode=convoy camp=4 hard gear=3 resonate","CHANNEL PASS"),
                ("storm","mode=convoy camp=5 casualty gear=2 retries=1","CHANNEL PASS")]
    if opt.selection=="screening":
        tests+=[("vista","mode=vista chapter=10 audio","VISTA PASS"),
                ("skippable","mode=opening skip","SCREEN PASS last=5"),
                ("opening","mode=opening audio","SCREEN PASS last=5")]
    if opt.selection=="dive":
        tests+=[("ferry","mode=dive order=012 mix resonate miss","DIVE PASS"),
                ("stamps","mode=dive order=210 mix stamps hard","DIVE PASS"),
                ("current","mode=dive order=120 gear=2 easy gentle","DIVE PASS"),
                ("lantern","mode=dive camp=3 gear=5 hard stand","DIVE PASS")]
    if opt.selection=="controls":
        tests+=[("dub","mode=dub","DUB PASS lines=299"),("controls","mode=controls","CONTROL PASS"),("museum","mode=study","SURVEY PASS"),("camera","mode=portraits chapter=0","CAMERA PASS")]
    if opt.selection=="collect":
        tests+=[("item%d"%i,"chapter=%d mix logs retries=1"%i,clear) for i in opt.chapters]
    if opt.selection=="campaign":
        tests+=[("linked","chapter=0 full mix retries=2 rotate",clear),
                ("horizon","chapter=0 full mix hard human retries=3 relic=1",clear),
                ("cassette","chapter=0 full mix logs retries=2","ending=4"),
                ("letters","mode=letters","LETTERS PASS")]
    if opt.selection=="harmonics":
        tests+=[("talent%d"%i, f"mode=patrol map={i%3} type={(i+1)%3} weather={i} gear={i} chips={i},{6+i},{10+i} resonate","PATROL CASE PASS") for i in range(6)]
        tests+=[("waves","mode=patrol code=33659 hard mix resonate","PATROL PASS"),
                ("active","chapter=0 full hard mix rotate resonate retries=3",clear)]
    if opt.selection=="patrol":
        tests+=[("strand","mode=patrol code=28913 mix easy","PATROL PASS"),
                ("inshore","mode=patrol code=23187 mix relic=1","PATROL PASS"),
                ("abyss","mode=patrol code=73693 hard mix relic=2 human","PATROL PASS"),
                ("boss","mode=patrol map=3 stage=3 chips=1,2,5 weather=5 mix","PATROL PASS")]
    if opt.selection=="embark":
        tests+=[("ship","mode=ship wall audio","EGRET PASS"),
                ("range","mode=ship only-range","EGRET PASS"),
                ("bridge","mode=ship bridge","PATROL CONSOLE PASS"),
                ("pod","mode=ship lookout","POD PASS"),
                ("stand","mode=patrol map=0 type=0 stand cancel chips=4,6,2 weather=1 mix","PATROL CASE PASS")]
    if opt.selection=="return":
        tests+=[("replay","chapter=0 mode=visit mix logs retries=1","RETURN TRIP PASS"),
                ("close","chapter=5 mode=visit between mix logs retries=1","RETURN TRIP PASS"),
                ("letters","mode=letters","LETTERS PASS")]
    if opt.selection=="equipment":
        tests+=[("gear%d"%i,"gear=%d chapter=1 camp=2 test-light"%i,"LIGHT PASS") for i in range(6)]
    if opt.selection=="sessions":
        tests+=[("night","chapter=1 camp=2 mix hard","LIGHT 2"),
                ("ignore","chapter=2 camp=2 ignore mix","GANTRY 2 .*?result=false"),
                ("flood","chapter=3 camp=2 mix east hard","VALVE 0 mask=3"),
                ("cold","chapter=4 camp=1 mix east hard miss","ALIGNED 2 .*?tries=1"),
                ("puzzle","chapter=5 camp=2 mix easylock miss hard",clear),
                ("defeat","chapter=0 retries=1 mode=stand mix","RETRY 1")]
    return tests


def main():
    cfg=argparse.ArgumentParser()
    cfg.add_argument("selection",choices=["campaign","collect","equipment","sessions","return","patrol","embark","harmonics","controls","dive","screening","rescue","petrel","recital"])
    cfg.add_argument("--chapters",type=int,nargs="+",default=range(6))
    cfg.add_argument("--app",type=Path)
    cfg.add_argument("--suite",default="test")
    cfg.add_argument("--jobs",type=int,default=2)
    cfg.add_argument("--rate",type=int,default=90)
    cfg.add_argument("--timeout",type=int,default=540)
    opt=cfg.parse_args()
    if opt.app:opt.app=opt.app.resolve(strict=True)
    report=root/'qa'/'shore'/opt.suite
    report.mkdir(parents=True,exist_ok=True)
    rows=[]
    with ThreadPoolExecutor(max_workers=opt.jobs) as pool:
        pending=[pool.submit(case,opt,t) for t in plan(opt)]
        for done in as_completed(pending):
            rows.append(done.result())
            (report/'results.json').write_text(json.dumps(sorted(rows,key=lambda x:x['case']),ensure_ascii=False,indent=2),encoding='utf8')
    if not rows or any(not r['ok'] for r in rows):sys.exit(1)


if __name__=="__main__":main()
