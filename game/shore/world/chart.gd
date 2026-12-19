extends "res://src/industry.gd"

const Materials=preload("res://shore/world/palette.gd")
const Backdrop=preload("res://shore/shaders/morning.gdshader")
const BREAKERS=preload("res://shore/shaders/breakers.gdshader")
const ZERO=Vector3.ZERO
const SOUTH=Vector3.BACK
const WEST=Vector3.LEFT
const FLAT=Vector3(1.,0.,1.)
const HOOK_MAT="hotgold"
var props=preload("res://shore/world/collection.gd").new()
var fog_density=.0021
var fog_vol=.0014
var sun_distance=119.
var session
var sector=0
var shots=[]
var route=[]
var secrets=[]
var anchors=[]
var barriers=[]
var trinkets=[]
var dynamics=[]
var currents=[]
var machines=[]
var trackers=[]
var rest_points=[]
var field_loops=[]
var forge
var floaters=[]
var spawn_point=Vector3.ZERO
var gaze=Vector3.FORWARD
var fall_limit=-6.
var climate="gold"
var frame_count=0
var previews=[]
var decor_cull=[]
var posters={}
var playing=true
var gust=1.
var guide_position=Vector3.ZERO
var cover=[]
var compass=[]
var key_light
var swarm
var lighting={}
var nav_marks=[]
var dynamic_gates=[]

# A level can be sliced into loading stages. No gameplay starts until all stages commit.
func plan():
    return []

func setup(bank,level,index):
    kit=bank
    sector=index
    build_sky(level)
    rng.seed=728934+index*1579
    Materials.put(kit,[])
    env.glow_intensity=.32
    env.glow_hdr_threshold=1.18
    env.ssao_detail=1.13
    env.ssao_radius=1.24
    env.ssr_depth_tolerance=.33
    env.ssao_intensity=2.38
    env.ssao_power=1.73
    env.ambient_light_sky_contribution=.48
    env.ambient_light_energy=1.21
    env.adjustment_saturation=1.056
    env.adjustment_contrast=1.045
    env.volumetric_fog_length=106.
    env.volumetric_fog_anisotropy=.39
    env.volumetric_fog_ambient_inject=.46
    env.volumetric_fog_sky_affect=.117
    env.fog_height=-2.1
    env.fog_height_density=.086
    env.fog_sky_affect=.036
    sun.light_specular=.44
    sun.light_volumetric_fog_energy=.37
    sun.shadow_normal_bias=.88
    sun.shadow_bias=.031
    key_light=DirectionalLight3D.new()
    add_child(key_light)
    key_light.light_cull_mask=2
    key_light.light_color=Color("ffdcac")
    key_light.light_energy=1.91
    key_light.light_specular=.18
    key_light.light_volumetric_fog_energy=.0
    key_light.rotation=Vector3(-.83,-1.21,.14)


func palette(scans):
    Materials.put(kit,scans)


func dye(id,source,tint,amount=1.):
    Materials.dye(kit,id,source,tint,amount)


func atmosphere(texture,dir,tint,energy,fog,amount,vol,exposure=.92,options={}):
    sky_mat.shader=Backdrop
    var tex=load("res://shore/sky/%s.png"%texture)
    sky_mat.set_shader_parameter("backdrop",tex)
    sky_mat.set_shader_parameter("sun_dir",dir.normalized())
    sky_mat.set_shader_parameter("longitude",atan2(dir.x,-dir.z))
    sky_mat.set_shader_parameter("sun_gain",minf(energy/3.,1.))
    for k in options:sky_mat.set_shader_parameter(k,options[k])
    env.ambient_light_color=Color(fog)
    env.fog_light_color=Color(fog)
    env.volumetric_fog_albedo=Color(fog).lerp(Color.WHITE,.21)
    env.tonemap_exposure=exposure
    sun.look_at(-dir)
    sun.light_energy=energy
    sun.light_color=Color(tint)
    fog_density=amount
    fog_vol=vol
    set_quality(detail)


