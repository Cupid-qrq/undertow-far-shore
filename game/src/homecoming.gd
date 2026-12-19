extends "res://src/horizon.gd"
# Real-time epilogue. Rebuild the place depicted in the last log,
# with the model boat and lantern at arm's length.
const LIGHTHOUSE = Vector3(32., 5.7, -88.)
const LAMP = Vector3(.44, .66, -.21)
const SUN = Vector3(.097, .065, -1.)
var cam: Camera3D
var boat: Node3D
var sweep: Node3D
var beam_material: ShaderMaterial
var firelight: OmniLight3D
var sea_material: ShaderMaterial
var beacon: Node3D
var wick: Node3D
var bright
var birds = []
var lit = false


func create(scene):
	visible = false
	kit = scene.kit
	rng.seed = 510
	detail = scene.detail
	cam = Camera3D.new()
	add_child(cam)
	cam.near = .05
	cam.far = 420.
	cam.attributes = CameraAttributesPractical.new()
	cam.attributes.dof_blur_far_enabled = detail > 0
	cam.attributes.dof_blur_far_distance = 1.53
	cam.attributes.dof_blur_far_transition = 6.
	cam.attributes.dof_blur_amount = .0
	env = scene.env.duplicate()
	cam.environment = env
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = preload("res://shaders/harbor.gdshader")
	sky_mat.set_shader_parameter("squall", SKY_TEX)
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.sky.radiance_size = Sky.RADIANCE_SIZE_256
	env.tonemap_exposure = .905
	env.fog_light_color = Color("878fa6")
	env.fog_density = .00544
	env.fog_height = .22
	env.fog_height_density = .28
	env.volumetric_fog_density = .0015
	env.ambient_light_sky_contribution = .78
	env.ambient_light_energy = .94
	env.ambient_light_color = Color("a3c0da")
	env.glow_intensity = .241
	env.glow_hdr_threshold = 1.36
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.light_color = Color("ffac6d")
	sun.light_energy = 1.26
	sun.light_specular = .021
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 44.
	sun.shadow_bias = .04
	sun.light_angular_distance = 1.14
	sun.look_at(-SUN)
	var pool = ocean(Vector3(0., .0, -18.), Vector2(65., 68.), 261, .0)
	sea_material = ShaderMaterial.new()
	sea_material.shader = preload("res://shaders/inlet.gdshader")
	sea_material.set_shader_parameter("breakup", kit.noise)
	pool.material_override = sea_material
	var bay = ocean(Vector3(0., -.09, -133.), Vector2(445., 196.), 135, .0)
	bay.material_override = sea_material
	coast()
	tower()
	wharf()
	pier()
	boat = launch_boat(1., false)
	var toy = launch_boat(.031, true)
	toy.position = Vector3(-.041, .672, -.28)
	toy.rotation.y = 1.04
	lantern()
	flush()
	direct(0.)


