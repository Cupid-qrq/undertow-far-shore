extends "res://shore/crew/salvo.gd"
const Book=preload("res://shore/story/logbook.gd")
const Vox=preload("res://shore/audio/preview.gd")
const Navigator=preload("res://shore/crew/navigator.gd")
const Air=preload("res://shore/world/air.gd")
var focus=0
var camp=0
var task={}
var active_waves=[]
var wave_index=0
var elapsed_task=.0
var task_start=0.
var chapter_kills=0
var chapter_score=0
var found_near=-1
var story_age=.0
var station_name=""
var companion_on=false
var volley_time=.0
var shield_warning=.0
var relay_nodes=[]
var action_state={}
var chapter_ended=false
var chapter_complete=.0
var exit_time=3.14
var radio_length=.0
var boost_label=.0
var journal_card=-1
var journal_timer=.0
var completed_goals=0
var failure=""
var save_banner=.0
var activated=false
var next_signal=Vector3.INF
var navigation_index=0
var at_choice=false
var last_objective=""
var field_time=.0
var help_text=""
var wave_complete=.0
var show_path=.0
var follower
var flow_flags={}
var rank_grade=0
var campaign_time=.0
var warmth=100.
var warming=false
var cold_cd=.0
var warned_cold=false
var climate_gain=.0
var active_heat=-1
var heat_range=INF
var breadcrumb=[]
var scouted=0
var music_id=0
var place_id=0
var race_pulse=.0
var session_type="campaign"
var overture


func map_path():
    return Book.MAPS[current_zone]

func prepare_campaign(owner_app,materials,sector):
    app=owner_app
    kit=materials
    expedition=true
    current_zone=sector
    music_id=sector
    place_id=sector
    chapter_id=sector
    site=load("res://shore/maps/%s.gd"%map_path()).new()
    add_child(site)
    site.session=self
    site.setup(kit,app.config.quality,sector)
    fx=Effects.new()
    add_child(fx)
    fx.setup(kit)
    fx.level=app.config.quality
    echo=preload("res://shore/crew/shadow.gd").new()
    add_child(echo)
    echo.install(kit)
    echo.clear()
    skin_list=app.atlas.colors.duplicate()


func add_pilot():
    pilot=preload("res://shore/crew/diver.gd").new() if session_type=="dive" else Navigator.new()
    add_child(pilot)
    pilot.build(self,kit,app.config)
    weather=Air.new()
    site.add_child(weather)
    weather.init(site,pilot)
    follower=preload("res://shore/crew/firefly.gd").new()
    add_child(follower)
    follower.install(self)
    resonator.init(self)


func begin(data={},_arena=false):
    if overture:overture.end()
    app.sound.stop_voice()
    breadcrumb.clear()
    scouted=0
    reset_combat()
    attack_reset()
    resonator.reset()
    busy=false
    chapter_ended=false
    chapter_complete=.0
    dead=false
    boss_down=false
    action_cd=.0
    prompt=""
    radio_queue.clear()
    transmission=.0
    current_voice=""
    mode=LAND
    secret=false
    veil=.0
    at_choice=false
    wave_complete=.0
    camp=clampi(int(data.get("camp",0)),0,site.rest_points.size()-1)
    var home=site.rest_points[camp]
    focus=home[2]
    station_name=home[3]
    difficulty=clampi(int(data.get("difficulty",app.config.level)),0,2)
    modifiers=ints(data.get("mods",[]))
    score=int(data.get("score",0))
    kills=int(data.get("kills",0))
    shots=int(data.get("shots",0))
    connects=int(data.get("hits",0))
    criticals=int(data.get("critical",0))
    attempts=int(data.get("attempts",0))
    best_chain=int(data.get("chain",0))
    damage_taken=float(data.get("damage",0.))
    campaign_time=float(data.get("previous",0.))
    seconds=float(data.get("time",0.))
    task_start=seconds
    chapter_kills=int(data.get("initial_kills",kills))
    chapter_score=int(data.get("initial_score",score))
    bonus.clear()
    var base=[]
    for m in modifiers:
        var id=Book.MODS[m]
        bonus[id]=true
        if id=="armor":base.append(1)
        if id=="amplify":base.append(0)
        if id=="rebound":base.append(2)
    var selected_id=clampi(int(data.get("slot",app.atlas.favorite)),0,DeviceList.IDS.size()-1)
    special=app.atlas.perks()
    selected_id=app.atlas.carry.resolve(selected_id)
    pilot.selected=selected_id
    pilot.rig.select(selected_id)
    pilot.camera.position=UP*1.64
    pilot.restore(home[0],0,base)
    pilot.charge=78. if camp>0 else 29.
    pilot.health_cap=125. if difficulty==0 else 100.
    pilot.health=pilot.health_cap
    pilot.stability=.65 if bonus.has("capacitor") else 1.
    pilot.vent_rate*=1.37 if bonus.has("capacitor") else 1.
    pilot.speed_tune=1.18 if bonus.has("speed") else 1.
    pilot.pull_bonus=bonus.has("skyline")
    pilot.brisk=bonus.has("brisk")
    pilot.aim_at(home[1])
    pilot.rotation.y=pilot.yaw
    pilot.aim_camera(.001)
    follower.rest()
    companion_on=current_zone>0
    for j in focus:
        if site.route[j].get("companion",false):companion_on=true
    for m in site.trinkets:
        m[2].visible=not app.atlas.has_memory(m[1])
    warmth=100.
    warming=false
    warned_cold=false
    cold_cd=.0
    journal_timer=.0
    journal_card=-1
    found_near=-1
    chapter_timer=5.1 if camp==0 else 2.31
    boost_label=.0
    story_age=.0
    completed_goals=focus
    flow_flags={}
    for j in focus:
        var prior=site.route[j]
        if prior.has("flag"):flow_flags[prior.flag]=true
    if site.has_method("restart_scene"):site.restart_scene(flow_flags)
    saved=snapshot()
    store_progress()
    set_task(focus)
    site.tick(.0)
    if session_type=="campaign" and camp==0 and data.get("opening",false):
        overture=preload("res://shore/story/overture.gd").new()
        overture.start(self)
    sfx("chapter",-.81)
    print("ARRIVE chapter=",current_zone," camp=",camp," start=",pilot.position," objective=",objective)