func set_quality(level):
    super(level)
    env.fog_density=fog_density*(1. if level>=2 else 1.29)
    env.volumetric_fog_density=fog_vol
    env.ssil_enabled=level==2
    env.ssil_radius=3.7
    env.ssil_intensity=.91
    env.ssil_sharpness=.91
    env.ssil_normal_rejection=.96
    sun.directional_shadow_max_distance=sun_distance*[.58,.81,1.][level]
    for entry in decor_cull:
        entry[0].visible=level>=entry[1]


func finish():
    flush()
    props.flush()
    print("LOCATION ",sector," modular=",count," props=",props.num," mesh sets=",props.library.size()," nodes=",get_child_count())
    set_quality(detail)


func prop(key,p,sz=1.,angle=.0,variant=-1,shade=true,root=null,lod=1.):
    return props.stamp(root if root else self,key,p,sz,angle,variant,shade,lod)


func obstacle(key,p,sz=1.,yaw=.0,variant=-1,inset=.89):
    var dim=prop(key,p,sz,yaw,variant)
    var h=dim.y*.944
    var shape=Vector3(dim.x*inset,h,dim.z*inset)
    collision(p+UP*h*.5,shape,Vector3(0.,yaw,0.))
    cover.append([p,shape,yaw])
    return dim


func add_water(p,extent,divisions,amp=.5,speed=1.,chop=1.,extra={}):
    var plane=PlaneMesh.new()
    plane.size=extent
    plane.subdivide_depth=divisions
    plane.subdivide_width=divisions
    var water=MeshInstance3D.new()
    water.mesh=plane
    water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=ShaderMaterial.new()
    mat.shader=BREAKERS
    mat.set_shader_parameter("froth",kit.noise)
    mat.set_shader_parameter("amp",amp)
    mat.set_shader_parameter("pace",speed)
    mat.set_shader_parameter("chop",chop)
    for key in extra:mat.set_shader_parameter(key,extra[key])
    water.material_override=mat
    add_child(water)
    water.position=p
    currents.append(water)
    return water


func fix_probe(p,sz,interior=false,power=.79):
    var probe=ReflectionProbe.new()
    add_child(probe)
    probe.position=p
    probe.size=sz
    probe.interior=interior
    probe.box_projection=true
    probe.enable_shadows=true
    probe.intensity=power
    probe.cull_mask=1
    probe.reflection_mask=1
    probe.max_distance=sz.length()*2.25
    probe.visible=detail>0
    decor_cull.append([probe,1])
    return probe


func ground(p,width,length,mat,thickness=.73,angle=.0):
    var dim=Vector3(width,thickness,length)
    return solid(p-UP*thickness*.5,dim,mat,Vector3(0.,angle,0.))


func slope(a,b,w,id,thick=.39,stairs=.0,nose=""):
    var dir=b-a
    var side=dir.cross(UP).normalized()
    var frame=Basis(side,side.cross(dir.normalized()),-dir.normalized())
    var mid=a.lerp(b,.5)
    var dim=Vector3(w,thick,dir.length()+.018)
    collision(mid-frame.y*thick*.5,dim,frame.get_euler())
    if stairs<=.0:
        box(mid-frame.y*thick*.5,dim,id,frame)
    else:
        var n=maxi(2,ceili(abs(dir.y)/stairs))
        var depth=(dir*FLAT).length()/n
        var flat=Basis(side,UP,-(dir*FLAT).normalized())
        var rise=abs(dir.y)/n
        for j in n:
            var pt=a.lerp(b,(j+.5)/n)+UP*rise*.38
            box(pt-UP*(thick+rise)*.5,Vector3(w,thick+rise,depth+.011),id,flat)
            if nose:
                box(pt+flat.z*(depth*.44*sign(dir.y)),Vector3(w+.02,.03,.069),nose,flat,false)
    return side


func wall(a,b,h,width,id="clay",cap=""):
    var dir=(b-a).normalized()
    var mid=(a+b)*.5
    var yaw=atan2(-dir.z,dir.x)
    var span=a.distance_to(b)
    solid(mid+UP*h*.5,Vector3(span,h,width),id,Vector3(0,yaw,0))
    if cap:box(mid+UP*(h+.072),Vector3(span+.08,.16,width+.18),cap,Vector3(0,yaw,0))


