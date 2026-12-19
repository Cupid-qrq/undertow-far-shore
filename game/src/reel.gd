extends Node2D
# In-engine camera reel. Scene resets occur under black. Within each shot
# this director supplies only movement, aiming and ability input.
var app
var footage = 0.
var slot = -2
var aim_target = null
var priority = .0
var cue_used = false
var cuts = [3.65, 19.8, 33.7, 40.65, 53.55, 73.85]
var logged = false


func setup(owner_app):
	app = owner_app
	z_index = 113
	seed(5534)


func stage(n):
	slot = n
	logged = false
	priority = .0
	cue_used = false
	aim_target = null
	print("REEL ", slot, " @ ", app.time)
	if n == -1:
		return
	if n == 0:
		app.launch({"difficulty": 1})
		return
	if n == 5:
		app.home()
		return
	var w = app.world
	if not w:
		return
	var p = w.pilot
	app.hide_hud = false
	match n:
		1:
			w.begin({"zone": 1, "mods": [0], "score": w.score})
			p.pick(1)
		2:
			var previous = w.score
			app.bot.force_open(w)
			w.score = previous
			w.radio_queue.erase("truth")
			w.toast_timer = .0
		3:
			# Same playthrough and radio conversation on either side of the water.
			assert(w.immersed)
			p.pick(0)
		4:
			w.begin({"zone": 2, "mods": [0, 0], "score": w.score})
			p.pick(0)


func frame(dt):
	if app.exiting:
		return
	var t = app.time
	var current = -1
	for i in cuts.size():
		if t >= cuts[i]:
			current = i
	if slot != current:
		stage(current)
	if current >= 0:
		footage = t - cuts[current]
	if t > 78.3:
		app.quit_clean()
	var transition = 1.
	for cut in cuts:
		if cut != cuts[3]:
			transition = min(transition, smoothstep(.0, .43, abs(cut - t)))
	AudioServer.set_bus_volume_db(
		0, linear_to_db(max(.0001, app.config.master * transition * (1. - smoothstep(76.85, 78.15, t))))
	)
	if app.state == "play" and app.world:
		var p = app.world.pilot
		if slot in [2, 3]:
			p.rig.visible = (
				not (footage > 3.06 and footage < 10.43)
				if slot == 3
				else footage < 2.17 or app.world.immersed
			)
			app.hide_hud = not p.rig.visible
		if not logged and app.world.echo.emitting:
			print("SURGE clip=", slot, " t=", footage, " history=", app.world.echo.queued.size())
			logged = true
		if not logged and slot == 2 and app.world.immersed:
			print("TIDE clip=", slot, " t=", footage)
			logged = true
	queue_redraw()


func _draw():
	var size = get_viewport_rect().size
	var t = app.time
	var fade = 0.
	for c in cuts:
		if c != cuts[3]:
			fade = max(fade, smoothstep(c - .53, c - .058, t) * (1. - smoothstep(c + .20, c + .74, t)))
	if slot == 5:
		var ui = app.ui
		draw_texture_rect(ui.backdrop, Rect2(Vector2.ZERO, size), false)
		# The wordmark stays a separate text layer in the release menu.
		var font = ui.Display
		var x = size.x * .071
		var y = size.y * .472
		draw_string(ui.cn_bold, Vector2(x, y - 156.), "逆  潮", HORIZONTAL_ALIGNMENT_LEFT, -1, 55, ui.MILK)
		draw_rect(Rect2(x + 159., y - 177., 98., 5.), ui.ORANGE)
		draw_string(font, Vector2(x - 4., y), "UNDERTOW", HORIZONTAL_ALIGNMENT_LEFT, -1, 181, ui.MILK)
		draw_string(
			ui.Fixed,
			Vector2(x + 5., y + 69.),
			"P E L A G I C     /     0 7",
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			23,
			ui.MILK
		)
		fade = max(fade, smoothstep(77.12, 78.12, t))
	if fade > .001:
		draw_rect(Rect2(Vector2.ZERO, size), Color(.006, .014, .023, fade))


func steer(p, q, pitch, dt, speed = 5.):
	p.yaw = lerp_angle(p.yaw, q, 1. - exp(-dt * speed))
	p.pitch = lerp_angle(p.pitch, pitch, 1. - exp(-dt * speed))


func track(p, point, dt, speed):
	var d = (point - p.camera.global_position).normalized()
	steer(p, atan2(-d.x, -d.z), asin(clamp(d.y, -1., 1.)), dt, speed)


func move_to(p, q, cmd, gain = 1.):
	var d = (q - p.position).rotated(Vector3.UP, -p.yaw)
	cmd.move = Vector2(d.x, d.z).limit_length(1.) * gain


