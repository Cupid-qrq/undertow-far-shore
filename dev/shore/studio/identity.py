"""Outline text and equipment motifs. Generated as independent faces in the asset."""
from forge import *
from fontTools.ttLib import TTFont
from fontTools.pens.basePen import BasePen
from functools import lru_cache
from shapely.geometry import Polygon
import mapbox_earcut

@lru_cache(None)
def family(f):
    t=TTFont(ROOT/"game/fonts"/f)
    return t.getGlyphSet(),t.getBestCmap(),t['head'].unitsPerEm

class Lines(BasePen):
    def __init__(self,glyphs):
        super().__init__(glyphs)
        self.paths=[]
    def _moveTo(self,p): self.paths.append([p])
    def _lineTo(self,p): self.paths[-1].append(p)
    def _qCurveToOne(self,a,b):
        p=np.asarray(self._getCurrentPoint())
        for u in [.25,.5,.75,1.]:
            self._lineTo((1-u)**2*p+2*u*(1-u)*np.asarray(a)+u*u*np.asarray(b))
    def _curveToOne(self,a,b,c):
        p=np.asarray(self._getCurrentPoint())
        for u in [.2,.4,.6,.8,1.]:
            self._lineTo((1-u)**3*p+3*u*(1-u)**2*np.asarray(a)+3*u*u*(1-u)*np.asarray(b)+u**3*np.asarray(c))

@lru_cache(1024)
def shapes(s,font):
    g,c,em=family(font)
    offset=0.;v=[];tr=[]
    for letter in s:
        glyph=g[c[ord(letter)]]
        pen=Lines(g)
        glyph.draw(pen)
        rings=[np.asarray(p,dtype=float) for p in pen.paths if len(p)>2]
        outlines=[Polygon(a) for a in rings]
        children=[]
        for i,a in enumerate(outlines):
            parents=[j for j,b in enumerate(outlines) if j!=i and b.area>a.area and b.contains(a.representative_point())]
            children.append(min(parents,key=lambda k:outlines[k].area,default=None))
        for i,paths in enumerate(rings):
            if children[i] is not None and children[children[i]] is None:continue
            poly=[paths]+[rings[j] for j,q in enumerate(children) if q==i]
            pts=np.concatenate(poly)
            tt=mapbox_earcut.triangulate_float64(pts,np.cumsum([len(x) for x in poly],dtype=np.uint32)).reshape(-1,3)
            tr.extend(tt+len(v))
            v.extend(pts+np.array([offset,0]))
        offset+=glyph.width+em*.024
    v=np.asarray(v)
    return (v-(v.max(0)+v.min(0))*.5)/(v[:,1].max()-v[:,1].min()),np.asarray(tr)

def mark(f,text,p,h,hue="logo",right=X,up=Y,font=None):
    if not font:font="NotoSansSC.ttf" if not text.isascii() else "BarlowCondensed-ExtraBold.ttf"
    v,t=shapes(text,font)
    pos=(v[:,0,None]*right+v[:,1,None]*up)*h+np.array(p)
    n=f.basis@unit(np.cross(right,up))
    vertices=pos@f.basis.T+f.pos
    if np.linalg.det(f.basis)<0:t=t[:,::-1]
    u=np.tile(np.array([(INDEX[hue]+.5)/64.,.0]),(len(v),1))
    f.objects[f.current].append((vertices,np.tile(unit(n),(len(v),1)),u,t.astype('i4'),.6))
    f.n_parts+=1

def bolt_ring(d,p,r,surface,n,count=6,diam=1.93,mat="nick"):
    frame0=frame(n)
    for j in range(count):
        a=(j+.5)*tau/count
        d.fastener(p+(frame0[:,0]*cos(a)+frame0[:,1]*sin(a))*r+n*surface,n,diam,outer=mat)

def emblem(d,p,r,n,hue="logo"):
    m=frame(n)
    with d.group(p,m):
        d.ring(O,Z,r,.057*r,hue,30,4)
        for j in [-1,1]:
            d.bar([j*r*.64,.22*r,0],[0,-.26*r,0],.132*r,.119*r,hue)
        d.sphere([0,.28*r,0],[r*.29,r*.29,r*.16],hue,n=8,m=5)

def grip(d,z,style="band",x=0):
    # Standard glove dock, palm shroud, woven material and electronics band.
    with d.group((x,-84,z),(16,0,0)):
        d.box(O,(45,146,63),"rubber",12,n=3)
        d.box((0,1,0),(47,110,49),style,9)
        for j in range(6):
            d.box((0,-39+j*15,1),(48,7,58),"soot",2,(9,0,0),n=1)
        d.box((0,-70,2),(55,21,73),style,6)
        d.box((0,-63,1),(53,4,72),"nick",1)
        d.box((0,-79,3),(54,6,71),"paint",2)
        for i in [-1,1]:d.fastener([i*24,-46,12],X*i,3)
        d.box((0,35,-51),(25,48,19),"band",4,r=(12,0,0))
        d.bar([0,2,-19],[0,9,-66],24,12,"ink",3)
        d.bar([0,9,-66],[0,61,-81],24,12,"ink",3)

def loom(d,p,angle,width=95,light="aqua",tint="ivory"):
    # Compact fork-shaped carrier for an in-engine hologram.
    with d.group(p,angle,scale=width/95.):
        d.box([0,-33,-3],[92,16,85],"soot",3)
        d.box([0,-24,-4],[75,8,64],"steel",2)
        for i in [-1,1]:
            d.prism([(-18,-22),(-12,11),(-4,29),(12,27),(20,12),(23,-26)],i*29,i*36,"band","x",2)
            d.prism([(-9,-18),(-7,12),(-3,17),(9,14),(17,-8),(17,-20)],i*35,i*39,tint,"x",1.25)
            d.tube((i*35,-8,-6),(i*43,-8,-6),6,"ink",16,1)
            d.fastener((i*43,-8,-6),X*i,3.)
            d.bar((i*33,25,5),(i*24,31,5),12,19,"band",2)
            d.box((i*31,-11,24),(4,8,1.5),light,.6)
            d.box((i*33,-29,40),(15,4,4),"orange",.95)
        d.box((0,31,5),(53,5.4,17),"ink",2)
        d.box((0,34,5),(32,2,9),"nick",.7)
        d.box((0,-27,33),(39,16,11),"band",3)
        d.box((0,-25,39),(23,3,2),light,.61)
        mark(d,"LUCID",(-.5,-32,39.2),3.3)
        for i in [-1,1]:
            d.tube((i*35,-28,3),(i*49,-28,3),10.4,"band",18,1.)
            d.tube((i*48,-28,3),(i*50,-28,3),6.6,"brass",16)
            d.tube((i*49,-28,3),(i*51,-28,3),3.1,"ink",6,flat=True)
