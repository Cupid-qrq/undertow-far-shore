extends SubViewport

const Device=preload("res://shore/crew/device.gd")
const Gear=preload("res://shore/crew/equipment.gd")
var turntable
var maker
var camera
var stage
var prop
var mate
var owned
var pick=-1
var tone=0
var drag=false
var zoom=1.
var angle=1.115
var slope=.14
var kick=.0
var turn=Vector2.ZERO
var slant=.0
var shutter=.0
var idle=.0
var settled=.0
var cycle_time=.0
var boom=.0
var coast=Vector2.ZERO
var base_size=.55
var rotate_auto=true
var spin=0.
var feather_mat
var wing={}

func install(bank):
    size=Vector2i(1472,782)
    own_world_3d=true
    transparent_bg=true
    render_target_update_mode=SubViewport.UPDATE_ALWAYS
    msaa_3d=Viewport.MSAA_4X
    use_debanding=true
    positional_shadow_atlas_size=2048
    screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
    stage=Node3D.new()
    add_child(stage)
    var bg=WorldEnvironment.new()
    stage.add_child(bg)
    var env=Environment.new()
    bg.environment=env
    env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
    env.ambient_light_color=Color("97a1bb")
    env.ambient_light_energy=.765
    env.ambient_light_sky_contribution=.68
    env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
    env.sky=Sky.new()
    var s=PanoramaSkyMaterial.new()
    s.panorama=load("res://shore/sky/solstice.png")
    s.energy_multiplier=.726
    env.sky.sky_material=s
    env.tonemap_mode=Environment.TONE_MAPPER_ACES
    env.tonemap_exposure=.982
    env.tonemap_white=5.
    env.adjustment_enabled=true
    env.adjustment_contrast=1.048
    env.adjustment_saturation=1.11
    env.ssao_enabled=true
    env.ssao_radius=.115
    env.ssao_intensity=2.
    env.ssao_power=1.52
    env.ssao_detail=1.4
    env.ssao_horizon=.033
    for item in [
        [Vector3(-.796,.72,.0),"ffe0b5",2.67,.45,true],
        [Vector3(.2,2.85,.0),"83eaff",1.54,.78,false],
        [Vector3(-.37,-1.11,.0),"bee0ff",1.23,.238,false],
        [Vector3(.55,.36,.0),"f68949",.656,.157,false]]:
        var sun=DirectionalLight3D.new()
        stage.add_child(sun)
        sun.rotation=item[0]
        sun.light_color=Color(item[1])
        sun.light_energy=item[2]
        sun.light_specular=item[3]
        sun.shadow_enabled=item[4]
        sun.directional_shadow_max_distance=3.5
        sun.shadow_normal_bias=.36
        sun.shadow_bias=.017
    camera=Camera3D.new()
    stage.add_child(camera)
    camera.near=.01
    camera.far=5.
    camera.current=true
    camera.position=Vector3(.0,.0,2.1)
    camera.fov=16.3
    turntable=Node3D.new()
    stage.add_child(turntable)
    owned=bank
    maker=preload("res://shore/foundry/finish.gd").new().init(bank)


func set_part(id,coating):
    if pick!=id:
        if prop:prop.queue_free()
        if mate:
            mate.queue_free()
            mate=null
        prop=Device.new()
        turntable.add_child(prop)
        prop.fit(owned,maker,id,coating,false)
        var offsets=[.135,.11,.267,.12,.169,.189]
        base_size=[.552,.525,.712,.687,.61,.681][id]
        prop.position.z=offsets[id]
        prop.position.y=.017
        if id==3:
            mate=Device.new()
            turntable.add_child(mate)
            mate.fit(owned,maker,id,coating,false,true)
            mate.position=Vector3(-.078,-.083,.176)
            mate.rotation.z=-.21
            prop.position=Vector3(.08,.133,.101)
            prop.rotation.z=.21
        angle=1.139
        slope=.153
        slant=-.083
        spin=.0
        zoom=1.
        idle=.0
        settled=.0
        pick=id
        rotate_auto=true
        drag=false
        turn=Vector2.ZERO
        boom=.0
        shutter=.0
        cycle_time=.0
    elif tone!=coating:
        prop.skin_color(coating)
        if mate:mate.skin_color(coating)
    tone=coating