func step_material():
    var z=-pilot.position.z
    match place_id:
        0:
            if z<11. or (z>109. and z<146.) or z>=185.:return "boards"
            if z<37. or (z>83. and z<109.):return "sand"
            return "ivory"
        1:return "boards" if pilot.position.y>6.2 else "rain"
        2,7,8:return "rail"
        3:
            if z>90. and z<145.:return "boards"
            return "leaves" if z<69. else "rain"
        4:return "ice" if not warming else "rail"
    return "ivory"


func sfx(id,volume=.0,pitch=1.):
    if id in ["step1","step2"]:
        app.sound.one(step_material()+id.right(1),volume-3.55,pitch)
    elif id=="dash":
        app.sound.one("rush",volume-.46,pitch)
    else:super(id,volume,pitch)


func snapshot():
    var data=super()
    data.erase("zone")
    data.chapter=current_zone
    data.camp=camp
    data.previous=campaign_time
    data.initial_kills=chapter_kills
    data.initial_score=chapter_score
    data.slot=pilot.selected
    return data


func store_progress():
    app.atlas.save_voyage(saved)
    save_banner=.0 if app.atlas.offline else 2.35
    notify_timer=2.35


func checkpoint():
    saved=snapshot()
    store_progress()
    pilot.health=pilot.health_cap
    pilot.shield=pilot.shield_cap
    pilot.dash_count=2
    pilot.charge=maxf(pilot.charge,66.)
    boost_label=1.7


func retry():
    var restart=saved.duplicate(true)
    restart.attempts=attempts+1
    begin(restart)


func commands(codes):
    for id in codes:say(id)


# Give time-sensitive calls the next gap. A line that is already playing
# always reaches its release, even when a trigger fires mid-sentence.
const TIMELY=["b04","b09","b12","b13","l07","l08","l13","l15","s19","d25","d26","r20","z16"]


func say(code,replace=false):
    if not Book.RADIO.has(code) and not code.begins_with("memory_"):return
    if replace:radio_queue.clear()
    if code in radio_queue:return
    if code in TIMELY:
        var at=0
        while at<radio_queue.size() and radio_queue[at] in TIMELY:at+=1
        radio_queue.insert(at,code)
    else:radio_queue.append(code)


func radio_tick(dt):
    transmission=maxf(.0,transmission-dt)
    if transmission<=.0 and not radio_queue.is_empty():
        current_voice=radio_queue.pop_front()
        var data
        if current_voice.begins_with("memory_"):
            var id=int(current_voice.get_slice("_",1))
            data=[Book.MEMORY_CAST[id],Book.MEMORIES[id][2]]
        else:
            data=Book.RADIO[current_voice]
        speaker=data[0]
        line=data[1]
        subtitle_color=Color("95f6f5") if speaker=="白鹭" else Color("ffd18c")
        var voice_path="res://audio/vo_%s.ogg"%current_voice
        var length_s=app.sound.voice(current_voice) if ResourceLoader.exists(voice_path) else maxf(2.76,line.length()*.213)
        radio_length=length_s+Vox.BEATS.get(current_voice,.185)
        transmission=radio_length
        if app.testing and app.flags.has("farfilm"):
            print("DIALOGUE ",current_voice," frame=",Engine.get_process_frames()," length=",snappedf(length_s,.001))


func set_task(index):
    focus=index
    if focus>=site.route.size():
        finish()
        return
    task=site.route[focus]
    if task.camp!=camp:
        camp=task.camp
        station_name=site.rest_points[camp][3]
        checkpoint()
    objective_pulse=1.18
    elapsed_task=.0
    task_start=seconds
    action_cd=.18
    activated=false
    navigation_index=0
    wave_index=0
    active_waves=task.get("waves",[]).duplicate(true)
    wave_complete=.0
    prompt=""
    if task.get("companion",false):companion_on=true
    if task.kind=="reel":
        # A quick player can reach the projector before the preceding reply.
        # Keep the sentence and its narrative replies. Expired calls may go.
        resonator.stop()
        for pending in TIMELY:radio_queue.erase(pending)
    commands(task.get("radio",[]))
    if task.kind in ["fight","defend","survive"]:
        ground_map.bake(self,task.p)
        start_wave()
    action_state={}
    init_action()
    update_objective()
    if app.testing:print("STEP ",current_zone,".",focus," ",task.kind," ",objective," t=",snappedf(seconds,.01))


