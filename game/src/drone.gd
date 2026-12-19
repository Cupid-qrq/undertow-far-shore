extends "res://src/fabric.gd"
# Corrupted tide-harvesters. Local +Z is the exposed optical core.
const TITLES = ["巡游者", "掠影", "棱镜", "重载者", "白鲸"]
const FIELD = preload("res://shaders/barrier.gdshader")
const HULL = [121., 76., 144., 322., 6150.]
const SIZE = [.91, .71, .882, 1.34, 3.24]
const VEL = [5.1, 9.2, 4.55, 3.53, 6.55]
const ATTACK_DELAY = [2.1, 2.55, 3.5, 3.2, 2.5]
const WINDUP = [.66, .94, 1.19, .98, 1.25]
const EYE = [.52, .42, .5, .71, 1.43]
const UP = Vector3.UP
const X = Vector3.RIGHT
const Z = Vector3.BACK
var run
var type = 0
var hp = 1.
var cap = 1.
var rad = 1.
var core_size = 1.
var id = 0
var sector = 0
var active = false
var gone = false
var shell
var iris
var shoulder
var rotor
var wisps
var core_light
var tell
var birth = .0
var timer = .0
var cooldown = 1.
var wind = 0.
var lock = Vector3.ZERO
var origin = Vector3.ZERO
var waypoint = Vector3.ZERO
var velocity = Vector3.ZERO
var flash = .0
var stagger = .0
var knock = Vector3.ZERO
var patrol = 0.
var pattern = 0
var phase = 0
var lane = 0
var spin_speed = 1.
var seen = false
var search_delay = .0
var course = PackedVector3Array()
var course_id = 0
var lost = 0.
var los_time = 0.
var boss = false
var ram_dir = Vector3.ZERO
var lunge = .0
var face_dir = Vector3.BACK
var grace = .0
var sequence = 0
var shots_left = 0
var burst_delay = 0.
var bound = false
var shielded = false
var membrane
var pulse_age = .0
var fins = []
var streamers = []


