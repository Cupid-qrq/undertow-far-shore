extends Node
const Kit = preload("res://src/kit.gd")
const Game = preload("res://src/mission.gd")
const Mixer = preload("res://shore/audio/seasound.gd")
const Interface = preload("res://shore/ui/rhythm.gd")
const Verify = preload("res://src/verify.gd")
const PROFILE = "user://tides.cfg"
const ORIGINAL = "user://signal.cfg"
var atlas = preload("res://shore/story/atlas.gd").new()
var locker = preload("res://shore/story/safekeeping.gd").new()
var bindings = preload("res://shore/crew/bindings.gd").new()
const CAPS = [30, 60, 90, 120, 144, 165, 240, 0]
const CUES = ["fffdf0", "62ffe5", "ff9164", "ffe55b", "fc78e8"]
const DEFAULTS = {
	"sens": 1.,
	"fov": 69.,
	"motion": .77,
	"master": .74,
	"music": .62,
	"fx": .88,
	"voices": 1.,
	"mix": 0,
	"quality": 2,
	"level": 1,
	"fs": true,
	"vsync": true,
	"scale": 5,
	"sub": true,
	"compat": false,
	"fps": false,
	"cap": 4,
	"sharpen": .48,
	"ads_sens": 1.,
	"toggle": false,
	"reverse": false,
	"assist": 1,
	"deadzone": .15,
	"rumble": 1.,
	"flash": .81,
	"numbers": true,
	"cue": 0,
	"reticle": 1.,
	"lettering": 1,
	"contrast": false,
	"sway": .91
}
const SCALE = [0., .55, .67, .75, .85, 1.]
var config = DEFAULTS.duplicate()
var profile = ConfigFile.new()
var profile_path = PROFILE
var savepoint = {}
var records = {"best": 0, "round": 0, "clear": 0, "secret": false, "found": 0, "run_ms": 0}
var sound
var ui
var world
var kit
var state = "menu"
var back_to = "menu"
var next_action = ""
var load_progress = .0
var load_text = ""
var time = 0.
var page_time = 0.
var flags = OS.get_cmdline_user_args()
var testing = false
var bot
var edges = {}
var hide_hud = false
var last_cursor = Vector2.INF
var still
var before_photo = ""
var archive_current = -1
var archive_hint = .0
var busy = false
var block_fire = false
var screenshot_note = ""
var note_time = 0.
var pad_mode = false
var pad = preload("res://src/pad.gd").new()
var lost_focus = false
var exiting = false


func _ready():
	get_tree().auto_accept_quit = false
	Input.use_accumulated_input = false
	atlas.init(self)
	DisplayServer.window_set_title("逆潮 · 远岸   /   UNDERTOW   FAR SHORE")
	testing = (
		flags.has("verify")
		or flags.has("tour")
		or flags.has("benchmark")
		or flags.has("audit")
		or flags.has("reel")
		or flags.has("farcheck")
		or flags.has("farlook")
		or flags.has("farfilm")
	)
	if not testing and not flags.has("guest"):
		read_profile()
	if flags.has("windowed"):
		config.fs = false
	if testing:
		config.fs = false
		config.vsync = false
		config.scale = 5
		if flags.has("low"):
			config.quality = 0
		if flags.has("high"):
			config.quality = 1
		if flags.has("hard"):
			config.level = 2
		if flags.has("easy"):
			config.level = 0
		Engine.max_fps = 0
	DisplayServer.window_set_min_size(Vector2i(800, 450))
	sound = Mixer.new()
	add_child(sound)
	if (flags.has("farcheck") or flags.has("farlook")) and not flags.has("audio"):
		sound.enabled = false
	sound.init(config)
	pad.init(self)
	ui = Interface.new()
	ui.app = self
	add_child(ui)
	get_viewport().size_changed.connect(adjust_render)
	if not testing and not flags.has("windowed"):
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN if config.fs else DisplayServer.WINDOW_MODE_WINDOWED
		)
	apply()
	show_state("menu")
	if testing:
		bot = preload("res://shore/qa/helm.gd").new() if flags.has("farcheck") or flags.has("farlook") or flags.has("farfilm") else Verify.new()
		add_child(bot)
		bot.setup(self)


