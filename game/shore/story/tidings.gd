extends "res://shore/story/voyage.gd"

const Jelly=preload("res://shore/crew/lucent.gd")
const ORDER=[1,0,2,1,2]
var post=0
var visited=0
var order=-1
var station=-1
var transit=0
var has_cleared=false
var quiet=.0
var waiting=.0
var screen_fade=.0
var curtains=[]
var rhythm_cd=.0
var recent_bell=-1
var tuned=0
var faults=0
var split=.0
var run_score=0
var home_point=Vector3.ZERO
var stamp_id=-1
var stamp_time=.0
var sweep_time=.0
var signal_flare=.0
var whale_path=0
var control_hint=.0
var banner_text=""
var swimming=.0
var ring_sfx=0
var exit_timer=.0
var use_cd=.0
var suit
var previous_view
var beacon_cd=.0
var new_age=.0
var wake_phrase=false
var pending_mail=-1


func map_path():
    return "whalefall"


func prepare_campaign(root,mat,index):
    session_type="dive"
    super(root,mat,index)
    music_id=9
    place_id=9


func begin(data={},_arena=false):
    station=-1
    order=-1
    has_cleared=false
    visited=0
    post=int(data.get("post",0))&7
    if data.get("camp",0)>=2:post=7
    transit=0
    tuned=0
    sweep_time=.0
    stamp_time=.0
    stamp_id=-1
    use_cd=.26
    quiet=.0
    new_age=.0
    wake_phrase=false
    faults=0
    curtains.clear()
    super(data,false)
    companion_on=true
    pilot.health_cap+=11.
    pilot.health=pilot.health_cap
    site.sync_stamps(app.atlas.inbox.album)
    site.light_ring(site.slips,-1)
    site.chime(-1)
    site.family.visible=false
    site.messenger.visible=false
    site.released=camp==4
    site.sync_lamps(post,camp>=1)
    pilot.rig.visible=true
    if app.testing:print("BAY BEGIN ",camp," restored=",post," stamps=",app.atlas.inbox.album)


func make_machine(role):
    if role==8:return Jelly.new()
    return super(role)


func snapshot():
    var stage=super()
    stage.post=post
    stage.dive=true
    return stage


func store_progress():
    app.atlas.inbox.save(self)
    save_banner=2.21
    notify_timer=2.21


func init_action():
    super()
    transit=0
    site.light_ring(site.trail_lamps,0 if task.kind=="swim" else -1)
    site.light_ring(site.sluices,0 if task.kind=="channel" else -1)
    if task.kind=="errands":
        site.sync_lamps(post,true)
        station=-1
        if post!=0:
            radio_queue.clear()
            transmission=.0
    if task.kind=="exit":
        site.released=true
        curtains.clear()
        site.calf.position=site.EXIT_POINT+UP*3.41+Vector3.FORWARD*4.4


func tick(dt,cmd):
    if busy or dead:return
    if not chapter_ended:
        stamp_time=maxf(.0,stamp_time-dt)
        use_cd=maxf(.0,use_cd-dt)
        rhythm_cd=maxf(.0,rhythm_cd-dt)
        sweep_time=maxf(.0,sweep_time-dt)
        quiet=maxf(.0,quiet-dt)
        beacon_cd=maxf(.0,beacon_cd-dt)
        new_age+=dt
        if cmd.get("scout",false) and follower.ready_in<=.0:sweep_time=6.33
        tick_waves(dt)
        if dead:return
    super(dt,cmd)
    if session_live():
        var below=smoothstep(.0,27.,11.-pilot.position.y)
        site.env.fog_light_color=Color("116987").lerp(Color("122053"),below)
        site.env.ambient_light_color=Color("82d2e1").lerp(Color("6855bb"),below)
        site.env.ambient_light_energy=lerpf(.566,.333,below)
        site.env.volumetric_fog_albedo=Color("278797").lerp(Color("472690"),below)
        site.env.volumetric_fog_emission=Color("104256").lerp(Color("160a42"),below)
        site.env.volumetric_fog_emission_energy=lerpf(.423,.19,below)
        site.sun.light_energy=lerpf(3.07,.486,below)
        var turn0=sin(seconds*1.74)*.00141*app.config.motion
        pilot.camera.rotation.z+=turn0
        var ring_active=task.kind in ["swim","channel"] or (task.kind=="errands" and station==1)
        if ring_active and next_signal.is_finite() and pilot.position.distance_to(next_signal)>8.54:
            if beacon_cd<=.0:
                fx.ring(next_signal+UP*1.3,4.61,"lime",.59,(pilot.position-next_signal).normalized())
                beacon_cd=2.36


