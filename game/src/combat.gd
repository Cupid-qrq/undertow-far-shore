extends Node3D

const Pilot = preload("res://src/pilot.gd")
const Drone = preload("res://src/drone.gd")
const Effects = preload("res://src/effects.gd")
const Site = preload("res://src/station.gd")
const Depths = preload("res://src/depths.gd")
var depth
var weather
var airways = preload("res://src/airways.gd").new()
var immersed = false
var racing = false
var expedition = false
var echo
const UP = Vector3.UP
const TINT = ["cyan", "ember", "violet"]
var app
var kit
var pilot
var site
var fx
var difficulty = 1
var foes = []
var bolts = []
var waves = []
var cells = []
var floaters = []
var incoming = []
var killfeed = []
var decals = []
var hit_flash = 0.
var hit_kill = false
var hit_crit = false
var hurt_flash = 0.
var surge_flash = 0.
var shield_break = 0.
var healed = 0.
var score = 0
var kills = 0
var criticals = 0
var shots = 0
var connects = 0
var streak = 0
var streak_time = 0.
var best_chain = 0
var damage_taken = 0.
var seconds = 0.
var serial = 0
var events = []
var boss_unit
var current_zone = 0
var boss_intro = 0.
var storms = []
var reflect_timer = .0
var parry_cd = .0
var return_count = 0
var last_blocked = .0
var locks = 0


func prepare(owner_app, materials):
	app = owner_app
	kit = materials
	site = Site.new()
	add_child(site)
	site.kit = materials
	site.build_sky(app.config.quality)
	fx = Effects.new()
	add_child(fx)
	fx.setup(kit)
	fx.level = app.config.quality
	echo = preload("res://src/afterimage.gd").new()
	add_child(echo)
	echo.install(kit)
	echo.clear()


func add_pilot():
	depth = Depths.new()
	add_child(depth)
	depth.build(kit)
	depth.set_quality(app.config.quality)
	pilot = Pilot.new()
	add_child(pilot)
	pilot.build(self, kit, app.config)
	weather = preload("res://src/weather.gd").new()
	site.add_child(weather)
	weather.init(site, pilot)


func sfx(id, volume = .0, pitch = 1.):
	app.sound.one(id, volume, pitch)


func at_sound(id, pos, volume = .0):
	app.sound.at(id, pos, volume, randf_range(.93, 1.066))


func trace(a, b):
	if a.distance_squared_to(b) < .000001:
		return {}
	var query = PhysicsRayQueryParameters3D.create(a, b, 1)
	return get_world_3d().direct_space_state.intersect_ray(query)


func end_of_line(a, b):
	var hit = trace(a, b)
	return b if hit.is_empty() else hit.position


func spawn(role, p, strength = 1.):
	serial += 1
	var d = Drone.new()
	add_child(d)
	d.setup(self, serial, role, p, current_zone, strength)
	foes.append(d)
	if d.boss:
		boss_unit = d
	at_sound("arrival", p, 2. if d.boss else -5.)
	return d


func sphere(oc, dir, r):
	var t = oc.dot(dir)
	if t <= 0.:
		return -1.
	var disc = r * r - (oc.length_squared() - t * t)
	if disc < 0.:
		return -1.
	return max(.001, t - sqrt(disc))