func setup(session, index, role, p, zone, strength = 1.):
	run = session
	kit = run.kit
	id = index
	type = role
	boss = role == 4
	sector = zone
	cap = HULL[type] * strength * ([.82, 1., 1.19][run.difficulty])
	hp = cap
	rad = SIZE[type]
	core_size = EYE[type]
	position = p
	origin = p
	waypoint = p
	birth = 1.61 if boss else .63
	cooldown = (2.54 if boss else .8 + float(index % 5) * .233)
	spin_speed = (1. if id % 2 == 0 else -1.) * (1.3 + randf() * .6)
	lane = 1 if p.x > 0. else -1
	shell = at(self)
	iris = at(shell)
	rotor = at(shell)
	shoulder = at(shell)
	wisps = at(shell)
	var size = 1. if not boss else 1.11
	var body = ["bone", "orange", "alloy", "bone", "bone"][type]
	var armor = ["maroon", "gunmetal", "titanium", "safety", "ivory"][type]
	var glowing = "rose" if type == 2 else "tail"
	part("s", Vector3(0., 0., -.065), Vector3(1.61, 1.47, 1.56), "gunmetal", Vector3.ZERO, true, shell)
	# Nested gimbal rings and an aperture which widens before firing.
	part("o", Z * .274, Vector3(1.44, 2.5, 1.44), body, Vector3(PI * .5, 0, 0), true, shell)
	part("o", Z * .43, Vector3(1.08, 1.46, 1.08), "titanium", Vector3(PI * .5, 0, 0), true, shell)
	part("s", Z * .48, Vector3(1.05, 1.03, .671), "obsidian", Vector3.ZERO, true, shell)
	part("o", Z * .723, Vector3(.86, .88, .86), glowing, Vector3(PI * .5, 0, 0), false, iris)
	part("s", Z * .735, Vector3(.597, .589, .231), glowing, Vector3.ZERO, false, iris)
	part("s", Z * .841, Vector3(.309, .304, .139), "whitehot", Vector3.ZERO, false, iris)
	for j in 8:
		var a = Basis(Z, j * PI / 4.)
		bevel(a.y * .559 + Z * .58, Vector3(.198, .162, .196), "alloy", a, true, rotor)
		box(a.y * .551 + Z * .71, Vector3(.137, .038, .067), glowing, a, false, rotor)
	var blade_count = [4, 3, 6, 4, 8][type]
	for j in blade_count:
		var a = Basis(Z, (j + .5) * PI2 / blade_count)
		var tip = a.y
		var start = tip * .679
		var arm_length = [1.2, 1.51, 1.37, 1.4, 1.54][type]
		var tilt = a * Basis(X, -.48)
		bevel(start - Z * .22, Vector3(.442, .61, .832), "wire", a, true, shoulder)
		bevel(start + Z * .187, Vector3(.56, .584, .516), body, tilt, true, shoulder)
		bevel(tip * .89 + Z * .328, Vector3(.43, .223, .167), armor, tilt, true, shoulder)
		box(tip * .944 + Z * .384, Vector3(.248, .057, .077), glowing, tilt, false, shoulder)
		var scale_y = .625 if type == 0 else .93
		bevel(tip * (arm_length - .201) - Z * .361, Vector3(.386, scale_y, .42), "gunmetal", tilt, true, shoulder)
		bevel(tip * arm_length - Z * .428, Vector3(.31, scale_y, .253), armor, tilt, true, shoulder)
		box(tip * arm_length - Z * .274, Vector3(.076, scale_y * .6, .083), glowing, tilt, false, shoulder)
		tube(tip * .831 - Z * .628, tip * .831 - Z * .911, .355, "alloy", shoulder)
		tube(tip * .831 - Z * .916, tip * .831 - Z * 1.01, .264, "ember", shoulder, false)
		if boss or type == 3:
			for k in [-1, 1]:
				var side = a.x * k
				bevel(tip * 1.16 + side * .246 - Z * .078, Vector3(.161, .58, .428), body, tilt, true, shoulder)
				box(tip * 1.18 + side * .247 + Z * .113, Vector3(.081, .237, .096), "iron", tilt, false, shoulder)
	if type == 1:
		for s in [-1, 1]:
			bevel(
				X * s * .857 + Z * .54, Vector3(.26, .23, 1.81), "orange", Vector3(0., -.264 * s, 0.), true, shell
			)
			box(
				X * s * .841 + Z * .68, Vector3(.28, .082, 1.71), "ember", Vector3(0., -.264 * s, 0.), false, shell
			)
	if type == 2 or boss:
		for j in 2:
			part(
				"o",
				Z * (-.23 - j * .391),
				Vector3(3.3 + j * .315, .65, 3.3 + j * .315),
				"rose" if type == 2 else "ember",
				Vector3(PI * .5, 0, 0),
				false,
				wisps
			)
		for j in 12:
			var a = Basis(Z, PI * j / 6.)
			bevel(a.y * 1.636 - Z * .402, Vector3(.223, .356, .412), "alloy", a, true, wisps)
			box(a.y * 1.732 - Z * .123, Vector3(.11, .266, .185), "lamp", a, false, wisps)
	if boss:
		for s in [-1, 1]:
			for j in 3:
				var q = Vector3(s * (1.86 + j * .4), .39 - j * .29, -.8 - j * .44)
				var orient = Vector3(-.31, .36 * s, -s * .37)
				bevel(q, Vector3(.46, 1.77, .89), "gunmetal", orient, true, shell)
				bevel(q + Z * .428, Vector3(.356, 1.47, .386), "bone", orient, true, shell)
				box(q + Z * .637, Vector3(.123, 1.13, .121), "rose", orient, false, shell)
			for j in 5:
				var q = Vector3(1.54 * s, -.59 - j * .251, -.55 - j * .4)
				bevel(q, Vector3(.52 - j * .061, .35, .78), "alloy", Vector3(-.54, 0., 0.), true, shell)
				bevel(
					q + Z * .32, Vector3(.417 - j * .06, .129, .28), "ember", Vector3(-.54, 0., 0.), false, shell
				)
	if boss:
		manta()
		membrane = MeshInstance3D.new()
		var sphere_mesh = SphereMesh.new()
		sphere_mesh.radial_segments = 60
		sphere_mesh.rings = 30
		membrane.mesh = sphere_mesh
		var mat = ShaderMaterial.new()
		mat.shader = FIELD
		membrane.material_override = mat
		membrane.scale = Vector3(6.6, 4.34, 4.69)
		membrane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		membrane.visible = false
		shell.add_child(membrane)
	if type == 3:
		for s in [-1, 1]:
			var base = Vector3(1.25 * s, .0, .142)
			bevel(base, Vector3(.61, 1.16, .694), "iron", Vector3(0., 0., s * .17), true, shell)
			bevel(base + Z * .311, Vector3(.615, 1.06, .307), "ivory", Vector3(0., 0., s * .17), true, shell)
			for j in 3:
				bevel(
					base + Vector3(-.051 * (j - 1) * s, (j - 1) * .265, .49),
					Vector3(.401, .134, .085),
					"gunmetal",
					Vector3.ZERO,
					true,
					shell
				)
				box(
					base + Vector3(-.051 * (j - 1) * s, (j - 1) * .265, .548),
					Vector3(.254, .052, .06),
					"ember",
					Vector3.ZERO,
					false,
					shell
				)
	if type == 2:
		for s in [-1, 1]:
			bevel(
				X * 1.768 * s - Z * .16,
				Vector3(1.86, .146, .64),
				"bone",
				Vector3(0., .57 * s, .19 * s),
				true,
				shell
			)
			box(
				X * 1.742 * s + Z * .19,
				Vector3(1.75, .077, .093),
				"rose",
				Vector3(0., .57 * s, .19 * s),
				false,
				shell
			)
			for j in 3:
				bevel(
					Vector3((1.4 + j * .297) * s, .36, -.7),
					Vector3(.148, .862 - j * .16, .243),
					"maroon",
					Vector3(-.63, .0, s * .29),
					true,
					shell
				)
	flush()
	core_light = point(Z * .84, "ff2a15", .66, rad * 2.53, shell)
	core_light.light_volumetric_fog_energy = .15
	shell.scale = Vector3.ONE * rad * .025
	tell = MeshInstance3D.new()
	tell.mesh = kit.shapes.o
	tell.material_override = kit.palette.lamp
	tell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shell.add_child(tell)
	tell.position = Z * .95
	tell.rotation.x = PI * .5
	tell.visible = false


