extends RefCounted

const Book=preload("res://shore/story/logbook.gd")
const PAGES=["convoy","relaunch","pilotage","beacons"]
const PLACES=["造船湾","红沙船厂","薄暮岬","听风台","东外港","长明角"]
var app
var pending={}
var best=0
var rounds=0
var chain=0
var record_ms=0
var last={}
var previous="menu"
var desired=1


func read(profile):
    var d=profile.get_value("rescue","save",{})
    pending={}
    if Book.valid(d) and d.chapter==0 and d.camp in range(6):
        var ok=true
        for key in ["lights","starboard","strikes","clean","flow_ms","run_chain"]:
            if not (d.get(key,0) is int) or int(d.get(key,0))<0:ok=false
        if ok:pending=d.duplicate(true)
    for key in ["best","rounds","record_ms","chain"]:
        var n=profile.get_value("rescue",key,0)
        set(key,maxi(0,n) if n is int else 0)


func write(profile):
    profile.set_value("rescue","save",pending)
    for key in ["best","rounds","chain","record_ms"]:profile.set_value("rescue",key,get(key))


func launch():
    app.atlas.begin_voyage({"chapter":0,"camp":0,"slot":app.atlas.favorite,"difficulty":desired,"crossing":true})


func command(k,i):
    match k:
        "convoy":
            previous=app.state
            app.show_state("convoy")
        "convoy_again":
            app.home()
            previous="menu"
            app.show_state("convoy")
        "convoy_level":
            desired=clampi(i,0,2)
            if pending.is_empty():launch()
            else:app.show_state("relaunch")
        "convoy_reset":launch()
        "convoy_resume":
            if pending:
                var d=pending.duplicate(true)
                d.crossing=true
                app.atlas.begin_voyage(d)
        "pilotage":app.show_state("pilotage")
        "bridge_view":
            if app.atlas.on_channel():
                app.world.chase=not app.world.chase
                app.focus_game()
        _:return false
    return true


func back():
    match app.state:
        "convoy":
            if app.world and previous=="play":app.focus_game()
            elif previous=="menu":app.home()
            else:app.show_state(previous)
        "relaunch":app.show_state("convoy")
        "pilotage":app.focus_game()
        "beacons":app.home()
        _:return false
    return true


func complete(w):
    var time_ms=maxi(1,roundi(w.seconds*1000.))
    var clean=w.caught_glints
    var total=roundi(maxf(0.,460.-w.seconds)*24.)+w.score+270*w.rings+200*clean+370*w.streak_max-240*w.contacts-411*w.attempts
    total=maxi(1,total)
    last={"time":w.seconds,"drive":w.helm_seconds,"hits":w.rings,"clean":clean,"streak":w.streak_max,"points":total,"kills":w.kills,"best":total>best,"bumps":w.contacts,"attempts":w.attempts}
    rounds+=1
    best=maxi(total,best)
    chain=maxi(chain,w.streak_max)
    if not record_ms or record_ms>time_ms:record_ms=time_ms
    pending={}
    app.write_profile()
    app.sound.stop_voice()
    app.show_state("beacons")
    if app.testing:print("RESCUE SCORE ",last)
