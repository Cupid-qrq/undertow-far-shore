extends "res://shore/story/voyage.gd"

# The controller dispatches input on the physics boundary. Judge the start of
# the gesture. Let the wing, note and lantern particles meet on its impact.
const Flight=preload("res://shore/world/murmuration.gd")
const Recital=preload("res://shore/story/recital.gd")
const WINDOWS=[.191,.166,.142]
const PERFECT=[.091,.083,.076]
const TONE=["cyan","whitehot","rose"]
var improv=false
var song_time=.0
var period=.5
var cursor=0
var script0=[]
var song_end=.0
var melodic=0
var exact=0
var near=0
var missed=0
var in_line=0
var high=0
var page
var flock
var last_lane=-1
var quality=-1
var message_left=.0
var sign0=""
var delta_ms=0
var held_one=false
var held_two=false
var grade="C"
var initial_mark=0
var final_mark=0
var on_stage=false
var playing_note=-100.
var prev_mix=.0
var elapsed_clock=.0
var burst_list=[]
var pressed=[false,false,false]
var song_started=false
var latency=.0
var peak_drift=.0
var taps0=0
var errors0=0
var cadence0=0
var perfect_streak=0
var best_streak=0


func map_path():
    return Recital.MAPS[melodic]


func prepare_campaign(owner_app,materials,sector):
    session_type="recital"
    melodic=sector
    super(owner_app,materials,sector)
    music_id=Recital.TRACK[melodic]
    place_id=[10,1,11][melodic]
    page=app.atlas.recital


func dress(data):
    improv=data.get("improv",false)
    if improv:return
    flock=Flight.new()
    site.add_child(flock)
    var spot=Vector3(.0,.132,11.26 if melodic!=1 else 14.06)
    site.rest_points[0][0]=spot
    site.rest_points[0][1]=spot+Vector3(.0,2.29,-11.86)
    flock.plan(site,spot)
    site.env.adjustment_enabled=true
    site.env.adjustment_brightness*=1. if melodic==1 else .881
    for a in site.anchors:a.node.visible=false


func store_progress():
    save_banner=.0


func begin(data={},_arena=false):
    super(data,false)
    companion_on=false
    follower.visible=false
    pilot.toggle_blade()
    period=60./Recital.TEMPOS[melodic]
    script0=page.chart(melodic)
    song_end=(Recital.BARS[melodic]+2)*4.*period
    race_pulse=.31
    objective="燕回    /    "+Recital.PIECES[melodic]
    if not improv:
        var fog_lens=CameraAttributesPractical.new()
        fog_lens.dof_blur_far_enabled=app.config.quality>0
        fog_lens.dof_blur_far_distance=6.41
        fog_lens.dof_blur_far_transition=13.49
        fog_lens.dof_blur_amount=.173 if melodic==1 else .136
        pilot.camera.attributes=fog_lens
        retry()
    elif app.testing:print("REHEARSAL OPEN ",melodic)


func retry():
    var home=site.rest_points[0]
    pilot.position=home[0]
    pilot.rig.position=Vector3.ZERO if improv else Vector3(.016,-.047,-.027)
    pilot.velocity=Vector3.ZERO
    pilot.aim_at(home[1])
    pilot.rotation.y=pilot.yaw
    pilot.aim_camera(.001)
    app.bindings.ads=false
    if not pilot.wielding():pilot.toggle_blade()
    elif not improv:pilot.rig.petrel.draw_now(pilot)
    song_time=.0
    elapsed_clock=.0
    cursor=0
    seconds=.0
    exact=0
    near=0
    missed=0
    in_line=0
    high=0
    score=0
    message_left=.0
    quality=-1
    last_lane=-1
    held_one=false
    held_two=false
    pressed.fill(false)
    on_stage=true
    song_started=false
    burst_list.clear()
    peak_drift=.0
    prev_mix=.0
    playing_note=-100.
    taps0=0
    errors0=0
    perfect_streak=0
    best_streak=0
    cadence0=-1
    initial_mark=page.best[melodic]
    latency=AudioServer.get_output_latency()
    if flock:flock.refresh()
    if app.testing:print("RECITAL OPEN ",melodic," notes=",script0.size()," period=",period," lag=",page.delay," latency=",latency)
    if app.sound.enabled:app.sound.restart_cue(music_id,place_id)


