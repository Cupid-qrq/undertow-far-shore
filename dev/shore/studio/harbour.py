"""Submerged commuter ferry and the bioluminescent lantern observatory."""
from identity import *

def steamer():
    d=Forge("ferry")
    # Frames on a 33-metre double-ended commuter boat.
    stages=[(-17.,.27,1.17,1.86),(-16.,3.17,.46,1.59),(-14.,6.61,-1.46,1.26),
            (-11.1,8.61,-2.37,1.16),(-7.2,9.47,-2.68,1.07),(0.,9.72,-2.726,1.03),
            (7.7,9.51,-2.67,1.07),(11.41,8.91,-2.38,1.11),(14.9,6.01,-1.97,1.37),
            (16.6,2.37,-1.21,1.74),(16.98,.16,-.04,1.94)]
    stages=np.array(stages)
    from scipy.interpolate import CubicSpline
    station=np.linspace(-17.,16.98,51)
    values=np.column_stack([station,CubicSpline(stages[:,0],stages[:,1:],axis=0)(station)])
    # chine and rub strips
    def bands(frac0,frac1,extra,c):
        seg=[]
        for z,width,low,top in values:
            ring=[]
            for s in [-1.,1.]:
                ran=[frac1,frac1*.79+frac0*.21,frac1*.21+frac0*.79,frac0]
                if s>0:ran=ran[::-1]
                for i in ran:
                    x=(width*.49+extra)*(.316+.684*i**.276)
                    y=low+(top-low)*i
                    ring.append([s*x,y,z])
            seg.append(ring)
        d.loft(seg,c)
    for a,b,n,c in [(0,.46,0,"wine"),(.46,.49,.027,"orange"),(.49,.529,.074,"ink"),(.529,.919,.0,"paint"),(.887,.956,.087,"rubber"),(.955,1.,.044,"ivory"),(1.,1.01,.0,"wood")]:
        bands(a,b,n,c)
    for level in range(2):
        top=1.18+3.29*level
        width=[7.67,6.11][level]
        length=[22.73,20.32][level]
        deck="jade" if level else "ivory"
        d.box((0,top+1.48,0),(width,3.07,length),deck,.42,n=3)
        d.box((0,top+3.152,0),(width+1.77,.34,length+2.54),"ivory",.118)
        d.box((0,top+3.214,0),(width+1.89,.153,length+2.71),"paint",.061)
        d.box((0,top+3.34,0),(width+1.674,.097,length+2.39),"steel",.035)
        count=15 if not level else 13
        for s in [-1,1]:
            for j in range(count):
                z=(j-(count-1)*.5)*1.461
                with d.group([width*.5*s,top+1.76,z]):
                    d.box(O,[.098,1.47,1.27],"band",.091)
                    d.box([s*.073,.031,0],[.063,1.26,1.11],"darkglass" if j%4 else "lens",.037)
                    d.box([s*.117,.438,.0],[.04,.066,1.192],"ivory",.016)
                    if j%3==1:
                        d.box([s*.123,-.619,.0],[.087,.049,1.146],"amber",.012)
                if j%2==0:
                    q=np.array([s*(width*.5+.769),top,z])
                    d.tube(q,q+Y*3.07,.062,"ivory",10)
                if not level and j%3==0:
                    d.tube([s*4.37,1.13,z],[s*4.37,2.18,z],.044,"steel",10)
                    d.ring([s*4.4,1.91,z],X,.41,.129,"orange" if j%2 else "rubber",24,7)
                    d.cable([[s*4.36,1.86,z],[s*4.86,1.42,z],[s*4.98,.44,z]],.025,"strap",6)
                    d.ring([s*4.98,.02,z],X,.446,.18,"rubber",18,8)
            x=s*(width*.5+.63)
            for h in [.59,1.09]:d.tube((x,top+h,-length*.5),(x,top+h,length*.5),.043,"ivory",10)
            for i in range(29):
                z=(i-14)*length/28.
                d.tube((x,top,z),(x,top+1.08,z),.026,"steel",8)
            for end in [-1,1]:
                with d.group([width*.377*s,top+1.45,length*.5*end]):
                    d.box(O,[.91,2.63,.17],"band",.041)
                    d.box([0,.0,end*.076],[.76,2.41,.091],"ivory",.021)
                    d.box([0,.34,end*.129],[.51,1.04,.06],"darkglass",.064)
                    d.bar([-.19,.11,end*.19],[.061,.11,end*.19],.04,.05,"brass")
                    for y in [-.827,-.746,-.664]: d.box([0,y,end*.123],[.46,.041,.044],"steel")
        for end in [-1,1]:
            for j in [-1,0,1]:
                d.box([j*1.2,top+1.91,end*length*.503],[1.113,1.291,.119],"night",.053)
                d.box([j*1.2,top+1.91,end*length*.507],[.974,1.15,.114],"lens",.051)
            d.box([0,top+.629,end*(length*.5+.07)],[4.41,.761,.1],"paint",.036)
            mark(d,"鲸 眠 港    0 3",[0,top+.62,end*(length*.5+.138)],.411,"logo",X*end,Y,"NotoSansSC.ttf")
    for s in [-1.,1.]:
        d.box([s*4.614,1.163,2.14],[.092,.91,6.73],"ivory",.08)
        mark(d,"候鸟号    03",[s*4.663,1.191,2.14],.617,"cherry",-Z*s,Y,"NotoSansSC.ttf")
        for j in range(6):
            x=s*3.14
            z=-6.1+2.271*j
            d.tube((x,7.886,z-.949),(x,7.886,z+.949),.446,"ivory",18,.174)
            for r in [-.52,.52]:d.tube((x,7.886,z+r),(x,7.886,z+r+.173),.473,"paint",16,.02)
            d.box((x,7.41,z),[1.07,.441,1.71],"band",.074)
        q=np.array([s*1.73,7.77,1.14])
        d.spindle([(0,1.12),(.91,1.),(1.3,.94),(2.04,.82),(3.36,.81)],"cherry",20,q,Y)
        for h in [2.1,2.66,3.23]:d.tube(q+Y*h,q+Y*(h+.23),.86,"ivory" if h<3. else "band",18)
    for s in [-1.,1.]:
        with d.group([0,7.47,s*8.233]):
            d.tube(O,Y*7.41,.149,"ash",12,end=.056)
            for i in range(3):
                p=Y*(3.263+i*1.81)
                d.tube(p-X*(2.58-i*.76),p+X*(2.58-i*.76),.063,"ivory",12)
                d.tube(p,p+Y*.38,.237,"lamp" if i else "amber",14)
            for k in [-1.,1.]:
                d.cable([Y*7.,[k*1.34,3.91,.0],[k*3.,.12,.0]],.019,"steel",6)
    d.cable([[0,14.26,-8.2],[0,12.41,.0],[.0,14.26,8.2]],.026,"rubber",6,17)
    d.save(10,1.4)


