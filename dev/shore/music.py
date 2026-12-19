"""UNDERTOW — Far Shore • full score. No premade songs or MIDI sequences.
A bar is (bass degree, melody as beat : scale-degree : length triples).
Zero is the tonic. Phrases are not harmonically transposed when the bass moves.
Two cameras on the same arrangement: coastline and action. Both stay in time.
"""
from instrument import BASE, Cue, CACHE, OUT, RATE, rms, write, F32, sf, put, np, json, math
import sys
from dataclasses import dataclass

AEOLIAN=(0,2,3,5,7,8,10)
DORIAN=(0,2,3,5,7,9,10)
IONIAN=(0,2,4,5,7,9,11)
MIXO=(0,2,4,5,7,9,10)
@dataclass
class Chart:
    title:str
    key:int
    scale:tuple
    bpm:int
    bars:int
    meter:int
    changes:list
    leads:list
    voice:tuple
    def pitch(self,d):
        return self.key+(d//7)*12+self.scale[d%7]
    def bass(self,n):
        q=self.changes[n%len(self.changes)]
        while self.pitch(q)>46:q-=7
        while self.pitch(q)<34:q+=7
        return q


# The two falling fourths are a call from the cutter. The same notes that open
# the title are answered across the last four bars of the final chapter.
CALL=[
    '0:4:1.48 1.5:2:.48 2:1:.92 3:0:1',
    '0:-3:2.9 3:1:.47 3.5:2:.5',
    '0:4:1.81 2:7:.88 3:8:.78',
    '0:6:2.6 2.75:4:.72 3.5:2:.46',
    '0:3:.96 1:4:1.48 2.5:3:.48 3:2:.96',
    '0:1:1.68 1.75:0:.65 2.5:-1:1.38',
    '0:0:2.84 3:1:.83',
    '0:-3:2.08',
    '.5:2:1 1.5:4:.47 2:7:1.56 3.5:8:.41',
    '0:9:2.6 2.75:8:.66 3.5:7:.43',
    '0:6:1.25 1.5:4:1.4 3:2:.45 3.5:3:.4',
    '0:4:3.58',
    '0:3:1.49 1.5:4:1.41 3:7:.93',
    '0:6:1.67 1.75:4:.71 2.5:2:.41 3:1:.94',
    '0:0:3.2',
    '2:-3:1.61'
]
LIGHT=[
    '.5:2:.76 1.5:4:.45 2:7:1.4 3.5:8:.4','0:6:.92 1:4:1.28 2.5:2:.49 3:1:.89',
    '0:0:1.42 1.5:1:.46 2:2:1.72','0:-3:2.69 3.5:0:.41',
    '0:3:.77 1:4:.38 1.5:7:1.3 3:6:.93','0:4:2.3 2.5:2:.41 3:0:.89',
    '0:1:1 1:2:.948 2:4:1.82','0:1:2.5 3:2:.4 3.5:4:.41',
    '0:7:1.7 2:8:.82 3:9:.82','0:8:.92 1:7:.92 2:4:1.7',
    '0:3:.79 1:1:.39 1.5:0:1.2 3:1:.89','0:2:2.2 2.5:4:1.3',
    '0:7:2.8 3:6:.83','0:4:1.62 1.75:2:.61 2.5:1:1.29',
    '0:0:2.31 2.5:-3:.47 3:1:.83','0:0:2.54'
]
MARKET=[
    '.75:4:.6 1.5:7:.46 2:9:.41 2.5:8:.39 3:7:.65','0:4:.93 1.5:2:.36 2:4:.95 3.5:2:.31',
    '0:3:.78 .8:4:.68 1.56:7:1.07 3:4:.73','0:1:1.52 2.5:2:.71 3.25:4:.71',
    '0:7:.38 .5:8:.34 1:9:.87 2.5:8:.44 3:7:.84','0:6:1.73 2:4:.69 2.75:2:.68 3.5:4:.38',
    '0:1:.93 1:2:.31 1.5:1:.28 2:0:1.5','1.5:-3:.63 2.25:0:.72 3:2:.88',
    '0:4:.83 1.5:7:.68 2.25:8:.68 3:9:.83','0:11:1.88 2:9:.41 2.5:8:.47 3:7:.84',
    '0:6:.45 .75:4:.62 1.5:2:.47 2:4:1.29','0:3:.9 1.5:2:.44 2:1:1.79',
    '0:2:.48 .5:3:.44 1:4:.92 2.5:7:.46 3:6:.9','0:4:1.61 2:1:.71 2.75:2:.71 3.5:1:.39',
    '0:0:.95 1.5:1:.62 2.25:2:.22 2.5:1:.28 3:0:.67','0:-3:1.37'
]
RAIL=[
    '0:4:1.44 1.5:2:.42 2:4:1.81','0:7:2.73 3:6:.88','0:4:.92 1.5:2:.38 2:0:1.8','0:1:2.31 3:2:.95',
    '0:3:1 1:4:.4 1.5:7:1.33 3:8:.89','0:9:1.77 2:8:.96 3:7:.92','0:6:2.73 3:4:.91','0:1:3.1',
    '0:7:2.17 2.5:8:.4 3:9:.91','0:11:1.84 2:9:.94 3:8:.9','0:7:1.82 2:4:.66 2.75:2:.64 3.5:4:.41','0:6:2.75',
    '0:4:1.27 1.5:2:.42 2:1:.92 3:0:.94','0:-3:2.39 2.5:1:.91 3.5:2:.41','0:4:2.72 3:1:.94','0:0:3.33'
]
GREEN=[
    '0:4:1.4 1.5:2:.4 2:1:.88','0:0:1.74 2:-3:.92','0:0:.84 1:2:.36 1.5:4:.41 2:7:.93','0:6:2.42',
    '.5:3:.41 1:4:.93 2:7:.91','0:9:.94 1:8:.46 1.5:7:.38 2:4:.88','0:3:.88 1:1:.86 2:2:.78','0:0:2.44',
    '0:7:1.72 2:4:.91','0:6:.89 1:7:.45 1.5:8:1.21','0:9:1.74 2:11:.94','0:9:1.41 1.5:8:.42 2:7:.91',
    '0:6:1.46 1.5:4:.47 2:2:.97','0:3:1.4 1.5:2:.41 2:1:.91','0:2:.89 1:4:1.64','0:0:2.37'
]
ICE=[
    '0:11:2.7 3:8:.81','0:7:2.54','1:6:1.81 3:4:.77','0:2:2.8',
    '2:3:1.75','0:4:1.5 1.5:7:.47 2:8:1.77','0:6:2.66 3:4:.86','0:1:2.',
    '0:7:2.6 3:8:.91','0:9:3.41','0:11:1.45 1.5:9:.4 2:8:1.71','0:7:2.6',
    '0:4:1.41 1.5:2:.41 2:1:.87 3:0:.93','0:-3:3.18','2:1:.95 3:2:.94','0:0:2.52'
]

BLUE=[
    '0:0:2.62','1:4:1.19 2.5:3:.39','0:2:1.41 1.5:1:.41 2:0:.88','0:-3:2.43',
    '.5:1:.441 1:2:.92 2:4:.87','0:7:2.26 2.5:8:.39','0:9:1.37 1.5:7:.417 2:6:.827','0:4:2.7',
    '0:7:2.173 2.5:4:.34','0:6:1.37 1.5:4:1.36','0:3:.87 1:4:.92 2:2:.87','0:1:2.27',
    '.5:2:1.36 2:4:.93','0:0:1.83 2:-1:.83','0:-3:2.57','2:0:.81'
]
MAPLE=[
    '.5:4:.317 1:4:.73 2:7:1.36 3.5:8:.379','0:9:.68 .75:8:.22 1:7:1.1 2.5:4:.677 3.25:2:.58',
    '0:4:1.31 1.5:2:.31 2:0:.98 3:1:.72','0:2:2.27 2.5:1:.42 3:0:.81',
    '0:0:.68 .75:1:.22 1:2:.981 2.5:0:.417 3:4:.85','0:7:1.371 1.5:8:.398 2:7:1.311',
    '0:4:.47 .5:5:.31 1:4:.74 2:2:.413 2.5:1:.41 3:0:.91','0:-3:2.36 3:2:.82',
    '0:4:.813 1:7:.761 2:8:1.61','0:9:1.13 1.5:11:.36 2:9:1.72',
    '0:7:1.71 2:6:.834 3:4:.91','0:2:2.14 2.5:4:.36 3:7:.363 3.5:8:.41',
    '0:9:2.251 2.5:8:.39 3:7:.83','0:4:.811 1:7:.833 2:4:.817 3:2:.841',
    '0:1:1.45 1.5:0:1.3 3:-1:.813','0:0:2.432'
]
BRASS=[
    '0:0:.461 .75:0:.493 1.5:2:.411 2:1:1.63','0:0:1.41 1.5:-1:.42 2:-3:1.41',
    '0:2:.461 .75:2:.493 1.5:4:.41 2:3:1.43','0:2:1.42 1.5:1:.41 2:0:1.62',
    '0:4:1.17 1.5:3:.46 2:2:1.21 3.5:1:.38','0:0:1.77 2:-3:.71 3:0:.71',
    '0:1:1.36 1.5:4:.41 2:6:.91 3:4:.711','0:7:2.41',
    '0:7:1.31 1.5:9:.416 2:8:1.731','0:7:1.69 2:6:.91 3:4:.89',
    '0:6:.44 .75:6:.37 1.5:7:.37 2:4:1.53','0:3:1.213 1.5:2:.39 2:1:1.7',
    '0:4:1.33 1.5:2:.41 2:1:.84 3:0:.87','0:-3:1.511 2:-1:.91 3:0:.63',
    '0:1:.678 1:2:.622 2:1:.67 3:-1:.71','0:0:2.76'
]

SCORES=[
 Chart('燃灯屿 / 灯塔的收件人',62,DORIAN,88,32,4,[0,5,2,6,3,0,6,4,5,2,6,0,3,5,6,0],LIGHT,('harp','flute','violin','piano')),
 Chart('浮灯市 / 今夜不打烊',57,AEOLIAN,116,40,4,[0,2,3,4,5,6,0,0,5,2,6,3,5,6,0,4],MARKET,('zither','wood','flute','zither','piano')),
 Chart('蓝线快车 / 末班车',64,AEOLIAN,136,48,4,[0,5,2,6,3,5,6,4,5,6,0,2,3,5,6,0],RAIL,('pluck','violin','horn','piano','violin','harp')),
 Chart('苔庭 / 种子保管人',60,IONIAN,92,40,3,[0,5,3,4,1,5,3,0,3,4,5,2,1,3,4,0],GREEN,('reed','harp','violin','flute','reed')),
 Chart('凝海天文台 / 未曾点到的名字',59,AEOLIAN,76,32,4,[0,3,5,0,3,5,6,4,0,5,3,2,0,5,6,0],ICE,('glass','viola','piano','bell')),
 Chart('天海之间 / 十七年后，收到',62,AEOLIAN,99,40,4,[0,5,2,6,3,5,6,4,0,5,6,2,3,6,0,4],CALL,('piano','violin','horn','flute','violin')),
 Chart('逆潮 / 远岸',62,AEOLIAN,72,32,4,[0,5,2,6,3,6,0,4,5,2,6,0,3,5,6,0],CALL,('piano','horn','violin','piano')),
 Chart('白鹭号 / 等船的人',62,IONIAN,74,24,4,[0,5,3,4,1,4,0,5,3,4,5,2,1,4,0,0],CALL,('piano','reed','piano')),
 Chart('重返海峡 / 第七道浪',59,DORIAN,142,48,4,[0,0,6,5,3,5,6,4,0,3,5,6,0,5,6,0],RAIL,('motor','horn','zither','violin','flute','violin')),
 Chart('鲸眠港 / 蓝色回音',57,DORIAN,68,40,3,[0,0,3,4,2,3,6,0,2,5,3,6,2,3,4,0],BLUE,('harp','flute','glass','violin','piano')),
 Chart('朱弦观 / 林中信使',62,MIXO,108,40,4,[0,6,4,0,3,5,6,4,0,5,2,4,3,6,4,0],MAPLE,('zither','reed','flute','violin','zither')),
 Chart('残阳熔炉 / 逐日',60,AEOLIAN,124,48,4,[0,0,5,3,6,5,4,0,5,3,6,4,3,2,4,0],BRASS,('motor','horn','viola','violin','horn','piano'))
]
def register(n,low,high):
    while n<low:n+=12
    while n>high:n-=12
    return n
def theme(c,i,chart,b,root):
    group,bar=divmod(b,8)
    m=chart.meter
    t=b*m
    kind=chart.voice[group]
    line=chart.leads[b%len(chart.leads)]
    if i==5 and b>=32:line=LIGHT[bar+8]
    if i==7 and group==2:line=LIGHT[bar]
    if i==8 and group in (1,4):line=MARKET[8+bar]
    for f in line.split():
        pos,deg,duration=f.split(':')
        p=t+float(pos)
        d=int(deg)
        length=float(duration)
        n=chart.pitch(d)
        dynamic=.74+.29*math.sin((bar+.8)*math.pi/8)+.09*math.cos(p*3.14)
        primary=kind
        if kind in ('flute','horn','reed') and length<.57:primary='harp' if i!=1 else 'zither'
        if kind in ('horn','viola'):n-=12
        if kind in ('bell','glass','wood'):n+=12
        if kind in ('violin','harp') and group>=3 and n<68:n+=12
        pressure=int(group in (1,2,4) and length>1.14)
        vol=.48*dynamic
        if primary in ('piano','harp','wood','zither'):vol*=1.3
        if primary in ('glass','bell','flute','motor'):vol*=.38 if primary=='bell' else .64
        if primary in ('violin','viola','reed'):vol*=.774
        c.note(primary,p,n,length*(1.37 if primary in ('piano','harp','zither','glass') else 1.),vol,force=pressure)
        if length>=1.46 and group in (1,2,4,5):
            echo='violin' if i in [2,5,6] else ('bell' if i==4 else 'piano')
            c.note(echo,p+.037,register(n,76 if echo=='bell' else 60,90 if echo=='bell' else 82),
                   length*.964,.147,pan=.26,detune=.029)
        if primary=='zither' and .51<length<1.3 and (bar%3==1):
            c.note('zither',p-.125,n-2,.25,.14,pan=-.43)
        if i in (0,6) and length>2.01:
            c.note('bell',p+1.5,register(n,79,91),1.7,.036,pan=.47)


def outer_waters(i,action):
    sc=SCORES[i]
    stem=('tide_' if action else 'coast_')+str(i)
    c=Cue(stem,sc.bpm,sc.bars,sc.meter,2180+i+31*int(action),.023 if i==10 else .0)
    m=sc.meter
    print(stem,sc.title,flush=True)
    for bar in range(sc.bars):
        g,j=divmod(bar,8)
        start=bar*m
        low=sc.bass(bar)
        n=lambda k:sc.pitch(low+k)
        drive=.71+.27*math.sin((j+.42)*.393)+.18*int(g in (1,2,4))
        if not action:
            theme(c,i,sc,bar,n(0))
            c.note("cello" if i==10 else "sub",start,n(0),m*.953,.21*drive,pan=.17)
            for r,h in enumerate((4,9,14)):
                pos=register(n(h),48+r*4,61+r*5)
                hold='trill' if i==11 and r==2 and j in (3,7) else ('veil' if i!=11 else 'tape')
                c.note(hold,start-.511+.033*r,pos,m+1.18,.143*drive,pan=(r-1)*.417)
            if i==9:
                # Widen a descending pair of semiquavers into a canonic reply.
                for delta,k in ((.0,7),(1.,11),(1.5,16),(2.,14),(2.5,11)):
                    if j%2 and delta==1.5:continue
                    c.note('harp',start+delta,n(k),2.34,(.369 if delta==0. else .219)*drive,pan=-.4+delta*.286)
                if j in (1,5,7):
                    c.note('glass',start+1.77,register(n(9),71,84),2.34,.133,pan=.39,send=.85)
                if j in (2,4) and g:
                    c.note("cello",start+.16,register(n(7),43,54),m*1.84,.31,pan=.164)
                c.note('sine',start,n(0),m,.161*drive)
                if j==6:c.drum('chimes',start+2.,.064,g%4,pan=-.43)
            if i==10:
                for u,k in ((0.,4),(.5,7),(1.5,9),(2.25,11),(3.25,7)):
                    c.note('zither',start+u,n(k)+(12 if u>2. else 0),1.26,.187*drive,pan=-.43)
                for u in (.0,2.):c.note('pizz',start+u,n(0 if u<1. else 4),.674,.36)
                for u in (1.,3.5):c.drum('box',start+u,.081,j%3,pan=.57)
                if j in (1,5):c.drum("chimes",start+2.91,.071,j%4,pan=.39)
                if g>0:c.note('viola',start+.0,n(7),3.83,.118,pan=.073)
            if i==11:
                for k in range(8):
                    if k==7 and j%2:continue
                    c.note('pluck',start+k*.5,n([0,7,4,2,0,4,7,6][k]),.44,.186*drive,pan=.24*math.sin(k*1.77))
                if j in (0,3,5):
                    c.note("lowbrass",start,n(0),1.81,.186,pan=-.31)
                if g>=1:
                    c.note("viola",start+.72,register(n(4),52,62),1.98,.129,pan=.41)
                c.drum("bass",start,.153,j%3)
                c.drum("metal",start+2.76,.064,j%4,-2.,-.13)
        else:
            # A separate stream contains only the live action orchestration.
            c.note("sine",start,n(0)-12 if n(0)>39 else n(0),m*.946,.26)
            if i==9:
                for j0 in range(6):
                    u=j0*.5
                    c.note("ost",start+u,n([7,11,9,4,11,9][j0]),.351,(.34 if j0%3==0 else .184)*drive,pan=(-1)**j0*.32)
                for k,u in enumerate((0.,1.,1.5,2.5)):
                    c.drum("giant",start+u,(.596 if u==0. else .332)*drive,k%3,-2.,.211*(-1)**k)
                c.drum("kick",start,.516)
                c.drum("snare",start+1.5,.24)
                if j in (2,5,7):c.drum("metal",start+1.,.067,1,-3.,-.37)
            if i==10:
                for k,u in enumerate((0.,.75,1.,1.5,2.,2.5,3.,3.75)):
                    power=.467 if k in (0,4) else .239
                    c.drum("skin",start+u,power,(bar+k)%4,pan=.34*(-1)**k)
                    if k in (1,3,5,7):c.drum('rim',start+u,.16,k%5,-1.,-.29)
                    if k<7:c.note("chop",start+u,register(n([0,4,7,9][k%4]),57,71),.334,.19*drive,pan=.27)
                c.drum("giant",start,.632,bar%3)
                c.drum("tenor",start+2.,.46,j%6,pan=-.237)
                if j%2==1:
                    for k in range(3):c.drum('hat',start+3.+k/3.,.114)
            if i==11:
                for h in range(16):
                    if h in (0,3,6,8,11,12,14):
                        c.note('motor',start+h/4.,n(7 if h in (3,11) else 0),.362,.29*drive,force=1)
                        c.drum("tenor",start+h/4.,.22,j%6,pan=.37*math.cos(h))
                    c.drum("hat",start+h/4.,.117 if h%2 else .062,1 if h==15 else 0,pan=-.37)
                for h in ([.0,1.,2.,3.] if not j%2 else [.0,.75,1.5,2.5,3.]):
                    c.drum("kick",start+h,.661,1)
                for h in [1.,3.]:c.drum("snare",start+h,.326)
                c.drum("giant",start,.647,2,-4.)
                if j%2==0:c.note("shortbrass",start,n(4),.79,.266,pan=.319)
            if j in (3,7):
                for h in range(4):
                    c.drum("tenor",start+m-1.+h*.25,.136+h*.049,(h+g)%5,-1.6,.261*math.cos(h))
    return c.finish(.156 if action else .142,(2.63 if action else [4.87,3.14,2.61][i-9]),.107 if action else .227,.75,13610)


def coast(i):
    if i>=9:return outer_waters(i,False)
    sc=SCORES[i]
    name='coast_%d'%i
    c=Cue(name,sc.bpm,sc.bars,sc.meter,411+i,.048 if i==1 else (.017 if i==3 else 0.))
    m=sc.meter
    print(name,sc.title,flush=True)
    for b in range(sc.bars):
        g,j=divmod(b,8)
        t=b*m
        d=sc.bass(b)
        pitch=lambda degree:sc.pitch(d+degree)
        r=pitch(0)
        last=b==sc.bars-1
        swell=.7+.21*math.sin((j+.3)*math.pi/8)+.15*(g in (1,2,4))
        rest=last or (j==7 and g%2==1)
        l=m*.81 if rest else m
        dark=i in (4,5,6)
        # Pin one low centre, then vary the voicing and the orchestral seat.
        if (i not in (1,2,8) or g%2==0) and not last:
            c.note('sub' if dark or i in (3,7) else 'cello',t,r,l,.169*swell,pan=.04)
        if i in [0,1,2,4,5,6,8]:
            c.note('sine',t,r if r<42 else r-12,l,.21*swell,send=.04)
        if i==7:
            c.note('piano',t,r+12,m*1.07,.44,pan=-.18)
        if i!=8:
            for ix,k in enumerate([4,9,14 if j%4!=2 else 11]):
                n=register(pitch(k),48+ix*5,63+ix*6)
                instrument='veil' if i not in (1,2) else 'tape'
                if ix==1 and g not in (0,3) and i in (0,3,4,5,6,7):instrument='viola'
                if i==7 and ix==2 and g!=1:continue
                c.note(instrument,t-.73+.08*ix,n,l+1.47,.122*swell,[.48,-.34,.071][ix],send=.46)
        if g>=1 and not rest:
            side='viola' if i in (2,6) else ('cello' if i!=4 else 'trill')
            c.note(side,t+.03,register(pitch(7 if j%2==0 else 4),63 if side=='trill' else 44,80 if side=='trill' else 64),
                   m*.972,.128*swell,pan=.41)
        if i in [0,5,6,7]:
            kind='harp' if i in (0,5) else 'piano'
            for a,deg,vol in [(0,0,.361),(1,4,.269),(1.5,9,.211),(2.5,11,.183),(3.5,9,.14)]:
                if a>=l-.04 or (j%3==1 and a==1.5) or (j%2==0 and a==3.5):continue
                c.note(kind,t+a,pitch(deg)+(12 if i==0 and a>1 else 0),2.56 if a==0 else 1.59,vol,pan=.24,force=0)
            if b%4==2 or (g in (2,3) and j%2==0):
                n=register(pitch(2 if j<5 else 4),45,59)
                c.note('cello',t+.126,n,3.64,.196,pan=.387)
            if i==5 and j in (0,3,5):
                c.drum('bass',t,.154,3)
                c.drum('skin',t+2.5,.091,2)
        elif i==1:
            for q in (.0,1.5,2.75):
                c.note('pizz',t+q,r+(0 if q==.0 else 12),.744,.331 if q<=.01 else .23,.18)
            for x,k in ((.0,4),(.75,9),(1.5,11),(2.5,9),(3.25,14)):
                if j%2 and x==.75:continue
                c.note('wood' if g%2==0 else 'harp',t+x,register(pitch(k),52,72),.78,.226,-.337)
            for h in range(4):
                c.drum('hat',t+h+.5,.063 if h%2 else .088,1 if h==3 else 0,0,-.24)
                if h in [1,3]:c.drum('box',t+h,.115,h,0,.26)
            if g in (1,2,4) and not rest:
                for x in [0,1.75,2.5]:c.drum('kick',t+x,.277)
                c.drum('rim',t+3,.093,1,0.,.115)
        elif i in (2,8):
            for h in range(8):
                n=register(pitch([0,7,4,9,0,7,4,2][h]),39,58)
                if last and h>3:break
                c.note('motor' if i==8 else 'pluck',t+h/2,n,.392,.192 if h%2 else .271,(h%3-1)*.17)
                if h%2:c.drum('hat',t+h/2,.088,0,0.,.35)
            if j>=3 or g%2==1:
                c.drum('kick',t,.327)
                c.drum('kick',t+2.5,.21)
                c.drum('rim',t+2.,.118,2)
            if b%4==3:c.note('air',t+2,0,3.72,.098,pan=.42)
        elif i==3:
            for h,k in enumerate([0,7,9,11,14,9]):
                if rest and h>=3:break
                c.note('pizz' if h==0 else 'harp',t+h*.5,pitch(k),1.344,.38 if h==0 else .216,pan=.23)
            if b%2==0:
                c.note('wood',t+1.,pitch(9),1.41,.231,-.23)
                c.note('wood',t+2.,pitch(11),1.31,.21,-.29)
            if g in (2,3,4):
                c.note('viola',t+1.,pitch(9),1.85,.146,-.35)
                c.note('violin',t+1.,pitch(14),1.85,.122,-.52)
        elif i==4:
            if b%2==0:
                for q,k in [(.0,7),(.5,9),(1.5,15),(2.,16)]:
                    c.note('piano',t+q,pitch(k),3.,.216 if q else .391,pan=-.233)
            if j in (0,2,3,6):
                c.note('trill',t-.18,register(pitch(11),62,84),4.,.067,.47)
                c.note('air',t+1.61,0,5.2,.08,.17)
            if j==6:c.drum('metal',t-.68,.044,3,0,-.39)
        if j==7 and not last:
            c.note('swell',t+m-1.98,0,2.025,.118 if dark else .073,pan=.03)
            if i in (0,3,4,7):c.drum('chimes',t+m-.54,.048,g%6,0.,-.41)
        if i==6 and g in [1,2] and j in (0,2,5):
            c.drum('bass',t,.223,0)
            c.drum('giant',t+2,.17,2)
        theme(c,i,sc,b,d)
    return c.finish(.138 if i!=6 else .152,4.21 if i in (4,5,6) else (2.23 if i in (1,2,8) else 3.25),
                    .30 if i in (1,4) else .213,.75,high=14400)


def ocean(i):
    if i>=9:return outer_waters(i,True)
    sc=SCORES[i]
    name='tide_%d'%i
    print(name,sc.title,flush=True)
    c=Cue(name,sc.bpm,sc.bars,sc.meter,573+i,.036 if i==1 else 0.)
    m=sc.meter
    for b in range(sc.bars):
        t=m*b
        g,j=divmod(b,8)
        d=sc.bass(b)
        pitch=lambda k:sc.pitch(d+k)
        root=pitch(0)
        low=root if root<40 else root-12
        if low<27:low+=12
        tension= [1.,.91,.97,.85,1.,.9,1.,.98][j]
        if g==2 and j in (0,1):tension=.61
        half= (b==sc.bars-1) or (j==7 and g%2)
        if i in [0,3,4,5]:
            # Antiphonal string groups. Meter is the regulator in the ark.
            ranks=[0,7,4,7,2,4,0,4,2,7,4,7]
            n=6 if i==3 else (12 if i==4 else 8)
            for k in range(n):
                a=t+k*m/n
                deg=ranks[(k+(4 if b%4==3 else 0))%12]
                accent=(k%3==0 if i in (3,4) else k%4 in (0,3))
                if half and k>n*.64:break
                if k%2 and j==0 and g==2:continue
                cell=register(pitch(deg),40,58)
                viol=register(pitch(deg+7),61,77)
                vol=(.343 if accent else .22)*tension
                if k%2==0 or g!=2:
                    c.note('chop',a,cell,.71 if i==0 else .499,vol,.353,send=.234)
                if (k+1)%3 or g!=0:
                    c.note('ost',a,viol,.32,vol*(.647 if k%2 else .494),-.411,send=.41)
            c.note('motor' if i==5 else 'sine',t,low,m*.963,.341*tension)
            if j in (0,2,4,6):
                c.note('lowbrass',t-.03,register(pitch(0),35,53),1.41,.278,force=1)
                c.note('horn',t+.028,register(pitch(4),45,67),m-.54,.212,-.35,0)
            if i in (4,5) and j in (1,3,5,7) and g>=1:
                c.note('trill',t-.23,register(pitch(7),64,78),m*.94,.143,-.316)
            if i==5 and j in (3,5,6):
                for pos,h in [(0,0),(1.5,2),(3.,4)]:
                    c.note('shortbrass',t+pos,register(pitch(h),43,65),.61,.196,-.21)
        if i in [1,2,8]:
            broken=[0,7,0,4,0,7,2,4] if i==1 else [0,0,7,0,0,4,7,4]
            for k in range(8):
                if half and k>=5:break
                offset=.5*k
                if i==1 and k in (1,5):offset-=.25
                vol=.288 if k%2 else .342
                n=register(pitch(broken[k]),31,47)
                c.note('motor',t+offset,n,.448,vol*tension,force=1 if i==8 else 0)
                if k in (0,3,6) or (i==8 and g in (3,4)):
                    c.note('chop',t+offset,n+12,.58,.229*tension,.27)
                if k in (1,4,7) or i==2:
                    c.note('ost',t+offset,register(pitch(broken[k]),62,78),.357,.128*tension,-.28)
            if j%2==0 and g!=2:
                c.note('lowbrass',t,register(root,36,55),.674,.226,force=1)
                c.note('trill',t,register(pitch(4),65,83),2.81,.093)
            if i==2 and j in (0,4,6):
                for a in (0.,.75,1.5,2.5):
                    c.note('shortbrass',t+a,register(pitch(7 if a else 0),45,62),.64,.173,-.25)
            if i==8:
                for k,h in enumerate([0,4,7,9,7,4,2,4]):
                    c.note('tape',t+(.25+k*.5),register(pitch(h),49,65),.59,.181,pan=.164)
        if j==0:
            c.drum('crash',t,.097 if g!=2 else .068,1 if g==1 else 2,0,.36)
            c.drum('bass',t,.655,0,-2.)
        if j==7:
            c.note('swell',t+m-2.,0,2.,.219,pan=-.27)
        if i==0:
            beat=[0.,1.5,2.25,3.] if b%2==0 else [0.,.75,2.,2.75,3.5]
            for k,h in enumerate(beat):
                c.drum('giant' if k%2==0 else 'skin',t+h,.587 if k==0 else .41,(k+b)%3,-3 if k==0 else -1.,.11*(-1)**k)
            c.drum('kick',t,.497)
            c.drum('tenor',t+2.,.391,b%5,-2.,-.15)
            if b%2:c.drum('snare',t+2.,.177)
        if i==1:
            for h in [0,1.5,2.66,3.5] if j%2==1 else [0,.75,2.5]:
                c.drum('kick',t+h,.67 if h==0 else .443)
            for h in (1,3):
                c.drum('rim',t+h,.359,h%2,-2.,-.13)
                c.drum('snare',t+h+.03,.23)
            for k in range(8):
                c.drum('hat',t+k*.5,.146 if k%2 else .073,1 if k==7 else 0,0.,-.3)
                if k in [1,4,7]:c.drum('box',t+k*.5,.19,(b+k)%4,1.,.327)
        if i in (2,8):
            for h in ([.0,.75,2.5,3.75] if j%2 else [.0,1.5,2.75]) if i==2 else (.0,1.,2.,3.):
                c.drum('kick',t+h,.683,int(i==8))
                c.drum('giant',t+h,.291,b%3,-2.,-.13)
            for h in (1,3):
                c.drum('snare',t+h,.426)
                c.drum('rim',t+h+.006,.24,2,2.,.16)
            for k in range(16):
                if (k%2==1 and b%4 in (0,1)) or (half and k>11):continue
                c.drum('hat',t+k*.25,.192 if k%4==2 else (.087 if k%2==0 else .052),1 if k%4==2 and g>=2 else 0,0.,-.41 if k%2 else .237)
            if j in (3,7):c.drum('metal',t+3.5,.172,11,-2.,-.3)
            if j in (1,2,5,6):c.drum('snare',t+3.75,.119)
        if i==3:
            c.drum('giant',t,.621,b%3,-3.)
            c.drum('kick',t,.411)
            for h in (1.,1.5,2.5):
                c.drum('skin',t+h,.385 if h==1. else .274,(b+int(h))%4,1.,.21)
            if b%2:c.drum('tenor',t+2,.433,1,-2.,-.21)
            for k in (1,3,4):c.drum('box',t+k/2.,.12,b%3,-3.,-.311)
        if i==4:
            for k,h in enumerate((0.,4/3.,2.,10/3.)):
                if h>3. and b%2:continue
                c.drum('giant',t+h,.664 if k==0 else .431,b%3,-4. if k==0 else -.5,.22*(-1)**k)
                if k==2:c.drum('snare',t+h,.272)
            for k in range(6):c.drum('hat',t+k*2/3,.086,0,0.,-.23)
            c.drum('metal',t+2.,.064,3,-4.,.351)
            if j%2:c.drum('bass',t+2.67,.381,2,-1.)
        if i==5:
            for k,h in enumerate([0,1.5,2.25,3.5] if b%2 else [0,.75,1.5,2.5,3.]):
                c.drum('giant',t+h,.618 if k==0 else .423,(b+k)%3,-4. if k==0 else -1.,.16*(-1)**k)
                c.drum('tenor',t+h+.021,.34,(b+k)%6,0.,.26*(-1)**(k+1))
            for h in (0.,2.5):c.drum('kick',t+h,.498)
            c.drum('rim',t+2.,.273,2,-3.)
            c.drum('snare',t+2.,.259)
            if j in (0,4,6):c.drum('metal',t,.082,2,0.,-.31)
        if j in (3,7):
            for k in range(4 if j==3 else 6):
                c.drum('tenor',t+m-1.+k/(4. if j==3 else 6.),.174+.046*k,(b+k)%6,-.5*k,.23*math.cos(k))
    return c.finish(.163,2.26 if i not in (4,5) else 3.57,.089,.75,14800)


def inspect():
    # Check actual Vorbis output with the decoder. Same length, no flatline,
    # discontinuity below a maximum derivative inside the file, adequate headroom.
    manifest=[]
    for i,sc in enumerate(SCORES):
        sizes=[]
        rows=[]
        for key in (['coast_%d'%i,'tide_%d'%i] if i not in (6,7) else ['coast_%d'%i]):
            x,r=sf.read(OUT/(key+'.ogg'),dtype='float32',always_2d=True)
            assert r==RATE and x.shape[1]==2
            sizes.append(len(x))
            hop=RATE//4
            v=np.asarray([rms(x[k:k+hop]) for k in range(0,len(x)-hop,hop)])
            jump=float(max(abs(x[0]-x[-1])))
            row={'name':key,'samples':len(x),'seconds':round(len(x)/RATE,5),'peak':float(abs(x).max()),'rms':rms(x),'min_quarter_second_rms':float(v.min()),'seam_step':jump,'max_step':float(abs(np.diff(x,axis=0)).max())}
            assert row['peak']<1.0 and row['min_quarter_second_rms']>.001 and jump<row['max_step'],row
            rows.append(row)
        assert min(sizes)==max(sizes)==round(sc.meter*60.*sc.bars*RATE/sc.bpm)
        manifest.append({'cue':sc.title,'bpm':sc.bpm,'meter':sc.meter,'bars':sc.bars,'files':rows})
    out=BASE/'qa/shore/metrics'
    out.mkdir(parents=True,exist_ok=True)
    (out/'score.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf8')
    print('CHECKED',sum(len(r['files']) for r in manifest),'score stems across',round(sum(r['files'][0]['seconds'] for r in manifest),2),'seconds of cues')


if __name__=='__main__':
    from instrument import BASE
    args=sys.argv[1:]
    if not args:args=['all']
    for arg in args:
        if arg=='check':inspect()
        elif arg in ['all','coast','tide']:
            for i in range(len(SCORES)):
                if arg!='tide':coast(i)
                if arg!='coast' and i not in (6,7):ocean(i)
            if arg=='all':inspect()
        else:(ocean if arg.startswith('t') else coast)(int(arg[1:]))
