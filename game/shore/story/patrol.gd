extends "res://shore/story/voyage.gd"

const Bureau=preload("res://shore/story/charters.gd")
const REGIONS=[
    [0,11,9,15,2,1,15,4,10,5],
    [1,0,13,3,14,13,2,4,13,5],
    [0,9,11,4,15,2,1,14,13,5],
    [9,0,2,13,4,14,15,10,11,5]
]
var ticket={}
var rank_id=0
var assignment=0
var anomaly=0
var upgrades=[]
var rng=RandomNumberGenerator.new()
var tokens=[]
var captured=0
var lighting=.0
var capture_id=-1
var claiming=[.0,.0,.0]
var secured=0
var goal=10
var leg_id=1
var escorting=false
var delivery_distance=.0
var travelled=.0
var dispatch_time=.0
var danger_at=.0
var stages=0
var convoy=Vector3.ZERO
var last_spawn=-1
var quota=0
var group_delay=.0
var finishing=false
var solved=false
var incident=.0
var taken=.0
var chip_cd=.0
var arcing=false
var starter=[]
var rewarded=false
var surge_records=0
var task_done=.0
var streak_bonus=0
var warn_pulse=.0
var trigger_cd=.0


func map_path():
    return Bureau.MAPS[current_zone]


func prepare_campaign(owner_app,materials,sector):
    session_type="patrol"
    super(owner_app,materials,sector)
    music_id=[10,9,1,11][sector]
    place_id=[10,9,1,11][sector]


func store_progress():
    save_banner=.0


func begin(data={},_arena=false):
    starter=data.duplicate(true)
    var records=app.atlas.office
    ticket=records.itinerary()
    rank_id=ticket.stop
    assignment=ticket.roles[rank_id]
    anomaly=ticket.effects[rank_id]
    upgrades=ticket.chips.duplicate()
    rng.seed=ticket.seed*9973+current_zone*67+rank_id*71
    site.trial_objective_map()
    tokens.clear()
    captured=0
    capture_id=-1
    claiming=[.0,.0,.0]
    secured=0
    leg_id=1
    convoy=site.trail[0]
    escorting=false
    travelling_length()
    travelled=.0
    dispatch_time=.0
    danger_at=6.73
    stages=0
    last_spawn=-1
    finishing=false
    solved=false
    incident=.0
    taken=.0
    chip_cd=.0
    arcing=false
    rewarded=false
    task_done=.0
    trigger_cd=.0
    warn_pulse=.0
    surge_records=0
    super(data,false)
    chapter_timer=.0
    companion_on=true
    pilot.health_cap+=40. if 12 in upgrades else .0
    pilot.health=pilot.health_cap
    pilot.charge=100. if 12 in upgrades else (75. if rank_id else 54.)
    if 0 in upgrades:
        pilot.shield_cap+=42.
        pilot.shield=pilot.shield_cap
        pilot.regen*=1.2
    if 1 in upgrades:pilot.dash_rate*=1.38
    if 4 in upgrades:pilot.power*=1.22
    if 7 in upgrades:
        pilot.vent_rate*=1.55
        pilot.brisk=true
    if 15 in upgrades:
        pilot.speed_tune=1.24
        pilot.dash_rate*=1.4
    if current_zone==1:pilot.speed_tune*=1.085
    if assignment==0:
        for pad in site.pads:pad[0].visible=true
    if assignment==1:
        site.echo_gate.visible=true
        site.echo_gate.position=convoy
    ground_map.bake(self,Vector3.ZERO)
    station_name=Bureau.SITES[current_zone]
    race_pulse=.19
    commands(Bureau.SPEECH[assignment])
    if app.testing:print("SIGNED type=",assignment," anomaly=",anomaly," talent=",upgrades," nav=",ground_map.serial)


func travelling_length():
    delivery_distance=.0
    for i in range(1,site.trail.size()):
        delivery_distance+=site.trail[i].distance_to(site.trail[i-1])


func step_material():
    return ["leaves","rain","rain","rail"][current_zone]


func retry():
    if not dead:app.atlas.office.lost()
    begin(starter.duplicate(true))


func die():
    if dead:return
    app.atlas.office.lost()
    super()


