extends Node3D
const SKIN = preload("res://shaders/leviathan.gdshader")
var kit
var body
var mat
var surface
var base
var t0 = .0
var speed = 1.
var direction = 1.
var memory = false


func build(bank, p, s, offset, way = 1., echo = false):
	kit = bank
	base = p
	position = p
	direction = way
	t0 = offset
	memory = echo
	speed = 1. / pow(s, .33)
	rotation.y = 0. if way > 0. else PI
	scale = Vector3.ONE * s
	mat = ShaderMaterial.new()
	mat.shader = SKIN
	mat.set_shader_parameter("detail", kit.noise)
	mat.set_shader_parameter("phase", offset)
	mat.set_shader_parameter("speed", speed)
	if memory:
		mat.set_shader_parameter("dorsal", Color("438392"))
	body = MeshInstance3D.new()
	add_child(body)
	surface = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var radius = [
		[0., .016],
		[.018, 1.17],
		[.068, 1.89],
		[.182, 2.47],
		[.278, 2.68],
		[.37, 2.51],
		[.48, 2.13],
		[.59, 1.74],
		[.697, 1.24],
		[.8, .91],
		[.873, .612],
		[.946, .389],
		[1., .023]
	]
	var hull = []
	for i in 72:
		var u = i / 71.
		var k = 1
		while k < radius.size() - 1 and u > radius[k][0]:
			k += 1
		var weight = inverse_lerp(radius[k - 1][0], radius[k][0], u)
		var r = lerp(radius[k - 1][1], radius[k][1], weight)
		var x = 12.6 - 25.6 * u
		var cy = .23 * sin(u * TAU - .59) + .52 * smoothstep(.77, 1., u)
		var ry = r * (.643 + .349 * smoothstep(.04, .245, u) + .15 * smoothstep(.61, .91, u))
		var rz = r * (1.07 - .43 * smoothstep(.595, .949, u))
		hull.append([Vector3(x, cy, 0.), Vector3.UP * ry, Vector3.BACK * rz])
	sweep(hull, 44, false)
	for side in [-1, 1]:
		var fin = []
		for i in 26:
			var u = i / 25.
			var broad = (.85 + sin(u * PI) * .45) * (1. - u * u * .94)
			var p0 = Vector3(5.2 - 8.7 * u, -.59 - 1.86 * sin(u * 2.4), side * (1.76 + 5.24 * u))
			fin.append([p0, Vector3(1.37, 0., .27 * side) * broad, Vector3.UP * broad * .336])
		sweep(fin, 16, side > 0.)
		var tail = []
		for j in 30:
			var u = j / 29.
			var w = (1.24 + .62 * sin(u * PI)) * (1. - u * u * .96)
			tail.append(
				[
					Vector3(-12.47 - .44 * u - 1.61 * u * u, .358 + .39 * u + .63 * u * u, 5.76 * u * side),
					Vector3.RIGHT * w,
					Vector3.UP * w * .214
				]
			)
		sweep(tail, 18, side > 0.)
		var eye = MeshInstance3D.new()
		eye.mesh = kit.shapes.s
		eye.material_override = kit.palette.obsidian
		add_child(eye)
		eye.position = Vector3(7.81, .056, 2.59 * side)
		eye.scale = Vector3(.36, .285, .169)
	var spine = []
	for i in 13:
		var u = i / 12.
		spine.append(
			[
				Vector3(-3.81 - u * 2.4, 1.36 + u * 1.41, 0.),
				Vector3.RIGHT * (.98 - u * .97),
				Vector3.BACK * (.22 - u * .21)
			]
		)
	sweep(spine, 14, false)
	surface.index()
	surface.generate_normals()
	body.mesh = surface.commit()
	body.material_override = mat
	body.extra_cull_margin = 4.


func sweep(stations, n, flip):
	var prev = []
	for ring in stations:
		var current = []
		for j in n:
			var a = j * TAU / n
			current.append(ring[0] + ring[1] * cos(a) + ring[2] * sin(a))
		if not prev.is_empty():
			for j in n:
				var next = (j + 1) % n
				var quad = [prev[j], current[j], current[next], prev[next]]
				var order = [0, 1, 2, 2, 3, 0] if flip else [2, 1, 0, 0, 3, 2]
				for k in order:
					surface.add_vertex(quad[k])
		prev = current


func tick(t):
	var a = t * speed + t0
	position = (
		base + Vector3(direction * (fposmod(a * 1.74 + 54., 108.) - 54.), sin(a * .39) * 1.55, cos(a * .21) * 2.42)
	)
	rotation.z = .079 * sin(a * .312) * direction
	rotation.x = .132 * sin(a * .218)
