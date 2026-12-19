"""Far Shore · offline hard surface and organic mesh studio.

All coordinates use the game's right-handed x/right, y/up, -z/forward basis.
Bevels are cut with Blender BMesh. Multi-part meshes carry a shared material
atlas index, edge mask, baked occlusion and variation in their UVs.
The packaged game needs neither Python, mesh processing tools nor network.
"""
import os, math, struct, json, time, hashlib
from pathlib import Path
from contextlib import contextmanager
from math import cos, sin, radians, pi, tau, atan2
from collections import defaultdict
ROOT=Path(__file__).resolve().parents[3]
os.environ.setdefault("BLENDER_USER_CONFIG",str(ROOT/'.tools/bconf'))
import numpy as np
import bpy, bmesh
from embreex.rtcore_scene import EmbreeScene
from embreex.mesh_construction import TriangleMesh
from scipy.spatial.transform import Rotation

X=np.array([1.,0.,0.])
Y=np.array([0.,1.,0.])
Z=np.array([0.,0.,1.])
O=X*0
EPS=1e-9
PALETTE=("ink band soot ash nick silver salt ivory orange paint ochre brass gold moss teal blue cherry "
         "rubber leather cloths weave strap seal lens darkglass chalk redhot amber lamp mint aqua plasma ultra "
         "night pearl wine walnut jade garnet cobalt tide plum ember ice pearlhot bloom iridium cable "
         "logo warning emerald tealhot sandstone redwood wood lightskin steel line skylight scarlet hotpink").split()
assert len(PALETTE)<=64
INDEX={m:i for i,m in enumerate(PALETTE)}

def unit(v):
    a=np.asarray(v)
    return a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),EPS)
def rot(v):
    a=np.asarray(v)
    return a if a.shape==(3,3) else Rotation.from_euler("xyz",a,degrees=True).as_matrix()
def frame(direction,up=Y):
    z=unit(direction)
    if abs(np.dot(z,up))>.985:up=X if abs(z[0])<.9 else Z
    x=unit(np.cross(up,z))
    return np.stack([x,np.cross(z,x),z],axis=1)
def rounded(w,h,r,segments=2):
    r=min(r,w*.498,h*.498)
    if r<1e-7:return [(-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2)]
    coords=[]
    for i,(x,y) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
        for j in range(segments+1):
            a=pi*.5*(i+j/segments)
            coords.append((x*(w/2-r)+cos(a)*r,y*(h/2-r)+sin(a)*r))
    return coords
def oval(w,h,n=24,m=1.,start=0):
    v=np.arange(n)*(tau/n)+start
    t=np.column_stack((np.cos(v),np.sin(v)))
    return (np.sign(t)*np.abs(t)**m)*[w*.5,h*.5]
def ringfaces(stations,n,caps=True,closed=False):
    faces=[]
    if caps and not closed:faces.extend((tuple(reversed(range(n))),tuple(range((stations-1)*n,stations*n))))
    for i in range(stations if closed else stations-1):
        a=i*n;b=((i+1)%stations)*n
        for j in range(n):
            t=(j+1)%n
            faces.append((a+j,a+t,b+t,b+j))
    return faces

