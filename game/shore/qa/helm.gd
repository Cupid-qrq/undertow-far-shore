extends Node

# The course verifier only drives the same input packet as the desktop player.
# Save data and inherited records are isolated by the main application's test flag.
var app
var flags
var hand=0
var tick=0
var frame=0
var level=0
var camp=0
var started=false
var seen=-1
var last_task=-1
var result_dir=""
var timeout=411.
var elapsed=.0
var last_position=Vector3.ZERO
var lodged=.0
var no_progress=.0
var waypoint=0
var engaged=-1
var held=.0
var toggle=.0
var target_dir=Vector3.ZERO
var aimed=false
var shoot_at=.0
var flee=.0
var nav_cd=.0
var nav_loc=Vector3.ZERO
var nav_start=Vector3.INF
var turns=0
var checkpoints=[]
var use_all=false
var stage_shots={}
var chase=0
var moderate=false
var restart=0
var mode=""
var caught=false
var last_event=""
var errors=0
var visual
var savepoint={}
var last_waves=-1
var flags_value={}
var next_log=0.
var tool_stats=[0,0,0,0,0,0]
var checking=false
var found=[]
var memory_route
var deckhand
var desk
var patrol
var diver
var damage_frames=[]
var screen_test=0
var cam_speed=Vector2.ZERO
var timing
var drawn=-1
var manual_draws=0
var rescue
var blade_test
var song_test


func setup(root):
    app=root
    flags=app.flags
    if flags.has("logs"):
        memory_route=preload("res://shore/qa/diver.gd").new()
        memory_route.helm=self
    for f in flags:
        if "=" in f:flags_value[f.get_slice("=",0)]=f.get_slice("=",1)
    level=int(flags_value.get("chapter",0))
    camp=int(flags_value.get("camp",0))
    mode=flags_value.get("mode","run")
    hand=int(flags_value.get("gear",0))
    use_all=flags.has("mix")
    moderate=flags.has("human")
    result_dir=flags_value.get("dir","")
    if result_dir.strip_edges().is_empty():result_dir=OS.get_user_data_dir().path_join("far-check")
    DirAccess.make_dir_recursive_absolute(result_dir)
    seed(int(flags_value.get("seed",88391)))
    app.sound.enabled=flags.has("farfilm") or flags.has("audio")
    print("ATLAS BOOT ",flags)
    if mode=="bench" or flags_value.has("measure"):
        timing=preload("res://shore/qa/timing.gd").new()
        timing.setup(self)
    call_deferred("boot")


func inspect_dialogue():
    const Print=preload("res://shore/audio/preview.gd")
    const Log=preload("res://shore/story/logbook.gd")
    const Earlier=preload("res://src/story.gd")
    var lines=Earlier.TX.duplicate()
    lines.merge(Log.RADIO)
    for i in Log.MEMORIES.size():
        lines["memory_%02d"%i]=[Log.MEMORY_CAST[i],Log.MEMORIES[i][2]]
    var length=.0
    var cast={}
    if lines.size()!=299 or Print.SECONDS.size()!=299 or Print.LEVELS.size()!=299:
        fail("voice catalogue")
        return
    for key in lines:
        if not Print.SECONDS.has(key) or not Print.LEVELS.has(key) or not Print.BEATS.has(key) or Print.LEVELS[key].size()!=92 or Print.LEVELS[key].max()<90:
            fail("missing speech envelope "+key)
            return
        var path="res://audio/vo_%s.ogg"%key
        if not ResourceLoader.exists(path) or lines[key][0].is_empty() or lines[key][1].is_empty():
            fail("missing speech or captions "+key)
            return
        var stream=load(path)
        if not stream is AudioStreamOggVorbis or stream.loop or absf(stream.get_length()-Print.SECONDS[key])>.025:
            fail("speech timing "+key+" "+str(stream.get_length())+" wanted "+str(Print.SECONDS[key]))
            return
        length+=stream.get_length()
        cast[lines[key][0]]=true
    if cast.size()!=15 or Print.CUES.size()!=12 or length<520.:
        fail("cast size")
        return
    for id in Print.CUES:
        if not lines.has(id):
            fail("preview "+id)
            return
    print("DUB PASS lines=",lines.size()," seconds=",snappedf(length,.01)," parts=",cast.size())
    app.quit_clean()


func boot():
    if mode=="dub":
        inspect_dialogue()
        return
    if mode=="dance":
        song_test=preload("res://shore/qa/orchestration.gd").new()
        song_test.start(self)
        return
    if mode=="duel":
        await app.atlas.begin_voyage({"chapter":level,"camp":camp,"difficulty":0,"slot":0})
        ui_key(KEY_X)
        return
    if mode=="blade":
        blade_test=preload("res://shore/qa/choreo.gd").new()
        blade_test.start(self)
        return
    if mode=="convoy":
        rescue=preload("res://shore/qa/ferry.gd").new()
        rescue.start(self)
        return
    if mode=="director":
        app.command("far.vista."+str(level))
        return
    if mode=="vista":
        projector()
        return
    if mode=="opening":
        play_openings()
        return
    if mode=="dive":
        diver=preload("res://shore/qa/swimmer.gd").new()
        diver.start(self)
        return
    if mode=="portraits":
        portraits()
        return
    if mode=="study":
        study()
        return
    if mode=="controls":
        desk=preload("res://shore/qa/controls.gd").new()
        desk.start(self)
        return
    if mode=="patrol":
        patrol=preload("res://shore/qa/courier.gd").new()
        patrol.start(self)
        return
    if mode=="ship":
        deckhand=preload("res://shore/qa/deckhand.gd").new()
        deckhand.setup(self)
        return
    if mode=="maps":
        maps()
        return
    if mode=="visit":
        visit()
        return
    if mode=="letters":
        test_letters()
        return
    if mode=="ui":
        interface_tour()
        return
    if mode=="menu":return
    if mode=="bench":
        benchmark()
        return
    app.atlas.begin_voyage({"chapter":level,"camp":camp,"difficulty":app.config.level,"slot":hand,"opening":flags.has("cinema")})