func eye_pos():
	return global_position + face_dir * rad * .745


func hit(amount, critical, away):
	if gone or not active:
		return false
	if boss and shielded:
		deflect()
		return false
	flash = .14
	knock += away * min(5., amount * .051) / (3. if boss else 1.)
	if critical and not boss and ((type != 3 and amount >= 35.) or amount >= 122.):
		stagger = .153
	hp = max(0., hp - amount)
	if boss and run.mode == run.HALO and phase < 2:
		var barrier = cap * (.663 if phase == 0 else .318)
		if hp <= barrier:
			hp = barrier
			shielded = true
			membrane.visible = true
			wind = 0.
			shots_left = 0
			cooldown = 1.32
	if hp <= 0.:
		gone = true
		run.kill(self, critical)
		return true
	if boss:
		if phase == 0 and hp <= cap * .663:
			phase = 1
			run.escalate(1)
		if phase == 1 and hp <= cap * .318:
			phase = 2
			run.escalate(2)
	return false


func step(dt):
	if gone:
		return
	timer += dt
	var pilot = run.pilot
	var aim_point = pilot.global_position + UP * (1.12 - pilot.crouch * .42)
	var delta = aim_point - position
	var dist = delta.length()
	var normal = delta.normalized()
	if birth > 0.:
		birth -= dt
		var a = clamp(1. - birth / (1.61 if boss else .63), 0., 1.)
		shell.scale = Vector3.ONE * rad * max(.002, smoothstep(0., .91, a))
		shell.position.y = (1. - a) * (8.2 if boss else 2.6)
		rotor.rotation.z += dt * 14.
		shoulder.rotation.z = (1. - a) * 2.95
		face_dir = normal
		if birth <= .0:
			active = true
			shell.position = Vector3.ZERO
			shell.scale = Vector3.ONE * rad
			run.fx.ring(position, rad * 1.68, "tail", .38, normal)
	else:
		flash = max(0., flash - dt)
		stagger = max(0., stagger - dt)
		knock = knock.lerp(Vector3.ZERO, 1. - exp(-8. * dt))
		los_time -= dt
		if los_time <= 0.:
			los_time = .131
			seen = run.trace(position, aim_point).is_empty()
			if seen:
				search_delay = .0
		lost = 0. if seen else lost + dt
		if bound:
			position = origin + Vector3(sin(timer * 1.5) * 1.67, cos(timer * 1.71) * 1.06, sin(timer * .85) * 2.54)
		if stagger <= 0.:
			if not bound:
				steer(dt, aim_point, dist)
			if lunge <= 0. and not shielded:
				fight(dt, aim_point, dist)
		# Never park a diving enemy across the camera after a charge.
		if not boss and not bound and lunge <= 0.:
			var away = position - pilot.camera.global_position
			var radius = rad * 1.37 + 1.54
			if away.length_squared() < radius * radius:
				var offset = away.normalized() if away.length() > .1 else -pilot.camera.global_basis.z
				var dest = pilot.camera.global_position + offset * radius
				if run.trace(position, dest).is_empty():
					position = dest
				else:
					velocity = UP * 4.
		var gaze = (lock - position).normalized() if wind > 0. and wind < .28 else normal
		face_dir = face_dir.lerp(gaze, 1. - exp(-6.5 * dt)).normalized()
		rotor.rotation.z += (2.3 + wind * 5.2) * spin_speed * dt
		wisps.rotation.z -= dt * spin_speed * .86
		if type == 1 or type == 2:
			shoulder.rotation.z += dt * spin_speed * (1.55 if type == 1 else .56)
		elif boss:
			shoulder.rotation.z += dt * (.19 + .179 * phase)
		else:
			shoulder.rotation.z = sin(timer * 1.39 + id) * .178
		shoulder.position.z = -.096 * wind - flash * .8
		var opening = 1. + clamp(wind * 1.58, 0., 1.) * .32 + flash * .94
		iris.scale = Vector3(opening, opening, 1.)
		core_light.light_energy = .51 + flash * 13.2 + min(1., wind) * 2.1
		tell.visible = wind > 0.
		if wind > 0.:
			tell.scale = Vector3.ONE * (.55 + wind * .95)
		shell.position.z = -flash * rad * .73
	if boss:
		pulse_age = max(.0, pulse_age - dt)
		if shielded:
			membrane.material_override.set_shader_parameter("hit", pulse_age * 5.)
		for pair in fins:
			pair[0].rotation.z = (.16 * sin(timer * 2.1) - .074) * pair[1]
		for pair in streamers:
			pair[0].rotation.x = sin(timer * 2.7 + pair[1] * .66) * .33 - .27
			pair[0].rotation.z = sin(timer * 1.6 + pair[1] * .39) * .21 + .23 * pair[2]
	if face_dir.length_squared() > .001 and abs(face_dir.y) < .999:
		basis = Basis.looking_at(-face_dir, UP)