func coast():
	for i in 14:
		var side = 1. if i % 2 else -1.
		massif(
			Vector3(side * (49. + i * 11.), -4., rng.randf_range(-209., -118.) - 38.),
			rng.randf_range(15., 43.),
			rng.randf_range(25., 55.)
		)
	for i in 11:
		var p = Vector3(24. + i * 5., -2.9, -74. - sin(i * 3.) * 8.)
		massif(p, rng.randf_range(7.2, 15.), rng.randf_range(7., 14.))
	for i in 67:
		var p = Vector3(rng.randf_range(16., 63.), rng.randf_range(-1.4, .15), rng.randf_range(-73., -60.))
		var s = rng.randf_range(1.25, 4.)
		bevel(p, Vector3(s, s * .62, s * .92), "rock", Vector3(.1, i * .1, .23))
	for i in 6:
		var p = Vector3(-12. + i * 6.5, -.6, -61. - i * 3.6)
		bevel(p, Vector3(2.8, 1.1, 2.6), "rock", Vector3(-.116, i * .54, .24))
	for i in 8:
		var bird = at(self)
		birds.append(bird)
		for side in [-1, 1]:
			strut(Vector3.ZERO, Vector3(.49 * side, .148, .09), .095, "bone", bird, false)
			strut(
				Vector3(.49 * side, .148, .09), Vector3(.83 * side, -.061, .23), .064, "gunmetal", bird, false
			)
		part("s", Vector3.ZERO, Vector3(.142, .13, .46), "white", Vector3.ZERO, false, bird)
	var mist_mat = ShaderMaterial.new()
	mist_mat.shader = preload("res://shaders/mist.gdshader")
	mist_mat.set_shader_parameter("detail", kit.noise)
	mist_mat.set_shader_parameter("shade", Color("bea9a8"))
	mist_mat.set_shader_parameter("opacity", .34)
	for i in 14:
		var mist = MeshInstance3D.new()
		add_child(mist)
		mist.mesh = QuadMesh.new()
		mist.material_override = mist_mat
		mist.position = Vector3((i - 7) * 6., .6, rng.randf_range(-65., -24.))
		mist.scale = Vector3(28., rng.randf_range(2., 5.2), 1.)
		mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func tower():
	var base = at(self, LIGHTHOUSE)
	for i in 12:
		var y = i * 1.34
		tube(
			Vector3.UP * (y - 1.1),
			Vector3.UP * (y + .24),
			5. - i * .129,
			"red" if i in [4, 5, 6] else "white",
			base
		)
		if i % 2 == 0:
			box(Vector3(0., y, 2.5 - i * .065), Vector3(.57, .86, .09), "glass", Vector3.ZERO, false, base)
	tube(Vector3.UP * 14.74, Vector3.UP * 15.36, 5.47, "iron", base)
	tube(Vector3.UP * 15.36, Vector3.UP * 15.72, 4.52, "red", base)
	tube(Vector3.UP * 15.72, Vector3.UP * 17.9, 2.86, "lamp", base)
	for i in 12:
		var r = Basis(Vector3.UP, PI2 * i / 12.)
		line(r.z * 2.4 + Vector3.UP * 15.36, r.z * 2.4 + Vector3.UP * 16.34, .11, "wire", base)
		line(r.z * 1.5 + Vector3.UP * 15.36, r.z * 1.5 + Vector3.UP * 18., .19, "alloy", base)
	part("o", Vector3.UP * 16.36, Vector3(5.1, 1.22, 5.1), "alloy", Vector3.ZERO, false, base)
	tube(Vector3.UP * 17.91, Vector3.UP * 18.21, 3.97, "iron", base)
	part("s", Vector3.UP * 18., Vector3(3.73, 2.57, 3.73), "maroon", Vector3.ZERO, false, base)
	line(Vector3.UP * 19., Vector3.UP * 20.5, .145, "wire", base)
	part("s", Vector3.UP * 20.54, Vector3.ONE * .36, "tail", Vector3.ZERO, false, base)
	beacon = at(base, Vector3(0., 16.83, 1.74))
	glint(beacon, Vector3.ZERO, 12.4, "ffb452")
	sweep = at(base, Vector3.UP * 16.78)
	beam_material = ShaderMaterial.new()
	beam_material.shader = preload("res://shaders/lighthouse.gdshader")
	# Tapered beam with a lighthouse lens at its narrow end.
	var mesh = SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
		mesh.set_uv(q)
		mesh.add_vertex(Vector3(q.x * 39., (q.y - .5) * (2. + 9. * q.x), 0.))
	var shaft = MeshInstance3D.new()
	shaft.mesh = mesh.commit()
	sweep.add_child(shaft)
	shaft.material_override = beam_material
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func glint(root, pos, diameter, tint):
	var glow = MeshInstance3D.new()
	root.add_child(glow)
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://shaders/flare.gdshader")
	mat.set_shader_parameter("glow", Color(tint))
	glow.mesh = QuadMesh.new()
	glow.material_override = mat
	glow.position = pos
	glow.scale = Vector3.ONE * diameter
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return glow


