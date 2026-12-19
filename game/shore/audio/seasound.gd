extends "res://src/mixer.gd"

# Keep both music stems on one sample clock. Two banks let a score fade across
# chapter boundaries without resetting ambience or overlapping the old dialogue.
var decks=[]
var live=0
var scene=-1
var place=-1
var pressure=.0
var hold=.0
var duck=.0
var surround=1.
var still=false
var audio_test=-1.
var book=false
var isolated=false
var radio_gain=.0
var drum_gain=.0
var climate_gain=.0
var legacy=false


func init(settings):
    super(settings)
    for x in lanes.values():
        x.stop()
    for i in 2:
        var p=AudioStreamPlayer.new()
        var q=AudioStreamPlayer.new()
        add_child(p)
        add_child(q)
        p.volume_db=-80.
        q.volume_db=-80.
        decks.append([p,q])
    if enabled:cue(6,6)


func begin():
    legacy=true
    for key in ["room","ocean"]:
        if enabled and not lanes[key].playing:lanes[key].play()
    super()


func restart_cue(track,ambience):
    scene=-1
    cue(track,ambience)


func loop_clip(key):
    var s=clip(key)
    s.loop=true
    return s


func cue(track,ambience):
    if not enabled or (scene==track and place==ambience):return
    live=1-live
    scene=track
    place=ambience
    pressure=.0
    hold=.0
    var bank=decks[live]
    var group=AudioStreamSynchronized.new()
    var one_track=scene in [6,7]
    group.stream_count=1 if one_track else 2
    group.set_sync_stream(0,loop_clip("coast_%d"%scene))
    if not one_track:
        group.set_sync_stream(1,loop_clip("tide_%d"%scene))
        group.set_sync_stream_volume(1,-80.)
    for x in bank:
        x.stream_paused=false
        x.stop()
        x.volume_db=-80.
    bank[0].stream=group
    bank[1].stream=loop_clip("place_%d"%place)
    bank[0].play()
    bank[1].play()


func smooth(p,level,speed,dt):
    var gain=db_to_linear(p.volume_db)
    p.volume_db=db(lerpf(gain,level,1.-exp(-speed*dt)))


func fade_banks(dt,muted=false):
    for i in 2:
        if not muted and i==live:continue
        for track in decks[i]:
            if track.playing:
                smooth(track,.0,2.84,dt)
                if track.volume_db< -65.:track.stop()


func hush_world(quiet):
    if paused==quiet:return
    paused=quiet
    radio.stream_paused=quiet
    coda.stream_paused=quiet
    for v in spatial:
        if v.playing:v.stream_paused=quiet


func stop_voice():
    super()
    for v in spatial:
        v.stop()
        v.stream_paused=false
    radio.stream_paused=false
    coda.stream_paused=false
    paused=false


func update(dt,state,world):
    if not enabled:return
    var has_field=world!=null and world.pilot!=null
    if has_field and not world.expedition:
        if not legacy:begin()
        scene=-1
        fade_banks(dt,true)
        super(dt,state,world)
        return
    if legacy:
        for x in lanes.values():
            if x.playing:
                smooth(x,.0,4.3,dt)
                if x.volume_db< -63.:x.stop()
        legacy=false
        for x in lanes.values():
            if x.playing:legacy=true
    var next=6
    var climate=6
    var alarm=.0
    var perspective=1.
    var ending=state in ["outro","epilogue","letters"]
    var theater=state in ["radio","airwaves","stamps"]
    var in_run=has_field and state in ["play","photo","pause","down","tactics","wheels","manual","settings","arrival","homebound","vinyl","directory","range_end","range_intro","voyage_log","draft","landfall","survey","deep_guide","homeward","pilotage","beacons","outfit","coda"]
    var quiet=has_field and state not in ["play","vinyl"]
    hush_world(quiet)
    if in_run:
        next=world.music_id
        climate=world.place_id
        var n=world.foes.size()
        if n:alarm=clampf(.437+n*.142,.0,.93)
        if world.boss_unit:alarm=1.
        if world.race_pulse>.0:alarm=maxf(alarm,world.race_pulse)
        if world.task.get("kind","")=="gates":alarm=.854
        if world.pilot.surge>.0:alarm*=.53
        if world.chapter_ended:alarm=.0
        if climate==2 and world.pilot.position.z> -27.:perspective=.54
        if climate==4:
            perspective=lerpf(1.,.4,float(world.warming))
        if climate==1 and world.task.get("kind","")=="reel":perspective=.41
    elif state=="vista" and get_parent().atlas.vista:
        var v=get_parent().atlas.vista
        next=v.score
        climate=v.zone
        alarm=v.pressure
    elif ending or theater:
        next=7
        climate=7 if ending else 6
    if audio_test>=0.:
        next=2
        climate=2
        alarm=audio_test
    if state!="loading":cue(next,climate)
    if alarm>.1:hold=.85
    else:hold=maxf(.0,hold-dt)
    if hold>.0 and alarm<=.1:alarm=pressure*.984
    pressure=lerpf(pressure,alarm,1.-exp(-dt*(3.26 if alarm>pressure else 1.17)))
    var speaking=talking()
    var balance=config.get("mix",0)
    duck=lerpf(duck,1. if speaking else .0,1.-exp(-dt*(17.8 if speaking else 2.16)))
    var music_level=1. if not quiet or ending else .492
    var bed_level=1. if not quiet or ending else .483
    if state=="loading":music_level=.39
    if state=="vinyl":music_level=1.37
    if state in ["arrival","homebound","draft","landfall","range_end"]:music_level=.853
    if theater:music_level=.314
    if state=="vinyl":bed_level=.28
    if state=="down":music_level=.18
    var volume=config.music*(1.-duck*[.54,.751,.64][balance])*music_level
    var fx_level=config.fx*(1.-duck*[.35,.58,.47][balance])*bed_level
    var bank=decks[live]
    var suspended=has_field and world.session_type=="recital" and state not in ["play","coda","loading"]
    if bank[0].stream_paused!=suspended:bank[0].stream_paused=suspended
    var sync=bank[0].stream
    if sync:
        # Gains are relative to the combined score. Slow ramps preserve meter.
        radio_gain=1.-.336*pressure
        drum_gain=pressure*1.058
        sync.set_sync_stream_volume(0,db(radio_gain))
        if sync.stream_count>1:sync.set_sync_stream_volume(1,db(drum_gain))
    surround=lerpf(surround,perspective,1.-exp(-dt*3.6))
    climate_gain=surround*fx_level*(.194 if in_run else .118)
    smooth(bank[0],volume*(.701 if in_run else .777),3.9 if duck<.2 else 9.,dt)
    smooth(bank[1],climate_gain,2.26,dt)
    fade_banks(dt)


func release():
    for bank in decks:
        for p in bank:
            p.stream_paused=false
            p.stop()
            p.stream=null
    super()
