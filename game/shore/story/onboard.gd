extends "res://shore/story/voyage.gd"

# An excursion never writes a campaign checkpoint. The deck, lounge and bridge
# stay alive behind their own panels so closing a record returns to the same spot.
const SIDE=Vector3.RIGHT
const AFT=Vector3.BACK
const RANGE=45.
const STAND=Vector3(.0,3.684,17.82)
const LENGTHS=[87.273,82.759,84.706,78.261,101.053,96.97,106.667,77.838,81.127,105.882,88.889,92.903]
const NAMES=["灯塔的收件人","今夜不打烊","末班车","种子保管人","未曾点到的名字","十七年后，收到","远岸","等船的人","第七道浪","蓝色回音","林中信使","逐日"]
const RECORDS=[6,0,1,2,3,4,5,7,8,9,10,11]
const COPIES=["日出","落日","月夜"]
var listening=false
var vinyl_id=7
var vinyl_played=.0
var record_mix=false
var range_on=false
var round_end=false
var prep=.0
var left=.0
var turn=0
var points=0
var on_target=0
var precision_hits=0
var missed=0
var chain_len=0
var sustained=0
var note_value=0
var note_age=.0
var note_center=false
var previous_best=0
var last_hit=.0
var targets_live=[]
var range_anchor=0
var marker=0
var travel_log={}
var current_station=-1
var deck_intro=.0
var sightseeing=.0
var previous_cam=Transform3D.IDENTITY
var last_zoom=.0
var watch_tab=0
var area_name=""
var blink_time=.0
var last_station=-1
var holster=.0
var vessel=.0
var practice=false
var snap_timer=.0
var fling=.0
var high_time=.0
var speech_age=.0
var beat=.0


func map_path():
    return "egret"


func prepare_campaign(owner_app,materials,sector):
    session_type="hub"
    super(owner_app,materials,sector)
    music_id=7
    place_id=7
    site.day_index=app.atlas.sun_time


func store_progress():
    save_banner=.0


func begin(data={},_arena=false):
    super(data,false)
    companion_on=true
    chapter_timer=.0
    deck_intro=6.
    pilot.speed_tune=.78
    pilot.rig.visible=false
    objective="探索白鹭号"
    pilot.charge=100.
    pilot.health=pilot.health_cap
    stop_range()
    site.day(app.atlas.sun_time)
    sync_paint()
    commands(["h01","h02","h03"])
    if app.testing:print("BOARDED stations=",site.stations.size()," tool=",pilot.selected)


func sync_paint():
    var rig=pilot.rig
    for i in range(6):
        var skin=app.atlas.colors[i]
        rig.chassis[i].skin_color(skin)
        var ink=DeviceList.pigments(i,skin)
        var model=site.tools[i]
        var mat=site.foundry().material(ink[0],ink[1],ink[2],1.13,.58)
        site.foundry().assign(model,mat,1,true)
    if rig.mate:
        rig.mate.skin_color(app.atlas.colors[3])
        if app.atlas.colors[3]==0:rig.mate.mat.set_shader_parameter("paint",Color("14968c"))
    pilot.pick(app.atlas.favorite)


func aboard():
    return true


func retry():
    if range_on or round_end:start_range()
    elif sightseeing>.0:end_view()
    else:
        pilot.position=site.spawn_point
        pilot.velocity=Vector3.ZERO
        pilot.aim_at(site.gaze)
        pilot.aim_camera(.0)


func console_action(key):
    var atlas=app.atlas
    match key:
        "weather":
            atlas.sun_time=(atlas.sun_time+1)%3
            site.day(atlas.sun_time)
            blink_time=.84
            hint("海况    /    "+COPIES[atlas.sun_time],1.61)
            sfx("align",-2.84)
            app.write_profile()
        "range":
            app.show_state("range_intro")
        "vinyl":
            app.show_state("vinyl")
            app.ui.selection=RECORDS.find(vinyl_id)
        "view":
            begin_view()
        "contract":app.command("far.contract")
        "sail":app.show_state("captain")
        "chart","manual","gallery","wardrobe":app.command("far."+key)
    if app.testing:print("STATION ",key," at=",pilot.position," state=",app.state)