func wharf():
	for i in 5:
		var p = Vector3(-17. - i * 2., 0., -22. - i * 8.)
		tube(p + Vector3.DOWN * 2., p + Vector3.UP * 13., 4.32, "wall")
		tube(p + Vector3.UP * 2., p + Vector3.UP * 2.5, 4.43, "red")
		tube(p + Vector3.UP * 11., p + Vector3.UP * 13., 4.56, "iron")
		tube(p + Vector3.UP * 10.6, p + Vector3.UP * 10.92, 4.55, "sun")
		var join = p + Vector3.RIGHT * 4.
		for n in [4.47, 7.3]:
			box(join + Vector3.UP * n, Vector3(9., .49, 10.), "cement")
			box(join + Vector3(4.5, n - .27, 0.), Vector3(.15, .19, 9.91), "iron")
			for k in 5:
				var side = join + Vector3(4.5, n + .16, k * 2. - 4.)
				line(side, side + Vector3.UP * 1.1, .078, "iron")
			line(join + Vector3(4.5, n + 1.23, -5.), join + Vector3(4.5, n + 1.23, 5.), .069, "sun")
			box(join + Vector3(4.55, n - .36, 0.), Vector3(.15, .11, 2.87), "cyan")
		tube(join + Vector3(2., -2., 0.), join + Vector3(2., 7.3, 0.), 1.41, "iron")
		var z = p.z
		var x = join.x + 1.5
		var h = 10. + i % 3 * 1.1
		box(Vector3(x, h, z), Vector3(5.8, 5.5 + 2. * (i % 3) * 1.1, 8.16), "wall")
		box(Vector3(x, h * 2. - 7.1, z), Vector3(6.23, .31, 8.6), "iron")
		for j in 6:
			box(
				Vector3(x + 2.92, h * 2. - 8.2, z - 3.12 + j * 1.2),
				Vector3(.09, .81, .97),
				"lamp" if i % 2 or j < 4 else "glass"
			)
			box(
				Vector3(x + .95 - j * .82, h * 2. - 8.2, z + 4.1),
				Vector3(.63, .81, .11),
				"glass" if j % 4 == 0 else "lamp"
			)
		for j in 3:
			var vent = Vector3(x + j, h * 2. - 7., z + j)
			line(vent, vent + Vector3.UP * (1.7 + j * .91), .36, "steel")
		if i % 2 == 1:
			var top = Vector3(x, h * 2. - 7., z)
			tube(top, top + Vector3.UP * 6.6, .31, "iron")
			cable(top + Vector3.RIGHT * 2.6, top + Vector3.UP * 6., .21, .043)
			line(top + Vector3.UP * 6.6, top + Vector3.UP * 8.3, .093, "wire")
			glint(self, top + Vector3.UP * 8.34, 2.22, "ff561d")
			part("s", top + Vector3.UP * 8.34, Vector3.ONE * .25, "tail")


func pier():
	var timber = kit.palette.deck.duplicate()
	timber.set_shader_parameter("tint", Color("b59170"))
	timber.set_shader_parameter("period", 1.67)
	timber.set_shader_parameter("wet", .97)
	kit.palette["timber"] = timber
	for i in 15:
		var z = -.74 + i * .167
		var h = .601 + .0014 * sin(i * 8.)
		bevel(Vector3(.39, h, z), Vector3(2.1, .111, .162), "timber")
		for k in [-.552, .75]:
			tube(Vector3(k, h + .051, z), Vector3(k, h + .059, z), .023, "alloy", null, false)
	bevel(Vector3(-.642, .665, .13), Vector3(.085, .09, 1.94), "steel")
	for k in [-.595, 1.3]:
		var base = Vector3(k, 0., -.738)
		tube(base + Vector3.DOWN * .82, base + Vector3.UP * .98, .239, "timber")
		tube(base + Vector3.UP * .966, base + Vector3.UP * .996, .247, "steel")
		for i in 6:
			part(
				"o",
				base + Vector3.UP * (.687 + i * .026),
				Vector3(.29, .406, .29),
				"brass",
				Vector3(.022 * i, .0, .027 * i)
			)
		cable(
			base + Vector3.RIGHT * .15 + Vector3.UP * .728,
			base + Vector3(-4.1, -.15, -1.68),
			.293,
			.032,
			"rubber"
		)


