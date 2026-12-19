extends "res://src/fabric.gd"

# A second, isolated 3D camera renders the sea on the other side.
# Camera motion is transferred in metres, including in photo mode.
const Whale = preload("res://src/leviathan.gd")
const THRESHOLD = Vector3(.0, 3.719, -87.72)
var time = .0
var pocket: SubViewport
var cam: Camera3D
var surface: MeshInstance3D
var water: ShaderMaterial
var cast = []
var schools = []
var flotsam = []
var spray: GPUParticles3D
var active = false


func setup(bank):
	kit = bank
	visible = false
	position = THRESHOLD
	var rng = RandomNumberGenerator.new()
	rng.seed = 75901
	pocket = SubViewport.new()
	pocket.own_world_3d = true
	pocket.render_target_update_mode = SubViewport.UPDATE_DISABLED
	pocket.gui_disable_input = true
	pocket.size = Vector2i(960, 540)
	add_child(pocket)
	var ocean = Node3D.new()
	pocket.add_child(ocean)
	cam = Camera3D.new()
	ocean.add_child(cam)
	cam.far = 316.
	cam.near = .052
	cam.current = true
	var env = Environment.new()
	cam.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("0b4863")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("337897")
	env.ambient_light_energy = .68
	env.fog_enabled = true
	env.fog_density = .017
	env.fog_light_color = Color("0f7491")
	env.fog_light_energy = .67
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .97
	var sun = DirectionalLight3D.new()
	ocean.add_child(sun)
	sun.light_color = Color("76d3ef")
	sun.light_energy = 2.34
	sun.look_at(Vector3(.276, -1., .41))
	var background = MeshInstance3D.new()
	ocean.add_child(background)
	background.mesh = SphereMesh.new()
	background.scale = Vector3.ONE * 285.
	var backdrop = ShaderMaterial.new()
	backdrop.shader = preload("res://shaders/riptide.gdshader")
	backdrop.set_shader_parameter("detail", kit.noise)
	background.material_override = backdrop
	for item in [
		[Vector3(3., 2.19, -12.), .84, -4.11, 1.],
		[Vector3(2., 8.97, -37.), 1.26, 5., -1.],
		[Vector3(-3., 16.6, -22.), .59, 2., -1.]
	]:
		var whale = Whale.new()
		ocean.add_child(whale)
		whale.build(kit, item[0], item[1], item[2], item[3])
		cast.append(whale)
	for j in 6:
		var g = at(ocean)
		var p = Vector3(rng.randf_range(-22., 8.), rng.randf_range(-5., 17.), rng.randf_range(-31., -8.))
		schools.append([g, p])
		for i in 22:
			var offset = Vector3(
				rng.randf_range(-8., 8.), rng.randf_range(-1.88, 1.88), rng.randf_range(-2., 3.)
			)
			var size = rng.randf_range(.51, 1.51)
			part("s", offset, Vector3(.481, .111, .137) * size, "iron", Vector3(.0, .0, .17), false, g)
			box(
				offset + Vector3(-.263, -.05, .0) * size,
				Vector3(.142, .148, .043) * size,
				"gunmetal",
				Vector3(0., .0, .61),
				false,
				g
			)
	for i in 80:
		var p = Vector3(rng.randf_range(-31., 31.), rng.randf_range(-7., 21.), rng.randf_range(-24., -5.))
		part("s", p, Vector3.ONE * rng.randf_range(.017, .067), "dim", Vector3.ZERO, false, ocean)
	surface = MeshInstance3D.new()
	var face = PlaneMesh.new()
	face.orientation = PlaneMesh.FACE_Z
	face.size = Vector2(117., 76.)
	face.subdivide_width = 186
	face.subdivide_depth = 155
	surface.mesh = face
	water = ShaderMaterial.new()
	water.shader = preload("res://shaders/inversion.gdshader")
	water.set_shader_parameter("interior", pocket.get_texture())
	water.set_shader_parameter("noise_tex", kit.noise)
	surface.material_override = water
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.position = Vector3.UP * 22.
	add_child(surface)
	for side in [-1, 1]:
		var key = point(Vector3(side * 3.61, 3.05, 2.49), "2adfff", 4.93, 10.41)
		key.light_specular = .108
		point(Vector3(side * 9., 5.2, .67), "149de5", 9.43, 15.34)
	for i in 118:
		var x = rng.randf_range(-25., 25.)
		if abs(x) < 5.42:
			x = 5.5 * sign(x)
		var base = Vector3(x, .0, rng.randf_range(.41, 3.7))
		var n = at(self, base)
		var factor = rng.randf_range(.035, .374)
		if i % 10 == 0:
			factor *= 2.23
		var tint = ["iron", "red", "white", "alloy", "cyan", "sun"][i % 6]
		bevel(Vector3.ZERO, Vector3(1.2, .68, .93) * factor, tint, Vector3.ZERO, false, n)
		flotsam.append([n, base, rng.randf_range(.0, 33.), rng.randf_range(1.3, 4.06)])
	flush()
	make_spray()