func step(dt):
    # A hidden/off-screen capture may stop presenting while the workstation
    # sleeps its monitor. Explicitly render unswapped frames for that interval.
    if flags.has("farfilm") or flags.has("farlook") or timing:
        var present=Engine.get_frames_drawn()
        if present==drawn and not app.exiting:
            RenderingServer.force_draw(false,dt)
            manual_draws+=1
            if manual_draws==1:print("OFFSCREEN CAPTURE ",present)
        drawn=Engine.get_frames_drawn()
    if timing and timing.target>0:
        timing.live()
        if app.exiting:return
    if flags.has("farfilm") and flags_value.has("wrap"):
        screen_test+=1
        if screen_test>=int(flags_value.wrap):
            print("CUT ",screen_test," forced=",manual_draws)
            app.quit_clean()
            return
    if mode=="dance":
        if song_test:song_test.step(dt)
        return
    if mode=="blade":
        if blade_test:blade_test.step(dt)
        return
    if mode=="dive":
        if diver:diver.step(dt)
        return
    if mode=="patrol":
        if patrol:patrol.step(dt)
        return
    if mode=="ship":
        if deckhand:deckhand.process(dt)
        return
    frame+=1
    if app.exiting or mode in ["ui","director","vista","bench","letters","maps","controls","study","portraits","opening","dub"]:return
    if mode=="menu":
        if frame==81:
            await capture("menu")
            app.quit_clean()
        return
    if frame>(156000 if flags.has("full") else 50000):
        fail("time limit")
        return
    if app.state=="play" and app.world:
        var w=app.world
        if not started:
            started=true
            print("IN THE FIELD ",w.current_zone," ",w.pilot.position)
        if flags.has("farlook") and not w.overture:photo_step(w)
        if mode=="duel" and not checking:
            var knife=w.pilot.rig.petrel
            if knife.landed>=3 and w.kills>0:
                checking=true
                print("DUEL PASS contacts=",knife.landed," destroyed=",w.kills," shots=",w.shots)
                if w.shots>0:
                    fail("not blade only")
                    return
                await wait_frames(62)
                app.quit_clean()
                return
        if flags.has("inspect") and w.flotsam.total>0:
            if not damage_frames and screen_test==0:
                for k in [1,7,14,29,39,45,68,81,110,143,168]:damage_frames.append(frame+k)
            screen_test+=1
            if frame in damage_frames:capture("hull%03d"%screen_test)
            if screen_test>232:
                print("FLOTSAM TEST ",w.flotsam.total," separated, ",w.flotsam.touched," contacts, peak ",w.flotsam.peak)
                app.quit_clean()
                return
    if app.state=="down":
        if restart<int(flags_value.get("retries",0)):
            restart+=1
            print("RETRY ",restart)
            app.command("retry")
            last_task=-1
        else:fail("DEFEAT")
    if mode=="convoy" and rescue:
        rescue.tick(dt)
        return
    if mode=="visit" and app.state in ["outro","homebound"] and not checking:
        checking=true
        visit_complete()
        return
    if app.state in ["arrival","outro"] and not checking:
        checking=true
        var w=app.world
        print("ARRIVAL ",w.current_zone," kills=",w.kills," tools=",w.shots_per_tool," points=",w.score," anchors=",w.pilot.catches," time=",snappedf(w.seconds,.01)," hp=",w.pilot.health," damage=",snappedf(w.damage_taken,.1)," shots=",w.shots," contacts=",w.connects," campaign=",w.snapshot())
        if flags.has("farlook"):await capture("arrival_%02d"%w.current_zone if flags.has("full") else "arrival")
        if flags.has("logs"):
            var count=app.atlas.chapter_count(w.current_zone)
            print("COLLECT ",w.current_zone," count=",count," mask=",app.atlas.archive)
            if count<3 and camp==0:
                fail("incomplete collection")
                return
        if flags.has("full") and w.current_zone<5:
            level+=1
            last_task=-1
            checking=false
            elapsed=.0
            next_log=.0
            var choice=(level+int(flags_value.get("relic",2)))%3 if flags.has("rotate") else int(flags_value.get("relic",0))
            app.command("far.mod.%d"%choice)
        elif flags.has("full") and w.current_zone==5:
            if app.atlas.pending.is_empty() or app.atlas.pending.chapter!=5:
                fail("choice missing")
                return
            app.command("far.reply.2" if flags.has("logs") else "far.reply.0")
            await wait_frames(21)
            if app.state!="epilogue" or app.atlas.cycles!=1 or not app.atlas.pending.is_empty():
                fail("cannot close voyage")
                return
            print("FAR SHORE CLEAR errors=",errors," mods=",w.modifiers," ending=",app.atlas.endings)
            app.quit_clean(errors)
        else:
            print("FAR SHORE CLEAR errors=",errors)
            app.quit_clean(errors)