func group_rope(a,b,n,base_h=1.05,hue="oak",second=true):
    var span=a.distance_to(b)
    var steps=maxi(1,ceili(span/n))
    for i in steps+1:
        var p=a.lerp(b,float(i)/steps)
        tube(p-UP*.11,p+UP*base_h,.136,hue,null,true,"t")
        tube(p+UP*(base_h-.11),p+UP*(base_h-.02),.157,"brass")
        if i:
            var q=a.lerp(b,float(i-1)/steps)
            cable(p+UP*(base_h-.151),q+UP*(base_h-.151),.17,.042,"patina")
            if second:cable(p+UP*(base_h-.5),q+UP*(base_h-.5),.217,.026,"brass")


func board(text,p,h,angle=.0,hue="ece1bf",lit=false,parent=null,font=null):
    var rot=angle if angle is Vector3 else Vector3(0,angle,0)
    return label(text,p,h,hue,rot,font if font else kit.cjk,parent,lit)


func letter(board0,style,h,width=.0,color0="",strength=1.,edge=true):
    return letterpress.typeset(board0,print_shop,h,style,width,color0,strength,edge)


func imprint(p,yaw,sz,root=null):
    var f=Basis(UP,yaw)
    box(p,Vector3(sz,sz*1.19,.056),"maroon",f,false,root)
    for side in [-1.,1.]:
        box(p+f.z*.032+f.x*side*sz*.421,Vector3(.033*sz,sz*1.066,.007),"butter" if kit.palette.has("butter") else "bone",f,false,root)
        box(p+f.z*.032+UP*side*sz*.526,Vector3(.868*sz,.033*sz,.007),"bone",f,false,root)
    var seal=board("潮",p+f.z*.041,sz*.63,yaw,"ffe2c1",true,root)
    letter(seal,"imprint",sz*.613,sz*.72,"ffe2c1",1.,false)


func marker(p,look,area=""):
    rest_points.append([p,look,route.size(),area])
    if rest_points.size()==1:
        spawn_point=p
        gaze=look


func frame(p,look,fov=65.):
    shots.append([p,look,fov])


func span(p,kind,caption,hint="",params={}):
    var task={"p":p,"kind":kind,"title":caption,"note":hint,"radius":3.2,"id":route.size(),"camp":maxi(0,rest_points.size()-1)}
    task.merge(params,true)
    route.append(task)
    return task


func hook(p,landing=Vector3.INF):
    var n=at(self,p)
    var inner=at(n)
    var core=at(n)
    var r=Vector3(PI*.5,0.,0.)
    part("o",ZERO,Vector3(1.54,1.45,1.54),"wire",r,true,inner)
    part("filament",ZERO,Vector3.ONE*1.61,HOOK_MAT,r,false,inner)
    part("filament",ZERO,Vector3.ONE*1.17,HOOK_MAT,r,false,inner)
    part("disc",ZERO,Vector3(.92,.25,.92),"ink",r,true,core)
    for i in 4:
        var side=Basis(SOUTH,i*PI*.5+.785)
        box(side.y*.704,Vector3(.15,.268,.204),"gold",side,true,inner)
        box(side.y*.38,Vector3(.38,.086,.3),HOOK_MAT,side,false,core)
    part("s",ZERO,Vector3.ONE*.42,"whitehot",ZERO,false,core)
    point(ZERO,"ff9937",1.42,2.6,n)
    anchors.append({"p":p,"node":n,"rot":inner,"landing":landing})
    return anchors.size()-1


func trinket(p,idx,alias="tape"):
    var node=at(self,p)
    prop(alias,ZERO,1.65,.38,-1,true,node)
    part("filament",UP*.04,Vector3.ONE*.61,"jade",ZERO,false,node)
    var pivot=at(node,UP*.43)
    part("r",ZERO,Vector3.ONE*.115,"ice",Vector3(.785,.785,0),false,pivot)
    part("o",ZERO,Vector3.ONE*.28,"tealmat",Vector3(1.57,0,0),false,pivot)
    point(UP*.25,"7bffe5",1.65,2.38,node)
    trinkets.append([p+UP*.41,idx,node,pivot])