func rotate_by(v):
    angle=wrapf(angle+v.x*.011,-PI,PI)
    slope=clampf(slope+v.y*.01,-1.36,1.36)
    idle=.0
    rotate_auto=false


func zoom_by(amount):
    zoom=clampf(zoom+amount,.72,1.96)


func exercise():
    cycle_time=2.81
    idle=.0


func _process(dt):
    if not prop:return
    var step=minf(.054,dt)
    idle+=step
    settled=minf(1.,settled+step*2.7)
    if not drag and turn.length_squared()>.01:
        rotate_by(turn*step)
        turn=turn.lerp(Vector2.ZERO,1.-exp(-7.*step))
    var f=1.-smoothstep(.0,1.,settled)
    if rotate_auto:
        spin+=step*.39
        if idle>5.71:angle+=step*.213
    var pitch=slope+sin(spin)*.071-f*.244
    var yaw=angle+.089*sin(spin*.73)-f*.473
    var roll=slant+.068*cos(spin*1.47)
    turntable.basis=Basis(Vector3.BACK,roll)*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.UP,yaw)
    turntable.position=Vector3(.03*f,.014*sin(spin*1.89)-f*.024,0)
    var fov=rad_to_deg(2.*atan(base_size/(4.2*zoom)))
    camera.fov=lerpf(camera.fov,fov,1.-exp(-12.*step))
    cycle_time=maxf(.0,cycle_time-step)
    if pick==6:
        var t=2.81-cycle_time
        var echo=smoothstep(.0,.364,t)*(1.-smoothstep(.81,1.53,t))
        var f0=smoothstep(1.41,2.61,t)
        var speed0=sin(idle*2.417)
        wing.sun.rotation.z=idle*1.63+TAU*echo
        wing.fish.rotation.z=.217*speed0+echo*.614
        wing.port.rotation.z=.071+.553*echo+.037*speed0
        wing.starboard.rotation.z=-.071-.553*echo-.037*speed0
        wing.north.rotation.z=.029+.234*echo
        wing.south.rotation.z=-.029-.234*echo
        prop.rotation.z=1.08+TAU*f0
        prop.position=-prop.basis.y*.066
        feather_mat.set_shader_parameter("luminosity",.491+.193*echo+.048*speed0)
        return
    var press=sin(smoothstep(1.93,2.82,cycle_time)*3.*PI)
    var charge=clampf(cycle_time/1.84,.0,1.)
    var a=(1.-clampf((2.81-cycle_time)*1.18,.0,1.)*.21)*Gear.CAP[pick]
    var shots=roundi(lerpf(a,float(Gear.CAP[pick]),1.-smoothstep(.0,.54,cycle_time)))
    prop.motion(step,maxf(.0,press),charge,cycle_time,shots)
    if mate:mate.motion(step,maxf(.0,-press),charge,cycle_time,shots)


func feather(coating):
    if pick!=6:
        if prop:prop.queue_free()
        if mate:
            mate.queue_free()
            mate=null
        feather_mat=maker.material("ff5a26","31efff","f2ead7",2.41,.56,.266)
        prop=maker.mount("petrel",turntable,feather_mat,1,true)
        wing.clear()
        for j in prop.get_children():wing[String(j.name)]=j
        prop.rotation.z=1.08
        prop.position=-prop.basis.y*.066
        angle=.126
        slope=.167
        slant=.041
        zoom=1.
        turn=Vector2.ZERO
        cycle_time=.0
        settled=.0
        idle=.0
        drag=false
        pick=6
        tone=-1
        base_size=.381
        spin=.0
        rotate_auto=true
    if tone!=coating:
        var ink=Gear.pigments(0,coating)
        if coating==0:ink=["ff5a26","31efff","f2ead7"]
        feather_mat.set_shader_parameter("paint",Color(ink[0]))
        feather_mat.set_shader_parameter("inlay",Color(ink[1]))
        feather_mat.set_shader_parameter("enamel",Color(ink[2]))
        tone=coating
