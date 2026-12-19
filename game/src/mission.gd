extends "res://src/combat.gd"
const Radio = preload("res://src/story.gd")
const TITLES = ["防波堤", "双流泵站", "日冕环台", "回声层"]
const SUBS = ["BREAKWATER", "PUMP HALL", "HALO", "UNDERTOW"]
const UPGRADES = ["谐波增幅", "深潜装甲", "矢量推进"]
const PERKS = ["所有装备伤害提高 21%", "护盾上限增加 35，恢复加快 33%", "冲刺恢复加快 46%，充能加快 36%"]
enum { LAND, YARD, TO_PUMP, PUMP, TO_HALO, HALO, SHUTDOWN, RETURN, SURVIVE, DIVE, RISE }
var signals = 0
var washout = .0
var dive_age = .0
var active_exit = false
var surface_hold = .0
var mode = LAND
var modifiers = []
var collected = []
var relays = []
var used = []
var objective = ""
var subgoal = ""
var prompt = ""
var interact_id = -1
var log_id = -1
var milestones = []
var toast = ""
var toast_timer = 0.
var chapter_timer = 0.
var chapter_id = 0
var notify_timer = 0.
var radio_queue = []
var speaker = ""
var line = ""
var transmission = .0
var current_voice = ""
var subtitle_color = Color.WHITE
var round_num = 0
var round_pause = 0.
var endless = false
var saved = {}
var busy = false
var boss_down = false
var dead = false
var return_time = 0.
var secret = false
var cleared = false
var attempts = 0
var entered = .0
var action_cd = .0
var voice_near = false
var veil = .0
var objective_pulse = 0.
var to_end = 0.
var cove
var arrival = .0
var breach


func begin(data = {}, arena = false):
	if cove:
		pilot.camera.make_current()
		cove.visible = false
		cove.queue_free()
		cove = null
		fx.visible = true
		weather.tick(.0, false)

	if breach:
		breach.conceal()
	reset_combat()
	app.sound.stop_voice()
	dead = false
	site.fade = 0.
	site.halo.set_shader_parameter("hue", Color("ffa653"))
	if not site.spin_machines.is_empty():
		site.spin_machines[0][1] = 1.78
	site.spin.visible = true
	endless = arena
	radio_queue.clear()
	transmission = 0.
	current_voice = ""
	prompt = ""
	interact_id = -1
	log_id = -1
	round_num = 0
	round_pause = 0.
	relays.clear()
	used.clear()
	entered = 0.
	boss_down = false
	busy = false
	secret = false
	action_cd = .0
	voice_near = false
	veil = 0.
	attack_reset()
	current_zone = int(data.get("zone", 2 if endless else 0))
	difficulty = int(data.get("difficulty", app.config.level))
	collected = ints(data.get("logs", []))
	modifiers = ints(data.get("mods", []))
	score = int(data.get("score", 0))
	shots = int(data.get("shots", 0))
	connects = int(data.get("hits", 0))
	seconds = float(data.get("time", 0.))
	kills = int(data.get("kills", 0))
	criticals = int(data.get("critical", 0))
	attempts = int(data.get("attempts", 0))
	damage_taken = float(data.get("damage", 0.))
	best_chain = int(data.get("chain", 0))
	set_water(false)
	washout = .0
	surface_hold = .0
	pilot.restore(
		Site.SPAWNS[current_zone] if current_zone != 3 else Depths.BASE + Depths.START,
		current_zone,
		modifiers
	)
	pilot.selected = 0
	pilot.rig.select(0)
	pilot.aim_camera(.001)
	for g in site.gates:
		g.open = false
		g.progress = 0.
		g.node.position.y = g.y
	for i in current_zone:
		if i == 0:
			used.append(0)
		if i == 1:
			used.append_array([1, 2])
	for rec in site.logs:
		rec.node.visible = not endless and rec.id not in collected
	for item in site.panels:
		item.node.visible = false
		item.lamp.visible = false
	chapter(current_zone)
	if endless:
		mode = SURVIVE
		round_pause = 4.
		say("endless")
		saved = {"zone": 2, "difficulty": difficulty}
	else:
		match current_zone:
			0:
				mode = LAND
				say("approach")
				say("quiet")
			1:
				mode = PUMP
				start_pump()
			2:
				mode = HALO
				start_boss()
			3:
				start_dive()
		checkpoint()
	update_objective()
	site.tick(.0)
	site.env.adjustment_saturation = 1.08
	site.env.tonemap_exposure = .91


