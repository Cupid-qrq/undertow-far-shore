extends Node3D

# Parts are batched in spatial cells per material, mesh and shadow flag.
# Moving assemblies use their own local coordinate systems.
var kit
var batches = {}
var static_body: StaticBody3D
var tiled = false
var view_layer = false
var letterpress
var print_shop = ""
var count = 0
const PI2 = PI * 2.


func at(root, p = Vector3.ZERO, r = Vector3.ZERO):
	var n = Node3D.new()
	root.add_child(n)
	n.position = p
	n.rotation = r
	return n


func part(kind, p, dim, id, rot = Vector3.ZERO, shadow = true, root = null):
	if root == null:
		root = self
	var frame = rot if rot is Basis else Basis.from_euler(rot)
	var xf = Transform3D(frame * Basis.from_scale(dim), p)
	var cell = Vector3i.ZERO
	if tiled and root == self:
		cell = Vector3i(floor(p.x / 42.), 0, floor(p.z / 42.))
	var key = [root, kind, id, shadow, cell]
	if not batches.has(key):
		batches[key] = []
	batches[key].append(xf)
	count += 1


func box(p, d, id, rot = Vector3.ZERO, shadow = true, root = null):
	part("b", p, d, id, rot, shadow, root)


func bevel(p, d, id, rot = Vector3.ZERO, shadow = true, root = null):
	part("r", p, d, id, rot, shadow, root)


func tube(a, b, d, id, root = null, shadow = true, kind = "c"):
	var up = b - a
	var len = up.length()
	if len < 0.0001:
		return
	up = up / len
	var x = (Vector3.BACK if abs(up.z) < 0.92 else Vector3.RIGHT).cross(up).normalized()
	part(kind, (a + b) * 0.5, Vector3(d, len, d), id, Basis(x, up, x.cross(up)), shadow, root)


func line(a, b, d, id, root = null):
	tube(a, b, d, id, root, false, "t")


func strut(a, b, d, id, root = null, shadow = true):
	var up = (b - a).normalized()
	var x = (Vector3.BACK if abs(up.z) < 0.92 else Vector3.RIGHT).cross(up).normalized()
	box((a + b) * 0.5, Vector3(d, a.distance_to(b), d), id, Basis(x, up, x.cross(up)), shadow, root)


func flush():
	for key in batches:
		var group = batches[key]
		var m = MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = kit.shapes[key[1]]
		m.instance_count = group.size()
		var idx = 0
		for t in group:
			m.set_instance_transform(idx, t)
			idx += 1
		var node = MultiMeshInstance3D.new()
		node.multimesh = m
		node.material_override = kit.palette[key[2]]
		if not key[3] or view_layer:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if view_layer:
			node.layers = 2
		key[0].add_child(node)
	batches.clear()


func collision(p, dim, rot = Vector3.ZERO, body = null, layer = 1):
	if not body:
		if not static_body:
			static_body = StaticBody3D.new()
			static_body.collision_layer = layer
			add_child(static_body)
		body = static_body
	var collider = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = dim
	collider.shape = shape
	body.add_child(collider)
	collider.position = p
	collider.rotation = rot
	return collider


func solid(p, dim, id, rot = Vector3.ZERO):
	box(p, dim, id, rot)
	return collision(p, dim, rot)


func label(value, p, height, color = "f3eee0", r = Vector3.ZERO, font = null, root = null, light = false):
	if root == null:
		root = self
	var l = Label3D.new()
	root.add_child(l)
	l.font = kit.BOLD if font == null else font
	l.font_size = 128
	l.pixel_size = height / 90.
	l.outline_size = 0
	l.text = value
	l.position = p
	l.rotation = r
	l.modulate = Color(color)
	l.shaded = not light
	l.double_sided = false
	l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if view_layer:
		l.layers = 2
	elif l.text != "" and not view_layer:
		if not letterpress:
			letterpress = preload("res://shore/world/letterpress.gd").new()
			print_shop = get_script().resource_path.get_file().get_basename()
		letterpress.typeset(l,print_shop,height)
	return l


func point(p, hue, power, dist, root = null):
	if root == null:
		root = self
	var lamp = OmniLight3D.new()
	root.add_child(lamp)
	lamp.position = p
	lamp.light_color = Color(hue)
	lamp.light_energy = power
	lamp.omni_range = dist
	lamp.omni_attenuation = 1.4
	lamp.light_volumetric_fog_energy = 0.55
	return lamp
