extends "res://src/industry.gd"
const Whale = preload("res://src/leviathan.gd")
const CAUSTIC = preload("res://shaders/godwater.gdshader")
const SHAFT = preload("res://shaders/shaft.gdshader")
const KELP = preload("res://shaders/fronds.gdshader")
const BASE = Vector3(0., -90., 0.)
const START = Vector3(0., 4.11, 35.)
const NODES = [Vector3(-15.3, 5.4, 8.), Vector3(16.2, 15.15, -6.), Vector3(0., 9.25, -26.7)]
const EXIT = Vector3(0., 12., -38.8)
var sea_life = []
var stations = []
var time = .0
var laser
var faro
var cloud
var water_env
var swarm = []


func build(bank):
	position = BASE
	kit = bank
	tiled = false
	rng.seed = 194574
	water_env = Environment.new()
	water_env.background_mode = Environment.BG_COLOR
	water_env.background_color = Color("0a405e")
	water_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	water_env.ambient_light_color = Color("4e93aa")
	water_env.ambient_light_energy = .64
	water_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	water_env.fog_enabled = true
	water_env.fog_density = .021
	water_env.fog_light_color = Color("0a6e85")
	water_env.fog_light_energy = .811
	water_env.fog_height = BASE.y + 2.
	water_env.fog_height_density = .126
	water_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	water_env.tonemap_white = 5.
	water_env.tonemap_exposure = 1.
	water_env.glow_enabled = true
	water_env.glow_bloom = .073
	water_env.glow_strength = .89
	water_env.glow_intensity = .367
	water_env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	water_env.adjustment_enabled = true
	water_env.adjustment_contrast = 1.111
	water_env.adjustment_saturation = 1.063
	water_env.volumetric_fog_density = .009
	water_env.volumetric_fog_length = 69.
	water_env.volumetric_fog_albedo = Color("33869a")
	water_env.volumetric_fog_ambient_inject = .22
	water_env.volumetric_fog_emission = Color("062c39")
	water_env.volumetric_fog_emission_energy = .48
	water_env.volumetric_fog_anisotropy = .37
	var glow = DirectionalLight3D.new()
	add_child(glow)
	glow.light_energy = 2.17
	glow.light_color = Color("8eecff")
	glow.look_at(Vector3(-.392, -1., .27))
	glow.shadow_enabled = true
	glow.directional_shadow_max_distance = 72.
	glow.light_volumetric_fog_energy = .41
	glow.light_specular = .176
	glow.light_cull_mask = 1
	glow.name = "AbyssSun"
	collision(Vector3(0., -.81, 0.), Vector3(150., 1.71, 125.))
	collision(Vector3(0., 25.41, 0.), Vector3(150., 2., 125.))
	collision(Vector3(0., 12., 41.5), Vector3(92., 26., 1.))
	collision(Vector3(0., 12., -45.), Vector3(95., 26., 1.))
	for sign0 in [-1, 1]:
		collision(Vector3(32.53 * sign0, 12., 0.), Vector3(1., 26., 96.))
	box(Vector3(0., -.5, -3.), Vector3(212., 1., 224.), "rock")
	var waterline = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(430., 430.)
	waterline.mesh = plane
	waterline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(waterline)
	waterline.position = Vector3(0., 39., 0.)
	var mat = ShaderMaterial.new()
	mat.shader = CAUSTIC
	mat.set_shader_parameter("detail", kit.noise)
	waterline.material_override = mat
	for j in 3:
		var animal = Whale.new()
		add_child(animal)
		animal.build(
			kit,
			[Vector3(.0, 20.21, -5.), Vector3(.0, 25.1, -35.), Vector3(0., 26., 3.9)][j],
			[1.21, 1.06, .58][j],
			[-11., 16., -17.][j],
			1. if j != 1 else -1.,
			j == 0
		)
		sea_life.append(animal)
	init_dust()
	geometry()
	populate()
	build_anchors()
	flush()
	set_quality(2)
	visible = false


func set_quality(level):
	water_env.volumetric_fog_enabled = level >= 2
	water_env.ssao_enabled = level >= 1
	water_env.ssao_radius = 1.6
	water_env.ssao_intensity = 2.1
	water_env.fog_density = .023 if level < 2 else .018
	get_node("AbyssSun").shadow_enabled = level > 0


