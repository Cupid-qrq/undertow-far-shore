extends "res://shore/world/metropolis.gd"

const LEAFHOUSE=preload("res://shore/shaders/palmhouse.gdshader")
const FALL=preload("res://shore/shaders/cascade.gdshader")
var plants
var cataracts=[]
var springtime=0.
var ponds=[]
var garden_glass
var petals=[]
var terrace_tiles=[]


func canopy_light():
    palette(["plaster","marble","oak","cedar","garden","soil","shale","cobbles","fir","zinc","mesh","pave","tile","petal","shellstone","grate","alley"])
    atmosphere("garden_light" if ResourceLoader.exists("res://shore/sky/garden_light.png") else "solstice",
        Vector3(-.66,.936,-.72),"fff1bb",3.15,"88bdad",.00332,.00221,.947,
        {"height":.491,"horizon":.795,"stretch":1.434,"wash":Color("fffbea"),
         "zenith":Color("217c90"),"gain":1.23,"sun_gain":.53,"air":.117,"horizon_tint":Color("afe2c6")})
    sun_distance=144.
    sun.light_specular=.074
    sun.light_angular_distance=1.64
    sun.light_volumetric_fog_energy=.494
    key_light.light_color=Color("fff0bf")
    env.ambient_light_color=Color("87aa9b")
    env.ambient_light_sky_contribution=.41
    env.ambient_light_energy=1.276
    env.fog_light_color=Color("67998b")
    env.fog_light_energy=.89
    env.fog_height_density=.047
    env.fog_sun_scatter=.006
    env.adjustment_saturation=1.04
    env.adjustment_contrast=1.058
    env.volumetric_fog_albedo=Color("80b69c")
    env.volumetric_fog_length=117.
    env.volumetric_fog_anisotropy=.315
    env.volumetric_fog_ambient_inject=.39
    env.volumetric_fog_sky_affect=.064
    env.ssao_intensity=2.82
    env.ssao_radius=1.31
    env.glow_bloom=.036
    env.glow_hdr_threshold=1.13
    env.glow_intensity=.216
    plants=preload("res://shore/world/botany.gd").new().init(self)
    mountain_shapes("587264","3d813a")
    climate="verdant"
    kit.solid("vires","18584d",.31,.47)
    kit.solid("oxide","098878",.32,.52)
    kit.solid("jewel","15685a",.23,.73)
    kit.solid("viridian","0c292a",.42,.38)
    kit.solid("auric","c89340",.26,.61)
    kit.solid("honey","eab365",.28,.52)
    kit.solid("vial","50ffdc",.23,.21,1.67)
    kit.solid("rosebud","ff6a67",.22,.05,1.89)
    kit.solid("nectar","ffb12f",.21,.11,2.44)
    kit.solid("neck","eeffcd",.37,.19,1.67)
    kit.solid("chartreuse","b7ff2c",.26,.12,2.56)
    kit.solid("nectarine","ee722b",.29,.37)
    kit.solid("velvet","923633",.36,.19)
    dye("stem","zinc","187e69",1.39)
    dye("cutstone","shellstone","a7a882",1.26)
    dye("brightstone","plaster","ece4b4",1.44)
    dye("mortar","marble","315b52",1.05)
    dye("sill","alley","514548",1.07)
    dye("wallivy","garden","31804b",1.45)
    dye("balsa","oak","c98856",1.36)
    dye("nursery","tile","737954",1.61)
    dye("wetfloor","marble","c4cba2",1.21)
    dye("topsoil","soil","775839",1.21)
    var mat=ShaderMaterial.new()
    mat.shader=LEAFHOUSE
    mat.set_shader_parameter("grime",kit.noise)
    kit.palette["verdigris"]=mat
    garden_glass=mat


func finish():
    plants.flush()
    print("HERBARIUM ",plants.plants," plants")
    super()


func lotuses(mid,r,count,size=1.,parent=null):
    for j in count:
        var dir=Vector2.from_angle(rand(.0,TAU))*sqrt(rand())*r
        var p=mid+Vector3(dir.x,rand(-.019,.03),dir.y)
        plants.put("lotus",p,rand(.39,1.47)*size,rand(-PI,PI),false,parent)


