extends "res://shore/maps/drowned.gd"
# A single connected column of water. Horizontal and vertical clearances
# are kept separate so a single post can be approached from any heading.
const STRANDS=preload("res://shore/shaders/current.gdshader")
const SCHOOL=preload("res://shore/shaders/sardines.gdshader")
const POST=Vector3(.0,17.,-12.)
const EAST_END=Vector3(64.,11.,-43.)
const WEST_END=Vector3(-61.,22.,-33.)
const CLINIC=Vector3(.0,7.,-99.)
const LISTENERS=[EAST_END,WEST_END,CLINIC]
const MOUTH=Vector3(.0,1.,-128.)
const TRENCH=Vector3(.0,-12.,-185.)
const TRAVEL=[Vector3(.0,35.,43.),Vector3(-2.,27.,25.),Vector3(-1.,21.,6.)]
const SLIPWAY=[Vector3(-69.,18.,-44.),Vector3(-78.,13.,-53.),Vector3(-84.,10.,-66.),Vector3(-78.,13.,-79.),Vector3(-67.,19.,-87.),Vector3(-54.,21.,-88.)]
const DESCENT=[Vector3(.0,4.,-116.),MOUTH,Vector3(.0,-6.,-141.),Vector3(.0,-10.,-157.)]
const CHIMES=[Vector3(-6.2,9.7,-109.3),Vector3(.0,13.,-109.7),Vector3(6.2,9.7,-109.3)]
const MAIL=[Vector3(43.,8.2,-62.1),Vector3(-83.,29.7,-26.),Vector3(-5.36,11.94,1.63),Vector3(13.,14.,-101.),Vector3(-39.,13.,-82.),Vector3(13.,-7.,-159.)]
const SURFACE=59.
const SHORE=Vector3(.0,41.,57.)
const FIREFISH=["潮声","海风","雨滴"]
var leaf_groups=[]
var forage=[]
var small_fish=[]
var lights_async=[]
var survey_stops=[]
var trail_lamps=[]
var letterboxes=[]
var speakers=[]
var waves0=[]
var slips=[]
var sluices=[]
var calf
var family
var platform
var released=false
var bells=[]
var wheel_nodes=[]
var destination_mask=0
var music_age=.0
var current_sign=0
var conch
var moonlight
var shoal_times=[]
var missing_mails=0
var undertone=0
var messenger
var finishers=[]
var shadow_dancers=[]
var farewell=.0
var sea_lights=[]
var power_banks=[]


func atmosphere_roof():
    var surface=MeshInstance3D.new()
    surface.mesh=PlaneMesh.new()
    surface.mesh.size=Vector2(3200.,3200.)
    surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://shore/shaders/deepsky.gdshader")
    mat.set_shader_parameter("detail",kit.noise)
    surface.material_override=mat
    add_child(surface)
    surface.position=Vector3(0.,SURFACE,-69.)
    for j in range(73):
        var n=MeshInstance3D.new()
        add_child(n)
        var sunbeam=ShaderMaterial.new()
        sunbeam.shader=SUNBEAM
        sunbeam.set_shader_parameter("seed",rand(0.,15.1))
        sunbeam.set_shader_parameter("cloud",kit.noise)
        sunbeam.set_shader_parameter("power",rand(.057,.211))
        sunbeam.set_shader_parameter("hue",Color("93eaff"))
        n.mesh=QuadMesh.new()
        n.mesh.size=Vector2(rand(3.64,16.3),73.16)
        n.position=Vector3(rand(-109.,98.),26.,rand(-156.,65.))
        n.rotation=Vector3(-.319,rand(-1.24,.34),-.304)
        n.material_override=sunbeam
        n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        decor_cull.append([n,0 if j%3==1 else 1])


