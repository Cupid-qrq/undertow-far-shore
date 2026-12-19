"""The Far Shore field journal. Typeset a 16:9 illustrated edition from the
game, never from caches. Run after portrait.ps1, postcards.ps1 and stills.py.
All typography, outlines and navigation remain live PDF objects.
"""
from __future__ import annotations
from pathlib import Path
import sys,json,math,subprocess,shutil,os,hashlib
from PIL import Image
from reportlab import rl_config
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics as fonts
from reportlab.pdfbase.ttfonts import TTFont
from fontTools.ttLib import TTFont as FT
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools import subset
rl_config.useA85=0
ROOT=Path(__file__).resolve().parents[2]
SHORE=ROOT/'game/shore'
SRC=ROOT/'game/fonts'
WORK=ROOT/'tmp/pdfs'
TEMP=WORK/'frames'
SAVE=ROOT/'output/pdf'
QA=ROOT/'qa/shore'
PRESS=SAVE/'UNDERTOW-FieldJournal.pdf'
for p in (WORK,SAVE):p.mkdir(exist_ok=True,parents=True)
W,H=1280.,720.
INK='#0A1C21'
DEEP='#071318'
PAPER='#F4ECDC'
CREAM='#FFF5DA'
WHITE='#FFF9F0'
BRASS='#F7BD60'
RED='#FF562B'
MINT='#7AE3D7'
SLATE='#98ACA9'
SOFT='#3D5754'
FLOW='#112A2E'
METAL='#8A381E'
OCHRE='#C54A20'
SERIF="SCSerif"
SANS="SCText"
PEN="Brush"
NARROW="Tall"
TYPE="Fixed"
BOLD="Display"
PRINT="Song"
RUN="Ink"
BODY="Chalk"
MIXED="Festival"
GLOW="Neon"
SOURCES={**{x:ROOT/'.tools/typefiles'/('%s.ttf'%n) for x,n in
    [(PEN,'mashanzheng'),(PRINT,'zcoolxiaowei'),(RUN,'zhimangxing'),(BODY,'longcang'),(GLOW,'zcoolqingkehuangyou'),(MIXED,'zcoolkuaile'),(SERIF,'notoserifsc')]},
    SANS:SRC/'NotoSansSC.ttf',NARROW:SRC/'BarlowCondensed-SemiBold.ttf',BOLD:SRC/'BarlowCondensed-ExtraBold.ttf',TYPE:SRC/'SpaceMono-Bold.ttf'}
tables={}


def register():
    letters=set(Path(__file__).read_text(encoding='utf8')+'。、，？《》·——＋−×◎↑←→→°％’“”‘’'+''.join(chr(i) for i in range(32,127)))
    for name,file in SOURCES.items():
        if not file.is_file():
            raise RuntimeError(str(file)+' not found. Run dev/shore/lettering.py before making the print edition.')
        t=FT(file,recalcTimestamp=False)
        dest=WORK/(name+'.ttf')
        if name in [SERIF,SANS]:
            options=subset.Options()
            options.layout_features=[]
            options.name_IDs=[0,1,2,3,4,5,6,9,13,14]
            cut=subset.Subsetter(options=options)
            cut.populate(text=''.join(sorted(letters)))
            cut.subset(t)
            instantiateVariableFont(t,{'wght':677 if name==SERIF else 467},inplace=True)
            for r in t['name'].names:
                if r.nameID in [1,3,4,6]:r.string=('FarShore'+name).encode(r.getEncoding())
            t.save(dest)
            file=dest
        tables[name]=set(t.getBestCmap())
        fonts.registerFont(TTFont(name,str(file)))


def source(code):
    if isinstance(code,int):return QA/'postcards'/('%02d.jpg'%code)
    if isinstance(code,Path):return code
    if code.startswith('!'):return QA/(code[1:]+'.png')
    if code.startswith('$'):return QA/'plates'/(code[1:]+'.png')
    if code.startswith('@'):return TEMP/(code[1:]+'.jpg')
    if code.startswith('*'):return SHORE/'diegetic'/(code[1:]+'.png')
    if code.startswith('~'):return SHORE/'sky'/(code[1:]+'.png')
    return SHORE/'pictures'/(code+'.png')


def sizes(file):
    with Image.open(file) as f:return f.size


def color(hex0):return HexColor(hex0)


def sheet():
    art=['morrow','mayday','answer','seats','vigil','keepsakes','reliquary','sleeve',
         '*blue_ticket','*island_ink','*memory_reel','*seed_glass','*ward_shop','*whale_stamps','~garden_light','~midnight']
    cast=['$crew%d'%i for i in range(6)]+['$petrel%d'%i for i in range(8)]+['$item%d'%i for i in range(7)]+['$unit%02d'%i for i in range(16)]
    shots=['@'+p.stem for p in sorted(TEMP.glob('*.jpg'))]
    target=WORK/'selection.pdf'
    c=canvas.Canvas(str(target),pagesize=(1500,1000))
    for page in [art,cast[:20],cast[20:],shots[:20],shots[20:40],shots[40:]]:
        c.setFillColor(color(INK))
        c.rect(0,0,1500,1000,fill=1,stroke=0)
        for j,code in enumerate(page):
            file=source(code)
            x=5+(j%4)*375
            y=1000-200*(j//4+1)+27
            c.drawImage(str(file),x,y,365,169,preserveAspectRatio=True,mask='auto')
            c.setFillColor(color(CREAM))
            c.setFont('Courier',17)
            c.drawCentredString(x+183,y-19,code)
        c.showPage()
    c.save()
    subprocess.run(['pdftoppm','-jpeg','-scale-to','1314',str(target),str(WORK/'selection')],check=True,creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0))