func read_profile():
	var loaded = locker.open(profile_path, ORIGINAL if profile_path == PROFILE else "")
	if locker.restored != "":
		screenshot_note = locker.restored
		note_time = 4.6
	if loaded == null:
		return
	profile = loaded
	bindings.read(profile)
	atlas.read(profile)
	for k in DEFAULTS:
		var val = profile.get_value("settings", k, DEFAULTS[k])
		if typeof(val) == typeof(DEFAULTS[k]) and (not val is float or is_finite(val)):
			config[k] = val
	for k in ["quality", "level", "assist", "lettering", "mix"]:
		config[k] = clampi(config[k], 0, 2)
	for k in ["motion", "master", "voices", "fx", "music", "rumble", "sharpen", "sway", "flash"]:
		config[k] = clampf(config[k], 0., 1.)
	config.cap = clampi(config.cap, 0, CAPS.size() - 1)
	config.cue = clampi(config.cue, 0, CUES.size() - 1)
	config.reticle = clampf(config.reticle, .6, 1.7)
	config.deadzone = clampf(config.deadzone, .05, .4)
	config.ads_sens = clampf(config.ads_sens, .25, 2.)
	config.scale = clampi(config.scale, 0, SCALE.size() - 1)
	config.fov = clampf(config.fov, 55., 95.)
	config.sens = clampf(config.sens, .2, 3.)
	for k in records:
		var value = profile.get_value("records", k, records[k])
		if typeof(value) == typeof(records[k]):
			records[k] = value
	var data = profile.get_value("journey", "checkpoint", {})
	savepoint = {}
	if not data is Dictionary or data.is_empty():
		return
	if not (data.get("zone") in [0, 1, 2, 3] and data.get("difficulty") in [0, 1, 2]):
		return
	for k in ["mods", "logs"]:
		if not data.get(k) is Array:
			return
		for entry in data[k]:
			if entry not in [0, 1, 2]:
				return
	for k in ["kills", "critical", "score", "shots", "hits", "chain", "attempts", "time", "damage"]:
		if not typeof(data.get(k)) in [TYPE_INT, TYPE_FLOAT]:
			return
	savepoint = data


func write_profile():
	if (testing and profile_path == PROFILE) or flags.has("guest"):
		return
	for k in config:
		profile.set_value("settings", k, config[k])
	for k in records:
		profile.set_value("records", k, records[k])
	profile.set_value("journey", "checkpoint", savepoint)
	atlas.write(profile)
	bindings.write(profile)
	var err = locker.store(profile_path, profile)
	if err == OK:
		atlas.survey.changed = false
	else:
		screenshot_note = "存储失败，请检查系统权限"
		note_time = 3.


func store_checkpoint(data):
	savepoint = data.duplicate(true)
	write_profile()


func adjust_render():
	var dims = get_viewport().get_texture().get_size()
	var ratio = SCALE[config.scale]
	if ratio <= 0.:
		var pixels = [1130., 1450., 1664.][config.quality]
		ratio = clamp(pixels / max(1., dims.x), .47, 1.)
	get_viewport().scaling_3d_mode = (
		Viewport.SCALING_3D_MODE_FSR if ratio < .99 else Viewport.SCALING_3D_MODE_BILINEAR
	)
	get_viewport().scaling_3d_scale = ratio
	get_viewport().fsr_sharpness = 1. - config.sharpen


func apply():
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if config.vsync else DisplayServer.VSYNC_DISABLED
	)
	get_viewport().screen_space_aa = (
		Viewport.SCREEN_SPACE_AA_FXAA if config.quality >= 1 else Viewport.SCREEN_SPACE_AA_DISABLED
	)
	get_viewport().msaa_3d = Viewport.MSAA_2X if config.quality == 2 else Viewport.MSAA_DISABLED
	adjust_render()
	set_limit()
	if world:
		world.site.set_quality(config.quality)
		world.fx.level = config.quality
		if world.depth:
			world.depth.set_quality(config.quality)
		if world.weather:
			world.weather.setup(config.quality)
	apply_comfort()
	sound.apply()


