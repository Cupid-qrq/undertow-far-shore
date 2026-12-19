extends "res://src/pilot.gd"
const Suit=preload("res://shore/crew/hands.gd")
const Gear=preload("res://shore/crew/equipment.gd")
const UP=Vector3.UP
const FLAT=Vector3(1.,.0,1.)
var cord={}
var hook_target={}
var rope_time=.0
var rebound=.0
var hook_cooldown=.0
var catches=0
var chain_hits=0
var anchor_bonus=.0
var reserve_clock=[]
var stability=1.
var speed_tune=1.
var pull_bonus=false
var brisk=false
var afterglow=.0
var phase_shift=0.
var safe_clock=.0
var landing_cd=.0
var wrist_time=.0
var stream_boost=.0
var old_slot=0
var return_to_blade=false
var was_aim=false

func create_rig():
    var frame=Suit.new()
    frame.skins=run.skin_list.duplicate()
    return frame


func build(session,bank,settings):
    banks=Gear.CAP
    cadence=Gear.PERIOD
    refill=Gear.VENT
    magnify=Gear.ZOOM
    recoil_up=[.009,.043,.047,.006,.002,.062]
    recoil_shake=[.107,.329,.36,.092,.052,.428]
    ammo=banks.duplicate()
    super(session,bank,settings)
    camera.far=1460.


func restore(spawn,_sector,upgrades):
    rig.petrel.reset()
    rig.petrel.coat(run.app.atlas.carry.tone)
    old_slot=selected
    return_to_blade=false
    was_aim=false
    super(spawn,0,upgrades)
    cord.clear()
    hook_target.clear()
    hook_cooldown=.0
    landing_cd=.0
    afterglow=.0
    rope_time=.0
    rebound=.0
    phase_shift=.0
    wrist_time=.0
    reserve_clock=[.0,.0,.0,.0,.0,.0]
    rig.grappling=.0
    rig.fly_time=.0
    rig.inspect_t=.0
    rig.glance=.0
    rig.spring=.0
    rig.cadence=.0
    rig.pair_hit=.0
    camera.fov=config.fov


func sprint_speed():
    return (11.17 if wielding() else (10.84 if selected==3 else 8.52))*(1.+stream_boost*.29)*speed_tune*(1.17 if afterglow>.0 else 1.)


func beyond():
    return run.site.lost(position)


func safe_spot():
    if not run.site.is_safe(position) or not cord.is_empty() or landing_cd>.0:return false
    if safe_clock>0.:return false
    safe_clock=.21
    # A recovery point must have enough support on both sides.
    for dir in [Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD]:
        var p=position+dir*.51
        var hit=run.trace(p+UP*.58,p-UP*.87)
        if hit.is_empty() or hit.normal.y<.654:return false
    return true


func wielding():
    return rig.petrel.on


func toggle_blade():
    var blade=rig.petrel
    run.app.bindings.ads=false
    was_aim=false
    if blade.on:
        pick(selected)
        return
    if run.session_type=="hub" and run.range_on:return
    zoom=false
    vent=.0
    if run.resonator.mode>=0:run.resonator.stop()
    rig.petrel.coat(run.app.atlas.carry.tone)
    blade.draw_now(self)
    return_to_blade=false


func quick():
    if wielding():pick(selected)
    elif return_to_blade:toggle_blade()
    else:
        var loadout=run.app.atlas.carry
        pick(old_slot if old_slot in loadout.slots and old_slot!=selected else loadout.roll(self,1) if loadout.slots.find(selected)<loadout.count-1 else loadout.slots[0])


func reload():
    if not wielding():super()


func pick(id):
    if id==6:
        toggle_blade()
        return
    if id<0 or id>=6:return
    var was=selected
    var was_blade=wielding()
    if was_blade:
        rig.petrel.retire()
        rig.select(id)
        rig.crossfade=1.
        shot_lock=.136
    if was!=id:old_slot=was
    if was_blade or was!=id:return_to_blade=was_blade
    super(id)
    if selected!=was:
        reserve_clock[was]=.0
        shot_lock=maxf(.186,shot_lock*.77)


