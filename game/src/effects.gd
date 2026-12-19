extends Node3D
# Each visible effect is a transform in a reusable per-material pool.
const SHIMMER = preload("res://shaders/flare.gdshader")
const UP = Vector3.UP
var kit
var particles = []
var batches = {}
var used = {}
var light_pool = []
var pointer = 0
var level = 2
var flash_factor = 1.
const TONES = {
	"laser": "ff2e13",
	"tail": "ff2616",
	"rose": "ff1358",
	"ember": "ff671e",
	"violet": "ad69ff",
	"cyan": "40efff",
	"lime": "24ffb6",
	"lamp": "ffbe49",
	"ice": "cfffff",
	"whitehot": "ffe3a0"
}


func setup(bank):
	kit = bank
	kit.shapes["q"] = QuadMesh.new()
	for tint in TONES:
		var mat = ShaderMaterial.new()
		mat.shader = SHIMMER
		mat.set_shader_parameter("glow", Color(TONES[tint]))
		kit.palette["glint_" + tint] = mat
	for i in 7:
		var lamp = OmniLight3D.new()
		add_child(lamp)
		lamp.visible = false
		lamp.light_volumetric_fog_energy = .17
		lamp.light_cull_mask = 1
		light_pool.append(lamp)


func stamp(kind, tint, origin, sz, b = Basis.IDENTITY):
	var key = kind + "/" + tint
	if not batches.has(key):
		var n = MultiMeshInstance3D.new()
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		var m = MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = kit.shapes[kind]
		m.instance_count = 420 if kind == "t" else 128
		m.visible_instance_count = 0
		n.multimesh = m
		n.material_override = kit.palette[tint]
		batches[key] = m
		used[key] = 0
	var m = batches[key]
	var idx = used[key]
	if idx >= m.instance_count:
		return
	m.set_instance_transform(idx, Transform3D(b * Basis.from_scale(sz), origin))
	used[key] = idx + 1


func oriented(up):
	var v = up.normalized()
	if v.length_squared() < .1:
		return Basis.IDENTITY
	var x = (Vector3.BACK if abs(v.z) < .96 else UP).cross(v).normalized()
	return Basis(x, v, x.cross(v))


func segment(a, b, width, tint):
	var d = b - a
	if d.length_squared() < .000001:
		return
	stamp("t", tint, (a + b) * .5, Vector3(width, d.length(), width), oriented(d))


func glint(p, radius, tint):
	var camera = get_viewport().get_camera_3d()
	var extent = radius
	if camera:
		var span = maxf(.017, p.distance_to(camera.global_position)) * tan(deg_to_rad(camera.fov) * .5)
		extent = minf(radius, span * .485)
	extent *= lerpf(.36, 1., flash_factor)
	stamp("q", "glint_" + tint, p, Vector3(extent, extent, 1.))


func shine(p, tint, power = 3., reach = 5.):
	var lamp = light_pool[pointer % light_pool.size()]
	pointer += 1
	lamp.visible = true
	lamp.position = p
	lamp.light_color = Color(TONES[tint])
	lamp.omni_range = reach
	lamp.light_energy = power * flash_factor


func ray(start, end, width, tint, life = .093):
	particles.append([0, life, life, start, end, width, tint])


func arc(start, end, tint = "cyan", width = .049):
	var n = int(clamp(start.distance_to(end) * 1.23, 5, 32))
	var p = start
	for i in range(1, n + 1):
		var q = start.lerp(end, float(i) / n)
		if i != n:
			q += Vector3(randf_range(-.197, .197), randf_range(-.197, .197), randf_range(-.197, .197)) * minf(1., float(i) * .333)
		ray(p, q, width, tint, .155)
		p = q


func ring(p, r, tint, life = .43, n = UP):
	particles.append([1, life, life, p, oriented(n), r, tint])


func spark(p, dir, n, tint, scale = 1.):
	var amount = n if level > 0 else int(n * .64)
	for j in amount:
		var life = randf_range(.129, .48)
		var v = (
			(Vector3(randf_range(-1., 1.), randf_range(-1., 1.), randf_range(-1., 1.)) + .67 * dir)
			* randf_range(2., 9.)
			* scale
		)
		particles.append([2, life, life, p, v, randf_range(.013, .048) * scale, tint if j % 5 else "whitehot"])


func burst(p, r, tint, violent = false, fragments = false):
	particles.append([3, .235, .235, p, Vector3.ZERO, r, tint])
	ring(p, r * 1.68, tint)
	shine(p, tint, 3.75 * r, 5. + r)
	if violent:
		spark(p, UP * .27, 33, tint, 1.45)
		for j in 14:
			var v = (
				Vector3(randf_range(-1., 1.), randf_range(-.4, 1.5), randf_range(-1., 1.)) * randf_range(2., 8.)
			)
			particles.append(
				[4, 1.41, 1.41, p, v, randf_range(.066, .229) * (minf(1., r) * .32 if fragments else r), ["alloy", "maroon", "bone"][j % 3]]
			)
	else:
		spark(p, UP, 7, tint, .86)


func clear():
	particles.clear()
	for l in light_pool:
		l.visible = false
	for m in batches.values():
		m.visible_instance_count = 0
	for k in used:
		used[k] = 0


func flush(dt):
	for lamp in light_pool:
		if lamp.visible:
			lamp.light_energy *= exp(-17. * dt)
			if lamp.light_energy < .055:
				lamp.visible = false
	for j in range(particles.size() - 1, -1, -1):
		var f = particles[j]
		f[1] -= dt
		if f[1] <= 0.:
			particles[j] = particles.back()
			particles.pop_back()
			continue
		var life = f[1] / f[2]
		var p = f[3]
		var v = f[4]
		var size = f[5]
		var color = f[6]
		match f[0]:
			0:
				segment(p, v, size * life, color)
			1:
				var r = size * (1. - life * life) * 2.
				stamp("o", color, p, Vector3(r, life * r * .47, r), v)
			2:
				segment(p, p + v * .031, size * life, color)
				f[3] += v * dt
				f[4].y -= dt * 11.
			3:
				var r = life * size
				glint(p, r * 2.91 * flash_factor, color)
				stamp("s", "whitehot", p, Vector3.ONE * r * .339 * flash_factor)
			4:
				stamp(
					"r", color, p, Vector3(1., .71, 1.91) * size * min(1., life * 2.4), Basis.from_euler(v * life)
				)
				f[3] += v * dt
				f[4].y -= dt * 17.
	for k in batches:
		batches[k].visible_instance_count = used[k]
		used[k] = 0
