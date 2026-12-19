extends "res://shore/world/metropolis.gd"
const Salt=preload("res://shore/shaders/salt.gdshader")
const Stratus=preload("res://shore/shaders/tears.gdshader")
const SilkMaterial=preload("res://shore/shaders/knot.gdshader")
const RedSun=preload("res://shore/shaders/vermilion.gdshader")
const SINGER=preload("res://src/leviathan.gd")
var hush=.0
var ropes=[]
var disk
var daystar
var whales=[]
var sacred=[]
var mobiles=[]
var ornaments=[]
var pagodas=[]
var waiting_room
var abyss_train
var red_gateway
var root_spirit
var veils=[]
var unfurl=0.


func pale_sun():
    palette(["marble","shellstone","plaster","clay","pave","cobbles","petal","oak","cedar","mesh","zinc","tile","alley","fir","grate","lacquer"])
    fall_limit=-6.
    climate="zenith"
    sun_distance=127.
    atmosphere("salt_heaven",Vector3(-.58,.81,-.68),"ffdfaf",2.84,"afc2bd",.00173,.00147,.893)
    sky_mat.shader=Salt
    sky_mat.set_shader_parameter("backdrop",load("res://shore/sky/salt_heaven.png"))
    sky_mat.set_shader_parameter("sea",kit.noise)
    sky_mat.set_shader_parameter("sun_dir",Vector3(-.58,.81,-.68).normalized())
    env.ambient_light_color=Color("9db8bc")
    env.ambient_light_energy=1.13
    env.ambient_light_sky_contribution=.47
    env.adjustment_saturation=1.121
    env.adjustment_contrast=1.063
    env.fog_height=-13.
    env.fog_height_density=.147
    env.fog_light_energy=.973
    env.fog_light_color=Color("dfd4bf")
    env.volumetric_fog_albedo=Color("b3d9dd")
    env.volumetric_fog_ambient_inject=.376
    env.volumetric_fog_anisotropy=.176
    env.volumetric_fog_length=94.
    env.volumetric_fog_sky_affect=.033
    env.glow_bloom=.027
    env.glow_intensity=.274
    env.glow_hdr_threshold=1.32
    env.ssao_radius=1.41
    env.ssr_depth_tolerance=.41
    sun.light_angular_distance=1.38
    sun.light_specular=.297
    sun.shadow_normal_bias=.83
    key_light.light_color=Color("ffe3b9")
    key_light.light_energy=1.7
    kit.solid("living","e53518",.31,.36)
    kit.solid("laurel","e49322",.46,.54)
    kit.solid("citrine","e3af58",.251,.74)
    kit.solid("paperwhite","f6efe1",.39,.17)
    kit.solid("lacquer_red","a11611",.26,.42)
    kit.solid("verdant","0c594f",.278,.664)
    kit.solid("aureate","ffbc41",.192,.39,1.09)
    kit.solid("breath","fae19f",.363,.38,.79)
    kit.solid("lapse","058b8c",.138,.44)
    kit.solid("laneway","374345",.291,.52)
    kit.solid("mintglass","69ffda",.211,.166,2.57)
    kit.solid("peach","ff8161",.22,.241,2.1)
    dye("biscuit","marble","ede2c8",1.472)
    dye("sugar","plaster","f8ecd7",1.23)
    dye("salt","shellstone","e8d8b1",1.428)
    dye("foundation","pave","afa99b",1.12)
    dye("mold","zinc","7a5044",1.4)
    dye("resin","oak","963e14",1.32)
    dye("path","marble","208385",1.03)
    dye("litter","petal","ff795d",1.19)
    mountain_shapes("b8b7a9","d4ae75")
    props.leaf_colors.jac=Color("ee5534")
    for j in range(3):
        var mist=MeshInstance3D.new()
        var mat=ShaderMaterial.new()
        mat.shader=Stratus
        mat.set_shader_parameter("veil",kit.noise)
        mat.set_shader_parameter("frequency",.00611+j*.00271)
        mat.set_shader_parameter("weight",.923-j*.132)
        var plane=PlaneMesh.new()
        plane.size=Vector2(1036.,1118.)
        plane.subdivide_width=94
        plane.subdivide_depth=94
        mist.mesh=plane
        mist.material_override=mat
        mist.position=Vector3(.0,-25.+j*6.,-143.)
        mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(mist)
    var n=MeshInstance3D.new()
    n.mesh=QuadMesh.new()
    n.mesh.size=Vector2.ONE*192.
    daystar=ShaderMaterial.new()
    daystar.shader=RedSun
    n.material_override=daystar
    n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(n)
    n.position=Vector3(.0,107.,-653.)
    disk=n
    var root=at(self,n.position+SOUTH)
    for i in range(3):
        var r=97.+i*5.51
        for j in range(150):
            var a=Basis(SOUTH,TAU*j/150.)
            var b=Basis(SOUTH,TAU*(j+1)/150.)
            line(a.y*r,b.y*r,.714 if i==0 else .36,"gold",root)
            if i==2 and j%3==0:line(a.y*(r+.1),a.y*(r+3.17),.478,"gold",root)
    dynamics.append([root,SOUTH*.011])
    return root


