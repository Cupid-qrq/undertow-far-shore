extends Node2D
const Display = preload("res://fonts/BarlowCondensed-ExtraBold.ttf")
const Tall = preload("res://fonts/BarlowCondensed-SemiBold.ttf")
const Fixed = preload("res://fonts/SpaceMono-Bold.ttf")
const CN = preload("res://fonts/NotoSansSC.ttf")
const INK = Color("06151d")
const BLACK = Color("030c11")
const MILK = Color("f4f4e8")
const MUTE = Color("a9bac0")
const TEAL = Color("74ede9")
const ORANGE = Color("ff6233")
const GOLD = Color("ffbd75")
const RED = Color("ff4d42")
const PURPLE = Color("e3acff")
const DARK = Color("0c242e")
var cn: FontVariation
var cn_bold: FontVariation
var app
var W = 1920.
var H = 1080.
var center = Vector2(960, 540)
var time = 0.
var selection = 0
var buttons = []
var mouse_point = Vector2(-1000., -1000.)
var moving_mouse = false
var shade_left: GradientTexture2D
var shade_right: GradientTexture2D
var shade_up: GradientTexture2D
var shade_down: GradientTexture2D
var vignette: GradientTexture2D
var backdrop = preload("res://art/undertow.png")
var crest = preload("res://art/crest.svg")


func _ready():
	cn = font_weight(560)
	cn_bold = font_weight(875)
	shade_left = shade(Vector2(1., 0.))
	shade_right = shade(Vector2(-1., 0.))
	shade_up = shade(Vector2(0., 1.))
	shade_down = shade(Vector2(0., -1.))
	vignette = GradientTexture2D.new()
	vignette.width = 512
	vignette.height = 512
	vignette.fill = GradientTexture2D.FILL_RADIAL
	vignette.fill_from = Vector2(.5, .5)
	vignette.fill_to = Vector2(1., 1.)
	var shades = Gradient.new()
	shades.offsets = PackedFloat32Array([0., .462, .76, 1.])
	shades.colors = PackedColorArray(
		[Color(1., 1., 1., 0.), Color(1., 1., 1., 0.), Color(1., 1., 1., .31), Color.WHITE]
	)
	vignette.gradient = shades
	z_index = 100


func font_weight(weight):
	var f = FontVariation.new()
	f.base_font = CN
	f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"): weight}
	return f


func shade(direction):
	var texture = GradientTexture2D.new()
	var g = Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1., 1., 1., 0.))
	texture.gradient = g
	texture.width = 128
	texture.height = 128
	texture.fill_from = Vector2(.5, .5) - direction * .5
	texture.fill_to = Vector2(.5, .5) + direction * .5
	return texture


func sync():
	var area = get_viewport_rect().size
	W = area.x
	H = area.y
	center = area * .5
	time = app.time
	buttons.clear()


func tint(c, a):
	return Color(c, clamp(c.a * a, 0., 1.))


func rect(x, y, w, h, c):
	if w > 0. and h > 0.:
		draw_rect(Rect2(x, y, w, h), c)


func border(x, y, w, h, c, thick = 1.):
	draw_rect(Rect2(x, y, w, h), c, false, thick, true)


func stroke(x, y, x2, y2, c, w = 1.):
	draw_line(Vector2(x, y), Vector2(x2, y2), c, w, true)


func wash(tex, x, y, w, h, color):
	draw_texture_rect(tex, Rect2(x, y, w, h), false, color)


func write(text, x, y, size = 24, c = MILK, font = null, align = 0, shadow = false):
	if font == null:
		font = cn
	var pos = Vector2(x, y)
	if align != 0:
		pos.x -= (
			font.get_string_size(str(text), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * (.5 if align == 1 else 1.)
		)
	if shadow:
		draw_string_outline(
			font, pos + Vector2(0, 1.6), str(text), HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, tint(BLACK, c.a * .57)
		)
	draw_string(font, pos, str(text), HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)


func spaced(val, x, y, size, tracking, c = MILK, font = null):
	if font == null:
		font = Fixed
	var cursor = x
	for ch in val:
		write(ch, cursor, y, size, c, font)
		cursor += font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + tracking
	return cursor


func diamond(p, r, c, filled = false, thick = 2.):
	var poly = PackedVector2Array(
		[p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0), p + Vector2(0, -r)]
	)
	if filled:
		draw_colored_polygon(poly.slice(0, 4), c)
	else:
		draw_polyline(poly, c, thick, true)