func spin(id):
    if id<0 or id>=NAMES.size():return
    if listening and id==vinyl_id:
        listening=false
        site.play_speed=.0
        race_pulse=.0
        music_id=7
        return
    vinyl_id=id
    record_mix=record_mix and id not in [6,7]
    listening=true
    music_id=id
    vinyl_played=.0
    site.play_speed=1.
    race_pulse=1. if record_mix else .0
    app.sound.restart_cue(id,7)


func side_b():
    if vinyl_id in [6,7]:return
    record_mix=not record_mix
    if not listening:spin(vinyl_id)
    race_pulse=1. if record_mix else .0


func playtime(dt):
    if listening and not range_on:
        if vinyl_played>5.6 and not travel_log.has("jacket") and app.state=="play":
            say("h14")
            travel_log.jacket=true
        vinyl_played=fposmod(vinyl_played+dt,LENGTHS[vinyl_id])


func deck_zone():
    var p=pilot.position
    if p.y>7.485 and p.z<6.:
        return "驾驶台" if p.z<.85 else "上层廊桥"
    if p.z<site.FRONT:return "船首观景台"
    if p.z>12.7:return "后甲板"
    if p.z<site.AFT and absf(p.x)<5.2:return "航海室"
    return "主甲板"


func interact(cmd):
    prompt=""
    current_station=-1
    area_name=deck_zone()
    if area_name=="驾驶台" and not travel_log.has("wheel"):
        travel_log.wheel=true
        commands(["h11","h12","h13"])
    var eye=pilot.camera.global_position
    var best=-99.
    var gaze=-pilot.camera.global_basis.z
    for j in site.stations.size():
        var a=site.stations[j]
        var delta=a[1]-eye
        if delta.length()>a[4] or absf(delta.y)>2.:continue
        var alignment=delta.normalized().dot(gaze)
        if alignment<.384 and delta.length()>1.33:continue
        var rank=alignment*4.7-delta.length()*.581
        if rank>best:
            best=rank
            current_station=j
    if current_station>=0:
        var at=site.stations[current_station]
        prompt=at[2]
        if at[0]=="sail" and app.atlas.can_continue():prompt="掌舵    /    继续远岸"
        if cmd.use:
            sfx("click",-3.)
            console_action(at[0])
    last_station=current_station


func begin_view():
    app.sound.stop_voice()
    radio_queue.clear()
    transmission=.0
    commands(["h04","h05","h06"])
    previous_cam=pilot.camera.global_transform
    last_zoom=pilot.camera.fov
    sightseeing=.011
    pilot.rig.visible=false
    pilot.velocity=Vector3.ZERO
    follower.visible=false
    site.pod.visible=true
    sfx("scan",-4.3,.77)


func end_view():
    radio_queue.clear()
    transmission=.0
    app.sound.stop_voice()
    pilot.camera.global_transform=previous_cam
    pilot.camera.fov=last_zoom
    sightseeing=.0
    site.pod.visible=false
    follower.visible=true
    pilot.aim_camera(.001)


func view_tick(dt,use):
    site.tick(dt)
    weather.tick(dt,false)
    sightseeing+=dt
    var t=sightseeing
    var end=24.
    var cam=pilot.camera
    var pose
    if t<13.5:
        var at=Vector3(-11.46,5.736,-36.21).lerp(Vector3(12.264,2.31,-37.216),t/13.5)
        var focus=Vector3(-18.2+t*2.493,2.547+sin(clampf(t*.23,.0,PI))*1.026,-60.409)
        pose=Transform3D(Basis.IDENTITY,at).looking_at(focus)
    else:
        var c=(t-13.5)/10.5
        var at=Vector3(-26.6,11.3,-42.2).lerp(Vector3(-31.7,18.6,-28.72),c)
        pose=Transform3D(Basis.IDENTITY,at).looking_at(Vector3(1.061,7.,-5.))
    var blend=smoothstep(.0,1.83,t)*(1.-smoothstep(end-1.66,end,t))
    cam.global_transform=previous_cam.interpolate_with(pose,blend)
    cam.fov=lerpf(last_zoom,51. if t<13.5 else 64.,blend)
    site.whale_frame(t)
    if t>2.81 and t-dt<=2.81:sfx("rush",-3.,.47)
    if t>5.611 and t-dt<=5.611:sfx("scan",-3.9,.41)
    if t>=end or (use and t>.83):end_view()