func make_spray():
	spray = GPUParticles3D.new()
	add_child(spray)
	spray.emitting = false
	spray.position = Vector3(.0, -1.47, 1.)
	spray.amount = 2086
	spray.lifetime = 2.96
	spray.preprocess = .66
	spray.visibility_aabb = AABB(Vector3(-26., -5., -12.), Vector3(52., 42., 26.))
	var process = ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(15., 1.25, 1.22)
	process.direction = Vector3.UP
	process.spread = 9.
	process.initial_velocity_min = 3.7
	process.initial_velocity_max = 9.1
	process.gravity = Vector3(.12, 3.17, .0)
	process.particle_flag_align_y = true
	process.scale_min = .27
	process.scale_max = 1.64
	spray.process_material = process
	var m = QuadMesh.new()
	m.size = Vector2(.024, .149)
	var mat = StandardMaterial3D.new()
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(.54, .956, 1., .55)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material = mat
	spray.draw_pass_1 = m
	spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func reveal(camera, quality):
	time = .0
	active = true
	visible = true
	spray.emitting = true
	pocket.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	tick(.0, camera, quality)


func conceal():
	if not active:
		return
	spray.emitting = false
	pocket.render_target_update_mode = SubViewport.UPDATE_DISABLED
	active = false
	visible = false


func tick(dt, camera, quality):
	if not active:
		return
	time += dt
	var screen = camera.get_viewport().get_visible_rect().size
	var dim = [480., 690., 907.][quality]
	var size = Vector2i(int(dim * screen.x / screen.y), int(dim))
	if pocket.size != size:
		pocket.size = size
	cam.global_transform = Transform3D(camera.global_basis, camera.global_position - THRESHOLD)
	cam.fov = camera.fov
	water.set_shader_parameter("tide", lerp(-9., 68., smoothstep(.0, 2.31, time)))
	for i in cast.size():
		var creature = cast[i]
		creature.tick(time * .94)
		if i == 0:
			var arc = time * .184 - .725
			creature.position.x = 13.6 * sin(arc)
			creature.position.y = 3.17 + sin(time * .49) * 1.38
			creature.position.z = -13. - (1. - cos(arc)) * 7.
			creature.rotation.y = atan2(7. * sin(arc), 13.6 * cos(arc))
	for item in schools:
		item[0].position = (
			item[1] + Vector3(fposmod(time * 2.2 + item[1].x + 19., 49.) - 21., sin(time + item[1].x), .0)
		)
	for item in flotsam:
		var p = item[1]
		var t = time * item[3] + item[2]
		item[0].position = p + Vector3(sin(t) * .461, fposmod(t, 36.) - 7., .44 * cos(t))
		item[0].rotation = Vector3(t * .73, t * .2, t)