class Forge:
    def __init__(self,key,scale=1.,seed=7127):
        self.name=key
        self.rng=np.random.default_rng(seed)
        self.objects=defaultdict(list)
        self.pivots={}
        self.current="carapace"
        self.pos=O
        self.basis=np.eye(3)
        self.scale=scale
        self.n_parts=0
        self.since=time.perf_counter()
        self.part_offsets={}
    def point(self,p):return self.basis@np.asarray(p,dtype=float)+self.pos
    @contextmanager
    def group(self,at=O,r=O,scale=1.,joint=None,pivot=None):
        old=(self.pos,self.basis,self.current)
        self.pos=self.point(at)
        self.basis=self.basis@rot(r)*np.asarray(scale)
        if joint is not None:
            self.current=joint
            if pivot is not None:self.pivots[joint]=self.point(pivot)
            elif joint not in self.pivots:self.pivots[joint]=self.pos
        yield self
        self.pos,self.basis,self.current=old

    def piece(self,vertices,faces,mat,bevel=0.,segments=2,smooth=True,sharpen=1.,double=False):
        if len(vertices)<3 or not faces:return
        idx=INDEX[mat]
        verts=np.asarray(vertices)@self.basis.T+self.pos
        mesh=bmesh.new()
        try:
            nodes=[mesh.verts.new(v) for v in verts]
            for face in faces:
                mesh.faces.new(tuple(nodes[i] for i in face))
            if not double:
                bmesh.ops.recalc_face_normals(mesh,faces=list(mesh.faces))
            mesh.normal_update()
            if bevel>0:
                edges=[e for e in mesh.edges if e.is_manifold and e.calc_face_angle(0)>.45]
                if edges:
                    res=bmesh.ops.bevel(mesh,geom=edges,offset=bevel,segments=segments,profile=.5,
                        affect="EDGES",clamp_overlap=True,material=1)
                    for f in res['faces']:f.material_index=1
            bmesh.ops.triangulate(mesh,faces=list(mesh.faces),quad_method="BEAUTY",ngon_method="BEAUTY")
            mesh.normal_update()
            mesh.verts.index_update()
            v=np.array([v.co[:] for v in mesh.verts],np.float32)
            ff=[face for face in mesh.faces if face.calc_area()>EPS*EPS]
            if not ff:return
            t=np.array([[v.index for v in face.verts] for face in ff],dtype=np.int32)
            n=np.asarray([face.normal[:] for face in ff],np.float32)
            if smooth:
                norm=np.zeros_like(v)
                for k in range(3):
                    a=v[t[:,k]]
                    b=unit(v[t[:,(k+1)%3]]-a)
                    c=unit(v[t[:,(k-1)%3]]-a)
                    angles=np.arccos(np.clip((b*c).sum(1),-1.,1.))
                    if bevel:
                        is_b=np.asarray([f.material_index>0 for f in ff])
                        angles*=np.where(is_b,.61,1.95*sharpen)
                    np.add.at(norm,t[:,k],n*angles[:,None])
                norm=unit(norm)
            else:
                v=v[t.reshape(-1)]
                t=np.arange(len(v),dtype='i4').reshape(-1,3)
                norm=n.repeat(3,axis=0)
            edge=np.zeros(len(v),dtype='f4')
            if bevel:
                bevs=t[np.asarray([f.material_index>0 for f in ff])]
                if len(bevs):
                    edge[bevs.reshape(-1)]=1.
                    edge[t[np.asarray([f.material_index==0 for f in ff])].reshape(-1)]=.02
            if double:t=np.concatenate((t,t[:,::-1]))
            uv=np.column_stack([np.full(len(v),(idx+.5)/64.),edge])
            self.objects[self.current].append((v,norm,uv,t,self.rng.random()))
            self.n_parts+=1
        finally:mesh.free()
    def loft(self,sections,mat,bevel=0.,segments=2,caps=True,closed=False,smooth=True,double=False):
        count=len(sections[0])
        v=np.concatenate(sections)
        faces=ringfaces(len(sections),count,caps,closed)
        self.piece(v,faces,mat,bevel,segments,smooth=smooth,double=double)
    def prism(self,coords,start,end,mat,axis="x",bevel=0.,segments=2,at=O,r=O):
        axes={"z":(0,1,2),"x":(2,1,0),"y":(0,2,1)}
        def section(d):
            return np.array([(a,b,d) for a,b in coords])[:,axes[axis]]
        with self.group(at,r):
            self.loft([section(start),section(end)],mat,bevel,segments,smooth=bool(bevel))
    def box(self,p,size,mat,b=0.,r=O,n=2):
        w,h,d=size
        self.prism(rounded(w,h,0.),-d*.5,d*.5,mat,"z",b,n,p,r)
    def bar(self,a,b,w,h,mat,bev=0.,roll=0.,up=Y):
        a,b=np.asarray(a),np.asarray(b)
        self.box((a+b)*.5,(w,h,np.linalg.norm(b-a)),mat,bev,frame(b-a,up)@rot([0,0,roll]))
    def shell(self,profile,mat,bevel=.0,sharp=2,smooth=True):
        # z, width, height, crown radius, centre y, [centre x]
        sections=[]
        for z,w,h,c,y,*other in profile:
            dx=other[0] if other else 0
            sections.append(np.array([[x+dx,v+y,z] for x,v in rounded(w,h,c,sharp)]))
        self.loft(sections,mat,bevel,smooth=smooth)
    def spindle(self,profile,mat,n=28,at=O,axis=Z,angle=0.,bevel=.0,closed=False,smooth=True):
        rings=[]
        for d,radius,*ry in profile:
            ring=oval(2*radius,2*(ry[0] if ry else radius),n,start=angle)
            rings.append(np.column_stack([ring,np.full(n,d)]))
        with self.group(at,frame(axis)):
            self.loft(rings,mat,bevel,closed=closed,smooth=smooth)
    def tube(self,a,b,radius,mat,n=20,bev=0.,end=None,flat=False):
        a=np.asarray(a);d=np.asarray(b)-a
        length=np.linalg.norm(d)
        if length<1e-6:return
        end=radius if end is None else end
        if bev:
            z=min(bev,radius*.62,end*.62,length*.43)
            profile=[(0,radius-z),(.27*z,radius-.29*z),(z,radius),(length-z,end),(length-.27*z,end-.29*z),(length,end-z)]
        else:profile=[(0,radius),(length,end)]
        self.spindle(profile,mat,n,a,d,smooth=not flat)
    def ring(self,p,axis,radius,thick,mat,n=32,m=8,stretch=1.):
        prof=[(sin(tau*i/m)*thick*stretch,radius+cos(tau*i/m)*thick) for i in range(m)]
        self.spindle(prof,mat,n,p,axis,closed=True)
    def collar(self,p,axis,inner,outer,length,mat,n=32,bev=0.,flat=False):
        h=length*.5
        prof=[(-h,outer),(h,outer),(h,inner),(-h,inner)]
        self.spindle(prof,mat,n,p,axis,bevel=bev,closed=True,smooth=not flat)
    def sphere(self,p,size,mat,r=O,n=20,m=12,power=1.):
        if np.isscalar(size):size=np.ones(3)*size
        with self.group(p,r):
            rings=[]
            for a in np.linspace(-1.564,1.564,m+1):
                radius=abs(cos(a))**power
                ring=oval(size[0]*radius,size[1]*radius,n,power)
                rings.append(np.column_stack([ring,np.full(n,size[2]*.5*np.sign(a)*abs(sin(a))**power)]))
            self.loft(rings,mat)
    def cable(self,points,radius,mat,n=8,steps=0):
        pts=np.asarray(points,dtype=float)
        if steps:
            from scipy.interpolate import CubicSpline
            pts=CubicSpline(np.linspace(0,1,len(points)),pts)(np.linspace(0,1,steps))
        tubes=[]
        dirs=unit(np.gradient(pts,axis=0));basis=frame(dirs[0])
        for i,(p,tan) in enumerate(zip(pts,dirs)):
            basis=frame(tan,basis[:,1])
            r=radius if np.isscalar(radius) else radius[i]
            tubes.append(p+oval(r*2,r*2,n)@basis[:,:2].T)
        self.loft(tubes,mat)
    def fastener(self,p,axis,r,depth=.0,outer="nick",mark="ink"):
        d=unit(axis);p=np.asarray(p)
        if depth>0:self.tube(p-d*depth,p,r*1.36,"soot",12,bev=r*.11)
        self.tube(p,p+d*r*.315,r,outer,10,r*.108)
        self.tube(p+d*r*.317,p+d*r*.34,r*.45,mark,6,flat=True)

    def assemble(self):
        data={};base=0
        for key,parts in self.objects.items():
            vertices=[];normals=[];uvs=[];faces=[];random=[]
            count=0
            for v,n,u,t,hue in parts:
                vertices.append(v)
                normals.append(n)
                uvs.append(u)
                faces.append(t+count)
                random.append(np.full(len(v),hue))
                count+=len(v)
            data[key]=(np.concatenate(vertices)*self.scale,np.concatenate(normals),np.concatenate(uvs),
                       np.concatenate(faces),np.concatenate(random))
        return data

    def save(self,rays=8,distance=.12,preview=False):
        data=self.assemble()
        vertices=[];normals=[];faces=[]
        count=0
        for v,n,u,t,h in data.values():
            vertices.append(v);normals.append(n);faces.append(t+count)
            count+=len(v)
        vertices=np.concatenate(vertices).astype("f4")
        normals=np.concatenate(normals).astype("f4")
        faces=np.concatenate(faces).astype("i4")
        ao=ambient(vertices,normals,faces,distance,rays) if rays else np.ones(count)
        stream=Pack()
        offset=0
        for key,(v,n,u,t,h) in data.items():
            pivot=np.asarray(self.pivots.get(key,O))*self.scale
            stream.mesh(key,v-pivot,n,u,np.column_stack([ao[offset:offset+len(v)],h]),t,pivot)
            offset+=len(v)
        result=stream.write(self.name)
        print(f"{self.name:>17}  parts {self.n_parts:4}  joints {len(data):3}  tris {len(faces):7}  verts {count:7}  {result/1e6:.2f} MB  {time.perf_counter()-self.since:.2f}s",flush=True)
        return len(faces)

