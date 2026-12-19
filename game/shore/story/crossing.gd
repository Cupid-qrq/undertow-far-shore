extends "res://shore/story/voyage.gd"

# Steering is simulated in chart space at the same rate as the FPS controller.
# The player is repositioned only by the scripted mooring at each leg break.
var sailing=false
var chase=true
var stretch=0
var started=false
var current_ring=0
var distance=.0
var lateral=.0
var wheel=.0
var angle0=.0
var travel_speed=.0
var heel=.0
var rudder=.0
var turbo=.0
var battery=1.
var scrape=.0
var touch_timer=.0
var toast0=""
var toast_span=.0
var rings=0
var run_streak=0
var streak_max=0
var caught_glints=0
var contacts=0
var helm_seconds=.0
var finish_d=.0
var last_bell=-1
var hit_rocks={}
var reached=false
var drift_dir=.0
var shut=.0
var motion_t=.0
var flash=0.
var flag_timer=.0
var clean_bell=false
var beacon_clock=.0
var engine_bank=[]


func map_path():
    return "channel"


func prepare_campaign(owner_app,materials,sector):
    session_type="channel"
    super(owner_app,materials,sector)
    music_id=8
    place_id=7
    if app.sound.enabled:
        for key in ["engine_hull","engine_spray","seabird_choir"]:
            var layer=AudioStreamPlayer.new()
            add_child(layer)
            layer.stream=app.sound.loop_clip(key) if key!="seabird_choir" else app.sound.clip(key)
            layer.volume_db=-66.
            engine_bank.append(layer)
            if key!="seabird_choir":layer.play()


func close_audio():
    for layer in engine_bank:
        layer.stream_paused=false
        layer.stop()
        layer.stream=null
    engine_bank.clear()


func _process(dt):
    if engine_bank.is_empty() or not app or app.exiting:return
    var live=app.state=="play"
    var amount=clampf(travel_speed/38.,.0,1.)
    var gain0=app.config.fx*(.56 if app.sound.radio.playing else 1.)
    engine_bank[0].pitch_scale=lerpf(.71,1.42,amount)
    var levels=[(.16+.32*amount)*gain0 if sailing else .0,amount*.61*gain0 if sailing else .0,app.config.music*(.43 if app.sound.radio.playing else .76)]
    for i in 3:
        var layer=engine_bank[i]
        layer.stream_paused=not live
        if live:app.sound.smooth(layer,levels[i],5.,dt)


func begin(data={},_arena=false):
    rings=int(data.get("lights",0))
    streak_max=int(data.get("starboard",0))
    contacts=int(data.get("strikes",0))
    caught_glints=int(data.get("clean",0))
    helm_seconds=int(data.get("flow_ms",0))*.001
    run_streak=int(data.get("run_chain",0))
    super(data,false)
    companion_on=true
    chapter_timer=.0
    if app.testing:print("RESCUE START ",camp," rings=",rings," elapsed=",helm_seconds)


func snapshot():
    var d=super()
    d.lights=rings
    d.starboard=streak_max
    d.strikes=contacts
    d.clean=caught_glints
    d.flow_ms=roundi(helm_seconds*1000.)
    d.run_chain=run_streak
    return d


func store_progress():
    app.atlas.harbor.pending=saved.duplicate(true)
    app.write_profile()


func set_task(index):
    var prev=sailing
    if index<site.route.size():
        var q=site.route[index]
        sailing=q.kind=="helm"
        stretch=q.leg
        if q.kind in ["walk","helm"]:
            site.station(stretch)
            music_id=[8,10,11][stretch] if sailing else [0,10,11][stretch]
            place_id=[7,7,1][stretch]
            weather.setup(app.config.quality)
            finish_d=site.LENGTHS[stretch]
            distance=.0
            lateral=.0
            heel=.0
            motion_t=.0
            travel_speed=.0
            wheel=.0
            reached=false
            angle0=.0
            current_ring=0
            hit_rocks.clear()
            scrape=.0
            turbo=.0
            battery=1.
            touch_timer=.0
            toast_span=.0
            flash=.0
            flag_timer=.0
            drift_dir=.0
            started=false
            follower.visible=false
            pilot.rig.petrel.reset()
            pilot.velocity=Vector3.ZERO
            pilot.cord.clear()
            pilot.grace=1.21
            pilot.pitch=.0
            pilot.zoom=false
            pilot.kick=.0
            pilot.surge=.0
            pilot.rig.aim=.0
            pilot.rig.visible=not sailing
            pilot.camera.fov=app.config.fov
            pilot.camera.transform=Transform3D(Basis.IDENTITY,Vector3.UP*1.64)
            pilot.position=site.START_POS
            pilot.yaw=-PI*.5
            pilot.rotation.y=pilot.yaw
            pilot.aim_camera(.001)
            resonator.stop()
            echo.clear()
            fx.clear()
            app.edges.clear()
            if sailing:
                if index>0:
                    radio_queue.clear()
                    transmission=.0
                    app.sound.stop_voice()
                site.move_chart(stretch,.0,.0,.0,.0,.0)
                camera_step(.0)
            else:
                site.moor(stretch)
                pilot.rig.crossfade=.94
                follower.rest()
                pilot.charge=maxf(pilot.charge,78.)
                if prev:
                    sfx("latch",.0,.74)
                    if app.testing:print("BERTH ",stretch," rings=",rings," bumps=",contacts," seconds=",snappedf(helm_seconds,.01))
            shut=1.
    super(index)
    chapter_timer=.0


