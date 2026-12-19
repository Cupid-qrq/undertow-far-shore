extends RefCounted

const SURFACE = preload("res://shaders/surface.gdshader")
const BOLD = preload("res://fonts/BarlowCondensed-ExtraBold.ttf")
const MEDIUM = preload("res://fonts/BarlowCondensed-SemiBold.ttf")
const CJK = preload("res://fonts/NotoSansSC.ttf")
const MONO = preload("res://fonts/SpaceMono-Bold.ttf")
var palette = {}
var shapes = {}
var noise
var atlases = {}
var cjk: FontVariation


func _init():
	cjk = FontVariation.new()
	cjk.base_font = CJK
	cjk.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"): 630}
	shapes["b"] = BoxMesh.new()
	shapes["r"] = chamfer(0.102)
	shapes["e"] = chamfer(0.25)
	var cyl = CylinderMesh.new()
	cyl.radial_segments = 20
	cyl.rings = 1
	cyl.height = 1
	shapes["c"] = cyl
	var tube = CylinderMesh.new()
	tube.radial_segments = 8
	tube.rings = 0
	tube.height = 1
	shapes["t"] = tube
	var sphere = SphereMesh.new()
	sphere.radial_segments = 24
	sphere.rings = 12
	shapes["s"] = sphere
	var tor = TorusMesh.new()
	tor.inner_radius = 0.44
	tor.outer_radius = 0.5
	tor.rings = 48
	tor.ring_segments = 8
	shapes["o"] = tor
	make_noise()
	for atlas in ["wall", "rock", "deck", "cement", "wear", "grid"]:
		atlases[atlas] = []
		for ext in ["diff", "nor_gl", "rough"]:
			atlases[atlas].append(load("res://art/%s_%s.jpg" % [atlas, ext]))
	# Measured surfaces and chipped industrial enamel.
	surface("wall", "wall", "d6e0e2", 6.0, 0.93, 0.66, 0.02, 0.0, 0.75, 0., 1.42, 0.82)
	surface("cement", "cement", "c0cacc", 3.8, 0.86, 0.58, 0.07, 0.26, 0.71, 0., 2.4, 0.7)
	surface("dark", "wall", "485663", 5.0, 0.66, 0.42, 0.16, 0.29, 0.85, 0., 1.87, 0.9)
	surface("deck", "deck", "9faeb3", 5.3, 0.84, 0.423, 0.08, 1., 0.78, 0., 6.2, 0.68)
	surface("slab", "cement", "a1acb6", 4.1, 0.89, 0.382, 0.11, 0.84, 0.75, 0., 2.7, 0.72)
	var stone = ShaderMaterial.new()
	stone.shader = preload("res://shaders/rock.gdshader")
	stone.set_shader_parameter("base", atlases.rock[0])
	stone.set_shader_parameter("normal_tex", atlases.rock[1])
	stone.set_shader_parameter("weathering", noise)
	palette.rock = stone
	surface("grid", "grid", "91a0ad", 2.8, 0.58, 0.355, 0.54, 0.49, 0.54, 0.1, 4.0, 0.93)
	surface("red", "wear", "f04a20", 2.7, 0.249, 0.43, 0.32, 0.5, 0.61, 0.75, 3.75, 0.46)
	surface("sun", "wear", "ffab35", 1.5, 0.18, 0.43, 0.29, 0.32, 0.43, 0.74, 3., 0.36)
	surface("white", "cement", "e5e5db", 2., 0.27, 0.33, 0.28, 0.37, 0.47, 0.89, 2.7, 0.35)
	surface("steel", "cement", "61717d", 2.4, 0.29, 0.37, 0.65, 0.54, 0.59, 0.7, 3., 0.35)
	surface("iron", "cement", "253542", 2.8, 0.43, 0.45, 0.54, 0.46, 0.64, 0.77, 3.1, 0.48)
	surface("blue", "wear", "18758a", 1.8, 0.24, 0.51, 0.34, 0.32, 0.6, 0.65, 3., 0.38)
	surface("paint", "cement", "ffcb60", 1.1, 0.67, 0.5, 0.18, 0.73, 0.5, 1., 3.2, 0.56)
	surface("stripe", "cement", "e8e8dc", 1.1, 0.61, 0.43, 0.14, 0.73, 0.48, 1., 3.15, 0.5)
	for skin in [["ivory", "bcc6c5"], ["safety", "f33411"], ["carbon", "41505a"]]:
		surface(skin[0], "cement", skin[1], 1., 0.29, 0.436, 0.49, 0., 0.3, 0.34, 2.45, 0.21)
		palette[skin[0]].set_shader_parameter("local_mapping", true)
	solid("wire", "141c22", 0.34, 0.56)
	solid("glass", "1b3b49", 0.12, 0.63)
	solid("brass", "d79551", 0.31, 0.73)
	solid("titanium", "8b9ba0", 0.25, 0.79)
	solid("rubber", "161c22", 0.71, 0.06)
	solid("alloy", "344854", 0.32, 0.67)
	solid("gunmetal", "182832", 0.29, 0.64)
	solid("bone", "e6e6d9", 0.285, 0.39)
	solid("orange", "ff5120", 0.36, 0.37)
	solid("maroon", "9f2410", 0.38, 0.47)
	solid("obsidian", "090f18", 0.13, 0.59)
	solid("cyan", "5af6ff", 0.27, 0.21, 3.8)
	solid("ice", "c0ffff", 0.36, 0.18, 6.5)
	solid("ember", "ff661c", 0.31, 0.18, 4.0)
	solid("tail", "ff3216", 0.27, 0.18, 5.)
	solid("rose", "ff1746", 0.21, 0.2, 5.5)
	solid("laser", "ff3309", 0.17, 0.18, 8.)
	solid("lamp", "ffdb98", 0.32, 0.11, 6.0)
	solid("violet", "b477ff", 0.28, 0.26, 3.95)
	solid("lime", "4cffbb", 0.28, 0.15, 3.0)
	solid("eclipse", "070a11", 0.97, 0.01, 0., true)
	solid("whitehot", "fff1c0", 0.21, 0.22, 7.3)
	solid("dim", "316775", 0.39, 0.54, 0.36)


