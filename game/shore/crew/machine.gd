extends Node3D
# Behaviour and movement share one time base. Wind-ups run in tide time,
# while the player, tether and feedback remain on the real input clock.
const Form=preload("res://shore/crew/bestiary.gd")
const Shield=preload("res://shaders/barrier.gdshader")
const HULL=[144.,116.,311.,247.,183.,608.,2700.,4130.,6210.,67.,413.,223.,5330.,376.,461.,138.]
const POINTS=[115,130,220,245,195,320,1600,2600,4100,65,372,280,4450,321,334,151]
const SPEED=[5.85,6.8,3.92,3.47,4.16,2.96,3.47,6.45,3.82,9.05,7.18,9.61,4.81,9.47,3.88,8.881]
const PERIOD=[2.11,2.43,2.68,3.32,3.27,3.65,2.56,2.25,2.14,2.47,3.42,3.12,2.36,2.741,3.65,2.07]
const PRIME=[.68,.74,.91,1.34,1.31,1.31,1.44,1.32,1.39,.75,1.43,.943,1.61,1.041,1.511,.624]
const RANGE=[5.41,17.,13.,14.,20.,11.,13.,21.,18.,7.,14.,12.,22.,13.,17.,8.67]
const ALT=[0.,4.7,0.,5.18,4.62,0.,0.,6.33,6.52,2.61,7.16,4.63,8.,5.87,4.91,3.4]
const X=Vector3.RIGHT
const UP=Vector3.UP
const FLAT=Vector3(1.,.0,1.)
var run
var type=0
var id=0
var title=""
var reward=0
var boss=false
var ground=false
var bound=false
var shielded=false
var hp=.0
var cap=.0
var rad=1.
var core_size=.5
var active=false
var gone=false
var velocity=Vector3.ZERO
var knock=Vector3.ZERO
var stagger=.0
var lunge=.0
var slam=Vector3.ZERO
var kick=.0
var wind=.0
var lock=Vector3.ZERO
var face_dir=Vector3.FORWARD
var origin=Vector3.ZERO
var destination=Vector3.ZERO
var form
var veil
var age=.0
var wake=.0
var flash=.0
var cooldown=.0
var phase=0
var sequence=0
var pattern=0
var next_burst=.0
var bursts=0
var aim_cd=.0
var turn_cd=.0
var check_cd=.0
var search=.0
var sway=.0
var watch=.0
var lane=1
var seen=false
var can_step=true
var last_nav=Vector3.ZERO
var last_safe=Vector3.ZERO
var home=Vector3.ZERO
var reinforce=0.
var visible_hp=.0
var buff=.0
var healing=.0
var channel
var group_cd=.0
var tethered=false
var pulse_rate=.0
var stagger_guard=.0
var ai_rate=1.
var shadow=.0
var drawn_wind=.0
var armored=false
var exposed=.0
var later=false
var detached=false
var floor_y=.0

func setup(session,seq,role,p,strength=1.):
    run=session
    id=seq
    type=role
    title=Form.TITLE[type]
    reward=POINTS[type]
    boss=type in [6,7,8,12]
    ground=Form.GROUND[type]
    rad=Form.HIT[type]
    core_size=Form.CORE[type]
    cap=HULL[type]*strength*[.82,1.,1.15][run.difficulty]
    hp=cap
    origin=p
    home=p
    position=p
    last_safe=p
    destination=p
    floor_y=p.y-Form.BODY[type]
    make_form()
    wake=1.36 if boss else .57
    form.scale=Vector3.ONE*.001
    cooldown=(1.46 if boss else .61)+fmod(id*.54,1.59)
    lane=1 if id%2 else -1
    ai_rate=[.86,1.,1.114][run.difficulty]
    if boss:
        veil=MeshInstance3D.new()
        veil.mesh=run.kit.shapes.s
        veil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var barrier=ShaderMaterial.new()
        barrier.shader=Shield
        barrier.set_shader_parameter("hue",Color("49e5ff"))
        veil.material_override=barrier
        add_child(veil)
        veil.scale=Vector3.ONE*rad*2.83
        veil.visible=false
    oriented(run.pilot.position+UP,.0)
    run.fx.ring(position,rad*1.83,"rose",wake)
    run.fx.shine(position,"tail",1.32,rad*4.85)


