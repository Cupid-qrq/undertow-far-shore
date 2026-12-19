extends Node3D

# "Petrel". A light sculpture split into three free flying pieces. Hand pose
# and free flight run on separate tracks and meet at the same latch marker.
# Authored poses are in artist space. Cubic tangents scale with key duration.
const TRAIL=preload("res://shore/shaders/afterglow.gdshader")
const REST=[.0, 229.,-177.,-431., -19.,-46.,25.,.0]
const ENTER=[
    [.0,325.,-428.,-354.,-87.,-26.,-68.,.12],
    [.059,280.,-297.,-378.,-43.,-39.,-41.,.25],
    [.107,206.,-159.,-411.,-34.,-33.,-18.,.37],
    [.177,153.,-111.,-472.,-16.,-22.,18.,.79],
    [.232,116.,-89.,-493.,-19.,-16.,32.,1.],
    [.288,125.,-98.,-474.,-22.,-17.,34.,.77],
    [.352,199.,-133.,-426.,-28.,-21.,21.,.0],
    [.407,242.,-181.,-391.,-38.,-27.,23.,.0],
    [.479,214.,-148.,-417.,-26.,-22.,30.,.0],
    [.591,229.,-177.,-431.,-19.,-46.,25.,.0]]
const RECALL=[
    [.0,265.,-381.,-338.,-67.,-31.,-17.,.18],
    [.06,143.,-244.,-463.,-31.,-34.,36.,.51],
    [.114,66.,-119.,-453.,-27.,-29.,47.,.88],
    [.199,91.,-101.,-419.,-16.,-28.,30.,.631],
    [.272,195.,-132.,-434.,-26.,-29.,18.,.0],
    [.321,241.,-181.,-391.,-38.,-18.,24.,.0],
    [.393,221.,-151.,-404.,-28.,-23.,29.,.0],
    [.491,229.,-177.,-431.,-19.,-46.,25.,.0]]
const SLICE=[
    [REST,[.051,301.,-88.,-376.,-39.,-57.,-12.,.0],[.087,216.,-56.,-493.,-43.,-36.,18.,.0],
     [.129,-34.,-86.,-627.,-60.,24.,66.,.0],[.174,-203.,-203.,-529.,-75.,42.,129.,.0],
     [.224,-145.,-241.,-468.,-64.,29.,127.,.0],[.319,132.,-212.,-428.,-33.,-31.,63.,.0],
     [.401,241.,-144.,-401.,-29.,-22.,21.,.0],[.469,229.,-177.,-431.,-19.,-46.,25.,.0]],
    [REST,[.051,-77.,-167.,-431.,-32.,6.,79.,.0],[.093,-136.,-134.,-551.,-53.,-11.,60.,.0],
     [.148,166.,-24.,-608.,-56.,-31.,-21.,.0],[.201,349.,-39.,-436.,-36.,-11.,-63.,.0],
     [.274,295.,-128.,-363.,-13.,11.,-33.,.0],[.371,208.,-176.,-416.,-38.,-25.,35.,.0],
     [.463,229.,-177.,-431.,-19.,-46.,25.,.0]],
    [REST,[.072,174.,-203.,-324.,-27.,-16.,47.,.11],[.131,105.,-127.,-548.,-71.,-23.,34.,.0],
     [.176,42.,-59.,-747.,-79.,-28.,16.,.0],[.221,34.,-74.,-717.,-73.,-14.,31.,.0],
     [.324,246.,-131.,-413.,-59.,-19.,-47.,.15],[.403,275.,-178.,-361.,-37.,-28.,-4.,.31],
     [.477,206.,-155.,-406.,-27.,-29.,39.,.0],[.571,229.,-177.,-431.,-19.,-46.,25.,.0]],
    [REST,[.081,121.,-41.,-417.,-9.,-34.,12.,.43],[.167,103.,-43.,-452.,-21.,-24.,23.,1.],
     [.234,136.,-27.,-436.,-23.,-17.,-9.,.0],[.286,127.,-109.,-671.,-65.,17.,68.,.0],
     [.339,-72.,-257.,-563.,-68.,39.,117.,.0],[.421,63.,-248.,-423.,-27.,8.,89.,.0],
     [.536,261.,-149.,-393.,-37.,-26.,13.,.0],[.645,229.,-177.,-431.,-19.,-46.,25.,.0]]
]
const FLOURISH=[
    REST,[.144,161.,-106.,-451.,-24.,-26.,48.,.0],[.286,129.,-47.,-488.,-14.,-8.,65.,.0],
    [.571,123.,-41.,-469.,-8.,9.,77.,.0],[.81,119.,-29.,-488.,-13.,28.,79.,.0],
    [1.046,122.,-44.,-494.,-14.,26.,71.,.0],[1.243,136.,-64.,-478.,-17.,-6.,57.,.0],
    [1.419,115.,-121.,-519.,-31.,-42.,57.,.34],[1.59,79.,-105.,-535.,-16.,-38.,39.,.87],
    [1.753,136.,-121.,-437.,-23.,-29.,41.,.61],[1.907,206.,-147.,-396.,-21.,-19.,19.,.0],
    [1.981,249.,-184.,-398.,-39.,-27.,17.,.0],[2.109,214.,-149.,-416.,-27.,-23.,31.,.0],
    [2.243,229.,-177.,-431.,-19.,-46.,25.,.0]]