class Journal:
    def __init__(self):
        self.doc=canvas.Canvas(str(PRESS),pagesize=(W,H),pageCompression=1,lang='zh-CN',invariant=1)
        c=self.doc
        c.setTitle('逆潮 · 远岸　航行手记')
        c.setAuthor('UNDERTOW  /  PELAGIC 07')
        c.setSubject('海上救助员林小满的六封来信、航线图像、机体档案与设计手稿')
        c.showOutline()
        self.page=0
        self.used=set()
        self.titles=[]
        self.fallbacks=set()
        self.rules=[]
        self.clipping=[]
    def rect(self,x,y,w,h,c,alpha=1):
        d=self.doc
        d.setFillColor(color(c))
        if alpha!=1:d.setFillAlpha(alpha)
        d.rect(x,H-y-h,w,h,fill=1,stroke=0)
        if alpha!=1:d.setFillAlpha(1)
    def line(self,x,y,x2,y2,c,width=1.,alpha=1.):
        d=self.doc
        d.setStrokeColor(color(c))
        d.setStrokeAlpha(alpha)
        d.setLineWidth(width)
        d.line(x,H-y,x2,H-y2)
        d.setStrokeAlpha(1.)
    def path(self,points,stroke,width=1.35,dash=False):
        c=self.doc
        c.saveState()
        p=c.beginPath()
        p.moveTo(points[0][0],H-points[0][1])
        for x,y in points[1:]:p.lineTo(x,H-y)
        c.setStrokeColor(color(stroke))
        c.setLineWidth(width)
        if dash:c.setDash(6,5)
        c.drawPath(p,fill=0,stroke=1)
        c.restoreState()
    def dot(self,x,y,r,c,outline=None,width=1,opacity=1):
        d=self.doc
        d.saveState()
        if outline:
            d.setStrokeColor(color(outline))
            d.setLineWidth(width)
        d.setFillColor(color(c or INK))
        d.setFillAlpha(opacity)
        d.setStrokeAlpha(opacity)
        d.circle(x,H-y,r,fill=int(bool(c)),stroke=int(bool(outline)))
        d.restoreState()
    def tx(self,x,y,text,size=24,font=SANS,ink=INK,space=0,align='l',limit=None,opacity=1):
        text=str(text)
        if not text:return 0.
        missing={s for s in text if ord(s) not in tables[font]}
        if missing:
            self.fallbacks.add((self.page,font,''.join(sorted(missing)),text[:14]))
            font=SERIF if font in (PEN,PRINT,RUN,SERIF) else SANS
            if not all(ord(s) in tables[font] for s in text):raise ValueError((text,missing))
        w=fonts.stringWidth(text,font,size)+space*(len(text)-1)
        if limit and w>limit:
            s=limit/w
            if s<.81:self.rules.append((self.page,text[:30],round(s,3)))
            size*=s
            space*=s
            w=limit
        if align=='r':x-=w
        if align=='c':x-=w*.5
        d=self.doc
        if x<-.01 or x+w>W+.01 or y>H:self.clipping.append((self.page,round(x),round(y),round(x+w),text))
        d.saveState()
        d.setFillColor(color(ink))
        d.setFillAlpha(opacity)
        a=d.beginText(x,H-y)
        a.setFont(font,size)
        a.setCharSpace(space)
        a.textOut(text)
        d.drawText(a)
        d.restoreState()
        return w
    def lines(self,x,y,lines,size=20,font=SANS,ink=INK,leading=33,limit=None):
        for i,line in enumerate(lines):self.tx(x,y+i*leading,line,size,font,ink,limit=limit)
    def art(self,code,x=0,y=0,w=W,h=H,ax=.5,ay=.5,fit=False):
        file=source(code)
        self.used.add(file)
        a,b=sizes(file)
        scale=(min if fit else max)(w/a,h/b)
        xx=x+(w-a*scale)*ax
        yy=y+(h-b*scale)*ay
        d=self.doc
        d.saveState()
        clip=d.beginPath()
        clip.rect(x,H-y-h,w,h)
        d.clipPath(clip,stroke=0)
        d.drawImage(str(file),xx,H-yy-b*scale,a*scale,b*scale,mask='auto')
        d.restoreState()
    def wash(self,x,y,w,h,c=DEEP,f=.75,t=.0,vertical=False):
        d=self.doc
        d.saveState()
        clip=d.beginPath()
        clip.rect(x,H-y-h,w,h)
        d.clipPath(clip,stroke=0)
        d.setBlendMode('Multiply')
        values=[]
        for j in range(17):
            s=j/16.
            alpha=f+(t-f)*s*s*(3.-2.*s)
            values.append(tuple((1.-alpha)+alpha*p for p in color(c).rgb()))
        d.linearGradient(x,H-y,x if vertical else x+w,H-y-h if vertical else H-y,values,extend=True)
        d.restoreState()
    def start(self,name,base=PAPER):
        if self.page:self.doc.showPage()
        self.page+=1
        self.rect(0,0,W,H,base)
        c=self.doc
        dest='leaf%02d'%self.page
        c.bookmarkPage(dest)
        c.addOutlineEntry('%02d   %s'%(self.page,name),dest,0,False)
        self.titles.append(name)
    def link(self,n,x,y,w,h):
        self.doc.linkRect('','leaf%02d'%n,(x,H-y-h,x+w,H-y),relative=0,thickness=0)
    def head(self,section,inverse=False,col=None,rule=True):
        ink=CREAM if inverse else INK
        self.rect(54,40,23,3,col or RED)
        self.tx(90,46,section,15,NARROW,ink,2.)
        self.tx(W-55,46,'UNDERTOW     /     '+('%02d'%self.page),14,TYPE,ink,1.42,'r')
        if rule:self.line(54,65,W-54,65,ink,.7,.34)
        self.link(2,W-264,18,235,45)
    def stamp(self,x,y,word='远岸',col=RED):
        self.rect(x,y,33,65,col)
        self.rect(x+3,y+3,27,59,CREAM)
        self.rect(x+4,y+4,25,57,col)
        for i,k in enumerate(word):self.tx(x+16.5,y+26+i*26,k,20,SERIF,CREAM,align='c')
    def caption(self,x,y,key,line,width=395,dark=False):
        self.tx(x,y,key,15,NARROW,BRASS if dark else OCHRE,2.07)
        self.tx(x,y+31,line,19,SERIF,CREAM if dark else INK,.47,limit=width)
    def finish(self):
        self.doc.showPage()
        self.doc.save()
        print('Journal',self.page,'pages',len(self.used),'images',PRESS.stat().st_size,'bytes')
        print('Fit',self.rules,'Font fallback',sorted(self.fallbacks),'Outside',self.clipping)
        (WORK/'layout.json').write_text(json.dumps(dict(pages=self.titles,images=len(self.used),clipping=self.clipping,fit=self.rules,fallbacks=sorted(self.fallbacks)),ensure_ascii=False,indent=2),encoding='utf8')
        if self.clipping:raise ValueError(self.clipping)


