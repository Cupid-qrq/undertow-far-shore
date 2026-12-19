"""Sculpt the herbarium in native world units.
Leaf blades are parameterized geometry. Forking stems use parallel transport
rather than rigid Euler frames, preserving the normal of a twisting branch.
The game receives a handful of skinned-by-wind instanced GLBs.
"""
from forge import O, X, Y, Z, Pack, unit, ambient, frame, rot
import numpy as np
from scipy.interpolate import CubicSpline
from math import tau, pi, sin, cos, sqrt
import time

rng=np.random.default_rng(3712)
r=rng.uniform


def radial(angle):
    return np.array([cos(angle),0.,sin(angle)])


class Botany:
    def __init__(self):
        self.parts={}
        self.now=time.perf_counter()

    def piece(self,key,v,n,uv,f,tint=.0):
        parts=self.parts.setdefault(key,[])
        parts.append((np.asarray(v).reshape(-1,3),np.asarray(n).reshape(-1,3),np.asarray(uv).reshape(-1,2),np.array(f).reshape(-1,3),tint))

    def wood(self,path,width,n=12,segments=12,bend=.1,key='bark',drape=0.,fibre=1.):
        stations=np.asarray(path,dtype=float)
        course=np.linspace(0,1,len(path))
        t=np.linspace(0,1,segments)
        pts=CubicSpline(course,stations)(t)
        dirs=unit(np.gradient(pts,axis=0))
        rs=np.array([width]*len(t)) if np.isscalar(width) else np.interp(t,course,width)
        dist=np.cumsum(np.r_[0,np.linalg.norm(np.diff(pts,axis=0),axis=1)])
        tangent=frame(dirs[0])[:,0]
        rings=[]
        normals=[]
        uv=[]
        indices=[]
        start=r(0.,6.3)
        angle=np.linspace(0,tau,n+1)
        pleat=r(2.,3.3)
        for j,dir in enumerate(dirs):
            tangent=unit(tangent-np.dot(tangent,dir)*dir)
            normal=np.cross(dir,tangent)
            a=angle+start+np.cos(t[j]*5.32+1.45)*bend*2.3+fibre*t[j]*.24
            offset=np.cos(a)[:,None]*tangent+np.sin(a)[:,None]*normal
            d=1.+bend*(np.cos(angle*5+pleat*t[j])+.62*np.sin(angle*8+1.4*t[j])+.21*np.sin(angle*13+1.3*start))
            ring=offset*d[:,None]*rs[j]
            ring[:,1]*=1.+drape
            rings.append(ring+pts[j])
            uv.append(np.column_stack((angle*rs[0],np.full(n+1,dist[j]))))
            normals.append(offset)
            if j:
                base=j*(n+1)
                indices.extend([(k-n-1,k-n,k) for k in range(base,base+n)])
                indices.extend([(k-n-1,k,k-1) for k in range(base+1,base+n+1)])
        geo=np.array(rings)
        tangents=np.roll(geo[:,:n],-1,axis=1)-np.roll(geo[:,:n],1,axis=1)
        tangents=np.concatenate((tangents,tangents[:,:1]),axis=1)
        ns=unit(np.cross(tangents,np.gradient(geo,axis=0)))
        self.piece(key,geo,ns,uv,indices,r(.1,.91))
        return pts

    def blade(self,p,delta,width,down,segments=4,roll=0.,key='leaf',hue=None,waves=.0,heart=.0,curve=0.,furl=.063):
        front=unit(delta)
        length=np.linalg.norm(delta)
        if abs(front[1])>.965:
            east=unit(np.cross(X,front))
        else:east=unit(np.cross(Y,front))
        sky=unit(np.cross(front,east))
        side=east*cos(roll)+sky*sin(roll)
        up=sky*cos(roll)-east*sin(roll)
        a=np.linspace(0.,1.,segments+1)
        half=np.maximum(.026,np.sin(a*pi)**.645*(1.-heart*a)+np.sqrt(1.-a)*heart)
        sweep=width*.5*half
        ridge=np.asarray(p)+np.asarray(delta)*a[:,None]-Y*(a*a*down*length)[:,None]+side*(curve*width*np.sin(a*pi))[:,None]
        deriv=unit(np.gradient(ridge,axis=0))
        vertices=[]
        normals=[]
        uv=[]
        faces=[]
        for j in range(len(a)):
            base=j*3
            sky=unit(np.cross(deriv[j],side))
            height=width*furl*half[j]
            t=a[j]
            for k in [-1,0,1]:
                edge=abs(k)
                displacement=sin(t*21.+k*2.)*waves*edge*width
                v=ridge[j]+side*k*sweep[j]+up*(displacement-edge*height)
                vertices.append(v)
                normals.append(unit(sky+side*.46*k))
                uv.append([.5+k*.5,t])
            if j:
                for i in [base,base+1]:
                    faces.append([i-3,i,i+1])
                    faces.append([i-3,i+1,i-2])
        self.piece(key,vertices,normals,uv,faces,r(.08,.893) if hue is None else hue)

    def crown(self,pos,count,scale=1.):
        # Broad masses are many individual spoon-shaped blades, no alpha sorting.
        angle=r(.0,6.)
        u=(np.arange(count)[:,None]+rng.random((count,1))*.4)*2.39998+angle
        side=np.column_stack([np.cos(u),np.zeros_like(u),np.sin(u)])
        lateral=np.cross(Y,side)
        k=rng.uniform(.69,1.33,(count,1))*scale
        far=rng.uniform(.0,1.,(count,1))**.47
        center=pos+(side*far*[2.54,.0,2.54]+Y*r(-.71,.91,(count,1))*(1.53-far*.91))*scale
        front=side*.63+Y*r(-.67,.71,(count,1))
        cross=lateral*r(.14,.35,(count,1))+Y*r(-.28,.28,(count,1))
        v=np.stack([center-front*k*.41,center+k*cross,center+Y*k*.079,center-k*cross,
                    center+front*k*.57-Y*k*.134],axis=1)
        norm=unit(np.cross(front,cross)-Y*.41)
        n=unit(norm*np.sign(norm[:,1:2]))*.6+(Y+side*.55)*.4
        n=unit(n[:,None,:]*np.ones((1,5,1))+r(-.094,.094,(count,5,3)))
        uv=np.tile(np.array([[.5,.0],[1.,.46],[.5,.46],[.0,.46],[.5,1.]]),(count,1))
        off=np.arange(count)[:,None,None]*5
        f=off+np.array([[0,2,1],[0,3,2],[3,4,2],[2,4,1]])
        self.piece("leaves",v,n,uv,f,r(.03,.91))

    def save(self,name,rays=5,distance=.67):
        data=[]
        offset=0
        for key,parts in self.parts.items():
            v,n,uv,t,shade=[],[],[],[],[]
            count=0
            for a,b,c,idx,hue in parts:
                v.append(a);n.append(b);uv.append(c);t.append(count+idx)
                shade.append(np.full(len(a),hue));count+=len(a)
            data.append((key,np.concatenate(v),np.concatenate(n),np.concatenate(uv),np.concatenate(t),np.concatenate(shade)))
        v=np.concatenate([d[1] for d in data]).astype("f4")
        n=np.concatenate([d[2] for d in data]).astype("f4")
        indices=[]
        for d in data:
            indices.append(offset+d[4])
            offset+=len(d[1])
        f=np.concatenate(indices).astype("i4")
        ao=ambient(v,n,f,distance,rays) if rays else np.ones(len(v))
        stream=Pack()
        offset=0
        for key,a,b,c,idx,hue in data:
            stream.mesh(key,a,b,c,np.column_stack([ao[offset:offset+len(a)],hue]),idx,O)
            offset+=len(a)
        size=stream.write(name)
        print(f'{name:>17}  tris {len(f):7}  verts {len(v):7} {size/1e6:.2f} MB  {time.perf_counter()-self.now:.2f}s',flush=True)