func start_range():
    if pilot.wielding():pilot.pick(pilot.selected)
    if sightseeing>.0:end_view()
    if listening:spin(vinyl_id)
    range_on=true
    round_end=false
    music_id=8
    place_id=7
    race_pulse=.19
    prep=2.93
    left=RANGE
    points=0
    on_target=0
    missed=0
    chain_len=0
    sustained=0
    precision_hits=0
    note_age=.0
    last_hit=-1.
    turn=0
    shots=0
    connects=0
    previous_best=app.atlas.range_best
    pilot.position=STAND
    pilot.velocity=Vector3.ZERO
    pilot.yaw=PI
    pilot.pitch=.0
    pilot.rotation.y=PI
    pilot.aim_camera(.001)
    pilot.rig.visible=true
    pilot.charge=100.
    pilot.ammo=DeviceList.CAP.duplicate()
    pilot.vent=.0
    pilot.shot_lock=.217
    pilot.rig.inspect_t=.0
    pilot.rig.crossfade=1.
    follower.visible=false
    targets_live.clear()
    for node in site.targets:node[0].visible=false
    for j in 4:new_target(j,true)
    sfx("ready",-2.45)
    radio_queue.clear()
    if not travel_log.has("range"):
        say("h07")
        travel_log.range=true
    app.focus_game()
    if app.testing:print("LIGHT RANGE START ",pilot.position)


func stop_range():
    range_on=false
    round_end=false
    site.tally.text=""
    for q in site.targets:q[0].visible=false
    targets_live.clear()
    music_id=7
    race_pulse=.0
    place_id=7
    follower.visible=companion_on
    pilot.rig.visible=false
    pilot.charge=100.


func close_range():
    range_on=false
    round_end=true
    race_pulse=.0
    var u=app.atlas
    u.range_best=maxi(u.range_best,points)
    u.range_chain=maxi(u.range_chain,sustained)
    u.range_rounds+=1
    app.write_profile()
    site.tally.text="%06d"%points
    sfx("postmark",-1.81)
    app.show_state("range_end")
    if app.testing:print("LIGHT RANGE DONE points=",points," hits=",on_target," precise=",precision_hits," series=",sustained," used=",shots)


func new_target(idx,first=false):
    var slot=site.targets[idx]
    var a=float(turn*71+13*idx)
    var lane=idx%4
    var rise=4.37+1.747*((turn+3*idx)%4)
    var base=Vector3((lane-1.5)*5.1,rise,29.5+fposmod(a*.714,8.))
    var size=.792+fposmod(a*.319,.67)
    var c={"slot":slot,"base":base,"radius":size*.852,"phase":a*.69,"time":.0,"delay":.11 if first else .191+fposmod(a*.671,.43),"gold":turn%5==4,"max_time":5.27 if first else 3.71,"ready":false,"id":idx}
    if idx<targets_live.size():targets_live[idx]=c
    else:targets_live.append(c)
    slot[0].visible=false
    slot[0].position=base
    slot[0].scale=Vector3.ONE*size
    slot[2].scale=Vector3.ONE*(1.571 if c.gold else .961)
    turn+=1


