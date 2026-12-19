extends RefCounted

var bot
var app
var office
var chosen=1
var active=false
var changing=false
var elapsed=.0
var id=-1
var saves={}
var early=0
var previous=Vector3.ZERO
var stuck=.0
var seen={}
var round_over=false
var death_test=false
var entry=-1
var chosen_flags={}
var first=true
var aid=0
var counters=[0,0,0,0]
var wakeup=.0
var probing=.0
var fallback=false
var gear=0
var safe=2.
var seconds=.0
var did_skip=false

func start(h):
    bot=h
    app=bot.app
    chosen=app.config.level
    office=app.atlas.office
    app.profile_path=h.result_dir.path_join("patrol.cfg")
    saves={"chapter":4,"camp":3,"difficulty":2,"time":26.7,"mods":[1,3],"score":59897}
    app.atlas.journey=saves.duplicate(true)
    office.next_seeds[chosen]=int(h.flags_value.get("code",23187))
    app.write_profile()
    await h.panel("title",54)
    app.command("far.contract")
    await h.panel("contract",22)
    app.command("far.details."+str(chosen))
    await h.panel("brief",39)
    if bot.flags.has("cancel"):
        office.available[chosen]=office.itinerary()
        app.command("far.reroute")
        await h.panel("cancel",24)
        app.go_back()
        if not office.active() or app.state!="contract":
            bot.fail("reroute cancel")
            return
        app.command("far.details."+str(chosen))
        app.command("far.reroute")
        app.command("far.reset_route")
        if office.active() or not app.atlas.can_continue():
            bot.fail("reset ticket")
            return
        app.command("far.date")
    if bot.flags_value.has("map"):
        var stop=int(bot.flags_value.get("stage",0))
        var d=office.itinerary()
        d.stop=stop
        if stop<3:
            d.places[stop]=int(bot.flags_value.map)
            d.roles[stop]=int(bot.flags_value.get("type",0))
        d.effects[stop]=int(bot.flags_value.get("weather",4))
        if bot.flags_value.has("chips"):
            for m in bot.flags_value.chips.split(","):d.chips.append(int(m))
        office.available[chosen]=d
    app.command("far.season."+str(chosen))
    active=true


func shot(tag):
    if seen.has(tag) or not bot.flags.has("farlook"):return
    seen[tag]=true
    bot.capture(tag)


func step(dt):
    if not active or changing or app.exiting:return
    seconds+=dt
    if seconds>920.:
        bot.fail("patrol timeout")
        return
    if app.state=="play":
        var w=app.world
        if w.rank_id!=entry:
            entry=w.rank_id
            bot.level=entry
            bot.last_task=-1
            bot.elapsed=.0
            elapsed=.0
            stuck=.0
            probing=.0
            wakeup=.0
            active=true
        if w.seconds>2. and w.seconds<2.31 and bot.flags.has("farlook"):
            shot("stop%d"%entry)
        if w.seconds>5.5 and w.seconds<5.71:shot("pressure%d"%entry)
        if w.seconds>10.6 and w.seconds<10.81:shot("worker%d"%entry)
        if w.resonator.mode>=0 and w.resonator.age>.463:shot("harmony%d"%w.resonator.mode)
        if w.boss_unit:
            var b=w.boss_unit
            if b.phase==0 and b.age>1.84:shot("boss%d"%entry)
            if b.shielded and b.phase==1:shot("shield%d"%entry)
            if b.phase==2:shot("last%d"%entry)
        if bot.flags.has("farlook") and w.seconds>1. and not seen.has("chart%d"%entry) and not bot.flags.has("movie"):
            changing=true
            bot.ui_key(KEY_M)
            await bot.panel("chart%d"%entry,21)
            seen["chart%d"%entry]=true
            bot.ui_key(KEY_M)
            changing=false
            return
    elif app.state=="draft":
        changing=true
        await draft()
        changing=false
    elif app.state=="landfall" and not round_over:
        round_over=true
        changing=true
        await end()
    elif app.state=="down":
        early+=1
        if early>4:
            bot.fail("patrol retries")
            return
        print("CUT BACK ",early)
        death_test=true
        app.command("retry")


# ConfigFile stores floating point times as decimal text. Accept sub-microsecond
# round-off on a disk round trip, but compare identifiers and scores exactly.
func same_route(a,b):
    if a.size()!=b.size():return false
    for key in a:
        if not b.has(key):return false
        if key in ["seconds","recent_time"]:
            if absf(a[key]-b[key])>.000001:return false
        elif a[key]!=b[key]:return false
    return true


func rejoin():
    app.home()
    await bot.wait_frames(9)
    app.profile=ConfigFile.new()
    office.available=[{},{},{}]
    app.atlas.journey={}
    app.read_profile()
    app.command("far.contract")
    app.command("far.details."+str(chosen))
    app.command("far.season."+str(chosen))
    await bot.wait_frames(19)


