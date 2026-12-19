extends RefCounted

# Six field programmes share a charge reservoir. Effects keep the position of
# their source, so switching equipment never moves a deployed field.
const Gear=preload("res://shore/crew/equipment.gd")
const Dome=preload("res://shore/shaders/resonance.gdshader")
const UP=Vector3.UP
const FLAT=Vector3(1.,.0,1.)
const CAPTION=["巡光阵","余震","星图","洄游","鲸落之庭","小月食"]
const DESC=[
    "放出四枚光棱，自动追踪视野前方的机体。",
    "从脚下释放三道震波，击退近处机体并消解光弹。",
    "标记目标。接下来的三发星针会校正方向，穿过一线机体。",
    "双鲤环绕身体。冲刺获得加速，擦身而过时造成伤害。",
    "在脚下撑开声场。阻挡光弹，持续修复场内的体力和护盾。",
    "引发双星潮汐，将附近机体拉向中心，再引爆引力场。"
]
const LAST=[4.81,2.16,7.8,6.4,6.07,3.29]
const COOL=[17.,13.6,14.,12.6,18.4,17.6]
const TONE=["cyan","ember","violet","rose","lime","violet"]
const CHANT=["v01","v02","v03","v04","v05","v06"]
var run
var mode=-1
var left=.0
var age=.0
var cooldown=.0
var refill_time=1.
var born=false
var anchor=Vector3.ZERO
var center=Vector3.ZERO
var phased=Vector3.ZERO
var on=0
var pulses=0
var interval=.0
var star_count=0
var voices=.0
var pointers={}
var dome
var surface
var duo=[]
var prior=[]
var charge_points=0
var release_timer=.0
var sound_cd=.0
var blocks=0
var marked=0
var hit_count=0
var hand=0
var last_ability=-1
var primed=true
var practice=0
var intro_hint=false


func init(world):
    run=world
    if DisplayServer.get_name()=="headless":return
    surface=ShaderMaterial.new()
    surface.shader=Dome
    dome=MeshInstance3D.new()
    run.add_child(dome)
    var ball=SphereMesh.new()
    ball.radius=1.
    ball.height=2.
    ball.radial_segments=56
    ball.rings=32
    dome.mesh=ball
    dome.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    dome.material_override=surface
    dome.visible=false
    for j in 2:
        var koi=preload("res://shore/world/koi.gd").new()
        run.add_child(koi)
        koi.place(run.kit,.431,"e12134" if j==0 else "15d9c3","f0c177" if j==0 else "2eeeff",j*2.63,2.3)
        koi.visible=false
        duo.append(koi)


func stop():
    if dome:dome.visible=false
    for fish in duo:fish.visible=false
    if mode>=0 and run and run.pilot:
        run.pilot.rig.resonating=-1
        if mode==3:run.pilot.stream_boost=.0
    mode=-1
    left=.0
    pointers.clear()
    prior.clear()
    star_count=0


func reset():
    stop()
    cooldown=.0
    born=false
    refill_time=1.
    on=0
    release_timer=.0
    voices=.0
    primed=true
    hit_count=0
    blocks=0
    last_ability=-1


func fraction():
    if mode>=0:return clampf(left/LAST[mode],.0,1.)
    return clampf(1.-cooldown/refill_time,.0,1.)


func add(sec):
    if mode<0:cooldown=maxf(.0,cooldown-sec)


