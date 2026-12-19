extends "res://src/industry.gd"
# A continuous loop round the tidal generators. The deck of each island is
# the origin of its gate. The central lanes reward a running double jump.
const ROUTE = [
	Vector3(0., 4., 0.),
	Vector3(0., 4., -21.),
	Vector3(0., 4., -44.),
	Vector3(-6., 5., -66.),
	Vector3(-6., 5., -89.),
	Vector3(0., 6., -110.),
	Vector3(16., 6., -126.),
	Vector3(39., 6., -126.),
	Vector3(62., 7., -126.),
	Vector3(85., 7., -126.),
	Vector3(106., 7., -118.),
	Vector3(121., 8., -103.),
	Vector3(124., 8., -81.),
	Vector3(124., 7., -57.),
	Vector3(116., 7., -36.),
	Vector3(116., 8., -14.),
	Vector3(100., 8., 2.),
	Vector3(78., 9., 2.),
	Vector3(54., 9., 2.)
]
const RED_GATES = [3, 5, 8, 11, 15, 17]
const AREAS = ["潮汐堤岸", "弧光隧道", "风电高架"]
const HUES = ["cyan", "violet", "lamp"]
const COLORS = ["46eafa", "ad69ff", "ffac47"]
const SCREEN = preload("res://shaders/phase_gate.gdshader")
var ports = []
var drums = []
var ferries = []
var rotor
var skyline = Vector3(56., 0., -60.)
var live_port = 1


func build_polar():
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = preload("res://shaders/polar.gdshader")
	sky_mat.set_shader_parameter("detail", kit.noise)
	env.sky.sky_material = sky_mat
	env.ambient_light_color = Color("7b91cc")
	env.ambient_light_energy = 1.12
	env.ambient_light_sky_contribution = .45
	env.tonemap_exposure = 1.08
	env.volumetric_fog_albedo = Color("385187")
	env.volumetric_fog_ambient_inject = .28
	env.fog_light_color = Color("45639a")
	env.fog_light_energy = .7
	env.fog_height = -1.
	env.fog_height_density = .31
	env.volumetric_fog_density = .0023
	env.glow_intensity = .245
	env.glow_hdr_threshold = 1.16
	sun.look_at(-Vector3(.265, .383, -1.))
	sun.light_energy = 2.14
	sun.light_color = Color("96baff")
	sun.light_specular = .155
	set_quality(detail)
	var sea = ocean(Vector3(58., -2.35, -54.), Vector2(580., 580.), 410, .68)
	sea.material_override.set_shader_parameter("abyss", Color("03152a"))
	ocean(Vector3(60., -4., -49.), Vector2(1550., 1550.), 130, .62)
	for i in 19:
		var dir = Basis(UP, float(i) * PI2 / 19.)
		var p = skyline + dir.z * rng.randf_range(196., 294.)
		p.y = -6.
		massif(p, rng.randf_range(16., 65.), rng.randf_range(33., 61.))
	for i in 29:
		var a = float(i) * PI2 / 29.
		var spot = skyline + Vector3(sin(a), 0., cos(a)) * rng.randf_range(128., 167.) - UP * 4.8
		if i % 3 == 1:
			windmill(spot, rng.randf_range(42., 79.))
		else:
			distant_block(spot, rng.randf_range(11., 33.), rng.randf_range(8., 19.))
	for i in 6:
		windmill(Vector3(160. + 8. * sin(i * 3.1), -3., 22. - i * 27.), 40. + 6.2 * cos(i * 1.45))
		windmill(Vector3(-39. + 5. * sin(i * 3.), -4., 21. - i * 34.), 44.)
	generator()
	skiffs()
	flush()


func set_quality(level):
	super.set_quality(level)
	env.fog_density = .00372 if level == 2 else .00421


