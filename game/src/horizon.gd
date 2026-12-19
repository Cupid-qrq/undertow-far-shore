extends "res://src/fabric.gd"

const SKY = preload("res://shaders/atmosphere.gdshader")
const SEA = preload("res://shaders/sea.gdshader")
const ANOMALY = preload("res://shaders/anomaly.gdshader")
const SKY_TEX = preload("res://art/squall.png")
const SUN_DIR = Vector3(.306, .299, -1.0)
const HEART = Vector3(-5., 65., -216.)
const AMBER = "ff8d4c"
const AZURE = "4edfff"
var env: Environment
var sun: DirectionalLight3D
var spin: Node3D
var anomaly: Node3D
var halo: ShaderMaterial
var airborne = []
var rotors = []
var rng = RandomNumberGenerator.new()
var elapsed = 0.
var fade = 0.
var sky_mat: ShaderMaterial
var detail = 2


func build_sky(quality):
	tiled = true
	rng.seed = 1831971
	var background = WorldEnvironment.new()
	add_child(background)
	env = Environment.new()
	background.environment = env
	env.background_mode = Environment.BG_SKY
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = SKY
	sky_mat.set_shader_parameter("squall", SKY_TEX)
	var sky = Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Color("9cbed3")
	env.ambient_light_sky_contribution = 0.47
	env.ambient_light_energy = 1.12
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .91
	env.tonemap_white = 6.
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.07
	env.adjustment_saturation = 1.08
	env.glow_enabled = true
	env.glow_intensity = 0.28
	env.glow_strength = 0.92
	env.glow_bloom = 0.045
	env.glow_hdr_threshold = 1.16
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true
	env.fog_density = 0.00225
	env.fog_sky_affect = 0.05
	env.fog_light_color = Color("8eafbe")
	env.fog_light_energy = 0.86
	env.fog_sun_scatter = 0.0
	env.fog_height = -1.8
	env.fog_height_density = 0.13
	env.volumetric_fog_density = 0.0016
	env.volumetric_fog_length = 86.
	env.volumetric_fog_detail_spread = 2.2
	env.volumetric_fog_sky_affect = 0.12
	env.volumetric_fog_albedo = Color("b7cdda")
	env.volumetric_fog_ambient_inject = 0.38
	env.volumetric_fog_anisotropy = 0.28
	env.volumetric_fog_temporal_reprojection_amount = 0.88
	env.ssao_radius = 1.3
	env.ssao_intensity = 2.36
	env.ssao_power = 1.56
	env.ssao_detail = 0.85
	env.ssao_light_affect = .35
	env.ssr_max_steps = 48
	env.ssr_depth_tolerance = 0.45
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.light_energy = 3.15
	sun.light_specular = .249
	sun.light_cull_mask = 1
	sun.light_color = Color("ffdbb3")
	sun.look_at(-SUN_DIR)
	sun.light_angular_distance = 0.74
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 122.
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.18
	sun.light_volumetric_fog_energy = .32
	set_quality(quality)


func set_quality(level):
	detail = level
	env.volumetric_fog_enabled = level >= 2
	env.ssao_enabled = level > 0
	env.ssr_enabled = level >= 2
	env.glow_enabled = true
	sun.directional_shadow_max_distance = [65., 88., 122.][level]
	sun.directional_shadow_mode = (
		DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if level > 0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	)
	sun.light_angular_distance = 0.65 if level >= 2 else 0.
	env.fog_density = 0.00225 if level >= 2 else 0.00328


func ocean(p, extent, divisions, amount, breadth = 1.):
	var plane = PlaneMesh.new()
	plane.size = extent
	plane.subdivide_depth = divisions
	plane.subdivide_width = divisions
	var sea = MeshInstance3D.new()
	sea.mesh = plane
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat = ShaderMaterial.new()
	mat.shader = SEA
	mat.set_shader_parameter("breakup", kit.noise)
	mat.set_shader_parameter("height", amount)
	mat.set_shader_parameter("breadth", breadth)
	sea.material_override = mat
	add_child(sea)
	sea.position = p
	return sea