func step_material():
    if pilot.position.x<25.:return "rail"
    return ["rail","boards","rain"][stretch]


func goal_point():
    return site.CHANNELS[stretch][mini(7,current_ring+1)]


func callout(text,success=true):
    toast0=text
    toast_span=1.41
    clean_bell=success


func graze(incident):
    if touch_timer>.0:return
    touch_timer=1.34
    contacts+=1
    run_streak=0
    travel_speed*=.48
    turbo=.0
    scrape=.56
    callout(incident,false)
    sfx("break",-3.3,.75)
    app.pad.rumble(.46,.62,.26)


func gate_hit():
    var gap=absf(lateral-goal_point()[0])
    var good=gap<site.THRESHOLD[stretch]-4.
    if good:
        rings+=1
        run_streak+=1
        streak_max=maxi(streak_max,run_streak)
        if gap<=9.51:caught_glints+=1
        battery=minf(1.,battery+.34)
        callout(("穿心    +470" if gap<=9.51 else "通过    +270")+"      × %02d"%run_streak)
        sfx("online",-2.31,.84+fmod(run_streak,6)*.087)
        app.pad.rumble(.074,.162,.074)
        flash=.31
    else:
        run_streak=0
        callout("错过浮标    ·    下道灯门仍可通过",false)
        sfx("warning",-8.71,.78)
    flag_timer=.246
    if app.testing:print("BUOY ",stretch,".",current_ring," success=",good," error=",snappedf(gap,.1)," crossing=",snappedf(travel_speed,.1))
    current_ring+=1


func sail_step(dt,cmd):
    if not started:
        if cmd.move.length()>.1 or cmd.use or cmd.dash:
            started=true
            sfx("engine_call",-8.91,1.+stretch*.056)
        else:return
    helm_seconds+=dt
    seconds+=dt
    var left=finish_d-distance
    var assist=smoothstep(62.,253.,left)
    if left<246. and not reached:
        reached=true
        say(["r06","r12","r18"][stretch])
    rudder=clampf(cmd.move.x,-1.,1.)*assist
    if cmd.get("dash",false) and turbo<=.0 and battery>=.287 and left>180.:
        battery-=.287
        turbo=2.47
        sfx("rush",.37,.78)
        app.pad.rumble(.24,.37,.24)
    battery=minf(1.,battery+dt*.021)
    var cap=17.41+11.71*maxf(.0,-cmd.move.y)-11.31*maxf(.0,cmd.move.y)
    if turbo>.0:cap=43.19
    if reached:cap=lerpf(9.1,27.,smoothstep(.0,156.,left))
    travel_speed=move_toward(travel_speed,cap,dt*(11.846 if turbo<=.0 else 24.))
    wheel=lerpf(wheel,rudder,1.-exp(-6.31*dt))
    var correction=atan2(-lateral,maxf(4.,left*.66))
    var want=lerpf(clampf(correction,-.943,.943),wheel*.849,assist)
    angle0=lerpf(angle0,want,1.-exp(-4.87*dt))
    heel=lerpf(heel,(want-angle0)*.056+wheel*.026,1.-exp(-3.9*dt))
    var current=sin(helm_seconds*.413+stretch)*[.61,1.43,2.71][stretch]
    distance=minf(finish_d,distance+travel_speed*cos(angle0)*dt)
    lateral+=(sin(angle0)*travel_speed+current*assist)*dt
    if reached and left<115.:
        lateral=lerpf(lateral,.0,1.-exp(-dt*(.71+2.3*(1.-smoothstep(.0,54.,left)))))
        angle0*=smoothstep(.0,78.,left)
    var centre=site.center_at(stretch,distance)
    if absf(lateral-centre)>83.:
        lateral=lerpf(lateral,centre,1.-exp(-dt*.531))
        graze("偏离航道    ·    白鹭号正在纠偏")
    for i in site.hazards.size():
        if hit_rocks.has(i):continue
        var danger=site.hazards[i]
        var d=Vector2(lateral-danger[2],distance+16.-danger[3])
        if d.length()<danger[1]+7.17:
            hit_rocks[i]=true
            graze("触礁    ·    航速降低")
        if d.length()<danger[1]+13.:
            lateral+=signf(centre-lateral)*dt*18.
    if current_ring<6 and distance>=goal_point()[1]:gate_hit()
    for i in current_ring:
        if distance-site.CHANNELS[stretch][i+1][1]>22.:site.race_gates[i].visible=false
    if distance>=finish_d-.002:
        if app.testing:print("MOORING ",stretch," dx=",lateral," yaw=",angle0)
        advance_task()