func generator():
	var center = skyline + UP * 32.
	tube(skyline - UP * 4., center + UP * 4., 21.6, "iron")
	tube(skyline + UP * 7., center - UP * 6., 22.2, "alloy")
	for y in [3., 6., 11., 26., 32., 35.]:
		tube(skyline + UP * y, skyline + UP * (y + .32), 22.9, "cyan" if y < 10. else "violet")
	for i in 20:
		var b = Basis(UP, i * PI2 / 20.)
		var p = center + b.z * 12.
		bevel(p - UP * 17.8, Vector3(2., 39., 2.), "steel", b)
		bevel(p - UP * .1, Vector3(2.18, 4.1, 2.22), "white" if i % 3 else "red", b)
		bevel(p + b.z * 1.025 - UP * 14., Vector3(.27, 21., .21), "cyan", b, false)
		line(p + UP * 2., p + UP * 10., .145, "iron")
		part("s", p + UP * 10., Vector3.ONE * .53, "tail")
		if i % 2 == 0:
			var foot = skyline + b.z * 28.
			tube(foot - UP * 5., foot + UP * 5., 3.9, "iron")
			tube(foot + UP * 4.4, foot + UP * 5., 4.1, "steel")
			strut(foot + UP * 4., p, 1.5, "iron")
			cable(foot + UP * 3. + b.z * 2., p + UP * 9., 3., .133)
			part("s", foot + UP * 5.4, Vector3.ONE * .66, "ice")
	rotor = at(self, center + UP * 28., Vector3(0., .0, .26))
	for j in 3:
		var spin = at(rotor, UP * ((j - 1) * 6.3))
		drums.append([spin, .076 if j % 2 == 0 else -.116])
		var r = 32. - j * 3.
		for i in 72:
			var b = Basis(UP, PI2 * i / 72.)
			var p = b.z * r
			box(p, Vector3(2.87 - j * .27, 1.47, 4.12), "steel" if (i + j) % 5 else "iron", b, false, spin)
			box(
				p + b.z * 2.13,
				Vector3(2.62 - j * .24, .38, .21),
				HUES[j] if i % 5 else "iron",
				b,
				false,
				spin
			)
			box(p - b.z * 2.12, Vector3(2.73 - j * .24, .27, .23), "ice", b, false, spin)
			if i % 4 == 0:
				bevel(p + UP * .62, Vector3(1.86, 1.44, 5.4), "iron", b, false, spin)
				part("s", p + b.z * 2.73 + UP * .76, Vector3.ONE * .52, "tail", Vector3.ZERO, false, spin)
		beam(central_axis(j), Vector2(12. - j * 3., 113.), ["48e6fd", "b46cf5", "ffa758"][j], .165)
	for k in [-1, 1]:
		for j in 4:
			var p = Vector3(k * 12. + 61., -5., -37. - j * 16.)
			if (p - skyline).length() < 16.:
				continue
			distant_block(p, 12. + j * 4., 8.)
			var tip = p + UP * (13. + j * 4.)
			cable(tip, center + UP * 2., 3.6, .073)


func central_axis(i):
	return skyline + UP * 77. + Vector3((i - 1) * 6., 0., 1.)


func beam(pos, dim, tint, strength):
	var node = MeshInstance3D.new()
	node.mesh = QuadMesh.new()
	node.position = pos
	node.scale = Vector3(dim.x, dim.y, 1.)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://shaders/pillar.gdshader")
	mat.set_shader_parameter("radiance", Color(tint))
	mat.set_shader_parameter("intensity", strength)
	node.material_override = mat
	add_child(node)


func skiffs():
	for i in 7:
		var root = at(self)
		ferries.append(root)
		bevel(Vector3.ZERO, Vector3(3.4, 1.41, 7.74), "alloy", Vector3(-.12, 0., 0.), false, root)
		bevel(Vector3(0., .72, -1.72), Vector3(2.56, 1.25, 3.43), "glass", Vector3(-.26, 0., 0.), false, root)
		for s in [-1, 1]:
			bevel(
				Vector3(s * 2.81, 0., .67),
				Vector3(3.67, .62, 2.3),
				"steel",
				Vector3(0., s * .37, .0),
				false,
				root
			)
			tube(Vector3(s * 3.88, .0, -1.14), Vector3(s * 3.88, .0, 3.42), 1.06, "iron", root, false)
			tube(Vector3(s * 3.88, .0, 3.44), Vector3(s * 3.88, .0, 3.67), .94, "cyan", root, false)
			part("s", Vector3(3.88 * s, .0, -1.16), Vector3.ONE * .51, "tail", Vector3.ZERO, false, root)


