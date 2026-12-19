"""The production script. IDs remain stable across spoken takes, saves and subtitles."""
from __future__ import annotations
from dataclasses import dataclass
from pathlib import Path
import json
import re

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
QA = ROOT / 'qa/shore/adr'
BANK = ROOT / '.tools/qwen-ad'
DIRECTOR = HERE / 'direction.psv'
BOOK = ROOT / 'game/shore/story/logbook.gd'
LEGACY = ROOT / 'game/src/story.gd'
WAVES = ROOT / 'game/audio'
SPEAK = re.compile(r'"([abslwezgpvhdor]\d\d)"\s*:\s*\[\s*"(.+?)",\s*"(.+?)"\s*\]')
ORIGINAL = re.compile(r'"(\w+)": \["(.+?)", "(.+?)"\]')
# The radio caller on the school ferry, the night market vendor and the
# submerged post office all used to be listed as public-address recordings.
CAST = {
    '林小满': 'min', '小满 · 十二岁': 'kid', '林川': 'dad', '白鹭': 'egret',
    '录潮人': 'warden', '灯匠': 'lamp', '档案管理员': 'ark', '车站广播': 'line',
    '夜市广播': 'fair', '天文台': 'frost', '茶馆老板': 'tea', '渡轮船员': 'ferry',
    '邮递员': 'post', '面摊老板': 'cook', '列车员': 'guard'
}
RENAME = {
    **dict.fromkeys(('r01','r03','r09','r15','r22'), '渡轮船员'),
    **dict.fromkeys(('d06','d34'), '邮递员'),
    **dict.fromkeys(('w02','memory_04'), '面摊老板'),
    **dict.fromkeys(('o08','memory_08','s08'), '列车员')
}
# A fixed role description is followed by the situation on each individual cue.
PROFILES = {
    'min': ('Serena','二十九岁的女船长，中等偏低的清亮女声，自然普通话，真实的日常对白。'),
    'kid': ('Ono_Anna','十二岁中国小女孩，稚嫩明亮的童声，纯正普通话，像在和爸爸说悄悄话。'),
    'dad': ('Uncle_Fu','四十多岁的父亲，温厚有磁性的男中音，自然普通话，生活化的电影对白。'),
    'egret': ('Vivian','年轻的女领航员，清晰利落的普通话，像在耳机里和老搭档说话。'),
    'warden': ('Ryan','低沉厚重的成年男声，清晰标准的中文普通话，孤独的守夜人。'),
    'lamp': ('Dylan','中年手艺人，带点儿烟火气的男声，朴实亲切。'),
    'ark': ('Sohee','女档案员，成熟内敛的女中音，流利标准的普通话。'),
    'line': ('Serena','末班车的广播员，正规、亲切的普通话，吐字清楚。'),
    'fair': ('Eric','街坊里最会活跃气氛的年轻男主持，活泼有笑意，烟火气十足。'),
    'frost': ('Aiden','年轻的男观测员，清晰流利的中文普通话，声音干净、沉稳。'),
    'tea': ('Uncle_Fu','一位六十岁茶馆老板，低沉沙哑，有岁月感，随和的口语。'),
    'ferry': ('Dylan','三十多岁的男船员，在大风里用电台喊话，普通话，真实的现场感。'),
    'post': ('Vivian','女邮递员，亲和爽朗，清晰的普通话，像在招呼认识多年的街坊。'),
    'cook': ('Eric','街头面摊老板，热情麻利，市井味十足的语气。'),
    'guard': ('Aiden','年轻男乘务员，认真亲切的标准中文普通话。')
}
# Orthography for the actor only. Keep place names and logbook spelling intact.
READINGS = {
    '灯仔':'灯崽', '雪鸮':'雪枭', '长庚台':'常庚台',
}
FAST = set('b04 b09 b12 b13 w09 l04 l07 l08 l13 l14 l15 a08 a09 a10 s06 s19 z11 z16 d13 d25 d26 p16 p17 p19 p20 p21 r01 r05 r07 r08 r11 r14 r17 r18 r20 h08 h09 h10 v01 v02 v03 v04 v05 v06 alarm more rising boss p1 p2'.split())
PERSONAL = set('o01 o02 o03 o04 o05 o06 o07 o11 o13 o14 o15 o16 b03 b06 b07 b14 w05 w11 w12 w13 w14 l16 a13 a16 s13 s14 s16 s17 s18 s20 s21 z04 z05 z10 z12 z17 z18 z20 z21 z22 e03 e04 e11 e13 e14 e22 e23 e24 d11 d18 d21 d27 d28 d29 d31 d32 d33 h11 h12 echo1 echo2 echo3 truth log1 log2 final secret home'.split())
MEMORY = 'memory_'