func capture(key):
    await RenderingServer.frame_post_draw
    var file=result_dir.path_join("%s.png"%key)
    var res=get_viewport().get_texture().get_image().save_png(file)
    print("SHOT ",file," result=",res)


func photo_step(w):
    var key="%02d-%02d"%[w.current_zone,w.focus]
    if not stage_shots.has(key) and w.elapsed_task>(1.86 if w.task.kind=="fight" else .48):
        stage_shots[key]=true
        capture(key)
    if w.task.kind=="fight" and not stage_shots.has(key+"b") and w.elapsed_task>4.05:
        stage_shots[key+"b"]=true
        capture(key+"b")


func fail(message):
    if app.exiting:return
    errors+=1
    print("FAIL ",message," ",app.state," time=",elapsed)
    if app.world and app.world.pilot:
        var w=app.world
        print("BLOCK ",w.current_zone,".",w.focus," at ",w.pilot.position," nav ",nav_loc," goal ",w.next_signal," hp ",w.pilot.health," sight ",w.pilot.pitch," ",w.pilot.yaw)
        for d in w.foes:print("FOE ",d.title," ",d.position," ",d.hp," seen=",d.seen," wake=",d.wake)
    app.quit_clean(4)


func steer(w,cmd,goal,speed=1.,face=true):
    var p=w.pilot
    var delta=(goal-p.position)*Vector3(1.,.0,1.)
    if face and delta.length_squared()>.006:
        p.aim_at(goal+Vector3.UP*1.32)
        p.pitch=clampf(p.pitch,-.28,.31)
    var angle=Basis(Vector3.UP,p.yaw).inverse()*delta.normalized()
    cmd.move=Vector2(angle.x,angle.z)*speed
    if lodged>.24:
        cmd.jump=posmod(tick,26)==2
        if lodged>.75:
            var factor=1 if int(lodged*1.71)%2 else -1
            cmd.move=cmd.move.rotated(factor*1.08)


func combat(w,cmd,dt):
    var p=w.pilot
    var goal=null
    var in_view=false
    var best=INF
    for d in w.foes:
        if d.gone or not d.active or d.shielded:continue
        var eye=d.eye_pos()
        var clear=w.trace(p.camera.global_position,eye).is_empty()
        var rate=p.position.distance_to(d.position)+(0. if clear else 221.)-(2.9 if d.id==engaged else .0)
        if rate<best:
            goal=d
            in_view=clear
            best=rate
    if not goal:return
    if mode=="duel":
        p.aim_at(goal.position)
        var delta0=goal.position-p.camera.global_position
        if delta0.length()>2.3:steer(w,cmd,goal.position,1.,false)
        cmd.shoot=delta0.length()<4.13
        if delta0.y>1.71 and p.is_on_floor() and delta0.length()<5.41:cmd.jump=true
        return
    if goal.id!=engaged:
        engaged=goal.id
        held=.0
        shoot_at=.19 if moderate else .018
    var slot=hand
    if use_all:slot=(w.kills/3+level)%6
    if p.selected!=slot:cmd.slot=slot
    held+=dt
    var target=goal.eye_pos()
    var dist=p.position.distance_to(goal.position)
    if not in_view or dist>23. or (slot==1 and dist>11.):
        steer(w,cmd,goal.position,1.,false)
    elif dist<3.21 and not goal.boss:
        var back=p.position+(p.position-goal.position).normalized()*2.
        var base=w.trace(back+Vector3.UP,back-Vector3.UP*1.52)
        if base and w.site.is_safe(base.position):steer(w,cmd,back,.36,false)
    elif moderate and w.elapsed_task>1.:
        cmd.move.x=sin(elapsed*2.85)*.4
    if moderate:
        var offset=Vector3(sin(elapsed*3.33)*.23,sin(elapsed*4.73)*.17,.0)
        target+=offset
    p.aim_at(target)
    if goal.wind>0. and goal.wind<.15 and p.is_on_floor() and w.current_zone!=2:cmd.jump=true
    cmd.aim=in_view and dist>9.
    cmd.shoot=in_view and held>shoot_at
    if p.charge>=100. and (w.foes.size()>1 or w.boss_unit):cmd.pulse=true
    if w.parry_cd<=.0:
        for item in w.bolts:
            if item[0].distance_to(p.position+Vector3.UP)<4.1:
                cmd.parry=true
                break
    if cmd.shoot and p.shot_lock<=.0 and p.vent<=.0:tool_stats[slot]+=1
    if flags.has("resonate") and w.resonator.mode<0 and w.resonator.cooldown<=.0 and p.selected==slot and held>.1:
        if in_view and (dist<9.71 or slot not in [1,3] or w.foes.size()>2):cmd.resonate=true
    if flags.has("resonate") and slot==3 and dist>5.21 and w.resonator.mode==3 and p.dash_count>1:cmd.dash=true