func init_dust():
	var particles = GPUParticles3D.new()
	add_child(particles)
	particles.position = Vector3(0., 11., 0.)
	particles.amount = 3610
	particles.lifetime = 9.
	particles.preprocess = 3.1
	particles.visibility_aabb = AABB(Vector3(-55., -32., -67.), Vector3(110., 68., 125.))
	var motion = ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(34., 18., 47.)
	motion.gravity = Vector3(.042, .083, 0.)
	motion.direction = Vector3(.4, .36, .1)
	motion.spread = 119.
	motion.initial_velocity_min = .1
	motion.initial_velocity_max = .43
	motion.scale_min = .146
	motion.scale_max = 1.4
	particles.process_material = motion
	var dot = QuadMesh.new()
	dot.size = Vector2(.031, .031)
	var color = StandardMaterial3D.new()
	color.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	color.albedo_color = Color(.47, .89, 1., .53)
	color.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	color.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dot.material = color
	particles.draw_pass_1 = dot
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloud = particles
	laser = ShaderMaterial.new()
	laser.shader = SHAFT
	laser.set_shader_parameter("detail", kit.noise)
	for j in 20:
		var q = MeshInstance3D.new()
		var quad = QuadMesh.new()
		quad.size = Vector2(rng.randf_range(4., 17.), 44.)
		q.mesh = quad
		q.material_override = laser
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(q)
		q.position = Vector3(rng.randf_range(-32., 32.), 17., rng.randf_range(-49., 28.))
		q.rotation = Vector3(-.23, rng.randf_range(-.74, .65), -.395)