func apply_comfort():
	if not world or not world.fx:
		return
	world.fx.flash_factor = config.flash
	if world.expedition and world.pilot:
		world.pilot.rig.radiance = config.flash


func set_limit():
	if not testing:
		Engine.max_fps = CAPS[config.cap] if state in ["play", "photo"] else (144 if state=="loading" else 60)


func show_state(id):
	if atlas and atlas.in_song() and not world.improv and state == "play" and id != state:
		world.pressed.fill(false)
	if state == "settings" and state != id:
		sound.cancel_preview()
	if state in ["archive", "epilogue", "radio", "stamps"] and state != id:
		sound.playback.stop()
	state = id
	set_limit()
	bindings.ads = false
	bindings.listening = -1
	if state == "play":
		apply_comfort()
	page_time = 0.
	ui.reset_menu()
	pad.mode_changed()
	edges.clear()
	block_fire = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	set_mouse()
	if state == "play" and world:
		world.pilot.attack = false


func set_mouse():
	last_cursor = Vector2.INF
	if testing:
		return
	if state in ["play", "photo"]:
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN if config.compat else Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func pointer_delta(e):
	if not config.compat:
		return e.screen_relative if e.screen_relative != Vector2.ZERO else e.relative
	# Some remote and accessibility clients provide only the absolute position.
	# Integrate that position instead of reading the raw relative motion event.
	var size = get_viewport().get_visible_rect().size
	var cursor = e.position
	var previous = last_cursor
	last_cursor = cursor
	if not previous.is_finite():
		return Vector2.ZERO
	var delta = cursor - previous
	if not testing and (cursor.x < 7. or cursor.y < 7. or cursor.x > size.x - 7. or cursor.y > size.y - 7.):
		last_cursor = Vector2.INF
		get_viewport().warp_mouse(size * .5)
	if delta.length() > max(size.x, size.y) * .35:
		return Vector2.ZERO
	return delta


func focus_game():
	if world == null or world.pilot == null:
		return
	show_state("play")
	if lost_focus and not testing:
		show_state("pause")


func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_clean()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		lost_focus = true
		if state == "photo" and not testing:
			photo_out()
		if state == "play" and not testing:
			show_state("pause")
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		lost_focus = false


func stage(progress, label):
	load_progress = progress
	load_text = label
	await get_tree().process_frame
	await get_tree().process_frame


func launch(data = {}, arena = false):
	if busy:
		return
	next_action = "arena" if arena else "campaign"
	busy = true
	hide_hud = false
	show_state("loading")
	await stage(.04, "接入海事频道")
	if kit == null:
		kit = Kit.new()
	if world == null:
		world = Game.new()
		add_child(world)
		await stage(.19, "校准光学传感器")
		world.prepare(self, kit)
		await stage(.28, "定位环心信号")
		world.site.build_horizon()
		await stage(.47, "展开防波堤")
		world.site.build_dock()
		await stage(.62, "连接双流泵站")
		world.site.build_hall()
		await stage(.77, "锁定日冕环台")
		world.site.build_halo()
		await stage(.89, "同步潜水服")
		world.add_pilot()
	sound.begin()
	world.begin(data, arena)
	await stage(1., "通讯已建立")
	busy = false
	focus_game()


func start_trial():
	if busy or world:
		return
	busy = true
	next_action = "track"
	hide_hud = false
	show_state("loading")
	await stage(.05, "接入夜航频道")
	if kit == null:
		kit = Kit.new()
	world = preload("res://src/time_trial.gd").new()
	add_child(world)
	world.prepare(self, kit)
	await stage(.18, "观测极光带")
	world.site.build_polar()
	await stage(.37, "架设浮动平台")
	world.site.build_run()
	await stage(.61, "连接弧光隧道")
	world.site.build_tunnel()
	await stage(.88, "同步个人最佳轨迹")
	world.add_pilot()
	sound.begin()
	world.begin()
	await stage(1., "航线开放")
	busy = false
	focus_game()


func home():
	if atlas.survey.changed: write_profile()
	atlas.offline = false
	sound.playback.stop()
	sound.playback.stream_paused = false
	if world and world.endless:
		save_record()
	sound.stop_voice()
	if world:
		if world.has_method("close_audio"): world.close_audio()
		world.queue_free()
		world = null
	hide_hud = false
	show_state("menu")