def table(name,source):
    raw = re.split(r'const\s+'+name+r'\s*=\s*',source,maxsplit=1)[1]
    return json.JSONDecoder().raw_decode(re.sub(r',\s*]',']',raw))[0]


def existing(book=BOOK, legacy=LEGACY):
    source=book.read_text(encoding='utf8')
    radio={k:(actor,text) for k,actor,text in SPEAK.findall(source)}
    names=table('MEMORY_CAST',source)
    for i,rec in enumerate(table('MEMORIES',source)):
        radio[f'memory_{i:02}']=(names[i],rec[2])
    old={k:(actor,text) for k,actor,text in ORIGINAL.findall(legacy.read_text(encoding='utf8'))}
    assert len(radio)==269 and len(old)==30 and not radio.keys()&old.keys()
    return radio,old


@dataclass(frozen=True)
class Line:
    key: str
    role: str
    text: str
    note: str
    classic: bool

    @property
    def part(self):
        return CAST[self.role]

    @property
    def scene(self):
        if self.classic:return '前传'
        if self.key.startswith(MEMORY):return '遗音'
        return dict(o='开场',b='燃灯屿',w='浮灯市',l='蓝线快车',a='苔庭',s='凝海天文台',
                    z='天海之间',e='回信',h='白鹭号',v='共鸣',d='鲸眠港',r='逐浪救援',p='巡航委托')[self.key[0]]

    def spoken(self):
        s=self.text
        for term,sound in READINGS.items():s=s.replace(term,sound)
        return s

    @property
    def group(self):
        if self.key in FAST:return 'action'
        if self.key in PERSONAL or self.key.startswith(MEMORY):return 'close'
        return 'talk'

    @property
    def space(self):
        if self.key.startswith(MEMORY):return 'tape'
        if self.part in ['line','fair','ark'] or self.key=='d06':return 'pa'
        if self.part in ['ferry','frost'] or self.key in ('r13','l12','z11','s13','s08'):return 'receiver'
        if self.part=='egret':return 'intercom'
        if self.part=='warden':return 'vault'
        if self.part=='kid' and self.key in ('b06','s17'):return 'letter'
        if self.part=='dad' and (self.classic or self.key in ('b15','e22','d36','d38')):return 'letter'
        if self.key in ('o01','o03','o04','o05','o14','o15','o16','z20','z21','z22'):return 'intimate'
        if self.key in ('w11','w12','w13','o02','o06','o07','w02','r14'):return 'street'
        return 'near'


def production():
    radio,old=existing()
    source={**radio,**old}
    data={}
    for i,line in enumerate(DIRECTOR.read_text(encoding='utf8').splitlines(),1):
        key,note,text=line.split('|')
        assert key in source and key not in data and text and note, (i,line)
        assert all(mark not in text for mark in ['"','\\','\n','|'])
        name=RENAME.get(key,source[key][0])
        assert name in CAST,(key,name)
        data[key]=Line(key,name,text,note,key in old)
    assert set(data)==set(source),set(source)^set(data)
    return {k:data[k] for k in source}


def captions():
    data=production()
    book=BOOK.read_text(encoding='utf8')
    before=table('MEMORIES',book)
    after=table('MEMORY_CAST',book)
    for i,record in enumerate(before):
        cur=data[f'memory_{i:02}']
        after[i]=cur.role
        book=book.replace('"'+record[2]+'"','"'+cur.text+'"',1)
    book=re.sub(r'const MEMORY_CAST=\[.*?\]',lambda _:'const MEMORY_CAST='+json.dumps(after,ensure_ascii=False,separators=(',',':')),book)
    def replace(m):
        code=m[1]
        line=data[code]
        return m[0].replace('"'+m[3]+'"','"'+line.text+'"').replace('"'+m[2]+'"','"'+line.role+'"')
    book=SPEAK.sub(replace,book)
    old=ORIGINAL.sub(replace,LEGACY.read_text(encoding='utf8'))
    BOOK.write_text(book,encoding='utf8',newline='\n')
    LEGACY.write_text(old,encoding='utf8',newline='\n')
    a,b=existing()
    assert {**a,**b}=={k:(l.role,l.text) for k,l in data.items()}


if __name__=='__main__':
    import argparse,collections
    p=argparse.ArgumentParser()
    p.add_argument('--apply',action='store_true')
    args=p.parse_args()
    data=production()
    if args.apply:captions()
    print('LINES',len(data),collections.Counter(r.role for r in data.values()))
    print('ROOMS',collections.Counter(r.space for r in data.values()))
    print('SCENES',collections.Counter(r.scene for r in data.values()))
