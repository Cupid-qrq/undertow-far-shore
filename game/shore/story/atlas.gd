extends RefCounted

const Dance=preload("res://shore/story/dance.gd")
const Crossing=preload("res://shore/story/crossing.gd")
const Patrol=preload("res://shore/story/patrol.gd")
const Deep=preload("res://shore/story/tidings.gd")
const Office=preload("res://shore/story/charters.gd")
const Onboard=preload("res://shore/story/onboard.gd")
const Voyage=preload("res://shore/story/voyage.gd")
const Book=preload("res://shore/story/logbook.gd")
const Gear=preload("res://shore/crew/equipment.gd")
const FLAGS=["chart","gallery","wardrobe","manual","arrival","contract","dispatch","replace_shore","radio","outro","tactics","wheels","port","epilogue","letters","airwaves","homebound","vinyl","range_intro","range_end","directory","captain","draft","landfall","reroute","charter_detail","voyage_log"]
var app
var vista
var recital=preload("res://shore/story/recital.gd").new()
var performing=false
var carry=preload("res://shore/crew/loadout.gd").new()
var harbor=preload("res://shore/story/harbor.gd").new()
var crossing=false
var journey={}
var colors=[0,0,0,0,0,0]
var favorite=0
var archive=0
var logged=0
var top=0
var opened=0
var endings=0
var won=[0,0,0,0,0,0]
var fastest=[0,0,0,0,0,0]
var summary={}
var history={}
var custom_level=-1
var return_id="menu"
var last_menu="menu"
var route=0
var variant=0
var home_time=.0
var target=0
var reward=""
var start_time=.0
var medal=""
var boarded=false
var memo=-1
var cycles=0
var progress_data={}
var tuning=0
var unlocked_tutorial=0
var offline=false
var pending={}
var manual_tab=0
var page=0
var last_panel="menu"
var last_letter={}
var ending_id=0
var playing_end=false
var film_position=0.
var film_line=-1
var film_wait=.0
var film_line_span=.0
var film_complete=false
var letter_caller="outro"
var first_watch=false
var replay_age=.0
var archive_duration=.0
var archive_started=false
var dial=[]
var tuner=0
var dial_paused=false
var voice_left=.0
var voice_span=.0
var tuner_repeat=false
var preserve_set=false
var range_best=0
var range_chain=0
var range_rounds=0
var sun_time=1
var target_title=""
var boarding=false
var sailing_patrol=false
var inbox=preload("res://shore/story/inbox.gd").new()
var diving=false
var office=Office.new()
var survey=preload("res://shore/story/register.gd").new()

func init(root):
    app=root
    harbor.app=root
    office.init(root)
    inbox.init(root)


func read(profile):
    recital.read(profile)
    carry.read(profile)
    harbor.read(profile)
    office.read(profile)
    inbox.read(profile)
    survey.read(profile)
    var save=profile.get_value("far_shore","progress",{})
    journey=save.duplicate(true) if Book.valid(save) else {}
    var recent=profile.get_value("far_shore","last_letter",{})
    if Book.valid(recent):last_letter=recent.duplicate(true)
    var next=profile.get_value("far_shore","waiting",{})
    pending=next.duplicate(true) if Book.valid(next) else {}
    for k in ["archive","logged","favorite","opened","endings","cycles","top","unlocked_tutorial","range_best","range_chain","range_rounds","sun_time"]:
        var value=profile.get_value("far_shore",k,0)
        if value is int:set(k,maxi(0,value))
    favorite=carry.resolve(clampi(favorite,0,5))
    sun_time=clampi(sun_time,0,2)
    opened=clampi(opened,0,5)
    archive&=262143
    for k in ["colors","won","fastest"]:
        var data=profile.get_value("far_shore",k,[])
        if data is Array and data.size()==6:
            for i in data.size():
                if data[i] is int:get(k)[i]=clampi(data[i],0,Gear.SKINS.size()-1 if k=="colors" else 2147483646)


func write(profile):
    recital.write(profile)
    carry.write(profile)
    harbor.write(profile)
    office.write(profile)
    inbox.write(profile)
    survey.write(profile)
    profile.set_value("far_shore","progress",journey)
    profile.set_value("far_shore","waiting",pending)
    profile.set_value("far_shore","last_letter",last_letter)
    for k in ["archive","logged","favorite","opened","endings","cycles","top","colors","won","fastest","unlocked_tutorial","range_best","range_chain","range_rounds","sun_time"]:
        profile.set_value("far_shore",k,get(k))


