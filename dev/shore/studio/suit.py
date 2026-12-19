"""Dive suit glove sculpts with separate support, carrying and reach poses."""
from identity import *

def glove_rail(d,p,q,bias):
    d.bar(p,q,6.1,3.7,"steel",1.22,up=bias)

def finger(d,nodes,radius,nail_side,armored=True):
    # Three phalanges and narrow flexible gussets.
    path=np.array(nodes,float)
    r=radius
    shift=np.array(nail_side,float)
    for i,(a,b) in enumerate(zip(path,path[1:])):
        a=np.array(a);b=np.array(b);along=unit(b-a)
        d.tube(a-along*r*.24,b+along*r*.28,r,"rubber",n=15,bev=r*.46,end=r*.963)
        d.sphere(a-along*.26,(r*2.13,r*2.03,r*2.18),"leather",frame(along),n=14,m=8)
        outside=unit(shift-along*np.dot(shift,along))
        if np.linalg.norm(outside)>.01:
            length=np.linalg.norm(b-a)
            mid=a*.52+b*.48
            mat=frame(along,outside)
            if armored and i<2:
                d.box(mid+outside*(r*.913),[r*1.42,5.4,length*.76],"band" if i else "ash",2.3,mat)
                if not i:d.box(mid+along*2.+outside*(r*.92+3.),[r*1.14,1.7,length*.22],"nick",.6,mat)
            if i==2:
                d.box(mid-outside*r*.876,[r*1.37,4.8,length*.93],"seal",2.,mat)
            d.ring(a+along*r*.55,along,r*.94,r*.092,"seal",16,5)
        r*=.942
    d.sphere(path[-1],(r*1.91,r*2.01,r*2.2),"rubber",frame(along),n=14,m=9)

def left():
    # World-space millimetres in carrier coordinates.
    d=Forge("palm",.001)
    d.sphere([-57,-76,-211],[63,96,126],"leather",(4,-16,-24),power=.82)
    d.sphere([-83,-101,-170],[65,87,84],"weave",(1,42,0),power=.75)
    for k in range(4):
        z=-169-25*k
        finger(d,[[-51,-94,z],[-18,-95,z+1],[13,-83,z-2],[36,-64,z-4]],12.74-k*.393,
               [0,-1,.036])
    finger(d,[[-76,-54,-174],[-78,-26,-193],[-76,0,-212],[-71,21,-226]],15.88,[-1,.12,.0],False)
    d.sphere([-77,-41,-183],[37,46,60],"weave",(34,0,0))
    d.sphere([-77,-69,-218],[32,66,101],"weave",(7,-8,-18),power=.69)
    for j in range(4):
        p=np.array([-78-j*1.25,-83,-175-j*25])
        d.box(p,[13,39,21],"band",5,(-9,-6,-29))
        d.box(p+[-7,1,0],[7,24,16],"steel",3,(-9,-6,-29))
    for i in range(2):
        d.cable([[-80,-84-i*17,-267],[-97,-95-i*17,-230],[-101,-101-i*17,-192],[-115,-115-i*17,-150]],3.12,"soot",7,13)
    d.sphere([-102,-113,-146],[77,75,73],"seal",power=.63)
    d.save(16,.063)

def right():
    d=Forge("fist",.001)
    d.sphere([36,-88,133],[66,109,76],"rubber",(-11,10,-12),power=.72)
    d.sphere([48,-104,168],[73,82,91],"strap",(-17,26,-10),power=.78)
    d.sphere([61,-82,125],[32,94,74],"weave",(-14,10,0),power=.71)
    for j in range(4):
        y=-49-j*24
        dz=j*6.
        finger(d,[[42,y,102+dz],[22,y,72+dz],[-6,y-2,65+dz],[-27,y-4,73+dz]],12.6-.42*j,[.31,0,-1.])
    finger(d,[[26,-59,152],[-9,-58,143],[-36,-54,123],[-38,-53,91]],15.,[-1,.4,.5])
    d.sphere([.0,-79,159],[46,59,33],"weave",(-18,0,-6),power=.67)
    d.box((72,-79,135),(15,68,46),"soot",6,r=(-16,13,1))
    d.box((79,-81,135),(5,54,39),"paint",2,r=(-16,13,1))
    d.sphere([51,-112,186],[71,79,85],"seal",power=.81)
    d.save(16,.069)

