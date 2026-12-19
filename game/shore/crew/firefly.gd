extends Node3D

# An autonomous bathysphere. It moves in world space, checks occlusion,
# warns about approaching machines and scouts hidden recordings.
const UP=Vector3.UP
const FLAT=Vector3(1.,.0,1.)
const COOLDOWN=12.
var session
var body
var mesh
var joints={}
var start={}
var age=.0
var ready_in=.0
var pulse=.0
var next=.0
var jump=.0
var combat_cd=3.
var repair_cd=.0
var face_time=.0
var live=false
var alert=-1
var hidden_time=.0
var other_side=false
var blink=.0
var energy=.0
var eye_state=.0
var previous=Vector3.ZERO
var travel=Vector3.ZERO
var mat
var saluted=0
var light
var stuck=.0
var backoff=.0
var last_hint=-1
var fall=0.
var scan_count=0
var rescued=0
var hovering=Vector3.ZERO

func install(w):
    session=w
    var f=w.site.foundry()
    mat=f.material("ff701f","71faff","ede2b7",1.14,.52,.31)
    body=Node3D.new()
    add_child(body)
    mesh=f.mount("firefly",body,mat)
    for part in mesh.get_children():
        joints[str(part.name)]=part
        start[str(part.name)]=part.transform
    light=OmniLight3D.new()
    add_child(light)
    light.light_color=Color("ffcd83")
    light.light_energy=.54
    light.omni_range=2.61
    light.position=UP*.31
    light.light_volumetric_fog_energy=.062
    visible=false


func rest():
    live=false
    visible=false
    face_time=.0
    ready_in=.0
    repair_cd=3.
    pulse=.0
    travel=Vector3.ZERO
    hidden_time=.0
    alert=-1
    age=.0
    stuck=.0


func activate():
    var p=session.pilot
    var c=p.camera
    var q=c.global_position-c.global_basis.z*2.21+c.global_basis.x*1.14
    var hit=session.trace(c.global_position,q)
    if hit:q=hit.position+hit.normal*.41
    position=q
    previous=q
    hovering=q
    live=true
    visible=true
    body.scale=Vector3.ONE*.31
    if session.current_zone==0 and session.camp<=2:
        face_time=4.42
        chirp()
        session.hint("灯仔已上线    /    T  发出探测波",4.11)
    else:face_time=1.03


func chirp():
    session.sfx("chirp" if ResourceLoader.exists("res://audio/chirp.ogg") else "pickup",-3.18,1.29)


func scout():
    if not live or ready_in>.0:return
    ready_in=COOLDOWN
    face_time=.72
    pulse=5.3
    scan_count+=1
    session.sfx("scan",-3.76)
    chirp()
    session.fx.ring(position,16.1,"cyan",.73)
    session.fx.ring(position,41.1,"lime",1.36)
    var highlighted=0
    for foe in session.foes:
        if foe.gone:continue
        foe.exposed=5.3
        foe.visible_hp=4.8
        if not foe.boss:foe.stagger=maxf(foe.stagger,.49)
        highlighted+=1
    var closest=INF
    alert=-1
    for m in session.site.trinkets:
        if not m[2].visible:continue
        var dist=m[0].distance_to(position)
        if dist<45.:session.scouted|=1<<m[1]
        if dist<closest:
            closest=dist
            alert=m[1]
    if highlighted:
        session.hint("潮声探测    ·    标记 %d 台机体"%highlighted,2.03)
    elif alert>=0:
        session.hint("灯仔    /    遗音信号  %d m"%roundi(closest),2.5)
    else:session.hint("灯仔    /    本区遗音已齐",2.39)
    session.app.pad.rumble(.28,.15,.12)


func heal(p):
    if repair_cd>0.:return
    if p.health>47. and p.shield>9.:return
    repair_cd=17.3
    face_time=1.42
    rescued+=1
    session.fx.arc(position,p.camera.global_position+Vector3.DOWN*.6,"lime",.025)
    session.fx.ring(p.position+UP*.14,1.33,"lime",.57)
    p.health=minf(p.health_cap,p.health+18.)
    p.shield=minf(p.shield_cap,p.shield+22.)
    session.healed=.51
    chirp()