func start_wave(delay=.52):
    if active_waves.is_empty():return
    var group=active_waves.pop_front()
    wave_index+=1
    round_num=wave_index
    enter_group(group,delay,.36)


func group_point(row):
    var role=int(row[0])
    var p=site.sample(float(row[1]),float(row[2]))
    if row.size()>=5:p.y=float(row[4])
    if not Form.GROUND[role]:p.y+=float(row[3]) if row.size()>3 else [4.15,4.55,5.85][role%3]
    return p


func enter_group(group,delay,interval):
    for row in group:
        var mult=float(row[5]) if row.size()>5 else 1.
        events.append([delay,int(row[0]),group_point(row),mult])
        delay+=interval


func escalate(level):
    var guard_sets=task.get("guards",[])
    if guard_sets.size()<level:
        boss_unit.unlock()
        return
    var group=guard_sets[level-1]
    locks=group.size()
    if locks==0:boss_unit.unlock()
    for row in group:
        var escort=spawn(row[0],group_point(row),.91)
        escort.bound=true
    commands(task.get("phase_"+str(level),["b12"] if level==1 else ["b13"]))
    hint("屏障升起    /    击破连线的护卫",2.6)
    fx.ring(boss_unit.position,boss_unit.rad*2.6,"cyan",.7)
    sfx("warning",-1.8,1.1)


func tick(dt,cmd):
    if dead or busy:return
    if overture:
        overture.tick(dt,cmd)
        return
    radio_tick(dt)
    if chapter_ended:
        departure(dt,cmd.use)
        return
    if task.kind=="reel":
        tick_reel(dt,cmd)
        return
    aim_assist=.0
    if app.config.assist==2:aim_assist=.152
    elif app.config.assist==1 and (app.pad_mode or difficulty==0):aim_assist=.062
    save_banner=maxf(.0,save_banner-dt)
    entered+=dt
    story_age+=dt
    boost_label=maxf(.0,boost_label-dt)
    journal_timer=maxf(.0,journal_timer-dt)
    toast_timer=maxf(.0,toast_timer-dt)
    notify_timer=maxf(.0,notify_timer-dt)
    chapter_timer=maxf(.0,chapter_timer-dt)
    objective_pulse=maxf(.0,objective_pulse-dt)
    action_cd=maxf(.0,action_cd-dt)
    wave_complete=maxf(.0,wave_complete-dt)
    var pace=.326 if pilot.surge>.0 else 1.
    gravity_step(dt)
    for j in range(events.size()-1,-1,-1):
        var item=events[j]
        item[0]-=dt*pace
        if item[0]<=.0:
            spawn(item[1],item[2],item[3])
            events.remove_at(j)
    if app.state!="play":return
    if task.kind=="hook" and cmd.use and found_near==-1 and pilot.cord.is_empty():
        var h=site.anchors[task.anchor]
        if h.p.distance_to(pilot.position)<38.:
            pilot.connect_cord({"p":h.p,"landing":h.landing,"type":0,"dist":h.p.distance_to(pilot.position)})
    if task.kind=="echo":
        if not action_state.used and pilot.charge<100.:pilot.charge=100.
        if cmd.pulse and not action_state.ready:
            cmd.pulse=false
            hint("先在「昨」印上停留一会儿",1.17)
    follower.tick(dt,cmd)
    resonator.tick(dt,cmd)
    if session_type=="campaign" and current_zone==0 and task.kind=="fight" and not app.atlas.offline:
        if transmission<=.0 and radio_queue.is_empty() and resonator.on==0:
            var tutorial=app.atlas.unlocked_tutorial
            if focus==1 and not (tutorial&1) and elapsed_task>3.1:
                say("v07")
                app.atlas.unlocked_tutorial|=1
            elif focus in [3,6] and not (tutorial&2) and elapsed_task>4.73:
                say("v08")
                app.atlas.unlocked_tutorial|=2
    if current_zone==4:
        winter_step(dt,cmd)
        if dead:return
    combat_tick(dt,cmd)
    if dead or app.state!="play":return
    elapsed_task+=dt
    if not pilot.position.is_finite():
        pilot.position=site.rest_points[camp][0]
        pilot.velocity=Vector3.ZERO
    if breadcrumb.is_empty() or pilot.position.distance_squared_to(breadcrumb.back())>4.84:
        breadcrumb.append(pilot.position)
        if breadcrumb.size()>336:breadcrumb.pop_front()
    for m in site.trinkets:
        if pilot.position.distance_squared_to(m[0])<52.:scouted|=1<<m[1]
    var picked=explore(cmd.use)
    if not picked:progress_action(dt,cmd)
    if session_live():update_objective()