func lantern():
	var b = at(self, LAMP, Vector3(0., -.23, 0.))
	var rows = [
		[.0, .013, .201, "wire"],
		[.013, .052, .188, "alloy"],
		[.052, .059, .196, "brass"],
		[.059, .062, .181, "wire"],
		[.062, .074, .144, "brass"],
		[.074, .088, .117, "alloy"],
		[.088, .103, .078, "brass"],
		[.103, .119, .056, "maroon"],
		[.119, .124, .033, "wire"],
		[.254, .259, .168, "wire"],
		[.259, .278, .138, "alloy"],
		[.278, .297, .12, "wire"],
		[.297, .302, .134, "brass"],
		[.302, .327, .083, "gunmetal"],
		[.327, .334, .097, "wire"],
		[.348, .353, .092, "brass"]
	]
	for r in rows:
		tube(Vector3.UP * r[0], Vector3.UP * r[1], r[2], r[3], b)
	part("s", Vector3.UP * .047, Vector3(.187, .052, .187), "alloy", Vector3.ZERO, true, b)
	part("s", Vector3.UP * .257, Vector3(.165, .077, .165), "alloy", Vector3.ZERO, true, b)
	part("o", Vector3.UP * .364, Vector3(.039, .087, .039), "wire", Vector3(PI * .5, 0., .0), true, b)
	for j in 7:
		var a = Basis(Vector3.UP, float(j) * PI2 / 7.)
		line(a.z * .032 + Vector3.UP * .331, a.z * .032 + Vector3.UP * .352, .005, "alloy", b)
	for s in [-1, 1]:
		var path = [
			Vector3(.061 * s, .06, 0.),
			Vector3(.094 * s, .077, 0.),
			Vector3(.107 * s, .102, 0.),
			Vector3(.105 * s, .161, 0.),
			Vector3(.081 * s, .259, 0.),
			Vector3(.07 * s, .282, 0.),
			Vector3(.055 * s, .294, 0.)
		]
		for i in range(1, path.size()):
			tube(path[i - 1], path[i], .016, "brass", b)
			part("s", path[i], Vector3.ONE * .016, "brass", Vector3.ZERO, true, b)
		var handle = [
			path[5],
			Vector3(.102 * s, .27, .0),
			Vector3(.094 * s, .402, -.013),
			Vector3(.068 * s, .448, -.017),
			Vector3(.039 * s, .455, -.017),
			Vector3(0., .442, -.017)
		]
		for i in range(1, handle.size()):
			line(handle[i - 1], handle[i], .006, "alloy", b)
		for z in [-1, 1]:
			var prev = Vector3(.059 * s, .092, .026 * z)
			for i in range(1, 10):
				var q = i / 9.
				var p = (
					Vector3(cos(.557 + 2.01 * q) * s, .0, z * sin(.557 + 2.01 * q)) * .078
					+ Vector3.UP * (.092 + q * .165)
				)
				line(prev, p, .0032, "wire", b)
				prev = p
	# Thin glass chimney with grazing-angle reflections.
	var globe = MeshInstance3D.new()
	b.add_child(globe)
	globe.mesh = SphereMesh.new()
	globe.position = Vector3.UP * .169
	globe.scale = Vector3(.146, .209, .146)
	var glass = StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(.945, .672, .274, .16)
	glass.roughness = .145
	glass.metallic = .69
	glass.rim_enabled = true
	glass.rim = .43
	globe.material_override = glass
	globe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wick = at(b, Vector3.UP * .124)
	part("s", Vector3.UP * .032, Vector3(.031, .067, .031), "whitehot", Vector3.ZERO, false, wick)
	part("s", Vector3(.002, .064, 0.), Vector3(.019, .067, .019), "ember", Vector3.ZERO, false, wick)
	bright = glint(wick, Vector3(.0, .039, .018), .34, "ff9326")
	firelight = point(Vector3(0., .18, .0), "ff8b30", .55, 1.85, b)
	firelight.light_volumetric_fog_energy = .07
	firelight.omni_attenuation = 1.48


