extends RefCounted

# Camera positions, focal lengths and marks are authored in each chapter's
# actual geometry. Simulation time starts after the last shot or a skip.
const Voices=preload("res://shore/audio/preview.gd")
const Hero=preload("res://shore/crew/xiaoman.gd")
const UP=Vector3.UP
const X=Vector3.RIGHT
const F=Vector3.FORWARD
const SCHEDULE=[
    [[1.27,"o01"],[6.17,"o02"],[9.31,"o03"],[12.26,"o04"],[17.67,"o05"]],
    [[1.2,"o06"],[4.63,"o07"]],
    [[.893,"o08"],[5.43,"o09"]],
    [[.94,"o10"],[5.23,"o11"]],
    [[1.09,"o12"],[5.29,"o13"]],
    [[1.21,"o14"],[5.03,"o15"],[7.83,"o16"]]
]
const LENGTH=[23.1,10.63,11.14,10.36,10.04,13.2]
const SHOTS=[[.0,4.83,8.921,12.193,16.971,20.411],[.0,3.77,7.96],[.0,3.79,8.31],[.0,3.68,7.58],[.0,4.12,7.19],[.0,4.641,8.16]]
var w
var age=.0
var slot=0
var cut=-1
var footage=.0
var duration=.0
var actor
var floor0=Vector3.ZERO
var lens
var prior
var view
var lines=[]
var at=0
var light
var eye
var helper
var stamp=.0
var outro=.0
var shield=.0
var star
var star_end
var star_start
var old_mark


func start(session):
    w=session
    slot=w.current_zone
    # Hold the closing shot through the final audible syllable, also for edits
    # that run across a cut. Skipping still hands control back immediately.
    var end_at=.0
    for cue in SCHEDULE[slot]:
        var key=cue[1]
        end_at=maxf(end_at,cue[0])+Voices.SECONDS[key]+Voices.BEATS[key]+.056
    duration=maxf(LENGTH[slot],end_at+.685)
    eye=w.pilot.camera
    prior=eye.attributes
    lens=CameraAttributesPractical.new()
    eye.attributes=lens
    view=eye.transform
    old_mark=eye.fov
    lines=w.radio_queue.duplicate()
    w.radio_queue.clear()
    w.transmission=.0
    floor0=w.pilot.position-UP*[.64,.337,.3,.33,.38,.281][slot]
    actor=Hero.new()
    w.add_child(actor)
    actor.build(w.kit,w.site.foundry(),false,w.skin_list)
    actor.position=floor0
    light=OmniLight3D.new()
    actor.add_child(light)
    light.position=Vector3(-1.31,2.789,-2.133)
    light.omni_range=4.43
    light.light_color=Color("ffe4bc")
    light.light_energy=1.741
    light.light_volumetric_fog_energy=.0
    helper=w.follower
    helper.visible=false
    if slot==4:falling_star()
    w.pilot.rig.visible=false
    w.pilot.velocity=Vector3.ZERO
    w.app.edges.clear()
    if w.app.testing:print("FIRST LIGHT ",slot," running time=",duration," floor=",floor0)


func falling_star():
    star=Node3D.new()
    w.add_child(star)
    star_start=floor0+Vector3(111.7,89.34,-94.)
    star_end=floor0+Vector3(-67.12,6.17,-132.)
    var local=(star_start-star_end).normalized()
    for i in 14:
        var part=MeshInstance3D.new()
        star.add_child(part)
        part.mesh=w.kit.shapes.s
        part.material_override=w.kit.palette["whitehot" if i<5 else "cyan"]
        part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        part.position=local*i*2.61
        part.basis=Basis.looking_at(local,UP)*Basis.from_scale(Vector3(.746,.626,3.7)*(1.-float(i)/17.))


func end():
    w.app.sound.stop_voice()
    w.transmission=.0
    w.radio_queue.assign(lines)
    if actor:
        actor.visible=false
        actor.queue_free()
    if star:
        star.visible=false
        star.queue_free()
    helper.rest()
    eye.attributes=prior
    eye.transform=view
    eye.fov=old_mark
    w.pilot.rig.visible=true
    w.pilot.rig.crossfade=.81
    w.pilot.aim_camera(.008)
    w.pilot.grace=1.45
    w.app.page_time=.0
    w.app.edges.clear()
    w.app.block_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
    if age>duration*.69:w.chapter_timer=1.3
    w.app.bindings.ads=false
    if w.app.testing:print("CURTAIN ",slot," at=",snappedf(age,.01)," restored=",lines)
    w.overture=null