func leafbed(mid,r,count=7,size=1.,full=true):
    for i in count:
        var a=Vector2.from_angle(rand(.0,TAU))*sqrt(rand())*r
        var p=mid+Vector3(a.x,-.18,a.y)
        var key=choose(["taro","canna","taro","alocasia"] if full else ["taro","canna"])
        plants.put(key,p,size*rand(.49,1.38),rand(.0,TAU),i%3!=0 and detail>0)
    if count>=3 and detail>0:
        for j in maxi(2,count/2):
            var angle=Vector2.from_angle(rand(.0,TAU))*r*rand(.2,1.14)
            var p=mid+Vector3(angle.x,-.057,angle.y)
            prop(choose(["fern","shrub","gold","leaf"]),p,size*rand(.76,2.11),rand(.0,TAU),j%3,false,null,.58)


func thicket(a,b,n,sc=1.):
    for i in n:
        var p=a.lerp(b,rand(.0,1.))
        var h=rand(.68,1.52)*sc
        if i<ceili(n*[.5,.8,1.][detail]):plants.put("tendrils",p,h,rand(.0,TAU),false)


func bay_window(root,p,sz,h,material="verdigris",r=ZERO):
    box(p,Vector3(sz,h,.057),material,r,false,root)


func pillar(base,h,sc=1.,root=null,block=false):
    var k=root if root else self
    var foot=base+UP*1.36*sc
    var apex=base+UP*h
    var head=apex-UP*1.73*sc
    tube(base-UP*.46,foot,1.47*sc,"cutstone",k)
    tube(foot-UP*.37*sc,foot+UP*.31*sc,1.151*sc,"viridian",k)
    tube(foot,head,.781*sc,"vires",k)
    tube(head,head+UP*.62*sc,1.11*sc,"viridian",k)
    tube(head+UP*.57*sc,apex,1.46*sc,"stem",k)
    for p in [foot-UP*.416*sc,foot+UP*.23*sc,head,head+UP*.65*sc]:
        tube(p,p+UP*.129*sc,1.36*sc,"auric",k)
    for i in range(0,8,2):
        var v=Basis(UP,i*TAU/8.).z*sc*.394
        line(foot+v,head+v,.092*sc,"honey",k)
    if block and k==self:collision(base+UP*h*.5,Vector3(.92*sc,h,.92*sc))


func arched(p,w,h,delta=.0,root=null,trim="auric",solid_ends=false):
    # Elliptic ironwork with decorative spandrels in a local XY plane.
    var ctx=root if root else self
    var basis=Basis.from_euler(delta) if delta is Vector3 else Basis(UP,float(delta))
    var r=w*.5
    var shoulder=h-r*.81
    var q=p+UP*shoulder
    for s in [-1.,1.]:
        var u=p+basis.x*s*r
        pillar(u,shoulder+.61,minf(1.87,.75+r*.047),ctx,solid_ends)
        line(u+UP*1.74-basis.x*s*.36,u+UP*shoulder-basis.x*s*.36,.126,"auric",ctx)
    for j in range(22):
        var a=j*PI/22.
        var b=(j+1)*PI/22.
        var first=q+basis.x*cos(a)*r+UP*sin(a)*r*.81
        var last=q+basis.x*cos(b)*r+UP*sin(b)*r*.81
        var v1=basis.x*cos(a)+UP*sin(a)
        var v2=basis.x*cos(b)+UP*sin(b)
        strut(first,last,.49,"vires",ctx)
        strut(first-v1*.34,last-v2*.34,.081,trim,ctx,false)
        strut(first+v1*.386,last+v2*.386,.076,"viridian",ctx,false)
        line(first+basis.z*.245,last+basis.z*.245,.057,trim,ctx)
        if j%2==1:part("s",first+basis.z*.341,Vector3.ONE*.269,"gold",ZERO,false,ctx)
        if j%3==2:line(first-v1*.434,first+v1*.431,.081,"brass",ctx)
    var apex=p+UP*h
    part("o",apex+UP*.463,Vector3.ONE*2.16,trim,basis*Basis(EAST,Q),true,ctx)
    box(apex+UP*.443,Vector3(.74,1.39,.623),"viridian",basis*Basis(SOUTH,PI*.25),true,ctx)
    part("s",apex+UP*.43+basis.z*.337,Vector3.ONE*.43,"nectar",ZERO,false,ctx)


