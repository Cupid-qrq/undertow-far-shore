extends RefCounted

var h
var app
var w
var title=0
var status0=0
var next_note=0
var finished=false
var action0=-1
var began=false
var stamp={}
var relax=false
var fail_run=false
var baseline={}


func start(qa):
    h=qa
    app=h.app
    app.profile_path=h.result_dir.path_join("song%d.cfg"%h.level)
    baseline={"chapter":2,"difficulty":1,"camp":1,"score":8100,"time":211.}
    app.atlas.journey=baseline.duplicate()
    title=h.level
    relax=h.flags.has("free")
    fail_run=h.flags.has("slip")
    if h.flags.has("panel"):
        await h.panel("overture",90)
        app.command("far.wardrobe")
        await h.panel("forge",45)
        app.command("far.outfit")
        await h.panel("fitting",43)
        app.command("far.recital")
        await h.panel("stage",39)
        h.ui_key(KEY_ESCAPE)
        if app.state!="outfit":h.fail("return outfit")
        h.ui_key(KEY_ESCAPE)
        if app.state!="wardrobe":h.fail("return counter")
        app.home()
    if h.flags.has("farfilm"):
        app.command("far.recital")
        app.command("far.meet."+str(title))
    else:
        app.command("far.recital")
        await h.wait_frames(17)
        if app.state!="recital":h.fail("concert menu")
        for j in 3:
            app.ui.selection=j
            await h.panel("song%d"%j,21)
        app.command("far.delay.10")
        if app.atlas.recital.delay!=10:h.fail("offset")
        app.command("far.delay.0")
        app.command(("far.sketch." if relax else "far.meet.")+str(title))
    while app.busy:await h.wait_frames(2)
    w=app.world
    if not w or not w.pilot.wielding() or not app.atlas.in_song():h.fail("instrument")
    began=true
    if h.flags.has("panel"):
        await h.wait_frames(37)
        h.ui_key(KEY_ESCAPE)
        var timing=w.song_time
        await h.panel("break",22)
        if app.state!="pause" or absf(w.song_time-timing)>.001:
            h.fail("song pause")
            return
        h.ui_key(KEY_ESCAPE)
        h.ui_key(KEY_T)
        if w.song_time>.003:h.fail("song retry")


func step(dt):
    if not began or finished or app.exiting:return
    if app.state=="coda":
        finished=true
        complete()
        return
    if app.state!="play":return
    if h.flags.has("farlook"):
        var frames=[1.212,2.81,3.625,4.097,4.139,4.343,4.414,4.51,4.613,5.054,6.743,7.136,8.352,8.569,9.24,11.71,13.1,15.119,22.87,26.904]
        for j in frames.size():
            if w.seconds>frames[j] and not stamp.has(j):
                stamp[j]=true
                h.capture("hit%02d"%j)
                break
    if relax and w.seconds>6.:
        finished=true
        if not w.pilot.wielding() or w.pilot.rig.petrel.clicks<1 or w.pilot.position.z>13. or app.atlas.recital.played[title]!=0:
            h.fail("free stage")
            return
        h.ui_key(KEY_TAB)
        await h.panel("outfitwheel",17)
        if app.state!="wheels":h.fail("sketch wheel")
        h.ui_key(KEY_ESCAPE)
        if app.state!="play":h.fail("back sketch")
        h.ui_key(KEY_M)
        await h.panel("stop",13)
        app.command("far.return_score")
        await h.panel("returnstage",22)
        if app.state!="recital" or app.world!=null or app.atlas.journey!=baseline:
            h.fail("lost checkpoint")
            return
        print("PAPER PASS practice")
        app.quit_clean()


func complete():
    var n=w.script0.size()
    if w.missed+w.near+w.exact!=n or (not fail_run and (w.grade!="SS" or w.high!=n)) or (fail_run and (w.missed<2 or w.near<1 or w.errors0<1 or w.high>=n)):
        h.fail("performer "+str([w.missed,w.near,w.exact,w.errors0,n]))
        return
    if app.atlas.journey!=baseline or app.world.shots!=0 or not w.pilot.wielding():
        h.fail("playthrough overwritten")
        return
    await h.panel("coda",36)
    var value=w.score
    app.atlas.recital.best[title]=0
    app.read_profile()
    if app.atlas.recital.best[title]!=value or app.atlas.recital.chain[title]!=w.high or app.atlas.journey!=baseline:
        h.fail("song save")
        return
    app.command("restart")
    await h.wait_frames(27)
    if app.state!="play" or w.cursor!=0 or w.score!=0:
        h.fail("reprise")
        return
    app.command("far.return_score")
    await h.panel("reprise",22)
    h.ui_key(KEY_ESCAPE)
    if app.state!="menu" or app.world!=null:h.fail("repertoire exit")
    print("PAPER PASS show=",title," notes=",n," scoring=",value)
    app.quit_clean()


func mouse(button):
    var e=InputEventMouseButton.new()
    e.button_index=button
    e.pressed=true
    app.route_input(e)
    e=e.duplicate()
    e.pressed=false
    app.route_input(e)


func drive(cmd,dt):
    if not began or app.exiting or finished:return
    if relax:
        cmd.move.y=-1. if w.seconds<2. else .0
        if w.seconds>.71 and w.seconds<1.81:cmd.shoot=true
        if w.seconds>2.5 and status0<1:
            h.ui_key(KEY_X)
            status0+=1
        elif w.seconds>3.61 and status0==1:
            h.ui_key(KEY_X)
            status0+=1
        return
    if next_note>=w.script0.size():return
    var note=w.script0[next_note]
    var k=note.key
    if action0==6 and w.song_time>w.script0[6].at+.286:
        mouse(MOUSE_BUTTON_LEFT)
        action0=-1
    if w.song_time+dt<note.at+(.12 if fail_run and next_note==2 else .0):return
    var j=next_note
    next_note+=1
    if fail_run:
        if j==1:return
        if j==4:k=(k+1)%3
        if j==6:action0=j
    if k==0:mouse(MOUSE_BUTTON_LEFT)
    elif k==1:mouse(MOUSE_BUTTON_RIGHT)
    else:h.ui_key(KEY_X)