const HIT=[.116,.122,.146,.273]
const LINK=[.202,.219,.312,.386]
const TINT=["71fcf3","ffc684","c798ff","ff5c6c","92fddd","a27aff","ffce88","91d6ff"]
var rig
var actor
var right
var blade
var joint={}
var bones={}
var paint
var program=ENTER
var skin=0
var state="quiet"
var time0=.0
var clock=.0
var mode=-1
var number=0
var current=REST.duplicate()
var prior=REST.duplicate()
var lerp_time=.0
var opened=.0
var choice=0
var pending=-1
var chain=-1
var linger=.0
var held=false
var on=false
var swung=false
var caught=true
var emitted=0
var clicks=0
var landed=0
var rumble=.0
var shock=.0
var sample_age=.0
var glow
var mesh
var surface
var points=[]
var old_twist=.0
var last_angle=.0
var old_shift=Vector3.ZERO
var last_shift=Vector3.ZERO
var inertia=.0
var flare=0.


func mount(hand,cloth):
    rig=hand
    visible=false
    right=hand.forge.mount("petrel_hand",self,cloth,2,false)
    for child in right.get_children():bones[String(child.name)]=child
    paint=hand.forge.material("f85214","25e9fa","fbefe1",2.61,.63,.426)
    blade=hand.forge.mount("petrel",self,paint,2,false)
    for child in blade.get_children():joint[String(child.name)]=child
    glow=MeshInstance3D.new()
    add_child(glow)
    glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    glow.layers=2
    mesh=ImmediateMesh.new()
    glow.mesh=mesh
    surface=ShaderMaterial.new()
    surface.shader=TRAIL
    glow.material_override=surface
    glow.extra_cull_margin=4.
    reset()


func coat(id):
    skin=clampi(id,0,7)
    var ink=rig.Gear.pigments(0,skin)
    if skin==0:ink=["ff5a26","31efff","f2ead7"]
    paint.set_shader_parameter("paint",Color(ink[0]))
    paint.set_shader_parameter("inlay",Color(ink[1]))
    paint.set_shader_parameter("enamel",Color(ink[2]))
    surface.set_shader_parameter("color_start",Color(ink[1]))
    surface.set_shader_parameter("color_end",Color(TINT[skin]))


func reset():
    on=false
    state="quiet"
    mode=-1
    visible=false
    rig.holder.visible=true
    if rig.offhand:rig.offhand.visible=rig.active==3
    pending=-1
    held=false
    chain=-1
    opened=.0
    last_angle=.0
    last_shift=Vector3.ZERO
    points.clear()
    mesh.clear_surfaces()
    shock=.0
    flare=.0
    linger=.0
    current=REST.duplicate()


func sound(id,volume,rate=1.):
    if actor:actor.run.sfx("petrel_"+id,volume,rate)


func start(type,path,blend=.0):
    old_twist=wrapf(last_angle,-PI,PI)
    old_shift=last_shift
    state=type
    time0=.0
    prior=current.duplicate()
    program=path
    lerp_time=blend