func engage(w, p, cmd, dt, focus = false, settle = .6):
	priority -= dt
	var forward = -p.camera.global_basis.z
	var eye = p.camera.global_position
	var closest = 999.
	var enemy = null
	for d in w.foes:
		if not d.active or d.shielded:
			continue
		var offset = d.eye_pos() - eye
		var angle = forward.angle_to(offset)
		var weight = angle * 16. + offset.length() * .36
		if priority > 0. and aim_target == d:
			weight -= 35.
		if weight < closest and w.trace(eye, d.eye_pos()).is_empty():
			closest = weight
			enemy = d
	if enemy == null:
		return false
	if aim_target != enemy:
		aim_target = enemy
		priority = 1.7
	track(p, enemy.eye_pos(), dt, 7.8)
	var target = enemy.eye_pos() - eye
	var gap = forward.angle_to(target)
	cmd.shoot = gap < max(.045, enemy.rad / target.length()) and priority < 1.7 - settle
	cmd.aim = focus and gap < .149
	return true


func drive(cmd, dt):
	if slot not in [0, 1, 2, 3, 4]:
		return
	var w = app.world
	var p = w.pilot
	var t = footage
	match slot:
		0:
			if t < 4.3:
				var q = smoothstep(.38, 4.1, t)
				p.yaw = .46 * (1. - q)
				p.pitch = .164 + .119 * sin(q * PI) - .087 * q
				if t > 2.68:
					cmd.move = Vector2(0., -1.)
			else:
				var x = sin(t * .95) * 2.39
				if p.position.z > 11.5:
					move_to(p, Vector3(0, 0, 11.2), cmd, .81)
				else:
					move_to(p, Vector3(x, 0., 11.5 + 1.75 * cos(t * .82)), cmd, .67)
				if not engage(w, p, cmd, dt, t > 7.2 and t < 8.55, .32):
					steer(p, 0., .161, dt)
				if t > 10.51 and t < 10.57:
					cmd.jump = true
				if t > 13.01 and t < 13.05:
					cmd.parry = true
		1:
			if t < 3.7:
				steer(p, .112 * sin(t * 1.27), .09 + .119 * sin(.83 * t), dt, 3.6)
				move_to(p, Vector3(-1., 0., -44.3), cmd, .59)
			else:
				move_to(p, Vector3(-1.7 + 2.4 * cos(t), 0., -46.), cmd, .75)
				if t > 4.52 and t < 4.61:
					cmd.parry = true
				if not engage(w, p, cmd, dt, false, .35):
					steer(p, .61, .21, dt, 2.)
				if p.charge >= 100. and t > 6.72:
					cmd.pulse = true
				if t > 6.84 and p.selected == 1:
					cmd.slot = 2
				if p.selected == 2 and t < 8.3 and aim_target != null and is_instance_valid(aim_target):
					cmd.aim = true
				if t > 8.41:
					var target = (
						Vector3(-16.2, 4., -56.) if p.position.x < -14. else Vector3(-15.75, 0., -42.)
					)
					move_to(p, target, cmd)
					if w.foes.is_empty():
						track(p, Vector3(-16., 6., -57.), dt, 3.2)
					if t > 9.33 and not cue_used:
						cmd.dash = true
						cue_used = true
		2:
			if w.immersed:
				return
			steer(p, .083 - .177 * smoothstep(1.2, 6., t), .177 + .12 * sin(t * .568), dt, 3.1)
			if t > 1.34:
				cmd.move = Vector2(-.029, -.263 if t < 5.05 else -.531)
		3:
			if t < 3.4:
				steer(p, .048, .16, dt, 2.)
				cmd.move = Vector2(0., -.76)
			elif t < 10.43:
				var whale = w.depth.sea_life[0].global_position
				track(p, whale + Vector3(3., -.52, 0.), dt, 1.8)
				cmd.move = Vector2(-.17, -.147)
				if t < 4.04:
					cmd.rise = true
			else:
				track(p, w.depth.stations[2].p + w.depth.BASE, dt, 1.56)
				cmd.move = Vector2(0., -.719)
		4:
			if t < 3.42:
				steer(p, -.057, .42 - .153 * smoothstep(.95, 3.32, t), dt, 3.2)
				if t > 1.21:
					move_to(p, Vector3(0., 6., -106.), cmd, .52)
			else:
				move_to(p, Vector3(6.9 * sin(t * .84), 6., -107.25), cmd, .67)
				if not engage(w, p, cmd, dt, t > 7.2 and t < 8.81, .28):
					steer(p, 0., .31, dt, 2.5)
				if t > 5.7 and p.charge >= 100.:
					cmd.pulse = true
				if t > 9. and t < 9.11:
					cmd.jump = true
				if t > 12.36 and t < 12.5:
					cmd.parry = true