func attack_reset():
	return_time = 0.
	cleared = false
	toast_timer = 0.
	objective_pulse = 0.
	round_pause = 0.
	notify_timer = .0


func ints(a):
	var out = []
	for n in a:
		out.append(int(n))
	return out


func snapshot():
	return {
		"zone": current_zone,
		"difficulty": difficulty,
		"score": score,
		"kills": kills,
		"critical": criticals,
		"shots": shots,
		"hits": connects,
		"chain": best_chain,
		"time": seconds,
		"damage": damage_taken,
		"mods": modifiers.duplicate(),
		"logs": collected.duplicate(),
		"attempts": attempts
	}


func checkpoint():
	if endless:
		return
	saved = snapshot()
	app.store_checkpoint(saved)
	notify_timer = 2.7


func retry():
	var n = attempts + 1
	var state = saved.duplicate(true)
	state.attempts = n
	begin(state, endless)


func chapter(zone):
	chapter_timer = 4.12
	chapter_id = zone
	sfx("chapter", -.4)


func hint(value, time = 2.2):
	toast = (
		value
		if not app.pad_mode
		else (
			value
			. replace("[ Q ]", "[ RS ]")
			. replace("[ E ]", "[ X ]")
			. replace("空格", "A")
			. replace("CTRL", "B")
			. replace("SHIFT", "LB")
		)
	)
	toast_timer = time


func say(code, replace = false):
	if replace:
		# Retire stale instructions without cutting an audible line short.
		var preserved = []
		for queued in radio_queue:
			if queued in ["truth", "log0", "log1", "log2", "echo1", "echo2", "echo3", "deep"]:
				preserved.append(queued)
		radio_queue = preserved
	if code not in radio_queue:
		radio_queue.append(code)


func radio_tick(dt):
	transmission = max(0., transmission - dt)
	if transmission <= 0. and not radio_queue.is_empty():
		current_voice = radio_queue.pop_front()
		var data = Radio.TX[current_voice]
		speaker = data[0]
		line = data[1]
		subtitle_color = Color("9de7ef") if speaker == "白鹭" else Color("ffae64")
		transmission = app.sound.voice(current_voice) + .193


func send_group(layout, delay = .0, spacing = .27, buff = 1.):
	for row in layout:
		events.append([delay, int(row[0]), Vector3(row[1], row[2], row[3]), buff])
		delay += spacing


func start_yard():
	mode = YARD
	round_num = 1
	send_group([[0, -3., 3.6, 7.66], [0, 4.6, 4.45, 4.1], [1, -7.23, 5.65, -6.]], .17, .49)
	say("alarm", true)
	hint("瞄准发光的核心    /    命中弱点可造成额外伤害", 3.9)


func start_pump():
	mode = PUMP
	say("hall", true)
	send_group(
		[[0, 5., 4.3, -49.], [1, -5.8, 5.22, -52.], [2, 16., 7.2, -65.], [0, -15., 6.63, -61.]], 1., .45
	)
	hint("沿左右坡道上楼    /    [ E ]  关闭两座水泵", 4.33)


func set_water(under):
	echo.clear()
	immersed = under
	depth.visible = under
	depth.cloud.emitting = under
	site.visible = not under
	pilot.camera.environment = depth.water_env if under else null
	pilot.rig.fill.light_color = Color("78d8fa") if under else Color("ffebd6")
	pilot.rig.fill.light_energy = 1.87 if under else 1.48
	pilot.velocity = Vector3.ZERO
	pilot.dash = .0
	pilot.surge = .0
	pilot.vent = .0
	pilot.slide = .0
	pilot.shield = pilot.shield_cap
	pilot.grace = 1.87
	pilot.ammo = Pilot.CAPACITY.duplicate()
	decals.clear()
	cells.clear()
	waves.clear()
	bolts.clear()
	fx.clear()


func start_dive():
	mode = DIVE
	if breach:
		breach.conceal()
	current_zone = 3
	entered = .0
	signals = 0
	dive_age = .0
	active_exit = false
	relays.clear()
	depth.reset()
	set_water(true)
	pilot.position = Depths.BASE + Depths.START
	pilot.yaw = 0.
	pilot.pitch = .197
	pilot.aim_camera(.01)
	pilot.health = pilot.health_cap
	pilot.energy(36.)
	chapter(3)
	washout = 1.17
	sfx("surge", -1., .54)
	sfx("song", 1.)
	say("deep", true)
	say("deep2")
	hint("空格上浮    /    CTRL 下潜    /    SHIFT 水下推进", 7.7)


