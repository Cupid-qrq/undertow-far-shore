extends Node
# Deterministic test harness. Runs only with an explicit user argument and
# never reads or writes the player's settings or progress.
var app
var ticks = 0
var frames = 0
var already = false
var guide = 0
var elapsed = .0
var zone = -1
var bot_path = []
var result_dir = ""
var timeout = 245.
var lastpos = Vector3.ZERO
var stalled = 0.
var route_id = -1
var collect = false
var reverse_pumps = false
var moderate = false
var drift_test = false
var locked_enemy = -1
var held_seconds = .0
var reaction = 0.
var reel
var races
var last_foe_id = -1
var arena_goal = 6
var progress_track = 0
var switch_at = 7.5
var errors = 0
var test_seed = 713
var pending = {}
var audit_checks = 0


func setup(owner_app):
	app = owner_app
	collect = app.flags.has("collect")
	reverse_pumps = app.flags.has("reverse")
	moderate = app.flags.has("moderate")
	drift_test = app.flags.has("drift")
	for f in app.flags:
		if f.begins_with("seed="):
			test_seed = int(f.substr(5))
	seed(test_seed)
	result_dir = (
		ProjectSettings.globalize_path("res://../qa")
		if OS.has_feature("editor")
		else OS.get_user_data_dir().path_join("qa")
	)
	for flag in app.flags:
		if flag.begins_with("dir="):
			result_dir = flag.substr(4)
	DirAccess.make_dir_recursive_absolute(result_dir)
	app.sound.enabled = not app.flags.has("verify") or app.flags.has("movie")
	if app.flags.has("night"):
		races = preload("res://src/run_checks.gd").new()
		add_child(races)
		races.setup(app, self)
		return
	if app.flags.has("verify"):
		if app.flags.has("survival"):
			app.next_action = "arena"
		app.call_deferred("command", ["story", "standard", "veteran"][app.config.level])
	print("VERIFY START ", app.flags, " ", result_dir)
	if app.flags.has("reel"):
		reel = preload("res://src/reel.gd").new()
		add_child(reel)
		reel.setup(app)


func step(dt):
	frames += 1
	if races:
		races.frame()
		return
	if reel:
		reel.frame(dt)
		return
	if app.flags.has("verify"):
		if app.flags.has("survival") and app.state == "play" and app.world.round_num > arena_goal:
			print("SURVIVAL PASS rounds=", arena_goal, " ", app.world.snapshot())
			app.quit_clean()
			return
		if app.state == "upgrade":
			print("UPGRADE ", app.world.current_zone, " ", app.world.pilot.position, " ", app.world.seconds)
			app.command("amp")
		if app.state == "down":
			print("DEFEAT ", app.world.pilot.position, " ", app.world.snapshot())
			app.quit_clean(2)
		if app.state == "success":
			print("STORY CLEAR ", app.world.snapshot(), " secret=", app.world.secret)
			app.quit_clean(0 if not collect or app.world.secret else 4)
		if frames > 29000:
			print("TIMEOUT ", app.state)
			app.quit_clean(3)
		return
	if app.flags.has("audit") and not already:
		already = true
		audit()
		return
	if app.flags.has("tour") and not already:
		already = true
		if app.flags.has("epilogue"):
			farewell()
		elif app.flags.has("echo"):
			echo_test(true)
		elif app.flags.has("breach"):
			waterwall()
		elif app.flags.has("optics"):
			optics()
		else:
			tour()
	if app.flags.has("benchmark") and not already:
		already = true
		bench()


func pause_frames(n):
	for i in n:
		await get_tree().process_frame


func shot(id, n = 12):
	await pause_frames(n)
	await RenderingServer.frame_post_draw
	var im = get_viewport().get_texture().get_image()
	var error = im.save_png(result_dir.path_join(id + ".png"))
	print("CAPTURE ", id, " ", im.get_size(), " ", error)


func begin_ending(w):
	w.begin({"zone": 2, "logs": [0, 1, 2]})
	w.events.clear()
	w.radio_queue.clear()
	w.pilot.position = w.Site.TERM_END + Vector3.BACK * 2.
	w.mode = w.SHUTDOWN
	w.finish()