func save_voyage(data):
    if offline:return
    journey=data.duplicate(true)
    opened=maxi(opened,journey.chapter)
    app.write_profile()


func has_memory(k):
    return bool(archive & (1<<k))


func chapter_count(index):
    var n=0
    for i in 3:
        if has_memory(index*3+i):n+=1
    return n


func count_all():
    var count=0
    for i in 18:
        if has_memory(i):count+=1
    return count


func record_memory(k):
    archive|=1<<k
    app.write_profile()


func perks():
    var unlocked=[]
    for i in 6:unlocked.append(chapter_count(i)>=2)
    return unlocked


func available_skin(id):
    return (id==7 and survey.count()==16) or (id==6 and office.completions.max()>0) or id<2 or (id==2 and opened>=1) or (id==3 and count_all()>=4) or (id==4 and cycles>=1) or (id==5 and count_all()>=12)


func can_continue():
    return not journey.is_empty() or not pending.is_empty()


func begin_voyage(data):
    if app.busy:return
    if survey.changed:app.write_profile()
    var next=data.duplicate(true)
    var id=int(next.get("chapter",0))
    if id<0 or id>=Book.NAMES.size():return
    performing=next.get("recital",false)
    crossing=next.get("crossing",false)
    boarding=next.get("bridge",false)
    sailing_patrol=next.get("patrol",false)
    diving=next.get("dive",false)
    target_title="白鹭号" if boarding else (Office.SITES[id] if sailing_patrol else Book.NAMES[id])
    var file="res://shore/maps/%s.gd"%("egret" if boarding else (Office.MAPS[id] if sailing_patrol else Book.MAPS[id]))
    if diving:
        target_title="鲸眠港"
        file="res://shore/maps/whalefall.gd"
    if performing:
        target_title=recital.PLACES[id]
        file="res://shore/maps/%s.gd"%recital.MAPS[id]
    if crossing:
        target_title="逐浪救援"
        file="res://shore/maps/channel.gd"
    if not ResourceLoader.exists(file):
        app.screenshot_note="本章场景文件缺失"
        app.note_time=3.
        return
    app.busy=true
    app.hide_hud=false
    app.next_action="far"
    target=id
    app.sound.stop_voice()
    app.show_state("loading")
    if app.world:
        if app.world.has_method("close_audio"):app.world.close_audio()
        app.world.queue_free()
        app.world=null
    await app.stage(.024,"校准潜水服")
    if not app.kit:app.kit=app.Kit.new()
    app.world=Dance.new() if performing else Crossing.new() if crossing else Deep.new() if diving else (Onboard.new() if boarding else (Patrol.new() if sailing_patrol else Voyage.new()))
    app.add_child(app.world)
    app.world.prepare_campaign(app,app.kit,id)
    await app.stage(.138,"绘制海图")
    var map=app.world.site
    var plan=map.plan()
    for j in plan.size():
        map.call(plan[j])
        await app.stage(.16+.57*(j+1.)/plan.size(),"抵达"+target_title)
    if performing:app.world.dress(next)
    map.finish()
    await app.stage(.807,"接入当地频道")
    app.world.add_pilot()
    await app.stage(.94,"同步个人装备")
    app.sound.cue(app.world.music_id,app.world.place_id)
    app.world.begin(next)
    await app.stage(1.,"抵达"+target_title)
    app.busy=false
    app.focus_game()


func arrive(world):
    var id=world.current_zone
    var time_ms=maxi(1,roundi(world.seconds*1000.))
    won[id]+=1
    if not fastest[id] or fastest[id]>time_ms:fastest[id]=time_ms
    opened=maxi(opened,mini(5,id+1))
    top=maxi(top,world.score)
    summary=world.snapshot()
    if not offline:
        pending=summary.duplicate(true)
        journey={}
    medal=Book.AWARD[id]
    app.write_profile()
    if id<5:
        app.show_state("homebound" if offline else "arrival")
    else:
        app.sound.stop_voice()
        app.show_state("outro")


