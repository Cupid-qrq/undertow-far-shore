extends "res://shore/world/frontier.gd"

const MOLTEN=preload("res://shore/shaders/basalt.gdshader")
var solar
var spill=[]
var broken_panels=[]
var gantries=[]
var turbines=[]


func plan():
    return ["oven","lava_fields","platforms","refinery","colossus","outpost"]


func oven():
    map_number=3
    climate="furnace"
    palette(["rust","alley","zinc","marble","plaster","grate","shellstone","clay","shale","pave","mesh","oak"])
    dye("slag","shale","292231",1.13)
    dye("oxide","rust","95422a",1.44)
    dye("bitumen","alley","42414b",1.79)
    dye("smoke","plaster","354457",1.21)
    dye("verm","zinc","c73d21",1.64)
    dye("char","grate","3b4651",1.63)
    kit.solid("furnace","ff4916",.23,.12,4.154)
    kit.solid("haze","e08532",.449,.461)
    kit.solid("coal","222331",.67,.37)
    kit.solid("cinder","ffe37e",.16,.036,5.73)
    for i in 2:
        var mat=ShaderMaterial.new()
        mat.shader=MOLTEN
        mat.set_shader_parameter("breaks",kit.noise)
        mat.set_shader_parameter("stone",kit.atlases.shale[0])
        mat.set_shader_parameter("curtain",i==1)
        mat.set_shader_parameter("gain",1.714 if i==0 else 2.76)
        kit.palette["magma" if i==0 else "spill"]=mat
    atmosphere("forgecloud",Vector3(-.317,.439,-1.),"ff9652",3.63,"ab4738",.00343,.0021,.856,{"longitude":-.36,"height":.427,"stretch":1.53,"horizon":.638,"gain":1.29,"sun_gain":.04,"air":.141})
    mountain_shapes("4f4653","472f38")
    env.glow_intensity=.49
    env.glow_hdr_threshold=.927
    env.fog_light_energy=1.07
    env.volumetric_fog_emission=Color("7a2818")
    env.volumetric_fog_emission_energy=.25
    env.volumetric_fog_length=162.
    env.fog_height=-5.1
    env.fog_height_density=.061
    env.ambient_light_color=Color("798db5")
    env.ambient_light_sky_contribution=.26
    env.ambient_light_energy=1.07
    env.ssao_radius=1.371
    env.adjustment_saturation=1.09
    sun.light_specular=.135
    sun.light_volumetric_fog_energy=.56
    key_light.light_color=Color("ff9b6c")
    safe_sea=-2.871
    rendezvous.assign(BASE_POINTS)
    approach=Vector3(.0,.0,19.4)


func lava_fields():
    var lava=MeshInstance3D.new()
    add_child(lava)
    var plane=PlaneMesh.new()
    plane.size=Vector2.ONE*227.
    plane.subdivide_depth=179
    plane.subdivide_width=179
    lava.mesh=plane
    lava.material_override=kit.palette.magma
    lava.position.y=-4.37
    lava.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    for j in 58:
        var angle=TAU*j/58.
        var dir=Vector3(cos(angle),0.,sin(angle))
        var radius=rand(92.,184.)
        var h=rand(31.,141.)*(.74+.38*sin(angle*9.673))
        if dir.dot(NORTH)>.89:h*=.37
        var p=dir*radius-UP*21.
        peak(p,h,rand(7.,34.),j)
        if j%3==0:
            var start=p-dir*9.7+UP*h*.81
            for k in 3:
                var end=start-UP*h*.23+EAST*rand(-5.,6.)-dir*rand(2.,6.)
                tube(start,end,rand(.33,1.06),"furnace",null,false)
                start=end
    for j in 108:
        var p=EAST.rotated(UP,rand(.0,TAU))*rand(36.,119.)-UP*6.73
        prop("outcrop",p,Vector3(rand(1.31,9.41),rand(2.31,11.21),rand(2.81,8.11)),rand(-PI,PI),-1,j%3==0)
    for j in range(8):
        var d=EAST.rotated(UP,TAU*j/8.)
        var p=d*34.73-UP*3.
        var a=point(p,"ff3816",27.,23.71)
        arc_lamps.append([a,27.,j])


