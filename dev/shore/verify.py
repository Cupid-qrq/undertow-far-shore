"""Release-level tests with one scratch folder per case.

Example from the project root
  python -X utf8 dev/shore/verify.py --app build/windows/UNDERTOW.exe --stress
  python -X utf8 dev/shore/verify.py --app build/windows/UNDERTOW.exe --only petrel recital
"""
from __future__ import annotations
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from types import SimpleNamespace
from hashlib import sha256
import argparse, json, time, os, sys
from suite import plan, case, root

GROUPS = ("campaign","harmonics","collect","patrol","sessions","equipment","embark","return","dive",
          "controls","screening","rescue","petrel","recital")
LABELS = ("连续战役","共鸣与委托强化","章节收集","四站巡航","任务交互与重试","装备与目标",
          "白鹭号","返航与回信","鲸眠港","配音、键位、摄影与图鉴","观景台与过场","逐浪救援","潮刃与双携三携","燕回")


def digest(p):
    h=sha256()
    with open(p,'rb') as source:
        while data:=source.read(1024*1024):h.update(data)
    return h.hexdigest()


def write(report,data):
    tmp=report.with_suffix('.partial')
    tmp.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
    tmp.replace(report)


def main():
    p=argparse.ArgumentParser()
    p.add_argument('--app',type=Path)
    p.add_argument('--jobs',type=int,default=3)
    p.add_argument('--rate',type=int,default=90)
    p.add_argument('--timeout',type=int,default=600)
    p.add_argument('--out',default='final')
    p.add_argument('--only',nargs='+',choices=GROUPS)
    p.add_argument('--stress',action='store_true',help='Also test the animation state machine at 30, 60, 120 and 165 Hz')
    flags=p.parse_args()
    app=flags.app.resolve(strict=True) if flags.app else None
    dest=root/'qa'/'shore'/flags.out
    dest.mkdir(parents=True,exist_ok=True)
    jobs=[]
    groups=[]
    labels={}
    def queue(key,label,tests,rate):
        groups.append(key)
        labels[key]=label
        opts=SimpleNamespace(app=app,suite=flags.out+'/'+key,rate=rate,timeout=flags.timeout)
        for test in tests:jobs.append((key,opts,test))
    for group,label in zip(GROUPS,LABELS):
        if flags.only and group not in flags.only:continue
        tests=plan(SimpleNamespace(selection=group,chapters=range(6)))
        assert tests and len(set(t[0] for t in tests))==len(tests)
        queue(group,label,tests,flags.rate)
    if flags.stress:
        for rate in (30,60,120,165):
            queue('hz%d'%rate,'切刀动作 · %d Hz'%rate,[
                ("storm","mode=blade chapter=4 camp=1 holdout three","OUTFIT PASS"),
                ("street","mode=blade chapter=1 camp=2 holdout","OUTFIT PASS"),
                ("deep","mode=blade diving","PETREL PASS")],rate)
    info=dict(app=app.name if app else 'editor',rate=flags.rate,total=len(jobs),groups=groups,passed=0,failures=[])
    if app:
        info['binary']=digest(app)
        info['pack']=digest(app.with_suffix('.pck'))
        print("PCK",info['pack'],flush=True)
    print(len(groups),'groups,',len(jobs),'cases',flush=True)
    base=time.monotonic()
    rows={key:[] for key in groups}
    with ThreadPoolExecutor(max_workers=flags.jobs) as pool:
        future={pool.submit(case,opt,test):(key,opt,test) for key,opt,test in jobs}
        for finished in as_completed(future):
            key,opt,test=future[finished]
            try:
                data=finished.result()
            except Exception as exc:
                data={'case':test[0],'args':test[1],'ok':False,'problems':[repr(exc)]}
            data['hz']=opt.rate
            rows[key].append(data)
            if data['ok']:info['passed']+=1
            else:info['failures'].append(key+'/'+test[0])
            rows[key].sort(key=lambda x:x['case'])
            write(dest/key/'results.json',rows[key])
            write(dest/'summary.json',info)
    info['time_s']=round(time.monotonic()-base,2)
    info['report']={}
    lines=['# 远岸流程回归','',
           '使用自动输入和独立测试存档。每个进程必须正常返回并输出用例的完成标记。引擎警告、脚本异常和关卡卡死标记均计入失败。','',
           '本页记录无画面逻辑测试。实机渲染、音频和帧时间另行检查。','',
           '|分组|测试数|通过|结果|','|---|---:|---:|---|']
    for group in groups:
        v=rows[group]
        count=sum(bool(x['ok']) for x in v)
        info['report'][group]={'tests':len(v),'ok':count}
        lines+=['|%s|%d|%d|[逐项记录](%s/results.json)|'%(labels[group],len(v),count,group)]
    lines+=['','共有 %d 项通过，执行了 %d 项。'%(info['passed'],len(jobs))]
    if 'pack' in info:lines+=['','资源包 SHA-256 为 '+info['pack']+'。']
    (dest/'SUMMARY.md').write_text('\n'.join(lines)+'\n',encoding='utf8')
    write(dest/'summary.json',info)
    print(info['passed'],'/',info['total'],'failed',info['failures'],flush=True)
    if info['failures'] or info['total']!=info['passed']:return 1
    return 0


if __name__=='__main__':sys.exit(main())