func tick_waves(dt):
    if not boss_unit:curtains.clear()
    for i in range(curtains.size()-1,-1,-1):
        var node=curtains[i]
        var radius=node[1]
        var p=node[0]
        var v=Vector3(p.x,node[2],p.z)
        var next=radius+dt*(11.12+node[3]*1.27)
        node[1]=next
        for j in [-1.,.0,1.]:
            fx.stamp("filament","rose" if j==.0 else "violet",v+UP*j*.69,Vector3(next*2.,2.61,next*2.))
        var dist=((pilot.position-v)*Vector3(1.,0.,1.)).length()
        if radius<=dist and dist<next and absf(pilot.position.y+1.-v.y)<1.171:
            pilot.harm(17.,p)
        if next>43.:curtains.remove_at(i)


func explore(use):
    found_near=-1
    prompt=""
    var here=pilot.position+UP*1.1
    for i in site.MAIL.size():
        var target=site.MAIL[i]
        if app.atlas.inbox.album&(1<<i):continue
        if here.distance_to(target)>3.11:continue
        if not trace(here,target).is_empty():continue
        found_near=i
        prompt="收集邮票    /    "+app.atlas.inbox.PRINTS[i]
        if use and use_cd<=.0:
            app.atlas.inbox.album|=1<<i
            if pending_mail==i:pending_mail=-1
            site.sync_stamps(app.atlas.inbox.album)
            app.write_profile()
            stamp_time=5.81
            stamp_id=i
            say("d%d"%(34+i))
            score+=630
            pilot.shield=pilot.shield_cap
            pilot.energy(29.)
            sfx("postmark",-2.)
            fx.ring(target,2.286,"cyan",.57)
            use_cd=.31
            if app.testing:print("POSTAGE ",i," count=",app.atlas.inbox.total())
        return true
    return false


func next_ring(group,nodes,dt):
    if transit>=group.size():return true
    if pilot.position.distance_to(group[transit])<4.32:
        sfx("align",-1.6,.714+transit*.112)
        fx.ring(group[transit]+UP*1.1,5.1,"cyan",.31,pilot.camera.global_basis.z)
        transit+=1
        site.light_ring(nodes,transit if transit<group.size() else -1)
        pilot.dash_count=2
        pilot.hook_cooldown=.0
        pilot.energy(3.)
        score+=240
        if app.testing:print("DIVE RING ",task.kind," ",transit)
    return transit==group.size()


func special_action(dt,cmd):
    match task.kind:
        "swim":
            if next_ring(site.TRAVEL,site.trail_lamps,dt):advance_task()
        "channel":
            if next_ring(site.DESCENT,site.sluices,dt):advance_task()
        "errands":service(dt,cmd)


func count_receivers():
    return int(bool(post&1))+int(bool(post&2))+int(bool(post&4))


func approach_mailbox(i,cmd):
    var target=site.LISTENERS[i]
    var dist=pilot.position.distance_to(target)
    if dist<23.1 and not (visited&(1<<i)):
        visited|=1<<i
        say(["d10","d13","d16"][i])
    if dist>4.77:return false
    prompt=["校准听潮街","放出送信鱼","唤醒风铃"][i]
    if cmd.use and use_cd<=.0:
        station=i
        order=i
        transit=0
        waiting=0.
        has_cleared=false
        quiet=.53
        use_cd=.47
        split=seconds
        pilot.shield=pilot.shield_cap
        pilot.health=pilot.health_cap
        pilot.charge=maxf(66.,pilot.charge)
        sfx("online",-.7)
        if app.testing:print("BAY START ",i," xyz=",pilot.position)
        match i:
            0:
                say("d11")
                tide_group(0)
            1:
                site.light_ring(site.slips,0)
                site.messenger.visible=true
            2:
                say("d17")
                tuned=0
                site.chime(ORDER[0])
                rhythm_cd=.31
        return true
    return false