func build_horizon():
	ocean(Vector3(0, -4.1, -48), Vector2(580, 580), 380, 1.18)
	ocean(Vector3(0, -6.5, -62), Vector2(1800, 1800), 80, 0.42)
	make_ring()
	for i in 29:
		var angle = 0.48 + i * 0.197
		var rad = rng.randf_range(155., 283.)
		if i > 25:
			angle = -0.45 - (i - 26) * 0.23
		var p = Vector3(sin(angle) * rad, -7., -54. - cos(angle) * rad)
		if abs(p.x) < 67 and p.z < 0:
			continue
		massif(p, rng.randf_range(28., 88.), rng.randf_range(32., 69.))
	for args in [
		[-70, -65, 47, 27],
		[-101, -104, 70, 38],
		[86, -93, 32, 25],
		[59, -23, 19, 15],
		[-50, 40, 21, 18],
		[56, 51, 22, 17],
		[-80, -182, 33, 28],
		[134, -153, 68, 50],
		[-114, 10, 50, 39],
		[92, 14, 43, 25]
	]:
		massif(Vector3(args[0], -6, args[1]), args[2], args[3])
	for s in [-1, 1]:
		for i in 5:
			var p = Vector3(s * rng.randf_range(49., 96.), -5., -62. - i * 28.)
			distant_block(p, rng.randf_range(9., 27.), rng.randf_range(14., 32.))
		for i in 4:
			var p = Vector3(s * (89. + i * 27.), -4., 70. + i * 12.)
			windmill(p, 42. - i * 2.)
		for i in 3:
			windmill(Vector3(s * (113. + i * 26.), -4., -4. - i * 37.), 45. - i * 3.)
	for i in 11:
		distant_block(
			Vector3(-77. + i * 14., -6., -194. + rng.randf_range(-9., 8.)),
			rng.randf_range(10., 33.),
			rng.randf_range(10., 17.)
		)
	for i in 15:
		var base = at(
			self, Vector3(rng.randf_range(-38., 33.), rng.randf_range(15., 33.), rng.randf_range(-161., -37.))
		)
		airborne.append([base, base.position, i])
		for s in [-1, 1]:
			strut(Vector3.ZERO, Vector3(.54 * s, .155, .08), .069, "wire", base, false)
			strut(Vector3(.54 * s, .155, .08), Vector3(1. * s, -.045, .16), .045, "wire", base, false)
	flush()