func platforms():
    slabs(ZERO,Vector2(38.1,38.1),Vector2i(9,9),"bitumen",3.824)
    for s in [-1.,1.]:
        ground(Vector3(.0,.0,s*20.49),28.5,5.92,"char",1.411)
        ground(Vector3(s*20.221,.0,.0),6.39,31.22,"char",1.406)
        for v in [-1.,1.]:
            # Raised transformer stations on both flanks.
            var p=Vector3(8.34*s,.0,8.31*v)
            var f=Basis(UP,s*v*.397)
            collision(p+UP*.69,Vector3(3.21,1.39,1.617),f.get_euler())
            bevel(p+UP*.651,Vector3(3.216,1.301,1.6),"oxide",f)
            box(p+UP*1.284,Vector3(3.26,.132,1.74),"alloy",f)
            for k in range(7):
                box(p+f.x*(k-3)*.413+UP*.682,Vector3(.174,1.124,1.635),"ink",f)
                box(p+f.x*(k-3)*.413+UP*.919,Vector3(.114,.149,1.726),"furnace",f,false)
            var o=Vector3(s*16.69,.0,v*16.52)
            tube(o,o+UP*6.01,2.161,"smoke")
            tube(o+UP*.341,o+UP*1.41,2.677,"verm")
            tube(o+UP*5.61,o+UP*5.91,2.512,"furnace")
            tube(o+UP*5.91,o+UP*6.63,2.534,"ink")
            collision(o+UP*3.,Vector3(2.36,6.38,2.36))
            for l in [-1.,1.]:
                var c=o+EAST*l*.963
                tube(c,c+UP*7.26,.226,"titanium")
                tube(c+UP*7.12,c+UP*7.36,.264,"ruby")
            var base=Vector3(21.58*s,.0,14.*v)
            tube(base-UP*4.736,base,3.61,"slag")
        var shelf=Vector3(20.3*s,3.47,.0)
        ground(shelf,6.124,9.42,"grate",.833)
        for k in [-1.,1.]:
            var v=shelf+SOUTH*k*3.417
            tube(v-UP*3.47,v,.861,"alloy")
            line(v-UP*1.981,v+EAST*.21+UP*1.487,.116,"cyan")
        for j in range(9):
            var y=.237+j*.127
            box(Vector3(22.936*s,3.47+y,.0),Vector3(.041,.054,8.89),"gold" if j%2 else "hotgold")
        for i in range(8):
            var q=Vector3(s*14.61,.061,-13.831+i*3.887)
            box(q,Vector3(.087,.03,2.94),"haze")
        for j in 28:
            var q=Vector3(-12.61+j*.936,.063,22.84*s)
            box(q,Vector3(.524,.042,.976),"haze",Vector3(.0,.384,.0))
    cooling_plant()
    high_hooks(20.31,3.47)
    bezel(UP*.071,6.51,"furnace",TAU,96,.084)
    bezel(UP*.071,7.02,"brass",TAU,96,.132)
    for j in range(32):
        var f=Basis(UP,TAU*j/32.)
        box(f.z*6.108+UP*.067,Vector3(.424,.047,.151 if j%4 else .636),"gold",f,false)
    board("炼 日   /   07",Vector3(.0,.096,14.47),.844,Vector3(-Q,.0,.0),"ffbc65",true)
    board("THERMAL   APEX",Vector3(.0,.096,15.83),.476,Vector3(-Q,.0,.0),"ffe7ad",true,null,kit.BOLD)


func drum_tower(base,h,r,hollow):
    tube(base-UP*4.,base+UP*h,r*2.,"smoke",null,true,"disc")
    for j in range(6):
        var p=base+UP*(.34+j*(h/6.))
        tube(p,p+UP*.81,2.*r+.56,"ink")
        tube(p+UP*.14,p+UP*.21,2.*r+.611,"furnace" if j in [2,4] else "brass",null,false)
        if j%2:
            bezel(p+UP*.873,r+.921,"titanium",TAU,44,.118)
            for k in range(18):
                var a=Basis(UP,TAU*k/18.)
                tube(p+a.x*(r+.934),p+UP*1.21+a.x*(r+.934),.094,"titanium")
    var crown=base+UP*h
    for j in range(12):
        var f=Basis(UP,TAU*j/12.)
        var q=crown+f.z*(r+.021)
        var foot=base+f.z*(r+1.774)
        strut(foot,q,.683,"oxide")
        if j%3==0:
            var p=q+f.z*.486
            tube(p-UP*13.,p+UP*4.,.73,"ink")
            tube(p+UP*3.76,p+UP*4.07,.773,"ruby")
    tube(crown-UP*.683,crown+UP*1.394,2.*r+.576,"verm")
    tube(crown+UP*.432,crown+UP*.794,2.*r+.744,"furnace")
    tube(crown+UP*1.33,crown+UP*1.67,2.*r+.137,"magma")
    if hollow:
        var f=Basis(UP,atan2(-base.x,-base.z))
        var v=crown+f.z*(r+.93)-UP*3.07
        tube(v-f.z*3.,v,4.41,"ink")
        tube(v,v+f.z*1.53,3.64,"spill",null,false)
        var start=v+f.z*.973
        var bottom=Vector3(start.x,-4.94,start.z)
        tube(start,bottom,3.417,"spill",null,false)
        var h0=point(start,"ff6113",6.36,13.6)
        arc_lamps.append([h0,6.36,rand(.0,6.1)])