func tick(dt,cmd):
    if dead or busy:return
    trigger_cd=maxf(.0,trigger_cd-dt)
    warn_pulse=maxf(.0,warn_pulse-dt)
    var parried=cmd.get("parry",false) and parry_cd<=.0
    var ready=follower.ready_in
    var before=pilot.dash_count
    super(dt,cmd)
    if dead or app.state!="play" or chapter_ended:return
    if parried:
        if 6 in upgrades:
            reflect_timer+=.26
            for d in foes:
                if not d.gone and d.position.distance_to(pilot.position)<11.73:
                    d.knock+=(d.position-pilot.position).normalized()*17.4
                    d.stagger=maxf(d.stagger,.71)
            fx.ring(pilot.position+UP*1.29,10.88,"gold",.414)
        if 14 in upgrades:
            parry_cd*=.5
            pilot.ammo[pilot.selected]=pilot.banks[pilot.selected]
    if 1 in upgrades and pilot.dash_count<before:
        pilot.shield=minf(pilot.shield_cap,pilot.shield+9.)
    if 3 in upgrades and follower.ready_in>ready+.14:
        follower.ready_in*=.5
        pilot.shield=minf(pilot.shield_cap,pilot.shield+25.)


func hurt(source,amount,broken):
    super(source,amount,broken)
    if 11 in upgrades:pilot.energy(amount*.5)


func surge_start():
    super()
    if 8 in upgrades:
        pilot.surge+=2.
        pilot.ammo=pilot.banks.duplicate()


func launch(p,dir,speed,damage,hue,r):
    super(p,dir,speed*1.186 if anomaly==2 else speed,damage,hue,r)


func zap(d,p,amount,crit,forward,color,id):
    if 9 in upgrades and p.distance_to(pilot.position)>4. and crit:amount*=1.35
    var fresh=not d.boss and d.hp>=d.cap and not d.shielded
    var touched=super(d,p,amount,crit,forward,color,id)
    if not touched:return false
    if 13 in upgrades and fresh and not d.gone:
        d.stagger=maxf(d.stagger,1.41)
        d.buff=.0
        fx.ring(p,2.061,"ice",.39)
    if 2 in upgrades and crit and trigger_cd<=.0:
        trigger_cd=.22
        var secondary=null
        var nearest=13.
        for other in foes:
            if other==d or other.gone or other.shielded or not other.active:continue
            var length=other.position.distance_to(p)
            if length<nearest and trace(p,other.position).is_empty():
                secondary=other
                nearest=length
        if secondary:
            fx.arc(p,secondary.position,"cyan",.081)
            secondary.hit(47.,false,(secondary.position-p).normalized())
    return true


func spawn(role,p,strength=1.):
    if anomaly==3:strength*=1.25
    if difficulty==0:strength*=.861
    var machine=super(role,p,strength)
    if anomaly==2:machine.ai_rate*=1.24
    if anomaly==3:machine.ai_rate*=.87
    if 10 in upgrades:machine.reward=roundi(machine.reward*1.2)
    return machine


func kill(d,critical):
    var center=d.position
    var drop=assignment==2 and not solved and secured<goal and not d.boss
    super(d,critical)
    if drop:deposit(center)
    if 5 in upgrades:
        pilot.shield=minf(pilot.shield_cap,pilot.shield+7.)
        pilot.health=minf(pilot.health_cap,pilot.health+4.)
    if anomaly==1 and not finishing and not boss_down:
        var ground=trace(center+UP,center-UP*25.)
        if ground:storms.append([ground.position+UP*.135,1.49,1.49])


func deposit(center):
    var stage=site.cache_nodes
    var slot=-1
    for j in stage.size():
        if not stage[j][0].visible:
            slot=j
            break
    if slot<0:return
    var v=center
    if not v.is_finite():v=Vector3.ZERO
    var horz=(v*FLAT).limit_length(17.47)
    var spot=trace(horz+UP*3.99,horz-UP*3.41)
    var q=spot.get("position",horz)+UP*.796
    if not spot or q.y>2.061:
        var fallback=(horz+pilot.position*FLAT).limit_length(5.31)
        q=fallback+UP*.812
    var item=stage[slot][0]
    item.position=q
    item.visible=true
    tokens.append([item,0.])


func update_tokens(dt):
    for j in range(tokens.size()-1,-1,-1):
        var item=tokens[j]
        item[1]+=dt
        var node=item[0]
        var to=pilot.position+UP*1.113-node.position
        var dist=to.length()
        if dist<(7.2 if 10 in upgrades else 3.6) or item[1]>24.:
            node.position+=to.normalized()*minf(dist,dt*15.3)
        if dist<1.56:
            node.visible=false
            tokens.remove_at(j)
            if secured<goal:
                secured+=1
                score+=194
                pilot.energy(7.)
                pilot.shield=minf(pilot.shield_cap,pilot.shield+6.)
                sfx("align",-4.13,.711+.059*secured)
                if collected_mark():say("p12" if secured==5 else "p13")
                if app.testing:print("CRYSTAL ",secured," t=",snappedf(seconds,.01))


func collected_mark():
    return secured in [5,10]