func session_live():
    return app.state=="play" and not chapter_ended and not dead


func explore(use):
    found_near=-1
    prompt=""
    var pos=pilot.position+UP*1.23
    for o in site.trinkets:
        if not o[2].visible:continue
        var dist=pos.distance_to(o[0])
        if dist<2.51 and trace(pos,o[0]).is_empty():
            found_near=o[1]
            prompt="收听遗音    ·    "+Book.MEMORIES[found_near][0]
            if use:
                o[2].visible=false
                remember(found_near)
                prompt=""
                found_near=-1
                return true
            return false
    return false


func remember(index):
    journal_card=index
    journal_timer=5.37
    say("memory_%02d"%index)
    app.atlas.record_memory(index)
    pilot.energy(19.)
    pilot.shield=pilot.shield_cap
    sfx("postmark",-3.4)
    fx.ring(pilot.position+UP*.77,2.21,"lime",.53)
    if app.testing:print("MEMORY ",index)


func init_action():
    if task.kind=="echo":
        pilot.charge=100.
        pilot.surge=.0
        echo.clear()
        action_state={"held":.0,"ready":false,"used":false,"left":false,"spent":.0,"right":false,"hits":0,"magnet":.0,"retry":0}
    if task.kind=="accord":
        action_state={"mask":0,"target":0,"accum":.0,"live":false,"captured":false,"streak":.0}
        ground_map.bake(self,task.p)
    if task.kind=="align":
        action_state={"mask":0,"hits":0,"target":-1,"cool":.0,"frequency":.0,"cursor":.0,"mark":.0,
            "radius":.11,"tries":0,"bad":.0,"lock":.0,"seeking":true,"tone":false}
    if task.kind=="sluice":
        action_state={"mask":0,"cool":.0,"hits":0,"target":-1}
    if task.has("hold"):action_cd=task.hold
    if task.kind=="tune":
        action_state={"lit":0,"flourish":.0,"wrong":.0}
    if task.kind=="gates":
        action_state={"crossed":0,"perfect":0,"warn":.0,"next":0,"distance":99.,"safe":.0,"blocked":.0}
    if task.kind=="reel":
        action_state={"view":pilot.camera.global_transform,"fov":pilot.camera.fov,"age":0.}
        var total=.49+transmission
        for voice in radio_queue:
            if ResourceLoader.exists("res://audio/vo_%s.ogg"%voice):
                total+=app.sound.clip("vo_"+voice).get_length()+Vox.BEATS.get(voice,.185)+.058
        task.duration=maxf(task.duration,total)
        pilot.velocity=Vector3.ZERO
        pilot.rig.visible=false
        follower.visible=false
        milestones.clear()


func tick_reel(dt,cmd):
    seconds+=dt
    story_age+=dt
    elapsed_task+=dt
    var t=elapsed_task
    var end=task.duration
    var eye=pilot.camera
    site.tick(dt)
    weather.tick(dt,false)
    var frame=site.screenplay(task,t)
    var start=action_state.view
    if task.get("flag","")=="float":start.origin.y+=site.high_tide*(site.HIGH-site.LOW)
    var camera_path=Transform3D(Basis.IDENTITY,frame[0]).looking_at(frame[1])
    var blend=smoothstep(.0,1.56,t)*(1.-smoothstep(end-1.217,end,t))
    eye.global_transform=start.interpolate_with(camera_path,blend)
    eye.fov=lerpf(float(action_state.fov),float(frame[2]),blend)
    pilot.rig.visible=false
    follower.visible=false
    if t>=end or (t>1.15 and cmd.use):
        if t<end:
            radio_queue.clear()
            transmission=.0
            app.sound.stop_voice()
        pilot.camera.global_transform=start
        pilot.camera.fov=action_state.fov
        pilot.aim_at(task.p)
        pilot.rotation.y=pilot.yaw
        pilot.aim_camera(dt)
        pilot.rig.visible=true
        follower.visible=companion_on
        advance_task()


# Signal relays accept every equipment class, including the delayed orb.
# Distance is clipped to the first real impact so a player must get a clear view.
func signal_ray(a,v,reach):
    if task.kind!="tune" or activated or action_cd>0.:return
    var index=action_state.lit
    for k in range(index,site.power.size()):
        var target=site.power[k][0]
        var depth=(target-a).dot(v)
        if depth<.0 or depth>reach+.48:continue
        if target.distance_to(a+v*depth)>.79+minf(.39,depth*.008):continue
        if index!=k:
            if action_state.wrong<=0.:
                hint("从「%s」开始    ·    命中下方的圆灯"%task.labels[index],2.1)
                action_state.wrong=1.67
                sfx("warning",-9.4,.87)
            return
        action_state.lit+=1
        site.light_switch(k)
        fx.ring(target,1.96,"gold",.7,-v)
        fx.spark(target,-v,21,"ice",1.47)
        fx.arc(target,pilot.camera.global_position-UP*.32,"gold",.035)
        sfx("online",.1,[.84,1.,1.25][k%3])
        action_cd=.35
        if app.testing:print("LIGHT ",k," contact=",depth," gear=",pilot.selected)
        if action_state.lit==site.power.size():
            activated=true
            action_cd=.81
            sfx("clear",-.32)
        return