func offer():
	show_state("upgrade")


func save_record():
	records.round = max(records.round, world.round_num)
	records.best = max(records.best, world.score)
	write_profile()


func failed():
	if world.endless:
		save_record()
	show_state("down")


func complete():
	records["clear"] = int(records.get("clear", 0)) + 1
	records.secret = records.secret or world.secret
	store_checkpoint({})
	show_state("success")


func change(key, direction):
	var up = 1 if direction > 0 else -1
	match key:
		"fs":
			config.fs = not config.fs
			if not testing:
				DisplayServer.window_set_mode(
					DisplayServer.WINDOW_MODE_FULLSCREEN if config.fs else DisplayServer.WINDOW_MODE_WINDOWED
				)
		"compat":
			config.compat = not config.compat
			set_mouse()
			screenshot_note = "鼠标输入    /    " + ("兼容" if config.compat else "原始")
			note_time = 1.7
		"vsync", "fps", "sub", "toggle", "reverse", "numbers", "contrast":
			config[key] = not config[key]
		"quality", "assist", "lettering", "mix":
			config[key] = posmod(config[key] + up, 3)
		"cue":
			config.cue = posmod(config.cue + up, CUES.size())
		"cap":
			config.cap = posmod(config.cap + up, CAPS.size())
		"ads_sens":
			config.ads_sens = clampf(snappedf(config.ads_sens + up * .05, .05), .25, 2.)
		"deadzone":
			config.deadzone = clampf(snappedf(config.deadzone + up * .025, .025), .05, .4)
		"reticle":
			config.reticle = clampf(snappedf(config.reticle + up * .1, .1), .6, 1.7)
		"scale":
			config.scale = posmod(config.scale + up, SCALE.size())
		"fov":
			config.fov = clamp(config.fov + up * 2., 55., 95.)
		"sens":
			config.sens = clamp(snapped(config.sens + up * .1, .1), .2, 3.)
		"motion", "music", "voices", "master", "fx", "rumble", "flash", "sway", "sharpen":
			config[key] = clamp(snapped(config[key] + up * .05, .05), 0., 1.)
		_:
			return
	if key == "quality":
		apply()
	elif key in ["scale", "sharpen"]:
		adjust_render()
	elif key == "cap":
		set_limit()
	elif key == "vsync":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if config.vsync else DisplayServer.VSYNC_DISABLED)
	elif key in ["music", "voices", "master", "fx", "mix"]:
		sound.apply()
	elif key == "flash":
		apply_comfort()
	elif key == "rumble":
		pad.rumble(.32, .58, .14)
	write_profile()
	sound.one("hover")


func command(key):
	if busy:
		return
	sound.one("click", -3.)
	if key.begins_with("study."):
		ui.study(key.trim_prefix("study."))
		return
	if atlas.command(key):return
	if key.begins_with("option."):
		ui.option(key)
		return
	if key.begins_with("record_"):
		var id = int(key.trim_prefix("record_"))
		if records.found & (1 << id):
			if archive_current == id and sound.playback.playing:
				sound.playback.stop()
			else:
				archive_current = id
				sound.play_log(id)
		else:
			archive_hint = 2.1
		return
	if key.begins_with("set_"):
		change(key.trim_prefix("set_"), 1)
		return
	match key:
		"track":
			start_trial()
		"campaign", "arena":
			next_action = key
			show_state("level")
			ui.selection = config.level
		"story", "standard", "veteran":
			config.level = ["story", "standard", "veteran"].find(key)
			write_profile()
			if next_action == "campaign" and not savepoint.is_empty():
				show_state("replace")
			else:
				launch({}, next_action == "arena")
		"new":
			launch({}, false)
		"continue":
			launch(savepoint)
		"settings", "guide", "credits", "archive":
			archive_current = -1
			archive_hint = .0
			back_to = state
			show_state(key)
			if key == "settings": ui.select_page(0)
		"photo":
			photo_in()
		"resume":
			focus_game()
		"quit":
			quit_clean()
		"home":
			home()
		"back":
			go_back()
		"restart":
			world.retry()
			focus_game()
		"retry":
			if world.endless:
				world.begin({"difficulty": world.difficulty}, true)
			else:
				world.retry()
			focus_game()
		"amp", "hull", "drive":
			world.take_upgrade(["amp", "hull", "drive"].find(key))
			focus_game()
		"again":
			launch({"difficulty": world.difficulty}, false)
		"defaults":
			var was = config.fs
			config.merge(DEFAULTS, true)
			config.fs = was
			apply()
			write_profile()