def ambient(v,n,f,distance,rays):
    scene=EmbreeScene()
    obj=TriangleMesh(scene,v,f)
    random=np.random.default_rng(64511)
    out=np.zeros(len(v),dtype="f4")
    offset=distance*.00096
    for start in range(0,len(v),8192):
        a=n[start:start+8192]
        origin=v[start:start+len(a)]+a*offset
        dirs=random.standard_normal((len(a),rays,3),dtype="f4")
        direction=unit(unit(dirs)+a[:,None,:]).reshape(-1,3).astype("f4")
        starts=origin.repeat(rays,axis=0)
        d=scene.run(starts,direction,query="DISTANCE")
        vis=np.clip(d.reshape(-1,rays)/distance,0,1)**.52
        out[start:start+len(a)]=vis.mean(1)
    return out

class Pack:
    def __init__(self):
        self.doc={"asset":{"version":"2.0","generator":"UNDERTOW / Forge"},
                  "scene":0,"scenes":[{"nodes":[]}],"nodes":[],"meshes":[],"accessors":[],"bufferViews":[]}
        self.buf=bytearray()
    def send(self,a,kind="VEC3",bounds=False):
        d=self.doc;idx=kind=="SCALAR"
        code=5126
        if idx:code=5123 if a.max()<65535 else 5125
        a=np.asarray(a,dtype={5123:"<u2",5125:"<u4",5126:"<f4"}[code])
        assert np.isfinite(a).all()
        view={"buffer":0,"byteOffset":len(self.buf),"byteLength":a.nbytes,"target":34963 if idx else 34962}
        self.buf+=a.tobytes()
        self.buf+=bytes(-len(self.buf)%4)
        acc={"bufferView":len(d["bufferViews"]),"count":len(a),"componentType":code,"type":kind}
        if bounds:acc.update(min=a.min(0).tolist(),max=a.max(0).tolist())
        d["bufferViews"].append(view);d["accessors"].append(acc)
        return len(d["accessors"])-1
    def mesh(self,name,v,n,uv,uv2,t,pivot):
        d=self.doc
        a={"POSITION":self.send(v,bounds=True),"NORMAL":self.send(n),
           "TEXCOORD_0":self.send(uv,"VEC2"),"TEXCOORD_1":self.send(uv2,"VEC2")}
        prim={"attributes":a,"indices":self.send(t.reshape(-1),"SCALAR")}
        node={"name":name,"mesh":len(d["meshes"]),"translation":pivot.tolist()}
        d["scenes"][0]["nodes"].append(len(d["nodes"]))
        d["nodes"].append(node)
        d["meshes"].append({"name":name,"primitives":[prim]})
    def write(self,name):
        self.doc.update(buffers=[{"byteLength":len(self.buf)}])
        meta=json.dumps(self.doc,separators=(',',':')).encode()
        meta+=b" "*(-len(meta)%4)
        data=struct.pack("<4sIII4s",b"glTF",2,28+len(meta)+len(self.buf),len(meta),b"JSON")+meta+struct.pack("<I4s",len(self.buf),b"BIN\0")+self.buf
        folder=ROOT/"game/shore/foundry"
        folder.mkdir(exist_ok=True,parents=True)
        (folder/(name+".glb")).write_bytes(data)
        return len(data)

if __name__=="__main__":
    f=Forge("sample",.001)
    f.box(O,(200,120,500),"paint",9)
    f.ring((0,70,-45),Z,40,9,"cobalt")
    f.sphere((41,6,224),(85,100,100),"brass")
    f.cable([(112,54,-130),(211,90,-55),(153,0,30),(83,13,72)],8,"rubber",steps=32)
    f.save(20)