func make_ring():
	var frame = at(self, HEART)
	spin = at(frame)
	for i in 120:
		var theta = PI2 * i / 120.
		var basis = Basis(Vector3.BACK, theta)
		var n = basis.y
		box(n * 58., Vector3(3.12, 4.85, 6.), "iron" if i % 5 else "steel", basis, false, frame)
		box(n * 54.7 + Vector3.BACK * 0.2, Vector3(2.76, 1.95, 3.5), "steel", basis, false, frame)
		box(
			n * 54.35 + Vector3.BACK * 2.09,
			Vector3(2.71, .35, .32),
			"cyan" if i % 6 != 0 else "iron",
			basis,
			false,
			spin
		)
		box(n * 56.9 + Vector3.BACK * 3.2, Vector3(2.97, 1.43, .74), "wire", basis, false, frame)
		box(n * 58.6 + Vector3.BACK * 3.26, Vector3(2.87, 1.65, .93), "steel", basis, false, frame)
		box(n * 61., Vector3(3.24, .28, .28), "iron", basis, false, frame)
		box(n * 53., Vector3(2.8, .22, .28), "ice", basis, false, spin)
		if i % 10 == 0:
			box(n * 57., Vector3(4.2, 7.9, 8.2), "iron", basis, false, frame)
			box(n * 57.8 + Vector3.BACK * 4.2, Vector3(3.45, 4.1, 1.0), "red", basis, false, frame)
			box(n * 56. + Vector3.BACK * 4.92, Vector3(2.8, .36, .22), "lamp", basis, false, frame)
			strut(n * 62., n * 68., .36, "wire", frame, false)
			part("s", n * 68., Vector3.ONE * .64, "tail", Vector3.ZERO, false, frame)
		elif i % 3 == 0:
			box(n * 62., Vector3(1.6, 3.25, 3.7), "iron", basis, false, frame)
			box(n * 51.9, Vector3(1.2, 3.24, 1.65), "steel", basis, false, spin)
		if i % 2 == 0:
			box(n * 60. + Vector3.BACK * 3.2, Vector3(.35, 1.5, 1.16), "titanium", basis, false, frame)
	for side in [-1, 1]:
		var p = Vector3(side * 43., -38., 0.)
		box(p, Vector3(10., 55., 13.), "wall", Vector3.ZERO, true, frame)
		box(p + Vector3.BACK * 6., Vector3(3., 48., 5.), "red", Vector3.ZERO, false, frame)
		for y in 6:
			box(p + Vector3.UP * (y * 7 - 20), Vector3(10.8, 1.8, 15.), "iron", Vector3.ZERO, false, frame)
		cable(HEART + Vector3(side * 55., -19., 2.), Vector3(side * 35., 16., -130.), 9., .25)
		cable(HEART + Vector3(side * 55., -19., 2.), Vector3(side * 35., 18., -130.), 9., .12)
	anomaly = at(frame)
	part("s", Vector3.ZERO, Vector3.ONE * 17.9, "eclipse", Vector3.ZERO, false, anomaly)
	var corona = MeshInstance3D.new()
	var quad = QuadMesh.new()
	quad.size = Vector2(64., 64.)
	corona.mesh = quad
	halo = ShaderMaterial.new()
	halo.shader = ANOMALY
	halo.set_shader_parameter("noise_tex", kit.noise)
	corona.material_override = halo
	corona.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	anomaly.add_child(corona)
	corona.position = Vector3(0, 0, 4.7)
	for i in 92:
		var angle = rng.randf_range(0., PI2)
		var p = (
			Vector3(cos(angle), sin(angle), 0.) * rng.randf_range(17., 49.)
			+ Vector3.BACK * rng.randf_range(-10., 8.)
		)
		var sc = rng.randf_range(.19, 1.7)
		box(
			p,
			Vector3(.55, 1.5, .5) * sc,
			"iron" if i % 6 else "lamp",
			Vector3(angle, angle * 3., angle),
			false,
			spin
		)


func massif(p, h, w):
	var n = 44
	var layers = 24
	var phase = rng.randf_range(0., PI2)
	var arrays = []
	var points = PackedVector3Array()
	var tex = PackedVector2Array()
	var idx = PackedInt32Array()
	for j in layers + 1:
		var t = float(j) / layers
		for i in n:
			var a = i * PI2 / n
			var out = Vector3(sin(a), 0., cos(a))
			var ridge = sin(7. * a + phase) * .12 + sin(13. * a) * .071 + sin(4. * a + phase) * .105
			var r = w * (1. - pow(t, 0.48) * .46 - pow(t, 11.) * .54)
			r *= 1. + ridge + rng.randf_range(-.066, .066)
			var y = h * t * (.86 + .18 * sin(a * 3. + phase) + ridge * .57) + rng.randf_range(-.033, .033) * h
			if j == layers:
				y = h * .765
			points.push_back(out * r + Vector3(w * .32 * t, y, w * .061 * t))
			tex.push_back(Vector2(a, t))
			if j > 0:
				var k = j * n + i
				var m = j * n + (i + 1) % n
				idx.append_array([k - n, k, m, m, m - n, k - n])
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = tex
	arrays[Mesh.ARRAY_INDEX] = idx
	var tool = SurfaceTool.new()
	tool.create_from_arrays(arrays)
	tool.deindex()
	tool.set_smooth_group(-1)
	tool.generate_normals()
	tool.generate_tangents()
	var body = MeshInstance3D.new()
	body.mesh = tool.commit()
	body.material_override = kit.palette.rock
	add_child(body)
	body.position = p
	for i in 17:
		var a = rng.randf_range(0., PI2)
		var pad = Vector3(sin(a), 0, cos(a)) * w * rng.randf_range(.47, 1.22)
		var dim = Vector3(
			w * rng.randf_range(.11, .36), h * rng.randf_range(.21, .85), w * rng.randf_range(.13, .38)
		)
		bevel(p + pad, dim, "rock", Vector3(.16, a, -.245))