func go_back():
	if state == "settings" and ui.restore_prompt:
		ui.restore_prompt = false
		return
	if state == "survey":
		ui.study("leave")
		return
	if atlas.back():return
	match state:
		"play":
			show_state("pause")
		"pause":
			focus_game()
		"photo":
			photo_out()
		"settings", "guide", "credits", "archive":
			show_state(back_to)
		"level":
			show_state("menu")
		"replace":
			show_state("level")
		"success", "down", "time_result":
			home()


func photo_in():
	if not world or world.mode == world.RETURN or state not in ["play", "pause"]:
		return
	if world.expedition and world.overture:return
	if atlas.on_channel() and world.sailing:return
	before_photo = state
	still = preload("res://shore/ui/viewfinder.gd").new() if world.expedition else preload("res://src/photograph.gd").new()
	still.init(world)
	show_state("photo")


func photo_out():
	if still:
		still.restore()
		still = null
	if before_photo == "pause":
		show_state("pause")
	else:
		focus_game()


func _input(e):
	if not ui or testing or exiting:
		return
	if e is InputEventJoypadButton or e is InputEventJoypadMotion:
		pad.input(e)
		return
	if not e is InputEventMouseMotion or e.relative.length() > 1.:
		pad_mode = false
	route_input(e)


# Synthetic keyboard and accessibility interfaces can send logical keys
# without a scan code. Layout-dependent movement accepts either channel.
static func held(key):
	return Input.is_physical_key_pressed(key) or Input.is_key_pressed(key)


func route_input(e, device_action = false):
	if state == "settings" and bindings.listening >= 0:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			bindings.listening = -1
		elif e is InputEventKey and e.pressed and not e.echo:
			if device_action and e.keycode != KEY_ESCAPE:
				return
			if bindings.capture(e):
				write_profile()
				sound.one("click", -3.)
		return
	if not device_action and state in ["play", "tactics", "wheels", "voyage_log", "directory", "deep_guide", "pilotage"]:
		e = bindings.translate(e, state != "play")
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_P:
			if state == "photo":
				photo_out()
			else:
				photo_in()
			return
		if e.keycode == KEY_F8:
			change("compat", 1)
			return
		if e.keycode == KEY_F11:
			change("fs", 1)
			return
		if e.keycode == KEY_F3:
			change("fps", 1)
			return
		if e.keycode == KEY_F12:
			screenshot()
			return
		if e.keycode == KEY_ESCAPE:
			go_back()
			return
	if atlas.input_event(e):return
	if state == "photo":
		still.focus(e)
		return
	if state != "play":
		ui.handle(e)
		return
	if atlas.on_channel() and world.sailing:return
	if world.mode == world.RETURN or (world.expedition and world.overture):
		return
	if world.racing and e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_T:
			world.retry()
			edges.clear()
			return
		if e.keycode == KEY_G:
			world.pace.replay_on = not world.pace.replay_on
			world.hint("个人最佳影子    /    " + ("开" if world.pace.replay_on else "关"), 1.48)
			return
	if e is InputEventMouseMotion:
		world.pilot.look(pointer_delta(e))
	elif e is InputEventMouseButton:
		if not e.pressed:
			if e.button_index == MOUSE_BUTTON_LEFT:
				block_fire = false
			return
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				edges.slot = posmod(world.pilot.selected + 2, 3)
			MOUSE_BUTTON_WHEEL_DOWN:
				edges.slot = (world.pilot.selected + 1) % 3
			MOUSE_BUTTON_LEFT:
				edges.tap = true
			MOUSE_BUTTON_RIGHT:
				if config.toggle:
					bindings.ads = not bindings.ads
			MOUSE_BUTTON_XBUTTON1:
				edges.dash = true
	elif e is InputEventKey and e.pressed and not e.echo:
		var code = e.keycode
		if (
			code
			not in [
				KEY_E, KEY_Q, KEY_F, KEY_R, KEY_SHIFT, KEY_CTRL, KEY_C, KEY_SPACE, KEY_1, KEY_2, KEY_3, KEY_H
			]
		):
			code = e.physical_keycode
		match code:
			KEY_ESCAPE:
				go_back()
			KEY_E:
				edges.use = true
			KEY_Q:
				edges.pulse = true
			KEY_F:
				edges.parry = true
			KEY_R:
				edges.reload = true
			KEY_SHIFT:
				edges.dash = true
			KEY_CTRL, KEY_C:
				edges.slide = true
			KEY_SPACE:
				edges.jump = true
			KEY_1:
				edges.slot = 0
			KEY_2:
				edges.slot = 1
			KEY_3:
				edges.slot = 2
			KEY_H:
				hide_hud = not hide_hud