func dive_action(dt, pressed):
	dive_age += dt
	prompt = ""
	interact_id = -1
	var eye = pilot.camera.global_position
	for i in 3:
		var signal_node = depth.stations[i]
		if signal_node.done:
			continue
		var p = signal_node.p + Depths.BASE
		if p.distance_to(eye) < 4.75:
			prompt = "同步信标    0%d" % (i + 1)
			interact_id = i
			break
	if signals == 3 and not active_exit and foes.is_empty() and events.is_empty():
		active_exit = true
		depth.faro.visible = true
		sfx("online", 1.)
		say("rising")
	if active_exit and eye.distance_to(Depths.EXIT + Depths.BASE) < 6.4:
		prompt = "返回海面"
		interact_id = 3
	if interact_id < 0 or not pressed or action_cd > 0.:
		return
	action_cd = .36
	if interact_id == 3:
		mode = RISE
		washout = 1.35
		current_zone = 1
		surface_hold = 2.6
		set_water(false)
		site.open_gate(1, true)
		pilot.position = Vector3(0., 3.87, -90.)
		pilot.fall_safe = pilot.position
		pilot.yaw = 0.
		pilot.pitch = .21
		pilot.aim_camera(.01)
		say("surface", true)
		sfx("finale", -1., 1.18)
		prompt = ""
		return
	signals += 1
	var link = depth.stations[interact_id]
	link.done = true
	link.spin.visible = false
	score += 400
	pilot.energy(27.)
	pilot.health = min(pilot.health_cap, pilot.health + 29.)
	pilot.shield = pilot.shield_cap
	sfx("online", .0)
	say("echo%d" % signals, true)
	fx.burst(Depths.BASE + link.p, 1.3, "ice")
	fx.ring(Depths.BASE + link.p, 7.31, "cyan", .91)
	var spawn_positions = [
		[[-4., 9., 7.], [10., 6.7, -1.], [-9., 15., -3.]],
		[[9., 8., -12.], [-8., 14., -5.], [1., 18., -19.], [12., 18., .0]],
		[[-9., 13., -21.], [9., 12., -26.], [-9., 7., -31.], [0., 16., -34.]]
	][interact_id]
	var roles = [[0, 1, 0], [1, 2, 0, 1], [3, 2, 1, 0]][interact_id]
	for j in spawn_positions.size():
		var q = spawn_positions[j]
		events.append([.78 + j * .54, roles[j], Vector3(q[0], q[1], q[2]) + Depths.BASE, .92])
	if signals == 1:
		sfx("song", -2., .87)
	prompt = ""


func start_boss():
	mode = HALO
	boss_intro = 4.
	say("boss", true)
	send_group([[4, 0., 14., -128.]], .94)
	sfx("warning", .0)


func escalate(level):
	if mode != HALO:
		return
	say("p%d" % level, true)
	site.halo.set_shader_parameter("hue", Color("ff5632" if level == 1 else "fb284e"))
	locks = 2
	for side in [-1, 1]:
		var f = spawn(0 if level == 1 else 2, Vector3(14. * side, 12.58, -118. + 3. * side), 2.13)
		f.bound = true
	if level == 1:
		send_group([[1, 0., 11., -110.], [0, 6., 10.4, -127.]], 1.3, .47)
	else:
		send_group([[1, -5., 11.4, -117.], [3, 0., 11.7, -131.], [1, 7., 10.92, -125.]], 1.25, .52)
	hint("白鲸已展开屏障    /    摧毁蓝色连线两端的护卫", 3.8)
	wave(Vector3(0., 6.25, -120.))
	sfx("warning", 1.)


func arena_next():
	round_num += 1
	var n = min(5 + round_num, 16)
	var level = 1. + (round_num - 1) * .081
	if round_num % 5 == 0:
		send_group([[4, 0., 15., -125.]], .41, .36, level * .86)
		n = 4
	for j in n:
		var a = j * 2.4 + round_num * 1.44
		var p = Vector3(sin(a) * 15., randf_range(10.61, 15.), -119. + cos(a) * 15.)
		if p.distance_to(pilot.position) < 9.:
			p = Vector3(-p.x, p.y, -238. - p.z)
		var roles = [0, 1, 0, 2, 1, 3, 0, 2, 3]
		var role = roles[randi_range(0, min(8, round_num + 2))]
		events.append([j * .76, role, p, level])
	chapter_timer = 2.2
	sfx("arrival", .0)