func drive(cmd,dt):
    if mode=="dance":
        if song_test:song_test.drive(cmd,dt)
        return
    if mode=="blade":
        if blade_test:blade_test.drive(cmd,dt)
        return
    if rescue and app.world and app.world.sailing:
        rescue.drive(cmd,dt)
        return
    if not flags.has("smooth") or not app.world or not app.world.pilot:
        drive_inner(cmd,dt)
        return
    var w=app.world
    var p=w.pilot
    var before=Vector2(p.yaw,p.pitch)
    drive_inner(cmd,dt)
    if w.overture or w.chapter_ended or p==null or w.busy:return
    var desired=Vector2(p.yaw,p.pitch)
    var delta=Vector2(wrapf(desired.x-before.x,-PI,PI),desired.y-before.y)
    var distance=delta.length()
    var speed=(delta*13.7).limit_length(4.51)
    cam_speed=cam_speed.move_toward(speed,dt*32.2)
    var turn=(cam_speed*dt).limit_length(distance)
    p.yaw=wrapf(before.x+turn.x,-PI,PI)
    p.pitch=clampf(before.y+turn.y,-1.421,1.421)
    var compass=Basis(Vector3.UP,desired.x-p.yaw)*Vector3(cmd.move.x,0.,cmd.move.y)
    cmd.move=Vector2(compass.x,compass.z)
    if distance>.18:cmd.aim=false
    if distance>.043:
        cmd.shoot=false
        cmd.resonate=false
    if distance>.48 and w.task.get("kind","")=="fight":
        cmd.move*=.46
        cmd.dash=false


func drive_inner(cmd,dt):
    if mode=="dive":
        if diver:diver.drive(cmd,dt)
        return
    if mode=="patrol":
        if patrol:patrol.drive(cmd,dt)
        return
    if mode=="ship":
        if deckhand:deckhand.drive(cmd,dt)
        return
    if app.exiting or mode in ["bench","maps","controls","study","portraits","opening","dub"]:return
    var w=app.world
    if not w.expedition or w.dead or w.chapter_ended or w.overture:return
    var p=w.pilot
    elapsed+=dt
    tick+=1
    if w.focus!=last_task:
        last_task=w.focus
        lodged=.0
        no_progress=.0
        last_position=p.position
        waypoint=0
        engaged=-1
        nav_start=Vector3.INF
        if w.camp not in checkpoints:checkpoints.append(w.camp)
    if elapsed>timeout or no_progress>104.:
        fail("STALLED")
        return
    no_progress+=dt
    if p.position.distance_to(last_position)<.13:lodged+=dt
    else:
        last_position=p.position
        lodged=.0
    if elapsed>next_log:
        print("PROBE ",snappedf(elapsed,.1)," pos ",p.position," task=",w.focus," foes=",w.foes.size()," aim=",w.next_signal," slot=",p.selected," hull=",roundi(p.health+p.shield))
        next_log+=6.
    if flags.has("farlook") and w.elapsed_task<.62:return
    var item=w.task
    if memory_route and memory_route.step(w,cmd,dt):return
    if item.kind=="fight":
        if rescue and flags.has("casualty") and restart==0:return
        if mode=="stand" and elapsed<26. and not restart:return
        combat(w,cmd,dt)
        return
    if item.kind=="echo":
        var s=w.action_state
        if s.used:
            if flags.has("miss") and s.retry==0:return
            if p.position.distance_to(item.stops[1])>1.37:
                steer(w,cmd,item.stops[1])
            else:p.aim_at(item.stops[0]+Vector3.UP*1.36)
            if flags.has("farlook") and s.spent>1.91 and not stage_shots.has("echo_pair"):
                stage_shots["echo_pair"]=true
                capture("echo_pair")
        elif p.position.distance_to(item.stops[0])>1.46:
            steer(w,cmd,item.stops[0])
        elif s.ready:
            p.aim_at(item.stops[1]+Vector3.UP*.97)
            if flags.has("easylock"):cmd.use=true
            else:cmd.pulse=true
        return
    if item.kind=="accord":
        var s=w.action_state
        if s.target>=3:return
        var q=item.stops[s.target]
        if s.live and not w.foes.is_empty():
            combat(w,cmd,dt)
            if not s.captured:
                if p.position.distance_to(q)>1.13:steer(w,cmd,q,.77,false)
                else:cmd.move=Vector2.ZERO
        elif not s.captured and p.position.distance_to(q)>1.3:steer(w,cmd,q)
        return
    if item.kind=="align":
        if not w.foes.is_empty() or not w.events.is_empty():
            combat(w,cmd,dt)
            return
        var s=w.action_state
        var stops=item.stops.duplicate()
        if flags.has("east"):stops.reverse()
        for i in stops:
            if s.mask&(1<<i):continue
            var point=w.site.TARGETS[i]
            if p.position.distance_to(point)<3.014:
                p.aim_at(point+Vector3.UP*1.24)
                var ready=s.target<0 or (s.tries==0 and flags.has("miss")) or absf(s.cursor-s.mark)<.026
                if s.cool<=.0 and ready:cmd.use=true
                if flags.has("farlook") and s.target>=0 and s.cursor>.234:
                    var key="align"+str(i)
                    if not stage_shots.has(key):
                        stage_shots[key]=true
                        capture(key)
            else:
                steer(w,cmd,point)
            return
        return
    if item.kind=="sluice":
        if not w.foes.is_empty() or not w.events.is_empty():
            combat(w,cmd,dt)
            return
        var first=1 if flags.has("east") else 0
        var idx=first if w.action_state.mask==0 else 1-first
        var valve=item.stops[idx]
        if p.position.distance_to(valve)<2.76:
            cmd.use=true
            p.aim_at(valve+Vector3.UP*1.5)
        else:
            steer(w,cmd,w.site.ring_direction(p.position,valve,w.site.OUTER))
        return
    if item.kind=="gates":
        var pulse=w.action_state
        var idx=pulse.next
        if idx<3 and pulse.distance<10.7:
            if flags.has("farlook"):
                var key="bar"+str(idx)
                if not stage_shots.has(key):
                    stage_shots[key]=true
                    capture(key)
            if not flags.has("ignore"):
                var low=w.site.line_gates[idx].low
                if low and pulse.distance>9.98 and p.is_on_floor():cmd.jump=true
                if not low:
                    cmd.duck=true
                    if pulse.distance<9.46 and p.slide_lock<=.0:cmd.slide=true
        if p.position.z>item.p.z+1.:steer(w,cmd,item.p)
        return
    if item.kind=="tune":
        if w.activated:
            if flags.has("test-light"):
                print("LIGHT PASS gear=",p.selected," index=",w.action_state.lit)
                app.quit_clean()
            return
        var orb=w.site.power[w.action_state.lit][0]
        p.aim_at(orb)
        cmd.aim=true
        cmd.shoot=w.action_cd<=.0 and not w.activated
        if not w.trace(p.camera.global_position,orb).is_empty() or orb.distance_to(p.position)>w.REACH[p.selected]-.34:
            steer(w,cmd,orb,.66,false)
        return
    if item.kind=="reel":
        if not flags.has("farlook") and not flags.has("farfilm") and w.elapsed_task>2.2:cmd.use=true
        if flags.has("farlook"):
            for t in [2,4,5,6,8,12]:
                var key="reel%d"%t
                if w.elapsed_task>t and not stage_shots.has(key):
                    stage_shots[key]=true
                    capture(key)
        return
    if item.kind=="hook":
        var hook=w.site.anchors[item.anchor]
        if not p.cord.is_empty():return
        p.aim_at(hook.p)
        if p.hook_target.get("type",-1)==0 and p.hook_target.p==hook.p:
            cmd.grapple=posmod(tick,4)==1
        elif p.position.distance_to(item.p)>4.:steer(w,cmd,item.p,.61,false)
        return
    var goal=w.next_signal if w.next_signal.is_finite() else item.p
    nav_loc=goal
    if item.kind in ["use","exit"] and p.position.distance_to(item.p)<item.radius*.94:
        p.aim_at(item.p+Vector3.UP*1.22)
        cmd.use=true
        return
    steer(w,cmd,goal)


