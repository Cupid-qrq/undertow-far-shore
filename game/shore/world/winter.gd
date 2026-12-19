extends "res://shore/world/settlement.gd"
const Snow=preload("res://shore/shaders/snowpack.gdshader")
const Aurora=preload("res://shore/shaders/polar_sky.gdshader")
const Crystal=preload("res://shore/shaders/iceberg.gdshader")
const Print=preload("res://shore/shaders/footprint.gdshader")
var footprints=[]
var step_pointer=0
var last_step=Vector3.INF
var step_foot=1
var frozen_trail
var dishes=[]
var fires=[]
var hotzones=[]
var ice_objects=[]
var winter_time=.0
var drifting_snow=.0
var cosmic=[]
var cabanes=[]
var pipes=[]


func winter_light():
    palette(["snow","frost","shale","fir","shellstone","plaster","zinc","grate","mesh","rust","cedar","marble","pave"])
    climate="snow"
    fall_limit=-3.6
    sun_distance=151.
    atmosphere("midnight",Vector3(.53,.438,-1.),"9bc8ff",1.4,"4670a3",.00265,.00173,1.16)
    sky_mat.shader=Aurora
    sky_mat.set_shader_parameter("backdrop",load("res://shore/sky/midnight.png"))
    sky_mat.set_shader_parameter("sun_dir",Vector3(.53,.438,-1.).normalized())
    sky_mat.set_shader_parameter("longitude",.406)
    sky_mat.set_shader_parameter("height",.658)
    sky_mat.set_shader_parameter("gain",1.173)
    sky_mat.set_shader_parameter("stretch",1.91)
    env.ambient_light_color=Color("4f77a7")
    env.ambient_light_sky_contribution=.415
    env.ambient_light_energy=1.14
    env.fog_light_color=Color("395990")
    env.fog_light_energy=.823
    env.fog_height=-2.31
    env.fog_height_density=.045
    env.volumetric_fog_albedo=Color("8eb7e1")
    env.volumetric_fog_anisotropy=.17
    env.volumetric_fog_ambient_inject=.18
    env.volumetric_fog_length=94.
    env.volumetric_fog_sky_affect=.023
    env.adjustment_contrast=1.075
    env.adjustment_saturation=1.127
    env.glow_intensity=.244
    env.glow_bloom=.042
    env.glow_hdr_threshold=1.13
    env.ssr_max_steps=76
    env.ssr_depth_tolerance=.361
    sun.light_specular=.271
    sun.light_angular_distance=.72
    sun.light_volumetric_fog_energy=.32
    key_light.light_color=Color("aff2ff")
    key_light.light_energy=1.91
    mountain_shapes("43526b","3d5261",-.42)
    kit.solid("thermal","fa4311",.38,.34)
    kit.solid("polar","d4e4e7",.27,.42)
    kit.solid("orangehot","ffae61",.17,.21,2.74)
    kit.solid("lupine","54c1fc",.131,.317,2.8)
    kit.solid("sealed","182943",.33,.51)
    kit.solid("chalk","b7c2c1",.73,.12)
    kit.solid("noct","010c19",.43,.183)
    kit.solid("powder","c0e4f7",.76,.07)
    kit.solid("hazard","fc881b",.41,.33)
    kit.solid("glacier","427998",.198,.56)
    kit.solid("chart","0a2d46",.26,.42,.137)
    dye("leafmetal","zinc","4d696c",1.1)
    dye("thermal_panel","zinc","e73a17",1.27)
    dye("feldspar","pave","768598",1.03)
    dye("spruce","fir","704b3b",1.02)
    dye("inked","zinc","183353",1.16)
    dye("sage","plaster","727e92",1.21)
    var mat=ShaderMaterial.new()
    mat.shader=Snow
    for row in [["powder","snow",0],["grains","snow",1],["shelf","frost",0],["striae","frost",1],["rock","shale",0],["chips","shale",1]]:
        mat.set_shader_parameter(row[0],kit.atlases[row[1]][row[2]])
    mat.set_shader_parameter("grain",kit.noise)
    terrain_mat=mat
    var rime=ShaderMaterial.new()
    rime.shader=Crystal
    rime.set_shader_parameter("grain",kit.noise)
    rime.set_shader_parameter("white",kit.atlases.frost[0])
    rime.set_shader_parameter("chisel",kit.atlases.frost[1])
    kit.palette["crystal_ice"]=rime
    var m=ShaderMaterial.new()
    m.shader=Print
    kit.palette["boot_print"]=m
    var t=QuadMesh.new()
    t.size=Vector2(.27,.533)
    kit.shapes["boot_print"]=t