func farewell():
	app.command("standard")
	while app.state == "loading":
		await get_tree().process_frame
	var w = app.world
	begin_ending(w)
	for moment in [-2.34, 1.676, 3.25, 4.235, 5.58, 7.01, 8.99]:
		while w.return_time < w.arrival + moment and app.state == "play":
			await get_tree().process_frame
		await shot("berth_%03d" % round(moment * 10.), 0)
	while app.state == "play":
		await get_tree().process_frame
	await shot("arrival", 32)
	app.quit_clean()


func force_open(w):
	w.begin({"zone": 1, "mods": [1]})
	w.pilot.position = Vector3(0., .041, -76.71)
	w.pilot.pitch = .218
	w.chapter_timer = .0
	w.notify_timer = .0
	w.events.clear()
	w.busy = true
	w.take_upgrade(0)


func echo_test(render):
	if render:
		app.command("standard")
		while app.state == "loading":
			await get_tree().process_frame
	var w = app.world
	var p = w.pilot
	w.begin({})
	p.position = Vector3(-1.56, .04, 27.16)
	p.pitch = .061
	w.chapter_timer = .0
	w.notify_timer = .0
	pending = {"move": Vector2(.259, .79), "shoot": true}
	var rate = 60 if render else 90
	await pause_frames(int(rate * 1.36))
	pending.clear()
	var d = w.spawn(3, Vector3(3., 3.42, 17.71))
	d.bound = true
	d.active = true
	d.birth = .0
	d.shell.scale = Vector3.ONE * d.rad
	d.cooldown = 8.
	p.energy(100.)
	p.aim_at(Vector3(.0, 1.21, 26.))
	key(KEY_Q)
	await pause_frames(int(rate * .36))
	expect("path playback", w.echo.node.visible and w.echo.node.position.distance_to(p.position) > 4.4)
	expect("time shifted damage", d.hp < d.cap and w.echo.hits > 0)
	if render:
		await shot("echo", 7)
		await shot("echo_close", 18)
		await shot("echo_over", 64)
		print("ECHO hits=", w.echo.hits)
		app.quit_clean(errors)
		return
	var barrier = StaticBody3D.new()
	w.add_child(barrier)
	w.site.collision(Vector3(0., 4., 23.), Vector3(22., 9., .47), Vector3.ZERO, barrier)
	await pause_frames(3)
	var prev = d.hp
	var count = w.echo.launched
	await pause_frames(48)
	expect("echo respects occlusion", w.echo.launched > count and d.hp == prev)
	barrier.queue_free()
	await pause_frames(68)
	expect("echo ends", not w.echo.emitting and not w.echo.visible)
	w.begin({"zone": 3})
	expect("clear on immersion", w.echo.live.is_empty() and w.echo.queued.is_empty())
	force_open(w)
	await pause_frames(10)
	expect(
		"tide camera on",
		w.breach.active and w.breach.pocket.render_target_update_mode == SubViewport.UPDATE_ALWAYS
	)
	p.position = Vector3(.0, 2.52, -86.8)
	await pause_frames(4)
	expect(
		"tide camera off",
		(
			w.mode == w.DIVE
			and not w.breach.active
			and w.breach.pocket.render_target_update_mode == SubViewport.UPDATE_DISABLED
		)
	)


func waterwall():
	app.command("standard")
	while app.state == "loading":
		await get_tree().process_frame
	var w = app.world
	var p = w.pilot
	force_open(w)
	await shot("rising", 64)
	await shot("outside", 91)
	p.position = Vector3(1.07, .34, -80.75)
	await shot("tide", 143)
	p.position = Vector3(-1.89, .31, -81.17)
	p.pitch = .436
	await shot("tide_port", 82)
	p.position = Vector3(1.94, 1.62, -84.275)
	await shot("tide_right", 99)
	app.photo_in()
	w.breach.tick(.0, p.camera, 2)
	await shot("tide_still", 16)
	app.photo_out()
	p.position = Vector3(.0, 2.52, -86.8)
	await shot("after_pass", 136)
	print("PASSAGE ", w.immersed, " active=", w.breach.active)
	app.quit_clean()