func console(p,angle=0.,code="01"):
    var frame_node=at(self,p,Vector3(0,angle,0))
    bevel(UP*.51,Vector3(.49,1.17,.45),"ink",ZERO,true,frame_node)
    bevel(UP*.235,Vector3(.7,.47,.61),"brass",ZERO,true,frame_node)
    var upper=at(frame_node,UP*1.14,Vector3(-.46,0.,0.))
    bevel(ZERO,Vector3(.79,.61,.19),"pearl",ZERO,true,upper)
    bevel(SOUTH*.096,Vector3(.715,.51,.066),"obsidian",ZERO,true,upper)
    var lit=at(upper,SOUTH*.134)
    label(code,Vector3(-.111,.006,.013),.246,"fff2b8",ZERO,null,lit,true)
    for j in 4:
        box(Vector3(.18,.1-j*.068,.0),Vector3(.148,.025,.02),"hotgold",ZERO,false,lit)
    box(UP*1.53,Vector3(.55,.042,.049),HOOK_MAT,ZERO,false,frame_node)
    point(SOUTH*.4+UP*1.24,"ffbb5e",1.55,2.47,frame_node)
    collision(p+UP*.674,Vector3(.633,1.345,.433),Vector3(.0,angle,.0))
    return frame_node


func tick(dt):
    if not playing:return
    elapsed+=dt
    frame_count+=1
    var cam=get_viewport().get_camera_3d()
    for anchor in anchors:
        anchor.rot.rotation.z=elapsed*.54
        if cam and anchor.p.distance_squared_to(cam.global_position)>.1:
            var d=cam.global_position-anchor.p
            if d.length_squared()-d.y*d.y>.02:anchor.node.look_at(cam.global_position)
    for item in trinkets:
        item[3].rotation.y=elapsed*1.57
        item[3].position.y=.43+.049*sin(elapsed*2.9)
    for dyn in dynamics:
        dyn[0].rotation+=dyn[1]*dt
    for mover in machines:
        mover.call(dt)
    for a in floaters:
        var s=elapsed+a[2]
        a[0].position.y=a[1]+.162*sin(s*1.36)+.04*sin(s*2.61)
        a[0].rotation.z=.031*cos(s*1.31)
        a[0].rotation.x=.038*sin(s*1.28+.3)
    on_tick(dt)


func on_tick(_dt):
    pass


func is_safe(p):
    return p.y>fall_limit+1.


func lost(p):
    return p.y<fall_limit


func sample(x,z):
    return Vector3(x,0.,z)


func rand(lo=0.,hi=1.):
    return rng.randf_range(lo,hi)


func choose(items):
    return items[rng.randi()%items.size()]


func foundry():
    if not forge:forge=preload("res://shore/foundry/finish.gd").new().init(kit)
    return forge


func boat(key,p,yaw,hue="ed531a",size=1.,sailing=true):
    var parts=foundry()
    var mat=parts.material(hue,"82f7ff","efdec5",.37,.95)
    var vessel=parts.mount(key,self,mat)
    vessel.position=p
    vessel.rotation.y=yaw
    vessel.scale=Vector3.ONE*size
    if sailing:floaters.append([vessel,p.y,rand(.0,TAU)])
    if key=="egret":
        for side in [-1.,1.]:
            board("白 鹭   ·   1 7",Vector3(side*2.881,1.12,-.32),.295,side*PI*.5,"fff0bc",false,vessel)
            board("海事救助",Vector3(side*2.111,3.54,-1.62),.207,side*PI*.5,"244051",false,vessel)
    return vessel


func paper_lamp(p,sz=1.,variant=0,parent=null):
    part("s",p,Vector3(.61,.81,.61)*sz,"lantern"+str(int(variant)),ZERO,false,parent)
    for k in [-1.,1.]:
        part("t",p+UP*(.379*k*sz),Vector3(.271,.112,.271)*sz,"brass",ZERO,false,parent)
        part("t",p+UP*(.44*k*sz),Vector3(.252,.05,.252)*sz,"shade" if kit.palette.has("shade") else "ink",ZERO,false,parent)
    line(p-UP*.44*sz,p-UP*.79*sz,.047*sz,"ochre",parent)
    part("taper",p-UP*.67*sz,Vector3(.141,.237,.141)*sz,"lacred",ZERO,false,parent)