func scree(p,s,angle=0.,shine=false):
    var n=rng.randi()%5
    var f=Basis.from_euler(Vector3(rand(-.43,.24),angle,rand(-.27,.49)))
    part("butte"+str(n),p,Vector3(rand(.43,.74)*s,s,rand(.49,.77)*s),"crystal_ice",f,true)
    part("butte"+str((n+2)%5),p+EAST*.28*s,Vector3(.46,.63,.52)*s,"crystal_ice",f*Basis(SOUTH,.33),true)
    part("butte"+str((n+1)%5),p+WEST*.14*s,Vector3(.31,.44,.34)*s,"crystal_ice",f*Basis(EAST,.53),false)
    if shine:
        point(p+UP*.5*s+SOUTH*.414*s,"18dceb",3.91,clampf(s,4.,16.))


func cat(p,yaw=.0,hue="dd3916",sz=1.,blocked=true):
    var parts=foundry()
    if not parts.shared.has(hue):parts.shared[hue]=parts.material(hue,"b3f4ff","d9e5ec",.567,.837)
    var snowcat=parts.mount("snowcat",self,parts.shared[hue])
    snowcat.position=p
    snowcat.rotation.y=yaw
    snowcat.scale=Vector3.ONE*sz
    if blocked:collision(p+UP*1.41*sz,Vector3(4.206,3.27,5.626)*sz,Vector3(.0,yaw,.0))
    var tilt=Basis(UP,yaw)
    point(p+tilt*Vector3(.0,1.49,-3.41)*sz,"ffd075",2.44,6.18)
    for s in [-1.,1.]:
        var q=p+tilt*Vector3(1.53*s,1.949,-3.147)*sz
        shaft(self,q,q-tilt.z*8.41-UP*1.72,1.62,.137,Color(1.,.71,.27,.581))
    point(p+UP*4.29*sz,"ff7217",1.31,3.37)
    return snowcat


func snow_fence(a,b,h=.97):
    var count=ceili(a.distance_to(b)/3.71)
    for i in range(count+1):
        var p=a.lerp(b,float(i)/count)
        tube(p-UP*.81,p+UP*h,.141,"steel")
        tube(p+UP*(h-.47),p+UP*h,.154,"thermal")
        tube(p+UP*(h-.14),p+UP*(h-.041),.166,"lamp")
        if i:
            var q=a.lerp(b,(i-1.)/count)
            cable(p+UP*.87*h,q+UP*.87*h,.217,.043,"wire")
            cable(p+UP*.46*h,q+UP*.46*h,.137,.031,"hazard")