func steer(dt, target, dist):
	if lunge > 0.:
		lunge -= dt
		var next = position + ram_dir * dt * 26.7
		if not run.trace(position, next + ram_dir * .45).is_empty():
			lunge = 0.
			stagger = .775
			run.fx.spark(position, ram_dir * -1., 10, "ember")
		else:
			position = next
			if position.distance_to(target) < 1.52:
				run.pilot.harm(19., position)
				run.fx.ring(position, 2.64, "tail", .32)
				lunge = 0.
				stagger = .153
				velocity = -ram_dir * 7.9 + UP * 1.1
				knock = -ram_dir * 12.
				patrol = .0
		return
	if boss:
		var goal = Vector3(sin(timer * .45) * 7.1, 13.75 + 1.81 * cos(timer * .83), -124. + sin(timer * .59) * 4.)
		if phase == 2:
			goal.z += 3.8 * cos(timer * 1.41)
		velocity = (goal - position).limit_length(7.16)
		position += velocity * dt
		return
	patrol -= dt
	var too_close = dist < 5.1 and type != 1
	if patrol <= 0. or (position.distance_to(waypoint) < 1.71 and wind <= 0.):
		patrol = randf_range(1.76, 3.14)
		var radius = [12., 7.4, 17., 13.][type]
		var away = position - target
		away.y = 0.
		var a = away.normalized().rotated(UP, sign(spin_speed) * randf_range(.46, 1.03))
		if too_close:
			a = away.normalized()
		waypoint = target + a * radius
		waypoint.y = target.y + randf_range(1.85, 4.71)
		if type == 2:
			waypoint.y += 1.91
		if sector == 0:
			waypoint.x = clamp(waypoint.x, -18.2, 18.2)
			waypoint.z = clamp(waypoint.z, -16.7, 21.2)
			waypoint.y = clamp(waypoint.y, 4.47 if abs(waypoint.x) < 11. else 6.46, 8.7)
		elif sector == 1:
			waypoint.z = clamp(waypoint.z, -76., -41.7)
			waypoint.x = clamp(waypoint.x, -17.6, 17.6)
			waypoint.y = clamp(waypoint.y, 6.23 if abs(waypoint.x) > 10.5 else 4.42, 9.)
			if abs(waypoint.x) < 4.72 and abs(waypoint.z + 59.) < 5.2:
				waypoint.x = lane * 6.61
		elif sector == 3:
			waypoint.x = clamp(waypoint.x, -22., 22.)
			waypoint.y = clamp(target.y + randf_range(-5., 5.), -85., -69.)
			waypoint.z = clamp(waypoint.z, -35., 25.)
		else:
			var vec = (waypoint - Vector3(0., 0., -119.)) * Vector3(1, 0, 1)
			vec = vec.limit_length(18.44)
			waypoint = Vector3(vec.x, clamp(waypoint.y, 10.52, 15.5), vec.z - 119.)
	var goal = waypoint
	if lost > .37 and not seen:
		search_delay -= dt
		if search_delay <= 0.:
			search_delay = 1.49 + float(id % 4) * .115
			course = run.airways.path(run, sector, position, target)
			course_id = 0
		while course_id < course.size() and position.distance_squared_to(course[course_id]) < 2.76:
			course_id += 1
		if course_id < course.size():
			goal = course[course_id]
		else:
			goal = target + UP * 2.1
		if lost > 5.25 and course.size() > 0 and course_id < course.size():
			# Commit to the next portal, even when an orbit was requested.
			velocity = velocity.lerp((goal - position).normalized() * VEL[type], .291)
	var want = (goal - position).limit_length(1.) * VEL[type]
	want.y += cos(timer * 2.51 + id) * .85
	if wind > 0.:
		want *= .21
	for other in run.foes:
		if other == self or other.gone:
			continue
		var diff = position - other.position
		var range2 = (rad + other.rad) * 1.63
		if diff.length_squared() < range2 * range2:
			want += diff.normalized() * 4.83
	velocity = velocity.lerp(want, 1. - exp(-3.5 * dt))
	var motion = (velocity + knock) * dt
	if motion.length_squared() < .0000001:
		return
	var stop = run.trace(position, position + motion + motion.normalized() * rad * .95)
	if not stop.is_empty():
		var n = stop.normal
		motion = motion.slide(n) + n * dt * .84
		velocity = velocity.slide(n)
		if lost > .56 and abs(n.y) < .6:
			var along = n.cross(UP)
			var sense = sign((goal - position).dot(along))
			motion += along * (sense if sense != 0. else sign(spin_speed)) * dt * 2.34
			if position.y < goal.y - .5:
				motion += UP * dt * 1.6
	position += motion
	if sector == 3:
		position.y = clamp(position.y, -87., -68.)
	else:
		position.y = max(position.y, rad + (.57 if sector != 2 else 6.57))