func process_input(dt,cmd):
    hook_cooldown=maxf(.0,hook_cooldown-dt)
    landing_cd=maxf(.0,landing_cd-dt)
    safe_clock=maxf(.0,safe_clock-dt)
    afterglow=maxf(.0,afterglow-dt)
    wrist_time=maxf(.0,wrist_time-dt)
    if cmd.get("blade",false):
        toggle_blade()
    elif cmd.get("quick",false):
        quick()
    elif cmd.slot!=-1:
        pick(cmd.slot)
    cmd.slot=-1
    if wielding():
        cam_blade_input(cmd)
    elif cmd.get("inspect",false) and vent<=.0:rig.inspect()
    var wanted=cmd.get("grapple",false)
    if cord.is_empty():
        select_hook()
        if wanted:
            if hook_cooldown<=.0 and not hook_target.is_empty():
                connect_cord(hook_target)
            elif hook_cooldown<=.0:
                run.hint("瞄准金色锚环或机体    ·    潮索范围  40 m",1.8)
    elif wanted and rope_time>.17:release_cord(false)
    if not cord.is_empty():
        cmd.aim=false
        cmd.parry=false
    if rig.inspect_t>0. and (cmd.shoot or cmd.tap or cmd.reload):rig.inspect_t=.0
    if cmd.dash and selected==3 and dash_count>0 and dash<=.0:
        ammo[3]=mini(banks[3],ammo[3]+16)
        if ammo[3]>0:vent=.0
    for i in ammo.size():
        if i==selected or ammo[i]>=banks[i]:continue
        reserve_clock[i]+=dt
        if reserve_clock[i]>refill[i]*(1.15 if brisk else 2.7):ammo[i]=banks[i]
    if cord.is_empty():phase_shift=maxf(.0,phase_shift-dt*2.6)
    super(dt,cmd)
    if not cord.is_empty():draw_cord()


func cam_blade_input(cmd):
    var press=cmd.aim
    if press and not was_aim:cmd.alternate=true
    was_aim=press
    rig.petrel.request(cmd)
    run.app.bindings.ads=false


func blade_camera():
    if rig.petrel.on:
        var edge=rig.petrel
        var kick0=(.61 if edge.mode in [1,3] else -.61)*edge.shock*config.motion
        camera.rotation.z+=kick0*.027
        camera.rotation.x+=edge.shock*.011*config.motion
        camera.fov+=minf(3.3,edge.shock*1.64)*config.motion
        rig.visible=true


func select_hook():
    var p=camera.global_position
    var aim_dir=-camera.global_basis.z
    var best=.0
    hook_target={}
    for h in run.site.anchors:
        var v=h.p-p
        var dist=v.length()
        if dist<2.81 or dist>40.1:continue
        var dot=aim_dir.dot(v/dist)
        var rank=dot-.0008*dist+.085
        if dot<.867 or rank<best or not run.trace(p,h.p).is_empty():continue
        best=rank
        hook_target={"p":h.p,"landing":h.landing,"type":0,"dist":dist}
    for d in run.foes:
        if not is_instance_valid(d) or d.gone or not d.active:continue
        var v=d.position-p
        var dist=v.length()
        if dist<3.7 or dist>32.:continue
        var dot=aim_dir.dot(v/dist)
        var rank=dot-.0017*dist
        if dot<.975 or rank<best or not run.trace(p,d.position).is_empty():continue
        best=rank
        hook_target={"p":d.position,"actor":d,"type":1,"dist":dist}
    if hook_target.is_empty() and pull_bonus:
        var hit=run.trace(p,p+aim_dir*25.)
        if hit and p.distance_to(hit.position)>4.1:
            hook_target={"p":hit.position,"landing":hit.position+hit.normal*.92,"type":2,"dist":p.distance_to(hit.position)}