func bracket(x, y, w, h, c, len = 12., line = 2.):
	for i in [-1, 1]:
		for j in [-1, 1]:
			var u = x if i < 0 else x + w
			var v = y if j < 0 else y + h
			stroke(u, v, u - len * i, v, c, line)
			stroke(u, v, u, v - len * j, c, line)


func disk(x, y, r, c, width = -1.):
	if width < 0.:
		draw_circle(Vector2(x, y), r, c, true, -1., true)
	else:
		draw_arc(Vector2(x, y), r, 0., TAU, 96, c, width, true)


func arc(x, y, r, start, end, c, width = 2.):
	draw_arc(Vector2(x, y), r, start, end, 64, c, width, true)


func chevron(p, d, c, w = 2.3):
	var n = d.orthogonal()
	draw_polyline(PackedVector2Array([p - d + n, p, p - d - n]), c, w, true)


func slant(x, y, w, h, c, dx = 7.):
	draw_colored_polygon(
		PackedVector2Array([Vector2(x + dx, y), Vector2(x + w + dx, y), Vector2(x + w, y + h), Vector2(x, y + h)]),
		c
	)


func keycap(key, x, y, w = 36., h = 33., colour = MILK, filled = false):
	if filled:
		rect(x, y, w, h, colour)
	else:
		rect(x, y, w, h, tint(BLACK, .52))
		border(x, y, w, h, tint(colour, .8), 1.4)
	var f = cn_bold if key in ["空格", "退格", "↑", "↓", "←", "→"] else Tall
	var size = roundi(h * .72)
	var length0 = f.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	size = mini(size, maxi(11, roundi((w - 5.) / maxf(1.,length0) * size)))
	write(key, x + w * .5, y + h * .5 + size * .338, size, INK if filled else colour, f, 1)


func clock(seconds):
	var n = int(seconds)
	return "%02d:%02d" % [n / 60, n % 60]


func compass_symbol(p, r, c):
	var pts = [
		Vector2(-1, .13),
		Vector2(-.5, .13),
		Vector2(.21, -.36),
		Vector2(-.25, .24),
		Vector2(.52, -.21),
		Vector2(.25, .23),
		Vector2(1, .23)
	]
	var line = PackedVector2Array()
	for d in pts:
		line.append(p + d * r)
	draw_polyline(line, c, max(1.3, r * .099), true)
	arc(p.x, p.y, r * .831, PI * 1.052, TAU + .04, c, r * .097)
	arc(p.x, p.y, r * .831, .529, PI - .493, c, r * .097)
	disk(p.x, p.y - r * .511, r * .157, ORANGE)


func localized_stamp(x, y, heading, caption):
	compass_symbol(Vector2(x + 23, y - 10), 24., MILK)
	spaced(heading, x + 66, y - 6, 18, 2.1, MILK, Fixed)
	if caption != "":
		write(caption, x + 66, y + 20, 15, MUTE, Fixed)


func button_area(action, x, y, w, h):
	var id = buttons.size()
	buttons.append({"id": action, "box": Rect2(x, y, w, h)})
	return selection == id


func reset_menu():
	selection = 0
	buttons.clear()
	moving_mouse = false