func apply_mod(i):
    if pending.is_empty():return
    var data=pending.duplicate(true)
    var id=data.chapter
    if id<0 or id>=5:return
    data.mods.append(Book.DRAFTS[id][i])
    data.chapter=id+1
    data.camp=0
    data.previous=float(data.get("previous",0.))+data.time
    data.time=.0
    data.initial_score=data.score
    data.initial_kills=data.kills
    pending={}
    if not offline:save_voyage(data)
    data.opening=true
    begin_voyage(data)


func revisit():
    offline=true
    begin_voyage({"chapter":route,"camp":0,"difficulty":tuning,"slot":favorite,"opening":true})


func new_game(id,challenge):
    app.config.level=challenge
    offline=false
    pending={}
    begin_voyage({"chapter":id,"camp":0,"difficulty":challenge,"slot":favorite,"opening":true})


func play_clip(id):
    var clip_id="vo_"+id
    app.sound.playback.stop()
    if not ResourceLoader.exists("res://audio/%s.ogg"%clip_id):return 3.14
    app.sound.playback.stream=app.sound.clip(clip_id)
    app.sound.playback.pitch_scale=1.
    app.sound.playback.stream_paused=false
    if app.sound.enabled:app.sound.playback.play()
    return app.sound.playback.stream.get_length()


func playback_memory():
    if memo<0 or memo>=Book.MEMORIES.size():return
    replay_age=.0
    archive_duration=play_clip("memory_%02d"%memo)
    archive_started=true


func dispatch_letter(id,record=true):
    if id<0 or id>2:return
    if id==2 and count_all()<18:
        app.screenshot_note="集齐 18 段遗音后，可在档案中重新回信"
        app.note_time=2.31
        return
    if not record and not (endings&(1<<id)) and not (id==2 and count_all()==18 and cycles>0):return
    if record:
        if offline:
            if summary.get("chapter",-1)!=5:return
        else:
            if pending.is_empty() or pending.get("chapter",-1)!=5:return
            summary=pending.duplicate(true)
            journey={}
            pending={}
        last_letter=summary.duplicate(true)
        cycles+=1
    else:
        summary=last_letter.duplicate(true)
    first_watch=(endings&(1<<id))==0
    endings|=1<<id
    ending_id=id
    letter_caller="outro" if record else "letters"
    playing_end=true
    film_position=.0
    film_line=-1
    film_wait=1.56
    film_line_span=.0
    film_complete=false
    app.sound.stop_voice()
    app.sound.playback.stop()
    app.write_profile()
    app.show_state("epilogue")
    if app.testing:print("ANSWER id=",id," record=",record," mask=",endings," cycles=",cycles)


func closing_titles():
    film_complete=true
    playing_end=false
    film_wait=.0
    app.sound.playback.stop()
    app.show_state("epilogue")


func tune_in(play_index=0):
    if won[page]<=0:return
    var prefix=["b","w","l","a","s","z"][page]
    dial.clear()
    for key in Book.RADIO:
        if key.begins_with(prefix):dial.append(key)
    if dial.is_empty():return
    dial.sort()
    app.show_state("airwaves")
    listen_to(play_index)


func listen_to(idx):
    if dial.is_empty():return
    tuner=posmod(idx,dial.size())
    voice_span=play_clip(dial[tuner])+.268
    voice_left=voice_span
    dial_paused=false


func tick_story(dt):
    if app.state=="vista" and vista:vista.tick(dt)
    if app.state=="vinyl" and on_ship():app.world.playtime(dt)
    if app.state=="airwaves" and not dial_paused:
        voice_left=maxf(.0,voice_left-dt)
        if voice_left<=.0:
            if tuner+1<dial.size() or tuner_repeat:listen_to(tuner+1)
            else:dial_paused=true
    if app.state=="radio":
        replay_age+=dt
        if replay_age>=archive_duration:archive_started=false
    if app.state!="epilogue" or not playing_end:return
    film_position+=dt
    film_wait-=dt
    if film_wait>.0:return
    var group=Book.END_RADIO[ending_id]
    if film_line+1==group.size():
        closing_titles()
        return
    film_line+=1
    film_line_span=play_clip(group[film_line])+.37
    if film_line==group.size()-1:film_line_span+=1.81
    film_wait=film_line_span


func in_song():
    return app.world!=null and app.world.expedition and app.world.session_type=="recital"


func on_channel():
    return app.world!=null and app.world.expedition and app.world.session_type=="channel"


func in_bay():
    return app.world!=null and app.world.expedition and app.world.session_type=="dive"