func tick(dt,cmd):
    age+=dt
    if (age>1.12 and cmd.use) or age>=duration:
        end()
        return
    w.site.tick(dt)
    w.weather.tick(dt,false)
    if at<SCHEDULE[slot].size() and age>=SCHEDULE[slot][at][0]:
        w.say(SCHEDULE[slot][at][1])
        at+=1
    w.radio_tick(dt)
    if cut<0:
        var ground=w.trace(w.pilot.position+UP*.74,w.pilot.position-UP*2.84)
        if ground and ground.normal.y>.49:floor0.y=ground.position.y+.012
    var seq=SHOTS[slot]
    while cut+1<seq.size() and age>=seq[cut+1]:
        cut+=1
        if w.app.testing:print("CAMERA CUT ",slot,".",cut," at=",age)
    var finish=seq[cut+1] if cut+1<seq.size() else duration
    footage=age-seq[cut]
    var phase=footage/(finish-seq[cut])
    var q=clampf(phase,.0,1.)
    q=lerpf(q,smoothstep(.0,1.,q),.38)
    var shot
    actor.visible=false
    helper.visible=false
    if slot==0:shot=beacon(q,dt)
    else:shot=arrive(q,dt)
    var pose0=Transform3D(Basis.IDENTITY,shot[0]).looking_at(shot[1])
    eye.global_transform=pose0
    eye.fov=shot[2]
    var detail=shot[3]
    lens.dof_blur_far_enabled=detail>.0
    lens.dof_blur_near_enabled=detail>.0
    if detail>.0:
        var focal=shot[0].distance_to(shot[1])
        lens.dof_blur_far_distance=focal+.23
        lens.dof_blur_near_distance=maxf(.21,focal-.31)
        lens.dof_blur_far_transition=maxf(2.,focal*1.74)
        lens.dof_blur_near_transition=maxf(.41,focal*.62)
        lens.dof_blur_amount=detail
    if helper.visible:
        helper.age=age
        helper.animate(dt,actor.position+UP*1.54-helper.position)
    if star:
        var glow=smoothstep(.91,1.29,age)*(1.-smoothstep(2.83,3.141,age))
        star.position=star_start.lerp(star_end,clampf((age-.93)/2.41,.0,1.))
        star.scale=Vector3.ONE*maxf(.0001,glow)
        star.visible=glow>.016
    shield=1.-smoothstep(.0,1.03,age)
    shield=maxf(shield,smoothstep(duration-.968,duration-.09,age))
    stamp=smoothstep(.51,1.31,age)*(1.-smoothstep(seq[1]-.77,seq[1]-.136,age))
    if slot==0:stamp=smoothstep(12.47,13.1,age)*(1.-smoothstep(15.5,16.61,age))
    outro=(smoothstep(1.14,1.37,age) if age<duration-1.67 else 1.-smoothstep(duration-1.67,duration-.79,age))


func actor_at(origin,turn,mode,dt,drive=.0,head=.0):
    actor.visible=true
    actor.position=origin
    actor.rotation.y=turn
    actor.pose(mode,dt,age*6.817,head,drive)
    if slot>0:
        helper.visible=true
        helper.position=origin+actor.basis*Vector3(.639+.071*sin(age*1.71),1.48+sin(age*2.8)*.102,-.391+.052*cos(age*.79))


func beacon(u,dt):
    var p=floor0
    match cut:
        0:
            var from=Vector3(-42.,6.11,7.).lerp(Vector3(-30.,4.11,-4.4),u)
            var to=Vector3(-17.,3.11,-30.).lerp(Vector3(-8.,8.471,-79.),u)
            return [from,to,53.41-u*5.,.0]
        1:
            var point=p+Vector3(-5.33,.0,-9.17)
            var ground=w.trace(point+UP*2.37,point-UP*5.1)
            if ground:point=ground.position
            actor_at(point,-.71,Hero.IDLE,dt,.0,-.2+u*.19)
            actor.bones.helm.rotation.y=-.51+u*.37
            var head=point+UP*(1.04+.47*u)
            return [point+Vector3(1.41-u*.58,1.24+u*.31,-2.74+1.51*u),head,36.14-u*2.7,.119]
        2:
            var from=Vector3(-11.66,2.1,-5.71).lerp(Vector3(-7.86,1.861,-10.1),u)
            return [from,Vector3(-21.11,1.84,-31.61),43.+u*2.,.017]
        3:
            var from=Vector3(-56.,77.,3.).lerp(Vector3(-46.,63.21,-17.61),u)
            return [from,Vector3(-8.,7.41,-82.77),58.63-u*4.1,.0]
        4:
            var point=p+Vector3(.0,.0,(1.-u)*3.61)
            var hit=w.trace(point+UP,point-UP*2.)
            if hit:point.y=hit.position.y
            actor_at(point,.0,Hero.IDLE,dt,.551*(1.-smoothstep(.57,.93,u)),.086)
            var from=point+Vector3(-1.437+u*.71,1.34+.61*u,3.94-.7*u)
            return [from,point+Vector3(.743,1.49,-2.03),49.-u*3.71,.015]
        _:
            actor_at(p,.0,Hero.WATCH,dt)
            actor.bones.helm.rotation.y=.23-u*.12
            return [p+Vector3(-.66-u*.21,1.527,-1.31+u*.16),p+Vector3(.0,1.526,.0),32.+u*3.,.154]