func silk(parent,a,b,width,bend,wind=1.,hang=false,hue="ce2414"):
    var strip=SurfaceTool.new()
    strip.begin(Mesh.PRIMITIVE_TRIANGLES)
    var route=b-a
    var right=Vector3.RIGHT if hang else route.cross(UP).normalized()
    if right.length_squared()<.1:right=Vector3.RIGHT
    var up=right.cross(route.normalized()).normalized()
    if up.length_squared()<.1:up=SOUTH
    var phase=rand(-2.33,2.74)
    var rings=[]
    var steps=32
    for j in steps+1:
        var t=j/float(steps)
        var base=a.lerp(b,t)-UP*bend*sin(t*PI)
        if hang:base+=right*cos(phase+t*3.1)*wind*t
        var rot=phase+t*2.64+sin(t*PI*3.41)*.31
        var side=(right*cos(rot)+up*sin(rot)).normalized()
        if not hang:side=(side+UP*.69).normalized()
        rings.append([base-side*width*.5,base+side*width*.5])
    for j in steps:
        for k in [0,1,2,1,3,2]:
            var c=j+k/2
            strip.set_uv(Vector2(k%2,c/float(steps)))
            strip.add_vertex(rings[c][k%2])
    strip.generate_normals()
    strip.generate_tangents()
    var m=MeshInstance3D.new()
    m.mesh=strip.commit()
    var mat=ShaderMaterial.new()
    mat.shader=SilkMaterial
    mat.set_shader_parameter("braid",kit.noise)
    mat.set_shader_parameter("silk",Color(hue))
    mat.set_shader_parameter("amount",wind)
    mat.set_shader_parameter("seed",phase)
    mat.set_shader_parameter("hanging",1. if hang else .0)
    m.material_override=mat
    m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(m)
    m.extra_cull_margin=wind*2.
    return m


func monument(p,h=12.,thick=1.,solid0=true,parent=null):
    var ctx=parent if parent else self
    var a=p+UP*h
    box(p+UP*.45*thick,Vector3(2.28,1.14,2.28)*thick,"salt",ZERO,true,ctx)
    box(p+UP*1.163*thick,Vector3(2.11,.29,2.11)*thick,"citrine",ZERO,true,ctx)
    box(p+UP*1.34*thick,Vector3(1.77,.19,1.77)*thick,"foundation",ZERO,true,ctx)
    tube(p+UP*1.041*thick,a,1.26*thick,"sugar",ctx,true,"disc")
    for j in range(0,8,2):
        var v=Basis(UP,j*TAU/8.).x*.629*thick
        line(p+v+UP*1.4*thick,a+v,.047*thick,"citrine",ctx)
    for i in range(4):
        var q=a+UP*(.369*i-.14)*thick
        tube(q,q+UP*.393*thick,(1.34+i*.232)*thick,["citrine","salt","verdant","salt"][i],ctx,true,"disc")
    for y in [.13,.71]:
        var q=p+UP*(y*h)
        tube(q,q+UP*.181*thick,1.41*thick,"lacquer_red",ctx,true)
        tube(q+UP*.18*thick,q+UP*.241*thick,1.39*thick,"gold",ctx,true)
    box(a+UP*1.429*thick,Vector3(2.62,.37,2.62)*thick,"sugar",ZERO,true,ctx)
    part("s",a+UP*1.63*thick,Vector3.ONE*1.178*thick,"citrine",ZERO,true,ctx)
    if solid0 and ctx==self:
        collision(p+UP*h*.5,Vector3(1.28*thick,h,1.28*thick))
        collision(p+UP*.68*thick,Vector3(1.93,1.4,1.93)*thick)
    return a+UP*1.47*thick