def moon():
    d=Forge("lantern")
    # Brass inverted observatory, work about a vertical axis through the eye.
    d.sphere((0,.916,.0),(5.31,4.71,5.41),"night",n=44,m=27)
    for y,r,m in [(-1.24,1.71,"ink"),(-1.373,1.581,"gold"),(-1.51,1.33,"lens"),
                  (-1.62,1.17,"band"),(-1.93,.971,"brass"),(-2.14,.66,"ultra")]:
        d.tube([.0,y,.0],[0,y+.287,0],r,m,36,.054)
    d.sphere((0,-1.86,.0),(1.71,2.31,1.71),"ultra",n=25,m=19)
    for i in range(24):
        with d.group(r=[0.,i*15.,.0]):
            d.cable([[0,-1.184,1.58],[0,-.327,2.312],[0,.721,2.766],[0,1.83,2.593],[0,2.7,1.77],[0,3.29,.41]],.079,"gold",8,19)
            d.box([0,1.273,2.681],[.29,1.16,.14],"pearl",.069,(-7.,0.,0.))
            d.box([0,1.426,2.762],[.093,.701,.061],"hotpink",.019,(-7.,0.,0.))
            d.bar([0,-.826,2.101],[0,-.436,2.43],.087,.08,"tealhot",.014)
    for y,r,m in [(-.76,2.36,"brass"),(-.61,2.47,"gold"),(-.491,2.52,"band"),(1.07,2.871,"paint"),(2.416,2.19,"brass")]:
        d.ring([0,y,0],Y,r,.128,m,76,7)
    # The lantern looks down through a heavy lens gimbal.
    d.sphere((0,.03,-2.07),(2.71,2.74,2.176),"ink",n=32,m=20)
    for z,r,m in [(-2.44,1.53,"night"),(-2.716,1.46,"gold"),(-2.88,1.34,"paint"),(-3.064,1.28,"band"),(-3.176,1.103,"brass")]:
        d.ring([0,0,z],Z,r,.149,m,48,8)
    d.sphere([0,0,-3.017],[2.01,2.01,.811],"lens",n=32,m=16)
    d.ring([0,0,-3.35],Z,.891,.064,"tealhot",48,7)
    d.sphere([0,0,-3.276],[1.52,1.53,.64],"hotpink",n=36,m=18)
    d.sphere([0,0,-3.54],[.813,.811,.39],"pearlhot",n=30,m=16)
    for j in range(18):
        with d.group([0,0,-3.09],[0,0,j*20]):
            d.box([0,1.309,.0],[.123,.29,.344],"ivory",.041)
            d.box([0,1.309,-.179],[.076,.147,.084],"amber",.021)
    for j in range(12):
        a=j*30.+15.
        with d.group([2.1*sin(radians(a)),1.67,2.1*cos(radians(a))],[0,a,0],joint=f"petal{j}"):
            # Curved nacre articulated outer lobe.
            for h,m,w in [(.0,"ink",1.03),(.116,"ivory",1.),(.166,"paint",.29)]:
                sections=[]
                for u in np.linspace(.0,1.,17):
                    width=.376+sin(pi*u)**.76*1.291
                    depth=u*4.79
                    yy=.41+sin(u*4.26)*1.16+.44*sin(u*2.91)+h
                    rings=oval(width*1.86*w,.218 if h<.13 else .173,12,.617)
                    sections.append(np.array([(x,yy+y-.076*x*x,depth) for x,y in rings]))
                d.loft(sections,m)
            d.cable([[0,1.01,.0],[0,1.943,1.47],[0,2.013,2.37],[0,1.101,3.691],[0,-.23,4.71]],.083,"gold",8,21)
            d.sphere([0,-.37,4.81],[.54,.68,.54],"hotpink",n=16,m=9)
            for k in range(3):
                d.box([0.,-.3+.21*k,4.7-.18*k],[.81,.08,.213],"brass",.02)
    for i in range(7):
        d.tube(Y*(3.03+i*.216),Y*(3.31+i*.216),1.11-i*.126,["band","brass","ink","hotpink","brass","ultra","gold"][i],24,.046)
    d.save(16,1.5)


if __name__=="__main__":steamer();moon()