func progress_action(dt,cmd):
    var dist=pilot.position.distance_to(task.p)
    match task.kind:
        "walk","hook":
            if dist<=task.radius and pilot.cord.is_empty():
                advance_task()
            elif task.kind=="hook" and pilot.cord.is_empty() and prompt=="":
                var h=site.anchors[task.anchor]
                if h.p.distance_to(pilot.position)<31.:prompt="使用跨海潮索"
        "fight":
            if events.is_empty() and foes.is_empty():
                if not active_waves.is_empty():
                    start_wave(1.1)
                    wave_complete=.97
                    sfx("ready",-4.,1.21)
                elif not activated:
                    activated=true
                    action_cd=.85
                    sfx("clear",-.8)
                    pilot.energy(11.)
                    wave_complete=1.12
                    for list in [waves,storms,hazards,bolts]:list.clear()
                elif action_cd<=.0:
                    advance_task()
        "use","exit":
            if task.has("hold") and action_cd>.0:
                if not cmd.use:return
                if dist<task.radius and elapsed_task>.82:
                    action_cd=.0
                    sfx("ready",-7.)
                return
            if dist<task.radius and found_near<0:
                prompt=task.get("action","交互")
                if cmd.use and action_cd<=0.:
                    sfx("online",-.41)
                    advance_task()
        _:
            special_action(dt,cmd)
    if task.has("via"):
        var stops=task.via
        if navigation_index<stops.size():
            if pilot.position.distance_to(stops[navigation_index])<3.24:navigation_index+=1


func crossing_step(dt):
    var s=action_state
    var p=pilot.position
    s.warn=maxf(.0,s.warn-dt)
    s.safe=maxf(.0,s.safe-dt)
    s.blocked=maxf(.0,s.blocked-dt)
    for g in site.line_gates:
        var z=-157.-g.mark*49.41+elapsed_task*14.6
        var gap=p.z-z
        g.node.visible=gap> -33. and gap<95. and z< -87.
        g.node.position=Vector3(site.XT,site.TOP,z)
        if g.hit or g.mark!=s.next:continue
        s.distance=gap
        if gap<32. and not g.called:
            g.called=true
            s.warn=1.74
            sfx("warning",-6.2,1.28 if g.low else .85)
        if gap<=.0:
            g.hit=true
            s.crossed+=1
            s.next+=1
            s.warn=.0
            var outside=absf(p.x-site.XT)>4.7
            var clear_low=p.y>site.TOP+.67
            var clear_high=pilot.crouch>.32 or pilot.slide>.0 or p.y>site.TOP+4.19
            if outside or (clear_low if g.low else clear_high):
                s.perfect+=1
                pilot.energy(7.)
                score+=90
                s.safe=.721
                sfx("latch",-2.23,1.27)
            else:
                pilot.harm(18.,p+Vector3.FORWARD*2.)
                fx.spark(p+UP*1.4,UP,12,"gold",1.16)
                s.blocked=.7
            if app.testing:print("GANTRY ",g.mark," t=",snappedf(elapsed_task,.01)," result=",s.safe>.0," p=",p)
    if not dead and s.crossed>=site.line_gates.size() and (p.z<=task.p.z+task.radius or p.distance_to(task.p)<=task.radius):
        if s.perfect==site.line_gates.size():
            score+=470
            sfx("clear",-.31)
            hint("完美换乘     +470",2.1)
        advance_task()


func turn_valve(dt,cmd):
    var s=action_state
    s.cool=maxf(.0,s.cool-dt)
    if not foes.is_empty() or not events.is_empty():return
    if s.hits>=2:
        if s.cool<=.0:
            sfx("clear",-1.)
            advance_task()
        return
    for i in task.stops.size():
        if s.mask&(1<<i):continue
        var target=task.stops[i]
        if pilot.position.distance_to(target)>2.91 or found_near>=0:continue
        prompt="开启"+task.labels[i]
        if not cmd.use or s.cool>.0:return
        s.hits+=1
        s.mask|=1<<i
        s.cool=1.24
        site.control(i,true)
        fx.ring(target+UP*1.48,1.76,"lime",.57)
        pilot.shield=pilot.shield_cap
        sfx("online",-.38)
        var x=target.x
        var z=target.z
        var side=sign(x)
        ground_map.bake(self,target)
        var group=[[1,x-side*4.,z-8.,5.41],[4,x+side*.91,z-11.,6.1],[9,x-side*3.7,z+6.61,3.86],[2,x-side*2.8,z+10.6]]
        if s.hits==2:group.append([3,x-side*6.42,z-6.71,4.4])
        enter_group(group,.781,.43)
        say("a08" if s.hits==1 else "a09")
        if app.testing:print("VALVE ",i," mask=",s.mask)
        return