func fight(dt, target, dist):
	if shots_left > 0:
		burst_delay -= dt
		if burst_delay <= 0.:
			burst_delay = .152
			run.launch(eye_pos(), (target - position).normalized(), 18.6, 8., "tail", .151)
			shots_left -= 1
	if wind > 0.:
		if wind > .35 and type != 2 and pattern != 2:
			lock = target
		if (type == 2 or (boss and pattern == 2)) and not boss_ring():
			run.fx.ray(
				eye_pos(), run.end_of_line(eye_pos(), lock), .014 + .028 * max(0., .65 - wind), "rose", .038
			)
		wind = max(0., wind - dt)
		if wind <= 0.:
			execute_attack(dist)
			cooldown = ATTACK_DELAY[type] * randf_range(.86, 1.19) * [1.22, 1., .86][run.difficulty]
			if boss:
				cooldown = 1.53 - phase * .292
		return
	cooldown -= dt
	if cooldown > 0. or dist > 36. or (not seen and not boss):
		return
	if type == 1 and dist > 16.:
		return
	pattern = sequence % 4
	sequence += 1
	wind = WINDUP[type]
	if boss:
		wind -= phase * .108
		if phase > 0 and pattern in [0, 3]:
			run.squall(phase)
	lock = target
	if boss_ring():
		run.hint("脉冲来袭    /    跳跃或冲刺穿过波面", 2.43)
		run.sfx("warning", 1.)
		run.fx.ring(Vector3(position.x, 6.21, position.z), 4.3, "rose", wind)
	elif type == 2 or (boss and pattern == 2):
		run.at_sound("aim", position, 2.)
	else:
		run.at_sound("prime", position, 1.)