func arrive(q,dt):
    var p=floor0
    if cut==0:
        match slot:
            1:return [Vector3(-26.84-q*3.1,6.41+q*2.66,-82.31-q*9.1),Vector3(-33.6,13.46,-108.),65.6,.0]
            2:return [Vector3(41.-q*9.71,26.-q*8.61,-13.-q*11.),Vector3(.0,4.17,-56.-q*4.1),46.6,.0]
            3:return [Vector3(-1.37+q*2.741,5.91+q*1.17,-69.81-6.37*q),Vector3(.0,20.+q*8.4,-116.),71.11,.0]
            4:return [p+Vector3(-.37+q*1.61,2.14+1.17*q,-1.),p+Vector3(-4.-q*23.,33.-9.*q,-78.),66.,.0]
            5:return [Vector3(-8.+q*8.,9.61+q*4.1,12.-q*15.),Vector3(.0,20.+q*4.,-72.),67.,.0]
    if cut==1:
        var turn0=[.0,.421,.714,-.411,.631,-.311][slot]
        var h=[Hero.IDLE,Hero.IDLE,Hero.IDLE,Hero.KNEEL,Hero.WATCH,Hero.WAVE][slot]
        actor_at(p,turn0,h,dt,.0,.087+q*.134)
        actor.bones.helm.rotation.y=-.37+.41*q
        actor.bones.helm.rotation.x+=-.15+.36*q
        light.light_color=Color(["fff3cb","ff6e6e","ffbd85","caffad","83f1ff","ff7036"][slot])
        light.light_energy=2.79
        if slot==2:
            helper.position-=X*.14
            return [p+Vector3(-.71+q*.36,1.49+q*.19,-1.95-.19*q),p+Vector3(-.157,1.41,-.31),44.-q*2.,.093]
        if slot==3:
            helper.position+=Vector3(-.011,-.51,-.06)
            actor.bones.helm.rotation.x=-.392+.29*q
            return [p+Vector3(-1.1-.44*q,.317+.39*q,-2.677+.41*q),p+Vector3(.251,.826,-.33),33.73+q*6.7,.11]
        if slot==4:
            helper.visible=false
            return [p+Vector3(-1.36+q*.57,.88+q*.464,-1.13-q*.174),p+Vector3(.0,1.44+q*.13,.0),35.61-q*4.61,.117]
        if slot==5:
            helper.visible=false
            return [p+Vector3(1.83-q*1.214,1.91-.16*q,-1.431-q*.78),p+Vector3(.316,1.51,.0),33.4,.157]
        var offset0=actor.basis*Vector3(-1.46+q*.97,1.594+q*.054,-2.331+q*.731)
        return [p+offset0,p+Vector3(.0,1.442+.11*q,-.126),38.41-q*3.11,.126]
    actor_at(p,.0,Hero.IDLE,dt,.0,.16)
    var from=p+Vector3(-.64+q*.51,1.78+.19*q,2.4-1.37*q)
    var to=w.site.rest_points[0][1]
    if slot==2:
        actor.visible=false
        helper.visible=false
        return [Vector3(.0,3.11+q*.23,11.4-q*7.91),Vector3(-.61,3.46,-12.),63.,.0]
    if slot in [1,3,5]:to+=UP*6.34
    if slot==4:
        actor.visible=false
        helper.visible=false
        return [w.site.sample(-13.36-q*3.61,-22.81-q*5.71)+UP*2.27,Vector3(-31.,13.51,-46.),57.,.0]
    if slot==5:
        from=p+Vector3(-1.2-3.78*q,1.14+4.16*q,3.14+q*3.37)
        to+=UP*4.7
    return [from,to,62.+q*4.61,.0]