func draw_now(p):
    actor=p
    on=true
    rig.crossfade=.0
    rig.glance=.0
    rig.inspect_t=.0
    rig.aim=.0
    held=false
    chain=-1
    mode=-1
    pending=-1
    caught=false
    linger=.0
    if state=="quiet":
        last_angle=.0
        last_shift=Vector3.ZERO
        current=ENTER[0].duplicate()
    var blend=.083 if visible else .0
    number+=1
    choice=number%2
    start("arrival",ENTER if choice==1 else RECALL,blend)
    sound("wake",-2.1,1. if choice else 1.12)
    actor.run.app.pad.rumble(.069,.23,.053)


func retire():
    if not on:return
    on=false
    pending=-1
    held=false
    chain=-1
    mode=-1
    if not visible:reset()
    else:
        start("away",[current.duplicate(),[.074,299.,-281.,-357.,-59.,-19.,-21.,.1],[.128,363.,-447.,-333.,-86.,-43.,-49.,.11]])
        sound("return",-5.91)


func inspect():
    if not on:return
    pending=-1
    mode=-1
    chain=-1
    caught=false
    start("flourish",FLOURISH,.119)
    sound("play",-3.1,.88)


func strike(which):
    mode=which
    if which!=3:chain=which
    pending=-1
    swung=false
    caught=which!=3
    clicks+=1
    start("cut",SLICE[which],.061 if which!=1 else .079)
    sound("edge"+str(which),-1.49 if which!=3 else -2.7,1.+.017*(clicks%3))
    if actor and actor.run.app.testing:print("PETREL slash=",which," t=",snappedf(actor.local_time,.001))


func request(cmd):
    var is_alt=cmd.get("alternate",false) or cmd.get("resonate",false)
    if cmd.get("inspect",false) or cmd.reload:inspect()
    if cmd.shoot or cmd.tap or is_alt:
        var next=3 if is_alt else (chain+1)%3
        if state in ["idle","flourish"] or (state=="arrival" and time0>.151):
            strike(next)
        elif state=="cut" and time0>=LINK[mode]:
            strike(next)
        elif cmd.tap or (cmd.shoot and not held) or is_alt:
            pending=next
        held=true
    else:held=false
    cmd.aim=false
    cmd.shoot=false
    cmd.tap=false
    cmd.reload=false
    cmd.resonate=false
    cmd.inspect=false


func pulse():
    swung=true
    shock=.78
    var who=actor
    if not who:return
    var w=who.run
    var eye=who.camera.global_position
    var ahead=-who.camera.global_basis.z
    var touch=false
    for d in w.foes.duplicate():
        if not is_instance_valid(d) or d.gone or not d.active:continue
        var to=d.position-eye
        if to.length()>3.41+d.rad or ahead.dot(to.normalized())<.47:continue
        if not w.trace(eye,d.position).is_empty():continue
        if d.shielded:
            d.deflect()
            continue
        var at0=d.position-to.normalized()*d.rad*.84
        var power=[104.,111.,184.,216.][mode]*who.power
        var done=d.hit(power,false,to.normalized())
        w.hit_flash=.27
        w.hit_kill=done
        w.hit_crit=false
        w.popup(at0,power,false,d.id)
        w.fx.ring(at0,.93,"cyan",.23,ahead)
        w.fx.spark(at0,-ahead,9,"ice",.841)
        touch=true
        who.energy(4.1)
    var hit=w.trace(eye,eye+ahead*2.63)
    if hit:
        w.impact_wall(hit.position,hit.normal,3,"cyan")
        w.fx.spark(hit.position,hit.normal,6,"cyan",.66)
        touch=true
    if touch:
        if w.app.testing:print("PETREL touch ",mode," time=",snappedf(w.seconds,.001))
        landed+=1
        sound("hit",-2.13)
        rumble=.045
        shock=1.21
    who.run.app.pad.rumble(.141 if touch else .046,.47 if touch else .21,.076 if touch else .046)


func sample_keys(keys,t):
    if t<=.0:return keys[0].duplicate()
    if t>=keys[-1][0]:return keys[-1].duplicate()
    var i=0
    while i<keys.size()-2 and t>keys[i+1][0]:i+=1
    var a=keys[maxi(i-1,0)]
    var b=keys[i]
    var c=keys[i+1]
    var d=keys[mini(keys.size()-1,i+2)]
    var interval=c[0]-b[0]
    var f=(t-b[0])/interval
    var result=b.duplicate()
    for j in range(1,b.size()):
        var pre=(c[j]-a[j])*interval/(c[0]-a[0])
        var post=(d[j]-b[j])*interval/(d[0]-b[0])
        result[j]=lerpf(b[j],c[j],f*f*(3.-2.*f))+f*(1.-f)*(pre*(1.-f)-post*f)
    return result