func add_group(count0,major=false):
    stages+=1
    wave_index=stages
    var r=REGIONS[current_zone]
    var count1=count0+(1 if difficulty==2 else 0)
    var offset=rng.randi_range(0,site.spawning.size()-1)
    for j in count1:
        var id=r[rng.randi_range(0,r.size()-1)]
        if j==0:id=[15,13,14,15][current_zone]
        if id==5 and not major:id=2 if stages%2 else 0
        var p=site.spawning[(offset+j*3)%site.spawning.size()]
        if p.distance_to(pilot.position)<6.:p=-p
        if not Form.GROUND[id]:p+=UP*rng.randf_range(3.41,6.13)
        var power=.864+rank_id*.071+(.066 if major else .0)
        events.append([.53+j*.416,id,p,power])
    group_delay=6.791
    hint("机群接近     /     第 %d 批"%stages,1.53)
    sfx("warning",-5.36,.89)
    if app.testing:print("WATCH ",stages," size=",count1," time=",snappedf(seconds,.01))


func lead_step(dt):
    if leg_id>=site.trail.size():return
    var goal0=site.trail[leg_id]
    var d=pilot.position.distance_to(convoy)
    escorting=d<4.84
    if escorting:
        var move=convoy.move_toward(goal0,dt*2.814)
        travelled+=convoy.distance_to(move)
        convoy=move
        if convoy.distance_to(goal0)<.071:
            sfx("align",-4.,1.07)
            leg_id+=1
            score+=411
            pilot.shield=minf(pilot.shield_cap,pilot.shield+13.)
            if leg_id==3:say("p14")
            if leg_id==site.trail.size():say("p15")
            if app.testing:print("ESCORTED ",leg_id-1," t=",snappedf(seconds,.01))
    site.echo_gate.position=convoy
    if goal0.distance_squared_to(convoy)>.02:
        site.drifter.rotation.y=lerp_angle(site.drifter.rotation.y,atan2(convoy.x-goal0.x,convoy.z-goal0.z),dt*3.61)


func pad_step(dt):
    capture_id=-1
    for j in range(3):
        var p=site.rendezvous[j]
        if captured&(1<<j):continue
        var distance=p.distance_to(pilot.position)
        var icon=site.pads[j][2]
        icon.visible=distance>2.93
        icon.scale=Vector3.ONE*(.52+.17*claiming[j])*smoothstep(2.61,7.,distance)
        if distance>3.041:continue
        capture_id=j
        claiming[j]=minf(1.,claiming[j]+dt/3.147)
        site.pads[j][1].rotation.x=.0
        if claiming[j]>=1.:
            captured|=1<<j
            site.pads[j][0].visible=false
            pilot.energy(26.)
            pilot.shield=pilot.shield_cap
            fx.ring(p+UP,5.31,"lime",.737)
            score+=636
            sfx("online",.0,1.316)
            capture_id=-1
            var num=int(bool(captured&1))+int(bool(captured&2))+int(bool(captured&4))
            say(["p09","p10","p11"][num-1])
            if app.testing:print("SYNC ",j," mask=",captured," time=",snappedf(seconds,.01))
        break


func final_round():
    finishing=true
    task_done=.0
    for n in tokens:n[0].visible=false
    tokens.clear()
    site.echo_gate.visible=false
    for n in site.pads:n[0].visible=false
    say(["p16","p17","p18","p19"][current_zone])
    if assignment==3:
        task.phase_1=["p20"]
        task.phase_2=["p21"]
        var health=.936
        var guard_a=[[15,-9.,7.,4.71],[14,11.,-4.,5.31],[0,11.,12.],[1,-14.,-7.,4.17]]
        var guard_b=[[13,-14.,1.,5.31],[4,12.,-11.,5.41],[14,-5.,-13.,4.13],[5,8.,10.],[15,4.,-15.,3.21]]
        if difficulty==0:
            guard_a.resize(3)
            guard_b.resize(4)
        task.guards=[guard_a,guard_b]
        events.append([1.33,12,Vector3(.0,9.129,-6.67),health])
        hint("日晷启动    /    曳日",3.04)
    else:
        var strength=.954+rank_id*.091
        if current_zone==0:
            task.guards=[[[11,-13.,-6.,4.21],[15,11.,-6.,4.861]],[[0,9.,3.31],[11,-12.,-4.,6.7],[1,5.,-8.,4.7]]]
            events.append([1.31,6,Vector3(.0,3.21,-11.),.671*strength])
        elif current_zone==1:
            task.guards=[[[13,-13.,-5.,4.814],[14,12.,.0,4.44]],[[3,7.,12.,4.63],[13,-12.,-1.31,5.41],[1,-6.,-8.,4.1]]]
            events.append([1.073,7,Vector3(.0,6.674,-5.13),.54*strength])
        else:
            task.guards=[[[4,13.,7.,5.21],[14,-11.,2.,4.26]],[[11,-11.,-12.,6.12],[13,13.,4.,5.61],[15,-6.,11.,4.19]]]
            events.append([1.21,8,Vector3(.0,7.261,-4.71),.447*strength])
        hint("守关机体苏醒    /    "+["镇海","游龙","录潮人"][current_zone],2.14)
    race_pulse=.97
    pilot.health=pilot.health_cap
    pilot.shield=pilot.shield_cap
    pilot.energy(54.)
    sfx("wave",-3.36,.784)