func make_form():
    form=Form.new()
    add_child(form)
    form.init(run.kit,run.site.foundry(),type,id)


func eye_pos():
    return form.eye_pos()


func oriented(target,dt):
    var d=(target-position).normalized()
    if d.length_squared()<.001:return
    if ground:d=(d*FLAT).normalized()
    var v=clampf(d.y,-.68,.68)
    if absf(d.x)+absf(d.z)<.001:return
    var a=atan2(-d.x,-d.z)
    var f=1. if dt<=.0 else 1.-exp(-(4.73 if boss else 8.82)*dt)
    rotation.y=lerp_angle(rotation.y,a,f)
    rotation.x=lerpf(rotation.x,asin(v),f*.94)
    face_dir=-basis.z


func hit(damage,crit,away):
    if gone or not active:return false
    if shielded:
        deflect()
        return false
    var value=float(damage)
    if type==5 and not crit and exposed<=.0:value*=.55
    if buff>.0 and not crit:value*=.78
    if crit and type==5:exposed=1.12
    hp=maxf(.0,hp-value)
    flash=.097
    visible_hp=2.81
    if not boss:
        knock+=away*minf(7.,value*.041)/maxf(.81,rad)
        if crit and value>35. and stagger_guard<=.0:
            stagger=maxf(stagger,.135)
            stagger_guard=.61
    else:
        var checkpoint=[.63,.287,.0][phase]
        if phase<2 and hp<=cap*checkpoint:
            hp=cap*checkpoint
            phase+=1
            wind=.0
            cooldown=1.38
            bursts=0
            lunge=.0
            shielded=true
            veil.visible=true
            run.escalate(phase)
            return false
    if hp<=.0:
        gone=true
        run.kill(self,crit)
        return true
    return false


func deflect():
    if flash>.03:return
    flash=.063
    run.fx.ring(eye_pos(),rad*.56,"cyan",.39,face_dir)
    run.last_blocked=.39


func unlock():
    shielded=false
    if veil:veil.visible=false
    cooldown=maxf(cooldown,1.41)
    run.fx.burst(eye_pos(),rad*.62,"lime")


func floor_test(at,height):
    return run.ground_map.sample(run,at,1.06-height,height+1.74)