func tide_group(id):
    var group=[
        [[13,51.,-41.,.0,14.1],[1,72.,-49.,.0,6.21],[15,60.,-54.,.0,9.73],[15,69.,-33.,.0,17.1]],
        [[14,58.,-57.,.0,8.91],[13,73.,-55.,.0,16.21],[3,62.,-57.,.0,18.73],[4,55.,-35.,.0,15.7],[1,75.,-39.,.0,8.61]],
        [[14,71.,-36.,.0,8.51],[3,53.,-52.,.0,14.2],[15,51.,-38.,.0,9.73],[15,71.,-54.,.0,6.14],[13,71.,-48.,.0,16.3],[1,54.,-34.,.0,8.1]]]
    enter_group(group[id],.51,.517)
    wave_index=id+1
    round_num=wave_index


func service(dt,cmd):
    if post==7:
        if quiet<=.0:advance_task()
        return
    if station<0:
        if quiet>.0:return
        for i in 3:
            if post&(1<<i):continue
            if approach_mailbox(i,cmd):break
        return
    waiting+=dt
    match station:
        0:
            if not foes.is_empty() or not events.is_empty():return
            if wave_index<3:
                tide_group(wave_index)
                return
            if not has_cleared:
                say("d12")
                has_cleared=true
                quiet=.31
            if pilot.position.distance_to(site.EAST_END)<4.61:
                prompt="关闭扩音阵列"
                if cmd.use and quiet<=.0:seal()
        1:
            var index=mini(transit,site.SLIPWAY.size()-1)
            var dest=site.SLIPWAY[index]+UP*2.66+Vector3.RIGHT*1.36
            var n=site.messenger
            if waiting<.09:n.position=site.WEST_END+UP*2.6
            n.position=n.position.lerp(dest,1.-exp(-dt*2.71))
            n.position.y+=.009*sin(seconds*3.41)
            n.rotation.y=atan2(dest.x-pilot.position.x,dest.z-pilot.position.z)+PI
            if next_ring(site.SLIPWAY,site.slips,dt):
                site.messenger.visible=false
                var time_bonus=roundi(maxf(.0,24.-(seconds-split))*47.)
                score+=time_bonus
                say("d14")
                say("d15")
                seal()
        2:
            if tuned>=ORDER.size() and rhythm_cd<=.0:
                say("d18")
                seal()


func signal_ray(start,dir,reach):
    if station!=2 or tuned>=ORDER.size() or rhythm_cd>.0:return
    for k in site.CHIMES.size():
        var q=site.CHIMES[k]
        var progress=dir.dot(q-start)
        if progress<.0 or progress>reach+1.34:continue
        if q.distance_to(start+dir*progress)>1.18+minf(progress*.006,.36):continue
        if k!=ORDER[tuned]:
            faults+=1
            sfx("warning",-7.,.753)
            hint("跟着亮起的风铃    /    "+site.FIREFISH[ORDER[tuned]],1.11)
            rhythm_cd=.236
            return
        sfx("align",.13,[.842,1.111,1.379][k])
        fx.ring(q,3.81,"gold",.398,-dir)
        fx.shine(q,"lamp",3.11,7.11)
        tuned+=1
        score+=290
        rhythm_cd=.31
        site.chime(ORDER[tuned] if tuned<ORDER.size() else -1)
        if app.testing:print("SOUNDED ",k," sequence=",tuned," errors=",faults)
        return


func seal():
    var done=station
    post|=1<<done
    station=-1
    has_cleared=false
    quiet=1.13
    pilot.shield=pilot.shield_cap
    pilot.hook_cooldown=.0
    pilot.energy(21.)
    run_score+=1780
    score+=1780
    if post!=7:say(["d19","d20"][count_receivers()-1])
    site.sync_lamps(post,true)
    fx.ring(pilot.position+UP,4.471,"cyan",.613,pilot.camera.global_basis.z)
    sfx("clear",-1.1)
    hint(app.atlas.inbox.DISTRICT[done]+"    /    信号已切断",2.13)
    if post!=7:checkpoint()
    if app.testing:print("BAY CLOSE ",done," mask=",post," elapsed=",snappedf(seconds-split,.01))


