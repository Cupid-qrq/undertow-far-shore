"""Patrol machine ensemble. All motion pivots survive the GLB bake."""
from forge import *

def turbine(a,center,r,length,heat='redhot',n=26):
    with a.group(center):
        a.tube(-Z*.5*length,Z*.5*length,r,'ink',n,.03*r)
        a.collar(-Z*.5*length,Z,r*.63,r*1.04,.19*r,"brass",n)
        a.collar(Z*.42*length,Z,r*.55,r*.912,.12*r,"nick",n)
        a.ring(-Z*(.5*length+.11*r),Z,r*.821,r*.053,heat,n,6)
        a.sphere(-Z*(length*.51),[r*.92,r*.92,r*.595],heat,n=14,m=8)
        a.tube(Z*.511*length,Z*(length*.51+r*.126),r*.56,heat,16)
        for j in range(6):
            with a.group(r=Z*j*60):
                a.box(Y*r*.995,[.12*r,.177*r,.71*length],"steel",.023*r)
                a.bar(-Z*(.5*length+.039*r)+Y*r*.43,-Z*(.5*length+.138*r)+Y*r*.652+X*r*.14,.068*r,.049*r,'gold')


def sundial():
    a=Forge('orrery')
    # The astronomical clock stands twenty metres from tip to tip.
    a.spindle([(-1.33,.74),(-1.07,1.63),(-.36,2.04),(.76,1.874),(1.26,1.532),(1.82,1.179),(2.2,.61)],'night',48,O,Z)
    a.sphere([0,.0,-1.921],[2.93,2.93,2.21],'soot',n=40,m=24)
    a.sphere([0,0,-2.496],[2.019,2.019,1.713],'amber',n=32,m=20)
    a.sphere([0,.0,-3.155],[1.08,1.08,.713],'pearlhot',n=28,m=16)
    a.collar([0,0,-2.423],Z,.96,1.52,.358,'brass',56,.039)
    a.ring([0.,.0,-2.62],Z,1.317,.058,'redhot',48,6)
    for j in range(12):
        with a.group(r=Z*j*30):
            a.bar([0.,1.19,-2.489],[0.,1.63,-1.321],.287,.206,'ink',.046)
            a.box([0.,1.217,-2.639],[.137,.283,.147],'ivory',.047)
            a.box([0,1.937,-.07],[.486,.298,1.166],"redwood",.067)
            a.box([0,2.083,-.213],[.229,.153,.73],"gold",.032)
    for i,(r,z,mat) in enumerate([(1.886,-1.421,'ivory'),(2.422,-.757,'brass'),(3.221,.153,'paint'),(4.879,1.47,'brass')]):
        pivot=Z*z
        with a.group(pivot,joint=f'orbit{i}',pivot=pivot):
            a.collar(O,Z,r-.071,r+.071,.201,mat,64)
            a.ring(-Z*.126,Z,r,.037,'amber' if i!=2 else 'redhot',80,6)
            a.ring(Z*.117,Z,r,.052,'gold',80,6)
            for j in range(40):
                with a.group(r=Z*j*9):
                    a.box([0,r,-.124],[.054,.391 if j%5==0 else .161,.097],"gold" if j%5==0 else "salt")
                    if j%5==0:
                        a.box([0,r+.075,-.211],[.353,.374,.106],"ink",.047,Z*45,n=1)
                        a.box([0,r+.075,-.273],[.186,.189,.063],"amber",.014,Z*45,n=1)
            for s in [-1,1]:
                a.tube(Y*s*(r-.31),Y*s*(r+.352),.153,"teal",16)
                a.collar(Y*s*(r+.211),Y,.141,.216,.113,'gold',16)
    for j in range(8):
        v=Z*(22.5+j*45)
        o=rot(v)@Y*1.9+Z*1.1
        with a.group(o,r=v,joint='ray'+str(j),pivot=o):
            a.bar([0,-.463,0],[0,1.22,0],.34,.337,'ink',.076)
            a.tube(-Z*.471,Z*.47,.431,'steel',22,.076)
            a.tube(-Z*.546,-Z*.465,.326,'brass',20,.026)
            a.box([0,1.16,0],[.671,.89,.376],"paint",.103)
            a.prism([(-.451,.931),(.163,.794),(1.54,2.436),(1.392,4.291),(.576,5.167),(.772,3.763),(-.151,2.341)],
                -.173,.161,'ivory','z',.083)
            a.prism([(-.18,.992),(.149,.913),(1.31,2.556),(1.261,3.849),(.806,4.526),(.856,3.211)],
                -.263,-.17,'paint','z',.029)
            a.prism([(.113,1.472),(1.042,2.597),(1.191,3.463),(.924,3.128)],
                -.291,-.257,'amber','z')
            a.prism([(-.54,1.103),(-.147,1.44),(.491,4.06),(.239,5.623),(-.292,4.311)],
                .21,.382,'gold','z',.051)
            a.prism([(-.424,1.461),(-.113,1.873),(.307,4.413),(.161,4.891)],
                .151,.207,'garnet','z',.012)
            for k in range(5):
                a.box([-.229+k*.102,1.73+k*.206,-.202],[.25,.087,.126],"soot",.02,Z*23,n=1)
            a.sphere([.0,1.139,-.236],[.346,.391,.271],'ink',n=10,m=6)
            a.ring([.0,1.139,-.281],Z,.291,.042,'brass',20,5)
    for s in [-1,1]:
        with a.group([s*1.39,-.69,1.31],r=Y*s*12):
            turbine(a,O,.582,1.28,'ember')
    for i in range(5):
        p=np.array([.55*(i-2),-1.641,1.027])
        with a.group(p,joint='mail'+str(i),pivot=p):
            length=2.17+1.137*(2-abs(i-2))
            a.cable([O,-Y*.672,-Y*length*.74+Z*.724,-Y*length+Z*1.084],.069,'brass',8,13)
            a.tube(-Y*length+Z*1.084,-Y*(length+.678)+Z*1.081,.201,'paint',12,.029,end=.092)
            a.sphere(-Y*(length+.754)+Z*1.08,.218,'amber',n=10,m=6)
    a.save(rays=9,distance=.679)