func winter_step(dt,cmd):
    warming=false
    active_heat=-1
    heat_range=INF
    for i in site.hotzones.size():
        var item=site.hotzones[i]
        var d=pilot.position.distance_to(item[0])
        if d<item[1]:warming=true
        if d<heat_range:
            heat_range=d
            active_heat=i
    var rate=1.73+site.drifting_snow*3.59
    warmth=clampf(warmth+(27.3 if warming else -rate*[.54,1.,1.17][difficulty])*dt,.0,100.)
    cold_cd=maxf(.0,cold_cd-dt)
    if cmd.get("scout",false) and follower.pulse>5.2:
        warmth=minf(100.,warmth+38.)
        hint("灯仔传热    +38",1.6)
    if warmth<=.0 and cold_cd<=.0:
        cold_cd=2.13
        pilot.harm(7.,pilot.position+Vector3.DOWN,true)
    if warmth<23. and not warned_cold:
        warned_cold=true
        hint("低温预警    ·    靠近橙色供暖站或按 T 回温",3.88)
        sfx("warning",-3.63,.78)
    if warmth>67.:warned_cold=false
    if warmth<28. and active_heat>=0 and not warming:
        var home=site.hotzones[active_heat]
        fx.glint(home[0]+UP*2.74,1.61,"lamp")


func adjust_station(dt,cmd):
    var s=action_state
    s.cool=maxf(.0,s.cool-dt)
    s.bad=maxf(.0,s.bad-dt)
    s.lock=maxf(.0,s.lock-dt)
    if not foes.is_empty() or not events.is_empty():
        s.seeking=false
        return
    s.seeking=true
    if s.hits==task.stops.size():
        if s.cool<=.0:
            sfx("clear",-.47)
            advance_task()
        return
    var near=-1
    for j in task.stops:
        if (s.mask&(1<<j))==0 and site.TARGETS[j].distance_to(pilot.position)<3.31:
            near=j
            break
    if s.target>=0 and near!=s.target:
        site.contacts[s.target][4].visible=false
        s.target=-1
        s.frequency=.0
    if near<0 or found_near>=0:return
    if s.target<0:
        prompt="开始校准"
        if not cmd.use or s.cool>.0:return
        sfx("prime",-.86,.84)
        s.target=near
        s.frequency=.0
        s.cursor=.0
        s.tries=0
        s.radius=.11 if difficulty>0 else .176
        s.cool=.17
        s.mark=[.64,.38,.755][near]
        s.tone=false
        site.contacts[near][4].visible=true
        return
    s.frequency+=dt*(1.73+.28*near)
    s.cursor=.5-.5*cos(s.frequency)
    var synchronized=absf(s.cursor-s.mark)<s.radius
    if synchronized and not s.tone:sfx("ready",-9.47,1.316)
    s.tone=synchronized
    if not cmd.use or s.cool>.0:return
    if not synchronized and s.tries<3:
        s.bad=.55
        s.tries+=1
        s.cool=.19
        s.radius+=.057
        sfx("warning",-6.78,.813)
        return
    s.target=-1
    s.hits+=1
    s.mask|=1<<near
    s.cool=2.21
    s.lock=1.36
    s.tone=false
    site.sync_array(near,true)
    if app.testing:print("ALIGNED ",near," val=",s.cursor," tries=",s.tries)
    var p=site.TARGETS[near]
    sfx("align",.31,1.+.11*near)
    fx.ring(p+UP*1.4,2.38,"lime",.46)
    pilot.charge=minf(100.,pilot.charge+22.)
    warmth=100.
    ground_map.bake(self,p)
    if task.stops.size()>1:
        say("s07" if s.hits==1 else "s08")
    var out= -1. if near==1 else 1.
    var group=[[10,p.x+out*9.,p.z-8.,6.87],[0,p.x+out*7.,p.z+6.41],[2,p.x+out*4.,p.z-7.],[9,p.x+out*2.,p.z+11.,4.11]]
    if s.hits==2:group.append([4,p.x+out*6.31,p.z-12.,6.])
    if near==2:group.append_array([[5,3.,-192.],[3,2.,-198.,5.44],[1,-4.,-180.,4.14]])
    enter_group(group,1.41,.414)