func optics():
	app.command("standard")
	while app.state == "loading":
		await get_tree().process_frame
	var w = app.world
	var p = w.pilot
	w.begin({})
	p.pitch = .116
	await shot("hip", 117)
	pending = {"aim": true}
	await shot("ads", 29)
	p.pick(2)
	await shot("scope", 61)
	pending = {}
	await shot("vanta", 35)
	p.pick(1)
	await shot("rift", 27)
	w.begin({"zone": 1})
	p.position = Vector3(-12., 4.26, -52.)
	p.pitch = .09
	p.yaw = -.84
	await shot("pump_side", 74)
	app.show_state("pause")
	app.command("guide")
	await shot("guide")
	app.go_back()
	app.command("settings")
	await shot("menu_settings")
	app.go_back()
	app.command("home")
	app.records.found = 7
	await shot("resume_menu", 52)
	app.command("credits")
	await shot("credits")
	app.quit_clean()


func tour():
	await shot("title", 38)
	app.records.found = 7
	app.command("archive")
	app.command("record_1")
	app.ui.selection = 1
	await shot("archives")
	app.command("back")
	app.command("settings")
	await shot("options")
	app.command("back")
	app.command("campaign")
	await shot("level")
	app.command("standard")
	while app.state == "loading":
		await get_tree().process_frame
	await shot("entry", 36)
	await shot("dock_game", 168)
	app.show_state("pause")
	await shot("pause")
	app.command("resume")
	app.world.pilot.position = Vector3(0., .03, 15.)
	app.world.pilot.pitch = .12
	await shot("battle", 92)
	app.world.begin({"zone": 1})
	await shot("pump", 61)
	app.world.pilot.position = Vector3(-16., 4.02, -57.4)
	app.world.pilot.aim_at(Vector3(-16., 5.47, -60.))
	await shot("link", 21)
	app.world.begin({"zone": 3})
	await shot("deep", 294)
	app.world.pilot.position = Vector3(-9., -80., 12.)
	app.world.pilot.aim_at(Vector3(3., -71., -2.))
	await shot("mammal", 145)
	app.photo_in()
	app.still.cam.fov = 80.
	app.still.grid = 1
	await shot("photo", 15)
	app.photo_out()
	app.world.begin({"zone": 2})
	await shot("boss", 185)
	app.world.pilot.position = Vector3(4., 6.1, -106.)
	app.world.pilot.aim_at(Vector3(0., 14., -123.))
	app.world.pilot.pick(2)
	await shot("whale", 38)
	app.offer()
	await shot("upgrade")
	app.failed()
	await shot("down")
	app.complete()
	await shot("success")
	app.quit_clean()


func bench():
	app.command("standard")
	while app.state == "loading":
		await get_tree().process_frame
	var w = app.world
	print(
		"DEVICE ",
		RenderingServer.get_video_adapter_name(),
		" viewport=",
		get_viewport().size,
		" scale=",
		get_viewport().scaling_3d_scale
	)
	var viewport = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	for i in [0, 1, 3, 2, 4]:
		if i == 4:
			force_open(w)
			w.site.open_gate(1, true)
			w.pilot.position = Vector3(0., 1.018, -82.2)
			w.breach.tick(3.12, w.pilot.camera, app.config.quality)
		else:
			w.begin({"zone": i})
			w.pilot.position = [
				Vector3(0., .1, 15.4), Vector3(0., .1, -42.), Vector3(0., 6.1, -103.), Vector3(0., -82., 15.)
			][i]
			w.pilot.pitch = [.1, .11, .25, .22][i]
		if i == 3:
			w.send_group([[0, 5., -79., -1.], [2, -6., -78., 3.], [1, 2., -77., -.1]])
		if i == 2:
			w.send_group([[1, 12., 10., -115.], [0, -9., 11., -124.]])
		await pause_frames(166)
		var start_time = w.seconds
		var data = []
		var gpu_ms = []
		var last = Time.get_ticks_usec()
		for k in 460:
			await get_tree().process_frame
			var now = Time.get_ticks_usec()
			gpu_ms.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
			data.append((now - last) * .001)
			last = now
		var mean = float(data.reduce(func(a, b): return a + b, 0.)) / data.size()
		data.sort()
		gpu_ms.sort()
		print("GPU ms median=", gpu_ms[230], " p95=", gpu_ms[437])
		print(
			"PERF ",
			i,
			" mean=",
			mean,
			" fps=",
			1000. / mean,
			" med=",
			data[230],
			" p95=",
			data[437],
			" p99=",
			data[455],
			" draws=",
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			" actual_s=",
			w.seconds - start_time,
			" physics=",
			Engine.physics_ticks_per_second,
			" enemies=",
			w.foes.size()
		)
	app.quit_clean()