func refinery():
    for s in [-1.,1.]:
        for j in range(4):
            var q=Vector3(s*rand(36.1,49.66),-4.27,-44.+j*31.)
            drum_tower(q,rand(17.,41.),rand(4.,8.43),j%2==1)
        for j in range(3):
            var q=Vector3(s*(14.+j*15.),-4.24,43.81+j*3.921)
            drum_tower(q,rand(18.,46.),5.62,false)
        for i in range(3):
            var x=s*(28.4+i*.814)
            var p=Vector3(x,5.731+i*.317,-36.)
            tube(p,p+SOUTH*72.,.683,"oxide" if i%2 else "titanium")
            for j in range(11):
                var q=p+SOUTH*(j*6.)
                tube(q,q+SOUTH*.411,.816,"ink")
                if i==1:tube(q-UP*11.,q,.79,"alloy")
        var p=Vector3(s*29.,15.194,-27.91)
        var end=p+SOUTH*56.
        box((p+end)*.5,Vector3(5.,.436,56.31),"grate")
        for k in range(12):
            var c=p+SOUTH*(k*4.66)
            var b=c+SOUTH*4.66
            for g in [-1.,1.]:
                var a=c+EAST*g*2.44
                var z=b+EAST*g*2.44
                tube(a,z,.28,"oxide")
                tube(a+UP*3.71,z+UP*3.71,.31,"oxide")
                strut(a+UP*3.67,z,.24,"titanium")
                strut(z+UP*3.67,a,.21,"alloy")
            if k%2==0:point(c-UP*.41,"ff551c",8.83,11.)
    fix_probe(Vector3(.0,4.3,.0),Vector3(47.,18.,47.),false,.432)


func colossus():
    var p=Vector3(.0,22.381,-63.631)
    var axis=Vector3(Q,0.,0.)
    solar=at(self,p)
    for n in [38.,40.,42.,44.,52.]:
        part("o" if n==42. else "filament",ZERO,Vector3.ONE*n,"oxide" if n==42. else "furnace",axis,true,solar)
    for j in 48:
        var f=Basis(SOUTH,TAU*j/48.)
        box(f.x*22.4,Vector3(5.813 if j%3 else 11.437,.776,2.41),"char",f,true,solar)
        box(f.x*21.6+SOUTH*1.271,Vector3(3.81,.33,.226),"cinder",f,false,solar)
        box(f.x*23.+SOUTH*1.271,Vector3(1.06,1.37,.343),"oxide",f,true,solar)
    for s in [-1.,1.]:
        var b=p+EAST*s*23.4
        box(b-UP*13.441,Vector3(7.4,32.33,9.74),"smoke")
        for k in range(9):box(b-UP*k*3.71+SOUTH*5.,Vector3(6.7,.873,.67),"verm")
        var top=b+UP*17.39
        tube(b,top,1.44,"ink")
        tube(top,top+UP*1.88,1.881,"ruby")
    box(Vector3(.0,4.3,-31.67),Vector3(14.2,3.1,1.071),"coal")
    board("日 冕 锻 造   /   07",Vector3(.0,4.47,-31.101),1.09,.0,"ffb158",true)
    for s in [-1.,1.]:
        tube(Vector3(s*5.83,-4.61,-31.7),Vector3(s*5.83,7.23,-31.7),.93,"oxide")


func on_tick(dt):
    if solar:solar.rotation.z=elapsed*.047
    site_tick(dt)


func cooling_plant():
    for i in 4:
        var x=1. if i in [1,2] else -1.
        var z=1. if i>=2 else -1.
        var yaw=atan2(-x,-z)
        var f=Basis(UP,yaw)
        var p=Vector3(16.69*x,3.48,16.52*z)+f.z*1.086
        box(p,Vector3(1.77,2.813,.141),"oxide",f)
        box(p+f.z*.081,Vector3(1.667,2.746,.032),"ink",f)
        for k in [-1.,1.]:
            box(p+UP*k*1.243+f.z*.123,Vector3(1.641,.136,.051),"haze",f,false)
        letter(board("0"+str(i+1),p+UP*.412+f.z*.126,.864,yaw,"ffedc8",true),"counter",1.029,1.324,"ffd085",1.216,false)
        letter(board(["熔池","冷却","回流","热交换"][i],p-UP*.61+f.z*.127,.286,yaw,"fffbd5",true),"stencil",.254,1.311,"ffebc9",.987,false)
        letter(board("A P E X    /    0 7",p-UP*1.016+f.z*.128,.139,yaw,"ff9462",true),"screen",.117,1.334,"ff8755",1.,false)
        var a=Vector3(11.611*x,.123,11.621*z)
        var rot=(f*Basis(EAST,-Q)).get_euler()
        letter(board("C - 0"+str(i+1),a,.717,rot,"f7cc82"),"flight",1.211,3.481,"f6cd94",1.,false)
        for k in [-1.,1.]:
            for r in range(3):
                box(a+f.x*(2.11+r*.473)*k,Vector3(.22,.024,1.263),"haze",f*Basis(UP,k*.214),false)