func draft():
    var d=office.itinerary().duplicate(true)
    var label0=d.stop
    if not d.choice or d.options.size()!=3 or d.chips.size()!=label0 and not bot.flags_value.has("map"):
        bot.fail("missing chips")
        return
    await bot.panel("draft%d"%label0,38)
    if bot.flags_value.has("map"):
        if bot.flags.has("resonate") and app.world.resonator.on==0:
            bot.fail("unused resonance")
            return
        print("PATROL CASE PASS mission=",d.roles[label0]," weather=",d.effects[label0]," kills=",d.kills)
        app.quit_clean()
        return
    if label0==0 and not bot.flags.has("movie"):
        await rejoin()
        if app.state!="draft" or not same_route(d,office.itinerary()):
            bot.fail("draft restore")
            return
        print("DRAFT RESTORED ",d.options)
    var pick=posmod(label0+int(bot.flags_value.get("relic",0)),3)
    var key=d.options[pick]
    app.command("far.chip.%d"%pick)
    if office.itinerary().chips.back()!=key:
        bot.fail("chip commit")
        return
    if label0==1 and not bot.flags.has("movie"):
        while app.busy:await bot.wait_frames(2)
        await bot.wait_frames(8)
        var r=office.itinerary().duplicate(true)
        await rejoin()
        if not same_route(office.itinerary(),r):
            bot.fail("stage restore")
            return
        print("STOP RESTORED ",r.stop)
    did_skip=false


func end():
    await bot.panel("finish",63)
    var d=office.last
    var high=office.best[chosen]
    if d.is_empty() or office.active() or high<=0 or office.completions[chosen]!=1 or not app.atlas.available_skin(6):
        bot.fail("missing score")
        return
    if not bot.flags_value.has("map") and d.chips.size()!=3:
        bot.fail("lost draft")
        return
    app.home()
    await bot.wait_frames(9)
    app.profile=ConfigFile.new()
    app.atlas.journey={}
    office.best=[0,0,0]
    office.last={}
    app.read_profile()
    if office.best[chosen]!=high or not same_route(office.last,d) or app.atlas.journey!=saves or office.last.level!=chosen:
        bot.fail("record collision")
        return
    if bot.flags.has("farlook"):
        app.command("far.wardrobe")
        app.command("far.skin.6")
        await bot.panel("scarlet",51)
    print("PATROL PASS high=",high," stops=",d.places," assignments=",d.roles," threats=",d.effects," upgrades=",d.chips," retries=",d.restarts," rank=",d.rank," main=",app.atlas.journey.score)
    app.quit_clean()


func drive(cmd,dt):
    if not active or app.exiting or app.state!="play" or changing:return
    var w=app.world
    var p=w.pilot
    if w.dead or w.chapter_ended:return
    if bot.flags.has("stand") and not death_test:return
    bot.elapsed+=dt
    elapsed+=dt
    bot.tick+=1
    if previous.distance_to(p.position)<.117:stuck+=dt
    else:
        stuck=.0
        previous=p.position
    bot.lodged=stuck if stuck<3.2 else .65
    if elapsed>probing:
        probing+=8.
        print("NAV ",w.rank_id," ",snappedf(elapsed,.1)," station=",p.position," order=",w.assignment," waves=",w.stages," goal=",w.next_signal," count=",w.foes.size()," HP=",roundi(p.shield+p.health)," tokens=",w.secured," lead=",w.leg_id," end=",w.finishing)
    if elapsed>209.:
        bot.fail("station timeout")
        return
    if w.follower.ready_in<=.0 and w.foes.size()>1:cmd.scout=true
    var hostile=false
    for d in w.foes:
        if d.active and not d.gone and not d.shielded:
            hostile=true
            break
    if hostile:
        bot.combat(w,cmd,dt)
        if not w.solved and not w.finishing and w.assignment!=3 and w.next_signal.is_finite() and w.next_signal.distance_to(p.position)>2.31 and w.foes.size()<4:
            bot.steer(w,cmd,w.next_signal,.711,false)
        if p.position.distance_to(w.site.patrol_floor)>19.41 and cmd.move.length()>.016:
            bot.steer(w,cmd,Vector3.ZERO,.811,false)
        if not cmd.shoot and stuck>1.63:cmd.jump=true
        return
    if w.next_signal.is_finite() and w.next_signal.distance_to(p.position)>1.42:
        bot.steer(w,cmd,w.next_signal)
        if stuck>.43:cmd.jump=bot.tick%17==0
    elif p.position.distance_to(Vector3.ZERO)>14.01 and w.finishing:
        bot.steer(w,cmd,Vector3.ZERO)
    elif w.assignment==1 and w.leg_id<w.site.trail.size():
        p.aim_at(w.site.trail[w.leg_id]+Vector3.UP)
