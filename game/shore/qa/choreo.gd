extends RefCounted

var app
var h
var started=false
var elapsed=.0
var key=-1
var photos={}
var strikes=0
var before=0
var actual=0
var initial=0.
var max_extent=.0
var crossings=0
var runs=0
var seen=[]
var inputs=[.43,1.34,1.62,2.14,2.4,3.07,3.9,4.82,7.36,7.59,8.37,9.07,9.44,10.13,10.78,11.16,11.62,12.23,12.46,12.55,13.21,13.84,14.6,15.6,16.4]
var commands0=["X","1","X","2","X","tap","hold","I","alt","hold","1","X","tap","tap","alt","X","Z","X","X","X","X","I","alt","1","X"]
var taps=[.42,.509,.546,.611,.659,.712,.76,.79,.86,.931,1.172,1.418,1.532,1.71,1.81,1.916,2.036,2.51,2.671,3.148,3.263,3.385,3.521,3.672,3.815,3.964,4.03,4.086,4.137,4.182,4.3,4.41,4.51,4.616,4.732,4.84,5.01,5.31,5.59,5.82,6.07,6.38,6.55,6.71,6.866,7.01,7.51,7.674,7.82,7.917,7.994,8.137,8.341,9.6,10.21,11.71,12.43,13.58,15.29,16.97]


func start(qa):
    h=qa
    app=h.app
    app.profile_path=h.result_dir.path_join("petrel.cfg")
    app.atlas.carry.tone=int(h.flags_value.get("color",0))
    if h.flags.has("holdout"):
        app.command("far.wardrobe")
        await h.panel("rack",27)
        app.command("far.outfit")
        var load3=h.flags.has("three")
        app.command("far.capacity.3" if load3 else "far.capacity.2")
        app.command("far.arrange.0")
        app.command("far.assign.5")
        app.command("far.arrange.1")
        app.command("far.assign.3")
        await h.panel("kit",49)
        app.write_profile()
        app.atlas.carry.slots.clear()
        app.read_profile()
        if app.atlas.carry.slots!=([5,3,2] if load3 else [5,3]):
            h.fail("pair not stored")
            return
        app.go_back()
        app.home()
    await app.atlas.begin_voyage({"chapter":h.level,"slot":h.hand,"camp":h.camp,"difficulty":0,"bridge":h.flags.has("deck"),"dive":h.flags.has("diving")})
    if h.flags.has("clean"):app.hide_hud=true
    started=true
    before=app.world.shots


func click(button):
    var e=InputEventMouseButton.new()
    e.pressed=true
    e.button_index=button
    app.route_input(e)
    e=e.duplicate()
    e.pressed=false
    app.route_input(e)


func step(_dt):
    if not started or app.exiting:return
    if app.state=="down":
        h.fail("blade test defeat")
        return
    var p=app.world.pilot
    var g=p.rig.petrel
    if g.visible and g.on:
        if not g.blade.global_transform.is_finite():
            h.fail("invalid blade pose")
            return
        var tip=g.blade.to_global(Vector3.UP*.314)
        var projected=-p.camera.to_local(tip).z
        max_extent=maxf(max_extent,projected)
        if projected<.025:crossings+=1
        runs+=1
        if not g.state in seen:seen.append(g.state)
    if h.flags.has("farlook"):
        for i in taps.size():
            if elapsed>=taps[i] and not photos.has(i):
                photos[i]=true
                h.capture("blade%02d"%i)
                break
    if elapsed>17.6:
        started=false
        print("BLADE METRICS visible=",runs," hits=",g.landed," draw=",g.number," catch=",g.emitted," swing=",g.clicks," behind=",crossings," depth=",max_extent," states=",seen)
        if g.number<6 or g.emitted<2 or g.clicks<4 or crossings>0 or not ("arrival" in seen and "flourish" in seen):
            h.fail("invalid montage")
            return
        if app.world.shots!=before:
            h.fail("ranged input leak")
            return
        if h.flags.has("holdout"):
            await outfit()
        print("PETREL PASS")
        app.quit_clean()