func build_run():
	for i in ROUTE.size():
		var p = ROUTE[i]
		var leg = clampi(int((i - 1) / 6), 0, 2)
		var hue = HUES[leg]
		var dir = route_dir(i)
		var yaw = atan2(-dir.x, -dir.z)
		var b = Basis(UP, yaw)
		var d = 16. if i in [0, 5, 6, 10, 11, 14, 15, 16, 18] else 14.8
		deck(p, d, d, "deck" if leg != 1 else "slab", 1.44)
		tube(Vector3(p.x, -6., p.z), p - UP * 1.4, 6.3, "iron")
		tube(p - UP * 3., p - UP * 2.5, 6.47, hue)
		for s in [-1, 1]:
			for k in [-1, 1]:
				var corner = p + Vector3(.421 * s, 0., .421 * k) * d
				tube(corner - UP * 16., corner - UP * 1.47, 1.37, "steel")
				tube(corner - UP * 2.17, corner - UP * 1.75, 1.47, hue)
				var forward = p + Vector3(d * .48 * s, 0., 0.)
				var side = p + Vector3(0., 0., d * .48 * s)
				var color = "white" if k == 1 else hue
				box(
					forward + Vector3(.22 * k, .014, 0.),
					Vector3(.139, .015, d * .92),
					color,
					Vector3.ZERO,
					false
				)
				box(
					side + Vector3(0., .014, .22 * k),
					Vector3(d * .92, .015, .139),
					color,
					Vector3.ZERO,
					false
				)
			for n in range(-3, 4):
				var v = p + b.x * 3.21 * s + b.z * n * 1.68
				box(v + UP * .013, Vector3(.18, .017, .915), "sun" if n % 2 else "stripe", b, false)
			var post = p + Vector3(s * 6.64, .0, s * 6.61)
			bevel(post + UP * .144, Vector3(.37, .29, .37), "iron")
			bevel(post + UP * .31, Vector3(.283, .063, .284), hue, Vector3.ZERO, false)
		if i < ROUTE.size() - 1:
			for n in 3:
				arrow(p - b.z * (3.9 + n * .92) + UP * .026, yaw, 1.55, hue)
			var jump = p - b.z * (d * .5 - .94) + UP * .047
			for side in [-1, 1]:
				for j in 4:
					box(
						jump + b.x * side * (.981 + j * .42),
						Vector3(.231, .012, .42),
						"sun",
						b * Basis(UP, .449 * side),
						false
					)
			box(jump, Vector3(1.65, .019, .102), "paint", b, false)
			var q = (p + ROUTE[i + 1]) * .5
			if i in [1, 3, 6, 7, 8, 11, 12, 14, 16, 17]:
				var offset = 1. if i % 2 else -1.
				var spur = q + b.x * offset * 4.76
				deck(spur, 3.4, 3.4, "grid", .52)
				box(spur + UP * .012, Vector3(2.81, .012, 2.81), "blue")
				tube(spur - UP * 13., spur - UP * .45, 1.05, "alloy")
				arrow(spur + UP * .043, yaw, 1.31, "ice")
				for s in [-1, 1]:
					box(spur + b.x * s * 1.54 + UP * .011, Vector3(.17, .046, 3.01), "ice", b, false)
		if i > 0:
			build_port(i, leg)
		else:
			label(
				"NIGHT   /   RUN",
				p + UP * .04 + NORTH * 2.71,
				.61,
				"f5f4e6",
				FLOOR_TEXT,
				kit.BOLD,
				null,
				true
			)
			for s in [-1, 1]:
				rail(p + Vector3(s * 7.6, 0., 7.65), p + Vector3(s * 7.6, 0., -6.8))
				cargo(p + Vector3(s * 5.94, 0., -3.9), .931, "blue")
				banner(p + Vector3(6.8 * s, 6.9, -5.97), 1.85, 5.5, 0., "157a8a")
				tube(p + Vector3(7.36 * s, -.31, -6.), p + Vector3(7.36 * s, 7.2, -6.), .167, "steel")
				for j in 4:
					box(p + Vector3(4.28 * s, .017, 1.1 + j * 1.18), Vector3(.21, .03, .56), "sun")
		if i in [2, 4, 13, 14]:
			for s in [-1, 1]:
				streetlight(Vector3(p.x + 7.06 * s, p.y, p.z), -s)
				cargo(p + Vector3(s * 6., 0., 3.8), .91, "steel")
		if i in [1, 3, 5]:
			pylons(p, i)
		if i == 18:
			beam(p + UP * 14.62, Vector2(8., 42.), "ff9441", .357)
	flush()


