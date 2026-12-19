"""A second reading in continuity using only original, synthetic reference takes."""
from lines import production,QA
from pathlib import Path
import json

REFERENCES={
 'kid':['blue/s17--2--01','first/memory_00--01','blue/o14--0--01'],
 'dad':['cast/o07--Uncle_Fu--01','blue/o07--0--01','first/w13--01'],
 'min':['cast/o01--Serena--01','first/d04--01','cast/b03--Serena--01'],
 'egret':['first/b11--02','first/h01--02','first/b05--02'],
 'line':['blue/w17--0--02','blue/l09--0--01'],
 'frost':['blue/o12--0--01','blue/s07--0--02'],
 'guard':['blue/memory_08--0--02','first/o08--01'],
 'ferry':['first/r03--01','first/r01--01'],
 'lamp':['blue/memory_03--0--01','cast/r13--Eric--01'],
 'warden':['blue/z17--0--01','blue/z17--0--02'],
 'ark':['blue/o10--0--01','blue/memory_10--0--01'],
 'cook':['first/w02--01','first/memory_04--02'],
 'fair':['first/w07--01','first/d37--02'],
 'post':['blue/d34--0--02','first/d06--01']
}
FASTER=set('o02 w13 z11 l12 s13 s19 b04 b09 b12 b13 p16 p17 p19 p20 p21 alarm more p1 p2 l04 l07 l08 l13 l14 w08 h09 r07 v01 v02 v03 v04 v05 v06'.split())
WARM=set('h01 h03 w04 o09 b05 b08 b11 b16 d06 d17 h05 h06 h07 h12 h14 s21 e01 e24 z05 z03 d03 d04 d05 b03 r22 home o05'.split())
FIRST='o04 o02 o15 o16 o06 b04 b12 d19 z11 w12 w11 s17 z20 b06 d06 r13 memory_04 z14 s08 w17 r07 v02 o03 b07 h12 o09 d38 v04 h09 v01 w08 b09 r22 w13'.split()
READINGS={'o04':'爸把我抱上船，自己又走了回去。','o06':'爸，鱼灯怎么游到天上去啦？','v02':'近潮！',
          'd06':'鲸眠港，水上邮局，今天照常营业！','r07':'放跳板！灯崽，跟我走！',
          'z11':'搜救队出发！还有三条船没靠岸！','b04':'小心脚下，搬运机醒了！',
          'd38':'小满，钥匙在邮筒底下，回来开门的时候，轻点儿啊。'}


def build():
    script=production()
    sheet=[]
    for k in FIRST+[s for s in script if s not in FIRST]:
        r=script[k]
        if r.part not in REFERENCES:continue
        refs=REFERENCES[r.part]
        idx=0
        if r.part in ('min','dad','egret'):
            if k in FASTER or r.group=='action':idx=2
            elif r.part=='dad' or k in WARM:idx=1
        if r.part=='kid' and k in ('z20','w12','o14','b06','memory_05'):idx=1
        if r.part=='ferry' and k in ('r01','r09','r15'):idx=1
        anchor=refs[idx]
        if anchor.split('/')[-1].split('--')[0]==k:anchor=refs[(idx+1)%len(refs)]
        path=QA/(anchor+'.json')
        assert path.is_file(),path
        meta=json.loads(path.read_text(encoding='utf8'))
        assert meta['role']==r.role and meta['written'],(k,r.role,path)
        sheet.append(dict(key=k,temperature=.81,top_p=.96,reference=anchor+'.wav',spoken=READINGS.get(k,r.spoken())))
    return sheet


if __name__=='__main__':
    speech=build()
    (QA/'ensemble.json').write_text(json.dumps(speech,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
    print(len(speech),'takes')