func handle(e):
	if e is InputEventMouseMotion:
		mouse_point = get_global_mouse_position()
		moving_mouse = true
		for i in buttons.size():
			if buttons[i].box.has_point(mouse_point):
				if selection != i:
					app.sound.one("hover", -3., 1.06)
				selection = i
				break
	elif e is InputEventMouseButton and e.pressed:
		mouse_point = get_global_mouse_position()
		for i in buttons.size():
			var b = buttons[i]
			if b.box.has_point(mouse_point):
				selection = i
				if b.id.begins_with("set_"):
					var direction = -1 if mouse_point.x < b.box.position.x + b.box.size.x * .65 else 1
					if e.button_index == MOUSE_BUTTON_RIGHT or e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
						direction = -1
					elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
						direction = 1
					if (
						e.button_index
						in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]
					):
						app.change(b.id.trim_prefix("set_"), direction)
				elif e.button_index == MOUSE_BUTTON_LEFT:
					app.command(b.id)
				break
	elif e is InputEventKey and e.pressed:
		if buttons.is_empty():
			return
		var k = e.keycode
		var b = buttons[min(selection, buttons.size() - 1)]
		var vertical = app.state != "upgrade"
		if k in [KEY_UP, KEY_W, KEY_DOWN, KEY_S] or (not vertical and k in [KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D]):
			app.sound.one("hover", -1.3)
			selection = posmod(selection + (-1 if k in [KEY_UP, KEY_W, KEY_A, KEY_LEFT] else 1), buttons.size())
			moving_mouse = false
		elif k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and not e.echo:
			app.command(b.id)
		elif k in [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT] and b.id.begins_with("set_"):
			app.change(b.id.substr(4), 1 if k in [KEY_D, KEY_RIGHT] else -1)
		elif app.state == "upgrade" and k in [KEY_1, KEY_2, KEY_3] and not e.echo:
			app.command(buttons[k - KEY_1].id)


func row(x, y, w, h, action, title, en = "", small = false):
	var on = button_area(action, x, y, w, h)
	var rise = 6. if on else 0.
	var ty = y + h * .5 + (10.5 if not small else 8.)
	if on:
		wash(shade_left, x, y, w, h, tint(MILK, .98))
		rect(x, y, 6., h, ORANGE)
		chevron(Vector2(x + w * .89, y + h * .5), Vector2(8., 0.), MILK, 2.4)
	else:
		rect(x, y + h, w * .74, 1., tint(MILK, .145))
	write(title, x + 20. + rise, ty, 30 if not small else 25, INK if on else MILK, cn_bold if on else cn)
	if en != "":
		spaced(en, x + 211., ty - 3, 18 if not small else 16, 1.4, INK if on else tint(MUTE, .85), Tall)


func poster(shade_alpha = .17):
	var texsize = backdrop.get_size()
	var factor = max(W / texsize.x, H / texsize.y)
	var rect_size = texsize * factor
	var top_left = (Vector2(W, H) - rect_size) * Vector2(.84, .5)
	draw_texture_rect(backdrop, Rect2(top_left, rect_size), false)
	wash(shade_left, 0., 0., W * .67, H, tint(BLACK, shade_alpha))
	wash(shade_down, 0., H * .71, W, H * .29, tint(BLACK, .534))
	for i in 78:
		var t = float(i) * 52.441
		var x = fposmod(sin(t) * W * 3. + time * (4. + 6. * sin(t)), W)
		var y = fposmod(t * 13. - time * (6. + sin(t) * 3.), H)
		var a = (.5 + .5 * sin(time * .81 + t)) * .56
		disk(x, y, 1. + .97 * sin(t), tint(GOLD if i % 3 else MILK, a))


func matte(alpha = .74):
	if not app.world:
		poster(.41)
	rect(0, 0, W, H, tint(BLACK, alpha))
	wash(shade_left, 0, 0, W * .84, H, tint(INK, .62))
	wash(vignette, 0, 0, W, H, tint(BLACK, .44))


func footer(text = ""):
	var x = W * .063
	var y = H - 58.
	if text != "":
		write(text, x, y, 18, MUTE, cn)
	spaced("UT   /   07", W - 239., y, 17, 1.8, tint(MILK, .81), Fixed)
	for j in 5:
		slant(W - 102. + j * 6., y - 14., 3., 14., ORANGE if j < 2 else tint(MILK, .56), 4.)