func route_dir(i):
	var k = min(i, ROUTE.size() - 2)
	var v = ROUTE[k + 1] - ROUTE[k]
	v.y = 0.
	return v.normalized()


func pylons(p, i):
	for s in [-1, 1]:
		if i == 5 and s > 0:
			continue
		var center = p + EAST * 14. * s
		distant_block(center - UP * 16., 20. + 7. * cos(float(i)), 8.)
		tube(center - UP * 2., center + UP * 16., 2.63, "alloy")
		tube(center + UP * 14., center + UP * 17., 2.74, "blue")
		tube(center + UP * 17., center + UP * 17.36, 2.75, "ice")
		line(center + UP * 17.2, center + UP * 22., .121, "iron")
		var support = center + Vector3(.0, .0, -11.)
		tube(support - UP * 14., support + UP * 11., .54, "iron")
		cable(center + UP * 14., support + UP * 11., 2.31, .067)
		for n in 5:
			line(center + UP * (9. + n * .56), support + UP * (6.82 + n * .65), .122, "steel")


func build_port(i, leg):
	var p = ROUTE[i]
	var dir = route_dir(i - 1)
	var yaw = atan2(-dir.x, -dir.z)
	var b = Basis(UP, yaw)
	var hue = HUES[leg]
	var structure = at(self, p, Vector3(.0, yaw, .0))
	var field = at(structure)
	collision(p + UP * 7.24, Vector3(10.21, .87, .81), Vector3(.0, yaw, .0))
	for s in [-1, 1]:
		var foot = EAST * s * 4.84
		collision(p + b * foot + UP * 3.56, Vector3(.62, 7.22, .848), Vector3(.0, yaw, .0))
		bevel(foot + UP * .58, Vector3(.88, 1.16, 1.23), "iron", Vector3.ZERO, true, structure)
		bevel(foot + UP * 3.62, Vector3(.495, 7.35, .773), "alloy", Vector3.ZERO, true, structure)
		bevel(foot + UP * 5.84, Vector3(.648, 2.16, .92), "white", Vector3.ZERO, true, structure)
		bevel(
			foot + UP * 2.32,
			Vector3(.551, 1.21, .884),
			"blue" if leg == 0 else "red",
			Vector3.ZERO,
			true,
			structure
		)
		box(
			foot + UP * 3.64 + Vector3.BACK * .46,
			Vector3(.129, 6.67, .142),
			hue,
			Vector3.ZERO,
			false,
			structure
		)
		strut(foot + UP * 5.9, foot + UP * 7.25 - EAST * .96 * s, .29, "white", structure)
		box(foot + UP * 3.24 - EAST * .29 * s, Vector3(.24, 6.41, .37), "dim", Vector3.ZERO, false, structure)
		box(foot + UP * 3.24 - EAST * .41 * s, Vector3(.14, 6.42, .41), "cyan", Vector3.ZERO, false, field)
	bevel(UP * 7.24, Vector3(10.21, .87, .823), "iron", Vector3.ZERO, true, structure)
	box(UP * 6.78, Vector3(9.24, .096, .3), hue, Vector3.ZERO, false, structure)
	bevel(UP * 7.24 + Vector3.BACK * .421, Vector3(5.61, .92, .121), "alloy", Vector3.ZERO, true, structure)
	var text = "FINISH" if i == ROUTE.size() - 1 else "GATE     %02d" % i
	label(text, Vector3(.0, 7.26, .516), .585, "f0fffe", Vector3.ZERO, kit.BOLD, structure, true)
	box(UP * .037, Vector3(9.23, .027, .28), hue, Vector3.ZERO, false, structure)
	for s in [-1, 1]:
		for j in 4:
			box(
				Vector3(s * (2.99 + .421 * j), 7.23, .441),
				Vector3(.162, .58, .085),
				hue,
				Vector3(0., 0., s * .245),
				false,
				structure
			)
	var screen = MeshInstance3D.new()
	field.add_child(screen)
	screen.position = UP * 3.39
	screen.mesh = QuadMesh.new()
	screen.scale = Vector3(9.25, 6.78, 1.)
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat = ShaderMaterial.new()
	mat.shader = SCREEN
	screen.material_override = mat
	var glow = point(p + UP * 4. + b.z * .87, COLORS[leg], 3.85, 8.83)
	glow.light_volumetric_fog_energy = .56
	var orb = at(structure, Vector3(.0, 3.474, .86))
	part("s", Vector3.ZERO, Vector3.ONE * 1.64, "rose", Vector3.ZERO, false, orb)
	part("s", Vector3.BACK * .431, Vector3.ONE * 1.13, "whitehot", Vector3.ZERO, false, orb)
	part("o", Vector3.ZERO, Vector3(2.171, 2.51, 2.171), "laser", Vector3(PI * .5, 0., 0.), false, orb)
	for j in 4:
		var rb = Basis(Vector3.BACK, j * PI * .5)
		bevel(rb.x * 1.196, Vector3(.56, .38, .49), "iron", rb, false, orb)
		bevel(rb.x * 1.46, Vector3(.166, .341, .47), "rose", rb, false, orb)
	ports.append(
		{
			"anchor": p,
			"index": i,
			"active": field,
			"lamp": glow,
			"orb": orb,
			"mat": mat,
			"lock": false,
			"leg": leg,
			"dir": dir
		}
	)