func water_setup():
    bluewater()
    safe_sea=-39.
    fall_limit=-39.
    fog_density=.0147
    fog_vol=.0047
    env.fog_height=-29.
    env.background_color=Color("0d6986")
    env.fog_sky_affect=.81
    env.fog_height_density=.0
    env.fog_enabled=true
    env.fog_light_color=Color("0b608d")
    env.fog_light_energy=.719
    env.volumetric_fog_length=137.
    env.volumetric_fog_emission_energy=.27
    env.volumetric_fog_ambient_inject=.41
    env.tonemap_exposure=1.137
    env.ambient_light_energy=.557
    env.glow_intensity=.261
    sun_distance=166.
    sun.light_energy=3.43
    sun.light_volumetric_fog_energy=.76
    sun.look_at(Vector3(-.374,-1.,-.38))
    kit.solid("stamp_red","b32221",.513,.33,.129)
    kit.solid("signalbell","ffb150",.37,.18,1.8)
    kit.solid("porcelain","d4f7f3",.417,.14,.13)
    kit.solid("reefnight","143758",.328,.41,.038)
    kit.solid("stained","062d38",.163,.56,.081)
    kit.solid("neon_red","ff1a36",.194,.072,4.184)
    kit.solid("biolume","48efe7",.247,.041,3.44)
    kit.solid("seablue","0c5269",.42,.257,.152)
    kit.solid("flasher","ff89b6",.19,.172,2.33)
    var colors=[["ruin","plaster","ecc8a1",5.7],["quay","shellstone","91c2ac",6.21],["aqua_tile","tile","a2c6c3",4.41],["green_rock","shale","62817d",6.61],["metal_sun","rust","f69c58",3.17],["cabinet","zinc","42a79d",1.61]]
    for k in colors:
        var mat=kit.palette["chalkreef"].duplicate()
        mat.set_shader_parameter("stone",kit.atlases[k[1]][0])
        mat.set_shader_parameter("relief",kit.atlases[k[1]][1])
        mat.set_shader_parameter("dye",Color(k[2]))
        mat.set_shader_parameter("metres",k[3])
        kit.palette[k[0]]=mat


func sample(x,z):
    return Vector3(x,-6. if z> -126. else -33.,z)


func lost(p):
    return p.y< -39. or p.y>61. or absf(p.x)>134. or p.z>86. or p.z< -251.


func is_safe(p):
    return not lost(p)


func sea_basin():
    ground(Vector3(.0,-6.,-19.),317.,214.,"sea_sand",31.)
    ground(Vector3(.0,-33.,-196.),317.,142.,"green_rock",4.)
    for s in [-1.,1.]:
        collision(Vector3(125.*s,11.,-84.),Vector3(1.,103.,361.))
        collision(Vector3(.0,11.,-84.+s*158.),Vector3(282.,103.,1.))
        ground(Vector3(s*96.,-6.,-184.),112.,120.,"chalkreef",27.)
    collision(Vector3(.0,55.,-84.),Vector3(277.,1.,326.))
    for i in range(105):
        var j=i%4
        var p=Vector3(rand(-144.,144.),-6.,rand(-236.,72.))
        if j==0:p.z=rand(65.,100.)
        elif j==1:p.x=rand(-156.,-108.)
        elif j==2:p.x=rand(109.,152.)
        else:p.z=rand(-259.,-234.)
        if p.z< -144. and absf(p.x)<43.:p.y=-33.
        var h=rand(16.,61.)
        mass(p,h,rand(7.7,24.17),false)
    for s in [-1.,1.]:
        for j in range(13):
            var p=Vector3((38.9+rand(-4.,1.1))*s,-33.,-125.-j*9.11)
            var h=rand(33.,58.)
            mass(p,h,rand(6.71,11.86))
            if j%2:reef_group(p+UP*(h*.816),rand(2.,5.6),j,choose(["carmine","lavender","algae"]))
            for z in 3:
                var q=p-WEST*s*.27+NORTH*z*2.6-WEST*(-s*5.)
                tube(q+UP*11.,q+UP*(h*.62+rand(-5.,3.3)),rand(.671,1.711),"under_gold" if j%3==1 else "green_rock",null,true,"t")
    for j in 52:
        var p=Vector3(rand(-102.,108.),-6.,rand(-123.,49.))
        var s=rand(1.36,6.3)
        if absf(p.x)<24.:continue
        prop("outcrop",p-UP*s*.16,Vector3(s,s*.68,s),rand(-PI,PI))
    for i in 36:
        var p=Vector3(rand(-75.,74.),-6.,rand(-112.,43.))
        for k in range(10):
            var v=p+Vector3(rand(-5.,5.),.0,rand(-4.,4.))
            var sc=rand(.34,2.07)
            part("e",v,Vector3(sc,sc*.493,sc*1.32),"mossblue",Vector3(.0,rand(-PI,PI),rand(.0,.46)))
        if i%2:reef_group(p,rand(.991,3.941),i,choose(["carmine","lavender","algae"]))
        else:flower(p,.8+rand(.1,2.27),1.47)