func read_press(e):
    if improv:
        if e is InputEventKey and e.pressed and not e.echo:
            if e.keycode==KEY_M:
                app.show_state("pause")
                return true
            if e.keycode==KEY_T:
                retry()
                return true
        return false
    if e is InputEventMouseButton and e.pressed:
        match e.button_index:
            MOUSE_BUTTON_LEFT:pressed[0]=true
            MOUSE_BUTTON_RIGHT:pressed[1]=true
            MOUSE_BUTTON_XBUTTON2:pressed[2]=true
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_Q:pressed[0]=true
            KEY_E:pressed[1]=true
            KEY_X,KEY_7:pressed[2]=true
            KEY_T:retry()
            KEY_I,KEY_R:pilot.rig.petrel.inspect()
            KEY_H:app.hide_hud=not app.hide_hud
    return true


func clock_step(dt):
    # In recordings, time is frame-locked. In live play follow the audio
    # hardware and compensate for output latency. Smooth the mixer block clock.
    var field=app.sound
    elapsed_clock+=dt
    var source=elapsed_clock
    if field.enabled and (not app.testing or app.flags.has("livemix")) and field.scene==music_id:
        var stream=field.decks[field.live][0]
        var t=stream.get_playback_position()
        if stream.playing and not stream.stream_paused and t>.001:
            var block=t+clampf(AudioServer.get_time_since_last_mix(),.0,.052)
            var music=maxf(.0,block-latency)
            if not song_started:
                song_started=true
                elapsed_clock=music
            else:
                # Several physics ticks may run before the mixer hands us
                # another block. Never jump across a judgement window.
                var error=music-elapsed_clock
                var adjust=clampf(error*(1.-exp(-dt*4.17)),-.43*dt,1.65*dt)
                elapsed_clock+=adjust
            peak_drift=maxf(peak_drift,absf(elapsed_clock-music))
            source=elapsed_clock
            prev_mix=block
    song_time=source-.001*page.delay


func step_notes(dt):
    while cursor<script0.size() and song_time-script0[cursor].at>WINDOWS[melodic]:
        var overdue=script0[cursor]
        missed+=1
        in_line=0
        perfect_streak=0
        last_lane=overdue.key
        quality=0
        sign0="错过"
        message_left=.36
        cursor+=1
    for n in 3:
        if not pressed[n]:continue
        perform(n)
    pressed.fill(false)
    for j in range(burst_list.size()-1,-1,-1):
        var b=burst_list[j]
        b[0]-=dt
        if b[0]>.0:continue
        var k=b[1]
        var at0=flock.perch(k)
        flock.sweep(k,b[2],b[3])
        fx.ring(at0,.553,"song%d"%k,.186,Vector3.BACK)
        fx.spark(at0,Vector3.BACK,11,TONE[k],.383)
        fx.shine(at0,TONE[k],.46,2.561)
        burst_list.remove_at(j)
    if song_time>=song_end-.116:finish_song()