func wait_frames(n):
    for i in n:await get_tree().process_frame


func ui_key(k):
    var e=InputEventKey.new()
    e.pressed=true
    e.keycode=k
    e.physical_keycode=k
    app.route_input(e)


func panel(key,n=17):
    await wait_frames(n)
    if flags.has("farlook"):await capture(key)
    print("PANEL ",key," state=",app.state," options=",app.ui.buttons.size()," cursor=",app.ui.selection)


func interface_tour():
    await panel("home",101)
    app.command("far.chart")
    await panel("chart",31)
    app.go_back()
    app.command("far.port")
    await panel("port",31)
    app.go_back()
    app.command("far.manual")
    await panel("manual",32)
    app.go_back()
    app.command("far.wardrobe")
    await panel("studio",82)
    for i in [1,2,3,4,5]:
        ui_key(KEY_RIGHT)
        if i==2:app.command("far.skin.1")
        await panel("equip"+str(i),56)
    app.command("far.motion")
    await panel("vent",64)
    app.command("far.favorite.5")
    app.go_back()
    app.command("far.gallery")
    await panel("gallery",33)
    app.go_back()
    app.command("far.sail")
    await panel("difficulty",38)
    print("INTERFACE DONE")
    app.quit_clean()


func visit():
    # Put a journey and a legacy save in a test profile, then go on an
    # unrelated excursion and reload all three records from actual disk.
    var u=app.atlas
    app.profile_path=result_dir.path_join("return_trip.cfg")
    u.journey={"chapter":2,"camp":2,"difficulty":2,"score":28545,"mods":[6,0]}
    if flags.has("between"):
        u.pending=u.journey.duplicate(true)
        u.journey={}
    app.savepoint={"zone":2,"difficulty":1,"mods":[0],"logs":[0,1],"kills":12,"critical":6,"score":31799,"shots":208,"hits":75,"chain":7,"attempts":1,"time":312.53,"damage":79.}
    app.records.best=27550
    u.opened=5
    u.favorite=3
    u.colors[3]=1
    savepoint={"journey":u.journey.duplicate(true),"pending":u.pending.duplicate(true),"legacy":app.savepoint.duplicate(true)}
    app.write_profile()
    await wait_frames(14)
    app.command("far.chart")
    await wait_frames(5)
    app.command("far.depart.%d"%level)
    app.command("far.level.1")
    await panel("itinerary",38)
    if app.state!="replace_shore":
        fail("no route preview")
        return
    app.command("far.visit")


