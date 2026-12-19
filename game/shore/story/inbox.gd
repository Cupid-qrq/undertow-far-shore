extends RefCounted

const Book=preload("res://shore/story/logbook.gd")
const LOCATION=["浅水码头","鲸眠港邮局","深水航标","月冠海沟","回游"]
const DISTRICT=["听潮街","西港支局","海贝儿科"]
const PRINTS=["迎风送信","船舷上的白鹭","候鸟号","停电的晚上","门前的信箱","鲸的家书"]
const CLUE=["听潮街的茶楼前","西港海草顶端","渡船右舷","儿科东楼的窗外","高架车厢后","海沟右侧的灯柱旁"]
const PAGES=["diving","deep_guide","stamps","renew","homeward"]
var app
var saved={}
var best=0
var clears=0
var album=0
var previous="menu"
var from_page="diving"
var recent={}
var last_id=-1
var difficulty=1
var desired=0


func init(root):
    app=root


func read(cfg):
    var checkpoint=cfg.get_value("bay","save",{})
    saved={}
    if Book.valid(checkpoint) and checkpoint.chapter==0 and checkpoint.camp in [0,1,2,3,4]:
        var region=checkpoint.get("post",0)
        if region is int and region>=0 and region<=7 and (checkpoint.camp<2 or region==7):
            saved=checkpoint.duplicate(true)
    for k in ["best","clears","album"]:
        var v=cfg.get_value("bay",k,0)
        set(k,maxi(0,v) if v is int else 0)
    album&=63


func write(cfg):
    cfg.set_value("bay","save",saved)
    for k in ["best","clears","album"]:cfg.set_value("bay",k,get(k))


func total():
    var k=0
    for i in 6:
        if album&(1<<i):k+=1
    return k


func save(w):
    saved=w.saved.duplicate(true)
    app.write_profile()


func finish(w):
    var t=w.seconds
    var bonus=roundi(maxf(0.,378.-t)*35.)
    var score=maxi(1,w.score+bonus+3407-w.attempts*530)
    recent={"time":t,"kills":w.kills,"points":score,"bonus":bonus,"tries":w.attempts,"best":score>best,"level":w.difficulty,"precision":w.criticals}
    best=maxi(best,score)
    clears+=1
    saved={}
    app.write_profile()
    app.sound.stop_voice()
    app.show_state("homeward")
    if app.testing:print("BAY RETURN points=",score," enemies=",w.kills," stamps=",album," time=",snappedf(t,.1)," retries=",w.attempts)


func open():
    previous=app.state
    difficulty=app.config.level
    app.show_state("diving")


func launch(level):
    desired=level
    if not saved.is_empty():
        app.show_state("renew")
        return
    anew()


func anew():
    app.atlas.begin_voyage({"chapter":0,"slot":app.atlas.favorite,"difficulty":desired,"dive":true,"camp":0})


func back():
    match app.state:
        "diving":
            if previous=="play" and app.world:app.focus_game()
            elif previous=="menu":app.home()
            else:app.show_state(previous)
        "renew":app.show_state("diving")
        "deep_guide":app.focus_game()
        "stamps":
            app.sound.playback.stop()
            app.show_state(from_page)
        "homeward":app.home()
        _:return false
    return true


func action(k,i):
    match k:
        "dive":open()
        "again_bay":
            app.home()
            open()
        "resume_bay":
            if not saved.is_empty():
                var d=saved.duplicate(true)
                d.dive=true
                app.atlas.begin_voyage(d)
        "level_bay":launch(clampi(i,0,2))
        "renew_bay":anew()
        "soundings":app.show_state("deep_guide")
        "stamps":
            last_id=-1
            from_page=app.state
            app.show_state("stamps")
        "pin":
            if app.state=="deep_guide" and app.atlas.in_bay():
                if album&(1<<i):
                    app.screenshot_note="这枚邮票已收入邮票册"
                    app.note_time=1.34
                else:
                    app.world.pending_mail=i if app.world.pending_mail!=i else -1
                    app.world.hint("标记邮票    /    "+PRINTS[i] if app.world.pending_mail==i else "已取消追踪",1.73)
                    app.focus_game()
        "stamp":
            app.ui.selection=i
            if album&(1<<i):
                var playing=last_id==i and app.sound.playback.playing
                app.sound.playback.stop()
                last_id=i
                if not playing:
                    app.sound.playback.stream_paused=false
                    app.sound.playback.stream=app.sound.clip("vo_d%d"%(34+i))
                    app.sound.playback.play()
            else:
                app.screenshot_note=CLUE[i]
                app.note_time=1.91
        _:return false
    return true
