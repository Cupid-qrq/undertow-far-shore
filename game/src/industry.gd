extends "res://src/horizon.gd"
const CLOTH = preload("res://shaders/banner.gdshader")
const NORTH = Vector3.FORWARD
const UP = Vector3.UP
const EAST = Vector3.RIGHT
const FLOOR_TEXT = Vector3(-PI / 2., 0, 0)
var gates = []
var panels = []
var logs = []
var spin_machines = []


func deck(p, width, length, hue = "deck", depth = 1.2):
	var dim = Vector3(width, depth, length)
	var c = p - UP * (depth * .5)
	solid(c, dim, hue)
	box(c - UP * (depth * .5), Vector3(width + .17, .33, length + .11), "iron")
	for s in [-1, 1]:
		box(c + EAST * s * (width * .5), Vector3(.12, depth * .29, length), "red")
		box(c + EAST * s * (width * .5) + UP * (depth * .27), Vector3(.13, .058, length), "stripe")
		box(c + NORTH * s * (length * .5), Vector3(width, depth * .28, .08), "iron")


func rail(a, b, color = "sun", block = true):
	var length = a.distance_to(b)
	var pieces = int(ceil(length / 2.65))
	var dir = (b - a).normalized()
	var w = Vector3(abs(dir.z), 0., abs(dir.x))
	var axis = Vector3(abs(dir.x), 0., abs(dir.z))
	if block:
		collision((a + b) * .5 + UP * .53, axis * length + w * .135 + UP * 1.06)
	for i in pieces + 1:
		var foot = a.lerp(b, float(i) / pieces)
		box(foot + UP * .57, Vector3(.093, 1.14, .093), "steel")
		box(foot + UP * .114, Vector3(.16, .228, .16), "iron")
		if not i % 4:
			box(foot + UP * 1.12, Vector3(.137, .086, .137), "lamp", Vector3.ZERO, false)
	tube(a + UP * 1.11, b + UP * 1.11, .092, color, null, true, "t")
	tube(a + UP * .61, b + UP * .61, .055, "steel", null, true, "t")
	box((a + b) * .5 + UP * .074, axis * length + w * .11 + UP * .148, "iron")


func arrow(p, yaw = 0., size = 1., hue = "paint"):
	var basis = Basis(Vector3.UP, yaw)
	for side in [-1, 1]:
		var shift = Vector3(.28 * side, 0., 0.)
		box(
			p + basis * shift * size,
			Vector3(.705, .008, .178) * size,
			hue,
			basis * Basis(Vector3.UP, -side * .61),
			false
		)


func traffic(a, b, width = .115, hue = "stripe", dashes = 0):
	var v = b - a
	var step = max(1, dashes)
	var shape = Vector3(width, .008, v.length() / (step * (1.75 if dashes else 1.)))
	var r = Vector3(0., atan2(v.x, v.z), 0.)
	for i in step:
		box(a.lerp(b, (i + .5) / step) + UP * .008, shape, hue, r, false)


func ramp(x, z1, z2, y1, y2, w, deck_id = "grid"):
	var a = Vector3(x, y1, z1)
	var b = Vector3(x, y2, z2)
	var len = a.distance_to(b)
	var angle = atan((y2 - y1) / (z1 - z2))
	var rot = Vector3(angle, 0, 0)
	var basis = Basis.from_euler(rot)
	var middle = (a + b) * .5
	solid(middle - basis.y * .166, Vector3(w, .332, len + .025), deck_id, rot)
	for i in [-1, 1]:
		box(middle + EAST * i * (w * .5 - .1) + basis.y * .013, Vector3(.18, .019, len), "paint", rot, false)
		box(middle + EAST * i * (w * .5 - .44) + basis.y * .014, Vector3(.07, .018, len), "stripe", rot, false)
		box(middle + EAST * i * (w * .5) - basis.y * .26, Vector3(.18, .42, len), "steel", rot)
	var num = int(len / .56)
	for i in num:
		box(a.lerp(b, (i + .5) / num) + basis.y * .009, Vector3(w - .67, .02, .042), "steel", rot, false)