func boss_ring():
	return boss and pattern == 1


func execute_attack(dist):
	var eye = eye_pos()
	var aim = (lock - eye).normalized()
	if type == 0:
		run.launch(eye, aim, 17.75, 12., "tail", .211)
	elif type == 1:
		ram_dir = (lock - position).normalized()
		lunge = clamp((dist + .21) / 26.7, .18, .71)
		run.at_sound("swoop", position)
	elif type == 2:
		run.lance(eye, lock, 24.)
	elif type == 3:
		run.launch(eye, aim, 13.56, 18., "ember", .341)
		shots_left = 3
		burst_delay = .28
	else:
		match pattern:
			0:
				for i in range(-2 - phase, 3 + phase):
					run.launch(eye, aim.rotated(UP, float(i) * .164), 16.5, 15., "ember", .314)
				shots_left = 2 + phase
				burst_delay = .31
			1:
				run.wave(Vector3(position.x, 6.25, position.z))
			2:
				run.lance(eye, lock, 29.)
				for side in [-1, 1]:
					run.launch(eye, aim.rotated(UP, .221 * side), 19., 13., "rose", .242)
			3:
				for i in 12 + phase * 3:
					var a = i * PI2 / (12 + phase * 3)
					var dir = Vector3(sin(a), -.343, cos(a)).normalized()
					run.launch(eye, dir, 14.1, 14., "rose", .26)
				shots_left = 4 + phase * 2
				burst_delay = .2


func deflect():
	pulse_age = .21
	run.fx.ring(eye_pos() + face_dir * 1.4, rad * .62, "cyan", .218, face_dir)


func unlock():
	shielded = false
	membrane.visible = false
	wind = 0.
	cooldown = .68
	sequence = 1
	run.fx.ring(position, rad * 3.11, "cyan", .74, face_dir)
	run.at_sound("crack", position, 3.)


func manta():
	# Articulated hydrofoils, sensory filaments and rear vanes.
	for s in [-1, 1]:
		var root = at(shell, X * 1.27 * s - Z * .58)
		fins.append([root, s])
		for j in 7:
			var q = Vector3(s * (1.05 + j * .163), .24 - j * .122, -j * .31)
			var rot = Vector3(.04, s * (.27 + j * .017), s * (.31 - j * .079))
			bevel(q, Vector3(2.33 + j * .16, .216, .41), "ivory" if j % 3 != 1 else "titanium", rot, true, root)
			box(q + Vector3(.0, .063, .19), Vector3(2.24 + j * .16, .059, .12), "gunmetal", rot, false, root)
			box(
				q + Vector3(s * .076, .094, .228),
				Vector3(2. + j * .17, .042, .067),
				"rose" if j % 3 == 1 else "ember",
				rot,
				false,
				root
			)
			var tip = q + Basis.from_euler(rot).x * s * (1.206 + j * .08)
			bevel(tip, Vector3(.163, .248, .42), "gunmetal", rot, true, root)
			bevel(tip + Z * .232, Vector3(.134, .142, .084), "ice", rot, false, root)
		for j in 3:
			var thread = at(shell, Vector3(s * (1.14 + j * .392), -1.12, -.74 - j * .414))
			streamers.append([thread, j, s])
			var last = Vector3.ZERO
			for k in 7:
				var node = Vector3(s * .12 * sin(k * .66), -.268 * (k + 1), -.135 * k)
				tube(last, node, .092, "titanium", thread, true, "t")
				part(
					"s",
					node,
					Vector3.ONE * (.146 - k * .01),
					"rose" if k % 3 == 0 else "alloy",
					Vector3.ZERO,
					false,
					thread
				)
				last = node
			part("s", last, Vector3.ONE * .166, "lamp", Vector3.ZERO, false, thread)