func mass(p,h,r,solid0=true):
    var f=Basis(UP,rand(-PI,PI))*Basis(SOUTH,rand(-.196,.196))
    part("e",p+UP*h*.431,Vector3(r*2.167,h*1.266,r*2.236),"green_rock",f)
    for j in 7:
        var z=f*Vector3(sin(j*2.19)*r*.49,.0,cos(j*2.19)*r*.611)
        var sc=Vector3(r*rand(.531,1.031),h*rand(.451,.881),r*rand(.49,1.07))
        part("r",p+z+UP*sc.y*.441,sc,choose(["quay","green_rock","mossblue"]),f)
    if solid0:collision(p+UP*h*.429,Vector3(r*1.484,h*.929,r*1.59),f.get_euler())


func weeds(list,hue,tip):
    var mesh=SurfaceTool.new()
    mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in 23:
        var t=i/22.
        for j in range(3):
            var a=(j-1)*(.23+.172*cos(t*7.31)+.041*sin(t*59.1))*(1.-pow(t,4.)*.946)
            mesh.set_uv(Vector2(j*.5,t))
            mesh.set_normal(Vector3(sin(3.72*t),.134,cos(3.72*t)).normalized())
            mesh.add_vertex(Vector3(cos(t*3.72)*a+.413*sin(t*5.24),t*7.52,-sin(t*3.72)*a+.074*float(j==1)))
            if i and j:
                var k=i*3+j
                for z in [k-4,k-3,k,k-4,k,k-1]:mesh.add_index(z)
    var w=MultiMeshInstance3D.new()
    add_child(w)
    w.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=ShaderMaterial.new()
    mat.shader=STRANDS
    mat.set_shader_parameter("dye",Color(hue))
    mat.set_shader_parameter("hem",Color(tip))
    mat.set_shader_parameter("broad",kit.noise)
    w.material_override=mat
    var mm=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_custom_data=true
    mm.instance_count=list.size()
    mm.mesh=mesh.commit()
    for i in list.size():
        var here=list[i]
        var width=rand(.56,1.67)
        var f=Basis(UP,rand(.0,TAU))*Basis.from_scale(Vector3(width,here[1],width))
        mm.set_instance_transform(i,Transform3D(f,here[0]))
        mm.set_instance_custom_data(i,Color(rand(),rand(),rand(),rand()))
    w.multimesh=mm
    w.extra_cull_margin=6.
    leaf_groups.append([mat,mm])


