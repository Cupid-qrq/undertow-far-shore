extends RefCounted
# A first-person walking tour. Steps write steering, view and use input. Scenes
# may only be entered when the real player's proximity prompt is available.
var helm
var app
var legs=[]
var stage=-1
var hold=true
var saved={}
var waiting=.0
var one_at=-1
var retry=false
var recent=.0
var steps=0
var clock=.0
var tools=[0,0,0,0,0,0]
var accurate=.0
var elapsed=.0
var current_deck=0.
var selected=-1
var watch=0


func setup(driver):
    helm=driver
    app=helm.app
    if helm.flags.has("wall"):app.atlas.archive=262143
    if helm.flags.has("night"):app.atlas.sun_time=2
    app.profile_path=helm.result_dir.path_join("boat-test.cfg")
    app.atlas.range_best=50
    app.atlas.journey={"chapter":2,"camp":2,"difficulty":1,"score":46911,"mods":[6,5]}
    saved=app.atlas.journey.duplicate(true)
    legs=[
        [0.,8.8,-1,"deck"],[.0,4.7],[.0,1.7,-1,"saloon"],[.0,-2.51,0,"map"],
        [2.831,-2.02],[2.913,-3.814,3,"fitting"],[2.787,-1.01],[.04,-.94],[-2.68,-.891],
        [-2.936,-4.995,1,"vinyl"],[-2.65,-7.08],[-2.98,-8.48,2,"wireless"],[-1.,-8.376],
        [.0,-12.86],[.0,-21.77,-1,"fore"],[.0,-27.92,10,"whale"],
        [.0,-13.101],[.0,-9.331],[2.68,-8.], [2.76,-5.88],[2.737,-1.82],[.06,.0],
        [.0,5.91],[.0,14.18],[3.781,14.98],[3.782,7.71],[3.751,3.136],[.0,2.117],
        [.0,-2.61,-1,"helm"],[.0,-7.09,6,"steer"],[-1.09,-7.859,7,"weather"],
        [.0,-4.31],[.0,1.91],[-3.817,1.841],[-3.777,6.3],[-3.787,14.42],
        [-.01,14.783],[2.362,14.617,9,"range"]
    ]
    if helm.flags.has("lookout"):
        legs=[[.0,8.77],[.0,2.27],[2.74,.17],[2.776,-7.262],[.0,-8.117],[.0,-19.1],[.0,-27.91,10,"whale"]]
    if helm.flags.has("only-range"):
        legs=[[.0,8.72],[.0,14.1],[2.51,14.6,9,"range"]]
    if helm.flags.has("bridge"):
        legs=[[.0,8.72],[.0,14.18],[3.76,14.99],[3.77,4.04],[3.41,2.296],[.02,2.091],[.03,-4.4,-1,"helm"],[1.26,-7.39,8,"bridge"]]
    await helm.panel("start",33)
    app.command("far.board")
    for n in range(980):
        await helm.wait_frames(1)
        if app.state=="play":break
    if not app.atlas.on_ship() or app.busy:
        helm.fail("ship not ready")
        return
    stage=0
    hold=false


func drive(cmd,dt):
    if hold or app.state!="play":return
    var w=app.world
    var p=w.pilot
    elapsed+=dt
    if w.range_on:
        targets(w,p,cmd,dt)
        return
    if w.sightseeing>.0:return
    if stage<0 or stage>=legs.size():return
    clock+=dt
    if clock>7.:
        helm.fail("deck stage %d station %d"%( [stage,w.current_station] ))
        hold=true
        return
    var entry=legs[stage]
    var dest=Vector3(entry[0],p.position.y,entry[1])
    var distance=p.position.distance_to(dest)
    if distance>.264:
        helm.steer(w,cmd,dest,clampf(distance*1.6,.18,1.))
        recent=.0
        return
    if entry.size()<3:
        advance()
        return
    var i=entry[2]
    var key=entry[3]
    if i>=0:p.aim_at(w.site.stations[i][1])
    else:p.aim_at(p.position+Vector3(0.,1.23,-11.))
    recent+=dt
    if recent<.23:return
    if i>=0 and w.current_station!=i:
        if recent>1.:
            helm.fail("station mismatch "+key+" "+str(w.current_station))
            hold=true
        return
    hold=true
    stop(key,w,p,i)


func advance():
    print("DECK ",stage," ",legs[stage]," position=",app.world.pilot.position)
    hold=false
    recent=.0
    clock=.0
    stage+=1