func track(dt,target,dist):
    aim_cd-=dt
    turn_cd-=dt
    check_cd-=dt
    if aim_cd<=0.:
        seen=run.trace(eye_pos(),target).is_empty()
        aim_cd=.071+.011*(id%5)
        if seen:search=.0
    if not seen:search+=dt
    if turn_cd<=0.:
        turn_cd=.389+.063*(id%6)
        destination=target
        if not seen:
            destination=run.ground_map.pursue(run,position,target,rad*.61)
            if not ground:destination.y+=1.99
        if search>6.84 or dist>73.:
            # Fly back along a visible recall trail when separated by a closing door.
            var f=-run.pilot.basis.z
            var alt=target+(f.rotated(UP,lane*(.51+.23*sin(age))))*12.61
            var q=run.ground_map.resolve(run,alt,ground,Form.BODY[type])
            if not ground:q.y+=ALT[type]*.51
            if not boss and q.is_finite() and not run.site.lost(q) and run.trace(target,q).is_empty():
                run.fx.ring(position,rad*1.43,"ember",.36)
                position=q
                last_safe=q
                velocity=Vector3.ZERO
                knock=Vector3.ZERO
                cooldown=maxf(cooldown,1.61)
                wake=.46
                active=false
                search=.0
                return
    if seen:destination=target
    if type in [7,8,12]:
        destination=origin+Vector3(sin(age*.625)*6.86,cos(age*.77)*1.79,sin(age*.473)*2.95)
        if type==8:
            var spread=8.6+float(phase)*1.81
            destination=origin+Vector3(sin(age*.677)*spread,cos(age*.852)*2.41,cos(age*.381)*6.41)
        if type==12:
            destination=origin+Vector3(7.77*sin(age*.531),1.843*cos(age*1.14),7.42*sin(age*.339))
        if dist>40.:destination=target+(position-target).normalized()*21.+UP*3.1
    var direct=destination-position
    var desired=(direct*FLAT).normalized()
    var strafe=.0
    if seen and type not in [7,8,12]:
        var range_f=RANGE[type]
        var closing=clampf((dist-range_f)*.42,-.72,1.)
        if type in [0,9]:closing=clampf((dist-2.6)*1.71,-.12,1.)
        strafe=(.74 if not ground else .56)*sin(.77*age+id*1.58)
        if type==0 or type==9:strafe*=.41
        var side=desired.cross(UP)
        desired=(desired*closing+side*strafe).limit_length()
    elif type in [7,8,12]:desired=direct.limit_length(1.)
    if wind>.0:desired*=.19
    if shielded:desired*=.41
    var separation=Vector3.ZERO
    for foe in run.foes:
        if foe==self or not is_instance_valid(foe) or foe.gone:continue
        var away=position-foe.position
        var space=rad+foe.rad+.81
        var n=away.length()
        if n<space:separation+=away.normalized()*(1.-n/space)
    desired=(desired+separation*1.41).limit_length()
    if dist<1.23+rad:desired+=(position-target).normalized()*.93
    if ground:desired*=FLAT
    var motion=desired*SPEED[type]*ai_rate
    if not ground:
        if type in [7,8,12]:motion.y=clampf(direct.y*1.7,-3.61,3.61)
        else:
            var lift=sin(age*1.7+id*5.12)*.76
            var float_y=target.y-1.1+ALT[type]+lift
            if run.session_type=="dive":
                float_y=clampf(target.y+sin(age*1.16+id*3.84)*3.37+cos(id*2.61)*1.36,-29.3,51.)
            if not seen and search>.7:float_y=destination.y
            if dist<RANGE[type]+1.69 and seen and type==1:float_y-=1.04
            if type==9:float_y-=.3
            motion.y=clampf((float_y-position.y)*2.36,-4.61,4.61)
    velocity=velocity.lerp(motion if stagger<=.0 else Vector3.ZERO,1.-exp(-5.61*dt))
    var step_delta=(velocity+knock)*dt
    if lunge>.0:
        lunge=maxf(.0,lunge-dt)
        step_delta=slam*dt
    if ground:step_delta.y=.0
    move_body(dt,step_delta)
    if lunge>.0 and position.distance_to(target)<rad+1.26:
        collide(target)
    if position.distance_squared_to(last_nav)<.071 and not seen:watch+=dt
    else:
        watch=.0
        last_nav=position
    if watch>1.13:
        lane=-lane
        velocity+=basis.x*2.9*lane
        watch=.0


func move_body(dt,step_delta):
    if step_delta.length_squared()<.000000015:return
    var v=step_delta.normalized()
    var size=clampf(rad*.55,.386,1.68)
    var next=position+step_delta
    var hit=run.trace(position,next+v*size)
    if hit:
        var n=hit.normal
        step_delta=step_delta.slide(n)
        next=position+step_delta
        velocity=velocity.slide(n)
        if lunge>.0:
            run.fx.spark(hit.position,n,9,"ember")
            lunge=.0
            stagger=.54
    if ground:
        var feet=floor_test(next,Form.BODY[type])
        if not feet.is_finite() or run.site.lost(feet) or absf(feet.y-floor_y)>.96:
            velocity=-velocity*.42
            return
        floor_y=feet.y
        next.y=lerpf(position.y,feet.y+Form.BODY[type],1.-exp(-19.4*dt))
    else:
        if next.y<run.site.fall_limit+1.62:next.y=run.site.fall_limit+1.62
        if run.trace(next,next-UP*size):
            next.y+=dt*4.8
            velocity.y=maxf(velocity.y,.42)
    if run.trace(position,next).is_empty():
        position=next
        if seen:last_safe=position


func collide(target):
    if run.reflect_timer>.0:
        stagger=1.02
        run.fx.burst(position,.84,"lime")
        hit(131.*run.pilot.power,false,(position-target).normalized())
    else:
        run.pilot.harm(22. if type==0 else 26.,position)
    knock=(position-target).normalized()*15.41
    lunge=.0


