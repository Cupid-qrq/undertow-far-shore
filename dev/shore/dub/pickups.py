"""Help a dialogue editor shortlist takes. Selection can always be changed by ear."""
from __future__ import annotations
import argparse, csv, math, json
from collections import defaultdict
from pathlib import Path
import numpy as np
from lines import HERE,QA,FAST,PERSONAL,PROFILES,production


def load(f):
    return json.loads(f.read_text(encoding='utf8'))


def save(f,items):
    f.write_text(json.dumps(items,ensure_ascii=False,indent=1)+'\n',encoding='utf8')


def rank(r,take):
    # Short interjections have less reliable pitch, rate and ASR.
    # The numbers only set listening order. Use the human override file for edits.
    s=take['qc']
    cps=s['cps']; duration=s['seconds']
    pace=4.88 if r.group=='action' else 3.97 if r.group=='close' else 4.55
    if r.part in ('warden','tea','dad'):pace-=.24
    cost=s['syllables']*1.46+s['per']*2.43
    if s['chars']>=6:
        cost+=abs(math.log(cps/pace))*.97
        cost+=max(.0,3.03-cps)*1.43+max(.0,cps-6.52)*1.67
        cost+=max(.0,.84-s['cast_score'])*1.88
        cost+=max(.0,4.-s['span'])*.182
        cost+=max(.0,s['span']-18.)*.074
    centre={'egret':226.,'min':216.,'kid':294.,'dad':125.}.get(r.part)
    if centre:
        h=s['hertz']
        # Discourage abrupt changes of register. A shout is allowed to sit
        # above the character's normal range, a whisper below it.
        if r.group=='action':centre*=1.212
        if r.group=='close':centre*=.964
        if h>0.:
            dist=abs(12.*math.log2(h/centre))
            penalty=.065 if r.part=='dad' else .235
            cost+=penalty*min(9.,max(0.,dist-2.964))
            if r.part in ('min','egret') and h>351:cost+=1.53
        if s['chars']>=6:
            cost+=max(0.,.842-s['cast_score'])*2.55
            cost+=max(0.,.675-s['anchor'])*3.47
        if take.get('engine','').endswith('Base') and s['anchor']>.64:cost-=.087
    if s['lead']>.47 or s['tail']>.88:cost+=.65
    if take['ceiling'] or duration>12 or s['voiced']<=5 or duration<.293:cost+=8
    if r.key in ('o01','o02','o03','o04','o05','o06','o07','o14','o15','o16'):
        goal={'o01':3.94,'o02':2.27,'o03':2.62,'o04':4.26,'o05':2.8,
              'o06':3.,'o07':3.37,'o14':3.61,'o15':2.49,'o16':3.38}[r.key]
        cost+=max(.0,duration-goal)*.97
    return round(cost,4)


def choose(folders,manifest,skip_existing=False):
    script=production()
    casting=load(HERE/'cast.json') if (HERE/'cast.json').exists() else {}
    pool=defaultdict(list)
    means=defaultdict(list)
    for folder in folders:
        directory=QA/folder
        stats=load(directory/'index.json')
        vectors=np.load(directory/'vectors.npz',allow_pickle=False)
        for stem,row in stats.items():
            line=script[row['key']]
            t=load(directory/(stem+'.json'))
            entry=casting.get(line.part,{})
            if line.text!=t['text'] or t['role']!=line.role:continue
            if entry.get('actor_only') and t['speaker']!=entry['speaker'] and not t['engine'].endswith('Base'):continue
            if 'sessions' in entry and folder not in entry['sessions']:continue
            t['raw']=folder+'/'+stem+'.wav'
            t['qc']=row
            t['vector']=vectors[stem]
            pool[line.key].append(t)
            if row['seconds']>=1.125 and row['per']<=.15:
                means[line.part].append(t['vector'])
    for part,vec in means.items():
        v=np.mean(vec,axis=0)
        means[part]=v/max(1.e-7,np.linalg.norm(v))
    pivots=load(HERE/'pivots.json') if (HERE/'pivots.json').exists() else {}
    anchors={}
    for part,group in pivots.items():
        samples=[]
        for tag in group:
            scene,index=tag.split('/')
            v=QA/scene/'analysis'/(index+'.npy')
            if v.is_file():samples.append(np.load(v,allow_pickle=False))
        if samples:
            v=np.mean(samples,axis=0)
            anchors[part]=v/max(np.linalg.norm(v),.0001)
    for k,items in pool.items():
        line=script[k]
        for t in items:
            q=t['qc']
            v=t['vector']
            q['cast_score']=round(float(v@means[line.part]),4) if line.part in means else 0.
            q['anchor']=round(float(v@anchors[line.part]),4) if line.part in anchors else q['cast_score']
            t['rank']=rank(line,t)
        items.sort(key=lambda t:t['rank'])
    selected=load(manifest) if manifest.exists() and skip_existing else {}
    manual=load(HERE/'edits.json') if (HERE/'edits.json').exists() else {}
    for k in script:
        if k in manual:selected[k]=manual[k]
        elif k not in selected and k in pool:selected[k]=pool[k][0]['raw']
    save(manifest,selected)
    flags=[]
    with (QA/'shortlist.tsv').open('w',encoding='utf-8-sig',newline='') as f:
        out=csv.writer(f,delimiter='\t')
        out.writerow(('ID','角色','候选','分值','音节差异','相似','音高','跨度','时长','语速','识别','目标','导演提示','近似基准'))
        for k,line in script.items():
            for t in pool.get(k,[]):
                s=t['qc']
                out.writerow([k,line.role,t['raw'],t['rank'],s['syllables'],s['cast_score'],s['hertz'],s['span'],s['seconds'],s['cps'],s['heard'],line.text,line.note,s['anchor']])
            if k not in pool:continue
            if pool[k][0]['rank']>=1.44 and k not in manual:flags.append(k)
    print('SELECTION',len(selected),'of',len(script),'FROM',sum(map(len,pool.values())),'by ear',len(manual))
    print('CHECK',len(flags),' '.join(flags))
    save(QA/'check.json',flags)


if __name__=='__main__':
    cli=argparse.ArgumentParser()
    cli.add_argument('folders',nargs='+')
    cli.add_argument('--plan',type=Path,default=HERE/'approved.json')
    cli.add_argument('--keep',action='store_true')
    a=cli.parse_args()
    choose(a.folders,a.plan,a.keep)
