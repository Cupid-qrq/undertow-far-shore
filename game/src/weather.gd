extends Node3D
const SUNSHAFT = preload("res://shaders/sunbeam.gdshader")
const MIST = preload("res://shaders/mist.gdshader")
var rng = RandomNumberGenerator.new()
var site
var beam
var beam_mat
var probe
var rain
var mists = []
var material
var steam
var kit
var level = 2
var last_inside = .0
var under = false
var player
var timer = .0


func init(root, pilot):
	site = root
	kit = site.kit
	player = pilot
	rng.seed = 28316
	make_probe()
	make_rays()
	make_haze()
	make_rain()
	setup(site.detail)


func setup(q):
	level = q
	probe.visible = q > 0
	probe.intensity = 1.04 if q == 2 else .77
	for cloud in mists:
		cloud.visible = q >= 1
	rain.amount_ratio = [.0, .55, 1.][q]


func make_probe():
	probe = ReflectionProbe.new()
	add_child(probe)
	probe.position = Vector3(0., 6.6, -59.)
	probe.size = Vector3(46., 20., 45.)
	probe.origin_offset = Vector3(5., -.3, 3.)
	probe.interior = true
	probe.box_projection = true
	probe.cull_mask = 1
	probe.max_distance = 52.
	probe.blend_distance = 1.89
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.ambient_color = Color("54819a")
	probe.ambient_color_energy = .53


func make_rays():
	beam = MeshInstance3D.new()
	var quad = QuadMesh.new()
	quad.size = Vector2(2., 2.)
	beam.mesh = quad
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.layers = 4
	beam_mat = ShaderMaterial.new()
	beam_mat.shader = SUNSHAFT
	beam_mat.set_shader_parameter("detail", kit.noise)
	beam_mat.render_priority = 14
	beam.material_override = beam_mat
	player.camera.add_child(beam)
	beam.extra_cull_margin = 500.
	beam.position = Vector3.FORWARD


func make_haze():
	material = ShaderMaterial.new()
	material.shader = MIST
	material.set_shader_parameter("detail", kit.noise)
	material.set_shader_parameter("shade", Color("839ba8"))
	steam = material.duplicate()
	steam.set_shader_parameter("opacity", .084)
	steam.set_shader_parameter("drift", .043)
	steam.set_shader_parameter("shade", Color("b5dce5"))
	var quad = QuadMesh.new()
	for side in [-1, 1]:
		for i in 14:
			var p = Vector3(side * rng.randf_range(29., 56.), rng.randf_range(-4.29, 2.14), 44. - i * 16.)
			mist(
				p,
				Vector2(rng.randf_range(32., 71.), rng.randf_range(8., 24.)),
				side * rng.randf_range(-1.6, -.57),
				material,
				quad
			)
		for i in 14:
			var p = Vector3(
				side * rng.randf_range(13., 108.), rng.randf_range(-1.4, 13.), rng.randf_range(-223., -154.)
			)
			mist(
				p,
				Vector2(rng.randf_range(32., 88.), rng.randf_range(17., 36.)),
				rng.randf_range(-.5, .47),
				material,
				quad
			)
		for i in 5:
			mist(Vector3(side * 9.1, .68, -46. - i * 6.), Vector2(8.1, 3.3), side * .52, steam, quad)
		for i in 6:
			mist(
				Vector3(side * rng.randf_range(6., 11.), -2.67, 22. + i * 4.),
				Vector2(12., 5.46),
				side * -1.37,
				steam,
				quad
			)
		for j in 9:
			mist(
				Vector3(side * rng.randf_range(18., 33.), -1.11, rng.randf_range(-18., 22.)),
				Vector2(14., 7.),
				side * -1.21,
				steam,
				quad
			)


func mist(p, dim, yaw, m, mesh):
	var cloud = MeshInstance3D.new()
	cloud.mesh = mesh
	cloud.scale = Vector3(dim.x, dim.y, 1.)
	cloud.material_override = m
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cloud)
	cloud.position = p
	cloud.rotation.y = yaw
	mists.append(cloud)


func make_rain():
	rain = GPUParticles3D.new()
	add_child(rain)
	rain.amount = 1527
	rain.lifetime = 1.27
	rain.preprocess = .85
	rain.local_coords = false
	rain.visibility_aabb = AABB(Vector3(-24., -24., -24.), Vector3(48., 48., 48.))
	var physics = ParticleProcessMaterial.new()
	physics.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	physics.emission_box_extents = Vector3(12., 1.66, 12.)
	physics.direction = Vector3(.31, -1., .05)
	physics.spread = 1.8
	physics.initial_velocity_min = 12.6
	physics.initial_velocity_max = 16.4
	physics.gravity = Vector3(1.6, -7.5, 0.)
	physics.scale_min = .5
	physics.scale_max = 1.43
	physics.particle_flag_align_y = true
	rain.process_material = physics
	var mesh = QuadMesh.new()
	mesh.size = Vector2(.008, .329)
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(.88, .947, 1., .197)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	mat.distance_fade_min_distance = .67
	mat.distance_fade_max_distance = 2.61
	mesh.material = mat
	rain.draw_pass_1 = mesh
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func tick(dt, deep):
	timer += dt
	var cam = player.camera
	var z = player.position.z
	var inside = smoothstep(19., 34., -z) * (1. - smoothstep(77., 86., -z))
	var moved_inside = deep or inside > .54
	var dir = site.SUN_DIR.normalized()
	var facing = dir.dot(-cam.global_basis.z)
	beam.visible = level >= 2 and not moved_inside and facing > .544
	if beam.visible:
		var size = cam.get_viewport().get_visible_rect().size
		var pixel = cam.unproject_position(cam.global_position + dir * 100.) / size
		var d = (pixel - Vector2(.5, .5)).abs()
		var visible_strength = 1. - smoothstep(.41, .52, max(d.x, d.y))
		beam_mat.set_shader_parameter("source", pixel)
		beam_mat.set_shader_parameter("energy", visible_strength * .145)
		if visible_strength < .01:
			beam.visible = false
	rain.visible = level >= 1 and not moved_inside
	rain.emitting = rain.visible
	rain.global_position = player.position + Vector3(-3., 10.1, 0.)
	if not deep and (abs(last_inside - inside) > .006 or under):
		last_inside = inside
		site.sun.light_specular = lerp(.249, .016, inside)
		site.env.ambient_light_energy = lerp(1.12, .57, inside)
		site.env.fog_light_color = Color("8eafbe").lerp(Color("3b7a99"), inside)
		site.env.fog_density = lerp(.00225 if level == 2 else .00328, .0061, inside)
		site.env.volumetric_fog_density = lerp(.0016, .0053, inside)
		site.env.adjustment_saturation = lerp(1.08, .926, inside)
	under = deep