def ark():
    d=Botany()
    d.wood([[0,-3,0],[0,1,0],[-1,5,-1],[-1,10,-1],[2.1,19,2.67],[1.5,25.,3.],
            [-2,33,1.7],[.1,43.,-3.],[-1.,49.,-1.]], [8.,6.3,4.76,4.1,3.74,3.6,2.8,1.7,.32],44,83,.112)
    tips=[]
    # Buttress roots with braided companion strands and hanging aerial roots.
    for i in range(23):
        a=tau/23.*i+r(-.14,.14)
        out=radial(a)
        side=radial(a+pi/2)
        tip=out*r(12.,21.)+side*r(-3.2,3.2)
        ht=r(5.,15.)
        narrow=r(.73,1.32)
        path=[out*2.5+Y*ht+side*r(-1.2,1.2),out*3.67+side*r(-1.,1.)+Y*ht*.57,
              out*5.36+side*r(-1.,1.)+Y*r(1.05,3.17),out*8.14+Y*.36,
              tip*.76+Y*r(-.36,.74),tip-Y*.71]
        d.wood(path,np.array([.57,1.14,2.07,1.21,.97,.32])*narrow,15,24,.096,drape=.22)
        snarl=[u+side*r(-1.,1.)+Y*.64 for u in path]
        d.wood(snarl,[.19,.41,.53,.39,.25,.034],9,22,.073)
        d.wood([path[2],path[3]+side*2.,path[4]+side*3.,tip+side*6.-Y*1.14],
               [.89,.78,.41,.12],9,14,.093)
    for i in range(16):
        a=tau/16.*i
        track=[]
        for k in range(10):
            height=3+k*3.7
            b=radial(a+k*.164)*(4.27-.167*k)
            b+=np.array([-1.+3.*sin(k*.54),height,-2.+3.*sin(k*.441)])
            track.append(b)
        d.wood(track,np.linspace(.93,.22,10),10,44,.104)
    # Four tiers of twisting sun-seeking scaffold boughs.
    for i in range(18):
        angle=2.39996*i
        out=radial(angle)
        side=radial(angle+pi*.5)
        y=10.8+i*1.39
        apex=out*(27.-i*.69+r(-2.,3.))+Y*(y+r(7.,16.7))+side*r(-6.,6.)
        base=Y*y
        a=base+out*5.82+Y*r(3.,8.)+side*r(-1.,3.)
        b=base*.48+apex*.52+Y*r(-1.,4.)+side*r(-3.,3.)
        c=base*.23+apex*.77+Y*r(-2.,3.)+side*r(-3.,3.)
        path=d.wood([base,a,b,c,apex],[2.42,1.89,1.32,.74,.284],16,27,.093)
        tips.append(apex)
        for twig in range(7):
            u=path[int(r(10.,26.))]
            end=u+side*r(-9.43,9.43)+out*r(.91,4.3)+Y*r(1.47,6.71)
            mid=(u+end)*.5+side*r(-.86,1.94)+Y*r(-.78,1.81)
            p3=end+out*r(.43,1.43)+Y*r(1.,2.1)
            d.wood([u,mid,end,p3],[.63,.43,.24,.046],8,9,.087)
            tips.extend([end,p3,mid])
            fork=mid+side*r(-5.21,5.61)+Y*r(.63,3.41)
            d.wood([mid,mid*.5+fork*.5+out*1.21,fork],[.29,.18,.019],6,7,.071)
            tips.append(fork)
        for j in range(8):
            loc=path[int(r(11.,27.))]
            drop=r(3.4,min(loc[1]+1.,20.1))
            bend=side*r(-.72,.81)+out*r(-.64,.67)
            wid=r(.104,.296)
            d.wood([loc,loc-Y*drop*.19+bend,loc-Y*drop*.54+bend*.34,
                   loc-Y*drop*.83+bend*.61,loc-Y*drop+bend*1.04],
                   np.array([1.,.64,.54,.37,.084])*wid,6,15,.04)
    for i,p in enumerate(tips):
        sc=r(.82,1.65)
        d.crown(p,126 if i%2 else 96,sc)
    d.save("banyan",9,3.1)