def cover(b):
    b.start('航行手记',INK)
    b.art('morrow')
    b.wash(0,0,709,H,DEEP,.53,0)
    b.rect(66,64,52,3,RED)
    b.tx(137,71,'P E L A G I C     /     F I E L D   E D I T I O N',16,NARROW,CREAM,1.09)
    b.art('current',51,174,442,211,fit=True)
    b.stamp(489,267)
    b.tx(75,422,'UNDERTOW',30,BOLD,CREAM,6.33)
    b.rect(300,411,51,2.3,RED)
    b.tx(367,421,'FAR SHORE',25,NARROW,CREAM,3.87)
    b.tx(74,562,'航行手记',42,SERIF,WHITE,8.1)
    b.tx(76,607,'沿 岸 图 像     /     人 物     /     机 体     /     声 音',16,SANS,MINT,.33)
    b.tx(76,669,'EGRET    07       +       SEA RESCUE DIVISION',14,TYPE,CREAM,1.23)
    b.link(2,0,0,W,H)
    b.start('目录')
    b.head('INDEX     /     A LETTER TO THE SEA')
    b.tx(53,155,'一封信的航线',57,SERIF,INK,1.22)
    b.tx(55,199,'点击篇名跳转。点击右上方页码回到这里。',18,SANS,SOFT)
    items=[(3,'小满与灯仔','THE CALL'),(5,'六个停靠点','THE COAST'),(11,'船和它的航道','THE EGRET'),(15,'机械生灵','FIELD GUIDE'),
           (19,'舷号与涂装','WORKSHOP'),(21,'潮刃与燕回','PETREL'),(24,'招牌、海报与邮票','PRINT ROOM'),(27,'听见一座城','SOUNDTRACK'),(29,'制作与图像来源','COLOPHON')]
    for j,(n,title,sub) in enumerate(items):
        y=256+46*j
        b.line(57,y+13,566,y+13,SOFT,.65,.34)
        b.tx(57,y,'%02d'%n,22,BOLD,OCHRE)
        b.tx(126,y,title,21,SERIF,INK,1.)
        b.tx(561,y-1,sub,15,NARROW,SOFT,2.2,'r')
        b.link(n,46,y-31,528,45)
    b.art('~garden_light',639,88,587,548,.544,.48)
    b.tx(643,676,'小满亲启',29,BODY,OCHRE)
    b.tx(1225,673,'23° 08′ N     /     06:11',16,SANS,SOFT,1.02,'r')
    b.start('海上救助员')
    b.head('01    /    SALVAGE   TEAM')
    b.tx(54,184,'林小满',89,PEN,INK,3.)
    b.tx(57,224,'LIN   XIAOMAN       /       0 7',19,NARROW,OCHRE,3.)
    b.lines(58,302,['十七年前，爸爸把我抱上船。','今天我穿上救助服，','在同一个码头等他。'],24,SERIF,INK,39)
    b.line(57,442,376,442,INK,.8,.4)
    b.lines(58,485,['橙色让远处的人看见她。','黑色面罩收下天空、街灯和浪花。','右手抬高时，袖口露出一圈银边。'],18,SANS,SOFT,31)
    b.tx(58,654,'SUIT 07     /     FRONT  +  BACK',15,TYPE,SOFT,1.)
    b.dot(832,379,240,None,SOFT,1.,.28)
    b.dot(832,379,196,None,SOFT,.81,.21)
    b.dot(833,378,162,'#EAAF79',opacity=.31)
    b.art('$crew2',876,137,313,506,fit=True)
    b.art('$crew0',432,84,495,559,fit=True)
    b.line(434,654,1222,654,INK,.86,.47)
    for x in [434,823,1222]:b.line(x,649,x,660,INK)
    b.tx(627,682,'正面',16,SANS,SOFT,4.,'c')
    b.tx(1025,682,'背面',16,SANS,SOFT,4.,'c')
    b.start('有人在听',DEEP)
    b.art('@Messenger')
    b.wash(0,0,620,H,DEEP,.88,0)
    b.wash(0,436,1280,284,DEEP,.0,.79,True)
    b.head('02    /    THE LIGHTKEEPER',True,MINT)
    b.tx(54,189,'灯仔',90,PEN,CREAM,2.)
    b.tx(60,234,'FIREFLY     /     COMPANION',18,NARROW,MINT,2.82)
    b.lines(60,491,['旧街有很多灯，只有一盏','会跟着你走。'],29,SERIF,CREAM,47)
    b.rect(60,587,31,3,RED)
    b.lines(60,628,['按 T 呼叫灯仔。它会找到附近的遗音，','带你走到发出声音的地方。'],18,SANS,CREAM,30)
    b.tx(1220,666,'浮灯市  ·  夜间频道',16,SANS,CREAM,1.3,'r')