func step(dt):
    if gone:return
    age+=dt
    var p=run.pilot
    var target=p.position+UP*(1.167-.49*p.crouch)
    var dist=target.distance_to(position)
    if wake>.0:
        var span=1.36 if boss else .57
        wake-=dt
        var show=1.-clampf(wake/span,.0,1.)
        form.scale=Vector3.ONE*maxf(.01,smoothstep(.0,.89,show))
        form.position.y=(1.-show)*(2.63 if boss else 1.21)
        if ground:form.position.y*=-.48
        run.fx.stamp("o","tail",position+UP*(rad*(1.-show*2.)),Vector3(2.4,.14,2.4)*rad)
        if wake<=.0:
            active=true
            form.scale=Vector3.ONE
            form.position=Vector3.ZERO
            run.fx.ring(position,rad*1.63,"ember",.317,face_dir)
        oriented(target,dt)
        return
    flash=maxf(.0,flash-dt)
    visible_hp=maxf(.0,visible_hp-dt)
    exposed=maxf(.0,exposed-dt)
    kick=maxf(.0,kick-dt*4.3)
    stagger=maxf(.0,stagger-dt)
    buff=maxf(.0,buff-dt)
    stagger_guard=maxf(.0,stagger_guard-dt)
    knock=knock.lerp(Vector3.ZERO,1.-exp(-7.5*dt))
    if lunge<=.0:oriented(target,dt)
    track(dt,target,dist)
    if gone or not active:return
    if stagger<=.0:attack(dt,target,dist)
    var power=clampf(1.-wind/PRIME[type],.0,1.) if wind>.0 else .0
    drawn_wind=power
    form.animate(dt,velocity,power,flash*7.46,kick,run,phase)


func attack(dt,target,dist):
    cooldown-=dt*ai_rate*(1.+.12*phase)
    next_burst-=dt
    if type in [3,14]:aid(dt)
    if bursts>0 and next_burst<=.0:
        bursts-=1
        next_burst=.156
        var from=eye_pos()
        var dir=(target-from+run.pilot.velocity*.11).normalized()
        if run.trace(from,target).is_empty():run.launch(from,dir,17.+phase,11.+phase,"tail",.178)
        kick=1.
    if wind>.0:
        wind-=dt
        var heat=clampf(1.-wind/PRIME[type],.0,1.)
        if heat<.71:
            var carry=run.pilot.velocity.limit_length(8.1)*(.107 if ground else .14)
            if type in [0,4,9]:carry*=.22
            lock=lock.lerp(target+carry,1.-exp(-10.3*dt))
        if type==4 or pattern==4:
            var a=eye_pos()
            run.fx.segment(a,run.end_of_line(a,lock),.021+.043*heat,"rose")
        if type in [0,9,10] or pattern==3:
            var target_pos=run.trace(lock,lock-UP*8.).get("position",lock-UP)
            run.fx.stamp("o","tail",target_pos+UP*.083,Vector3(2.4,.71,2.4)*(1.45-heat*.59))
        if wind<=.0:
            wind=.0
            execute()
            cooldown=PERIOD[type]*(.91+fposmod(age,1.)*.23)
            sequence+=1
        return
    if cooldown>.0 or shielded or not seen or lunge>.0:return
    if dist>46.1:return
    if type in [0,9] and dist>9.42:return
    if type in [0,9] and absf(target.y-position.y)>2.63 and dist<6.:return
    if boss:
        pattern=[0,3,1,4,2,1][(sequence+phase)%6]
        if type==8:pattern=[5,4,6,0,3,1,2][(sequence+phase)%7]
        if type==12:pattern=[7,0,8,3,1,7,6,4][(sequence+phase)%8]
    wind=PRIME[type]
    lock=target
    run.fx.ring(eye_pos(),.63*rad,"ember",.35,face_dir)
    run.at_sound("prime",position,-3.72 if not boss else 1.64)