func visit_complete():
    var u=app.atlas
    await panel("returned",29)
    if level==5:
        app.command("far.reply.1")
        await wait_frames(10)
        if app.state!="epilogue" or u.endings!=2 or u.cycles!=1:
            fail("revisit ending")
            return
        app.go_back()
    if not u.offline or u.summary.chapter!=level or u.won[level]!=1:
        fail("revisit identity")
        return
    var memory=u.archive
    app.command("home")
    if u.offline or app.world!=null or app.state!="menu":
        fail("did not leave replay")
        return
    u.archive=0
    u.journey={}
    u.pending={}
    app.savepoint={}
    app.records.best=0
    u.colors[3]=0
    app.profile=ConfigFile.new()
    app.read_profile()
    if u.journey!=savepoint.journey or u.pending!=savepoint.pending or app.savepoint!=savepoint.legacy or app.records.best!=27550 or u.colors[3]!=1 or u.archive!=memory:
        fail("profile collision")
        return
    if flags.has("logs") and u.chapter_count(level)!=3:
        fail("replay missing pickups")
        return
    if flags.has("between"):
        app.command("far.sail")
        if app.state!="arrival":
            fail("intermission")
            return
    print("RETURN TRIP PASS level=",level," archive=",memory," legacy=",app.savepoint.score," transit=",not u.pending.is_empty())
    app.quit_clean()


func test_letters():
    var u=app.atlas
    var record={"chapter":5,"camp":6,"difficulty":1,"kills":257,"score":95473,"time":310.4,"previous":1173.65,"mods":[5,1,2,3,4]}
    u.pending=record.duplicate(true)
    u.opened=5
    await wait_frames(14)
    app.command("far.sail")
    await panel("seal",43)
    app.command("far.reply.2")
    if app.state!="outro" or u.pending.is_empty() or u.endings:
        fail("sealed ending unlocked prematurely")
        return
    u.archive=262143
    app.note_time=.0
    await panel("unsealed",41)
    for i in range(3):
        if i>0:
            u.pending=record.duplicate(true)
            app.command("far.sail")
            await wait_frames(3)
        app.command("far.reply."+str(i))
        await panel("final%d"%i,166)
        if app.state!="epilogue" or u.ending_id!=i:
            fail("ending route")
            return
        if i==2 and not flags.has("fast"):
            # Wait for the radio itself. Render rate is independent of the audio timeline.
            var spent=.0
            while u.playing_end and spent<39.:
                var was=u.film_position
                await wait_frames(1)
                spent+=maxf(.001,u.film_position-was)
            print("FILM id=",i," seconds=",snappedf(u.film_position,.001)," lines=",u.film_line+1)
            if u.film_line+1!=u.Book.END_RADIO[i].size():
                fail("premature epilogue")
                return
        else:app.go_back()
        await panel("post%d"%i,41)
        if not u.film_complete:
            fail("final card")
            return
    app.command("far.postmark")
    await panel("letters",41)
    app.command("far.scene.1")
    await wait_frames(5)
    app.go_back()
    app.go_back()
    if app.state!="letters" or u.cycles!=3 or u.endings!=7:
        fail("ending replay")
        return
    app.go_back()
    app.command("far.page.3")
    u.won[3]=1
    await panel("archive",43)
    app.command("far.tune")
    await panel("airwaves",59)
    app.command("far.seek.1")
    app.command("far.radio_pause")
    var waiting=u.voice_left
    await wait_frames(31)
    if not u.dial_paused or u.tuner!=1 or absf(u.voice_left-waiting)>.0001:
        fail("radio pause")
        return
    app.command("far.radio_pause")
    app.go_back()
    if app.state!="gallery":fail("blown dial")
    app.command("far.record.10")
    await panel("memory",86)
    ui_key(KEY_RIGHT)
    if u.memo!=11 or not u.archive_started:
        fail("memory next")
        return
    app.command("far.listen")
    if u.archive_started:
        fail("memory stop")
        return
    app.command("far.listen")
    await panel("wings",38)
    var cfg=ConfigFile.new()
    u.write(cfg)
    var other=load("res://shore/story/atlas.gd").new()
    other.init(app)
    other.read(cfg)
    if other.archive!=262143 or other.cycles!=3 or other.endings!=7 or other.last_letter!=u.last_letter:
        fail("record restore")
        return
    app.go_back()
    app.home()
    print("LETTERS PASS archive=",other.archive," mask=",other.endings," has_last=",not other.last_letter.is_empty())
    app.quit_clean()


func maps():
    var picked=flags_value.get("where","0,1,2,3,4,5")
    for k in picked.split(","):
        var id=int(k)
        var u=app.atlas
        var start=[1,2,3,2,1,2][id]
        await u.begin_voyage({"chapter":id,"camp":start,"difficulty":1,"slot":id})
        await wait_frames(15)
        var w=app.world
        if w.follower.live:w.follower.scout()
        u.archive|=1<<(3*id)
        ui_key(KEY_M)
        await panel("near"+k,12)
        if app.state!="tactics" or app.ui.plotter.panels.is_empty():
            fail("empty map "+k)
            return
        ui_key(KEY_A)
        await panel("full"+k,7)
        ui_key(KEY_A)
        await panel("zoom"+k,7)
        ui_key(KEY_M)
        ui_key(KEY_TAB)
        await panel("wheel"+k,7)
        ui_key(KEY_2)
        await panel("return"+k,18)
        if app.state!="play" or w.pilot.selected!=1:
            fail("tool choice")
            return
        app.home()
        await wait_frames(6)
    print("PLOTTER PASS")
    app.quit_clean()