func launch_boat(size, miniature):
	var root = at(self)
	root.scale = Vector3.ONE * size
	var enamel = "maroon" if miniature else "safety"
	# Vary the hull beam across sections, then fit fenders and rails.
	var deck = [
		Vector3(1.13, .77, 3.52),
		Vector3(1.34, .8, 3.22),
		Vector3(1.36, .82, .0),
		Vector3(1.31, .85, -1.72),
		Vector3(1.1, .95, -2.65),
		Vector3(.66, 1.067, -3.41),
		Vector3(.036, 1.167, -4.03)
	]
	for side in [-1, 1]:
		var last = null
		for p in deck:
			var q = Vector3(p.x * side, p.y, p.z)
			var edge = q + Vector3.UP * .59
			line(q, edge, .046, "titanium", root)
			if last != null:
				var yaw = atan2(last.x - q.x, last.z - q.z)
				var length = q.distance_to(last)
				bevel(
					(q + last) * .5 - Vector3.UP * .449,
					Vector3(.135, 1.12, length + .06),
					enamel,
					Vector3(.0, yaw, -.127 * side),
					true,
					root
				)
				line(q + Vector3.UP * .49, last + Vector3.UP * .49, .045, "steel", root)
				tube(q - Vector3.UP * .23, last - Vector3.UP * .23, .165, "rubber", root)
				line(q + Vector3.UP * .1, last + Vector3.UP * .1, .086, "white", root)
			last = q
		for i in 4:
			part(
				"o",
				Vector3(side * 1.43, .394, 2.83 - 1.36 * i),
				Vector3(1.33, .64, .58),
				"rubber",
				Vector3(0., 0., PI * .5),
				false,
				root
			)
	bevel(Vector3(0., .245, .713), Vector3(2.51, .846, 5.54), enamel, Vector3.ZERO, true, root)
	bevel(Vector3(0., .48, -2.13), Vector3(1.67, .639, 1.43), enamel, Vector3.ZERO, true, root)
	bevel(Vector3(0., .52, 3.449), Vector3(2.27, .729, .285), enamel, Vector3.ZERO, true, root)
	bevel(
		Vector3(0., 1.27, -.39),
		Vector3(2.055, 1.313, 2.871),
		"bone" if miniature else "orange",
		Vector3.ZERO,
		true,
		root
	)
	bevel(Vector3(0., 2.286, -.4), Vector3(1.86, .923, 2.36), "glass", Vector3.ZERO, true, root)
	bevel(Vector3(0., 2.831, -.4), Vector3(2.23, .178, 2.791), "white", Vector3.ZERO, true, root)
	for s in [-1, 1]:
		for i in 4:
			bevel(
				Vector3(s * .935, 2.286, .78 - i * .781),
				Vector3(.093, .991, .078),
				"orange" if not miniature else "white",
				Vector3.ZERO,
				false,
				root
			)
		bevel(Vector3(s * .665, 1.54, 1.06), Vector3(.43, .53, .081), "glass", Vector3.ZERO, false, root)
		line(Vector3(s * 1.15, .87, 3.43), Vector3(s * 1.15, 1.831, 3.43), .067, "titanium", root)
		part(
			"s",
			Vector3(s * .967, 2.939, .469),
			Vector3.ONE * .143,
			"tail" if s < 0 else "lime",
			Vector3.ZERO,
			false,
			root
		)
	line(Vector3(1.15, 1.831, 3.43), Vector3(-1.15, 1.831, 3.43), .074, "titanium", root)
	box(Vector3(0., 1.24, 1.056), Vector3(.66, 1.37, .08), "white", Vector3.ZERO, true, root)
	bevel(Vector3(0., 2.296, .805), Vector3(.081, .86, .09), "orange", Vector3.ZERO, true, root)
	tube(Vector3(0., 2.87, .06), Vector3(0., 4.17, .06), .073, "steel", root)
	line(Vector3(-.63, 3.79, .06), Vector3(.63, 3.79, .06), .049, "white", root)
	tube(Vector3(0., 3.26, .06), Vector3(0., 3.44, .06), .576, "white", root)
	part("s", Vector3(0., 4.19, .06), Vector3.ONE * .115, "lamp", Vector3.ZERO, false, root)
	part(
		"o",
		Vector3(-.72, 1.57, 1.175),
		Vector3(.51, 1.78, .51),
		"ember",
		Vector3(PI * .5, 0., 0.),
		false,
		root
	)
	if not miniature:
		glint(root, Vector3(.0, 4.22, .086), 1.22, "ffaf60")
		for s in [-1, 1]:
			glint(root, Vector3(.957 * s, 2.904, .95), .875, "ffc481")
		label("E G R E T    /    07", Vector3(0., .694, 3.609), .19, "f6e6c3", Vector3.ZERO, kit.BOLD, root)
	return root