def understory():
    for name in ['taro','alocasia','canna']:
        d=Botany()
        for j in range(12):
            a=2.3999*j
            out=radial(a)
            factor=(j+.4)/12
            h=Y*(.34+1.28*factor+r(.0,.25))
            p=out*r(.0,.12)
            end=p+h+out*r(.2,.87)*(1.2-factor)
            d.wood([p,p+h*.51+out*.09,end],[.029,.022,.013],6,6,.013,key="stem")
            length=r(.64,1.48)
            v=unit(out*(1.14-factor*.47)+Y*(factor-.21))*length
            width=r(.32,.91)*sqrt(length)
            if name=="taro":
                d.blade(end,v,width,.44,10,r(-.67,.67),waves=.043,heart=.68,curve=.21)
            elif name=="alocasia":
                n=unit(np.cross(out,Y))
                for k in range(13):
                    mid=k/13.
                    base=end+v*mid-Y*mid**2*.415
                    line=v/13.-Y*(.415*((mid+1./13.)**2-mid*mid))
                    for sign in [-1,1]:
                        b=base+line*.5
                        w=width*(.41+.5*sin(pi*mid)**.56)
                        d.blade(b,line*1.62+n*w*sign*.57-Y*.132,w*.32,.19,3,roll=sign*r(.0,.38),waves=.11)
                d.wood([end,end+v*.5-Y*.104,end+v-Y*.415],[.024,.017,.006],5,8,.017,key="stem")
            else:
                d.blade(end,v*1.51,width*.5,.28,9,r(-.7,.61),curve=.2,waves=.079)
                if j%3==0:
                    for k in range(5):
                        direction=radial(k*1.615)*.133+Y*.241
                        d.blade(end+Y*k*.08,direction,.143,.11,4,key="bloom",heart=.3,waves=.039)
        d.save(name,6,.82)
    ivy=Botany()
    for j in range(7):
        base=radial(tau*j/7.)*r(.12,.35)
        length=r(2.25,5.1)
        stem=ivy.wood([base,base-Y*.91+X*r(-.18,.18),base-Y*length*.61+Z*.23,
                   base-Y*length+Z*r(.22,.59)],[.021,.018,.013,.005],5,26,.04,key='stem')
        for k,point in enumerate(stem):
            direction=radial(k*2.399+j)*r(.09,.24)-Y*.168
            ivy.blade(point,direction,r(.11,.196),.37,3,heart=.77,waves=.046)
    ivy.save('tendrils',6,.37)
    lotus=Botany()
    for i in range(12):
        a=tau*i/12
        out=radial(a)
        lotus.blade(O,out*.624,.396,-.039,3,r(-.19,.19),heart=.11,curve=.09,waves=.05)
    for i in range(25):
        a=i*2.4
        u=i/25.
        out=radial(a)
        lotus.blade(Y*.041,out*(.327-.24*u)+Y*(.146+.248*u),.149,-.063,6,r(-.2,.2),key='petal',furl=.19)
    lotus.wood([Y*.031,Y*.205],[.036,.056],10,4,key='bloom')
    lotus.save('lotus',8,.4)


if __name__=="__main__":
    ark()
    understory()
