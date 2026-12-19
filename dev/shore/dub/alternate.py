"""Supplemental reads: action cues at conversation volume and family continuity."""
from lines import production,QA
from collections import Counter
import json

CAST={
 'egret':('plain/b12--03','first/b01--02','first/b08--01','first/b11--02','first/b02--01'),
 'min':('plain/a10--03','cast/b03--Serena--01','first/d04--01','cast/o01--Serena--01','first/h02--02'),
 'dad':('first/w13--01','cast/o07--Uncle_Fu--01','first/b15--02','blue/o07--0--01','blue/w11--0--02'),
 'kid':('first/s17--02','first/memory_00--01','first/o14--02','blue/s17--2--01','blue/z20--1--02'),
 'warden':('blue/z17--0--01','blue/z17--0--02'),
 'frost':('blue/s07--0--01','blue/o12--0--01'),
 'line':('blue/w17--0--01','blue/l09--0--01'),
 'guard':('blue/memory_08--0--02','first/o08--01'),
 'ark':('blue/o10--0--01','blue/memory_10--0--02'),
 'post':('blue/d34--0--02','first/d06--02'),
 'ferry':('first/r01--01','first/r03--01')
}
SCENES={
 0:'b04 b09 b12 b13 l07 l08 l13 l14 l15 w09 w18 s19 a08 a09 a10 z16 h08 h09 d13 d25 d26 p12 p16 p17 p19 p20 p21 r07 r08 r11 r18 r20 v01 v02 v03 v04 v05 v06 alarm more rising boss p1 p2 hall left right deep deep2 o02 w13 z11 l12 s13 o06 o11 b06 z04 z08 d35 e04 e14 e23 memory_00 memory_17 w17 l01 l09 l17 memory_07 o08 s08 o10 a14 a17 memory_10 d06 r22 s07 memory_13 z14 z19',
 1:'b04 b09 b12 b13 l07 l08 d25 d26 p06 p19 h08 h09 h13 v01 v02 v04 v05 v06 l04 l10 d04 d29 p02 s02 alarm quiet more rising boss p1 p2 left right o02 o15 o16 b15 w11 s16 s18 d38 z11 memory_15 memory_16 log0 log1 log2 echo1 echo2 echo3 final secret e22 o06 o11 w12 s17 z20 z22 memory_05 z14 z19',
 2:'b01 b02 b11 b16 d01 d08 d19 h01 h03 h12 h13 p15 p24 r18 r24 s12 s15 e02 e21 quiet exit truth core home d39 b03 l06 p18 w19 d27 o02 o07 o15 o16 w11 s16 s18 memory_02 memory_06 memory_12 memory_15 echo1 echo2 log1 log2 e22 secret final b06 s17 z08 z20 w12 memory_05',
 3:'o03 o04 o05 b07 w14 s14 e11 h02 v06 log1 log2 w11 s18 z11 d38 e22',
 4:'o01 o03 o04 o05 d27 w14 z21 e24 r23 l16 b07 b14 d11 s11 h12 exit s15 s21 o15 o16 e22 echo3 final memory_15 memory_16 o14 b06 w12 z20'
}
PHRASE={
 'o04':'爸把我抱上船。自己，又走了回去。','v02':'进潮！','v05':'鲸歌！撑住！','d06':'鲸眠港水上邮局。今天照常营业！',
 'b04':'小心脚下！搬运机醒了！','b12':'护卫撑起屏障了，顺着蓝线找过去！','b09':'前面桥断了，朝金环放潮索！',
 'r07':'放跳板！灯崽，跟我走！','r14':'听见了，风这么大，您也当心点！','l08':'前面，黄杆跳，红杆蹲，稳住！',
 'd38':'小满，钥匙在邮筒底下。回来开门的时候轻点儿啊。',
 'w11':'小满，今天这场电影，爸爸只能陪你看到这儿了。','log1':'我把一段声音，留在了环里。每来一次潮，它就往外走一点。',
 'o02':'小满，船来了！','d39':'鲸的歌声能传很远。比所有的邮船都远。','s19':'星图下面有封信，寄往明天的。小满，快接住！'
}

def build():
    score=production()
    jobs=[]
    for variant,keys in SCENES.items():
        for k in keys.split():
            r=score[k]
            if r.part not in CAST:continue
            refs=CAST[r.part]
            base=refs[variant%len(refs)]
            if base.split('/')[-1].split('--')[0]==k:continue
            path=QA/(base+'.json')
            j=json.loads(path.read_text(encoding='utf8'))
            assert j['role']==r.role,(j['key'],k,r.part)
            jobs.append(dict(key=k,name=k+'-'+str(variant),reference=base+'.wav',
                             spoken=PHRASE.get(k,r.spoken()) if variant%2==0 else r.spoken(),
                             temperature=[.853,.785,.88,.865,.776][variant]))
    return jobs


if __name__=='__main__':
    jobs=build()
    assert len({j['name'] for j in jobs})==len(jobs)
    print(len(jobs),len({j['key'] for j in jobs}))
    (QA/'alternate.json').write_text(json.dumps(jobs,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