func rose_window(q,sz,tile,yaw=.0,halo=1.13,parent=null):
    var ctx=parent if parent else self
    var f=Basis(UP,yaw)
    var r=sz*.5
    box(q,Vector3(sz+.45,sz+.42,.399),"viridian",f,true,ctx)
    print_sheet("seed_glass",tile,q+f.z*.236,Vector2.ONE*sz,yaw,halo,ctx)
    for side in [-1.,1.]:
        for v in [f.x,UP]:
            var a=q+v*side*r+f.z*.217
            var b=UP if v==f.x else f.x
            strut(a-b*r,a+b*r,.21,"auric",ctx)
            line(a-b*r+f.z*.139,a+b*r+f.z*.139,.041,"honey",ctx)
    var n=q+f.z*.276
    for j in range(48):
        var a=f*Basis(SOUTH,j*TAU/48.)
        var b=f*Basis(SOUTH,(j+1)*TAU/48.)
        strut(n+a.y*r*.963,n+b.y*r*.963,.136,"viridian",ctx,false)
        if j%2==0:part("s",n+a.y*r*.962+f.z*.113,Vector3.ONE*.157,"nectar",ZERO,false,ctx)


func cascade(center,width,h,yaw=.0,opacity=.839):
    var n=at(self,center,Vector3(.0,yaw,.0))
    var mesh=QuadMesh.new()
    mesh.size=Vector2(width,h)
    mesh.subdivide_width=26
    mesh.subdivide_depth=31
    for j in range(2):
        var sheet=MeshInstance3D.new()
        sheet.mesh=mesh
        var mat=ShaderMaterial.new()
        mat.shader=FALL
        var factor=1. if j==0 else .56
        mat.set_shader_parameter("spray",kit.noise)
        mat.set_shader_parameter("mouth",width*(1.+.15*j))
        mat.set_shader_parameter("height",h)
        mat.set_shader_parameter("foam",Color("b4eeec") if j else Color("68adb9"))
        mat.set_shader_parameter("haze",opacity*factor)
        mat.set_shader_parameter("speed",rand(.79,1.43))
        mat.set_shader_parameter("turbulence",.71)
        mat.set_shader_parameter("foot",.31)
        sheet.material_override=mat
        sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        n.add_child(sheet)
        sheet.position=UP*h*.5+SOUTH*j*.417
    for i in 2:
        var p=center+Basis(UP,yaw).z*(i*.5+.72)+UP*(i*.61+.3)
        clouds(p,Vector2(width*2.28,5.47+i*1.53),"d2fff9",.58-i*.21,yaw,.146)
    cataracts.append(n)
    return n


func flowerlamp(p,sc=1.,root=null):
    var ctx=root if root else self
    tube(p-UP*.51*sc,p+UP*.11*sc,.241*sc,"viridian",ctx)
    tube(p,p+UP*.19*sc,.611*sc,"auric",ctx)
    part("s",p+UP*.51*sc,Vector3(.72,.97,.73)*sc,"nectar",ZERO,false,ctx)
    for j in range(6):
        var f=Basis(UP,j*TAU/6.)
        var a=p+f.z*.34*sc+UP*.26*sc
        bevel(a,Vector3(.221,.637,.147)*sc,"vires",f*Basis(EAST,.412),true,ctx)


func greenhouse(a,w,len0,wall_h,arch_h,n,top=true):
    var middle=a+NORTH*len0*.5
    var step=len0/n
    var half=w*.5
    for s in [-1.,1.]:
        var p=middle+EAST*s*half
        bay_window(self,p+UP*wall_h*.5,len0,wall_h,"verdigris",Vector3(0.,Q,.0))
        for j in 5:
            var y=wall_h*(j/4.)
            box(p+UP*y,Vector3(.37,.211,len0),"vires")
            box(p+UP*(y+.147),Vector3(.154,.073,len0),"honey",ZERO,false)
    for j in n+1:
        var p=a+NORTH*step*j
        for s in [-1.,1.]:
            pillar(p+EAST*s*half,wall_h+.13,.94)
            if j<n:
                var u=p+EAST*s*half
                box(u+UP*wall_h*.5+NORTH*step*.5,Vector3(.12,wall_h,.12),"vires")
                if j%2==0:thicket(u+UP*wall_h,u+UP*wall_h+NORTH*step,3,.96)
        for k in 22:
            var alpha=k*PI/22.
            var beta=(k+1)*PI/22.
            var first=p+UP*wall_h+Vector3(half*cos(alpha),arch_h*sin(alpha),.0)
            var last=p+UP*wall_h+Vector3(half*cos(beta),arch_h*sin(beta),.0)
            strut(first,last,.296,"vires")
            strut(first-UP*.192,last-UP*.192,.061,"honey",self,false)
            if j<n:
                strut(first,first+NORTH*step,.152,"viridian")
                if top:
                    var tilt=atan2((last-first).y,(last-first).x)
                    box((first+last)*.5+NORTH*step*.5,Vector3((last-first).length(),.041,step),
                        "verdigris",Vector3(.0,.0,tilt),false)
    return middle