func take_upgrade(id):
	if not busy:
		return
	busy = false
	modifiers.append(id)
	pilot.equip(id)
	pilot.health = pilot.health_cap
	pilot.shield = pilot.shield_cap
	sfx("ready")
	hint(UPGRADES[id] + "    /    已安装", 2.73)
	if mode == YARD:
		mode = TO_PUMP
		site.open_gate(0)
		sfx("gate")
	elif mode == PUMP:
		mode = TO_HALO
		if not breach:
			breach = preload("res://src/breach.gd").new()
			site.add_child(breach)
			breach.setup(kit)
		breach.reveal(pilot.camera, app.config.quality)
		sfx("song", -4., 1.43)
		site.open_gate(1)
		sfx("gate")
		say("exit", true)
		say("truth")
	elif mode == SURVIVE:
		round_pause = 4.
	update_objective()


func upgrade():
	busy = true
	app.offer()


func active_panel(p):
	if used.has(p.id):
		return false
	if mode == YARD:
		return p.id == 0 and cleared
	if mode == PUMP:
		return p.id in [1, 2]
	if mode == SHUTDOWN:
		return p.id == 3
	return false


func interact(pressed):
	prompt = ""
	interact_id = -1
	log_id = -1
	var dist = 3.45
	for item in site.panels:
		var valid = active_panel(item)
		item.node.visible = valid
		item.lamp.visible = valid
		var d = pilot.position.distance_to(item.p)
		if not valid or d > dist:
			continue
		if abs(pilot.position.y - item.p.y) > 2.55:
			continue
		dist = d
		interact_id = item.id
		prompt = ["接入终端", "关闭进水泵", "关闭回流泵", "接收最后的信号"][item.id]
	for item in site.logs:
		if not item.node.visible:
			continue
		var d = pilot.position.distance_to(item.p)
		if d > dist or abs(pilot.position.y - item.p.y) > 2.43:
			continue
		dist = d
		log_id = item.id
		interact_id = -1
		prompt = "拾取黑匣子   %02d" % (item.id + 1)
	if not pressed or action_cd > 0.:
		return
	action_cd = .32
	if log_id >= 0:
		var idx = log_id
		collected.append(idx)
		app.records.found |= (1 << idx)
		site.logs[idx].node.visible = false
		say("log%d" % idx, true)
		hint("黑匣子    /    %d  /  3" % collected.size(), 3.)
		if not endless:
			saved.logs = collected.duplicate()
			app.store_checkpoint(saved)
		sfx("pickup", 1.)
	elif interact_id >= 0:
		var id = interact_id
		used.append(id)
		site.panels[id].node.visible = false
		site.panels[id].lamp.visible = false
		fx.burst(site.panels[id].p + UP * 1.65, .65, "cyan")
		sfx("online", .0)
		if id == 0:
			upgrade()
		elif id == 3:
			finish()
		else:
			relays.append(id)
			var s = -1. if id == 1 else 1.
			if relays.size() == 1:
				say("left" if id == 1 else "right", true)
				send_group(
					[[1, s * 6.8, 6.5, -70.], [0, -s * 8., 7.9, -48.], [3, s * 5.91, 6.31, -55.]], .56, .45
				)
			else:
				say("both", true)
				send_group(
					[
						[3, -s * 6.4, 6.24, -68.],
						[2, 0., 7.8, -45.],
						[0, s * 4.82, 6.2, -48.],
						[1, -s * 6.1, 8., -54.]
					],
					.68,
					.36
				)
			site.spin_machines[0][1] *= .44


func transition(to):
	echo.clear()
	current_zone = to
	chapter(to)
	pilot.health = pilot.health_cap
	pilot.shield = pilot.shield_cap
	pilot.grace = 1.7
	pilot.fall_safe = Site.SPAWNS[to]
	pilot.energy(38.)
	cells.clear()
	bolts.clear()
	# The airlocks close behind the player once the next sector is reached.
	var g = site.gates[to - 1]
	g.node.position.y = g.y
	g.progress = 0.
	g.open = false
	checkpoint()
	if to == 1:
		start_pump()
	else:
		start_boss()


