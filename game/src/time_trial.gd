extends "res://src/mission.gd"

const Track = preload("res://src/track.gd")
const Pace = preload("res://src/pace.gd")
const COURSE_TIME = [35500, 48000, 65000]
const TOTAL = 18
var next_gate = 1
var current_leg = 0
var pace
var ghost_file = ""
var splits = PackedInt32Array()
var diff = 0
var difference_valid = false
var last_split = .0
var prior_best = 0
var active = false
var penalty = .0
var misses = 0
var releases = 0
var reflections = 0
var step_ticks = 0
var is_personal_best = false


func prepare(owner_app, materials):
	app = owner_app
	kit = materials
	racing = true
	site = Track.new()
	add_child(site)
	site.kit = kit
	site.build_sky(app.config.quality)
	fx = Effects.new()
	add_child(fx)
	fx.setup(kit)
	fx.level = app.config.quality
	pace = Pace.new()
	add_child(pace)
	pace.install(kit)
	if app.testing:
		ghost_file = app.bot.result_dir.path_join("test-night.bin")
	elif not app.flags.has("guest"):
		ghost_file = "user://night.bin"
	if app.records.run_ms > 0:
		pace.read_run(ghost_file, app.records.run_ms)


func add_pilot():
	pilot = Pilot.new()
	add_child(pilot)
	pilot.build(self, kit, app.config)
	pilot.rig.fill.light_color = Color("9fcdff")
	pilot.rig.fill.light_energy = 1.27


func begin(_data = {}, _arena = false):
	reset_combat()
	site.reset()
	pace.reset()
	site.elapsed = .0
	pilot.selected = 0
	pilot.rig.select(0)
	pilot.restore(Track.ROUTE[0] + UP * .07, 0, [2])
	pilot.pitch = .068
	pilot.stride = .0
	pilot.aim_camera(.01)
	seconds = .0
	next_gate = 1
	active = false
	entered = .0
	diff = 0
	difference_valid = false
	last_split = .0
	splits = PackedInt32Array()
	prior_best = app.records.run_ms
	is_personal_best = false
	misses = 0
	releases = 0
	reflections = 0
	penalty = .0
	shots = 0
	connects = 0
	attempts = 0
	dead = false
	current_leg = 0
	toast_timer = .0
	step_ticks = 0
	site.highlight(next_gate)
	update_route()


func retry():
	app.sound.one("switch")
	begin()


func clock_time():
	return seconds + penalty


func clock_ms():
	return roundi(clock_time() * 1000.)


func update_route():
	current_leg = mini(2, int((next_gate - 1) / 6))
	objective = Track.AREAS[current_leg]
	milestones.clear()
	var port = site.ports[next_gate - 1]
	if pilot.position.distance_to(port.anchor) > 5.71:
		milestones.append([port.anchor + UP * 2.29, "终点" if next_gate == TOTAL else "门 %02d" % next_gate])


func begin_timer():
	active = true
	app.sound.run_score()
	pace.capture(pilot, .0, true)
	sfx("online", .0)


func recall():
	attempts += 1
	pace.capture(pilot, clock_time(), true)
	penalty += 2.
	pilot.restore(Track.ROUTE[next_gate - 1] + UP * .112, 0, [2])
	var forward = site.route_dir(next_gate - 1)
	pilot.yaw = atan2(-forward.x, -forward.z)
	pilot.rotation.y = pilot.yaw
	pilot.aim_camera(.01)
	pace.capture(pilot, clock_time(), true)
	hurt_flash = .41
	sfx("offline", -3., 1.255)
	hint("返回上道门    /    +2.00 秒", 1.79)


func unlock(port, by_hand):
	port.lock = false
	releases += 1
	if by_hand:
		reflections += 1
	site.refresh(port, next_gate)
	pilot.dash_count = 2
	pilot.dash_cd = .0
	var p = port.orb.global_position
	fx.burst(p, .97, "cyan", true)
	fx.ring(p, 3.84, "ice", .48, port.dir)
	sfx("critical", .0, 1.08)
	sfx("shatter", -3., 1.25)
	hint("反制成功    /    冲刺已恢复" if by_hand else "通道已解锁    /    冲刺已恢复", 1.21)