func drive(cmd, dt):
	var w = app.world
	var p = w.pilot
	ticks += 1
	if races:
		races.drive(cmd, dt)
		return
	if reel:
		reel.drive(cmd, dt)
		return
	if app.flags.has("audit"):
		cmd.merge(pending, true)
		return
	if app.flags.has("tour"):
		cmd.merge(pending, true)
		return
	if app.flags.has("benchmark"):
		p.grace = 1.
		p.yaw = sin(w.seconds * .91) * .48
		cmd.shoot = true
		return
	if not app.flags.has("verify"):
		return
	elapsed += dt
	if ticks % 450 == 0 or zone != w.mode:
		print(
			"TICK ",
			ticks,
			" mode=",
			w.mode,
			" pos=",
			p.position,
			" hp=",
			p.health + p.shield,
			" kills=",
			w.kills,
			" queue=",
			w.events.size(),
			" enemies=",
			w.foes.size(),
			" goal=",
			w.objective
		)
		if w.foes.size() > 0 and ticks % 450 == 0:
			print(" enemy ", w.foes.front().position)
		zone = w.mode
	if elapsed > timeout:
		print("STALLED ", w.mode, " ", p.position, " ", w.objective)
		app.quit_clean(3)
		return
	var next = p.position
	if route_id != w.mode:
		route_id = w.mode
		guide = 0
		match w.mode:
			w.LAND:
				bot_path = [Vector3(0, 0, 17.)]
			w.YARD:
				bot_path = [Vector3(0, 0, 12.)]
			w.TO_PUMP:
				bot_path = [Vector3(-2., 0., -15.), Vector3(-2., 0., -23.), Vector3(0, 0, -33.)]
			w.PUMP:
				var s = -1. if reverse_pumps else 1.
				bot_path = [
					Vector3(0, 0, -41.),
					Vector3(-15.94 * s, 0, -41.),
					Vector3(-15.94 * s, 4., -57.95),
					Vector3(-15.94 * s, 4., -52.),
					Vector3(-15.94 * s, 0., -41.),
					Vector3(15.94 * s, 0., -41.),
					Vector3(15.94 * s, 4., -57.95),
					Vector3(15.94 * s, 4., -63.),
					Vector3(15.94 * s, 0., -77.),
					Vector3(0., 0., -77.)
				]
				if collect:
					bot_path = (
						[
							Vector3(0., 0., -42.),
							Vector3(6.7, 0, -44.),
							Vector3(6.7, 0, -55.),
							Vector3(12., 0., -56.5),
							Vector3(18.7, 0., -58.7),
							Vector3(10., 0., -55.2),
							Vector3(6.7, 0., -55.),
							Vector3(6.7, 0., -42.)
						]
						+ bot_path
					)
			w.TO_HALO:
				bot_path = [Vector3(0., 0., -77.), Vector3(0., 6., -102.)]
			w.DIVE:
				bot_path = [
					Vector3(-6., -81., 20.),
					Vector3(-15., -85., 8.),
					Vector3(15.4, -76., -6.),
					Vector3(0., -82., -26.5),
					Vector3(0., -79., -37.)
				]
			w.RISE:
				bot_path = [Vector3(0., 6., -102.)]
			w.HALO:
				bot_path = [Vector3(0., 6., -107.)]
			w.SHUTDOWN:
				bot_path = [Vector3(0., 6., -135.)]
				if collect:
					bot_path = [
						Vector3(-12.75, 6., -106.34),
						Vector3(-16.5, 6., -108.),
						Vector3(-16.8, 8.45, -119.),
						Vector3(-16.51, 6., -130.),
						Vector3(0., 6., -135.)
					]
			_:
				bot_path = []
	if w.mode == w.YARD and w.cleared and bot_path.size() == 1:
		if collect:
			bot_path.append_array(
				[
					Vector3(0., 0., 15.8),
					Vector3(-15.7, 0., 16.5),
					Vector3(-15.5, 3.2, -5.),
					Vector3(-18.95, 3.2, -5.22),
					Vector3(-15.71, 3.2, -6.),
					Vector3(-15.74, 0., -18.),
					Vector3(-1.55, 0., -18.),
					Vector3(-1.34, 0., -15.5)
				]
			)
		else:
			bot_path.append_array([Vector3(.78, 0., 4.), Vector3(.14, 0., -12.9)])
	if w.prompt.length() > 0:
		if w.log_id >= 0 or not collect or w.interact_id != 0 or w.collected.has(0):
			cmd.use = true
	if w.collected.size() != progress_track:
		progress_track = w.collected.size()
		print("ARCHIVE ", w.collected, " at ", p.position)
	if guide < bot_path.size():
		next = bot_path[guide]
		var delta = (next - p.position) * (Vector3.ONE if w.immersed else Vector3(1, 0, 1))
		if delta.length() < .64:
			guide += 1
		else:
			if lastpos.distance_to(p.position) < .014:
				stalled += dt
			else:
				stalled = 0.
			if stalled > .46:
				cmd.jump = true
			lastpos = p.position
	var best = null
	var nearest = 100.
	var eye = p.camera.global_position
	for d in w.foes:
		if not d.active or d.shielded:
			continue
		var dist = eye.distance_to(d.eye_pos())
		if drift_test and d.id == locked_enemy:
			dist *= .53
		if w.trace(eye, d.eye_pos()).is_empty() and dist < nearest:
			best = d
			nearest = dist
	if best:
		var prev_yaw = p.yaw
		var prev_pitch = p.pitch
		p.aim_at(best.eye_pos())
		cmd.shoot = true
		cmd.aim = true
		cmd.pulse = p.charge >= 100.
		if moderate:
			if last_foe_id != best.id:
				reaction = .29
				last_foe_id = best.id
			reaction -= dt
			cmd.shoot = reaction <= 0.
			p.pitch += .037 * sin(elapsed * 4.46)
			p.yaw += .048 * sin(elapsed * 8.4)
			if p.charge >= 100. and w.foes.size() == 1 and not best.boss:
				cmd.pulse = false
			if elapsed >= switch_at:
				cmd.slot = (p.selected + 1) % 3
				switch_at = elapsed + 7.25
			if p.shield < 43. and not w.bolts.is_empty() and p.position.distance_to(w.bolts.front()[0]) < 4.5:
				cmd.parry = true
		if drift_test:
			if best.id != locked_enemy:
				held_seconds = .0
				locked_enemy = best.id
			held_seconds += dt
			var focus = smoothstep(.83, 2.7, held_seconds)
			var wave = lerp(.107, .032, focus)
			var y = wrapf(p.yaw - prev_yaw, -PI, PI)
			var x = p.pitch - prev_pitch
			p.yaw = prev_yaw + clamp((y + sin(elapsed * 6.54) * wave) * 11., -3.2, 3.2) * dt
			p.pitch = prev_pitch + clamp((x + sin(elapsed * 5.13) * wave * .84) * 10., -2.3, 2.3) * dt
			cmd.shoot = held_seconds > .39 and abs(y) < .24 and abs(x) < .22
			cmd.aim = nearest > 12. and held_seconds > .33
			cmd.pulse = p.charge >= 100. and w.foes.size() >= 2
			if not w.bolts.is_empty() and p.position.distance_to(w.bolts.front()[0]) < 5.4:
				cmd.parry = p.shield < 25.
	elif p.ammo[0] < 16:
		cmd.reload = true
	if w.waves.size() > 0:
		var edge = w.waves.front()
		var left = ((p.position - edge[0]) * Vector3(1., 0., 1.)).length() - edge[1]
		if left > 4.1 and left < 5.1:
			cmd.jump = true
	if w.immersed:
		var dest = next - p.position
		if dest.length() > .36:
			if not best:
				p.aim_at(next + Vector3.UP * 1.64)
				cmd.move = Vector2(0., -1.)
			else:
				var horizontal = dest.rotated(Vector3.UP, -p.yaw)
				cmd.move = Vector2(horizontal.x, horizontal.z).normalized()
				cmd.rise = dest.y > .42
				cmd.duck = dest.y < -.42
		return
	var move = (next - p.position) * Vector3(1, 0, 1)
	if move.length() > .18:
		move = move.rotated(Vector3.UP, -p.yaw).normalized()
		cmd.move = Vector2(move.x, move.z)

	elif not best and not w.foes.is_empty() and not w.cleared and w.mode not in [w.SURVIVE, w.HALO]:
		move = (w.foes.front().position - p.position) * Vector3(1, 0, 1)
		move = move.rotated(Vector3.UP, -p.yaw).normalized()
		cmd.move = Vector2(move.x, move.z)