func update_objective():
	var count = foes.size() + events.size()
	var before = objective
	milestones.clear()
	subgoal = ""
	match mode:
		LAND:
			objective = "前往防波堤"
			subgoal = "沿黄色引导线进入码头"
			milestones.append([Vector3(0., 1.2, 14.), "登陆点"])
		YARD:
			if cleared:
				objective = "接入闸门终端"
				milestones.append([Site.TERM_A + UP * 2.52, "终端"])
			else:
				objective = "清除失控机群"
				subgoal = "批次  %02d / 03     ·     剩余  %02d" % [round_num, count]
		TO_PUMP:
			objective = "穿过闸门，进入泵站"
			milestones.append([Vector3(0., 1.67, -34.), "泵站"])
		PUMP:
			if relays.size() < 2:
				objective = "关闭双流泵    %d / 2" % relays.size()
				subgoal = "沿坡道前往上层控制台"
				if 1 not in relays:
					milestones.append([Site.TERM_L + UP * 2.53, "进水泵"])
				if 2 not in relays:
					milestones.append([Site.TERM_R + UP * 2.53, "回流泵"])
			else:
				objective = "清空泵站"
				subgoal = "剩余    %02d" % count
		TO_HALO:
			objective = "调查逆流"
			subgoal = "穿过外闸的水墙"
			milestones.append([Vector3(0., 5.82, -87.72), "潮汐异常"])
		RISE:
			objective = "登上日冕环台"
			milestones.append([Vector3(0., 7.31, -105.), "环台"])
		DIVE:
			if signals < 3:
				objective = "同步回声信标    %d / 3" % signals
				subgoal = "A 上浮    ·    B 下潜" if app.pad_mode else "空格上浮    ·    CTRL 下潜"
				for j in depth.stations.size():
					var beacon = depth.stations[j]
					if not beacon.done:
						milestones.append([beacon.p + Depths.BASE, "信标 0%d" % (j + 1)])
			elif not active_exit:
				objective = "消除回声干扰"
				subgoal = "剩余    %02d" % count
			else:
				objective = "穿过光环，返回海面"
				milestones.append([Depths.BASE + Depths.EXIT, "出口"])
		HALO:
			objective = "击败环站主机「白鲸」" if not boss_down else "清除剩余机群"
			if boss_down:
				subgoal = "剩余    %02d" % count
			if locks > 0:
				objective = "摧毁屏障护卫    %d / 2" % (2 - locks)
				subgoal = "优先攻击与白鲸相连的护卫"
				for d in foes:
					if d.bound:
						milestones.append([d.position + UP * 2.8, "屏障护卫"])
		SHUTDOWN:
			objective = "接收最后的信号"
			milestones.append([Site.TERM_END + UP * 2.8, "环心终端"])
		SURVIVE:
			objective = "无尽潮汐    /    %02d" % round_num
			subgoal = "下一波    %.1f  秒" % round_pause if round_pause > 0. else "剩余    %02d" % count
	if objective != before:
		objective_pulse = 1.24