func fire(start, forward, id, spread, muzzle):
	var port = site.ports[next_gate - 1]
	if port.lock and active:
		var orb = port.orb.global_position
		var hit = sphere(orb - start, forward, 1.155 if id != 1 else 1.55)
		if hit > 0. and trace(start, start + forward * hit).is_empty():
			shots += 1
			connects += 1
			hit_flash = .29
			hit_crit = true
			hit_kill = false
			fx.ray(muzzle, orb, .056, TINT[id], .15)
			app.pad.rumble(.22, .49, .12)
			sfx(["arc", "rift", "vanta"][id])
			unlock(port, false)
			return
	super.fire(start, forward, id, spread, muzzle)


func cross_gate(port):
	if port.lock:
		misses += 1
		pace.capture(pilot, clock_time(), true)
		penalty += 1.5
		hurt_flash = .48
		sfx("hurt")
		hint("闯过红门    /    +1.50 秒", 1.61)
		port.lock = false
	else:
		sfx("pickup", -2., .89 + next_gate * .023)
	fx.ring(port.anchor + UP * 2.52, 6.75, "cyan", .44, port.dir)
	fx.shine(port.anchor + UP * 1.2, "cyan", 4., 6.)
	pilot.dash_count = 2
	pilot.dash_cd = .0
	var stamp = clock_ms()
	splits.append(stamp)
	if pace.splits.size() == TOTAL:
		diff = stamp - pace.splits[next_gate - 1]
		difference_valid = true
	last_split = 1.777
	if next_gate == TOTAL:
		pace.capture(pilot, clock_time(), true)
		site.highlight(0)
		dead = true
		is_personal_best = (prior_best <= 0 or stamp < prior_best)
		if is_personal_best:
			app.records.run_ms = stamp
			if not pace.replace_best(ghost_file, splits):
				app.screenshot_note = "成绩已记录，无法保存影子"
				app.note_time = 3.
			app.write_profile()
		sfx("clear", 1.)
		app.show_state("time_result")
		return
	next_gate += 1
	site.highlight(next_gate)
	if next_gate in [7, 13]:
		sfx("chapter", .0)


func tick(dt, cmd):
	if dead:
		return
	entered += dt
	toast_timer = max(.0, toast_timer - dt)
	last_split = max(.0, last_split - dt)
	hit_flash = max(.0, hit_flash - dt)
	hurt_flash = max(.0, hurt_flash - 1.61 * dt)
	reflect_timer = max(.0, reflect_timer - dt)
	parry_cd = max(.0, parry_cd - dt)
	var trigger = cmd.shoot or cmd.tap or cmd.dash or cmd.jump or cmd.get("parry", false)
	if not active and (cmd.move.length() > .135 or trigger):
		begin_timer()
	if active:
		step_ticks += 1
		seconds = float(step_ticks) / Engine.physics_ticks_per_second
	var port = site.ports[next_gate - 1]
	if cmd.get("parry", false) and parry_cd <= .0:
		parry_cd = 1.63
		reflect_timer = .47
		pilot.rig.counter()
		sfx("wave", -1.65, 1.74)
		fx.ring(pilot.position + UP, 5.79, "cyan", .44)
		app.pad.rumble(.39, .43, .16)
	var before = pilot.position
	pilot.process_input(dt, cmd)
	site.tick(dt)
	if active:
		if cmd.use or pilot.position.y < .126 or pilot.position.distance_to(port.anchor) > 78.:
			recall()
		var rel = pilot.position - port.anchor
		var axis = rel.dot(port.dir)
		var lateral = abs(rel.dot(port.dir.cross(UP)))
		var reached = abs(axis) < .85 or (before - port.anchor).dot(port.dir) < .0 and axis >= .0
		if port.lock:
			var orb = port.orb.global_position
			fx.glint(orb - port.dir * 1.1, 3.3, "rose")
			if reflect_timer > .0 and (pilot.position + UP).distance_to(orb) < 6.45:
				unlock(port, true)
		if reached and lateral < 4.84 and rel.y > -.55 and rel.y < 6.79:
			cross_gate(port)
		if not dead:
			pace.capture(pilot, clock_time())
			pace.follow(clock_time())
			update_route()
	elif pilot.position.distance_to(Track.ROUTE[0]) > .8:
		begin_timer()
	for i in range(decals.size() - 1, -1, -1):
		decals[i][2] -= dt
		if decals[i][2] <= .0:
			decals.remove_at(i)
	fx.flush(dt)