def reach():
    d=Forge("reach",.001)
    d.sphere((0,3,-58),(105,52,112),"rubber",power=.74)
    d.sphere((0,-.5,-14),(81,61,76),"weave",power=.7)
    for j in range(4):
        x=33.-j*23.8
        v=x*.38
        L=[94,103,95,77][j]
        finger(d,[(x,2,-94),(x+v*.33,12,-94-L*.42),(x+v*.8,13,-94-L*.77),(x+v,3,-94-L)],12.7-j*.45,[0,1,0])
    finger(d,[(41,-1,-34),(65,-2,-48),(78,5,-68),(91,6,-91)],16.,[1,.1,0])
    d.box((0,24,-53),(73,12,64),"band",5)
    d.box((0,30,-53),(62,9,56),"steel",3)
    for k,r,m in [(34.,24.,"seal"),(36.,19.,"brass"),(38.,17.,"darkglass"),(40.,12.,"aqua")]:
        d.tube([0,k-2,-53],[0,k+3.4,-53],r,m,22,1.2)
    d.ring([0,45.,-53],Y,6.,3.2,"plasma",20,7)
    d.save(16,.072)

def sleeve():
    d=Forge("sleeve",.001)
    profiles=[]
    for j in range(37):
        t=j/36.
        radius=44.+t*34.+8.*sin(pi*t)**2
        a=np.arange(32)/32.*tau
        crease=np.sin(a*2.7+j*.82)*3.67+np.cos(a*5.-j*.74)*1.66+2.53*np.sin(a*1.63+j*2.31)
        r=radius+crease
        profiles.append(np.column_stack((np.cos(a)*r,np.sin(a)*r*.96,np.full(32,64+t*392))))
    d.loft(profiles,"cloths")
    for j in [1.,-1.]:
        d.cable([(5.,j*49.,103.),(7.,j*63.,174.),(-8.,j*69.,228.),(-12.,j*78.,329.),(-11.,j*81.,441.)],2.13,"seal",7,25)
    d.spindle([(0.,34.),(6,39),(11,39),(18,42),(43,44),(64,46),(81,51),(112,52)],"rubber",32)
    for i in range(5):
        d.ring(Z*(6.+i*6.75),Z,39+i*1.122,3.3,"ink",28,7)
    for z0,z1,rad,c in [(31,47,53,"band"),(47,58,55,"ash"),(56,60,52,"nick"),(61,67,52,"orange"),
                        (66,79,57,"ink"),(74,91,56,"silver"),(86,106,58,"soot"),(98,115,58,"paint")]:
        d.tube((0,0,z0),(0,0,z1),rad,c,28,2.3)
    for i in range(14):
        with d.group(r=(0,0,i*360./14)):
            d.box((0,54,80),(13,9,26),"steel",2.4)
            if i%2==0:d.box((0,58,80),(6,4,12),"mint" if i in [0,2,12] else "warning",1.4)
    d.tube([0,0,131],[0,0,185],63,"strap",32,2.3,end=68)
    for z,r in [(133,63),(184,68)]:
        d.ring([0,0,z],Z,r,2.33,"ash",32,7)
    d.tube([0,0,244],[0,0,276],77,"salt",32,2.3,end=79)
    d.prism([(-48,109),(-34,81),(32,82),(53,123),(44,197),(24,212),(-34,207),(-47,161)],42,70,"band","y",4)
    d.prism([(-46,111),(-32,89),(30,87),(46,124),(40,197),(21,207),(-31,205),(-42,161)],66,78,"ivory","y",4)
    d.tube((0,74,137),(0,88,137),39.3,"ink",32,2.)
    d.tube((0,86,137),(0,94,137),37.4,"brass",42,1.)
    d.tube((0,92,137),(0,97,137),33.6,"darkglass",40,1.)
    for r in [22,31.4]:d.ring([0,97,137],Y,r,.83,"aqua",48,5)
    for i in range(32):
        with d.group([0,97,137],[0,360.*i/32,0]):
            d.box([0,1,-27],(1.5,1.35,5.7 if i%4==0 else 2.7),"amber" if i<11 else "logo")
    emblem(d,[0,98,137],14.,Y,"aqua")
    for sign in [-1.,1.]:
        d.fastener((sign*29,78.33,187),Y,4.)
        d.box((sign*56,18,152),(21,36,51),"ink",5)
        d.box((sign*65,19,146),(6,25,32),"orange",2)
        d.fastener((sign*68,19,146),sign*X,7.)
    mark(d,"T / 07",[0,78.91,191],8.86,"ink",X,-Z)
    d.save(20,.105)

if __name__=="__main__":
    left();right();reach();sleeve()