func on_patrol():
    return app.world!=null and app.world.expedition and app.world.session_type=="patrol"


func on_ship():
    return app.world!=null and app.world.expedition and app.world.session_type=="hub"


func harbor_view():
    if on_ship():app.focus_game()
    else:app.home()


func enter(k):
    last_panel=app.state
    if k in ["chart","gallery","wardrobe","manual","radio","port"]:
        return_id=app.state
    if k=="wardrobe":variant=favorite
    if k=="chart":route=opened
    if k=="gallery":page=journey.get("chapter",opened)
    app.show_state(k)


func back():
    if app.state=="vista" and vista:
        vista.action("leave")
        return true
    if recital.back(app):return true
    if carry.close(app):return true
    if harbor.back():return true
    if inbox.back():return true
    if office.back():return true
    var s=app.state
    if s not in FLAGS:return false
    match s:
        "vinyl","directory","range_intro","captain":harbor_view()
        "range_end":
            app.world.stop_range()
            app.focus_game()
        "dispatch":
            if last_menu=="play":app.focus_game()
            else:app.show_state(last_menu)
        "replace_shore":app.show_state("dispatch")
        "arrival","outro","homebound":app.home()
        "airwaves":
            app.sound.playback.stop()
            app.sound.playback.stream_paused=false
            app.show_state("gallery")
            app.ui.selection=9
        "letters":app.show_state("gallery")
        "epilogue":
            if playing_end:closing_titles()
            elif letter_caller=="letters":app.show_state("letters")
            else:app.home()
        "wheels","tactics":app.focus_game()
        "radio":
            app.sound.playback.stop()
            archive_started=false
            app.show_state("gallery")
            app.ui.selection=6+memo%3
        _:
            if on_ship() and s=="wardrobe":app.world.sync_paint()
            if return_id=="play":app.focus_game()
            else:app.show_state(return_id)
    return true


func command(key):
    if not key.begins_with("far."):return false
    var parts=key.split(".")
    var action=parts[1]
    var i=int(parts[2]) if parts.size()>=3 else 0
    if recital.invoke(self,action,i):return true
    if carry.invoke(self,action,i):return true
    if harbor.command(action,i):return true
    if inbox.action(action,i):return true
    if office.command(action,i):return true
    match action:
        "vista":
            if app.state!="menu" or app.world or vista:return true
            vista=preload("res://shore/story/vista.gd").new()
            app.add_child(vista)
            vista.open(app,clampi(i if parts.size()>=3 else 10,0,11),app.flags.has("farfilm"))
        "pan":
            if app.state=="vista" and vista:vista.action(parts[2])
        "omit":
            if app.world and app.world.expedition and app.world.overture:
                app.world.overture.end()
                app.focus_game()
        "sail":
            offline=false
            if not pending.is_empty():
                summary=pending.duplicate(true)
                app.show_state("arrival" if pending.chapter<5 else "outro")
            elif not journey.is_empty():begin_voyage(journey)
            else:command("far.depart.0")
        "board":
            if on_ship():app.focus_game()
            else:begin_voyage({"bridge":true,"chapter":0,"slot":favorite,"difficulty":1})
        "disc":
            if on_ship():app.world.spin(i)
        "flip":
            if on_ship():app.world.side_b()
        "lights":
            if on_ship():app.world.start_range()
        "stop":
            if on_ship():
                app.world.stop_range()
                app.focus_game()
        "lock":
            app.screenshot_note="先完成前面的航程"
            app.note_time=1.8
        "tool":
            variant=i
        "favorite":
            if i not in carry.slots:
                carry.editing=0
                carry.assign(i)
            favorite=i
            app.write_profile()
        "motion":
            if app.ui.studio:app.ui.studio.exercise()
        "skin":
            if available_skin(i):
                colors[variant]=i
                app.write_profile()
            else:
                app.screenshot_note="尚未解锁这个涂装"
                app.note_time=1.26
        "page":
            page=i
        "depart":
            route=i
            last_menu=app.state
            app.show_state("dispatch")
            app.ui.selection=app.config.level
        "level":
            tuning=i
            if can_continue() or (last_menu=="chart" and won[route]>0):app.show_state("replace_shore")
            else:new_game(route,i)
        "visit":revisit()
        "again":
            route=summary.chapter
            tuning=summary.difficulty
            revisit()
        "confirm":new_game(route,tuning)
        "tune":tune_in()
        "seek":listen_to(tuner+i)
        "repeat":tuner_repeat=not tuner_repeat
        "radio_pause":
            if voice_left<=.0:listen_to(0)
            else:
                dial_paused=not dial_paused
                app.sound.playback.stream_paused=dial_paused
        "mod":apply_mod(i)
        "reply":dispatch_letter(i,true)
        "scene":dispatch_letter(i,false)
        "credits":closing_titles()
        "postmark":
            if cycles>0:app.show_state("letters")
        "adjacent":
            if app.state=="radio":
                for step in range(1,19):
                    var id=posmod(memo+step*i,18)
                    if has_memory(id):
                        memo=id
                        page=floori(id/3.)
                        playback_memory()
                        break
        "listen":
            if archive_started:
                archive_started=false
                replay_age=archive_duration
                app.sound.playback.stop()
            else:playback_memory()
        "record":
            if i>=0 and i<Book.MEMORIES.size() and has_memory(i):
                memo=i
                app.show_state("radio")
                playback_memory()
            else:
                app.screenshot_note="线索    /    "+Book.CLUES[i]
                app.note_time=1.93
        "slot":
            if app.world and app.world.expedition:
                app.world.pilot.pick(i)
                app.focus_game()
        _:enter(action)
    return true