func ticks(dt):
    clock+=dt
    if state=="quiet":return
    linger=maxf(.0,linger-dt)
    rumble=maxf(.0,rumble-dt)
    shock=move_toward(shock,.0,dt*6.97)
    flare=move_toward(flare,.0,dt*5.13)
    var old=time0
    time0+=dt*(.25 if rumble>.0 else 1.)
    if state=="cut" and time0>=HIT[mode] and not swung:pulse()
    if state=="arrival" and time0>=(.352 if choice else .272) and not caught:latch()
    if state=="cut" and mode==3 and not caught and time0>=.226:latch()
    if state=="flourish":
        if old<1.39 and time0>=1.39:sound("play",-4.14,1.237)
        if not caught and time0>=1.902:latch()
    if pending>=0 and ((state=="arrival" and time0>=.168) or (state=="cut" and time0>=LINK[mode])):
        strike(pending)
    if time0>=program[-1][0]:
        if state=="away":
            reset()
            return
        if state=="cut":linger=.41
        state="idle"
        mode=-1
        if linger<=.0:chain=-1
    current=sample_keys(program,time0)
    var fade=1.-smoothstep(.0,maxf(.001,lerp_time),time0) if lerp_time>0. else .0
    for j in range(1,8):current[j]=lerpf(current[j],prior[j],fade)
    current[0]=.0
    var spin=.0
    var shift=Vector3.ZERO
    var free=clampf(current[7],.0,1.)
    if state=="arrival":
        var x=clampf((time0-.057)/(.295 if choice else .215),.0,1.)
        spin=(1.-smoothstep(.0,1.,x))*TAU*(1. if choice else -1.)
        shift=Vector3(-.077,.161,-.053)*sin(PI*x)
    elif state=="flourish":
        var e=smoothstep(1.34,1.91,time0)
        spin=TAU*2.*e
        shift=Vector3(-.116,.146,-.086)*sin(PI*e)
    elif mode==3:
        var e=smoothstep(.0,.232,time0)
        spin=TAU*e
        shift=Vector3(-.096,.057,-.083)*sin(PI*e)
    last_angle=lerp_angle(spin,old_twist,fade)
    last_shift=shift.lerp(old_shift,fade)
    opened=lerpf(opened,free,1.-exp(-dt*38.))
    inertia=lerpf(inertia,clampf((current[1]-prior[1])*.001,-.2,.2),1.-exp(-dt*11.))


func latch():
    caught=true
    emitted+=1
    flare=1.
    shock=.324
    sound("catch",-3.1,1.141 if choice else .961)
    if actor:actor.run.app.pad.rumble(.084,.39,.044)


func draw_strip(dt,fast):
    sample_age+=dt
    while not points.is_empty() and clock-points.front()[0]>.126:points.pop_front()
    var top=blade.transform*Vector3(.0,.312,.0)
    var heel=blade.transform*Vector3(.0,.096,.0)
    if fast and (points.is_empty() or sample_age>.0067):
        points.append([clock,top,heel])
        sample_age=.0
    mesh.clear_surfaces()
    if points.size()<2:return
    surface.set_shader_parameter("luminance",lerpf(.474,1.031,rig.radiance))
    surface.set_shader_parameter("force",.923 if state=="cut" else .089)
    mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
    for i in range(points.size()-1,-1,-1):
        var item=points[i]
        var age=clampf((clock-item[0])/.126,.0,1.)
        mesh.surface_set_uv(Vector2(age,.0))
        mesh.surface_add_vertex(item[1])
        mesh.surface_set_uv(Vector2(age,1.))
        mesh.surface_add_vertex(item[2])
    mesh.surface_end()