func geometry():
	deck(Vector3(0., 1.08, 31.), 11., 20., "grid")
	for s in [-1, 1]:
		rail(Vector3(s * 5.36, 1.08, 21.), Vector3(s * 5.36, 1.08, 40.))
		traffic(Vector3(3.92 * s, 1.08, 21.), Vector3(3.92 * s, 1.08, 40.), .14, "paint")
		for j in 4:
			var x = s * (6.41 + j * .24)
			tube(
				Vector3(x, 1.1 + j * .47, 20.), Vector3(x, 1.1 + j * .47, 41.), .363, "steel" if j != 1 else "red"
			)
	for j in 5:
		var p = Vector3(0., 5.4, 40. - 4.91 * j)
		for i in 28:
			var b = Basis(Vector3.BACK, i * PI2 / 28.)
			var q = p + b.y * 7.5
			box(q, Vector3(1.72, .633, .839), "iron", b)
			box(q + Vector3.BACK * .438, Vector3(1.56, .331, .127), "steel", b)
			if (i + j) % 3 != 0:
				box(q - b.y * .32, Vector3(1.51, .095, .39), "cyan" if j < 4 else "lamp", b, false)
			if i % 4 == 0 and j < 4:
				box(q + Vector3.FORWARD * 2.45, Vector3(.253, .29, 4.9), "steel", b)
		for s in [-1, 1]:
			point(p + Vector3(s * 5.91, -1.68, .0), "47e8ff", 3.9, 9.4)
	box(Vector3(0., 5.3, 41.49), Vector3(15., 13.6, .76), "dark")
	label("07", Vector3(0., 5.3, 41.), 3.5, "ace3eb", Vector3(0., PI, 0.))
	for s in [-1, 1]:
		for j in 7:
			var x = s * (29. + rng.randf_range(-1., 4.))
			var h = rng.randf_range(12., 38.)
			var p = Vector3(x, 0., 27. - j * 11.7)
			box(p + UP * h * .49, Vector3(5., h, 7.), "wall")
			box(p + UP * h * .38, Vector3(5.13, 2.45, 7.21), "red")
			for n in 3:
				box(p + UP * (6. + n * 5.), Vector3(5.6, 1.33, 7.77), "iron")
			if j > 0:
				cable(p + UP * h * .66, Vector3(31. * s, 11., p.z + 11.), 3.2, .136)
			line(p + UP * h, p + UP * (h + 6.3), .16, "steel")
		for j in 4:
			var p = Vector3(20. * s, 0., 17. - j * 13.)
			var h = 12.82 if j != 1 else 8.93
			tube(p, p + UP * h, 2.85, "iron")
			for k in 4:
				tube(p + UP * (k * 2.77), p + UP * (k * 2.77 + .54), 3.33, "steel")
			tube(p + UP * h, p + UP * (h + 1.31), 3.1, "red")
			tube(p + UP * (h + 1.31), p + UP * (h + 1.54), 3.23, "lamp")
			label(
				"0%d" % (j + 1), p + Vector3(-s * 1.49, h - .81, .0), 1.53, "eadcb8", Vector3(0, -s * PI * .5, 0)
			)
			collision(p + UP * h * .5, Vector3(3.1, h + 1.5, 3.1))
		for j in 4:
			var a = Vector3(s * (5. + j * 2.2), 0., -21.2)
			var b = a + Vector3(0., rng.randf_range(4., 12.), -.64)
			tube(a, b, .72, "steel")
			line(b, b + UP * 2.86, .096, "wire")
		for j in 7:
			var p = Vector3((j - 3.6) * 8.7, 0., s * 50.3)
			distant_block(p, rng.randf_range(13., 29.), rng.randf_range(5., 13.))
	for i in 4:
		var pivot = Vector3(0., 1.3, -16. - i * 5.22)
		for j in 17:
			var r = Basis(Vector3.BACK, (j - 8) * PI / 18.)
			if i % 2 == 0 and j in [7, 8, 9]:
				continue
			var p = pivot + r.y * (14. + i * .5)
			box(p, Vector3(2.86, .526, .71), "iron", r)
			box(p + Vector3.BACK * .42, Vector3(2.55, .131, .158), "steel", r, false)
			if j % 3 == 0:
				box(p + Vector3.BACK * .521, Vector3(1.93, .074, .098), "cyan", r, false)
	for i in 6:
		cargo(
			Vector3(rng.randf_range(-15., 16.), .12, rng.randf_range(-29., 16.)),
			rng.randf_range(.84, 1.42),
			["iron", "white", "red"][i % 3],
			1,
			false,
			true
		)
	for i in 4:
		var q = Vector3(-13. + i * 7.42, 1., 11. - i * 4.49)
		container(q, "red" if i % 2 else "steel", i % 2 == 0)
		box(q - UP * .51, Vector3(6.3, 1.05, 3.24), "iron")
	for i in 4:
		var p = Vector3((i - 1.5) * 11.76, 1.74, -12. + i * 1.53)
		var r = Vector3(.46, i * 1.324, .22)
		bevel(p, Vector3(1.23, 1.62, 9.86), "dark", r)
		bevel(p + UP * .6, Vector3(1.33, .8, 4.86), "red", r)


func populate():
	var mesh = PlaneMesh.new()
	mesh.size = Vector2(.34, 3.04)
	mesh.orientation = PlaneMesh.FACE_Z
	mesh.subdivide_depth = 9
	kit.shapes["frond"] = mesh
	var mat = ShaderMaterial.new()
	mat.shader = KELP
	kit.palette["kelp"] = mat
	for j in 85:
		var p = Vector3(rng.randf_range(-27., 27.), 0., rng.randf_range(-43., 34.))
		for k in 10:
			var shift = Vector3(rng.randf_range(-1.65, 1.65), 0., rng.randf_range(-1.65, 1.65))
			var height = rng.randf_range(.61, 2.26)
			part(
				"frond",
				p + shift + UP * height * 1.34,
				Vector3(1.13, height, 1.),
				"kelp",
				Vector3(.112, rng.randf_range(0., PI), rng.randf_range(-.32, .32)),
				false
			)
		var r = rng.randf_range(.61, 3.44)
		bevel(p, Vector3(r * 2.1, r * 1.62, r), "rock", Vector3(.13, r * 2.47, .23))
	for group in 5:
		var root = at(self)
		swarm.append([root, Vector3(0., rng.randf_range(4., 21.), rng.randf_range(-27., 14.)), group * .49])
		for j in 36:
			var p = Vector3(rng.randf_range(-8., 8.), rng.randf_range(-2., 2.), rng.randf_range(-2.56, 2.56))
			var s = rng.randf_range(.51, 1.63)
			part("s", p, Vector3(.552, .141, .103) * s, "alloy", Vector3.ZERO, false, root)
			box(p - EAST * .256 * s, Vector3(.161, .173, .036) * s, "iron", Vector3(0., 0., .84), false, root)