func shoals():
    var m=SurfaceTool.new()
    m.begin(Mesh.PRIMITIVE_TRIANGLES)
    var body=[.02,.136,.191,.168,.124,.077,.056,.04,.114,.163]
    for i in body.size():
        var r=body[i]
        var t=i/9.
        for j in range(7):
            var a=TAU*j/6.
            m.set_uv(Vector2(t,j/6.))
            m.set_normal(Vector3(.0,sin(a),cos(a)))
            m.add_vertex(Vector3(.294-.82*t,sin(a)*r*.761,cos(a)*r*.311))
            if i and j:
                var k=i*7+j
                for z in [k-8,k-7,k,k-8,k,k-1]:m.add_index(z)
    var fish=m.commit()
    for j in 22:
        var n=MultiMeshInstance3D.new()
        add_child(n)
        n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var mat=ShaderMaterial.new()
        mat.shader=SCHOOL
        mat.set_shader_parameter("dusk",Color(["ef5f17","164561","1c897b","7b3a9e"][j%4]))
        mat.set_shader_parameter("light",Color(["fadc77","c9fdff","ffffd2","abe8ff"][j%4]))
        n.material_override=mat
        var mm=MultiMesh.new()
        mm.transform_format=MultiMesh.TRANSFORM_3D
        mm.use_custom_data=true
        mm.instance_count=roundi(rand(43.,122.))
        mm.mesh=fish
        for i in mm.instance_count:
            var p=Vector3(rng.randfn(.0,2.73),rng.randfn(.0,1.01),rng.randfn(.0,1.63))
            var b=Basis(UP,rand(-.27,.27))*Basis.from_scale(Vector3.ONE*rand(.6,1.31))
            mm.set_instance_transform(i,Transform3D(b,p))
            mm.set_instance_custom_data(i,Color(rand(),rand(),rand(),rand()))
        n.multimesh=mm
        n.extra_cull_margin=3.
        var start=Vector3(rand(-81.,81.),rand(.0,31.),rand(-117.,31.))
        if j<4:start=Vector3(.0,19.+4.81*j,-3.+j*8.)
        if j>=18:start=Vector3(.0,rand(-19.,-3.),-154.-j*1.72)
        small_fish.append([n,mat,start,rand(.0,TAU),rand(.063,.186),rand(8.6,24.1)])
    var group=[[],[],[],[]]
    for i in 83:
        var p=Vector3(rand(-97.,89.),-6.,rand(-119.,56.))
        var scale0=rand(.26,1.24)
        if i<26:
            p=Vector3(rand(-104.,-61.),-6.,rand(-103.,-24.))
            scale0=rand(1.51,3.51)
            for loop in SLIPWAY:
                if loop.distance_to(Vector3(p.x,loop.y,p.z))<7.61:scale0*=.46
        if i>=65:
            p=Vector3(rand(-32.,32.),-33.,rand(-221.,-138.))
        for k in range(36):
            var q=p+Vector3(rand(-3.,3.),.0,rand(-3.71,3.61))
            group[i%4].append([q,scale0*rand(.71,1.26)])
    for i in 4:weeds(group[i],["095850","195631","61224a","19577a"][i],["95ed6b","feb641","f36846","23eedd"][i])


func life_step(dt):
    var t=elapsed
    for item in small_fish:
        var a=item[3]+item[4]*t
        item[0].position=item[2]+Vector3(sin(a)*item[5],sin(a*2.11)*2.3,cos(a)*item[5])
        item[0].rotation=Vector3(.0,a,.146*cos(2.117*a))
        item[1].set_shader_parameter("age",t)
    for item in leaf_groups:item[0].set_shader_parameter("age",t)
    for item in lights_async:
        item[0].light_energy=item[1]*(1.+.16*cos(t*1.234+item[2]))
    for k in sea_lights.size():
        var l=sea_lights[k]
        l.rotation.x=.113*sin(t*.71+k)
        l.rotation.z=.132*sin(t*1.5+k*.6)


func set_quality(level):
    super(level)
    if not leaf_groups:return
    for item in leaf_groups:
        item[1].visible_instance_count=floori(item[1].instance_count*[.32,.71,1.][level])
    for j in small_fish.size():small_fish[j][0].visible=level>0 or j%3==0
