extends RefCounted

# Raw axes are shaped once, independent of rendering framerate.
var app
var device = -1
var left = Vector2.ZERO
var right = Vector2.ZERO
var accepted = {}
var trigger = 0.
var ads = .0
var suppress = false
var axis_wait = 0.
var stick_filter = Vector2.ZERO
var up_hold = -1.
var gear_press = -1.


func init(root):
	app = root
	Input.joy_connection_changed.connect(detach)


func detach(id, connected):
	if connected or id != device:
		return
	device = -1
	left = Vector2.ZERO
	right = Vector2.ZERO
	trigger = 0.
	ads = 0.
	accepted.clear()
	app.pad_mode = false
	if app.state == "play":
		app.show_state("pause")
	elif app.state == "photo":
		app.photo_out()


func dead(v, amount):
	var m = v.length()
	if m <= amount:
		return Vector2.ZERO
	return v.normalized() * clamp((m - amount) / (1. - amount), .0, 1.)


func held(key):
	return accepted.get(key, false)


func menu_press(key):
	var event = InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	app.route_input(event, true)
	app.pad_mode = true


func mode_changed():
	up_hold = -1.
	suppress = trigger > .36
	axis_wait = .26
	stick_filter = Vector2.ZERO


func input(e):
	if e is InputEventJoypadMotion:
		device = e.device
		match e.axis:
			JOY_AXIS_LEFT_X:
				left.x = e.axis_value
			JOY_AXIS_LEFT_Y:
				left.y = e.axis_value
			JOY_AXIS_RIGHT_X:
				right.x = e.axis_value
			JOY_AXIS_RIGHT_Y:
				right.y = e.axis_value
			JOY_AXIS_TRIGGER_RIGHT:
				trigger = e.axis_value
				if trigger < .23:
					suppress = false
			JOY_AXIS_TRIGGER_LEFT:
				ads = e.axis_value
		if abs(e.axis_value) > .32:
			app.pad_mode = true
		return
	if not e is InputEventJoypadButton:
		return
	device = e.device
	app.pad_mode = true
	accepted[e.button_index] = e.pressed
	if not e.pressed and e.button_index == JOY_BUTTON_Y and gear_press >= 0.:
		if gear_press < .242 and app.state == "play" and app.world.expedition:
			var p=app.world.pilot
			var choices=app.atlas.carry.slots
			app.edges.slot=p.selected if p.wielding() else choices[posmod(choices.find(p.selected)+1,choices.size())]
		gear_press=-1.
	if not e.pressed and e.button_index == JOY_BUTTON_DPAD_UP and up_hold >= 0.:
		if up_hold < .38 and app.state == "play" and app.world.expedition:
			app.edges.resonate = true
		up_hold = -1.
	if not e.pressed:
		return
	if app.state == "vista":
		var vista_keys = {JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_A:KEY_SPACE,
			JOY_BUTTON_LEFT_SHOULDER:KEY_A,JOY_BUTTON_RIGHT_SHOULDER:KEY_D,
			JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_Y:KEY_H,JOY_BUTTON_X:KEY_F12}
		if vista_keys.has(e.button_index):
			menu_press(vista_keys[e.button_index])
		return
	if e.button_index == JOY_BUTTON_START:
		menu_press(KEY_ESCAPE)
		return
	if e.button_index == JOY_BUTTON_BACK:
		menu_press(KEY_P)
		return
	if app.state == "photo":
		match e.button_index:
			JOY_BUTTON_A:
				menu_press(KEY_F12)
			JOY_BUTTON_B:
				menu_press(KEY_ESCAPE)
			JOY_BUTTON_Y:
				menu_press(KEY_G)
			JOY_BUTTON_X:
				menu_press(KEY_T)
			JOY_BUTTON_DPAD_LEFT:
				menu_press(KEY_BRACKETLEFT)
			JOY_BUTTON_DPAD_RIGHT:
				menu_press(KEY_BRACKETRIGHT)
			JOY_BUTTON_LEFT_STICK:
				menu_press(KEY_Z)
			JOY_BUTTON_RIGHT_STICK:
				menu_press(KEY_C)
			JOY_BUTTON_DPAD_DOWN:
				menu_press(KEY_H)
			JOY_BUTTON_DPAD_UP:
				menu_press(KEY_R)
		return
	if app.state != "play":
		if app.state == "settings" and app.ui.option_tab == 1 and not app.ui.restore_prompt and e.button_index in [JOY_BUTTON_X, JOY_BUTTON_Y]:
			menu_press(KEY_SPACE if e.button_index == JOY_BUTTON_X else KEY_PERIOD)
			return
		if app.state == "settings" and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
			menu_press(KEY_PAGEUP if e.button_index==JOY_BUTTON_LEFT_SHOULDER else KEY_PAGEDOWN)
			return
		match e.button_index:
			JOY_BUTTON_A:
				menu_press(KEY_ENTER)
			JOY_BUTTON_B:
				menu_press(KEY_ESCAPE)
			JOY_BUTTON_DPAD_LEFT:
				menu_press(KEY_LEFT)
			JOY_BUTTON_DPAD_RIGHT:
				menu_press(KEY_RIGHT)
			JOY_BUTTON_DPAD_UP:
				menu_press(KEY_UP)
			JOY_BUTTON_DPAD_DOWN:
				menu_press(KEY_DOWN)
		return
	match e.button_index:
		JOY_BUTTON_A:
			if app.world.expedition and (app.world.chapter_ended or app.world.overture or app.world.task.get("kind","")=="reel"):
				app.edges.use = true
			else:
				app.edges.jump = true
		JOY_BUTTON_B:
			app.edges.slide = true
		JOY_BUTTON_X:
			if app.world.prompt != "":
				app.edges.use = true
			else:
				app.edges.reload = true
		JOY_BUTTON_Y:
			if app.atlas.in_song() and not app.world.improv:app.edges.blade=true
			elif app.world.expedition:gear_press=.0
			else:app.edges.slot = (app.world.pilot.selected + 1) % 3
		JOY_BUTTON_LEFT_SHOULDER:
			app.edges.dash = true
		JOY_BUTTON_LEFT_STICK:
			if app.world.expedition:app.edges.grapple=true
			else:app.edges.dash=true
		JOY_BUTTON_RIGHT_SHOULDER:
			app.edges.parry = true
		JOY_BUTTON_DPAD_DOWN:
			if app.world.expedition:app.edges.scout=true
			elif app.world.racing:app.edges.use=true
			else:app.edges.pulse=true
		JOY_BUTTON_RIGHT_STICK:
			if app.world.racing:
				app.edges.use = true
			else:
				app.edges.pulse = true
		JOY_BUTTON_DPAD_LEFT:
			if app.world.expedition:menu_press(KEY_M)
			else:app.edges.slot=0
		JOY_BUTTON_DPAD_UP:
			if app.world.expedition:up_hold=.0
			else:app.edges.slot=1
		JOY_BUTTON_DPAD_RIGHT:
			if app.world.expedition:menu_press(KEY_TAB)
			else:app.edges.slot=2