def coast(b):
    b.start('燃灯屿',INK)
    b.art(0)
    b.wash(0,268,1280,452,DEEP,.0,.93,True)
    b.wash(0,0,1280,111,DEEP,.43,.0,True)
    b.head('01    /    FIREFLY ISLE',True,RED)
    b.tx(54,535,'燃灯屿',113,PEN,WHITE,2.)
    b.tx(62,586,'灯塔的收件人',30,SERIF,CREAM,3.41)
    b.tx(62,665,'23° 08′ N    /    06:11',17,SANS,CREAM,2.1)
    for j,t in enumerate(['茶馆靠窗那个位置，我爸坐了很多年。','他说从这里看得见渡口。']):
        b.tx(1219,580+j*38,t,22,SERIF,CREAM,1.2,'r')
    b.start('浮灯市',DEEP)
    b.art(26,465,0,815,720,.362,.47)
    b.wash(465,0,306,H,DEEP,1.,0)
    b.wash(465,0,815,121,DEEP,.583,.0,True)
    b.head('02    /    LANTERN WARD',True,MINT)
    b.tx(53,189,'浮灯市',92,PRINT,CREAM,2.43)
    b.tx(57,245,'今夜不打烊',31,SERIF,CREAM,4.1)
    b.tx(59,294,'23° 19′ N    /    19:46',16,SANS,MINT,1.35)
    b.lines(58,361,['鱼灯游过楼顶，积水里还有一条。','等三盏暗号灯都亮起来，','跟着光，走进海上影院。'],19,SANS,CREAM,33)
    b.art('@Cinema',57,472,333,187)
    b.tx(411,651,'17 排',18,BODY,BRASS)
    b.start('蓝线快车',DEEP)
    b.art('@Dragon',0,0,W,482,.5,.517)
    b.wash(0,0,W,125,DEEP,.573,0,True)
    b.head('03    /    THE BLUE LINE',True)
    b.tx(55,586,'蓝线快车',67,GLOW,WHITE,3.)
    b.tx(58,631,'没有终点的车',26,SERIF,CREAM,2.)
    b.tx(59,676,'23° 24′ N    /    18:23',16,SANS,BRASS,1.37)
    b.art(41,437,515,276,155)
    b.line(756,517,756,667,BRASS,1.,.61)
    b.lines(790,557,['三号车厢，十七排。广播还在报站。','沿检修通道跑到车顶，两列车短暂并行。','风把红色的游龙吹上了大桥。'],19,SERIF,CREAM,38,430)
    b.start('苔庭')
    b.art('@Glass',0,0,733,720,.52,.41)
    b.wash(0,0,733,118,DEEP,.62,.0,True)
    b.tx(54,52,'04    /    VERDANT ARK',15,NARROW,CREAM,2.32)
    b.tx(1227,51,'UNDERTOW    /    08',14,TYPE,SOFT,1.41,'r')
    b.link(2,960,20,282,60)
    b.tx(786,158,'苔庭',99,PEN,INK,4.)
    b.stamp(1002,99,'种子',OCHRE)
    b.tx(791,214,'种子保管人',30,SERIF,INK,3.2)
    b.tx(792,258,'28° 14′ N    /    16:38',16,SANS,SOFT,1.37)
    b.lines(791,345,['每个来的人都带了一样东西。','有人带一瓶水，有人带一捧土。','我带的是一颗还没想好名字的种子。'],21,SERIF,SOFT,37,426)
    b.art(61,792,477,194,148,.144,.5)
    b.art(71,998,477,224,148,.68,.5)
    b.tx(792,666,'水生馆   /   低层环廊与树冠栈道',17,SANS,SOFT,1.14)
    b.start('凝海天文台',DEEP)
    b.art('@Ice')
    b.wash(0,0,W,122,DEEP,.56,.0,True)
    b.wash(0,369,W,351,DEEP,0.,.884,True)
    b.head('05    /    FROZEN SOUND',True,MINT)
    b.tx(52,536,'凝海天文台',79,SERIF,CREAM,2.7)
    b.tx(59,592,'听见星星的人',28,PRINT,WHITE,2.)
    b.tx(59,664,'46° 51′ N    /    02:06',17,SANS,MINT,1.71)
    b.lines(816,585,['两副耳机，一副给我，一副给你。','听见什么，先别说。'],22,SERIF,CREAM,38,409)
    b.start('天海之间',PAPER)
    b.art(107,0,0,1280,515,.51,.12)
    b.wash(0,0,W,99,DEEP,.54,0.,True)
    b.head('06    /    THE OTHER SEA',True,BRASS)
    b.tx(49,624,'天海之间',86,RUN,INK,3.)
    b.tx(59,679,'00° 00′ N    /    00:17',16,SANS,METAL,1.11)
    b.tx(621,585,'最后一个听众',31,SERIF,INK,3.)
    b.lines(622,630,['先让昨天的自己留下，再踏上今天的石阶。','两道声音同时响起，通向最后一张书桌的路才会出现。'],19,SANS,SOFT,32,590)