func pose(name0,r,sz=Vector3.ONE):
    var t=start[name0]
    joints[name0].transform=Transform3D(Basis.from_euler(r)*t.basis*Basis.from_scale(sz),t.origin)


func animate(dt,looking):
    var f=sin(age*7.57)*.256+.177
    var d=sin(age*2.57)
    var b=clampf(absf(fposmod(age,3.811)-1.71)*12.9,.05,1.)
    var l=clampf(age*2.7,.25,1.)
    var sc=l*(1.-smoothstep(.13,1.7,hidden_time))
    var x=global_position.distance_to(session.pilot.camera.global_position)
    body.scale=Vector3.ONE*lerpf(.77,1.,smoothstep(.0,1.,face_time))*clampf(sc*smoothstep(.52,1.36,x),.001,1.)
    body.rotation.z=sin(age*2.48)*.104+clampf(travel.x*.027,-.42,.42)
    body.rotation.x=sin(age*3.56)*.068+(.173*sin(age*7.75) if face_time>.7 else .0)
    pose("flapL",Vector3(.0,.0,-f))
    pose("flapR",Vector3(.0,.0,f))
    pose("lure",Vector3(-.034-.163*d,.0,cos(age*3.31)*.056))
    for key in ["eyeL","eyeR"]:pose(key,Vector3.ZERO,Vector3(1.,b,1.))
    for key in ["tailL","tailR"]:pose(key,Vector3(.08*sin(age*4.),f*.83,.0))
    if looking.length_squared()>.01:
        var target=atan2(-looking.x,-looking.z)
        rotation.y=lerp_angle(rotation.y,target,1.-exp(-7.41*dt))
        rotation.x=lerpf(rotation.x,asin(clampf(looking.normalized().y,-.46,.46)),1.-exp(-6.2*dt))
    light.light_energy=sc*(.64+.22*d+.7*minf(1.,pulse))
    mat.set_shader_parameter("charged",clampf(pulse,.0,1.)*.36)


func tick(dt,cmd):
    if not session.companion_on:return
    if not live:activate()
    age+=dt
    face_time=maxf(.0,face_time-dt)
    ready_in=maxf(.0,ready_in-dt)
    pulse=maxf(.0,pulse-dt)
    repair_cd=maxf(.0,repair_cd-dt)
    if cmd.get("scout",false):scout()
    var p=session.pilot
    var combat=not session.foes.is_empty()
    var cam=p.camera
    var origin=cam.global_position
    var forward=-p.basis.z
    var side=p.basis.x
    var point=origin+forward*1.58+side*1.94+UP*.374
    var looking=forward
    var waypoint=session.next_signal
    if pulse>0. and alert>=0 and not combat:
        for item in session.site.trinkets:
            if item[1]==alert and item[2].visible:waypoint=item[0]
    if waypoint.is_finite() and not combat:
        var dir=(waypoint-p.position)*FLAT
        point=origin+dir.limit_length(4.6)+side*1.31+UP*.36
        looking=dir.normalized()
    if combat:
        heal(p)
        point=origin+p.basis.z*1.12-p.basis.x*1.79+UP*1.37
    if face_time>.0:
        point=origin+cam.global_basis.x*1.46-cam.global_basis.z*2.48+UP*.186
        looking=origin-position
    point+=UP*sin(age*2.19)*.176+side*sin(age*.823)*.17
    var wall=session.trace(origin,point)
    if wall:point=wall.position+wall.normal*.49
    if session.trace(origin,position):
        hidden_time+=dt
        if hidden_time>1.4:position=point
    else:hidden_time=maxf(.0,hidden_time-dt*2.)
    var delta=point-position
    var step=(delta*4.12).limit_length(18.3)
    travel=travel.lerp(step,1.-exp(-7.57*dt))
    if delta.length()>10.5:
        position=point
        travel=Vector3.ZERO
    else:position+=travel*dt
    if travel.length()>5. and int(age*22.)!=int((age-dt)*22.):
        session.fx.ray(position,position-travel*.068,.019,"lime",.27)
    animate(dt,looking)