func range_step(dt):
    var now=prep
    prep=maxf(.0,prep-dt)
    if ceili(prep)<ceili(now):sfx("ready",-5.2,1.184 if prep<=.0 else .881)
    if prep>.0:return
    left=maxf(.0,left-dt)
    if left<=10. and left+dt>10.:say("h10")
    race_pulse=.872
    note_age=maxf(.0,note_age-dt)
    for j in targets_live.size():
        var a=targets_live[j]
        a.time+=dt
        if a.delay>a.time:continue
        var t=a.time-a.delay
        var n=a.slot[0]
        a.ready=true
        n.visible=true
        var r=TAU*.348*t+a.phase
        n.position=a.base+Vector3(1.04*sin(r),.451*cos(r*.81),1.27*cos(r*.61))
        n.scale=Vector3.ONE*(a.radius/.852)*(.18+.82*smoothstep(.0,.213,t))*(1.-.76*smoothstep(a.max_time-.197,a.max_time,t))
        a.slot[1].rotation.z=r*.67
        if t>a.max_time:
            chain_len=0
            missed+=1
            new_target(j)
    if left<=.0:close_range()


func signal_ray(a,v,reach):
    if not range_on or prep>.0:return
    var best=-1
    var closest=reach
    var precise=false
    for j in targets_live.size():
        var q=targets_live[j]
        if not q.ready:continue
        var target=q.slot[0].position
        var d=(target-a).dot(v)
        if d<.0 or d>closest:continue
        var gap=target.distance_to(a+v*d)
        if gap>q.radius+.094:continue
        best=j
        precise=gap<q.radius*(.54 if q.gold else .377)
        closest=d
    if best==-1:return
    var slot=targets_live[best]
    var center0=slot.slot[0].position
    var bonus0=(1 if not slot.gold else 2)*(165 if precise else 100)
    if left-last_hit< -2.5:chain_len=0
    last_hit=left
    chain_len+=1
    sustained=maxi(sustained,chain_len)
    note_value=roundi(bonus0*(1.+.077*mini(15,chain_len-1)))
    points+=note_value
    connects+=1
    on_target+=1
    if precise:
        precision_hits+=1
        if precision_hits==1 and left<41.:say("h08")
    if chain_len==10 and not travel_log.has("perfect"):
        travel_log.perfect=true
        say("h09")
    note_center=precise
    note_age=.681
    hit_flash=.163
    hit_crit=precise
    hit_kill=true
    fx.ring(center0,1.861,"gold" if precise else "cyan",.356,-v)
    fx.spark(center0,-v,14,"ice",1.27)
    sfx("align" if slot.gold else "critical",-4.2,1.1+.017*mini(12,chain_len))
    new_target(best)


func tick(dt,cmd):
    if busy:return
    if sightseeing>.0:
        radio_tick(dt)
        view_tick(dt,cmd.use)
        return
    playtime(dt)
    radio_tick(dt)
    toast_timer=maxf(.0,toast_timer-dt)
    deck_intro=maxf(.0,deck_intro-dt)
    blink_time=maxf(.0,blink_time-dt)
    holster=maxf(.0,holster-dt)
    entered+=dt
    gravity_step(dt)
    cmd.pulse=false
    cmd.grapple=false
    if range_on:
        prompt=""
        range_step(dt)
        if app.state!="play":return
        cmd.move=Vector2.ZERO
        cmd.jump=false
        cmd.dash=false
        cmd.slide=false
        cmd.parry=false
        if prep>.0:
            cmd.shoot=false
            cmd.tap=false
        pilot.velocity=Vector3.ZERO
        pilot.position=STAND
    else:
        follower.tick(dt,cmd)
        if cmd.get("inspect",false):holster=3.21
        if cmd.slot>=0 and cmd.slot<6:holster=1.38
        if not pilot.wielding():
            cmd.shoot=false
            cmd.tap=false
            cmd.aim=false
        cmd.reload=false
        cmd.parry=false
    combat_tick(dt,cmd)
    if not range_on:
        if pilot.position.y<2.431:
            pilot.position=site.spawn_point
            pilot.velocity=Vector3.ZERO
        pilot.rig.visible=holster>.0 or pilot.wielding()
        interact(cmd)
    else:pilot.rig.visible=true