func benchmark():
    var data={"chapter":level,"camp":camp,"difficulty":app.config.level,"slot":hand}
    if level==12:
        data.crossing=true
        data.chapter=0
    elif level==10:
        data.bridge=true
        data.chapter=0
    elif level==11:
        data.dive=true
        data.chapter=0
    elif level>=6:
        var office=app.atlas.office
        office.cursor=app.config.level
        var d=office.itinerary()
        d.stop=3 if level==9 else 0
        d.places[d.stop]=level-6
        office.available[office.cursor]=d
        data.patrol=true
        data.chapter=level-6
    await app.atlas.begin_voyage(data)
    var w=app.world
    var vp=get_viewport()
    print("BENCH ",RenderingServer.get_video_adapter_name()," resolution=",vp.size," settings=",app.config)
    if level==12:
        w.site.station(0)
        w.site.move_chart(0,.0,663.,.0,23.,.0)
    var n=int(flags_value.get("frames",197))
    var which=flags_value.get("where","0,2,4")
    var p=w.pilot
    var stage_camera=Camera3D.new()
    w.add_child(stage_camera)
    stage_camera.far=p.camera.far
    stage_camera.near=p.camera.near
    stage_camera.current=true
    p.rig.reparent(stage_camera,false)
    p.rig.visible=true
    w.busy=true
    app.hide_hud=true
    for j in which.split(","):
        if level==12 and int(j)>=22:w.site.moor(0)
        var s=w.site.shots[int(j)]
        stage_camera.position=s[0]
        stage_camera.look_at(s[1])
        stage_camera.fov=s[2]
        p.rig.crossfade=.0
        for k in n+64:
            if k==64:timing.begin("view",int(j))
            w.site.tick(1./60.)
            w.weather.tick(1./60.)
            p.rig.tick(1./60.,.0,.0,.0,false,.0,24,.0,.0,.7,.0)
            await get_tree().process_frame
            if k>=64:timing.sample()
        timing.finish()
    print("BENCHMARK DONE")
    app.quit_clean()


func study():
    app.profile_path=result_dir.path_join("visit.cfg")
    var field=app.atlas.survey
    app.command("far.gallery")
    await panel("cabinet",38)
    app.command("study.open")
    await panel("first",46)
    if app.state!="survey" or field.count()!=0 or app.atlas.available_skin(7):
        fail("entry locked")
        return
    for j in 16:
        var id=app.ui.ORDER[j]
        if j>0:
            if flags.has("farlook"):ui_key(KEY_RIGHT)
            else:app.command("study.view."+str(id))
        if field.focus!=id:
            fail("expected study selection "+str(id))
            return
        field.record(id)
        field.record(id,true,j>7)
        app.command("study.pose")
        await panel("creature%02d"%id,35)
        if flags.has("farlook") and id in [4,7,10,12,15]:
            ui_key(KEY_F)
            await panel("core%d"%id,33)
            if not app.ui.viewer.tracking_body:
                fail("body detail")
                return
            ui_key(KEY_SPACE)
            if not app.ui.viewer.paused:
                fail("freeze for inspection")
                return
            ui_key(KEY_R)
    if not app.atlas.available_skin(7):
        fail("collection reward unavailable")
        return
    app.go_back()
    if app.state!="gallery":
        fail("gallery back")
        return
    await panel("complete",13)
    app.go_back()
    app.command("far.wardrobe")
    app.command("far.skin.7")
    await panel("frostwhite",81)
    app.go_back()
    field.defeats.fill(0)
    app.atlas.colors.fill(0)
    app.read_profile()
    if not app.atlas.available_skin(7) or app.atlas.colors[0]!=7 or field.cores[12]!=1:
        fail("paint restore")
        return
    print("SURVEY PASS seen=",field.visits," restored=",field.count()," coat=",app.atlas.colors)
    app.quit_clean()


