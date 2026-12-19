extends RefCounted

const UP=Vector3.UP
var app
var h
var elapsed=.0
var wait=.0
var count=0
var active=false
var visiting=false
var level=0
var pause_menu=false
var last=""
var step_at=0.
var first=true
var in_camp=-1
var visited=[]
var office
var order=[0,1,2]
var first_time=0
var peek=.0
var snaps={}
var quiet=.0
var retried=false
var got=false
var checkpoint_ok=false
var chosen=0
var collect=false
var main={}
var stamps_stage=0
var goals=[]
var next_pos=Vector3.INF
var elevated=false
var tick=0
var dive_pose=[]
var through=false
var glide=0
var stuck=.0
var last_pos=Vector3.ZERO
var is_wrong=false
var read_stamp=-1


func start(bot):
    h=bot
    app=bot.app
    level=app.config.level
    office=app.atlas.inbox
    main={"difficulty":1,"chapter":4,"camp":2,"score":34822,"time":5.31}
    app.atlas.journey=main.duplicate(true)
    app.profile_path=h.result_dir.path_join("diving.cfg")
    collect=h.flags.has("stamps")
    if h.flags_value.has("order"):
        order=[]
        for k in h.flags_value.order:order.append(int(k))
    app.write_profile()
    await h.panel("menu",61)
    app.command("far.dive")
    await h.panel("launch",37)
    if app.state!="diving":
        h.fail("dive port")
        return
    if h.camp>0:
        office.saved={"chapter":0,"difficulty":level,"camp":h.camp,"slot":h.hand,"post":7 if h.camp>1 else 0}
        app.command("far.resume_bay")
    else:app.command("far.level_bay."+str(level))
    active=true


func snap(tag):
    if not h.flags.has("farlook") or snaps.has(tag):return
    snaps[tag]=true
    h.capture(tag)


func step(dt):
    if not active or app.exiting or visiting:return
    if app.state=="play":
        var w=app.world
        if w.camp==1 and w.post>0 and w.post<7 and w.station<0 and not checkpoint_ok and not h.flags.has("movie"):
            checkpoint_ok=true
            visiting=true
            await restore(w)
            visiting=false
            return
        if h.flags.has("farlook") and not h.flags.has("movie"):
            if w.camp==1 and w.post==0 and w.elapsed_task>.61 and not snaps.has("map"):
                visiting=true
                h.ui_key(KEY_M)
                await h.panel("map",31)
                if app.state!="deep_guide":
                    h.fail("bay chart")
                    return
                snaps["map"]=true
                h.ui_key(KEY_M)
                visiting=false
                return
        if w.camp==0 and w.seconds>2.11:snap("harbor")
        if w.stamp_time>3.2 and w.stamp_time<4.57:snap("stamp%d"%w.stamp_id)
        if w.camp==1 and w.station>=0 and w.waiting>3.:snap("job%d"%w.station)
        if w.camp==1 and w.station==2 and w.tuned==2:snap("bells")
        if w.camp==2 and w.transit>=2:snap("channel")
        if w.boss_unit and w.boss_unit.age>1.82:
            if w.boss_unit.shielded:snap("glow%d"%w.boss_unit.phase)
            else:snap("boss%d"%w.boss_unit.phase)
        if w.chapter_ended:
            if w.chapter_complete>4.:snap("end0")
            if w.chapter_complete>9.3:snap("end1")
            if w.chapter_complete>14.7:snap("end2")
            if w.chapter_complete>18.3:snap("end3")
    elif app.state=="down":
        count+=1
        if count>2:
            h.fail("too many dive retries")
            return
        retried=true
        app.command("retry")
    elif app.state=="homeward":
        visiting=true
        await land()


func restore(w):
    var save=office.saved.duplicate(true)
    var mask=w.post
    app.home()
    await h.wait_frames(7)
    office.saved={}
    app.read_profile()
    if office.saved.get("post",-1)!=mask or office.saved.camp!=1 or office.saved.score!=save.score:
        h.fail("submerged save lost")
        return
    app.command("far.dive")
    await h.panel("loaded",18)
    app.command("far.level_bay.1")
    await h.panel("confirm",19)
    if app.state!="renew":
        h.fail("renew guard")
        return
    app.go_back()
    app.command("far.resume_bay")
    while app.busy:await h.wait_frames(2)
    if app.world.post!=mask or app.world.camp!=1:
        h.fail("bay continue")
        return
    print("DIVE RESUMED mask=",mask," score=",save.score)
    elevated=false
    next_pos=Vector3.INF