func cargo(p, size = 1., id = "red", stack = 1, turned = false, wall_collision = true):
	var dim = Vector3(1.97, 1.77, 1.85) * size
	if turned:
		dim = Vector3(dim.z, dim.y, dim.x)
	if wall_collision:
		collision(p + UP * dim.y * stack * .5, dim * Vector3(1, stack, 1))
	for k in stack:
		var c = p + UP * dim.y * (.5 + k)
		bevel(c, dim * Vector3(.975, .959, .96), id)
		for side in [-1, 1]:
			box(c + UP * dim.y * .444 * side, dim * Vector3(1., .103, 1.), "iron")
			box(c + UP * dim.y * .379 * side, dim * Vector3(.99, .024, .993), "steel", Vector3.ZERO, false)
			box(c + EAST * dim.x * .493 * side, dim * Vector3(.041, .68, .38), "dark")
			box(c + EAST * dim.x * .518 * side, dim * Vector3(.017, .115, .28), "white", Vector3.ZERO, false)
			box(
				c + Vector3(dim.x * .26, dim.y * .24, dim.z * .498 * side),
				dim * Vector3(.184, .106, .02),
				"stripe",
				Vector3.ZERO,
				false
			)
			for end in [-1, 1]:
				var offset = Vector3(dim.x * .41 * end, 0, dim.z * .46 * side)
				bevel(c + offset, dim * Vector3(.09, .92, .105), "steel")
				box(c + offset + UP * dim.y * .28, dim * Vector3(.104, .064, .123), "sun", Vector3.ZERO, false)
				box(c + Vector3(.48 * end, 0, .29 * side) * dim, dim * Vector3(.07, .83, .073), "iron")
			box(c + Vector3(.0, -.03, .492 * side) * dim, dim * Vector3(.49, .41, .04), "iron")
			box(c + Vector3(.0, -.03, .513 * side) * dim, dim * Vector3(.425, .35, .02), id, Vector3.ZERO, false)
			box(
				c + Vector3(.0, .045, .528 * side) * dim,
				dim * Vector3(.22, .061, .02),
				"wire",
				Vector3.ZERO,
				false
			)
			box(
				c + Vector3(-.142, -.12, .528 * side) * dim,
				dim * Vector3(.095, .038, .012),
				"dim",
				Vector3.ZERO,
				false
			)
		for j in 3:
			box(
				c + Vector3(0., .49, (j - 1) * .23) * dim,
				dim * Vector3(.682, .019, .081),
				"iron",
				Vector3.ZERO,
				false
			)


func container(p, colour = "red", flip = false):
	var basis = Basis(UP, PI * .5 if flip else 0.)
	var size = Vector3(6.4, 2.75, 2.82)
	var c = p + UP * size.y * .5
	collision(c, Vector3(2.82, 2.75, 6.4) if flip else size)
	box(c, size * Vector3(.978, .979, .94), colour, basis)
	for sign_x in [-1, 1]:
		for sign_z in [-1, 1]:
			var u = c + basis * Vector3(3.118 * sign_x, 0., 1.325 * sign_z)
			box(u, Vector3(.17, 2.76, .17), "iron", basis)
			for sign_y in [-1, 1]:
				bevel(u + UP * sign_y * 1.24, Vector3(.22, .21, .22), "sun", basis)
		for sign_y in [-1, 1]:
			box(c + basis * Vector3(0., sign_y * 1.29, sign_x * 1.344), Vector3(6.3, .17, .12), "steel", basis)
		for i in 18:
			box(c + basis * Vector3((i - 8.5) * .33, 0., 1.335 * sign_x), Vector3(.182, 2.33, .081), colour, basis)
		for n in [-1, 1]:
			box(c + basis * Vector3(3.15 * sign_x, 0., .644 * n), Vector3(.074, 2.38, 1.22), "dark", basis)
			box(c + basis * Vector3(3.19 * sign_x, 0., .644 * n), Vector3(.05, 2.26, 1.11), colour, basis)
			box(c + basis * Vector3(3.23 * sign_x, 0., .44 * n), Vector3(.056, 2.36, .063), "titanium", basis)
		box(c + basis * Vector3(-2.18, .71, sign_x * 1.382), Vector3(1.28, .48, .027), "stripe", basis, false)
		box(c + basis * Vector3(-2.18, .4, sign_x * 1.39), Vector3(1.28, .05, .027), "paint", basis, false)
		label(
			"UT / 047",
			c + basis * Vector3(-2.18, .71, sign_x * 1.408),
			.228,
			"1c3139",
			Vector3(0, (PI * .5 if flip else 0.) + (0 if sign_x > 0 else PI), 0)
		)
		for j in 5:
			box(
				c + basis * Vector3(1.34 + j * .24, -.74, sign_x * 1.39),
				Vector3(.11, .43, .035),
				"white",
				basis * Basis(Vector3.BACK, -.44),
				false
			)