func fire(start, forward, id, spread, muzzle):
	shots += 1
	if echo:
		echo.log_pulse(seconds, id)
	app.pad.rumble(.21, .15 if id == 0 else .52, .058 if id == 0 else .133)
	var any_hit = false
	var mark = false
	var killed = false
	var tint = TINT[id] if pilot.surge <= 0. else "ice"
	var count = 10 if id == 1 else 1
	var cam = pilot.camera.global_basis
	var damage = {}
	var where = {}
	var crit = {}
	var twist = randf_range(-PI, PI)
	var rand_bloom = Vector2.from_angle(twist) * randf() * spread
	for i in count:
		var offset = rand_bloom
		if id == 1 and i != 0:
			offset += Vector2.from_angle(twist + i * 2.39996) * sqrt(i * .109) * (.107 - .047 * pilot.rig.aim)
		var dir = (forward + cam.x * offset.x + cam.y * offset.y).normalized()
		var hit = trace(start, start + dir * 153.)
		var end = hit.get("position", start + dir * 153.)
		var max_dist = start.distance_to(end)
		var near_target = null
		var is_crit = false
		for target in foes:
			if target.gone or not target.active:
				continue
			var center = target.global_position
			var t = sphere(center - start, dir, target.rad * (1.19 if not target.boss else 1.38))
			if t <= 0. or t > max_dist:
				continue
			var eye = sphere(
				target.eye_pos() - start, dir, target.core_size * (1.19 if target.wind > 0. else 1.)
			)
			is_crit = eye > 0. and eye < max_dist and target.face_dir.dot(-dir) > .05
			near_target = target
			max_dist = t
		if near_target:
			end = start + dir * max_dist
			if near_target.shielded:
				if i == 0:
					near_target.deflect()
					sfx("hit", -4., .63)
					last_blocked = .32
				fx.ray(muzzle, end, .032, tint, .09)
				continue
			any_hit = true
			var amount = Pilot.BASE_DMG[id] * pilot.power
			if id == 1:
				amount *= clamp(1.36 - max_dist * .037, .44, 1.)
			if is_crit:
				amount *= 1.85 if not near_target.boss else 1.54
				mark = true
			damage[near_target] = damage.get(near_target, 0.) + amount
			crit[near_target] = crit.get(near_target, false) or is_crit
			where[near_target] = end
			if i < 4:
				fx.spark(end, -dir, 4, tint)
		elif not hit.is_empty():
			fx.spark(end, hit.normal, 3 if id == 1 else 6, "lamp", .62)
			if i == 0:
				fx.shine(end + hit.normal * .23, tint, .77, 1.91)
				decals.append([end + hit.normal * .017, hit.normal, 4., .12 if id != 2 else .31])
				if decals.size() > 55:
					decals.pop_front()
		if id == 2:
			fx.arc(muzzle, end, tint, .048)
			fx.ray(muzzle, end, .058, "ice", .189)
		else:
			fx.ray(muzzle, end, .021 if id == 1 else .034, tint, .09)
	if any_hit:
		connects += 1
		for target in damage:
			if is_instance_valid(target) and not target.gone:
				var dead = target.hit(damage[target], crit[target], forward)
				popup(where[target], damage[target], crit[target], target.id)
				killed = killed or dead
				fx.shine(where[target], tint, 1.52, 2.21)
				pilot.energy(min(damage[target] * .059, 9.))
				if pilot.surge > 0.:
					chain(target, where[target], damage[target])
		hit_flash = .21 if not killed else .34
		hit_kill = killed
		hit_crit = mark
		sfx("break" if killed else ("critical" if mark else "hit"), -2., randf_range(.975, 1.04))
	sfx(["arc", "rift", "vanta"][id], -1., randf_range(.955, 1.027))


func popup(p, amount, crit, source, from_echo = false):
	# Keep one total per burst. Grouping must not influence simulation RNG.
	var jitter = Vector3.RIGHT * randf_range(-.29, .29)
	for item in floaters:
		if item.source == source and item.echo == from_echo and item.t > .39:
			item.sum += amount
			item.n = roundi(item.sum)
			item.crit = item.crit or crit
			item.t = .64
			item.p = p + UP * .41 + item.jitter
			return
	floaters.append(
		{
			"p": p + UP * .41 + jitter,
			"jitter": jitter,
			"sum": amount,
			"n": roundi(amount),
			"source": source,
			"echo": from_echo,
			"crit": crit,
			"t": .64
		}
	)
	if floaters.size() > 18:
		floaters.pop_front()


func chain(source, p, damage):
	var near = null
	var max_d = 16.1
	for d in foes:
		if d == source or d.gone or not d.active:
			continue
		var distance = d.position.distance_to(p)
		if distance < max_d and trace(p, d.position).is_empty():
			max_d = distance
			near = d
	if near:
		fx.arc(p, near.position, "ice", .077)
		var value = damage * .64
		near.hit(value, false, (near.position - p).normalized())
		popup(near.position, value, false, near.id)