func connect_cord(target):
    if not cord.is_empty():return
    cord=target.duplicate()
    var q=target.p
    var dest=q-UP*1.3
    if target.type==1:
        var d=target.actor
        dest-=((q-position)*FLAT).normalized()*(d.rad+1.28)
        dest.y=maxf(q.y-.51,position.y+.09)
    elif target.landing!=Vector3.INF:
        dest=target.landing+UP*.29
    cord.dest=dest
    cord.from=position
    cord.duration=clampf(position.distance_to(dest)/32.,.37,1.76)
    var ledge=maxf(position.y,dest.y)
    var high=clampf(q.y-ledge-.29,1.44,8.4)
    if target.type==1:high=1.27
    cord.high=high
    rope_time=.0
    slide=.0
    dash=.0
    grace=maxf(.22,grace)
    landing_cd=.21
    rig.grappling=1.
    rig.inspect_t=.0
    rig.parry_phase=.0
    run.sfx("tether",-.9,1.04)
    run.fx.ring(q,1.44,"cyan",.33,(q-camera.global_position).normalized())
    run.app.pad.rumble(.23,.43,.12)


func release_cord(success):
    if cord.is_empty():return
    var end_pos=position+UP*.98
    hook_cooldown=1.35 if cord.type==1 else .655
    if success:
        catches+=1
        run.fx.ring(end_pos,1.73,"cyan",.318)
        run.sfx("unhook",.25,.93)
        if cord.type==1:
            var d=cord.actor
            if is_instance_valid(d) and not d.gone and d.position.distance_to(end_pos)<5.48+d.rad:
                d.stagger=maxf(d.stagger,.81)
                var dmg=111.*power
                d.hit(dmg,false,-basis.z)
                run.popup(d.position,dmg,false,d.id)
                run.fx.burst(d.position,.83,"lime")
                chain_hits+=1
                energy(11.)
                grace=.43
                if not d.boss:d.knock=-basis.z*22.
        else:
            dash_count=2
            dash_cd=.0
        if brisk:afterglow=2.
    double_jump=true
    rig.grappling=.0
    landing_cd=.23
    velocity=velocity.limit_length(10.1)
    if success:
        velocity*=.29
        velocity.y=1.2
    cord={}
    hook_target={}


func draw_cord():
    var p=rig.hook_origin()
    var fly=clampf(rope_time*9.,.0,1.)
    var end=p.lerp(cord.p,fly)
    var q=p
    var loose=.158+.948*(1.-fly)
    for i in 14:
        var t=(i+1.)/14.
        var a=p.lerp(end,t)
        a.y-=sin(PI*t)*loose*1.63
        a+=camera.global_basis.x*sin(rope_time*26.-t*8.)*loose*sin(PI*t)*.44
        var width=lerpf(.009,.044,t)
        run.fx.segment(q,a,width,"cyan" if i%3 else "ice")
        if i%3==0:run.fx.stamp("s","whitehot",a,Vector3.ONE*width*1.74)
        q=a
    run.fx.glint(end,.91,"ice")


func move(dt,cmd):
    if cord.is_empty():
        super(dt,cmd)
        return
    rotation.y=yaw
    rope_time+=dt
    var jump_out=cmd.jump or cmd.dash
    if jump_out and rope_time>.17:
        release_cord(false)
        velocity.y=7.73
        run.sfx("jump2",.0)
        return
    if cord.type==1:
        var actor=cord.actor
        if is_instance_valid(actor) and not actor.gone:cord.p=actor.position
    var t=clampf((rope_time-.086)/cord.duration,.0,1.)
    var eased=t*t*(3.-2.*t)
    var desired=cord.from.lerp(cord.dest,eased)+UP*sin(t*PI)*cord.high
    velocity=((desired-position)/maxf(.0001,dt)).limit_length(64.)
    if t>.0:move_and_slide()
    phase_shift=sin(t*PI)
    sway=phase_shift*.52
    moving=phase_shift
    if t>=1.:
        var close=position.distance_to(cord.dest)<3.8
        release_cord(close)
        if not close:run.hint("潮索受阻    /    换个角度",1.48)


func aim_camera(dt):
    super(dt)
    camera.fov=minf(109.,camera.fov+phase_shift*11.*config.motion)
    if selected==2:
        rig.visible=rig.aim<.68
    blade_camera()