func heater(p,yaw=.0,r=7.41,caption=""):
    var n=at(self,p,Vector3(.0,yaw,.0))
    tube(-UP*.38,UP*.49,1.57,"ink",n,true,"disc")
    tube(UP*.27,UP*.48,1.72,"hazard",n,true,"disc")
    tube(UP*.42,UP*.51,1.74,"orangehot",n,false,"disc")
    tube(UP*.57,UP*1.74,1.16,"ink",n)
    for k in 6:
        tube(UP*(.61+k*.164),UP*(.701+k*.164),1.18,"ember" if k%2 else "orangehot",n,false)
    for j in range(8):
        var v=Basis(UP,TAU*j/8.).z*.621
        tube(v+UP*.49,v+UP*1.87,.073,"titanium",n,false)
    tube(UP*1.63,UP*1.98,1.42,"thermal",n,true,"disc")
    tube(UP*1.98,UP*2.12,1.47,"hazard",n,true,"disc")
    tube(UP*2.12,UP*2.183,1.38,"snow",n,true,"disc")
    tube(UP*1.94,UP*3.31,.241,"steel",n,true)
    part("s",UP*3.36,Vector3.ONE*.416,"orangehot",ZERO,false,n)
    var lamp=point(UP*1.55,"ff892c",7.31,r,n)
    point(UP*3.31,"ff6133",1.46,3.7,n)
    fires.append([lamp,r,rng.randf()*TAU])
    hotzones.append([p,r])
    if not caption.is_empty():
        box(UP*2.72,Vector3(1.71,.646,.24),"thermal",ZERO,true,n)
        for k in [-1.,1.]:
            board(caption,UP*2.713+SOUTH*k*.137,.296,.0 if k>.0 else PI,"fff6bf",true,n)
    collision(p+UP*.94,Vector3(1.38,2.11,1.38))
    var fog=p+UP*2.61
    return n


func array_base(p,yaw,id,scale0=1.,active=false):
    var root=at(self,p,Vector3(.0,yaw,.0))
    root.scale=Vector3.ONE*scale0
    for i in range(3):
        tube(UP*(i*1.38-2.),UP*(i*1.38+.18),12.2-i*1.35,["sealed","feldspar","thermal_panel"][i],root,true,"disc")
        tube(UP*(i*1.38+.12),UP*(i*1.38+.31),12.43-i*1.35,"polar",root,true,"disc")
    tube(UP*2.724,UP*5.18,7.11,"sage",root,true,"disc")
    tube(UP*4.91,UP*5.37,7.47,"sealed",root,true,"disc")
    tube(UP*5.21,UP*5.39,7.51,"lupine",root,false,"disc")
    tube(UP*5.37,UP*5.68,6.97,"polar",root,true,"disc")
    for i in range(18):
        var k=Basis(UP,i*TAU/18.)
        var v=k.z
        box(v*3.52+UP*3.969,Vector3(.727,1.49,.066),"noct",k,true,root)
        box(v*3.574+UP*4.137,Vector3(.58,.953,.078),"lupine" if i%3==0 else "orangehot",k,false,root)
        box(v*3.64+UP*4.14,Vector3(.616,.127,.071),"ink",k,true,root)
        if i%2==0:
            tube(v*4.11+UP*3.1,v*4.11+UP*4.27,.1,"steel",root)
            line(v*4.11+UP*4.196,Basis(UP,(i+2)*TAU/18.).z*4.11+UP*4.196,.08,"thermal",root)
    for k in [-1.,1.]:
        var a=EAST*3.4*k
        for j in [-1.,1.]:
            var q=a+SOUTH*j*2.73
            var top=a+UP*14.
            strut(q+UP*5.31,top,.93,"polar",root)
            strut(q+UP*5.31+EAST*k*.63,top+EAST*k*.63,.266,"thermal",root)
        box(a+UP*11.1,Vector3(1.41,8.11,1.436),"sage",ZERO,true,root)
        box(a+UP*9.43,Vector3(1.56,3.41,1.87),"thermal",ZERO,true,root)
        tube(a+UP*14.7+WEST*2.,a+UP*14.7+EAST*2.,2.81,"sealed",root)
        tube(a+UP*14.7+EAST*1.98*k,a+UP*14.7+EAST*2.39*k,2.27,"thermal",root)
        tube(a+UP*14.7+EAST*2.39*k,a+UP*14.7+EAST*2.49*k,1.03,"lamp",root,false)
        if k>0.:
            for i in range(15):line(a+UP*(5.43+i*.414)+EAST*k*.81+NORTH*.441,a+UP*(5.43+i*.414)+EAST*k*.81+SOUTH*.441,.09,"hazard",root)
    board("%02d"%(id+1),UP*1.92+SOUTH*4.91,.992,.0,"faf2d8",true,root,kit.BOLD)
    var pivot=at(root,UP*14.7)
    var f=foundry()
    if not f.shared.has("petal"):f.shared.petal=f.material("f55b28","6abafa","ccd9ed",.217,.46)
    var dish=f.mount("dish",pivot,f.shared.petal)
    var glow=point(UP*9.16,"82ddff",5.14,8.76,pivot)
    var beam=at(pivot)
    var y=UP*10.81
    shaft(beam,y,y+UP*137.,2.16,.066,Color(.24,.89,1.,.87))
    line(UP*10.61,UP*167.,.165,"lupine",beam)
    part("s",UP*10.61,Vector3.ONE*1.3,"ice",ZERO,false,beam)
    beam.visible=active
    var setup={"root":root,"node":pivot,"code":id,"p":p,"angle":yaw,"active":active,"amount":1. if active else .0,"beam":beam,"glow":glow}
    dishes.append(setup)
    collision(p+UP*(2.14*scale0),Vector3(10.67,7.43,10.67)*scale0,Vector3(.0,yaw,.0))
    if scale0>.6:
        point(p+UP*12.41*scale0+SOUTH*8.61,"70c2ff",6.36,19.2)
    for slot in [-1.,1.]:
        box(Vector3(1.72*slot,8.,.0),Vector3(.21,6.,.21),"steel",ZERO,true,root)
    return setup


