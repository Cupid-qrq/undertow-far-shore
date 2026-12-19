extends RefCounted
var bot
var app
var hits=0


func check(result,label):
    if result:
        hits+=1
        print("CONTROL  ",label)
        return true
    bot.fail("control "+label)
    return false


func joy(button):
    var ev=InputEventJoypadButton.new()
    ev.button_index=button
    ev.pressed=true
    app.pad.input(ev)
    ev.pressed=false
    app.pad.input(ev)


func analog(which,value):
    var event=InputEventJoypadMotion.new()
    event.axis=which
    event.axis_value=value
    app.pad.input(event)


func click(button):
    var event=InputEventMouseButton.new()
    event.pressed=true
    event.button_index=button
    app.route_input(event)
    event.pressed=false
    app.route_input(event)


func start(master):
    bot=master
    app=bot.app
    var data=bot.result_dir.path_join("test-controls.cfg")
    var old=bot.result_dir.path_join("signal-original.cfg")
    var legacy=ConfigFile.new()
    legacy.set_value("records","best",23719)
    legacy.set_value("settings","master",.53)
    legacy.save(old)
    var missing=bot.result_dir.path_join("empty-"+str(Time.get_ticks_usec())+".cfg")
    var file=app.locker.open(missing,old)
    if not check(file and file.get_value("records","best",0)==23719 and app.locker.legacy,"read legacy profile"):return
    app.profile_path=data
    app.records.best=7139
    app.atlas.journey={"difficulty":2,"chapter":2,"camp":1,"mods":[1,2],"score":7192}
    app.write_profile()
    if not check(app.locker.unpack(data)!=null,"first local write"):return
    app.command("settings")
    await bot.panel("display",39)
    var binding=app.bindings
    var ui=app.ui
    if not check(app.state=="settings" and ui.option_tab==0,"open options"):return
    app.change("scale",-1)
    app.change("cap",1)
    app.change("fov",1)
    app.change("quality",-1)
    if not check(app.config.scale==4 and app.config.cap==5 and app.config.fov==71. and app.config.quality==1,"render options"):return
    bot.ui_key(KEY_E)
    app.change("lettering",1)
    app.change("contrast",1)
    app.change("music",-1)
    ui.selection=5
    await bot.panel("sound",28)
    app.change("mix",1)
    bot.ui_key(KEY_SPACE)
    if not check(app.sound.preview.stream!=null and app.config.mix==1,"preview dialogue with focused mix"):return
    bot.ui_key(KEY_PERIOD)
    if not check(ui.air_index==1,"next voice on keyboard"):return
    joy(JOY_BUTTON_Y)
    if not check(ui.air_index==2,"next voice on gamepad"):return
    ui.selection=7
    await bot.panel("voice_cast",29)
    app.change("mix",1)
    if not check(app.config.mix==2 and AudioServer.is_bus_effect_enabled(0,app.sound.night_index),"night compressor on"):return
    app.change("mix",1)
    if not check(app.config.mix==0 and not AudioServer.is_bus_effect_enabled(0,app.sound.night_index),"cinema dynamics restored"):return
    joy(JOY_BUTTON_RIGHT_SHOULDER)
    if not check(app.sound.preview.stream==null,"preview stops on tab change"):return
    if not check(ui.option_tab==2 and app.pad_mode,"gamepad tabs"):return
    app.change("toggle",1)
    app.change("reverse",1)
    app.change("assist",1)
    app.change("deadzone",1)
    app.change("rumble",-1)
    ui.selection=4
    await bot.panel("pad",25)
    joy(JOY_BUTTON_RIGHT_SHOULDER)
    app.pad_mode=false
    app.change("cue",-1)
    app.change("reticle",1)
    app.change("reticle",1)
    app.change("flash",-1)
    app.change("numbers",1)
    ui.selection=4
    await bot.panel("access",27)
    bot.ui_key(KEY_E)
    await bot.panel("keys",9)
    app.command("option.listen.7")
    bot.ui_key(KEY_P)
    if not check(binding.listening==7 and app.state=="settings","reserved keys"):return
    await bot.panel("listen",15)
    bot.ui_key(KEY_V)
    if not check(binding.physical(KEY_V)==KEY_E and binding.physical(KEY_E)==KEY_V,"action exchange"):return
    app.command("option.listen.14")
    bot.ui_key(KEY_K)
    app.command("option.listen.16")
    bot.ui_key(KEY_L)
    app.command("option.listen.0")
    bot.ui_key(KEY_UP)
    bot.ui_key(KEY_ESCAPE)
    if not check(app.state=="settings" and binding.listening==-1 and binding.physical(KEY_W)==KEY_W,"cancel binding"):return
    ui.selection=7
    await bot.panel("custom",11)
    app.command("option.restore")
    await bot.panel("reset",14)
    bot.ui_key(KEY_ESCAPE)
    if not check(not ui.restore_prompt and app.state=="settings","cancel reset"):return
    bot.ui_key(KEY_ESCAPE)
    app.command("far.manual")
    await bot.panel("help",30)
    app.go_back()
    app.command("credits")
    await bot.panel("people",32)
    app.go_back()
    # Intentionally truncate an isolated copy after a successful second write.
    app.atlas.range_best=5623
    app.write_profile()
    app.atlas.range_best=9247
    app.write_profile()
    var corrupt=FileAccess.open(data,FileAccess.WRITE)
    corrupt.store_string(app.locker.HEADER+"aborted\n[settings]\n")
    corrupt.close()
    app.records.best=0
    app.atlas.journey={}
    app.atlas.range_best=0
    binding.reset()
    app.config.cue=0
    app.read_profile()
    if not check(app.atlas.range_best==5623 and app.records.best==7139 and app.atlas.journey.score==7192 and app.locker.loaded_from.ends_with(".bak"),"restore whole backup with separate campaign"):return
    if not check(app.config.cue==4 and binding.physical(KEY_M)==KEY_L and binding.physical(KEY_I)==KEY_K,"preserve controls"):return
    app.write_profile()
    if not check(app.locker.unpack(data)!=null and app.locker.unpack(data+".bak")!=null,"repair primary without deleting backup"):return
    var stage=bot.result_dir.path_join("writing-"+str(Time.get_ticks_usec())+".cfg")
    DirAccess.copy_absolute(data,stage+".next")
    var interrupted=app.locker.open(stage)
    if not check(interrupted and interrupted.get_value("records","best")==7139 and app.locker.store(stage,interrupted)==OK,"recover staged data"):return
    app.read_profile()
    app.note_time=0.
    app.atlas.begin_voyage({"chapter":0,"camp":0,"difficulty":1,"slot":0})
    while app.busy:await bot.wait_frames(2)
    await bot.wait_frames(4)
    var p=app.world.pilot
    bot.ui_key(KEY_V)
    if not check(app.input_packet().get("use",false),"remapped interaction"):return
    bot.ui_key(KEY_I)
    if not check(not app.input_packet().get("inspect",false),"old key unassigned"):return
    bot.ui_key(KEY_K)
    if not check(app.input_packet().get("inspect",false),"new inspection"):return
    bot.ui_key(KEY_E)
    if not check(app.input_packet().get("resonate",false),"remapped resonance"):return
    bot.ui_key(KEY_M)
    if not check(app.state=="play","old map key released"):return
    bot.ui_key(KEY_L)
    if not check(app.state=="tactics","open map"):return
    bot.ui_key(KEY_L)
    joy(JOY_BUTTON_DPAD_LEFT)
    if not check(app.state=="tactics","gamepad independent from remapped keys"):return
    joy(JOY_BUTTON_B)
    joy(JOY_BUTTON_DPAD_UP)
    if not check(app.input_packet().get("resonate",false),"tap up"):return
    var press=InputEventJoypadButton.new()
    press.button_index=JOY_BUTTON_DPAD_UP
    press.pressed=true
    app.pad.input(press)
    app.pad.tick(.4)
    press.pressed=false
    app.pad.input(press)
    var hold=app.input_packet()
    if not check(hold.get("inspect",false) and not hold.get("resonate",false),"hold up"):return
    analog(JOY_AXIS_RIGHT_Y,.073)
    var before=p.pitch
    app.pad.movement(app.input_packet(),.03)
    if not check(is_equal_approx(p.pitch,before),"deadzone"):return
    analog(JOY_AXIS_RIGHT_Y,.65)
    app.pad.movement(app.input_packet(),.03)
    if not check(p.pitch>before,"reversed stick"):return
    analog(JOY_AXIS_RIGHT_Y,0.)
    before=p.pitch
    p.look(Vector2(0,3.))
    if not check(p.pitch>before,"reversed mouse"):return
    app.pad_mode=false
    click(MOUSE_BUTTON_RIGHT)
    if not check(binding.ads,"toggle focus"):return
    app.go_back()
    if not check(not binding.ads and app.state=="pause","reset focus when paused"):return
    app.command("settings")
    app.ui.select_page(0)
    app.command("option.restore")
    bot.ui_key(KEY_ENTER)
    if not check(app.config.quality==2 and app.config.reticle>1. and not app.config.fs,"category-specific defaults"):return
    app.go_back()
    app.go_back()
    await bot.panel("comfort",203)
    app.command("settings")
    app.ui.select_page(4)
    app.command("option.restore")
    bot.ui_key(KEY_ENTER)
    if not check(not binding.custom and binding.mapped==binding.KEYS,"restore keyboard defaults"):return
    app.write_profile()
    app.read_profile()
    if not check(not binding.custom and app.atlas.range_best==5623,"reopen repaired settings"):return
    print("CONTROL PASS count=",hits)
    app.quit_clean()