func echo_lock(dt,cmd):
    var s=action_state
    var at=pilot.position
    var on_gold=at.distance_to(task.stops[0])<2.65
    var on_blue=at.distance_to(task.stops[1])<2.65
    if activated:
        if action_cd<=.0:advance_task()
        return
    if not s.used:
        if on_gold:
            s.held=minf(1.61,s.held+dt)
            if s.held>=1.48 and not s.ready:
                pilot.charge=100.
                s.ready=true
                sfx("ready",-.73,1.13)
            if s.ready:
                prompt="留下回声    ·    也可按 Q"
                if cmd.use and pilot.surge<=.0:
                    pilot.surge=5.75
                    pilot.charge=.0
                    surge_start()
        elif pilot.surge<=.0:
            s.held=.0
            s.ready=false
        if s.ready and pilot.surge>.0 and echo.emitting:
            s.used=true
            s.spent=.0
            if app.testing:print("RECORDED gold pad ",at," seconds=",seconds)
    if s.used:
        s.spent+=dt
        if echo.emitting and echo.node.visible and echo.node.global_position.distance_to(task.stops[0])<2.811:
            s.magnet=2.1
        s.magnet=maxf(.0,s.magnet-dt)
        s.left=s.magnet>.0
        s.right=on_blue
        if s.left and on_blue:
            s.hits=2
            activated=true
            action_cd=1.26
            site.display_pads(true,true)
            site.echo_seal=true
            sfx("clear",-.73)
            for p in task.stops:
                fx.ring(p+UP*.7,4.13,"lime",.73)
                fx.arc(p+UP,task.p+UP*5.03,"gold",.073)
            score+=450
            if app.testing:print("ECHO SYNC ",s.spent," ghost=",echo.node.global_position," pilot=",pilot.position)
            return
        if s.spent>6.87:
            s.held=.0
            s.ready=false
            s.used=false
            s.left=false
            pilot.charge=100.
            pilot.surge=.0
            s.retry+=1
            hint("回声已充满    ·    在「昨」上重新录制",2.7)
        site.display_pads(s.left or on_gold,s.right)
    else:site.display_pads(on_gold,false)


func accord_step(dt):
    var s=action_state
    var i=s.target
    if i>=task.stops.size():
        if action_cd<=.0:advance_task()
        return
    var p=task.stops[i]
    var standing=p.distance_to(pilot.position)<3.74
    if standing and not s.live:
        s.live=true
        enter_group(task.guards[i],.377,.43)
        sfx("prime",-.34,.77)
    if s.live:
        var phase=dt*(1. if standing else -.17)
        if not s.captured:s.accum=clampf(s.accum+phase/3.71,.0,1.)
        if s.accum>=.999 and not s.captured:
            s.captured=true
            s.mask|=1<<i
            site.update_relays(s.mask)
            sfx("online",-.31,1.+i*.1)
            pilot.shield=pilot.shield_cap
            pilot.energy(17.)
            fx.ring(p+UP*.776,3.47,"cyan",.64)
            if app.testing:print("HELD ",i," p=",p)
        if s.captured and foes.is_empty() and events.is_empty():
            s.live=false
            s.captured=false
            s.accum=.0
            s.target+=1
            score+=250
            sfx("clear",-4.73)
            if s.target>=task.stops.size():
                say("z11")
                action_cd=1.173


func special_action(dt,cmd):
    if task.kind=="echo":
        echo_lock(dt,cmd)
        return
    if task.kind=="accord":
        accord_step(dt)
        return
    if task.kind=="align":
        adjust_station(dt,cmd)
        return
    if task.kind=="sluice":
        turn_valve(dt,cmd)
        return
    if task.kind=="gates":
        crossing_step(dt)
        return
    if task.kind=="tune":
        action_state.wrong=maxf(.0,action_state.wrong-dt)
        if activated and action_cd<=.0:advance_task()


func advance_task():
    if task.has("flag"):flow_flags[task.flag]=true
    commands(task.get("after",[]))
    completed_goals+=1
    if site.has_method("reveal") and task.has("flag"):site.reveal(task.flag)
    if task.kind in ["use","hook","walk"]:
        fx.ring(task.p+UP*1.27,1.41,"cyan",.41)
    set_task(focus+1)


func update_objective():
    objective=task.title
    subgoal=task.note
    milestones.clear()
    next_signal=task.p
    if task.kind=="fight":
        var enemies=foes.size()+events.size()
        next_signal=Vector3.INF
        if locks>0:
            objective="解除核心屏障    /    %d"%locks
            subgoal="追踪蓝色连线，击破护卫"
            for d in foes:
                if d.bound:milestones.append([d.position+UP*d.rad*1.52,"护卫"])
        elif enemies<=2 and elapsed_task>2.:
            for d in foes:
                if not d.boss and (not d.seen or d.position.distance_to(pilot.position)>15.):
                    milestones.append([d.position+UP*d.rad*1.64,d.title])
        return
    if task.has("via") and task.via.size()>navigation_index:
        next_signal=task.via[navigation_index]
    if task.has("ring"):
        next_signal=site.ring_direction(pilot.position,task.p,task.ring)
    if task.kind=="hook":
        next_signal=site.anchors[task.anchor].p
        if pilot.cord.is_empty():milestones.append([next_signal,"潮索"])
    else:
        milestones.append([next_signal+UP*1.58,task.get("label","前进" if task.kind=="walk" else task.get("action","目标"))])
    if task.kind not in ["hook","walk","exit","use"]:special_markers()