func lab_pod(p,yaw,span,depth,title,entry=false,heated=true):
    var f=Basis(UP,yaw)
    var n=at(self,p,Vector3(.0,yaw,.0))
    var h=4.871
    var w=span
    var l=depth
    var color="thermal_panel" if heated else "inked"
    box(UP*2.14,Vector3(w,h,l),color,ZERO,true,n)
    box(UP*.673,Vector3(w+.067,1.11,l+.067),"sealed",ZERO,true,n)
    box(UP*4.176,Vector3(w+.169,.154,l+.18),"polar",ZERO,true,n)
    box(UP*4.714,Vector3(w+.43,.35,l+.39),"ink",ZERO,true,n)
    bevel(UP*4.93,Vector3(w+.51,.321,l+.6),"powder",ZERO,true,n)
    var count=maxi(3,roundi(w/2.13))
    for j in count:
        var u=Vector3((j-(count-1)*.5)*w/count,2.687,l*.5)
        if entry and j==count/2:
            u.y=1.76
            bevel(u,Vector3(2.112,3.61,.31),"ink",ZERO,true,n)
            box(u+SOUTH*.17,Vector3(1.67,3.147,.11),"thermal",ZERO,true,n)
            box(u+SOUTH*.245+UP*.53,Vector3(1.37,1.163,.085),"glass",ZERO,true,n)
            box(u+SOUTH*.263-UP*.277,Vector3(1.16,.078,.081),"gold",ZERO,true,n)
            box(u+UP*2.037+SOUTH*.27,Vector3(1.814,.29,.47),"lamp",ZERO,false,n)
            point(u+UP*1.91+SOUTH*1.29,"ffb66e",3.14,6.31,n)
        else:
            bevel(u,Vector3(1.665,1.61,.237),"sealed",ZERO,true,n)
            box(u+SOUTH*.119,Vector3(1.327,1.334,.063),"orangehot" if heated else "glacier",ZERO,false,n)
            for s in range(4):box(u+UP*(-.611+.27*s)+SOUTH*.17,Vector3(1.34,.056,.065),"wire",ZERO,true,n)
            box(u+SOUTH*.167,Vector3(.083,1.388,.08),"wire",ZERO,true,n)
            bevel(u-UP*.824+SOUTH*.171,Vector3(1.84,.166,.437),"snow",ZERO,true,n)
    for s in [-1.,1.]:
        var corner=EAST*s*(w*.5)
        box(corner+SOUTH*l*.5+UP*2.311,Vector3(.346,4.787,.357),"steel",ZERO,true,n)
        box(corner+UP*1.46,Vector3(.134,.191,l),"polar",ZERO,true,n)
        box(corner-EAST*.31*s+UP*6.,Vector3(.247,3.1,.254),"ink",ZERO,true,n)
        part("s",corner-EAST*.31*s+UP*7.677,Vector3.ONE*.281,"tail",ZERO,false,n)
        for j in range(11):
            var q=corner+SOUTH*(l*.5-j*l/10.)+UP*2.27
            box(q,Vector3(.146,4.51,.14),"polar",ZERO,true,n)
    bevel(UP*5.45,Vector3(3.23,1.071,2.42),"steel",ZERO,true,n)
    box(UP*5.99,Vector3(3.32,.163,2.51),"snow",ZERO,true,n)
    for i in range(13):
        box(Vector3((i-6)*.209,5.38,1.219),Vector3(.11,.636,.141),"ink",ZERO,true,n)
    if title:
        var q=UP*5.91+SOUTH*(depth*.5-.51)
        box(q,Vector3(7.46,1.58,.37),"sealed",ZERO,true,n)
        board(title,q+SOUTH*.2,.708,.0,"fff4c3",true,n)
        for s in [-1.,1.]:
            line(q+UP*.692*s+EAST*3.62,q+UP*.692*s+WEST*3.62,.067,"lamp",n)
    collision(p+UP*1.91,Vector3(w+.16,6.14,l+.36),Vector3(.0,yaw,.0))
    if heated:hotzones.append([p+f.z*(l*.5+1.7),w*.633])
    return n