def side(b):
    b.start('白鹭号',INK)
    b.art('mayday')
    b.wash(0,0,696,H,DEEP,.782,0)
    b.wash(0,477,W,243,DEEP,0,.82,True)
    b.head('THE EGRET     /     VESSEL   17',True,BRASS)
    b.tx(48,230,'白鹭号',112,PEN,CREAM)
    b.tx(63,281,'离岸以后，这里就是家。',25,SERIF,CREAM,1.9)
    b.lines(62,499,['客舱里放满了带回来的东西。','走上驾驶台换一次天色，','再沿左舷去看鲸群。'],21,SERIF,CREAM,37)
    b.tx(62,664,'日出     /     落日     /     月夜',17,SANS,BRASS,1.7)
    b.tx(1220,664,'海报原画    /    逐浪救援',16,SANS,CREAM,1.3,'r')
    b.start('逐浪救援',DEEP)
    b.head('LIFELINE     /     A VOICE IN THE FOG',True,BRASS)
    b.tx(55,159,'逐浪救援',72,PEN,CREAM)
    b.tx(1224,149,'4.51 KM      /      18 GATES      /      3 PORTS',20,TYPE,BRASS,1.25,'r')
    b.art('@Rain',56,200,606,341)
    b.art('@Skipper',678,200,545,341)
    for i,(distance,label,at0,end0) in enumerate([('1.31','造船湾','红沙船厂',.291),('1.51','薄暮岬','听风台',.627),('1.69','东外港','长明角',1.)]):
        start=[.0,.291,.627][i]
        x=56+1167*start
        right=56+1167*end0
        b.line(x,586,right,586,SLATE,1.21,.817)
        for j in range(1,7):b.dot(x+(right-x)*j/6,586,3.13,BRASS)
        b.dot(x,586,8.,DEEP,BRASS,2.21)
        b.tx(x,635,label+'     /     '+at0,21,SERIF,CREAM)
        b.tx(x,670,distance+'  KM',16,TYPE,BRASS,1.3)
    b.dot(1223,586,8.,DEEP,BRASS,2.21)
    b.start('鲸眠港',DEEP)
    b.art(232,0,0,W,H,.48,.47)
    b.wash(0,0,653,H,DEEP,.846,.0)
    b.wash(0,0,W,119,DEEP,.652,0.,True)
    b.head('WHALEFALL     /     A BLUE REPLY',True,MINT)
    b.tx(51,238,'鲸眠港',99,BODY,WHITE,3.48)
    b.tx(62,295,'水下邮局，还在营业。',26,SERIF,CREAM)
    b.lines(63,447,['一只小鲸在海底来回游。','它听见的歌来自三处收音站。','让旧的声音安静下来，','留一点空白给海的另一边。'],21,SERIF,CREAM,36)
    b.rect(62,626,37,2.3,MINT)
    b.tx(117,632,'听潮街     /     西港支局     /     海贝儿科',17,SANS,WHITE,1.)
    b.start('巡航委托')
    b.head('PATROLS     /     FOUR STOPS')
    b.tx(54,151,'四站巡航',59,SERIF,INK,1.36)
    b.tx(1224,133,'回声标定     /     逐浪护送     /     捞取潮晶     /     逐日者',18,SANS,SOFT,1.2,'r')
    for j,(pic,n,en) in enumerate([(460,'朱弦观','VERMILION COURT'),(144,'沉钟海沟','DROWNED BELFRY'),(160,'天街渡口','MIDNIGHT FERRY'),(180,'残阳熔炉','SOLAR CRUCIBLE')]):
        x=55+j*295
        b.art(pic,x,194,281,342,[.493,.49,.471,.514][j],.39)
        b.tx(x,585,n,27,[PEN,PRINT,MIXED,GLOW][j],INK,1.914)
        b.tx(x,620,en,16,NARROW,OCHRE,2.)
    b.tx(55,678,'今天的航线对每位出发的人都一样。也可以打乱顺序，在每次靠港时为下一站选择强化。',18,SANS,SOFT)