func land():
    await h.panel("homeward",49)
    if office.best<1 or office.clears!=1 or office.saved or app.atlas.journey!=main:
        h.fail("lost record")
        return
    if collect and office.total()!=6:
        h.fail("missing stamps")
        return
    if h.camp<2 and h.flags.has("miss") and not is_wrong:
        h.fail("missed an expected mistake")
        return
    if h.camp<2 and not checkpoint_ok and not h.flags.has("movie"):
        h.fail("skip save")
        return
    app.command("far.stamps")
    await h.panel("album",28)
    if collect:
        app.command("far.stamp.4")
        await h.panel("heard",39)
    app.go_back()
    if app.state!="homeward":
        h.fail("return from album")
        return
    var best=office.best
    app.home()
    await h.wait_frames(7)
    office.best=0
    office.album=0
    app.atlas.journey={}
    app.read_profile()
    if office.best!=best or (collect and office.total()!=6) or app.atlas.journey!=main:
        h.fail("lost isolated records")
        return
    print("DIVE PASS order=",order," time=",snappedf(elapsed,.01)," score=",best," mask=",office.album," boosts=",glide," retries=",count)
    app.quit_clean()


func reach(w,cmd,q,margin=1.84):
    var p=w.pilot
    if next_pos!=q:
        next_pos=q
        elevated=false
        stuck=.0
    var dx=Vector2(q.x-p.position.x,q.z-p.position.z).length()
    var delta=q-p.position
    if delta.length()<margin:
        p.aim_at(q+UP*1.34)
        return true
    if stuck>.36 or (dx>14. and tick%9==0 and not w.trace(p.position+UP,q+UP).is_empty()):
        elevated=true
    if elevated:
        if dx<2.97 or q.z< -125.:
            elevated=false
        elif p.position.y<37.61:
            cmd.rise=true
            return false
    var goal=q
    if elevated:goal.y=38.
    var d=p.position.distance_to(goal)
    p.aim_at(goal+UP*1.64)
    p.pitch=clampf(p.pitch,-1.51,1.51)
    if dx<.81:
        if goal.y>p.position.y:cmd.rise=true
        else:cmd.duck=true
    else:
        cmd.move.y=-clampf(d*.34,.39,1.)
        if p.hook_cooldown<=.0 and d>39. and not h.flags.has("gentle"):
            cmd.grapple=true
            glide+=1
        if p.glide>.0 and d<9.71:cmd.grapple=true
    return false


func drive(cmd,dt):
    if not active or visiting or app.state!="play" or app.exiting:return
    var w=app.world
    if not w or w.dead or w.chapter_ended:return
    var p=w.pilot
    tick+=1
    elapsed+=dt
    h.elapsed=elapsed
    if p.position.distance_to(last_pos)<.337:stuck+=dt
    else:
        stuck=.0
        last_pos=p.position
    var key=str([w.focus,w.post,w.station,w.transit,w.tuned,office.album,w.kills])
    if key!=last:
        last=key
        step_at=elapsed
    if elapsed>peek:
        peek+=6.
        print("SWIM ",snappedf(elapsed,.1)," ",key," position=",p.position," target=",next_pos," nav=",w.next_signal," active=",w.foes.size()," hp=",roundi(p.health+p.shield)," afloat=",elevated)
    if elapsed-step_at>57. or elapsed>600.:
        h.fail("dive stalled "+key)
        return
    if w.follower.ready_in<=.0 and (w.foes.size()>=2 or collect):cmd.scout=true
    if h.flags.has("farlook") and w.elapsed_task<.77:return
    if w.task.kind=="fight" or w.station==0 and not w.has_cleared:
        if h.flags.has("stand") and not retried:return
        h.combat(w,cmd,dt)
        return
    if collect and w.use_cd<=.0 and w.station<0:
        var desired=[2,0,1,4,3] if w.camp==1 else ([5] if w.camp==3 and w.focus==5 else [])
        for i in desired:
            if office.album&(1<<i):continue
            var q=w.site.MAIL[i]-UP
            if reach(w,cmd,q,2.04):cmd.use=true
            return
    if w.task.kind=="errands":
        if w.station<0:
            for k in order:
                if w.post&(1<<k):continue
                var target=w.site.LISTENERS[k]
                if k==2:target+=Vector3.BACK*2.42
                if reach(w,cmd,target,1.51):cmd.use=true
                return
            return
        if w.station==2:
            if w.tuned>=w.ORDER.size():return
            var j=w.ORDER[w.tuned]
            if h.flags.has("miss") and w.faults==0:
                j=(j+1)%3
                is_wrong=true
            p.aim_at(w.site.CHIMES[j])
            cmd.aim=true
            cmd.shoot=w.rhythm_cd<=.0 and w.waiting>(1.56 if h.flags.has("farlook") else .42)
            return
        if w.station==0 and w.has_cleared:
            if reach(w,cmd,w.site.EAST_END):cmd.use=true
            return
    var next=w.next_signal
    if not next.is_finite():return
    if reach(w,cmd,next,2.21) and w.task.kind in ["exit","use"]:cmd.use=true