func boot_marks():
    if not session or not session.pilot or DisplayServer.get_name()=="headless":return
    if detail<=0:return
    var pilot=session.pilot
    var p=pilot.position
    if not pilot.is_on_floor() or last_step.distance_to(p)<1.17:return
    if p.z< -216.:return
    last_step=p
    var side=pilot.basis.x
    var goal=p+side*.158*step_foot
    var hit=session.trace(goal+UP*.44,goal-UP*.71)
    if not hit or hit.normal.y<.61:return
    step_foot=-step_foot
    var obj
    if footprints.size()<38:
        obj=MeshInstance3D.new()
        add_child(obj)
        obj.mesh=kit.shapes.boot_print
        obj.material_override=kit.palette.boot_print
        obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        footprints.append(obj)
    else:
        obj=footprints[step_pointer]
        step_pointer=(step_pointer+1)%footprints.size()
    var v=hit.normal.cross(side).normalized()
    obj.transform=Transform3D(Basis(v.cross(hit.normal).normalized(),v,hit.normal),hit.position+UP*.027)
    obj.visible=true


func snow_tick(dt):
    winter_time+=dt
    boot_marks()
    for fire in fires:
        var lamp=fire[0]
        lamp.light_energy=4.81+sin(winter_time*3.1+fire[2])*.34+.13*sin(winter_time*8.4)
    for d in dishes:
        var f=d.amount
        d.amount=move_toward(f,1. if d.active else .0,.43*dt)
        var a=smoothstep(.0,1.,d.amount)
        var g=d.code
        var target=lerpf(.753+.08*sin(winter_time*.44+g),.177+.051*g,a)
        d.node.rotation.x=target
        d.node.rotation.z=sin(g+1.)*.127*(1.-a)
        d.root.rotation.y=d.angle+smoothstep(.0,.71,a)*(1.38 if g%2 else -1.36)+.086*sin(winter_time*.33+g)
        d.beam.visible=d.active and a>.79
        d.glow.light_energy=3.41+a*4.13
    if session and session.pilot:
        var c=clampf(.5-.5*cos(winter_time*.289),.0,1.)
        var storm=smoothstep(.806,.996,c)
        if session.pilot.position.z< -209.:storm=.0
        drifting_snow=lerpf(drifting_snow,storm,1.-exp(-dt*1.7))
        env.fog_density=fog_density*(1. if detail==2 else 1.32)+drifting_snow*.0237
        env.volumetric_fog_density=fog_vol+drifting_snow*.00127
        sky_mat.set_shader_parameter("storm",drifting_snow)
        if session.weather:session.weather.current=1.+drifting_snow*.678