func build_tunnel():
	for i in 27:
		var p = Vector3(14. + 3.08 * i, 10.47, -126.)
		var arc = at(self, p, Vector3(.0, -PI * .5, .0))
		var wide = i % 6 == 0
		for k in 17:
			var a = (k - 8) * .267
			var b = Basis(Vector3.BACK, a)
			var v = b.y * 11.4
			box(v, Vector3(3.13, .76, 2.83), "iron" if k % 4 else "steel", b, false, arc)
			if i % 2 == 0:
				box(v - b.y * .45, Vector3(3.02, .26, .131), "violet" if wide else "dim", b, false, arc)
			if k in [2, 3, 8, 13, 14]:
				box(v - b.y * .5, Vector3(.34, .28, 3.29), "cyan" if k != 8 else "violet", b, false, arc)
			if k in [1, 5, 11, 15]:
				tube(
					v - b.y * .35 + Vector3.BACK * 1.66,
					v - b.y * .35 + Vector3.FORWARD * 1.66,
					.84,
					"alloy",
					arc,
					false
				)
		if i % 5 == 0:
			point(p + UP * 7., "763dff" if i % 2 == 0 else "3ab4fa", 6.2, 17.3)
			for s in [-1, 1]:
				var column = p + Vector3.BACK * 10. * s
				tube(column - UP * 16., column, .91, "steel")
				bevel(column, Vector3(1.83, 4., .97), "blue")
				if i == 0 or i == 25:
					label(
						"02",
						column - EAST * .935,
						1.68,
						"d1eefe",
						Vector3(.0, -PI * .5, 0.),
						kit.BOLD,
						null,
						true
					)
	flush()


func reset():
	for port in ports:
		port.lock = port.index in RED_GATES
		refresh(port, 1)
	highlight(1)


func refresh(port, goal):
	var color = Color("ff2354") if port.lock else Color(COLORS[port.leg])
	port.orb.visible = port.lock and goal == port.index
	port.lamp.light_color = color
	port.mat.set_shader_parameter("tint", color)
	port.mat.set_shader_parameter("broken", 1. if port.lock else .0)
	port.active.visible = port.index == goal
	port.lamp.light_energy = 3.15 if port.active.visible else 1.05


func highlight(n):
	live_port = n
	for port in ports:
		refresh(port, n)


func tick(dt):
	elapsed += dt
	rotor.rotation.y = elapsed * .138
	for pair in drums:
		pair[0].rotation.y += dt * pair[1]
	for pair in rotors:
		pair[0].rotation.z += dt * pair[1]
	for p in ports:
		if p.lock:
			p.orb.rotation.z = elapsed * 1.54
			p.orb.position.y = 3.51 + sin(elapsed * 2.13 + p.index) * .44
	for i in ferries.size():
		var n = ferries[i]
		var radius = 107. + i * 7.
		var a = elapsed * (.178 if i % 2 == 0 else -.137) + i * 2.473
		n.position = skyline + Vector3(sin(a) * radius, 26. + i * 4. + 3. * sin(a * 4.), cos(a) * radius)
		n.rotation = Vector3(
			.136 * cos(a * 4.), a - PI * .5 if i % 2 == 0 else a + PI * .5, -.197 if i % 2 == 0 else .18
		)