func activate():
    if mode>=0 or cooldown>.0:
        if sound_cd<=.0:
            run.sfx("click",-7.,.783)
            run.hint("共鸣进行中" if mode>=0 else "共鸣充能    /    %.1f 秒"%cooldown,.98)
            sound_cd=.77
        return
    var p=run.pilot
    if not p.cord.is_empty():return
    mode=p.selected
    var id=mode
    age=.0
    left=LAST[id]
    refill_time=COOL[id]
    cooldown=refill_time
    last_ability=id
    release_timer=1.83
    on+=1
    hit_count=0
    blocks=0
    primed=false
    anchor=p.position
    var foot=run.trace(anchor+UP*.24,anchor-UP*11.)
    if foot:anchor=foot.position
    center=anchor+UP*.17
    phased=Vector3.ZERO
    pointers.clear()
    interval=.0
    pulses=0
    star_count=0
    hand=0
    p.rig.resonating=id
    p.rig.res_time=0.
    p.rig.inspect_t=.0
    p.shot_lock=maxf(.173,p.shot_lock)
    run.sfx("bloom_%d"%id,-1.04)
    run.app.pad.rumble(.63,.44,.198)
    if run.transmission<=.0 and run.radio_queue.is_empty() and voices<=.0:
        run.say(CHANT[id])
        voices=21.71
    if mode==5:
        var eye=p.camera.global_position
        var forward=-p.camera.global_basis.z
        var q=run.cast(eye,forward,29.3,1.43)
        var dest=q[1] if q[0].is_empty() else q[0][0][0].position
        if dest.distance_to(eye)>24.:dest=eye+forward*17.61
        if dest.distance_to(eye)<2.71:dest=eye+forward*3.17
        center=dest-forward*.531
        var base=run.trace(center+UP*1.51,center-UP*12.)
        if base:center.y=clampf(center.y,base.position.y+1.71,base.position.y+4.31)
        phased=p.rig.muzzle()
    if mode==3:
        p.dash_count=2
        p.stream_boost=1.
        p.ammo[3]=Gear.CAP[3]
        p.vent=.0
        if duo.size()==2:
            duo[0].visible=true
            duo[1].visible=true
        prior=[p.position+UP,p.position+UP]
    if mode==2:
        p.vent=.0
        p.ammo[2]=maxi(3,p.ammo[2])
        star_count=3
        for d in run.foes:
            if not d.gone:
                d.exposed=left
                d.visible_hp=left
    if mode==4:
        run.fx.ring(center,6.74,"lime",.89)
        p.shield=minf(p.shield_cap,p.shield+23.)
    if mode==1:
        p.grace=maxf(p.grace,.76)
        run.fx.ring(center,4.83,"gold",.289)
    if mode in [1,4,5] and dome:
        surface.set_shader_parameter("hue",Color(Gear.TONE[mode]))
        surface.set_shader_parameter("direction",-1. if mode==5 else 1.)
        dome.visible=true
    if run.app.testing:print("RESONANCE ",mode," uses=",on," center=",center," t=",snappedf(run.seconds,.01))


func tick(dt,cmd):
    sound_cd=maxf(.0,sound_cd-dt)
    voices=maxf(.0,voices-dt)
    release_timer=maxf(.0,release_timer-dt)
    if mode<0:
        cooldown=maxf(.0,cooldown-dt)
        if not primed and cooldown<=.0:
            primed=true
            run.sfx("ready",-5.83,1.42)
    if cmd.get("resonate",false) and not run.pilot.wielding() and not cmd.get("blade",false):activate()
    if mode<0:return
    left=maxf(.0,left-dt)
    age+=dt
    interval-=dt
    var p=run.pilot
    var eye=p.camera.global_position
    var facing=p.camera.global_basis
    var amplitude=smoothstep(.0,.25,age)*smoothstep(.0,.456,left)
    if dome and dome.visible:surface.set_shader_parameter("phase",age)
    match mode:
        0:prisms(p,eye,facing,amplitude)
        1:reverb(eye,amplitude)
        2:finder()
        3:swim(p,dt,amplitude)
        4:choir(p,dt,amplitude)
        5:gravity(p,dt,amplitude)
    if left<=.0:
        run.fx.ring(center,.83,TONE[mode],.266)
        if run.app.testing:print("HARMONIC END ",mode," hits=",hit_count," thwarts=",blocks," shots=",pulses)
        stop()


func cloak(p,r,strength):
    if not dome:return
    dome.position=p
    dome.scale=Vector3.ONE*maxf(.002,r)
    surface.set_shader_parameter("amount",strength)


func damage(d,amount,pos,c,critical=false):
    if not is_instance_valid(d) or d.gone or not d.active or d.shielded:return
    var v=(d.position-pos).normalized()
    var q=d.eye_pos() if critical else d.position
    var value=amount*run.pilot.power
    if d.boss:value*=.697
    var gone=d.hit(value,critical,v)
    run.popup(q,value,critical,d.id)
    run.fx.spark(q,-v,5,c,.92)
    run.hit_flash=.163
    run.hit_kill=gone or run.hit_kill
    run.hit_crit=critical
    hit_count+=1