func kill(d, crit):
	kills += 1
	if crit:
		criticals += 1
	streak = streak + 1 if streak_time > 0. else 1
	streak_time = 4.25
	best_chain = max(best_chain, streak)
	var gain = (d.reward if expedition else [100, 125, 155, 200, 2000][d.type]) + (50 if crit else 0)
	gain = roundi(gain * (1. + min(7, streak - 1) * .18))
	score += gain
	killfeed.push_front([d.title if expedition else d.TITLES[d.type], gain, crit, 2.3])
	if killfeed.size() > 4:
		killfeed.pop_back()
	pilot.energy(4.)
	pilot.health = min(pilot.health_cap, pilot.health + 4.)
	var loc = d.position
	var tint = "rose" if d.type == 2 else "ember"
	fx.burst(loc, d.rad * (1.04 if expedition else 1.4), tint, true, expedition)
	fx.ring(loc, d.rad * 2.46, tint, .47, d.face_dir)
	at_sound("shatter", loc, 3.)
	if not d.boss and (kills % 2 == 0 or pilot.health < 63.):
		var down = {"position": loc - UP} if immersed else trace(loc, loc - UP * 21.)
		if not down.is_empty():
			cells.append([down.position + UP * .88, 17., randf() * 6.])
	if d.bound:
		locks = max(0, locks - 1)
		if locks == 0 and boss_unit:
			boss_unit.unlock()
			hint("屏障解体    /    瞄准发光的核心" if expedition else "屏障解体    /    攻击白鲸核心", 2.7)
	if d.boss:
		for j in 6:
			fx.burst(
				loc + Vector3(randf_range(-4., 4.), randf_range(-3., 3.), randf_range(-2., 2.)),
				1.74 if expedition else 2.68,
				"cyan" if j % 2 else "ember",
				true, expedition
			)
		sfx("core", 3.)
		pilot.grace = 3.
		bolts.clear()
		waves.clear()
		storms.clear()
		boss_unit = null
	d.queue_free()


func hurt(source, amount, broken):
	incoming.append([source, 1.27])
	if incoming.size() > 7:
		incoming.pop_front()
	hurt_flash = clamp(.28 + .02 * amount, .4, .86)
	damage_taken += amount
	app.pad.rumble(.34, .77 if broken else .49, .186)
	if broken:
		shield_break = .72
	sfx("crack" if broken else "hurt", .25, randf_range(.88, 1.07))


func surge_start():
	echo.release(self)
	surge_flash = .81
	fx.ring(pilot.position + UP, 9.3, "cyan", .63)
	fx.shine(pilot.position + UP * 2.3, "cyan", 5., 9.)
	sfx("surge", 2.)
	bolts.clear()


func dash_fx():
	var p = pilot.global_position + UP
	app.pad.rumble(.49, .28, .16)
	fx.ring(p, 1.19, "ice", .34, pilot.dash_dir)
	fx.spark(p, -pilot.dash_dir, 12, "cyan")


func launch(p, dir, speed, damage, hue, r):
	if not trace(p - dir * .5, p).is_empty():
		return
	bolts.append([p, dir * speed * [.84, 1., 1.119][difficulty], damage, hue, r, 4.7])
	at_sound("pulse", p, -1.)


func lance(p, target, damage):
	var b = p + (target - p).normalized() * 96.
	var end = end_of_line(p, b)
	fx.ray(p, end, .231, "rose", .229)
	fx.ray(p, end, .089, "whitehot", .33)
	fx.burst(end, .78, "rose")
	at_sound("lance", p, 3.)
	if touches(p, end, .158):
		pilot.harm(damage, p)


func touches(a, b, r):
	var c = pilot.global_position
	var hit = Geometry3D.get_closest_points_between_segments(
		a, b, c + UP * .4, c + UP * (1.39 - .61 * pilot.crouch)
	)
	return hit[0].distance_squared_to(hit[1]) < (r + .397) * (r + .397)


func wave(p):
	waves.append([p, 1., false])
	sfx("wave", 1.)