func direct(t):
	var s = clamp(t / 9.1, 0., 1.)
	var ease = s * s * (3. - 2. * s)
	var drift = 1. - pow(1. - s, 2.46)
	var settle = smoothstep(.27, .95, s)
	cam.position = Vector3(-.78, 1.76, 2.48).lerp(Vector3(.025, 1.014, .907), drift)
	cam.position.x += .17 * sin(ease * PI)
	cam.fov = lerp(46., 38.5, ease)
	cam.rotation = Vector3(.015 - .121 * settle, -.038 - .132 * ease, .003 * sin(s * PI2))
	cam.attributes.dof_blur_amount = smoothstep(.48, .804, s) * .082
	boat.position = Vector3(-3.72 - .15 * t, .032 * sin(t * 1.88), -7.82 - 1.84 * t)
	boat.rotation = Vector3(.026 * sin(t * 2.47), .096 + .028 * sin(t), .058 * sin(t * 1.42))
	sea_material.set_shader_parameter("stern", Vector2(boat.position.x + .324, boat.position.z + 3.3))
	sea_material.set_shader_parameter("heading", Vector2(-.092, -.996))
	for i in birds.size():
		var b = birds[i]
		b.position = Vector3(
			-17. + i * 3.92 + 2.61 * t,
			8.31 + sin(i * 4.71) * 3.7 + sin(i + t * 1.28) * .671,
			-30. - sin(i * 7.71) * 8. - i * 2. + t * 1.12
		)
		b.rotation = Vector3(
			.12 * cos(i + 2.7 * t), -.94 + .27 * sin(i + t * .59), .36 * sin(i * .61 + t * .88)
		)
	var sweep_angle = 1.72 - t * .747
	sweep.rotation.y = sweep_angle
	var facing = pow(
		max(
			0.,
			Vector3.RIGHT.rotated(Vector3.UP, sweep_angle).dot(
				(cam.position - beacon.global_position).normalized()
			)
		),
		19.
	)
	beacon.scale = Vector3.ONE * (.75 + facing * 1.78)
	beam_material.set_shader_parameter("power", .73 + facing)
	var light = smoothstep(4.415, 4.754, t)
	lit = light > .9
	var pulse = .909 + sin(t * 23.) * .043 + sin(t * 31.) * .037 + sin(8. * t) * .095
	firelight.light_energy = light * pulse * .394
	wick.scale = Vector3(1., pulse, 1.) * max(.001, light)
	wick.visible = light > 0.
	wick.rotation.z = .115 * sin(t * 7.3)
	bright.scale = Vector3.ONE * (.364 + light * .089) * pulse