func pose(dt,bob,speed,guard,boost):
    if state=="quiet":return
    ticks(dt)
    if state=="quiet":return
    var h=rig
    var receding=state=="arrival" and time0<.079 and lerp_time<.001
    if receding:
        var fade=smoothstep(.0,.079,time0)
        h.holder.position+=Vector3(.11,-.39,.08)*fade
        h.holder.rotation.z-=fade*.93
        if h.offhand and h.active==3:h.offhand.position.y-=fade*.386
    visible=not receding or time0>.061
    if state=="away":h.crossfade=maxf(.796,h.crossfade)
    h.holder.visible=receding
    if h.offhand:h.offhand.visible=receding and h.active==3 and guard<.09
    if not visible:return
    var free=opened
    var position0=Vector3(current[1],current[2],current[3])*.001
    position0+=Vector3(-h.sway.x*.019,-h.sway.y*.014+h.plunge*.00171,.0)
    position0+=Vector3(sin(bob)*.016,absf(cos(bob))*.016-.008,cos(bob)*.019)*speed
    position0+=Vector3(.043,-.018,.029)*guard+Vector3(-.051,.017,.013)*boost
    position0.y+=.0042*sin(clock*2.19)
    var angles=Vector3(current[4],current[5],current[6])*(PI/180.)
    angles+=Vector3(h.sway.y*.043,.087*h.sway.x,sin(clock*1.78)*.039-.314*boost)
    if actor and actor.run.session_type=="recital" and not actor.run.improv:
        var settling=1. if state=="idle" else smoothstep(program[-1][0]-.128,program[-1][0],time0)
        if lerp_time>.0:settling+=1.-smoothstep(.0,lerp_time,time0)
        angles.z-=.714*settling
        position0+=Vector3(.031,.012,.0)*settling
    right.transform=Transform3D(Basis.from_euler(angles),position0)
    for i in range(4):
        var bend=free*clampf((4.-i)*.34,.37,1.)
        bones["digit%d"%i].rotation.y=-bend*1.07
    bones.thumb.rotation.x=-.33*free
    bones.thumb.rotation.y=.63*free
    blade.transform=Transform3D(right.basis*Basis(Vector3.BACK,last_angle)*Basis(Vector3.RIGHT,.21*free),position0+last_shift)
    var l=clampf(free+shock*.23,.0,1.)
    var hover=sin(clock*2.631)
    joint.sun.rotation.z=clock*1.331+last_angle*.26
    joint.port.rotation.z=.419*l+.053*flare
    joint.starboard.rotation.z=-.419*l-.053*flare
    joint.north.rotation.z=.206*l+.021*hover
    joint.south.rotation.z=-.206*l-.021*hover
    joint.fish.rotation.z=sin(clock*4.67)*.217+inertia*2.367+free*.67
    joint.fish.rotation.x=sin(clock*5.31)*.36+.47*boost+.28*speed*sin(bob)
    for k in 3:joint["spark%d"%k].rotation.y=clock*4.13+k*.21
    paint.set_shader_parameter("luminosity",(.364+.064*hover+.213*free+flare*.273+shock*.142)*(.59+.41*h.radiance))
    h.pulse_light.light_color=Color(TINT[skin])
    h.pulse_light.position=blade.position+Vector3.UP*.091
    h.pulse_light.light_energy=.014*(1.+l*.73+flare)*h.radiance
    h.rim.light_energy=.177
    h.gauntlet.visible=true
    var left0=Vector3(-.237,-.224,-.353)+Vector3(.029,.041,-.034)*free
    var receive=sin(PI*clampf((time0-.18)*.821,.0,1.)) if state=="flourish" else .0
    if guard<.18:
        h.gauntlet.position=left0+Vector3(.039,.022,.058)*boost+Vector3(.011*sin(bob),.014*cos(bob),.0)*speed
        h.gauntlet.position+=Vector3(.069,.08,-.041)*receive
        h.gauntlet.rotation=Vector3(.173+free*.34+receive*.26,-.53-.044*hover,-.81-.62*free-receive)
    h.orient_arm(h.sleeve_l,h.gauntlet.position,Vector3(-.363,-.463,-.079),-.539)
    var wrist0=right.transform*Vector3(.036,-.019,.097)
    h.orient_arm(h.sleeve_r,wrist0,Vector3(.374,-.432,-.036),-.97)
    var quick=state=="cut" and time0<LINK[mode]+.036
    draw_strip(dt,quick or last_shift.length_squared()>.00061)