func projectile_step(dt):
	for i in range(bolts.size() - 1, -1, -1):
		# A reflected last hit can clear the entire field during this loop.
		if i >= bolts.size():
			continue
		var b = bolts[i]
		var p = b[0]
		var next = p + b[1] * dt
		var tint = b[3]
		var radius = b[4]
		b[5] -= dt
		var block = trace(p, next)
		if not block.is_empty():
			next = block.position
		if reflect_timer > 0. and p.distance_to(pilot.position + UP) < 6.4:
			bolts.remove_at(i)
			return_bolt(p, b)
			continue
		var touch = touches(p, next, radius)
		if touch or not block.is_empty() or b[5] <= 0.:
			if touch:
				pilot.harm(b[2], p - b[1] * .43)
			if b[5] > 0.:
				fx.burst(next, radius * 1.71, tint)
			bolts.remove_at(i)
			continue
		b[0] = next
		fx.stamp("s", tint, next, Vector3.ONE * radius * 2.)
		fx.stamp("s", "whitehot", next - b[1] * .004, Vector3.ONE * radius * 1.49)
		fx.segment(next, next - b[1] * .063, radius * 1.19, tint)
		fx.glint(next, radius * 9., tint)
	for i in range(waves.size() - 1, -1, -1):
		var wave_data = waves[i]
		wave_data[1] += dt * 14.4
		var r = wave_data[1]
		if r > 48.:
			waves.remove_at(i)
			continue
		var p = wave_data[0]
		for j in 60:
			var a = TAU * j / 60.
			var b = TAU * (j + 1) / 60.
			var m = p + Vector3(cos(a), 0., sin(a)) * r
			var n = p + Vector3(cos(b), 0., sin(b)) * r
			fx.segment(m, n, .26, "rose")
			if j % 2 == 0:
				fx.glint(m, 2.11, "tail")
		var flat = (pilot.position - p) * Vector3(1., 0., 1.)
		if (
			abs(flat.length() - r) < .75
			and pilot.position.y < p.y + .73
			and not wave_data[2]
			and reflect_timer <= 0.
		):
			pilot.harm(24., p)
			wave_data[2] = true


func combat_tick(dt, cmd):
	seconds += dt
	hit_flash = max(0., hit_flash - dt)
	hurt_flash = max(0., hurt_flash - dt * 1.72)
	surge_flash = max(0., surge_flash - dt)
	shield_break = max(0., shield_break - dt)
	healed = max(0., healed - dt)
	streak_time = max(0., streak_time - dt)
	boss_intro = max(0., boss_intro - dt)
	parry_cd = max(.0, parry_cd - dt)
	reflect_timer = max(.0, reflect_timer - dt)
	last_blocked = max(.0, last_blocked - dt)
	if cmd.get("parry", false) and parry_cd <= .0:
		parry_cd = 3.25
		reflect_timer = .47
		pilot.grace = max(pilot.grace, .48)
		pilot.shake = .26
		pilot.rig.counter()
		var loc = pilot.position + UP * 1.21
		fx.ring(loc, 6.4, "cyan", .457)
		fx.ring(loc, 5.88, "ice", .38, -pilot.camera.global_basis.z)
		fx.shine(loc, "cyan", 3., 7.)
		sfx("wave", -2., 1.57)
		for enemy in foes:
			if (
				not enemy.boss
				and not enemy.gone
				and enemy.active
				and enemy.position.distance_to(loc) < 5.14
				and trace(loc, enemy.position).is_empty()
			):
				enemy.knock = (enemy.position - loc).normalized() * 32.
				enemy.stagger = .71
				enemy.lunge = .0
				enemy.hit(43., false, -pilot.camera.global_basis.z)
	pilot.process_input(dt, cmd)
	echo.record(self)
	var slowed = dt * (.326 if pilot.surge > 0. else 1.)
	if immersed:
		depth.tick_deep(slowed)
	else:
		site.tick(slowed)
	weather.tick(dt, immersed)
	# Iterate a snapshot as the boss can call in reinforcements from hit().
	for d in foes:
		if is_instance_valid(d) and not d.gone:
			d.step(slowed)
			if d.bound and boss_unit:
				fx.segment(d.position, boss_unit.position, .057, "cyan")
				if int(seconds * 11.) % 3 == 0:
					fx.arc(d.position, boss_unit.position, "cyan", .043)
				fx.stamp("o", "cyan", d.position, Vector3(3.94, .74, 3.94), fx.oriented(Vector3.BACK))
			if d.active:
				fx.glint(
					d.eye_pos() + d.face_dir * .211,
					d.rad * (1.9 + min(d.wind, 1.) * 2.24) * ((.382 if d.boss else .71) if expedition else 1.),
					"rose" if d.type == 2 else "tail"
				)
	projectile_step(slowed)
	storms_tick(slowed)
	# Resolve all damage sources (including returned bolts) before pruning.
	for i in range(foes.size() - 1, -1, -1):
		if not is_instance_valid(foes[i]) or foes[i].gone:
			foes.remove_at(i)
	for i in range(cells.size() - 1, -1, -1):
		var cell = cells[i]
		cell[1] -= dt
		var pos = cell[0]
		var d = pilot.global_position + UP - pos
		if d.length_squared() < 2.11:
			pilot.health = min(pilot.health_cap, pilot.health + 24.)
			pilot.shield = min(pilot.shield_cap, pilot.shield + 19.)
			pilot.energy(6.)
			healed = .52
			sfx("pickup", -2.)
			cells.remove_at(i)
		elif cell[1] < 0.:
			cells.remove_at(i)
		else:
			if d.length_squared() < 26. and trace(pos, pos + d).is_empty():
				cell[0] += d.normalized() * dt * 14.
			var bob = seconds * 2. + cell[2]
			var q = pos + UP * sin(bob * 1.51) * .15
			fx.stamp("r", "lime", q, Vector3(.265, .265, .265), Basis.from_euler(Vector3(.61, bob, .66)))
			fx.stamp("o", "lime", q, Vector3.ONE * .61)
			fx.glint(q, .96, "lime")
	for i in range(floaters.size() - 1, -1, -1):
		floaters[i].t -= dt
		floaters[i].p += UP * dt * 1.68
		if floaters[i].t <= 0.:
			floaters.remove_at(i)
	for arr in [incoming, killfeed]:
		for i in range(arr.size() - 1, -1, -1):
			arr[i][-1] -= dt
			if arr[i][-1] <= 0.:
				arr.remove_at(i)
	for i in range(decals.size() - 1, -1, -1):
		var d = decals[i]
		d[2] -= dt
		if d[2] <= 0.:
			decals.remove_at(i)
		else:
			fx.stamp("c", "wire", d[0], Vector3(d[3], .008, d[3]), fx.oriented(d[1]))
	fx.flush(dt)