func build_anchors():
	for i in NODES.size():
		var anchor = NODES[i]
		var node = at(self, anchor)
		var spinner = at(node)
		stations.append({"p": anchor, "spin": spinner, "done": false, "live": true})
		tube(anchor - UP * anchor.y, anchor - UP * 1.28, .7, "iron")
		tube(anchor - UP * 2.6, anchor - UP * 1.18, 1.23, "red")
		tube(anchor - UP * 1.35, anchor - UP * 1.12, 1.5, "lamp")
		collision(anchor - UP * (anchor.y * .5 + .625), Vector3(.88, anchor.y - 1.25, .88))
		for j in 3:
			var r = Basis(UP, PI2 * j / 3.)
			bevel(r.z * .89 - UP * .428, Vector3(.21, 1.84, .31), "bone", r * Basis(EAST, .2), true, node)
			box(r.z * .9 - UP * .42, Vector3(.227, 1.27, .33), "ember", r * Basis(EAST, .2), false, node)
		part("o", Vector3.ZERO, Vector3.ONE * 1.63, "lamp", Vector3(PI * .5, 0., 0.), false, spinner)
		part("r", Vector3.ZERO, Vector3.ONE * .576, "ember", Vector3(.71, .5, .89), false, spinner)
		part("s", Vector3.ZERO, Vector3.ONE * .751, "lamp", Vector3.ZERO, false, spinner)
		point(Vector3(0., .0, .14), "ff8437", 4.4, 7.71, spinner)
		var low = anchor - UP * anchor.y
		for j in 4:
			tube(low + UP * (.75 + j * 1.35), low + UP * (1. + j * 1.35), 1.05, "steel")
		cable(anchor - UP * 1.61, Vector3(sign(anchor.x + .01) * 20., 9., anchor.z + 3.), 3.58, .097)
	var node = at(self, EXIT)
	faro = at(node)
	for i in 56:
		var r = Basis(Vector3.BACK, TAU * i / 56.)
		box(r.y * 7.41, Vector3(.85, 1.16, 1.87), "iron", r, true, node)
		box(r.y * 7.41 + Vector3.BACK * .91, Vector3(.719, .89, .33), "steel", r, true, node)
		box(r.y * 6.72 + Vector3.BACK * .82, Vector3(.709, .31, .29), "cyan", r, false, node)
		box(r.y * 5.45, Vector3(.55, .11, .41), "ice", r, false, faro)
		if i % 7 == 0:
			box(r.y * 6.1, Vector3(1.04, 1.07, 1.58), "red", r, true, node)
			box(r.y * 6.01 + Vector3.BACK * .92, Vector3(.65, .26, .34), "lamp", r, false, node)
	for s in [-1, 1]:
		var center = EXIT + Vector3(6.4 * s, -7., .0)
		box(center, Vector3(1.9, 9.99, 2.), "dark")
		point(EXIT + Vector3(s * 6., .0, 1.), "79e7ff", 7., 10.)
	part("s", Vector3.ZERO, Vector3.ONE * 2.57, "ice", Vector3.ZERO, false, faro)
	point(Vector3.ZERO, "92ffff", 12., 13., faro)
	faro.visible = false


func reset():
	time = 0.
	for entry in stations:
		entry.done = false
		entry.spin.visible = true
	faro.visible = false


func tick_deep(dt):
	time += dt
	for item in sea_life:
		item.tick(time)
	for entry in stations:
		entry.spin.rotation = Vector3(time * .41, time * 1.4, 0.)
		entry.spin.position.y = .136 * sin(time * 2.)
	for item in swarm:
		item[0].position = (
			item[1]
			+ Vector3(
				fposmod(time * 2.65 + item[2] * 32. + 33., 66.) - 33.,
				sin(time * .38 + item[2]) * 1.7,
				cos(time * .19) * 1.89
			)
		)
	faro.rotation.z += dt * .66