func strip(p, length, hue = "lamp", yaw = 0., root = null):
	var basis = Basis(UP, yaw)
	bevel(p, Vector3(length + .27, .28, .24), "iron", basis, true, root)
	box(p + basis.z * .127, Vector3(length, .118, .044), hue, basis, false, root)
	for side in [-1, 1]:
		box(
			p + basis.x * (length * .395) * side + basis.z * .156,
			Vector3(.04, .15, .045),
			"steel",
			basis,
			false,
			root
		)


func streetlight(p, side):
	var top = p + UP * 5.6
	box(p + UP * .41, Vector3(.38, .82, .38), "iron")
	tube(p, top, .155, "steel")
	tube(p + UP * .83, p + UP * 1.41, .164, "sun")
	var tip = top + Vector3(side * .93, .29, 0.)
	tube(top, tip, .148, "steel")
	bevel(tip, Vector3(.92, .19, .53), "iron")
	box(tip - UP * .108, Vector3(.83, .05, .455), "lamp", Vector3.ZERO, false)
	point(tip - UP * .28, "ffd697", 2.4, 7.4)


func banner(p, w = 1.7, h = 5., yaw = 0., color = "f34215"):
	var mesh = PlaneMesh.new()
	mesh.orientation = PlaneMesh.FACE_Z
	mesh.size = Vector2(w, h)
	mesh.subdivide_width = 7
	mesh.subdivide_depth = 21
	var flag = MeshInstance3D.new()
	add_child(flag)
	flag.mesh = mesh
	var mat = ShaderMaterial.new()
	mat.shader = CLOTH
	mat.set_shader_parameter("fabric", Color(color))
	flag.material_override = mat
	flag.position = p - UP * h * .5
	flag.rotation.y = yaw
	var dx = Basis(UP, yaw).x * w * .58
	tube(p - dx, p + dx, .09, "wire")


func terminal(p, id, yaw = 0., code = "01"):
	var base = at(self, p, Vector3(0, yaw, 0))
	var b = Basis(UP, yaw)
	collision(p + UP * .68, Vector3(1.16, 1.36, .83), Vector3(0, yaw, 0))
	bevel(UP * .11, Vector3(1.44, .22, 1.05), "iron", Vector3.ZERO, true, base)
	bevel(UP * .67, Vector3(.92, 1.13, .73), "white", Vector3.ZERO, true, base)
	bevel(UP * .78 + Vector3.BACK * .35, Vector3(.77, .75, .15), "red", Vector3.ZERO, true, base)
	label(code, Vector3(0, .72, .433), .249, "fff2de", Vector3.ZERO, kit.MONO, base)
	for s in [-1, 1]:
		box(Vector3(.47 * s, .78, 0.), Vector3(.14, 1.15, .63), "iron", Vector3.ZERO, true, base)
		box(Vector3(.47 * s, .68, .324), Vector3(.081, .39, .034), "ember", Vector3.ZERO, false, base)
	var tilt = Vector3(-.475, 0., 0.)
	bevel(UP * 1.37, Vector3(1.28, .77, .38), "alloy", tilt, true, base)
	bevel(UP * 1.37 + Basis.from_euler(tilt).z * .183, Vector3(1.12, .63, .071), "obsidian", tilt, true, base)
	var face = at(base, UP * 1.37 + Basis.from_euler(tilt).z * .225, tilt)
	for i in 8:
		var h = .056 + .285 * abs(sin(i * .62))
		box(Vector3(-.39 + .053 * i, -.18 + .5 * h, 0.), Vector3(.035, h, .027), "cyan", Vector3.ZERO, false, face)
	label("LINK", Vector3(.26, .062, .026), .153, "7afcfa", Vector3.ZERO, kit.BOLD, face, true)
	box(Vector3(.25, -.12, .0), Vector3(.34, .042, .021), "cyan", Vector3.ZERO, false, face)
	var mark = at(base, UP * 2.1)
	part("o", Vector3.ZERO, Vector3(.48, .68, .48), "cyan", Vector3(PI * .5, 0., 0.), false, mark)
	part("s", Vector3.ZERO, Vector3.ONE * .124, "ice", Vector3.ZERO, false, mark)
	var glow = point(p + UP * 1.73 + b.z * .46, "5bf9ff", 1.4, 2.87)
	panels.append({"p": p, "node": mark, "id": id, "lamp": glow})