func outfit():
    var p=app.world.pilot
    h.ui_key(KEY_1)
    await h.panel("primary",41)
    if p.selected!=5 or p.wielding():h.fail("primary")
    h.ui_key(KEY_4 if h.flags.has("three") else KEY_3)
    await h.panel("quick",41)
    if not p.wielding():h.fail("third key")
    h.ui_key(KEY_TAB)
    await h.panel("carousel",13)
    if app.state!="wheels":h.fail("wheel")
    h.ui_key(KEY_2)
    await h.panel("secondary",28)
    if p.selected!=3 or p.wielding():h.fail("secondary")
    if h.flags.has("three"):
        h.ui_key(KEY_3)
        await h.wait_frames(3)
    click(MOUSE_BUTTON_WHEEL_DOWN)
    await h.wait_frames(36)
    if not p.wielding():h.fail("scroll failed")
    click(MOUSE_BUTTON_XBUTTON2)
    await h.wait_frames(19)
    if p.wielding():h.fail("side key")
    h.ui_key(KEY_X)
    await h.wait_frames(36)
    h.ui_key(KEY_P)
    h.ui_key(KEY_Z)
    if app.still:app.still.set_pose(1)
    await h.panel("photo_edge",23)
    if not app.still or app.still.model.kind!=6:h.fail("portrait blade")
    h.ui_key(KEY_P)
    h.ui_key(KEY_TAB)
    await h.panel("wheel_live",24)
    if app.state!="wheels":
        h.fail("open live")
        return
    var m=InputEventMouseMotion.new()
    var u=app.atlas.carry
    var r=app.get_viewport().get_visible_rect().size*.5
    var dir=Vector2.from_angle(u.angle_for(1,u.ring_size(app)))
    m.position=r+dir*317.
    m.relative=dir*112.
    app.route_input(m)
    await h.panel("wheel_turn",21)
    var release=InputEventKey.new()
    release.keycode=KEY_TAB
    release.physical_keycode=KEY_TAB
    app.route_input(release)
    if app.state!="play" or p.selected!=3 or p.wielding():
        h.fail("hold and release")
        return
    h.ui_key(KEY_TAB)
    await h.wait_frames(11)
    app.command("far.outfit")
    app.command("far.capacity.6")
    app.go_back()
    await h.wait_frames(7)
    if app.state!="wheels" or u.count!=6 or app.ui.selection!=7:
        h.fail("outfit return")
        return
    m.position=r+Vector2.DOWN*326.
    m.relative=Vector2.DOWN*193.
    app.route_input(m)
    await h.panel("wheel_full",28)
    var hit=InputEventMouseButton.new()
    hit.pressed=true
    hit.button_index=MOUSE_BUTTON_LEFT
    hit.position=m.position
    app.route_input(hit)
    if app.state!="play" or not p.wielding():
        h.fail("radial click")
        return
    h.ui_key(KEY_TAB)
    await h.wait_frames(8)
    app.ui.selection=6
    app.pad.right=Vector2.from_angle(u.angle_for(4,7))
    app.pad_mode=true
    app.pad.tick(.019)
    app.pad.right=Vector2.ZERO
    app.pad_mode=false
    await h.panel("wheel_pad",19)
    if app.ui.selection!=4:
        h.fail("right stick")
        return
    h.ui_key(KEY_ENTER)
    if p.selected!=4 or p.wielding() or app.state!="play":
        h.fail("selection by axis")
        return
    print("WHEEL PASS drag click stick")
    print("OUTFIT PASS")


func drive(cmd,dt):
    if not started:return
    elapsed+=dt
    var p=app.world.pilot
    var g=p.rig.petrel
    if h.flags.has("approach"):
        cmd.move.y=-.671 if elapsed<3.7 else .0
    if key+1<inputs.size() and elapsed>=inputs[key+1]:
        key+=1
        var action=commands0[key]
        match action:
            "X":h.ui_key(KEY_X)
            "1":h.ui_key(KEY_1)
            "2":h.ui_key(KEY_2)
            "I":h.ui_key(KEY_I)
            "alt":click(MOUSE_BUTTON_RIGHT)
            "tap":click(MOUSE_BUTTON_LEFT)
            "Z":h.ui_key(KEY_Z)
        if app.testing:print("GESTURE ",key," ",action," t=",snappedf(elapsed,.001)," was=",g.state)
    if g.on and ((elapsed>4.11 and elapsed<4.773) or (elapsed>7.89 and elapsed<8.647)):cmd.shoot=true
    if elapsed>15.97 and h.flags.has("walk"):cmd.move.y=-1.