func make_noise():
	var src = []
	for freq in [0.013, 0.041, 0.183]:
		var n = FastNoiseLite.new()
		n.seed = 8183 + src.size() * 172
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency = freq
		n.fractal_octaves = 5 if src.size() == 0 else 3
		n.fractal_gain = 0.54
		var im = n.get_seamless_image(512, 512, false, false, 0.17)
		im.convert(Image.FORMAT_L8)
		src.append(im.get_data())
	var rgb = PackedByteArray()
	rgb.resize(512 * 512 * 3)
	for i in 512 * 512:
		rgb[3 * i] = src[0][i]
		rgb[3 * i + 1] = src[1][i]
		rgb[3 * i + 2] = src[2][i]
	var packed = Image.create_from_data(512, 512, false, Image.FORMAT_RGB8, rgb)
	packed.generate_mipmaps()
	noise = ImageTexture.create_from_image(packed)


func surface(id, atlas, tint, period, contrast, gloss, metal, wet, grit, painted, gain, bump):
	var s = ShaderMaterial.new()
	s.shader = SURFACE
	for k in 3:
		s.set_shader_parameter(["base_map", "bump_map", "rough_map"][k], atlases[atlas][k])
	s.set_shader_parameter("breakup", noise)
	s.set_shader_parameter("tint", Color(tint))
	var values = [period, contrast, gloss, metal, wet, grit, painted, gain, bump]
	for key in ["period", "contrast", "gloss", "metal", "wet", "grit", "painted", "gain", "bump"]:
		s.set_shader_parameter(key, values.pop_front())
	palette[id] = s


func solid(id, hue, rough, metal, emit = 0., flat = false):
	var s = StandardMaterial3D.new()
	s.albedo_color = Color(hue)
	s.roughness = rough
	s.metallic = metal
	if emit > 0:
		s.emission_enabled = true
		s.emission = Color(hue)
		s.emission_energy_multiplier = emit
	if flat:
		s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	palette[id] = s
	return s


func chamfer(radius):
	var tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inset = 0.5 - radius
	var coords = [-0.5, -inset, inset, 0.5]
	for side in [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
		var u = Vector3.RIGHT if abs(side.x) < 0.5 else Vector3.BACK
		var v = u.cross(side)
		for j in 3:
			for i in 3:
				for q in [
					Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)
				]:
					var a = coords[i + q.x]
					var b = coords[j + q.y]
					var point = side * 0.5 + u * a + v * b
					var c = point.clampf(-inset, inset)
					var normal = (point - c).normalized()
					tool.set_normal(normal)
					tool.set_uv(Vector2(a + 0.5, b + 0.5))
					tool.add_vertex(c + normal * radius)
	tool.index()
	tool.generate_tangents()
	return tool.commit()