func tick(dt):
	if gear_press>=.0:
		if app.state != "play":gear_press=-1.
		else:
			gear_press+=dt
			if gear_press>=.242:
				app.edges.blade=true
				gear_press=-1.
	if up_hold >= .0 and app.state == "play":
		up_hold += dt
		if up_hold >= .38:
			app.edges.inspect = true
			up_hold = -1.
	if not app.pad_mode:
		return
	if app.state == "photo" and app.still:
		var p = app.still
		if p.taking:
			return
		var aim = dead(right, .16)
		p.yaw -= aim.x * dt * 1.92 * p.meter / 70.
		p.pitch = clamp(p.pitch - aim.y * dt * 1.54 * p.meter / 70., -1.54, 1.54)
		p.meter = clamp(p.meter + (ads - trigger) * dt * 44., 17., 103.)
		var drift = dead(left, .16)
		var y = float(held(JOY_BUTTON_RIGHT_SHOULDER)) - float(held(JOY_BUTTON_LEFT_SHOULDER))
		p.cam.global_position += p.cam.global_basis * Vector3(drift.x, y, drift.y) * dt * 5.3
		return
	if app.state=="wheels" and right.length()>.58:
		app.atlas.carry.guide(app,right)
		return
	if app.state in ["survey", "wardrobe", "outfit"]:
		var turntable=app.ui.viewer if app.state=="survey" else app.ui.studio
		if turntable:
			var turn=dead(right,app.config.deadzone)
			if turn.length_squared()>.0:turntable.rotate_by(turn*dt*194.)
			if absf(trigger-ads)>.04:
				turntable.zoom=clampf(turntable.zoom+(trigger-ads)*dt*1.32,.63,5.1 if app.state=="survey" else 1.96)
	if app.state in ["play", "loading"]:
		return
	var v = dead(left, .51)
	if v.length_squared() < .035:
		axis_wait = .0
		return
	axis_wait = max(.0, axis_wait - dt)
	if axis_wait > 0.:
		return
	axis_wait = .214
	if abs(v.y) > abs(v.x):
		menu_press(KEY_DOWN if v.y > 0. else KEY_UP)
	else:
		menu_press(KEY_RIGHT if v.x > 0. else KEY_LEFT)


func movement(packet, dt):
	if not app.pad_mode:
		return
	var steer = dead(left, app.config.deadzone)
	packet.move = (packet.move + steer).limit_length()
	packet.aim = packet.aim or ads > .37
	packet.shoot = packet.shoot or (trigger > .36 and not suppress)
	packet.rise = packet.get("rise", false) or held(JOY_BUTTON_A)
	packet.duck = packet.duck or held(JOY_BUTTON_B)
	var aim = dead(right, app.config.deadzone)
	if aim.length_squared() > .0:
		var response = aim * lerp(.29, 1., aim.length())
		stick_filter = stick_filter.lerp(response, 1. - exp(-29. * dt))
		var gain = Vector2(2.97, 2.19) * dt * app.config.sens
		var pilot = app.world.pilot
		if packet.aim:
			gain *= (.46 if pilot.selected < 2 else .243) * app.config.ads_sens
		var delta = stick_filter * gain
		if app.config.reverse: delta.y = -delta.y
		pilot.yaw = wrapf(pilot.yaw - delta.x, -PI, PI)
		pilot.pitch = clamp(pilot.pitch - delta.y, -1.455, 1.455)
		pilot.rig.sway_goal += delta * 2.15 * app.config.sway
	else:
		stick_filter = Vector2.ZERO


func rumble(soft, hard, duration):
	if app.pad_mode and not app.testing and device >= 0 and app.config.rumble > 0.:
		Input.start_joy_vibration(device, soft * app.config.rumble, hard * app.config.rumble, duration)