func target(eye,axis,range0,cone,prefer_core=true):
    var pick=null
    var best=-INF
    for d in run.foes:
        if d.gone or d.shielded or not d.active:continue
        var v=d.eye_pos()-eye
        var length=v.length()
        var dot=v.normalized().dot(axis)
        if dot<cone or length>range0:continue
        var score=dot-(.0061 if not prefer_core else .00031)*length
        if d.wind>.0:score+=.024
        if score<=best or not run.trace(eye,d.eye_pos()).is_empty():continue
        pick=d
        best=score
    return pick


func prism_loc(j,eye,facing,a):
    var k=j%2
    var side=(-1. if j<2 else 1.)
    var x=.631+.151*k+.061*sin(age*3.64+j)
    var y=.123+k*.197+.059*cos(age*4.87+j)
    return eye-facing.z*.916+facing.x*x*a*side+facing.y*y


func prisms(p,eye,facing,a):
    var fx=run.fx
    for j in 4:
        var pt=prism_loc(j,eye,facing,a)
        var b=facing*Basis(Vector3.BACK,age*3.1+j*1.64)
        var scale0=.031*a
        if p.rig.aim>.37:scale0*=.58
        scale0=maxf(scale0,.0002)
        fx.stamp("r","quartz",pt,Vector3(1.32,2.37,1.76)*scale0,b)
        fx.stamp("filament","cyan",pt,Vector3.ONE*scale0*3.174,b*Basis(Vector3.RIGHT,PI*.5))
    if interval>.0 or age<.24:return
    interval=.314
    var aim=target(eye,-facing.z,36.,.28,false)
    if aim:
        var q=aim.eye_pos()
        var loc=prism_loc(hand,eye,facing,a)
        fx.ray(loc,q,.027,"cyan",.12)
        fx.ring(q,.626,"ice",.281,(eye-q).normalized())
        damage(aim,42.,loc,"ice")
        run.sfx("pulse",-9.8,1.63+.07*hand)
        hand=(hand+1)%4
        pulses+=1


func neutralize(here,r):
    var n=0
    for j in range(run.bolts.size()-1,-1,-1):
        var b=run.bolts[j]
        if b[0].distance_to(here)<=r:
            run.fx.ring(b[0],.64,"cyan",.176)
            run.fx.spark(b[0],UP,5,"cyan")
            run.bolts.remove_at(j)
            n+=1
    blocks+=n
    if n>0:
        run.pilot.energy(minf(6.,1.84*n))
        if sound_cd<=.0:
            sound_cd=.138
            run.sfx("shard",-6.,1.32)


func reverb(_eye,a):
    var radius=12.71
    var pulse=fposmod(age,.671)/.671
    cloak(center,radius*(1.-pow(1.-pulse,2.)),.48*(1.-pulse))
    neutralize(center,7.1*a)
    if interval>.0 or pulses>=3:return
    interval=.674
    pulses+=1
    run.sfx("unhook",-3.11,.83+.11*pulses)
    run.fx.ring(center,radius,"ember",.586)
    run.fx.ring(center+UP*.466,radius-.73,"gold",.623)
    for j in range(28):
        var v=Vector3.RIGHT.rotated(UP,j*TAU/28.)
        run.fx.spark(center+v*2.847,v,1,"ember",2.1)
    for d in run.foes.duplicate():
        if not is_instance_valid(d) or d.gone or d.position.distance_to(center)>radius+d.rad:continue
        var v=(d.position-center).normalized()
        if not run.trace(center+UP,d.position).is_empty():continue
        if not d.boss:
            d.stagger=maxf(d.stagger,.59)
            d.knock+=v*17.2
        damage(d,94.,center,"ember")


func finder():
    if star_count==0:left=minf(.1,left)
    if interval>.0:return
    interval=.42
    for d in run.foes:
        if not d.gone and d.active:
            d.exposed=maxf(d.exposed,.64)
            d.visible_hp=maxf(d.visible_hp,.64)