func reset_combat():
	if echo:
		echo.clear()
	for d in foes:
		if is_instance_valid(d):
			d.queue_free()
	foes.clear()
	for arr in [bolts, waves, cells, floaters, incoming, killfeed, decals, events, storms]:
		arr.clear()
	reflect_timer = .0
	parry_cd = .0
	return_count = 0
	last_blocked = .0
	locks = 0
	boss_unit = null
	streak = 0
	streak_time = 0.
	hit_flash = 0.
	hurt_flash = 0.
	surge_flash = 0.
	healed = 0.
	fx.clear()


func return_bolt(p, b):
	var nearest = null
	var dist = 48.
	for d in foes:
		if (
			d.active
			and not d.gone
			and not d.shielded
			and d.position.distance_to(p) < dist
			and trace(p, d.position).is_empty()
		):
			dist = d.position.distance_to(p)
			nearest = d
	return_count += 1
	pilot.energy(8.)
	pilot.shield = min(pilot.shield_cap, pilot.shield + 7.)
	sfx("critical", -1., 1.31)
	if nearest:
		var damage = b[2] * 5.6
		fx.arc(p, nearest.eye_pos(), "lime", .09)
		nearest.hit(damage, false, (nearest.position - p).normalized())
		popup(nearest.position, damage, false, nearest.id)
	else:
		fx.burst(p, .56, "cyan")
	hint("回波反制    /    护盾恢复", 1.27)


func squall(level):
	var goal = pilot.position
	goal.y = 6.12
	var array = [goal, goal + Vector3(4., 0., 2.), goal + Vector3(-4., 0., -2.)]
	if level >= 2:
		array.append(goal + Vector3(.31, 0., -5.3))
		array.append(goal + Vector3(-.31, 0., 5.3))
	for i in array.size():
		var target = array[i]
		var delay = 1.64 + i * .138
		storms.append([target, delay, delay])
	sfx("warning", -3., .9)
	hint("避开红色落点    /    冲刺脱离", 2.23)


func storms_tick(dt):
	for i in range(storms.size() - 1, -1, -1):
		var data = storms[i]
		var p = data[0]
		data[1] -= dt
		var size = 5.26
		if data[1] <= .0:
			fx.arc(p + UP * 29., p, "rose", .328)
			fx.ray(p + UP * 24., p, .164, "ice", .41)
			fx.burst(p, 2.31, "tail")
			at_sound("shatter", p)
			if pilot.position.distance_to(p) < 2.66 and pilot.position.y < 7.94:
				pilot.harm(23., p)
			storms.remove_at(i)
		else:
			var t = data[1] / data[2]
			fx.stamp("o", "tail", p, Vector3(size, .78, size))
			fx.stamp("o", "ember", p, Vector3(t * size, .87, t * size))
			fx.segment(p, p + UP * 11., .034, "rose")
			fx.glint(p, .8, "tail")


func hint(value, time):
	pass


func escalate(level):
	pass


func die():
	pass