func perform(k):
    if song_time-playing_note<.113:return
    var petrel=pilot.rig.petrel
    taps0+=1
    playing_note=song_time
    if k==2:petrel.draw_now(pilot)
    elif k==1:petrel.strike(3)
    else:petrel.strike((petrel.chain+1)%3)
    if cursor>=script0.size():return
    var target=script0[cursor]
    var gap=song_time-target.at
    if absf(gap)>WINDOWS[melodic]:
        if cursor>0 or gap>-.62:
            quality=0
            last_lane=k
            message_left=.26
            sign0="稍早"
            if cursor>0:
                errors0+=1
                in_line=0
                perfect_streak=0
        return
    if k!=target.key:
        missed+=1
        in_line=0
        perfect_streak=0
        last_lane=target.key
        quality=0
        message_left=.347
        sign0="换手"
        cursor+=1
        return
    var center0=absf(gap)<PERFECT[melodic]
    exact+=int(center0)
    near+=int(not center0)
    perfect_streak=perfect_streak+1 if center0 else 0
    best_streak=maxi(best_streak,perfect_streak)
    quality=2 if center0 else 1
    last_lane=k
    in_line+=1
    high=maxi(high,in_line)
    score+=roundi((1012 if center0 else 618)*(1.+minf(.5,.025*(in_line-1))))
    message_left=.382
    delta_ms=roundi(gap*1000.)
    sign0="合拍" if center0 else ("稍快" if gap<.0 else "稍慢")
    burst_list.append([[.104,.186,.182][k],k,cursor,center0])
    cursor+=1
    sfx("petrel_catch",-9. if center0 else -13.,1.236+.087*(in_line%4))
    if in_line%16==0:sfx("align",-8.,1.13)
    app.pad.rumble(.046,.31 if center0 else .126,.061)


func finish_song():
    if not on_stage:return
    on_stage=false
    var total=script0.size()
    final_mark=roundi(clampf((exact+near*.673-.12*errors0)/maxf(total,1.),.0,1.)*10000.)
    grade="SS" if exact==total and errors0==0 else "S" if final_mark>=9100 else "A" if final_mark>=7930 else "B" if final_mark>=6100 else "C"
    page.played[melodic]+=1
    page.best[melodic]=maxi(page.best[melodic],score)
    page.chain[melodic]=maxi(page.chain[melodic],high)
    page.perfect[melodic]=maxi(page.perfect[melodic],final_mark)
    sfx("postmark",-2.)
    app.write_profile()
    app.show_state("coda")
    if app.testing:print("RESULT ",grade," all=",total," top=",exact," good=",near," miss=",missed," extra=",errors0," score=",score," best=",high," error=",peak_drift)


func tick(dt,cmd):
    if busy:return
    if improv:
        cmd.pulse=false
        gravity_step(dt)
        combat_tick(dt,cmd)
        if pilot.position.y< -2.1 or pilot.position.length()>41.:retry()
        return
    if not on_stage:return
    if cmd.get("blade",false):pressed[2]=true
    if app.pad_mode:
        var left0=app.pad.trigger>.36
        var right0=app.pad.ads>.37
        if left0 and not held_one:pressed[0]=true
        if right0 and not held_two:pressed[1]=true
        held_one=left0
        held_two=right0
    for k in ["aim","shoot","tap","reload","rise","jump","parry","dash","slide","duck","grapple","blade","quick","pulse","use","inspect","resonate"]:
        cmd[k]=false
    cmd.slot=-1
    cmd.move=Vector2.ZERO
    pilot.position=site.rest_points[0][0]
    pilot.velocity=Vector3.ZERO
    pilot.pitch=.052
    pilot.yaw=.0
    pilot.rotation.y=.0
    message_left=maxf(.0,message_left-dt)
    clock_step(dt)
    race_pulse=clampf(.39+.51*smoothstep(5.,21.,song_time)+.09*minf(1.,in_line/12.),.0,1.)
    step_notes(dt)
    if not on_stage:return
    flock.bound(self,dt)
    var i=floori(song_time/period)
    if i>=0 and i!=cadence0:
        if app.flags.has("livemix") and i%8==0:print("LIVE SONG ",i," clock=",song_time," audio=",prev_mix," drift=",peak_drift)
        cadence0=i
        if i<8:sfx("ready",-10.4 if i<4 else -8.3,.97 if i%4 else 1.22)
    combat_tick(dt,cmd)