func windmill(p, h):
	var top = p + Vector3.UP * h
	tube(p, top, 1.14, "wall")
	tube(p, p + Vector3.UP * h * .3, 2.15, "red")
	var blades = at(self, top + Vector3.BACK * 1.4, Vector3(0, .31, 0.))
	rotors.append([blades, rng.randf_range(.22, .35)])
	bevel(top, Vector3(2., 2., 4.), "white")
	for i in 3:
		var basis = Basis(Vector3.BACK, i * PI2 / 3.)
		bevel(basis.y * h * .207, Vector3(1.09, h * .434, .45), "white", basis, false, blades)
		bevel(basis.y * h * .43, Vector3(.64, h * .047, .34), "red", basis, false, blades)


func distant_block(p, h, w):
	box(p + Vector3.UP * h * .5, Vector3(w, h, w * .91), "wall")
	box(p + Vector3.UP * h * .61, Vector3(w + .15, h * .122, w * .91 + .15), "red")
	box(p + Vector3.UP * h * .91, Vector3(w + .21, h * .065, w * .91 + .21), "glass")
	box(p + Vector3.UP * h, Vector3(w * 1.09, 1.1, w), "iron")
	for i in 5:
		var base = p + Vector3(rng.randf_range(-.37, .37) * w, h, rng.randf_range(-.32, .32) * w)
		var top = base + Vector3.UP * rng.randf_range(2., 11.)
		tube(base, top, rng.randf_range(.23, 1.8), "steel")
		line(top, top + Vector3.UP * 3., .12, "wire")
		if i % 2 == 0:
			part("s", top + Vector3.UP * 3., Vector3.ONE * .31, "tail", Vector3.ZERO, false)
	for i in 9:
		var x = (i - 4) * w * .11
		box(
			p + Vector3(x, h * .91, w * .456 + .18),
			Vector3(w * .065, .25, .1),
			"lamp" if i % 3 else "dim",
			Vector3.ZERO,
			false
		)
		box(p + Vector3(x, h * .363, w * .463), Vector3(.33, h * .72, .62), "dark")


func cable(a, b, sag, diameter = .057, id = "wire", root = null):
	var prev = a
	for i in range(1, 15):
		var t = i / 14.
		var now = a.lerp(b, t) + Vector3.DOWN * sag * (4. * t * (1. - t))
		line(prev, now, diameter, id, root)
		prev = now


func advance(dt):
	elapsed += dt
	spin.rotation.z = elapsed * 0.023 + fade * 1.65
	anomaly.scale = Vector3.ONE * max(.002, 1. + sin(elapsed * 1.5) * .04 - fade)
	halo.set_shader_parameter("force", 1.35 + sin(elapsed * 1.82) * .3 + fade * 3.)
	for v in rotors:
		v[0].rotation.z += v[1] * dt
	for v in airborne:
		var t = elapsed * (.115 + v[2] * .004) + v[2] * 3.2
		v[0].position = v[1] + Vector3(sin(t) * 36., sin(t * 3.) * 2., cos(t) * 24.)
		v[0].rotation = Vector3(0., t - PI * .5, .28 * sin(t * 4.))