def manta():
    a=Forge('manta')
    a.shell([(-1.397,.759,.472,.18,0),(-.864,1.287,.706,.296,.047),(-.143,1.473,.837,.353,.0),(.585,.968,.512,.226,-.096),(1.27,.196,.137,.046,-.078)],'night',.035,4)
    turbine(a,[0,.021,-1.279],.376,.542,'aqua')
    a.sphere([0,.317,-.431],[1.297,.187,1.523],'paint',n=18,m=9)
    a.box([0,.415,-.416],[.116,.061,.877],'gold',.017)
    for s in (-1,1):
        o=np.array([s*.542,.026,-.139])
        with a.group(o,joint='finL' if s<0 else 'finR',pivot=o,scale=[s,1.,1.]):
            a.prism([(-.173,-.771),(.466,-.731),(1.64,-.101),(2.368,.643),(2.729,1.487),(1.31,.827),(.36,1.043),(-.21,.637)],
                    -.083,.106,'ivory','y',.046)
            a.prism([(0,-.654),(.381,-.671),(1.83,.241),(2.493,1.241),(2.,.912),(.597,.006),(.22,.009)],
                    .107,.157,'paint','y',.021)
            a.prism([(.141,-.439),(.719,-.313),(1.53,.166),(1.382,.131),(.379,-.169)],.16,.186,'aqua','y')
            for j in range(5):
                x=.42+j*.286
                a.box([x,.119,.376+.064*j],[.062,.033,.437-.022*j],"ink",.008,Y*(17+j*5),n=1)
                a.sphere([x,-.096,.512],[.092,.03,.18],"tealhot",n=8,m=4)
            turbine(a,[.473,.019,.413],.176,.796,'mint',18)
    for j in range(6):
        p=np.array([0.,-.086,.94+j*.187])
        with a.group(p,joint='spine'+str(j),pivot=p):
            a.tube(O,Z*.297,.119-.011*j,'brass' if j%2 else 'teal',12,end=.082-.009*j)
            a.ring(Z*.21,Z,.081-j*.009,.012,'aqua',12,5)
            if j==5:a.sphere(Z*.431,[.108,.114,.59],"aqua",n=9,m=5)
    a.save(rays=8,distance=.148)


def shell():
    a=Forge("nautilus")
    a.sphere([0,.121,.24],[2.266,2.427,2.08],"ink",n=24,m=15)
    for i in range(16):
        with a.group(r=Z*(i*22.5)):
            a.box([0,1.048,.161],[.446,.336,.991],"paint" if i%4!=0 else 'brass',.079)
            a.box([0,1.222,.199],[.203,.079,.716],"ivory",.021)
            a.tube([0,.989,-.493],[0,1.031,-.317],.096,"amber",16)
    o=np.array([0.,0.,-.78])
    with a.group(o,joint='spiral',pivot=o):
        points=[]
        for a0 in np.linspace(.0,1.,103):
            ang=a0*3.6*pi
            r=.183+a0*.823
            points.append([r*cos(ang),r*sin(ang),.713*a0-.45])
        a.cable(points,.126,'ivory',9)
        a.cable(np.asarray(points)-Z*.106,.045,'mint',6)
    turbine(a,[0,-.027,-1.091],.434,.36,'mint')
    for i in range(8):
        v=Z*(22.5+i*45)
        p=rot(v)@Y*.952+Z*.561
        with a.group(p,r=v,joint='leaf'+str(i),pivot=p):
            a.prism([(-.173,0),(.187,0),(.731,1.426),(.199,1.092)],-.076,.106,"teal","z",.041)
            a.box([.302,.692,-.083],[.111,.894,.071],"aqua",.018,Z*-21)
    a.save(rays=8,distance=.271)


def chime():
    a=Forge("chime")
    a.spindle([(-.686,.229),(-.516,.413),(-.292,.49),(.318,.414),(.523,.196)],"paint",22,O,Y)
    for h,r in [(-.52,.421),(-.433,.471),(.162,.467),(.299,.442)]:
        a.ring(Y*h,Y,r,.034,"gold",24,6)
    turbine(a,[.0,-.043,-.446],.246,.258,'amber',21)
    a.tube(Y*.224,Y*.911,.061,'gold',14)
    with a.group(Y*.479,joint="rotor",pivot=Y*.479):
        a.ring(O,Y,.712,.041,"brass",32,6)
        a.ring(Y*.036,Y,.797,.019,"redhot",32,6)
        for j in range(5):
            with a.group(r=Y*j*72):
                a.bar(O,X*.716,.061,.071,"steel",.009)
                a.prism([(.214,-.062),(.712,-.198),(1.072,.143),(.838,.133),(.342,.142)],.023,.091,"ivory","y",.018)
    for s in [-1,1]:
        p=np.array([s*.247,-.497,.181])
        with a.group(p,joint='tagL' if s<0 else 'tagR',pivot=p):
            a.tube(O,-Y*.431,.019,"brass",8)
            a.box(-Y*.748,[.221,.666,.043],"garnet",.016)
            for j in range(3):a.box(-Y*(.554+.139*j)-Z*.026,[.094,.096,.017],'gold',.005,Z*45)
    a.save(rays=8,distance=.153)


if __name__=='__main__':
    sundial()
    manta()
    shell()
    chime()