def beasts(b):
    for q,(name,en,indices,names) in enumerate([
        ('会走路的灯','THE OLD MACHINES',[0,1,2,3,4,5,6,8],['寄居者','翼梭','潜钟','水母','折镜','驮山','镇海','录潮人']),
        ('借来的翅膀','BORROWED WINGS',[9,10,11,12,13,14,15,7],['灯虫','雪鸮','纸鹤','曳日','青鳐','鹦鹉螺','巡铃','游龙'])]):
        b.start(name,DEEP if q else PAPER)
        steel=MINT if q else METAL
        light=CREAM if q else INK
        b.head('FIELD GUIDE     /     '+en,bool(q),RED)
        b.tx(54,145,name,56,SERIF,light,2.27)
        b.tx(1224,138,'机体图鉴      /      %d   OF   2'%(q+1),19,SANS,steel,1.18,'r')
        for n,id in enumerate(indices):
            x=57+296*(n%4)
            y=181+250*(n//4)
            b.dot(x+134,y+91,81,None,SLATE,.88,.36 if not q else .243)
            b.line(x+9,y+91,x+263,y+91,SLATE,.63,.26)
            b.art('$unit%02d'%id,x,y+3,267,172,fit=True)
            b.tx(x+9,y+210,'%02d'%(id+1),18,TYPE,steel,.6)
            b.tx(x+50,y+210,names[n],21,SERIF,light,2.6)
            b.line(x+9,y+232,x+257,y+232,SLATE,.79,.51)
    b.start('被山风托起的列车',DEEP)
    b.art('@Dragon')
    b.wash(0,0,W,155,DEEP,.54,0,True)
    b.wash(0,385,W,335,DEEP,0,.921,True)
    b.head('NO. 08     /     COURIER',True,BRASS)
    b.tx(59,571,'游龙',100,PEN,CREAM,8.14)
    b.tx(64,635,'被山风托起的列车',26,SERIF,CREAM,3.17)
    b.lines(805,582,['先看见两点车灯，再看见长长的尾巴。','车头拐了弯，车尾还缠在桥索之间。'],20,SERIF,WHITE,38,423)
    b.start('曳日与录潮人',PAPER)
    b.head('FIELD GUIDE    /    TWO SUNS')
    b.tx(52,156,'两轮太阳',63,SERIF,INK)
    b.tx(1226,142,'残阳熔炉     +     天海之间',18,SANS,METAL,2.52,'r')
    for j,(pic,unit,title,line) in enumerate([(181,12,'曳日','锋利的铜色扇面，围住一轮熔化的太阳。'),(110,8,'录潮人','翅膀像扇骨一样铺开，日轮悬在头顶。')]):
        x=56+594*j
        b.art(pic,x,206,575,277,.5,.427)
        b.rect(x,483,575,147,INK if j==0 else FLOW)
        b.wash(x,369,575,114,INK if j==0 else FLOW,0.,.926,True)
        b.tx(x+25,536,title,34,SERIF,CREAM,1.1)
        b.lines(x+25,579,[line[:10],line[10:]],17,SANS,CREAM,26)
        b.art('$unit%02d'%unit,x+266,342,302,276,fit=True)
    b.tx(55,675,'在机体图鉴里拖动模型，侧过身去看光是从哪里透出来的。',18,SANS,SOFT)


def instruments(b):
    for j in range(2):
        body=PAPER if j==0 else INK
        ink=INK if not j else CREAM
        info=METAL if not j else BRASS
        b.start(['白鹭号的旧物','海的形状'][j],body)
        b.head('WORKSHOP    /    '+['INHERITANCE','THE SEA IN MINIATURE'][j],bool(j))
        b.tx(56,145,['白鹭号的旧物','海的形状'][j],57,SERIF,ink,2.7)
        b.tx(1221,137,'随身配置    /    0%d'%(j+1),18,SANS,info,1.22,'r')
        data=[
            ('03','折光','KITE','渔民在浓雾中给后船引路。','左边那块小铭牌是林川补的。'),
            ('11','烬潮','BOILER','灯塔的锅炉停了十七年。','那一滴雨还留在里面。'),
            ('17','针星','PEREGRINE','山顶的寻星仪有一道刻度。','小时候，小满管它叫回家。'),
            ('22','双鲤','PISCES','一条红，一条青。停电那晚，','老板录下了两条鱼的游姿。'),
            ('05','鲸歌','CANTICLE','相隔百里，鲸也能认出彼此。','小满能听见它们的合唱。'),
            ('00','蚀日','ECLIPSE','环心最后一颗黑珍珠里，','故乡的灯仍然亮着。')]
        for k in range(3):
            i=k+j*3
            code,title,english,a,c=data[i]
            x=56+k*396
            b.line(x,199,x+371,199,ink,.72,.27)
            b.tx(x+4,239,code,29,BOLD,info,1.)
            b.tx(x+364,234,english,17,NARROW,info,2.73,'r')
            b.art('$item%d'%i,x+4,262,357,207,fit=True)
            b.line(x,496,x+371,496,ink,.72,.27)
            b.tx(x+1,556,title,43,PEN,ink,3.21)
            b.lines(x+2,602,[a,c],19,SANS,ink,32,364)
            if j:
                for m,col in enumerate([['#F44729','#0BAFA5','#F1DEB7'],['#228483','#CCF8EF','#EFCB86'],['#A04DCD','#C28DFF','#513968']][k]):
                    b.rect(x+279+28*m,535,23,18,col)
    b.start('潮刃',DEEP)
    b.head('PETREL    /    THE SEVENTH INSTRUMENT',True,MINT)
    for n,r in enumerate([113,137,178,266]):
        b.dot(817,315,r,None,MINT,.883,.229-.035*n)
    for i in range(72):
        f=i*math.pi/36
        b.line(817+177*math.cos(f),315+177*math.sin(f),817+(187 if i%6 else 196)*math.cos(f),315+(187 if i%6 else 196)*math.sin(f),MINT,.84,.326)
    b.art('$petrel0',391,71,832,432,fit=True)
    b.tx(54,198,'潮刃',113,PEN,WHITE,2.)
    b.tx(63,250,'P E T R E L     /     07',21,NARROW,MINT,1.663)
    b.lines(61,337,['燕子掠过潮头，','在浪上留下一道青色的弧。'],25,SERIF,CREAM,42)
    b.lines(61,456,['切换时，手指先松开，光翼在空中张开。','握紧的一刻，翼尖收回，尾坠再多晃一下。'],17,SANS,SLATE,30)
    for i,name in enumerate(['原厂','白鹭','月汐','珊瑚','鎏金','极光','曳日','霜鹤']):
        x=61+147*i
        b.line(x,536,x+133,536,SLATE,.9,.419)
        b.art('$item6'+('_%d'%i if i else ''),x+3,557,122,68,fit=True)
        b.tx(x+64,661,name,17,SERIF,CREAM,3.1,'c')
    b.start('松手的瞬间')
    b.head('PETREL    /    A SINGLE TURN')
    b.tx(54,156,'松手的瞬间',61,SERIF,INK,2.74)
    b.tx(1220,134,'120 FPS     /     旧影院前的第一次翻转',20,SANS,SOFT,.87,'r')
    for j,(a,word) in enumerate([(0,'离手'),(1,'上扬'),(2,'翻面'),(3,'垂落'),(4,'接住'),(6,'归位')]):
        x=55+394*(j%3)
        y=196+241*(j//3)
        b.art('@Spin%02d'%a,x,y,377,185,.5,.703)
        b.tx(x,y+218,'%02d'%(j+1),18,BOLD,OCHRE)
        b.tx(x+45,y+218,word,21,SERIF,INK,2.)
        b.tx(x+374,y+216,'+ %03d ms'%[0,77,146,198,270,612][j],15,TYPE,SOFT,.37,'r')
    b.start('燕回',DEEP)
    b.head('IN CONCERT    /    THREE SHORT STUDIES',True,MINT)
    b.art('@Arcade',493,101,735,413)
    b.tx(57,211,'燕回',99,PEN,CREAM,2.13)
    b.tx(60,263,'纸燕飞进光环时，跟着音乐点按。',20,SERIF,CREAM)
    for k,(n,act,key,c) in enumerate([('01','掠影','左键','#78EFFB'),('02','飞燕','X','#FF8BA2'),('03','回旋','右键',BRASS)]):
        y=347+68*k
        b.tx(62,y,n,18,TYPE,c)
        b.tx(127,y,act,26,SERIF,CREAM)
        b.tx(404,y,key,22,SANS,c,1.,'r')
        b.line(62,y+18,409,y+18,SLATE,.8,.382)
    for k,(title,bpm,count) in enumerate([('林中信使',108,57),('今夜不打烊',116,95),('逐日',124,140)]):
        x=62+k*394
        b.tx(x,602,title,26,SERIF,CREAM)
        b.tx(x,649,'%d BPM    /    %03d NOTES'%(bpm,count),17,TYPE,MINT,.84)
        if k:b.line(x-41,565,x-41,658,SLATE,.8,.42)


def printshop(b):
    b.start('从字里听出地方')
    b.head('TYPE AT SEA     /     LETTERING')
    b.tx(54,150,'从字里听出地方',55,SERIF,INK,1.76)
    b.tx(1224,136,'木匾、灯箱、站牌和邮戳',19,SANS,SOFT,1.44,'r')
    shapes=[('燃灯屿',PEN,'木匾','船员食堂与榕树下的旧街','#FCE0AA','#1E3B34'),
            ('海上影院',PRINT,'旧银幕','绕过摊位就能看见的片名','#FFE0AA','#721F37'),
            ('换乘',GLOW,'导视','在过道里匆匆读完的两个字','#EAF6FF','#1D4F70'),
            ('种子库',SERIF,'档案','有年份、有编号、有来处','#FBEBC3','#1E4E3F'),
            ('一夜糖水',BODY,'粉笔','小摊今夜才写下的名字','#FFF2D3','#883B2B'),
            ('留声',RUN,'门额','天海之间的一笔飞白','#DB4D2C','#E6D6B5'),
            ('海盐汽水',MIXED,'灯牌','气泡一样，圆一点，亮一点','#FFCB7D','#21444E'),
            ('07   /   17',TYPE,'舷号','读数与编号用等宽数字','#C9F6EB','#17282C')]
    for j,(line,face,tag,note,fg,bg) in enumerate(shapes):
        x=55+594*(j%2)
        y=196+120*(j//2)
        b.rect(x,y,292,104,bg)
        b.tx(x+146,y+69,line,48 if j!=7 else 31,face,fg,3.,'c',268)
        b.tx(x+315,y+39,tag,21,SERIF,OCHRE,2.14)
        b.tx(x+315,y+76,note,17,SANS,SOFT,limit=257)
    b.start('一条街的声音',DEEP)
    b.art('@Poster',0,0,1280,428,.5,.453)
    b.wash(0,0,W,148,DEEP,.72,0,True)
    b.head('PRINT ROOM    /    LANTERN WARD',True,BRASS)
    b.rect(0,427,W,293,DEEP)
    b.art('*ward_shop',840,333,355,355,fit=True)
    b.tx(56,513,'一条街的声音',56,PRINT,CREAM,1.4)
    b.lines(59,578,['修表、裁缝、茶铺和冰棍摊，各有各的招牌。','雨夜把它们的颜色带到地上，远远就能认出路口。','有的店早已打烊，灯还在为最后一位客人亮着。'],21,SERIF,CREAM,35,701)
    b.start('印刷品与邮路')
    b.head('PRINT ROOM    /    TICKETS AND STAMPS')
    b.tx(53,154,'印刷品与邮路',58,SERIF,INK,2.2)
    b.tx(1224,141,'纸上的远岸',25,PEN,METAL,4.,'r')
    b.art('*blue_ticket',57,205,368,368,fit=True)
    b.art('*island_ink',444,205,368,368,fit=True)
    b.art('*whale_stamps',831,205,385,256,fit=True)
    b.caption(57,622,'PLATE  01','车厢海报与目的地')
    b.caption(444,622,'PLATE  02','燃灯屿的旧招贴')
    b.caption(831,512,'PLATE  03','水下邮局的六枚邮票')
    b.lines(831,591,['按 M 打开邮票册，挑一枚空白邮票。','找到它，就能收听对应的明信片。'],18,SANS,SOFT,31,390)


def sound(b):
    b.start('听见一座城',DEEP)
    b.head('SOUNDTRACK     /     SIDE A + B',True,BRASS)
    b.art('sleeve',56,107,526,526,fit=True)
    b.tx(56,674,'UNDERTOW      /      ORIGINAL GAME SOUNDTRACK',16,NARROW,BRASS,2.31)
    b.tx(645,174,'听见一座城',59,SERIF,CREAM,1.3)
    b.lines(647,230,['旋律跟着海岸走，鼓声随机群接近。','白鹭号上有一台唱片机，可以把它们分开听。'],18,SANS,CREAM,30,560)
    tracks=['远岸','灯塔的收件人','今夜不打烊','末班车','种子保管人','未曾点到的名字','十七年后，收到','等船的人','第七道浪','蓝色回音','林中信使','逐日']
    for j,title in enumerate(tracks):
        x=648+(j//6)*299
        y=342+(j%6)*55
        b.line(x,y+17,x+266,y+17,SLATE,.77,.35)
        b.tx(x,y,'%02d'%(j+1),17,TYPE,BRASS)
        b.tx(x+52,y,title,20,SERIF,CREAM)
    b.tx(648,672,'12  TRACKS      /      STEREO      /      48 kHz',16,TYPE,MINT,1.13)
    b.start('留给自己的信',PAPER)
    b.head('KEEPSAKES     /     THE LONG WAY HOME')
    b.tx(55,162,'留给自己的信',57,SERIF,INK,1.8)
    b.lines(56,247,['一张船票，','一张写满名字的纸，','一顶找不到主人的童帽。'],22,SERIF,SOFT,39)
    b.line(57,388,356,388,SOFT,.8,.6)
    b.lines(56,440,['六段旅途，十八件旧物。','你随时可以重听它们的声音。','如果还能找到最后一件，','记得再回一次信。'],18,SANS,SOFT,34)
    b.tx(56,662,'给十七年后的我',30,BODY,OCHRE,3.1)
    b.art('keepsakes',403,177,396,396,fit=True)
    b.art('reliquary',817,177,396,396,fit=True)
    b.tx(403,615,'01   -   09       /       海岸',15,SANS,METAL,1.63)
    b.tx(817,615,'10   -   18       /       内陆与天空',15,SANS,METAL,1.63)
    b.start('制作与图像来源',INK)
    b.art('vigil',553,0,727,H,.88,.5)
    b.wash(553,0,265,H,INK,1.,0)
    b.wash(554,0,W-554,97,DEEP,.73,.0,True)
    b.head('COLOPHON     /     FAR SHORE',True,MINT)
    b.tx(57,161,'制作手记',57,SERIF,CREAM,2.2)
    entries=[('场景与角色','关卡图与动作分解来自 Godot 的实时三维场景。','角色、机体与七件装备单独在游戏引擎中布光。'),
             ('插图与材质','封面、海报、天空和信件插图使用了 AI 辅助创作。','部分场景材质与道具来自 Poly Haven 的 CC0 素材。'),
             ('音乐与广播','原声使用合成音色与 VSCO 2 CE 乐器采样。','普通话对白由 Qwen3-TTS 本地合成，在游戏中离线播放。'),
             ('字与纸','本书与游戏使用 Google Fonts 的开放字体。','完整来源与许可证随游戏保存在 licenses 文件夹内。')]
    for j,(title,l1,l2) in enumerate(entries):
        y=232+j*104
        b.tx(59,y,title,21,SERIF,MINT,1.)
        b.lines(59,y+33,[l1,l2],17,SANS,CREAM,27,552)
    b.tx(59,684,'UNDERTOW   /   FAR SHORE       +       FIELD EDITION      2.0',14,NARROW,SLATE,2.)
    b.start('海在的地方',DEEP)
    b.art('@Rise')
    b.wash(0,0,W,H,DEEP,.121,.226,True)
    b.wash(0,463,W,257,DEEP,.0,.777,True)
    b.tx(60,608,'海在的地方，就能听见。',47,PEN,WHITE,2.6)
    b.tx(65,667,'UNDERTOW    /    FAR SHORE',17,BOLD,CREAM,3.9)
    b.stamp(1184,584)
    b.link(2,0,0,W,H)


def publish():
    register()
    book=Journal()
    for section in (cover,coast,side,beasts,instruments,printshop,sound):section(book)
    assert book.page==30
    book.finish()
    target=WORK/'page'
    subprocess.run(['pdftoppm','-png','-scale-to','960',str(PRESS),str(target)],check=True,creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0))
    import pymupdf
    doc=pymupdf.open(str(PRESS))
    assert len(doc)==30 and len(doc.get_toc())==30
    texts=[p.get_text() for p in doc]
    links=[len(p.get_links()) for p in doc]
    assert links[1]>=9 and all(n>0 for n in links)
    assert all(len(t.strip())>=12 and '\ufffd' not in t for t in texts)
    record={'pages':len(texts),'links':sum(links),'outlines':len(doc.get_toc()),'images':len(book.used),'page_lengths':list(map(len,texts)),'titles':book.titles}
    (QA/'metrics/book.json').write_text(json.dumps(record,ensure_ascii=False,indent=2),encoding='utf8')
    print('PRESS OK',record['pages'],'pages',record['links'],'links',flush=True)


if __name__=='__main__':
    if '--sheet' in sys.argv:sheet()
    else:publish()