func starshot(eye,v):
    if mode!=2 or star_count<=0:return v
    star_count-=1
    pulses+=1
    var d=target(eye,v,120.,.939)
    if d==null:return v
    hit_count+=1
    var q=d.eye_pos()
    var dir=(q-eye).normalized()
    run.fx.ring(q,.881,"violet",.331,dir)
    run.fx.ray(eye+dir*.71,q,.096,"violet",.3)
    return dir


func swim(p,dt,a):
    p.stream_boost=1.
    p.afterglow=.51
    p.dash_cd-=dt*1.113
    if p.dash>.0:
        p.grace=maxf(p.grace,.287)
        p.ammo[3]=mini(Gear.CAP[3],p.ammo[3]+1)
    var fx=run.fx
    var valid_tick=interval<=.0
    if valid_tick:
        interval=.34
        pulses+=1
    for j in 2:
        var phase=age*3.671+PI*j
        var q=p.position+UP*(1.02+.23*sin(phase*2.))+Vector3(cos(phase),.0,sin(phase))*4.01
        var c="rose" if j==0 else "cyan"
        if j<duo.size():
            var n=duo[j]
            n.position=q
            n.rotation=Vector3(.116*cos(phase),-phase,.189*sin(phase))
            n.scale=Vector3.ONE*maxf(.001,.327*a)
        if q.distance_to(prior[j])<1.44:fx.ray(q,prior[j],.071,c,.33)
        prior[j]=q
    if not valid_tick:return
    for d in run.foes.duplicate():
        if d.gone or d.shielded or not d.active:continue
        var distance=p.position.distance_to(d.position)
        if distance>5.43+d.rad:continue
        var near=prior[0] if prior[0].distance_to(d.position)<prior[1].distance_to(d.position) else prior[1]
        fx.ray(near,d.position,.047,"rose",.116)
        damage(d,91. if p.dash>.0 else 46.,p.position,"rose")


func choir(p,dt,a):
    var r=7.126
    cloak(center,r*smoothstep(.0,.737,age),a*.817)
    neutralize(center,r)
    if p.position.distance_to(center)<r:
        p.shield=minf(p.shield_cap,p.shield+dt*22.)
        p.health=minf(p.health_cap,p.health+dt*7.)
        p.recovery=minf(.43,p.recovery)
    if interval>.0:return
    interval=.71
    pulses+=1
    run.fx.ring(center,r,"lime",1.12)
    for d in run.foes:
        if d.gone or d.boss or d.shielded:continue
        if d.position.distance_to(center)<r:
            d.stagger=.36
            run.fx.arc(center,d.position,"lime",.043)
            damage(d,28.,center,"cyan")


func gravity(p,dt,a):
    var t=smoothstep(.0,.43,age)
    var c=phased.lerp(center,t)
    var r=12.71
    var fx=run.fx
    var radius=.057+1.839*a
    cloak(c,radius*1.57,a*.71)
    fx.stamp("s","eclipse",c,Vector3.ONE*radius)
    for j in 3:
        var b=Basis.from_euler(Vector3(.83*j+age*1.2,age*1.61,.11*j))
        fx.stamp("filament","violet",c,Vector3.ONE*(2.87+j*.41)*radius,b)
        var v=b.x.rotated(b.y,age*4.)
        var moon=c+v*radius*1.83
        fx.stamp("s","eclipse",moon,Vector3.ONE*radius*.31)
        fx.stamp("o","ice",moon,Vector3.ONE*radius*.468,b*Basis(Vector3.RIGHT,PI*.34))
    if t<1.:return
    if left<.334 and pulses==0:
        pulses=1
        run.sfx("core",-.81,.743)
        fx.ring(center,r,"violet",.71)
        fx.burst(center,2.326,"violet",true)
        for d in run.foes.duplicate():
            if d.gone or d.shielded or not d.active:continue
            if d.position.distance_to(center)<r+d.rad:damage(d,357.,center,"violet")
        return
    if pulses==1:return
    var shock=interval<=.0
    if shock:interval=.476
    for d in run.foes:
        if d.gone or d.shielded or not d.active:continue
        var pull=center-d.position
        if pull.length()>r+d.rad:continue
        if not d.boss:
            d.knock+=pull.limit_length(1.74)*dt*58.
            d.stagger=.161
        if shock:
            fx.ray(d.position,center,.048,"violet",.2)
            damage(d,15.,center,"violet")