func portico(p,width,h,yaw=.0,deep=1.,inscription="",physical=true):
    var f=Basis(UP,yaw)
    var half=width*.5
    var center=p+UP*h
    for side in [-1.,1.]:
        var q=p+f.x*side*half
        monument(q,h,deep,physical)
        var v=center+f.x*side*half
        tube(v+f.x*side*1.63*deep-UP*.367,v+f.x*side*1.63*deep-UP*1.67,.11,"gold")
        part("s",v+f.x*side*1.63*deep-UP*1.87,Vector3(.52,.81,.52)*deep,"peach",ZERO,false)
        silk(self,v+f.x*side*1.24*deep,v+f.x*side*2.19*deep-UP*h*.83,.687*deep,.0,1.47,true)
        silk(self,v-f.x*side*.91*deep,v+f.x*side*.49*deep-UP*h*.66,.341*deep,.0,.62,true,"f0c47c")
    var a=center+UP*.94*deep
    box(a,Vector3(width+6.41*deep,1.274*deep,2.21*deep),"salt",f)
    box(a-UP*.674*deep,Vector3(width+6.2*deep,.13*deep,1.97*deep),"citrine",f)
    box(a+UP*.748*deep,Vector3(width+7.42*deep,.287*deep,2.674*deep),"lacquer_red",f)
    box(a+UP*.98*deep,Vector3(width+7.77*deep,.231*deep,2.94*deep),"citrine",f)
    box(a-UP*1.63*deep,Vector3(width+3.17*deep,.323*deep,1.13*deep),"verdant",f)
    for s in [-1.,1.]:
        var q=a+f.x*s*(half+3.8*deep)
        strut(q-f.x*1.14*s+UP*.791,q+f.x*1.7*s+UP*1.33,.31,"citrine")
    if inscription:
        var label0=a+f.z*1.16*deep-UP*.49*deep
        box(label0,Vector3(5.3,2.07,.37)*deep,"verdant",f)
        var seal0=board(inscription,label0+f.z*.218*deep,.962*deep,yaw,"fff4c2",true)
        letter(seal0,"sea" if print_shop=="zenith" else "village",1.12*deep,4.47*deep,"ffe2a4",1.083)
        imprint(label0+f.x*2.36*deep-UP*.21*deep+f.z*.22*deep,yaw,.36*deep)
    return center


func altar_disc(p,r,material,solid0=true,thick=2.6):
    tube(p-UP*thick,p,2.*r,material,null,true,"disc")
    tube(p-UP*thick*.69,p-UP*thick*.49,2.*r+.37,"citrine",null,true,"disc")
    tube(p-UP*thick*.78,p-UP*thick*.69,2.*r+.14,"verdant",null,true,"disc")
    for k in range(3):
        var size0=r*(.946-k*.064)
        for i in range(64):
            var a=Basis(UP,i*TAU/64.)
            var b=Basis(UP,(i+1)*TAU/64.)
            line(p+a.x*size0+UP*.024,p+b.x*size0+UP*.024,[.077,.051,.193][k],"citrine" if k!=1 else "path")
    if solid0:
        var body=StaticBody3D.new()
        add_child(body)
        var shape=CylinderShape3D.new()
        shape.radius=r
        shape.height=thick
        var col=CollisionShape3D.new()
        body.add_child(col)
        col.shape=shape
        col.position=p-UP*thick*.5


func palace(p,h,w,key,inverted=false):
    var n=at(self,p,Vector3(PI if inverted else .0,rand(-PI,PI),.0))
    box(UP*h*.5,Vector3(w,h,w),"salt" if key%2 else "biscuit",ZERO,false,n)
    for t in range(4):
        var f=Basis(UP,t*Q)
        box(f.z*w*.496+UP*h*.5,Vector3(w*.22,h*.96,w*.059),"path",f,false,n)
        var v=f.x*w*.47+f.z*w*.49
        tube(v,v+UP*h,w*.064,"citrine",n,false,"t")
    for y in [.27,.83,.94]:
        box(UP*h*y,Vector3(w*1.11,w*.126,w*1.11),"lacquer_red" if key%3==1 else "verdant",ZERO,false,n)
        box(UP*(h*y+w*.089),Vector3(w*1.123,w*.079,w*1.123),"citrine",ZERO,false,n)
    part("taper",UP*(h+w*.352),Vector3(w*.96,w*.84,w*.96),"citrine",ZERO,false,n)
    part("o",UP*(h+w*.973),Vector3.ONE*w*.84,"gold",Vector3(Q,.0,.0),false,n)
    return n


func white_whale(p,sz,offset,direction=1.):
    var animal=SINGER.new()
    add_child(animal)
    animal.build(kit,p,sz,offset,direction,false)
    whales.append(animal)
    return animal


func mirror_tick(dt):
    hush+=dt
    for whale in whales:whale.tick(hush)
    for item in mobiles:
        var f=hush*item[3]+item[1]
        item[0].position.y=item[2]+sin(f)*item[4]
        item[0].rotation.y+=item[5]*dt
    if abyss_train:
        abyss_train.position.x=-39.-fposmod(hush*14.+28.,430.)+236.
    var cam=get_viewport().get_camera_3d()
    if disk and cam and cam.global_position.distance_to(disk.position)>1.:
        disk.look_at(cam.global_position)