func update_objective():
    super()
    if pending_mail>=0 and not app.atlas.inbox.album&(1<<pending_mail):
        milestones.append([site.MAIL[pending_mail],"邮票"])
    if task.kind=="fight" and not curtains.is_empty():
        subgoal="光幕经过时上浮或下潜"
    if task.kind=="fight" and boss_unit and not boss_unit.seen:
        milestones.append([boss_unit.position,"冥灯"])


func special_markers():
    milestones.clear()
    next_signal=Vector3.INF
    if task.kind in ["swim","channel"]:
        var group=site.TRAVEL if task.kind=="swim" else site.DESCENT
        objective=task.title+"    %d / %d"%[transit,group.size()]
        subgoal="面向目标前进    /    空格上浮    CTRL 下潜    G 巡游"
        if transit<group.size():
            next_signal=group[transit]
            milestones.append([next_signal+UP*1.3,"光圈"])
        return
    if task.kind!="errands":return
    var pos=pilot.position
    objective=task.title+"    %d / 3"%count_receivers()
    subgoal="靠近红色邮筒互动    ·    M 查看海图"
    match station:
        -1:
            if post==7:
                objective="全部收音站已关闭"
                subgoal="返回北方海沟"
            else:
                for i in 3:
                    if post&(1<<i):continue
                    var v=site.LISTENERS[i]
                    if pos.distance_to(v)<pos.distance_to(next_signal) or not next_signal.is_finite():next_signal=v
                    milestones.append([v+UP*3.64,app.atlas.inbox.DISTRICT[i]])
        0:
            if has_cleared:
                objective="接通街口的电台"
                subgoal="游回听潮街邮筒"
                next_signal=site.EAST_END
                milestones.append([next_signal+UP*2.3,"听潮街"])
            else:
                objective="守住听潮街    %d / 3"%wave_index
                subgoal="击破邮机附近的机群    ·    剩余 %02d"%(foes.size()+events.size())
                for d in foes:
                    if not d.seen or pos.distance_to(d.position)>24.:milestones.append([d.position+UP*1.1,d.title])
        1:
            objective="追赶送信鱼    %d / 6"%transit
            subgoal="穿过光圈    ·    G 迎流加速"
            if transit<site.SLIPWAY.size():
                next_signal=site.SLIPWAY[transit]
                milestones.append([next_signal+UP*1.28,"送信鱼"])
        2:
            objective="奏响风铃    %d / 5"%tuned
            if tuned<ORDER.size():
                var index=ORDER[tuned]
                next_signal=site.CHIMES[index]-UP
                subgoal="命中发亮的钟    ·    "+site.FIREFISH[index]
                milestones.append([site.CHIMES[index]+UP*2.41,site.FIREFISH[index]])


func finish():
    super()
    exit_time=maxf(22.64,exit_time)
    previous_view=pilot.camera.global_transform
    site.family.visible=true
    for fish in site.small_fish:fish[0].visible=false
    for animal in site.whales:animal.visible=false
    for box in site.letterboxes:box[0].visible=false
    pilot.rig.visible=false
    follower.visible=false


func departure(dt,skip=false):
    chapter_complete+=dt
    var t=chapter_complete/exit_time
    site.tick(dt)
    var frame=site.sing(t)
    var blend=smoothstep(.0,.093,t)
    var dest=Transform3D(Basis.IDENTITY,frame[0]).looking_at(frame[1])
    pilot.camera.global_transform=previous_view.interpolate_with(dest,blend)
    pilot.camera.fov=lerpf(float(app.config.fov),frame[2],blend)
    veil=maxf(smoothstep(.942,.997,t),maxf(1.-smoothstep(.0,.016,absf(t-.323)),1.-smoothstep(.0,.016,absf(t-.63))))
    if t>=1. or (skip and chapter_complete>.88):
        app.atlas.inbox.finish(self)