func aid(dt):
    pulse_rate-=dt
    if pulse_rate<=.0:
        pulse_rate=.42
        channel=null
        var best=1.15
        for d in run.foes:
            if d==self or d.gone or d.boss or d.type in [3,14] or not d.active:continue
            if position.distance_to(d.position)>15.:continue
            if d.hp/d.cap<best and run.trace(d.position,position).is_empty():
                best=d.hp/d.cap
                channel=d
    if is_instance_valid(channel) and not channel.gone:
        channel.hp=minf(channel.cap,channel.hp+dt*(16. if type==3 else 8.))
        channel.buff=.55
        if type==14 and not channel.bound:
            run.fx.stamp("o","cyan",channel.position,Vector3(2.2,.731,2.2))
        run.fx.segment(position,channel.position,.045,"violet")
        run.fx.stamp("o","violet",channel.position+UP*sin(age*3.),Vector3(2.47,.61,2.47))


func fan(count,spread,speed,damage,hue="ember"):
    var origin_p=eye_pos()
    var dir=(lock-origin_p).normalized()
    for j in count:
        var angle=(float(j)-(count-1)*.5)*spread
        run.launch(origin_p,dir.rotated(UP,angle),speed,damage,hue,.166 if type<5 else .261)


func execute():
    var q=eye_pos()
    var dir=(lock-q).normalized()
    kick=1.
    run.fx.shine(q,"ember",2.5,rad*2.9)
    if boss:
        match pattern:
            0:fan(5+phase*2,.123,14.+phase,15.)
            1:
                bursts=4+phase
                next_burst=.041
            2:run.breath(position,phase)
            3:run.barrage(lock,phase)
            4:run.lance(q,lock,35.)
            5:
                for i in range(2):
                    var palm=q+basis.x*(3.74 if i==1 else -3.74)-UP*.864
                    for j in 4+phase:
                        var s0=(lock-palm).normalized().rotated(UP,(j-1.5)*.111)
                        run.launch(palm,s0,13.27+j*.61,12.,"tail" if i else "violet",.243)
                    run.fx.ring(palm,2.61,"ember",.49,face_dir)
            7:
                for j in 8:
                    var a=TAU*(j+.5)/8.
                    var radial=basis.x*sin(a)+basis.y*cos(a)
                    var pupil=q+radial*4.47
                    var end=lock+radial*(1.43 if j%2 else .231)
                    run.launch(pupil,(end-pupil).normalized(),12.4+phase+j*.57,11.6,"ember" if j%2 else "rose",.254)
                    run.fx.ring(pupil,1.41,"gold",.426,face_dir)
            8:
                for k in [-1.,.0,1.]:
                    var p=lock+basis.x*k*5.
                    run.barrage(p,0)
                fan(5,.173,12.,12.,"violet")
            6:
                run.barrage(lock,phase)
                run.breath(position,phase)
        return
    match type:
        0,9:
            slam=(lock-position).normalized()*21.
            if ground:slam.y=.0
            lunge=clampf(position.distance_to(lock)/21.+.06,.09,.493)
            run.at_sound("dash",position,-.3)
        13:
            fan(5,.142,16.,11.1,"cyan")
            velocity+=basis.x*16.71*lane
            lane=-lane
            if sequence%2==1:
                bursts=2
                next_burst=.26
        14:
            run.barrage(lock,0)
            fan(3,.19,13.12,10.3,"lime")
        15:
            fan(2,.092,18.41,11.4,"ember")
            velocity+=basis.x*lane*7.61
            lane=-lane
        1:fan(3,.137,15.,12.)
        2:
            fan(1,.0,17.,16.)
            bursts=2
            next_burst=.217
        3:fan(5,.19,11.,9.,"rose")
        4:run.lance(q,lock,27.)
        11:
            fan(3,.172,17.,14.,"ember")
            bursts=2
            next_burst=.17
            velocity+=basis.x*13.61*lane
            lane=-lane
        10:
            run.barrage(lock,0)
            fan(3,.22,13.6,14.,"ice")
            velocity+=basis.x*11.*lane
            lane=-lane
        5:
            if sequence%2==1:run.breath(position,0)
            else:fan(5,.152,14.,18.)