func recorder(p, index):
	var body = at(self, p)
	bevel(Vector3(0, .125, 0), Vector3(.71, .25, .48), "sun", Vector3.ZERO, true, body)
	for x in [-.24, .24]:
		box(Vector3(x, .125, 0.), Vector3(.083, .28, .51), "iron", Vector3.ZERO, true, body)
	box(Vector3(0, .19, .241), Vector3(.32, .08, .023), "violet", Vector3.ZERO, false, body)
	part("o", Vector3(0, .38, 0), Vector3(.3, .3, .3), "violet", Vector3.ZERO, false, body)
	point(UP * .48, "c380ff", 1.75, 2.6, body)
	logs.append({"p": p, "node": body, "id": index})


func gate(z, y, id, title):
	var root = StaticBody3D.new()
	add_child(root)
	root.position = Vector3(0, y, z)
	collision(UP * 3., Vector3(8.25, 6., .7), Vector3.ZERO, root)
	box(UP * 3., Vector3(8.24, 6., .7), "iron", Vector3.ZERO, true, root)
	for j in 7:
		box(Vector3(0., .42 + j * .83, .36), Vector3(8.09, .725, .085), "steel", Vector3.ZERO, true, root)
	for side in [-1, 1]:
		box(Vector3(side * 3.57, 3., .398), Vector3(.62, 5.96, .29), "red", Vector3.ZERO, true, root)
		box(Vector3(side * 2.995, 3., .398), Vector3(.108, 5.96, .29), "white", Vector3.ZERO, true, root)
		box(Vector3(side * 3.54, 3., .55), Vector3(.16, 4.2, .027), "tail", Vector3.ZERO, false, root)
		box(Vector3(side * 1.76, 3.01, .48), Vector3(.2, 5.95, .18), "iron", Vector3.ZERO, true, root)
		box(Vector3(side * 3.67, .46, .512), Vector3(.86, .21, .24), "iron", Vector3.ZERO, true, root)
	box(Vector3(0., 3.04, .452), Vector3(3.64, 1.48, .28), "dark", Vector3.ZERO, true, root)
	label("LOCKED", Vector3(0, 3.13, .606), .532, "ff865b", Vector3.ZERO, kit.BOLD, root, true)
	box(Vector3(0., 2.6, .64), Vector3(2.76, .035, .05), "tail", Vector3.ZERO, false, root)
	for i in 22:
		box(
			Vector3(-3.66 + i * .35, .33, .57), Vector3(.171, .52, .074), "sun", Vector3(0., 0., -.45), false, root
		)
	var p = Vector3(0, y, z)
	for side in [-1, 1]:
		var u = p + Vector3(side * 4.61, 3.3, 0.)
		solid(u, Vector3(1.1, 6.6, 2.38), "dark")
		box(u + Vector3.BACK * 1.185, Vector3(.91, 6.59, .14), "white")
		box(u + Vector3.BACK * 1.31, Vector3(.4, 5.81, .16), "iron")
		box(u + Vector3.BACK * 1.42, Vector3(.108, 4.62, .09), "cyan", Vector3.ZERO, false)
	solid(p + UP * 6.75, Vector3(10.4, 1.74, 2.38), "iron")
	label(title, p + Vector3(0., 6.71, 1.215), .72, "f8f4de", Vector3.ZERO, kit.BOLD, null, true)
	strip(p + Vector3(0, 5.91, 1.23), 4.45)
	point(p + Vector3(0., 5.56, 1.94), "ffe4c1", 3.5, 7.)
	gates.append({"z": z, "y": y, "node": root, "id": id, "open": false, "progress": 0.})


func open_gate(index, instant = false):
	var g = gates[index]
	g.open = true
	if instant:
		g.progress = 1.
		g.node.position.y = g.y + 6.21


func tick(dt):
	advance(dt)
	for p in panels:
		p.node.rotation.y = elapsed * 1.84
		p.node.position.y = 2.12 + sin(elapsed * 2.4) * .09
	for g in gates:
		if g.open and g.progress < 1.:
			g.progress = min(1., g.progress + dt * .525)
			g.node.position.y = g.y + 6.21 * smoothstep(0., 1., g.progress)
	for m in spin_machines:
		m[0].rotation.y += m[1] * dt