func special_markers():
    milestones.clear()
    next_signal=Vector3.INF
    if task.kind=="echo":
        var s=action_state
        if activated:
            objective="昨日与今朝已同步"
            subgoal="浮桥正在升起"
        elif s.used:
            subgoal="跑到青色的「今」印上，等候回声    ·    %.1f s"%maxf(.0,6.87-s.spent)
            next_signal=task.stops[1]
            milestones.append([next_signal+UP*1.33,"今"])
        else:
            if s.ready:subgoal="按 Q 录下回声，立刻跑向右侧青色印台"
            elif s.held>.0:subgoal="在「昨」印上站定    %d%%"%int(100.*minf(1.,s.held/1.48))
            next_signal=task.stops[0]
            milestones.append([next_signal+UP*1.33,"昨"])
        return
    if task.kind=="accord":
        var s=action_state
        objective=task.title+"    %d / 3"%s.target
        if s.target>=3:return
        var target=task.stops[s.target]
        if s.captured:
            subgoal="击退守卫    /    %d"%(foes.size()+events.size())
            for d in foes:
                if not d.seen:milestones.append([d.position+UP*1.086,d.title])
        else:
            next_signal=target
            var value="%d%%"%int(s.accum*100.)
            subgoal="在金色圆环内同步    "+value
            milestones.append([target+UP*1.76,"同步  "+value])
        return
    if task.kind=="align":
        var s=action_state
        var foes_left=foes.size()+events.size()
        if foes_left>0:
            objective="清理阵列周围的机群    /    %d"%foes_left
            subgoal="在供暖站附近恢复体温"
            for d in foes:
                if not d.seen or pilot.position.distance_to(d.position)>19.:
                    milestones.append([d.position+UP*d.rad*1.643,d.title])
        elif s.target>=.0:
            objective="锁定频段    /    "+["北斗","参宿","长庚"][s.target]
            subgoal="指针进入金色区域后按 E 确认"
            next_signal=site.TARGETS[s.target]
        else:
            objective="%s    %d / %d"%[task.title,s.hits,task.stops.size()]
            for j in task.stops:
                if s.mask&(1<<j):continue
                var k=site.TARGETS[j]
                milestones.append([k+UP*3.27,["北斗","参宿","长庚"][j]])
                if not next_signal.is_finite() or pilot.position.distance_to(k)<pilot.position.distance_to(next_signal):next_signal=k
    if task.kind=="sluice":
        var mask=action_state.mask
        objective="%s    %d / 2"%[task.title,action_state.hits]
        var danger=foes.size()+events.size()
        if danger>0:
            objective="排除闸门附近的机群    /    %d"%danger
            subgoal="清除机群后即可继续开启潮汐泵"
            for d in foes:
                if not d.seen:milestones.append([d.position+UP*1.16,d.title])
        else:
            for i in task.stops.size():
                if mask&(1<<i):continue
                milestones.append([task.stops[i]+UP*2.24,task.labels[i]])
                if not next_signal.is_finite() or pilot.position.distance_to(next_signal)>pilot.position.distance_to(task.stops[i]):
                    next_signal=task.stops[i]
            if next_signal.is_finite():next_signal=site.ring_direction(pilot.position,next_signal,site.OUTER)
    if task.kind=="tune":
        var n=action_state.lit
        objective="%s    %d / %d"%[task.title,n,site.power.size()]
        if not activated and n<site.power.size():
            next_signal=site.power[n][0]
            subgoal="「%s」    ·    %s"%[task.labels[n],task.note]
            milestones.append([next_signal+UP*1.23,task.labels[n]])
    elif task.kind=="gates":
        next_signal=task.p
        objective="%s    %d / 3"%[task.title,action_state.crossed]
        if action_state.next>=site.line_gates.size():
            subgoal="前往并轨控制台"
            milestones.append([task.p+UP*1.21,"向前"])
    elif task.kind=="reel":
        if elapsed_task<1.79 or pilot.camera.global_basis.z.dot((pilot.camera.global_position-task.p).normalized())<.68:
            milestones.append([task.p-UP*5.32,"银幕"])


func finish():
    if chapter_ended:return
    chapter_ended=true
    resonator.stop()
    chapter_complete=.0
    mode=RETURN
    prompt=""
    milestones.clear()
    echo.clear()
    pilot.velocity=Vector3.ZERO
    pilot.rig.grappling=.0
    pilot.rig.inspect_t=.0
    sfx("chapter",-.14,1.04)
    var remaining=transmission
    for key in radio_queue:
        if ResourceLoader.exists("res://audio/vo_%s.ogg"%key):
            remaining+=app.sound.clip("vo_"+key).get_length()+Vox.BEATS.get(key,.185)+.063
    exit_time=maxf(3.14,remaining+1.46)
    if app.testing:print("FAREWELL ",current_zone," time=",snappedf(exit_time,.01)," pending=",radio_queue)


func departure(dt,skip=false):
    chapter_complete+=dt
    site.tick(dt)
    weather.tick(dt,false)
    pilot.rig.visible=false
    if skip and chapter_complete>.77 and exit_time-chapter_complete>1.12:
        app.sound.stop_voice()
        transmission=.0
        radio_queue.clear()
        chapter_complete=exit_time-.71
    var local=chapter_complete*3.14/exit_time
    var a=smoothstep(.0,2.7,local)
    pilot.camera.position.y=1.64+a*2.3
    pilot.camera.fov=lerpf(float(app.config.fov),52.,a)
    if site.has_method("depart"):site.depart(local,pilot)
    veil=smoothstep(exit_time-1.23,exit_time-.17,chapter_complete)
    if chapter_complete>=exit_time:
        app.atlas.arrive(self)
