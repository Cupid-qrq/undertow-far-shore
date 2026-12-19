extends RefCounted

var h
var app
var done=false
var checking=false
var snapshot={}
var marks={}
var seen={}
var elapsed=.0
var booted=false
var last=-1
var resets=0
var index=0
var underway=false
var stage=0
var test_helm=false
var time_on_shore=.0


func start(helm):
    h=helm
    app=h.app
    app.profile_path=h.result_dir.path_join("passage.cfg")
    snapshot={"chapter":4,"difficulty":1,"camp":2,"score":41700,"time":319.21}
    app.atlas.journey=snapshot.duplicate(true)
    await h.wait_frames(9)
    app.command("far.port")
    await h.panel("waters",17)
    app.command("far.convoy")
    await h.panel("rescue",35)
    if app.state!="convoy":
        h.fail("no briefing")
        return
    app.atlas.favorite=h.hand
    if h.camp>0:
        app.atlas.begin_voyage({"chapter":0,"camp":h.camp,"slot":h.hand,"difficulty":app.config.level,"crossing":true})
    else:app.command("far.convoy_level."+str(app.config.level))
    booted=true


func shoot(key):
    if seen.has(key) or not h.flags.has("farlook"):return
    seen[key]=true
    h.capture(key)


func tick(dt):
    if done or checking or not booted:return
    if app.state=="play":
        elapsed+=dt
        if elapsed>750.:
            h.fail("rescue time limit")
            return
        var w=app.world
        if last!=w.camp:
            last=w.camp
            print("CHECKPOINT ",last," actual=",w.pilot.position," sailing=",w.sailing)
            if not app.atlas.on_channel() or app.atlas.harbor.pending.get("camp",-1)!=last:
                h.fail("crossing save")
                return
        if w.sailing:
            var p=w.distance/w.finish_d
            for j in [1,7,18,27,44,49,61,69,78,86,95]:
                if p*100.>j:shoot("sea%d_%02d"%[w.stretch,j])
            if not test_helm and p>.13 and not h.flags.has("farfilm"):
                test_helm=true
                test_controls(w)
        elif w.chapter_ended:
            if w.chapter_complete>2.61:shoot("vessel")
            if w.chapter_complete>10.93:shoot("home")
        elif h.flags.has("restore") and resets==0 and w.camp==1:
            resets=1
            verify_restore(w)
    if app.state=="beacons":
        done=true
        settle()


func test_controls(w):
    checking=true
    h.ui_key(KEY_M)
    await h.panel("routes",11)
    if app.state!="pilotage":
        h.fail("chart missing")
        return
    h.ui_key(KEY_M)
    h.ui_key(KEY_ESCAPE)
    var distance=w.distance
    await h.panel("halt",13)
    if app.state!="pause" or w.distance!=distance:
        h.fail("helm pause")
        return
    h.ui_key(KEY_ESCAPE)
    checking=false


func verify_restore(w):
    checking=true
    var have=w.rings
    app.home()
    await h.wait_frames(6)
    app.atlas.harbor.pending={}
    app.atlas.journey={}
    app.profile=ConfigFile.new()
    app.read_profile()
    if app.atlas.journey!=snapshot or app.atlas.harbor.pending.get("lights",-1)!=have:
        h.fail("convoy disk restore")
        return
    app.command("far.convoy")
    app.command("far.convoy_level.1")
    await h.panel("replace",16)
    if app.state!="relaunch":
        h.fail("replacement prompt")
        return
    h.ui_key(KEY_ESCAPE)
    app.command("far.convoy_resume")
    while app.busy:await h.wait_frames(2)
    if app.world.camp!=1 or app.world.rings!=have or app.world.sailing:
        h.fail("losing position after mooring")
        return
    print("RESCUE RESTORED ",app.world.camp," ",have)
    h.last_task=-1
    checking=false


func settle():
    await h.panel("mission",49)
    var log0=app.atlas.harbor
    if log0.rounds!=1 or log0.best<=0 or not log0.pending.is_empty() or app.atlas.journey!=snapshot:
        h.fail("rescue completion")
        return
    if h.camp==0 and not h.flags.has("hull") and (log0.last.hits<17 or log0.last.bumps>0):
        h.fail("avoidance")
        return
    if h.flags.has("restore") and resets!=1:
        h.fail("no restore path")
        return
    if h.flags.has("hull") and log0.last.bumps<1:
        h.fail("never scraped")
        return
    if h.flags.has("casualty") and h.restart<1:
        h.fail("missed defeat")
        return
    h.ui_key(KEY_ESCAPE)
    await h.wait_frames(4)
    if app.state!="menu" or app.world:
        h.fail("rescue cleanup")
        return
    print("CHANNEL PASS ",log0.last," retry=",h.restart)
    app.quit_clean()


func drive(cmd,_dt):
    var w=app.world
    if w.motion_t<.81:return
    var d=w.distance
    var angle0=w.angle0
    var speed=maxf(w.travel_speed,17.)
    var beyond=w.site.center_at(w.stretch,d+speed*.514)
    var offset=beyond-w.lateral
    var bearing=clampf(offset/(speed*.47)-angle0*.29,-.86,.86)
    cmd.move.y=-1.
    cmd.move.x=clampf(bearing/.839,-1.,1.)
    if h.flags.has("hull") and w.stretch==0 and d<181.:cmd.move.x=1.
    if w.battery>.396 and w.turbo<.01 and d>44. and w.finish_d-d>217.:cmd.dash=true
    var percent=d/w.finish_d
    var view=percent<.355 or percent>.634
    if w.chase!=view:cmd.jump=true