func expect(name, value):
	audit_checks += 1
	if not value:
		print("FAIL ", name)
		errors += 1
	else:
		print("OK   ", name)


func key(code):
	var e = InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = true
	app.route_input(e)


func pad_button(b):
	var event = InputEventJoypadButton.new()
	event.button_index = b
	event.pressed = true
	app.pad.input(event)
	event.pressed = false
	app.pad.input(event)


func pad_axis(axis, n):
	var event = InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = n
	app.pad.input(event)


func audit():
	app.profile_path = result_dir.path_join("audit_profile.cfg")
	await pause_frames(4)
	app.command("settings")
	app.change("sens", 1)
	app.change("fov", 1)
	app.change("quality", -1)
	app.change("sub", -1)
	expect("settings apply", app.config.quality == 1 and not app.config.sub and app.config.fov == 71.)
	app.config.sens = .4
	app.read_profile()
	expect("settings persisted in isolated profile", abs(app.config.sens - 1.1) < .01)
	key(KEY_ESCAPE)
	expect("settings back", app.state == "menu")
	app.command("campaign")
	app.command("standard")
	while app.state == "loading":
		await get_tree().process_frame
	await pause_frames(18)
	var w = app.world
	var p = w.pilot
	expect("land spawn", p.is_on_floor() and w.mode == w.LAND and w.foes.is_empty())
	key(KEY_ESCAPE)
	var base = p.global_position
	pending = {"move": Vector2(0., -1.)}
	await pause_frames(36)
	expect("pause halts physics", p.global_position == base and app.state == "pause")
	key(KEY_ESCAPE)
	await pause_frames(31)
	expect("move forward", p.position.z < base.z - 1.8)
	key(KEY_CTRL)
	await pause_frames(12)
	expect("slide", p.slide > 0. and p.crouch > .6)
	pending.clear()
	key(KEY_SPACE)
	await pause_frames(24)
	var y = p.position.y
	expect("jump", y > .91)
	key(KEY_SPACE)
	await pause_frames(21)
	expect("air jump", not p.double_jump and p.position.y > y + 1.)
	key(KEY_SHIFT)
	await pause_frames(15)
	expect("dash", p.dash_count == 1 and p.dash > 0. and p.grace > 0.)
	await pause_frames(5)
	key(KEY_SHIFT)
	await pause_frames(15)
	expect("second dash", p.dash_count == 0)
	w.begin({})
	await pause_frames(20)
	var mouse = InputEventMouseMotion.new()
	mouse.screen_relative = Vector2(20., -10.)
	app.route_input(mouse)
	expect("mouse look", p.yaw < 0 and p.pitch > .089)
	key(KEY_F8)
	var original_angle = p.yaw
	mouse.position = Vector2(810., 430.)
	app.route_input(mouse)
	mouse.position = Vector2(913., 463.)
	app.route_input(mouse)
	expect("absolute pointer fallback", p.yaw < original_angle - .045 and app.config.compat)
	key(KEY_F8)
	for i in range(3):
		key(KEY_1 + i)
		await pause_frames(27)
		pending = {"shoot": true, "aim": true}
		await pause_frames(29)
		pending.clear()
		expect("slot " + str(i + 1), p.selected == i and p.ammo[i] < p.CAPACITY[i] and p.zoom)
		if i == 2:
			expect("scope", p.camera.fov < 29. and not p.rig.visible)
		key(KEY_R)
		await pause_frames(150)
		expect("charge " + str(i + 1), p.vent <= .0 and p.ammo[i] == p.CAPACITY[i])
	var fallback = InputEventKey.new()
	fallback.keycode = KEY_2
	fallback.pressed = true
	app.route_input(fallback)
	await pause_frames(25)
	expect("logical slot key", p.selected == 1)
	p.ammo[1] = 2
	fallback.keycode = KEY_R
	app.route_input(fallback)
	await pause_frames(2)
	expect("logical reload key", p.vent > .0)
	p.energy(100.)
	key(KEY_Q)
	await pause_frames(8)
	expect("surge", p.surge > 5. and p.charge == 0.)
	await echo_test(false)
	w.begin({})
	await pause_frames(28)
	var a = p.global_position
	p.position = Vector3(8., -3.23, 31.)
	await pause_frames(3)
	expect("fall rescue", p.global_position.distance_to(a) < .36 and p.shield < 60.)
	p.grace = 0.
	p.shield = 60.
	p.harm(18., p.position + Vector3.LEFT)
	expect("shield damage", abs(p.shield - 42.) < .1 and p.health == 100.)
	await pause_frames(440)
	expect("shield regeneration", p.shield > 58.)
	w.launch(p.position + Vector3(0., 1.2, -4.), Vector3.BACK, 15., 10., "tail", .18)
	key(KEY_F)
	await pause_frames(9)
	expect("reflect", w.return_count == 1 and w.bolts.is_empty())
	expect("gate solid", not w.trace(Vector3(0., 1., -18.), Vector3(0., 1., -25.)).is_empty())
	w.site.open_gate(0, true)
	await pause_frames(2)
	expect("gate open", w.trace(Vector3(0., 1., -18.), Vector3(0., 1., -25.)).is_empty())
	w.begin({"zone": 1, "logs": [0], "mods": [1], "difficulty": 2})
	await pause_frames(18)
	expect(
		"upgraded checkpoint",
		p.shield_cap == 95. and w.current_zone == 1 and w.collected == [0] and w.difficulty == 2
	)
	app.savepoint.clear()
	app.read_profile()
	expect(
		"checkpoint restored from disk", app.savepoint.get("zone") == 1 and app.savepoint.get("mods") == [1]
	)
	p.harm(1000., p.position, true)
	await pause_frames(4)
	expect("death screen", app.state == "down")
	app.command("retry")
	await pause_frames(2)
	expect("retry", app.state == "play" and p.health == 100. and w.attempts == 1 and p.shield_cap == 95.)
	w.begin({"zone": 3, "logs": [0, 1]})
	await pause_frames(5)
	var start_height = p.position.y
	pending = {"rise": true}
	await pause_frames(70)
	expect("underwater ascent", p.position.y > start_height + 3. and w.immersed)
	pending = {"duck": true}
	await pause_frames(88)
	expect("underwater descent", p.position.y < start_height + .19)
	pending.clear()
	w.begin({"zone": 2})
	w.events.clear()
	w.mode = w.SURVIVE
	w.round_num = 1
	var mimic = w.spawn(4, Vector3(0., 13., -122.))
	mimic.hp = 1.
	mimic.birth = .0
	mimic.active = true
	mimic.phase = 2
	mimic.cooldown = 5.
	for i in 3:
		w.launch(p.position + Vector3(0., 1.2, -4. - i * .19), Vector3.BACK, 15., 10., "tail", .18)
	key(KEY_F)
	await pause_frames(3)
	expect("reflected boss finish", w.boss_unit == null and w.bolts.is_empty() and w.foes.is_empty())
	w.begin({"zone": 2})
	await pause_frames(18)
	expect("surface camera", not w.immersed and w.site.visible and not w.depth.visible)
	var transform_before = p.camera.transform
	key(KEY_P)
	key(KEY_T)
	key(KEY_G)
	await pause_frames(6)
	expect(
		"photo freezes gameplay",
		app.state == "photo" and not p.rig.visible and app.still.grade == 1 and app.still.grid == 1
	)
	key(KEY_P)
	expect(
		"photo restores gameplay",
		app.state == "play" and p.camera.transform.is_equal_approx(transform_before) and p.rig.visible
	)
	key(KEY_ESCAPE)
	app.records.found = 7
	app.command("archive")
	app.command("record_2")
	expect("archives playback", app.archive_current == 2 and app.sound.playback.playing)
	key(KEY_ESCAPE)
	expect("leaving archive", app.state == "pause" and not app.sound.playback.playing)
	key(KEY_ESCAPE)
	p.harm(1000., p.position, true)
	app.command("home")
	await pause_frames(5)
	app.command("continue")
	while app.state == "loading":
		await get_tree().process_frame
	expect("continue after main menu", app.world.current_zone == 2 and app.world.mode == app.world.HALO)
	app.world.begin({}, true)
	await pause_frames(427)
	expect("endless encounter", app.world.round_num == 1 and app.world.foes.size() > 0)
	app.world.pilot.harm(1000., Vector3.ZERO, true)
	expect(
		"endless death keeps campaign",
		app.state == "down" and app.records.round == 1 and app.savepoint.zone == 2
	)
	app.command("retry")
	expect("endless reset", app.state == "play" and app.world.endless and app.world.pilot.health == 100.)
	pad_button(JOY_BUTTON_START)
	expect("pad pause", app.state == "pause")
	pad_button(JOY_BUTTON_B)
	expect("pad menu return", app.state == "play")
	pad_axis(JOY_AXIS_RIGHT_X, .52)
	pad_axis(JOY_AXIS_LEFT_Y, -.9)
	pad_axis(JOY_AXIS_TRIGGER_RIGHT, 1.)
	var initial = app.world.pilot.position
	await pause_frames(48)
	expect("pad sticks", app.world.pilot.yaw < -.06 and initial.distance_to(app.world.pilot.position) > 1.6)
	expect("pad trigger", app.world.pilot.ammo[0] < 32)
	pad_button(JOY_BUTTON_Y)
	await pause_frames(3)
	expect("pad swap", app.world.pilot.selected == 1)
	app.pad.detach(app.pad.device, false)
	expect("pad disconnect", not app.pad_mode and app.state == "pause")
	app.command("resume")
	w = app.world
	begin_ending(w)
	expect("epilogue prepared", w.secret and w.cove != null and not w.cove.visible)
	while w.return_time < w.arrival + .65:
		await get_tree().process_frame
	expect("epilogue cut", w.cove.visible and w.cove.cam.current and not w.site.visible)
	var t0 = w.return_time
	key(KEY_ESCAPE)
	await pause_frames(15)
	expect("epilogue pause", w.return_time == t0 and app.sound.coda.stream_paused)
	key(KEY_P)
	expect("no photo during cut", app.state == "pause")
	key(KEY_ESCAPE)
	while w.return_time < w.arrival + 5.:
		await get_tree().process_frame
	expect("lantern", w.cove.lit and w.cove.firelight.light_energy > .0 and not app.sound.coda.stream_paused)
	while app.state == "play":
		await get_tree().process_frame
	expect("memory ending", app.state == "success" and app.records.secret and app.savepoint.is_empty())
	app.command("again")
	while app.state == "loading":
		await get_tree().process_frame
	expect("camera reset", w.cove == null and w.pilot.camera.current and not app.sound.coda.playing)
	expect("new run", w.mode == w.LAND and w.site.visible and w.fx.visible and w.collected.is_empty())
	print("AUDIT ", audit_checks, " errors=", errors)
	app.quit_clean(0 if errors == 0 else 1)