func stop(key,w,p,i):
    if key!="range":await helm.panel(key,18)
    if i>=0:
        helm.ui_key(KEY_E)
        await helm.wait_frames(9)
    match key:
        "deck":
            helm.ui_key(KEY_M)
            await helm.panel("layout",24)
            helm.ui_key(KEY_M)
        "map":
            if app.state!="chart":
                helm.fail("map")
                return
            app.go_back()
        "fitting":
            if app.state!="wardrobe":
                helm.fail("weapon rack")
                return
            app.command("far.tool.4")
            app.command("far.skin.1")
            app.command("far.favorite.4")
            await helm.panel("kit",43)
            app.go_back()
            if p.selected!=4:
                helm.fail("refit")
                return
        "vinyl":
            if app.state!="vinyl":
                helm.fail("deck record")
                return
            app.command("far.disc.1")
            app.command("far.flip")
            await helm.panel("jacket",57)
            if not w.listening or w.music_id!=1 or not w.record_mix:
                helm.fail("disc state")
                return
            if helm.flags.has("wall"):
                for id in w.RECORDS:
                    app.command("far.disc."+str(id))
                    await helm.wait_frames(6)
                    if w.vinyl_id!=id or not w.listening:
                        helm.fail("disc play "+str(id))
                        return
                    if app.sound.enabled and app.sound.scene!=id:
                        helm.fail("disc channel "+str(id))
                        return
                print("PLAYER PASS titles=",w.RECORDS.size())
                await helm.panel("final_disc",28)
            app.go_back()
        "wireless":
            if app.state!="gallery":
                helm.fail("ship gallery")
                return
            await helm.panel("memories",26)
            app.go_back()
        "whale":
            if w.sightseeing<=.0:
                helm.fail("whale")
                return
            await helm.panel("watch",163)
            await helm.panel("song",111)
            if helm.flags.has("lookout"):
                await helm.panel("pod",152)
                await helm.panel("exit",181)
                await helm.panel("aerial",326)
                await helm.panel("wake",342)
                helm.ui_key(KEY_E)
                await helm.wait_frames(14)
                if w.sightseeing>.0:helm.fail("whale skip")
                else:
                    print("POD PASS")
                    app.quit_clean()
                return
            helm.ui_key(KEY_E)
        "weather":
            await helm.panel("moonlight",61)
            helm.ui_key(KEY_E)
            await helm.panel("daylight",49)
            if app.atlas.sun_time!=0:
                helm.fail("time of day")
                return
        "steer":
            if app.state=="loading":
                helm.fail("resume overwrote trip")
                return
            if app.state!="play":app.go_back()
        "range":
            if app.state!="range_intro":
                helm.fail("cannot open trial")
                return
            await helm.panel("range-info",41)
            app.command("far.lights")
        "bridge":
            if app.state!="contract":
                helm.fail("patrol console")
                return
            app.go_back()
            await helm.wait_frames(8)
            if app.state!="play":
                helm.fail("patrol exit")
                return
            print("PATROL CONSOLE PASS")
            app.quit_clean()
            return
    await helm.wait_frames(7)
    if app.state!="play":
        helm.fail("lost deck "+key)
        return
    advance()


func targets(w,p,cmd,dt):
    if w.prep>.0:return
    var time=w.RANGE-w.left
    var target=null
    var delta=INF
    for a in w.targets_live:
        if not a.ready:continue
        var offset=-p.camera.global_basis.z
        var q=a.slot[0].position-p.camera.global_position
        var d=q.normalized().distance_to(offset)
        if d<delta:
            delta=d
            target=a
    if target:
        p.aim_at(target.slot[0].position)
        if p.vent<=.0 and delta<.041:
            cmd.shoot=true
            cmd.tap=true
            tools[p.selected]+=1
    cmd.slot=clampi(floori(time/7.41),0,5)
    if helm.flags.has("farlook") and time>5.31+7.41*watch and watch<6:
        helm.capture("trial%d"%watch)
        watch+=1


func process(dt):
    if app.exiting:return
    waiting+=dt
    if waiting>159.:
        helm.fail("tour deadline")
        return
    if app.state=="range_end" and not retry:
        retry=true
        grade()


func grade():
    var w=app.world
    await helm.panel("score",43)
    if w.points<2100 or w.on_target<13 or app.atlas.range_best!=w.points or tools.min()<=0:
        helm.fail("range scoring")
        return
    var points=w.points
    app.command("far.lights")
    await helm.wait_frames(28)
    if not w.range_on or w.points>0 or app.atlas.range_best!=points:
        helm.fail("range restart")
        return
    app.go_back()
    app.command("far.stop")
    app.home()
    await helm.wait_frames(5)
    app.atlas.range_best=0
    app.atlas.journey={}
    app.read_profile()
    if app.atlas.range_best!=points or app.atlas.journey!=saved or app.state!="menu":
        helm.fail("range persistence")
        return
    print("EGRET PASS stations=",stage," tool_use=",tools," best=",points," archive=",app.atlas.archive," prior=",saved)
    app.quit_clean()