func tick(dt, cmd):
	if dead or busy:
		return
	radio_tick(dt)
	if mode == RETURN:
		closing(dt)
		return
	combat_tick(dt, cmd)
	if dead:
		return
	entered += dt
	washout = max(0., washout - dt)
	surface_hold = max(.0, surface_hold - dt)
	toast_timer = max(0., toast_timer - dt)
	notify_timer = max(0., notify_timer - dt)
	chapter_timer = max(0., chapter_timer - dt)
	action_cd = max(0., action_cd - dt)
	objective_pulse = max(0., objective_pulse - dt)
	for i in range(events.size() - 1, -1, -1):
		var e = events[i]
		e[0] -= dt
		if e[0] <= 0.:
			spawn(e[1], e[2], e[3])
			events.remove_at(i)
	var empty = foes.is_empty() and events.is_empty()
	var z = pilot.position.z
	match mode:
		LAND:
			if z < 21.7:
				start_yard()
		YARD:
			if empty and not cleared:
				if round_num == 1:
					round_num = 2
					send_group(
						[[0, -15., 7.1, 3.], [1, 12., 6.8, 3.], [2, -4., 7.6, -13.], [0, 6., 4.6, -8.]],
						1.22,
						.41
					)
					say("more")
				elif round_num == 2:
					round_num = 3
					send_group(
						[[3, 2., 5.4, -14.], [0, -16., 7., -3.], [1, 8., 5., -1.], [1, -7., 6., -6.]],
						1.4,
						.37
					)
				else:
					cleared = true
					say("done", true)
					sfx("clear")
			if pilot.charge >= 100. and not voice_near and not cleared:
				voice_near = true
				say("reversal")
		TO_PUMP:
			if z < -30.9:
				transition(1)
		PUMP:
			if empty and relays.size() == 2:
				sfx("clear")
				upgrade()
		TO_HALO:
			breach.tick(dt, pilot.camera, app.config.quality)
			washout = smoothstep(-.0, 1.14, -z - 85.58) * .95
			if z < -86.7:
				start_dive()
				checkpoint()
		DIVE:
			dive_action(dt, cmd.use)
		RISE:
			if z < -99.1 and surface_hold <= 0.:
				transition(2)
		HALO:
			if not boss_unit and events.is_empty() and boss_intro <= 0.:
				boss_down = true
			if empty and boss_down:
				mode = SHUTDOWN
				say("core", true)
				sfx("clear")
				bolts.clear()
				waves.clear()
				pilot.health = pilot.health_cap
				pilot.shield = pilot.shield_cap
		SURVIVE:
			if round_pause > 0.:
				round_pause = max(0., round_pause - dt)
				if round_pause <= 0.:
					arena_next()
			elif empty:
				sfx("clear")
				pilot.health = min(pilot.health_cap, pilot.health + 46.)
				pilot.shield = pilot.shield_cap
				pilot.energy(20.)
				app.save_record()
				if round_num > 0 and round_num % 3 == 0:
					upgrade()
				else:
					round_pause = 3.45
	if not busy and not immersed:
		interact(cmd.use)
	update_objective()


func finish():
	echo.clear()
	secret = collected.size() == 3
	mode = RETURN
	return_time = 0.
	prompt = ""
	milestones.clear()
	site.fade = 0.
	say("secret" if secret else "final", true)
	say("home")
	sfx("finale", 1.)
	var remaining = transmission
	for code in radio_queue:
		remaining += app.sound.clip("vo_" + code).get_length() + .285
	# Leave room for the last recovered message before the cut.
	arrival = max(5.54, remaining - 4.8)
	to_end = max(9.43, remaining + 1.21)
	if secret:
		cove = preload("res://src/homecoming.gd").new()
		add_child(cove)
		cove.create(site)
		to_end = arrival + 10.26


func closing(dt):
	return_time += dt
	if secret and return_time >= arrival:
		if not cove.visible:
			site.visible = false
			fx.visible = false
			cove.visible = true
			cove.cam.make_current()
			app.sound.harbor()
		var local = return_time - arrival
		veil = 1. - smoothstep(.0, 1.51, local)
		cove.direct(local)

		if return_time >= to_end:
			dead = true
			app.complete()
		return
	var t = return_time * (5.54 / arrival if secret else min(1., 10.14 / to_end))
	var a = smoothstep(.0, 2.3, t)
	pilot.rig.position.y -= dt * .27
	pilot.rig.visible = t < .57
	pilot.camera.rotation.x = lerp_angle(pilot.camera.rotation.x, .56, 1. - exp(-2.19 * dt))
	pilot.camera.rotation.y = lerp_angle(pilot.camera.rotation.y, -pilot.yaw + .059, 1. - exp(-2.19 * dt))
	pilot.camera.rotation.z = lerp_angle(pilot.camera.rotation.z, 0., a)
	pilot.camera.position.y = 1.64 + 2.48 * a
	pilot.camera.fov = lerp(pilot.camera.fov, 55., 1. - exp(-1.9 * dt))
	site.fade = smoothstep(1.7, 5.43, t)
	site.tick(dt)
	weather.tick(dt, false)
	site.env.tonemap_exposure = .91 + pow(site.fade, 5.) * 1.7 * (1. - smoothstep(5.5, 7.1, t))
	veil = smoothstep(4.69, 5.54, t) * (1. - smoothstep(5.6, 7.34, t))
	if t > 5.46:
		site.spin.visible = false
	if return_time >= to_end:
		dead = true
		app.complete()


func die():
	if dead:
		return
	dead = true
	sfx("offline", .0)
	app.failed()