func special_action(dt,_cmd):
    incident+=dt
    group_delay=maxf(.0,group_delay-dt)
    var remaining=foes.size()+events.size()
    if not finishing:
        match assignment:
            0:
                pad_step(dt)
                solved=captured==7
            1:
                lead_step(dt)
                solved=leg_id>=site.trail.size()
            2:
                update_tokens(dt)
                solved=secured>=goal
            3:solved=stages>=3
        var minimum=3 if assignment!=0 else 2
        var initial_delay=1.447
        var new_group=remaining<=0 or (remaining<=1 and group_delay<=.0)
        if stages<minimum and new_group and elapsed_task>initial_delay and group_delay<4.8:
            add_group(4 if stages==0 else 5,stages>0)
        elif not solved and remaining==0 and group_delay<=.0 and stages>=minimum and elapsed_task>initial_delay:
            if assignment!=2 or tokens.size()+secured<goal:
                add_group(3,false)
        if solved and remaining==0 and stages>=minimum and events.is_empty():final_round()
    else:
        if boss_down and remaining==0:
            task_done+=dt
            if task_done>.81 and not rewarded:
                rewarded=true
                if rank_id==3:commands(["p23","p24"])
                else:say("p22")
                finish()
            return
    if incident>=danger_at and not boss_down:
        danger_at+=9.31 if anomaly!=5 else 7.43
        if anomaly==0:barrage(pilot.position,0)
        if anomaly==5:
            var origin=site.spawning[(int(seconds*1.71)+rank_id)%site.spawning.size()]
            breath(origin,0)
            warn_pulse=1.64


func update_objective():
    if not site:return
    milestones.clear()
    next_signal=Vector3.INF
    if finishing:
        if boss_down:
            objective="信标已回收"
            subgoal="正在返回白鹭号"
        elif locks>0:
            objective="解除屏障    /    %d"%locks
            subgoal="沿青色连线找到护卫"
            for d in foes:
                if d.bound and not d.gone:milestones.append([d.position+UP*1.34,"护卫"])
        else:
            objective="击破"+["镇海","游龙","录潮人","曳日"][current_zone]
            subgoal="机体蓄能时，核心更容易命中"
        return
    if solved:
        objective="击退剩余机群"
        subgoal="还剩 %d 台"%[foes.size()+events.size()]
        for d in foes:
            if not d.gone and (not d.seen or d.position.distance_to(pilot.position)>23.):milestones.append([d.position+UP,"守卫"])
        return
    match assignment:
        0:
            var count0=0
            for j in range(3):
                var q=site.rendezvous[j]
                if captured&(1<<j):
                    count0+=1
                    continue
                if not next_signal.is_finite() or q.distance_to(pilot.position)<next_signal.distance_to(pilot.position):next_signal=q
                milestones.append([q+UP*1.5,"信标"])
            objective="标定信标    %d / 3"%count0
            subgoal="站在光环内完成标定"
            if capture_id>=0:subgoal="正在校准    %d%%"%roundi(claiming[capture_id]*100.)
        1:
            next_signal=convoy
            var percent=100.*travelled/maxf(.01,delivery_distance)
            objective="护送领航灯    %02d%%"%mini(100,roundi(percent))
            subgoal="留在青色光圈内" if escorting else "靠近领航灯，它正在等你"
            milestones.append([convoy+UP*2.416,"领航灯"])
        2:
            objective="回收潮晶    %02d / %d"%[secured,goal]
            subgoal="靠近机体解体后留下的青色结晶"
            var closest=INF
            for item in tokens:
                var p=item[0].position
                var d=pilot.position.distance_to(p)
                if d<closest:
                    closest=d
                    next_signal=p
            if closest<INF:milestones.append([next_signal+UP*.844,"潮晶"])
        3:
            objective="清除日冕守卫    %d / 3"%stages
            subgoal="击破镇守日晷的机群"
            if foes.size()<3:
                for d in foes:milestones.append([d.position+UP,"守卫"])


func departure(dt,skip=false):
    chapter_complete+=dt
    site.tick(dt)
    pilot.rig.visible=false
    var a=smoothstep(.0,exit_time,chapter_complete)
    pilot.camera.position.y=1.64+a*2.39
    veil=smoothstep(exit_time-1.29,exit_time-.17,chapter_complete)
    if chapter_complete>=exit_time or (chapter_complete>.78 and skip):
        app.sound.stop_voice()
        app.atlas.office.arrive(self)