func camera_step(dt):
    var cam=pilot.camera
    var amp=app.config.motion
    var under=clampf(travel_speed*.035,.0,1.)
    var sway0=sin(motion_t*1.87)*.176+sin(motion_t*2.83)*.053
    var depth=smoothstep(.0,1.44,turbo)
    var wind=sin(motion_t*33.)*scrape*.29*amp
    var from=Vector3(-wheel*4.21*amp,35.1+amp*(sway0+depth*1.81),74.3+depth*1.98)
    var subject=Vector3(-wheel*7.31,5.+sway0*.42,-59.-depth*15.)
    var size0=61.6+depth*6.41
    if not chase:
        from=Vector3(.0,10.014+sway0*.137*amp,-7.411)
        subject=Vector3(.0,5.3+sway0*.61,-85.)
        size0=66.31+depth*6.31
    from.y+=wind*.56
    cam.global_transform=Transform3D(Basis.IDENTITY,from).looking_at(subject)
    cam.rotate_object_local(Vector3.BACK,(heel+sin(motion_t*1.37)*.007*under)*amp+wind*.017)
    cam.fov=lerpf(cam.fov,size0,1.-exp(-dt*9.31)) if dt>0. else size0
    pilot.rig.visible=false


func tick(dt,cmd):
    if dead or busy:return
    shut=maxf(.0,shut-1.54*dt)
    if not sailing or chapter_ended:
        super(dt,cmd)
        return
    motion_t+=dt
    elapsed_task+=dt
    story_age+=dt
    race_pulse=clampf(travel_speed*.024,.0,.88)
    turbo=maxf(.0,turbo-dt)
    scrape=maxf(.0,scrape-dt)
    flash=maxf(.0,flash-dt)
    flag_timer=maxf(.0,flag_timer-dt)
    touch_timer=maxf(.0,touch_timer-dt)
    toast_span=maxf(.0,toast_span-dt)
    radio_tick(dt)
    if cmd.jump:
        chase=not chase
        sfx("click",-3.91)
    sail_step(dt,cmd)
    if not sailing:
        race_pulse=.0
        return
    site.move_chart(stretch,lateral,distance,angle0,travel_speed,wheel)
    site.tick(dt)
    weather.tick(dt)
    camera_step(dt)


func finish():
    if chapter_ended:return
    app.sound.stop_voice()
    transmission=.0
    radio_queue.clear()
    commands(["r21","r22","r23","r24"])
    super()
    companion_on=false
    follower.visible=false
    site.set_free()
    weather.setup(app.config.quality)
    music_id=7
    place_id=7
    pilot.rig.visible=false
    if not engine_bank.is_empty():engine_bank[2].play()
    if app.testing:print("FERRY SIGNAL OPEN")


func departure(dt,skip=false):
    chapter_complete+=dt
    if skip and chapter_complete>.77 and chapter_complete<exit_time-1.:
        chapter_complete=exit_time-.71
        app.sound.stop_voice()
        transmission=.0
        radio_queue.clear()
        if not engine_bank.is_empty():engine_bank[2].stop()
    var u=clampf(chapter_complete/exit_time,.0,1.)
    site.tick(dt)
    var cam=pilot.camera
    var boat=site.vehicle
    boat.position=Vector3(-39.+71.*u,.27+.12*sin(11.*u),-96.+u*14.)
    var from=boat.position+Vector3(21.2-19.*u,8.21+u*16.73,24.31+u*27.)
    if u>.51:from=Vector3(-44.71+28.*u,23.47+u*7.41,56.81-24.*u)
    var subject=boat.position+UP*4.11 if u<=.51 else Vector3(14.,5.11,-17.1)
    cam.global_transform=Transform3D(Basis.IDENTITY,from).looking_at(subject)
    cam.fov=51. if u<.51 else 59.
    veil=smoothstep(exit_time-.93,exit_time-.11,chapter_complete)
    if chapter_complete>=exit_time:app.atlas.harbor.complete(self)