func input_event(e):
    if app.state=="vista" and vista:return vista.keys(e)
    if app.state=="wheels" and carry.choose(app,e):return true
    if app.state=="play" and in_song() and app.world.read_press(e):return true
    if app.state in ["directory","voyage_log","deep_guide","pilotage"] and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_M:
        app.focus_game()
        return true
    if app.state not in ["play","wheels","tactics"]:return false
    if not app.world or not app.world.expedition:return false
    if e is InputEventKey and e.pressed and not e.echo:
        var k=e.keycode
        if k==KEY_NONE:k=e.physical_keycode
        if app.state=="play" and (app.world.chapter_ended or app.world.overture):
            if k==KEY_E:app.edges.use=true
            return true
        if on_channel() and app.state=="play":
            if k==KEY_M:
                app.show_state("pilotage")
                return true
            if app.world.sailing:
                if k==KEY_E:app.edges.use=true
                if k==KEY_SPACE:app.edges.jump=true
                if k==KEY_SHIFT:app.edges.dash=true
                if k==KEY_H:app.hide_hud=not app.hide_hud
                return true
        if k in [KEY_TAB,KEY_M]:
            if app.state=="play":
                if in_bay() and k==KEY_M:
                    app.show_state("deep_guide")
                    return true
                if on_patrol() and k==KEY_M:
                    app.show_state("voyage_log")
                    return true
                if on_ship() and k==KEY_M:
                    if not app.world.range_on:app.show_state("directory")
                    return true
                app.show_state("wheels" if k==KEY_TAB else "tactics")
                if k==KEY_TAB:carry.enter_ring(app)
            else:app.focus_game()
            return true
        if k in [KEY_X,KEY_Z] or (k>=KEY_1 and k<=KEY_7):
            var id=carry.number(k-KEY_1) if k>=KEY_1 and k<=KEY_7 else 6
            if app.state=="wheels":
                if id>=0 and not (id==6 and carry.ring_size(app)==carry.count):command("far.petrel" if id==6 else "far.slot."+str(id))
            elif app.state=="play":
                if k==KEY_Z:app.edges.quick=true
                elif id==6:app.edges.blade=true
                elif id>=0:app.edges.slot=id
            return true
        if app.state!="play":return false
        if k==KEY_V:
            app.edges.resonate=true
            return true
        if k==KEY_G:
            app.edges.grapple=true
            return true
        if k==KEY_T:
            app.edges.scout=true
            return true
        if k==KEY_I:
            app.edges.inspect=true
            return true
    if app.state=="play" and e is InputEventMouseButton and e.pressed:
        match e.button_index:
            MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
                app.edges.slot=carry.roll(app.world.pilot,1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
                return true
            MOUSE_BUTTON_XBUTTON2:
                app.edges.blade=true
                return true
            MOUSE_BUTTON_RIGHT:
                if app.world.pilot.wielding():
                    app.edges.alternate=true
                    return true
            MOUSE_BUTTON_MIDDLE:
                app.edges.grapple=true
                return true
    return false