func portraits():
    await app.atlas.begin_voyage({"chapter":level,"camp":camp,"difficulty":0,"slot":hand,"bridge":flags.has("deck")})
    var w=app.world
    var p=w.pilot
    await wait_frames(76)
    var cam=p.camera
    var prior=cam.transform
    var lens=cam.fov
    var address=p.position
    var mode0=app.state
    ui_key(KEY_P)
    if app.state!="photo" or app.still==null:
        fail("camera entrance")
        return
    var s=app.still
    await panel("empty",5)
    ui_key(KEY_Z)
    ui_key(KEY_H)
    await panel("card",39)
    ui_key(KEY_H)
    await panel("film_ui",6)
    ui_key(KEY_H)
    if not flags.has("short"):
        for id in 6:
            s.set_pose(id)
            await panel("pose%d"%id,13)
        s.sight=1
        s.set_pose(2)
        ui_key(KEY_Z)
        await panel("eye",18)
        s.set_pose(1)
        ui_key(KEY_Z)
        await panel("pack",18)
        ui_key(KEY_Z)
        await panel("side",18)
        for i in 6:
            s.model.equip(i)
            s.model.pose(1,.013,.0,.04)
            await panel("arm%d"%i,11)
    ui_key(KEY_X)
    ui_key(KEY_J)
    ui_key(KEY_Z)
    await panel("scope",16)
    ui_key(KEY_X)
    ui_key(KEY_X)
    ui_key(KEY_X)
    ui_key(KEY_J)
    if flags.has("farlook"):
        ui_key(KEY_F12)
        await wait_frames(13)
        var still=Image.load_from_file(result_dir.path_join("shutter.png"))
        if not still or absf(still.get_width()/float(still.get_height())-.8)>.004:
            fail("crop size")
            return
        print("PORTRAIT PNG ",still.get_size())
    s.move(.016)
    ui_key(KEY_F)
    ui_key(KEY_T)
    ui_key(KEY_G)
    ui_key(KEY_BRACKETRIGHT)
    ui_key(KEY_B)
    ui_key(KEY_N)
    ui_key(KEY_C)
    ui_key(KEY_H)
    await panel("frame",12)
    ui_key(KEY_P)
    if not cam.transform.is_equal_approx(prior) or p.position!=address or cam.fov!=lens or app.state!=mode0:
        fail("camera restore")
        return
    await panel("returned",12)
    print("CAMERA PASS restored=",prior," lens=",lens," origin=",address)
    app.quit_clean()


func play_openings():
    var end=int(flags_value.get("last",5))
    app.profile_path=result_dir.path_join("cinema.cfg")
    for i in range(level,end+1):
        app.atlas.new_game(i,1)
        while app.busy:await wait_frames(2)
        var w=app.world
        if not w.overture:
            fail("missing opening")
            return
        var duration=w.overture.duration
        var camera=w.pilot.camera
        var start=w.pilot.position
        var visited_cut=-1
        var age=.0
        var paused=false
        var seen_voice=[]
        while w.overture:
            age=w.overture.age
            if w.current_voice!="" and w.current_voice not in seen_voice:seen_voice.append(w.current_voice)
            if flags.has("farlook"):
                var tag="new%d-%02d"%[i,int(age)]
                if not stage_shots.has(tag) and fmod(age,1.)>.77:
                    stage_shots[tag]=true
                    capture(tag)
            if age>2.131 and flags.has("skip") and not paused:
                paused=true
                ui_key(KEY_ESCAPE)
                if app.state!="pause":
                    fail("pause film")
                    return
                await panel("stop%d"%i,11)
                if w.overture.age!=age:
                    fail("cinematic time advanced")
                    return
                if i%2:app.command("far.omit")
                else:
                    ui_key(KEY_ESCAPE)
                    ui_key(KEY_E)
            if age>duration+2.1:
                fail("overrun")
                return
            await wait_frames(1)
        if app.state!="play" or camera.attributes or start.distance_to(w.pilot.position)>.81 or not w.pilot.rig.visible:
            fail("film cleanup")
            return
        if not flags.has("skip") and seen_voice.size()!=[5,2,2,2,2,3][i]:
            fail("missing voice "+str(seen_voice))
            return
        await panel("field%d"%i,61)
        print("SCREENED ",i," time=",snappedf(age,.1)," dialogue=",seen_voice)
        if app.atlas.journey.camp!=0 or app.atlas.journey.chapter!=i:fail("film save")
        if flags.has("skip") and i==0:
            app.home()
            await wait_frames(7)
            app.command("far.sail")
            while app.busy:await wait_frames(2)
            if app.world.overture:
                fail("film restarted from checkpoint")
                return
    print("SCREEN PASS last=",end)
    app.quit_clean()


func projector():
    var before=app.atlas.journey.duplicate(true)
    app.command("far.vista."+str(level))
    var s=app.atlas.vista
    if not s:
        fail("no vista")
        return
    for it in int(flags_value.get("count",12)):
        while s.building:await wait_frames(1)
        var id=s.location
        if app.state!="vista" or s.site.shots.size()<1:
            fail("no projection")
            return
        if it==0:
            await panel("opening",35)
            ui_key(KEY_SPACE)
            var now=s.seconds
            await wait_frames(13)
            if now!=s.seconds or not s.stop:fail("camera moved")
            ui_key(KEY_SPACE)
            ui_key(KEY_H)
        for i in 4:
            await wait_frames(9)
            if s.mark!=i or s.location!=id:
                fail("shot order")
                return
            if flags.has("farlook"):
                var progress=[.14,.55,.886] if not flags.has("fast") else [.563]
                for r in progress:
                    s.intro=1.
                    s.seconds=s.length0*r
                    await panel("v%02d_%d_%d"%[id,i,roundi(r*10.)],7)
            if i<3:ui_key(KEY_RIGHT)
        print("VIEWED ",id," shots=",s.mark+1," music=",s.score," ambience=",s.zone)
        if it==0:
            ui_key(KEY_LEFT)
            if s.mark!=2:fail("reverse")
        ui_key(KEY_D)
        await wait_frames(2)
    while s.building:await wait_frames(1)
    if s.quiet:ui_key(KEY_H)
    await panel("again",32)
    ui_key(KEY_ESCAPE)
    await wait_frames(8)
    if app.state!="menu" or app.world or app.atlas.vista or before!=app.atlas.journey:
        fail("vista cleanup")
        return
    print("VISTA PASS")
    app.quit_clean()