func input_packet():
	var move_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if not testing:
		move_dir.x += float(held(bindings.physical(KEY_D))) - float(held(bindings.physical(KEY_A)))
		move_dir.y += float(held(bindings.physical(KEY_S))) - float(held(bindings.physical(KEY_W)))
	var cmd = {
		"move": move_dir.limit_length(),
		"slot": -1,
		"jump": false,
		"dash": false,
		"slide": false,
		"use": false,
		"pulse": false,
		"reload": false,
		"tap": false,
		"shoot": false,
		"duck": false,
		"aim": false
	}
	if not testing:
		cmd.duck = held(bindings.physical(KEY_CTRL)) or (KEY_C not in bindings.mapped and held(KEY_C))
		cmd.rise = held(bindings.physical(KEY_SPACE))
		cmd.aim = bindings.ads if config.toggle else Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		cmd.shoot = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not block_fire
	else:
		cmd.move = Vector2.ZERO
	cmd.merge(edges, true)
	edges.clear()
	return cmd


func _physics_process(dt):
	if state != "play" or exiting:
		return
	var cmd = input_packet()
	if world.mode != world.RETURN and not (world.expedition and world.overture):
		pad.movement(cmd, dt)
	if bot:
		bot.drive(cmd, dt)
	if state == "play" and not exiting:
		world.tick(dt, cmd)


func _process(dt):
	if exiting:
		return
	time += dt
	page_time += dt
	note_time = max(0., note_time - dt)
	archive_hint = max(0., archive_hint - dt)
	pad.tick(dt)
	if state == "photo" and not testing:
		still.move(dt)
	atlas.tick_story(dt)
	sound.update(dt, state, world)
	ui.queue_redraw()
	if bot:
		bot.step(dt)


func screenshot():
	if still and still.taking:return
	var stamp = (
		Time.get_datetime_string_from_system().replace(":", "-") + "_%03d" % (Time.get_ticks_msec() % 1000)
	)
	if still:
		still.taking = true
	ui.queue_redraw()
	var dir = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("UNDERTOW")
	if testing:
		if not flags.has("farlook"):
			if still:still.taking = false
			return
		dir = bot.result_dir
		stamp = "shutter"
	DirAccess.make_dir_recursive_absolute(dir)
	await RenderingServer.frame_post_draw
	var pixels = get_viewport().get_texture().get_image()
	if still and still.has_method("crop"): pixels = still.crop(pixels)
	var ok = pixels.save_png(dir.path_join(stamp + ".png"))
	if still:
		still.taking = false
	screenshot_note = "已保存到「图片 / UNDERTOW」" if ok == OK else "截图保存失败"
	note_time = 2.


func quit_clean(code = 0):
	if exiting:
		return
	exiting = true
	if atlas.survey.changed: write_profile()
	if world and world.endless:
		save_record()
	if world and world.has_method("close_audio"): world.close_audio()
	if sound:
		sound.release()
	# In Movie Maker mode the mixer advances one rendered frame at a time.
	if flags.has("farfilm"):
		for n in 11: await get_tree().process_frame
	var deadline = Time.get_ticks_msec() + 165
	while Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	get_tree().quit(code)
