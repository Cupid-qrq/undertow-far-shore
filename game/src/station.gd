extends "res://src/industry.gd"

# Bounds in metres, north is -Z. Physical ramps under every traversal path.
const TERM_A = Vector3(0, 0, -15.)
const TERM_L = Vector3(-16., 4., -60.)
const TERM_R = Vector3(16., 4., -60.)
const TERM_END = Vector3(0, 6., -137.)
const SPAWNS = [Vector3(0, .12, 36), Vector3(0, .12, -33), Vector3(0, 6.12, -102)]
const BOSS_P = Vector3(0, 6., -119.)
var ending_glow: Node3D


func build_dock():
	deck(Vector3(0, 0, 30.), 10., 24., "deck", 1.4)
	deck(Vector3(0, 0, -2.), 44., 40., "deck", 2.7)
	for i in 15:
		var z = 19.15 + i * 1.55
		for s in [-1, 1]:
			box(Vector3(4.29 * s, .008, z), Vector3(1.25, .032, 1.48), "grid", Vector3.ZERO, false)
			box(Vector3(3.62 * s, .012, z), Vector3(.078, .027, 1.48), "steel", Vector3.ZERO, false)
			box(Vector3(4.45 * s, .028, z), Vector3(.86, .015, .094), "iron", Vector3.ZERO, false)
			if i % 3 == 0:
				box(Vector3(3.39 * s, .023, z), Vector3(.31, .042, 1.21), "iron", Vector3.ZERO, false)
				box(Vector3(3.39 * s, .047, z), Vector3(.11, .015, 1.), "ice", Vector3.ZERO, false)
		if i % 3 == 0:
			box(Vector3(0, .003, z), Vector3(9.9, .009, .038), "iron", Vector3.ZERO, false)
	for s in [-1, 1]:
		rail(Vector3(s * 4.87, 0, 18.1), Vector3(s * 4.87, 0, 41.92))
		traffic(Vector3(s * 2.96, 0, 18.), Vector3(s * 2.96, 0, 41.9), .19, "paint")
		traffic(Vector3(s * 2.69, 0, 18.), Vector3(s * 2.69, 0, 41.9), .063)
		traffic(Vector3(s * 2.05, 0, 18.), Vector3(s * 2.05, 0, 41.9), .13, "stripe", 14)
		rail(Vector3(s * 5., 0, 17.88), Vector3(s * 21.87, 0, 17.88))
		rail(Vector3(s * 21.87, 0, 17.88), Vector3(s * 21.87, 0, 6.))
		rail(Vector3(s * 21.87, 0, -12.), Vector3(s * 21.87, 0, -21.95))
		rail(Vector3(s * 21.83, 3.2, 5.92), Vector3(s * 21.83, 3.2, -11.91))
		rail(Vector3(s * 21.83, 3.2, -11.91), Vector3(s * 18.82, 3.2, -11.91))
		for z in [19.85, 28.5, 40.75]:
			var foot = Vector3(4.68 * s, 0, z)
			bevel(foot + UP * .27, Vector3(.59, .55, .7), "iron")
			tube(foot + UP * .5, foot + UP * 1.26, .32, "sun")
			tube(foot + UP * 1.26, foot + UP * 1.48, .29, "lamp")
			tube(foot + UP * 1.48, foot + UP * 1.56, .342, "iron")
		tube(Vector3(5.42 * s, -.83, 18.), Vector3(5.42 * s, -.83, 42.), .78, "red")
		for z in [21., 37.]:
			streetlight(Vector3(4.68 * s, 0, z), -s)
		for z in [31., 24.]:
			line(Vector3(s * 3.62, .045, z + .5), Vector3(s * 3.62, .045, z + 1.2), .038, "wire")
		for j in 10:
			var u = Vector3(s * 5.13, -1.12, 17.1 - j * 4.)
			tube(u, u + UP * 1.13, .35, "steel")
			box(u + UP * 1.132, Vector3(.034, .018, 3.83), "iron", Vector3.ZERO, false)
			box(Vector3(s * 10.52, .001, u.z), Vector3(.66, .032, 3.965), "grid", Vector3.ZERO, false)
		for j in 9:
			var z = 16. - 4. * j
			box(Vector3(s * 5.52, .002, z), Vector3(11., .005, .027), "iron", Vector3.ZERO, false)
		traffic(Vector3(2.96 * s, 0, 18.), Vector3(2.96 * s, 0, -21.6), .128, "stripe")
		traffic(Vector3(3.19 * s, 0, 17.9), Vector3(3.19 * s, 0, -21.6), .072, "paint")
		traffic(Vector3(10. * s, 0, 17.9), Vector3(10. * s, 0, -21.6), .11, "paint", 21)
		deck(Vector3(16.85 * s, 3.2, -3.), 10.3, 18., "slab", .84)
		for z in [-10.9, -3.2, 4.66]:
			for x in [12.7, 20.58]:
				var p = Vector3(x * s, 1.4, z)
				solid(p, Vector3(1.38, 2.86, 1.21), "dark")
				box(p + UP * .22, Vector3(1.42, .54, 1.25), "red")
		ramp(15.5 * s, 15.65, 6., 0, 3.2, 5.85)
		ramp(15.5 * s, -20.8, -12., 0., 3.2, 5.85)
		traffic(Vector3(s * 11.97, 3.2, 5.78), Vector3(s * 11.97, 3.2, -11.88), .11, "paint")
		traffic(Vector3(s * 12.32, 3.2, 5.74), Vector3(s * 12.32, 3.2, -11.8), .09, "stripe", 12)
		rail(Vector3(s * 11.83, 3.2, -4.64), Vector3(s * 11.83, 3.2, -1.4), "steel")
		streetlight(Vector3(s * 21.42, 3.2, 4.), -s)
		streetlight(Vector3(s * 21.42, 3.2, -9.6), -s)
		cargo(Vector3(7.19 * s, 0., 9.4), 1.41, "blue" if s == -1 else "red")
		cargo(Vector3(7.62 * s, 0., -11.38), 1.21, "steel")
		cargo(Vector3(13.4 * s, 3.2, -3.), .95, "white")
		cargo(Vector3(20.4 * s, 3.2, -8.), 1.16, "iron", 2)
		cargo(Vector3(19.64 * s, 0., 13.48), 1.13, "red", 2)
		container(Vector3(s * 19.5, 3.2, .01), "red" if s < 0 else "blue", true)
		bollard(Vector3(s * 4.96, 0., 16.86))
		tower_front(s)
	rail(Vector3(-4.85, 0, 41.9), Vector3(4.85, 0, 41.9))
	for z in [33., 31.9, 22.3, 21.2, 14., 12.9, -9.6, -10.7]:
		arrow(Vector3(0, .016, z), 0, 1.45)
	label("LANDING   /   01", Vector3(0, .018, 26.), .608, "e7e6d9", FLOOR_TEXT, kit.MEDIUM)
	label("KEEP  CLEAR", Vector3(0, .015, 3.6), .57, "ffc160", FLOOR_TEXT, kit.MEDIUM)
	label("01", Vector3(0, .014, 6.12), 2.62, "d4dfdb", FLOOR_TEXT)
	cargo(Vector3(-3.58, 0., 25.49), .823, "iron")
	cargo(Vector3(3.67, 0., 39.62), .92, "red")
	cargo(Vector3(-3.55, 0., 39.58), .86, "steel", 2)
	cargo(Vector3(5.64, 0., 11.25), .84, "white")
	cargo(Vector3(-5.8, 0., 7.37), .88, "steel", 2)
	container(Vector3(-7.31, 0., -.71), "red", true)
	container(Vector3(7.25, 0., -3.18), "blue", true)
	cargo(Vector3(6.09, 0., 1.82), 1.1, "white")
	cargo(Vector3(-5.44, 0., -5.42), 1.05, "iron")
	diverter(Vector3(2.34, 0., -5.64), .0)
	diverter(Vector3(-1.8, 0., 1.5), .0)
	diverter(Vector3(2.01, 0., 9.25), .0)
	recorder(Vector3(-19.6, 3.2, -4.81), 0)
	terminal(TERM_A, 0, 0., "01")
	gate(-21.6, 0., 0, "02    /    PUMP HALL")
	crane(Vector3(-29.8, 0., 7.6), 1)
	crane(Vector3(37., -1., -32.), -1)
	for s in [-1, 1]:
		var base = Vector3(s * 8.7, -4.5, 18.4)
		box(base, Vector3(2.8, 12., 2.7), "dark")
		box(base + UP * 5.04, Vector3(2.83, .92, 2.73), "red")
		for j in 5:
			var low = Vector3(s * (8.5 + j * 3.3), -5.2, 18.54)
			tube(low, low + UP * 5.37, .81, "iron")
			tube(low + UP * 4., low + UP * 5.48, .92, "steel")
	flush()


func diverter(p, yaw):
	var b = Basis(UP, yaw)
	var mid = p + UP * .566
	collision(mid, Vector3(3.22, 1.137, .8), Vector3(0, yaw, 0))
	bevel(mid, Vector3(3.23, 1.12, .76), "cement", b)
	box(mid + UP * .34, Vector3(3.25, .286, .785), "red", b)
	for s in [-1, 1]:
		bevel(mid + b.x * s * 1.28, Vector3(.22, 1.17, .84), "iron", b)
		box(mid + b.x * s * 1.28 + UP * .586, Vector3(.155, .053, .56), "ember", b, false)
		box(mid + b.z * s * .389, Vector3(1.6, .11, .03), "white", b, false)


func bollard(p):
	tube(p, p + UP * .33, .76, "iron")
	tube(p + UP * .33, p + UP * .87, .41, "sun")
	tube(p + UP * .84, p + UP * .99, .71, "sun")


func tower_front(s):
	var h = 12.8 if s == 1 else 15.5
	var c = Vector3(13.46 * s, 0., -25.9)
	solid(c + UP * h * .5, Vector3(16.8, h, 9.4), "wall")
	box(c + Vector3(0., h * .27, 4.74), Vector3(16.8, h * .137, .148), "red")
	box(c + Vector3(0., .58, 4.76), Vector3(16.8, 1.16, .18), "dark")
	for i in 3:
		box(c + Vector3(0., h * (.49 + i * .013), 4.712), Vector3(16.7, .074, .056), "red", Vector3.ZERO, false)
	var front = c + Vector3(0., 0., 4.87)
	var height = h * .68
	label("02" if s == -1 else "B", front + UP * height, 3.47, "374655")
	label(
		"FLOW   /   84" if s == -1 else "NORTH PIER",
		front + UP * (height - 2.04),
		.316,
		"223341",
		Vector3.ZERO,
		kit.MONO
	)
	for j in range(4):
		var q = front + EAST * (j * 4.07 - 6.13)
		box(q + UP * h * .5, Vector3(.045, h, .014), "dark", Vector3.ZERO, false)
	for j in range(2):
		var q = front + EAST * s * (5.42 + j * .9)
		tube(q, q + UP * (h + .36), .61, "steel")
		for l in 5:
			tube(q + UP * (.25 + l * 2.7), q + UP * (.54 + l * 2.7), .72, "iron")
	box(c + UP * h, Vector3(17.24, .65, 10.43), "dark")
	box(c + UP * (h + .85), Vector3(16.54, 1.2, 8.87), "glass")
	box(c + UP * (h + 1.61), Vector3(17.68, .45, 10.4), "iron")
	for j in 12:
		box(c + Vector3(-7.68 + j * 1.41, h + .87, 4.54), Vector3(.095, 1.33, .195), "steel")
		if j % 3:
			box(
				c + Vector3(-7.1 + j * 1.41, h + 1.34, 4.477), Vector3(.92, .081, .07), "lamp", Vector3.ZERO, false
			)
	banner(front + Vector3(-s * 4.33, h - .46, .18), 1.68, 5.91)
	var p = front + Vector3(6.46 * s, h + 1.84, -2.)
	mast(p, 11.4 if s == -1 else 7.)
	var anchor = Vector3(-29.8, 16.7, 6.6) if s < 0 else Vector3(36., 15.7, -31.5)
	cable(p + UP * 6., anchor, 4.21, .068)
	cable(p + UP * 5.51, anchor, 4.85, .12)
	if s == -1:
		var base = Vector3(-29., 0., -17.)
		distant_block(base, 24., 11.84)
		label("01", base + Vector3(0., 19.04, 5.6), 2.18, "ffe2b7")
		mast(base + UP * 24.66, 14.)
	else:
		distant_block(Vector3(27.5, -6., -18.), 19., 9.8)
		for j in 3:
			var tank = Vector3(27.8 + j * 3., -6., -5.7)
			tube(tank, tank + UP * (15. + j * 1.8), 2.75, "white")
			tube(tank + UP * (12. + j * 1.8), tank + UP * (13. + j * 1.8), 2.82, "red")
			tube(tank + UP * (15. + j * 1.8), tank + UP * (15.7 + j * 1.8), 2.99, "iron")


func mast(p, h):
	tube(p, p + UP * h, .21, "iron")
	for j in 4:
		var top = p + UP * h * (.4 + .16 * j)
		strut(top - .83 * EAST, top + .83 * EAST, .095, "steel")
		box(top + Vector3(.82, .35, 0), Vector3(.23, 1.18, .31), "white")
		line(top - .82 * EAST, top - .82 * EAST + UP * 1.54, .042, "wire")
	part("s", p + UP * h, Vector3.ONE * .28, "tail", Vector3.ZERO, false)


func crane(p, s):
	var arm = p + UP * 16.7
	box(p, Vector3(6.5, 14., 7.), "dark")
	box(p + UP * 5.04, Vector3(6.64, 1.78, 7.16), "red")
	for x in [-1, 1]:
		for z in [-1, 1]:
			var tip = p + Vector3(1.26 * x, 16.7, 1.26 * z)
			strut(p + Vector3(2.2 * x, 7., 2.2 * z), tip, .57, "red")
			strut(p + Vector3(-2.2 * x, 7., 2.2 * z), tip, .28, "red")
			strut(tip, arm + UP * 5.61, .31, "red")
	tube(arm - UP * .8, arm + UP * .48, 4.4, "iron")
	for z in [-.94, .94]:
		var a = arm + Vector3(-6. * s, .38, z)
		var b = arm + Vector3(16. * s, .38, z)
		for j in 2:
			strut(a + UP * 1.38 * j, b + UP * 1.38 * j, .28, "red")
		for j in 15:
			strut(
				a.lerp(b, j / 15.) + UP * 1.38 * (j % 2),
				a.lerp(b, (j + 1.) / 15.) + UP * 1.38 * ((j + 1) % 2),
				.148,
				"red"
			)
		line(arm + UP * 5.61, b, .077, "wire")
		line(arm + UP * 5.61, a, .077, "wire")
	box(arm + Vector3(-4.33 * s, .16, 0.), Vector3(3.73, 2.94, 2.65), "steel")
	box(arm + Vector3(2.88 * s, -.39, 0.), Vector3(2.51, 1.55, 2.11), "sun")
	box(arm + Vector3(2.88 * s, -.09, 0.), Vector3(2.61, .72, 2.18), "glass")
	for z in [-.5, .5]:
		line(arm + Vector3(14.5 * s, .5, z), arm + Vector3(14.5 * s, -6.83, z), .082, "wire")
	bevel(arm + Vector3(14.5 * s, -6.82, 0.), Vector3(.71, .83, 1.42), "sun")
	part("o", arm + Vector3(14.5 * s, -7.6, 0.), Vector3(.94, 2., .94), "iron", Vector3(PI * .5, 0., 0.))


func build_hall():
	# The airlock breaks the sightline to the outdoor area.
	deck(Vector3(0., 0., -30.), 10.4, 16., "grid")
	solid(Vector3(0., 7.69, -30.), Vector3(10.45, .7, 16.), "iron")
	for s in [-1, 1]:
		solid(Vector3(s * 5.13, 3.71, -30.), Vector3(.6, 7.42, 16.), "dark")
		traffic(Vector3(s * 3.61, 0, -22.), Vector3(s * 3.61, 0, -38.), .181, "paint")
		traffic(Vector3(s * 3.21, 0, -22.), Vector3(s * 3.21, 0, -38.), .071)
		for i in 4:
			var z = -23. - i * 4.
			var p = Vector3(s * 4.66, 0, z)
			box(p + UP * 3.42, Vector3(.51, 6.84, .52), "steel")
			box(p + UP * 1.23, Vector3(.54, .67, .55), "red")
			box(p + UP * 2.74, Vector3(.58, 1.54, .23), "ember", Vector3.ZERO, false)
			strut(p + UP * 5.08, p + UP * 7.2 - EAST * (2.1 * s), .52, "steel")
			box(Vector3(1.8 * s, 7.05, z), Vector3(3.6, .5, .53), "steel")
			box(Vector3(2.25 * s, 6.76, z), Vector3(1.82, .11, .21), "lamp", Vector3.ZERO, false)
			if i % 2 == 0:
				point(p + UP * 2.64 - EAST * s * .7, AMBER, 2.8, 5.21)
		for y in [.44, .83, 4.52, 4.92]:
			tube(Vector3(s * 4.54, y, -22.), Vector3(s * 4.54, y, -37.92), .312, "alloy")
	for z in [-25., -31., -36.]:
		arrow(Vector3(0., .014, z), 0, 1.47, "stripe")
		point(Vector3(0., 5.85, z), "ffd094", 2.31, 7.75)
	var zc = -59.
	deck(Vector3(0., 0., zc), 45., 42., "deck", 2.2)
	for s in [-1, 1]:
		solid(Vector3(s * 13.63, 8.35, -38.29), Vector3(17.34, 16.7, 1.03), "dark")
		solid(Vector3(s * 13.63, 8.35, -79.75), Vector3(17.34, 16.7, 1.03), "dark")
		solid(Vector3(s * 22.58, 8.35, zc), Vector3(1.18, 16.7, 42.), "cement")
		solid(Vector3(s * 13.81, 16.22, zc), Vector3(18.17, .81, 42.), "iron")
		for top in [3.2, 7.8, 12.5]:
			box(Vector3(s * 21.95, top, zc), Vector3(.37, 1.35, 42.), "red" if top == 7.8 else "iron")
		for i in 7:
			var z = -39. - i * 6.6
			var u = Vector3(s * 21.51, 0., z)
			box(u + UP * 8., Vector3(1.07, 16., 1.13), "iron")
			strut(u + UP * 10., u - EAST * s * 6. + UP * 15.72, 1.25, "iron")
			strut(u + UP * 9.99 - EAST * s * .81, u - EAST * s * 6.51 + UP * 15.55, .28, "steel")
			box(Vector3(s * 11.2, 15.53, z), Vector3(22.16, .95, 1.1), "steel")
			box(Vector3(s * 11.2, 15., z), Vector3(22.38, .255, 1.26), "iron")
			box(Vector3(s * 10.2, 14.83, z), Vector3(13.2, .105, .42), "cyan", Vector3.ZERO, false)
			box(u + UP * 6., Vector3(1.22, 2.16, 1.31), "red")
			box(u + UP * 9.45, Vector3(1.14, 2.4, .17), "lamp", Vector3.ZERO, false)
			if i % 2 == 1:
				point(Vector3(s * 12., 12.33, z), "66cfff", 6., 13.8)
			if i % 2 == 0:
				point(Vector3(s * 19.31, 8.55, z), "ff8a50", 5.4, 7.67)
		for n in 4:
			var x = s * (14.4 + n * 1.21)
			tube(Vector3(x, 13.63, -38.54), Vector3(x, 13.63, -79.56), .975, "steel" if n != 1 else "red")
			for z in [-42., -55., -65., -76.]:
				tube(Vector3(x, 13.63, z), Vector3(x, 13.63, z - .36), 1.12, "iron")
		for n in 6:
			var x = s * (7.4 + n * 2.5)
			box(Vector3(x, 7.27, -79.16), Vector3(2.32, 14.53, .18), "cement")
			box(Vector3(x, 5.4, -79.02), Vector3(2.32, 1.31, .23), "red")
		for n in 3:
			var z = -54. - n * 5.
			tube(Vector3(s * 20.87, 3.5, z), Vector3(s * 20.87, 13.57, z), 2.5, "alloy")
			tube(Vector3(s * 20.87, 6., z), Vector3(s * 20.87, 10.4, z), 2.59, "blue")
			tube(Vector3(s * 20.87, 10.48, z), Vector3(s * 20.87, 10.68, z), 2.67, "cyan")
			collision(Vector3(s * 20.87, 8., z), Vector3(2.63, 9., 2.6))
		deck(Vector3(s * 16.59, 4., -59.), 10.28, 16., "grid", .58)
		for z in [-52., -65.54]:
			solid(Vector3(16.68 * s, 1.82, z), Vector3(8.86, 3.64, .89), "iron")
			box(Vector3(16.68 * s, 2., z), Vector3(8.96, .55, .94), "red")
			for j in [-1, 1]:
				box(Vector3(16.68 * s + j * 3.44, 1.61, z), Vector3(.22, 2.8, 1.04), "cyan", Vector3.ZERO, false)
		ramp(15.94 * s, -39.41, -51., 0., 4., 6.47)
		ramp(15.94 * s, -78.58, -67., 0., 4., 6.47)
		for z in [-53., -65.]:
			rail(Vector3(11.61 * s, 4., z - 1.83), Vector3(11.61 * s, 4., z + 1.83), "sun")
		for z in [-48.54, -69.8]:
			var post = Vector3(s * 9.29, 0., z)
			solid(post + UP * 7.47, Vector3(1.86, 14.94, 2.04), "wall")
			box(post + UP * 3.37, Vector3(1.87, 3.12, 2.09), "red")
			box(post + UP * 1.07, Vector3(2.1, 2.1, 2.25), "iron")
			box(post + UP * 5.76, Vector3(2., .195, 2.15), "cyan")
			for side in [-1, 1]:
				box(post + Vector3(.97 * side, 8.1, 1.), Vector3(.24, 13.8, .29), "steel")
			strip(post + Vector3(0, 7.2, 1.14), 1.51, "lamp")
			label("L" if s < 0 else "R", post + Vector3(0., 3.3, 1.065), 1.48, "fff5ca")
			cable(post + UP * 10., post + Vector3(10. * s, 13.1, 1.4), 2.64, .114)
			point(post + UP * 5.13 - EAST * s * 1.56, AZURE, 3.05, 7.12)
		var q = Vector3(15.9 * s, 0., -60.)
		var sign_box = q + Vector3(0., 9.43, -4.8)
		box(sign_box, Vector3(6.14, 2.3, .38), "iron")
		label(
			"L   /   INTAKE" if s < 0 else "R   /   RETURN",
			sign_box + Vector3.BACK * .21,
			.81,
			"93f7ff",
			Vector3.ZERO,
			kit.BOLD,
			null,
			true
		)
		for j in [-1, 1]:
			tube(sign_box + EAST * j * 2.56, sign_box + EAST * j * 2.56 + UP * 6., .085, "wire")
		point(q + Vector3(0., 7.76, .65), "88f8ff", 3.87, 7.31)
		traffic(Vector3(s * 5.61, 0., -38.), Vector3(s * 5.61, 0., -79.6), .14, "paint")
		traffic(Vector3(s * 6., 0., -38.), Vector3(s * 6., 0., -79.6), .089, "stripe", 32)
		traffic(Vector3(s * 11.85, 4., -51.), Vector3(s * 11.85, 4., -67.), .143, "paint")
		for z in [-40., -78.]:
			traffic(Vector3(s * 3.1, 0., z), Vector3(s * 12.16, 0., z), .11, "stripe")
		for z in [-42., -43.6]:
			arrow(Vector3(6.45 * s, .014, z), -s * PI * .5, 1.4)
		for z in [-39., -45., -51., -57., -63., -69., -75.]:
			box(Vector3(s * 7.68, .002, z), Vector3(8.9, .019, .38), "grid", Vector3.ZERO, false)
			box(Vector3(s * 4.06, .024, z), Vector3(1.31, .039, .086), "cyan", Vector3.ZERO, false)
		cargo(Vector3(s * 8.59, 0., -59.3), 1.47, "steel")
		cargo(Vector3(s * 18.45, 4., -54.2), 1.03, "red")
		cargo(Vector3(s * 7.47, 0., -74.6), 1.23, "blue", 2)
		diverter(Vector3(s * 4.02, 0., -47.), 0.)
		diverter(Vector3(s * 4.02, 0., -69.83), 0.)
		banner(Vector3(5.67 * s, 14.6, -50.64), 1.87, 6.1, 0., "e9411f")
		banner(Vector3(5.67 * s, 14.6, -70.64), 1.87, 6.1, 0., "1592a6")
	# The reactor is a fully encircled piece of cover.
	var pump = Vector3(0., 0., -59.)
	var rot = at(self, pump)
	spin_machines.append([rot, 1.78])
	collision(pump + UP * 7.55, Vector3(5.12, 15.1, 5.12))
	for k in [0., 1.15, 5.24, 10.34, 13.8]:
		tube(pump + UP * k, pump + UP * (k + .78), 6.47, "iron")
		tube(pump + UP * (k + .21), pump + UP * (k + .4), 6.57, "cyan")
	tube(pump, pump + UP * 15.41, 4.81, "steel")
	tube(pump + UP * 2., pump + UP * 13.9, 4.97, "cyan")
	for i in 18:
		var r = Basis(UP, i * PI2 / 18.)
		var offset = r.z * 2.54
		bevel(offset + UP * 4., Vector3(.71, 4., .46), "steel", r, true, rot)
		bevel(offset + UP * 10., Vector3(.59, 7.87, .57), "alloy", r, true, rot)
		if i % 3 == 0:
			var f = pump + r.z * 3.17
			tube(f + UP * .4, f + UP * 14.64, .364, "iron")
			tube(f + UP * 3., f + UP * 4.7, .41, "red")
			point(f + UP * 2.76 + r.z, AZURE, 4.31, 7.61)
	solid(Vector3(0., 11.72, -79.76), Vector3(10.64, 8.57, 1.32), "dark")
	solid(Vector3(0., 11.39, -38.29), Vector3(10.5, 9.03, 1.02), "dark")
	label("03", Vector3(0., 11.31, -78.98), 4.36, "e9e5d9")
	for i in 10:
		box(Vector3(0., 16.32, -39. - i * 4.43), Vector3(10.8, .19, 1.54), "steel")
	gate(-79.8, 0., 1, "03    /    HALO")
	terminal(TERM_L, 1, .5, "L")
	terminal(TERM_R, 2, -.5, "R")
	recorder(Vector3(19.3, 0., -59.), 1)
	strip(Vector3(16.7, 2.84, -64.95), 3.1, "violet")
	point(Vector3(18., 2.1, -59.), "c385ff", 2.82, 6.)
	flush()


func build_halo():
	ramp(0., -80., -97., 0., 6., 9.84, "deck")
	deck(Vector3(0., 6., -99.), 10., 4., "grid")
	for s in [-1, 1]:
		var d = Vector3(s * 5., 0., -80.)
		var e = Vector3(s * 5., 6., -97.)
		rail(d, e, "sun", false)
		var slope = Vector3(atan(6. / 17.), 0., 0.)
		collision((d + e) * .5 + UP * .56, Vector3(.156, 1.11, 18.), slope)
		rail(e, Vector3(s * 5., 6., -101.))
		for i in 6:
			var f = d.lerp(e, (i + .54) / 6.)
			tube(f - UP * 12., f + UP * .25, .55, "iron")
			box(f + UP * .2, Vector3(.59, .34, .77), "red")
			box(f + UP * .375, Vector3(.54, .075, .64), "lamp", Vector3.ZERO, false)
		streetlight(e, -s)
		mast(Vector3(s * 32., 14., -130.), 10.)
		distant_block(Vector3(s * 32., -7., -130.), 21., 9.48)
		cable(Vector3(s * 32., 23., -130.), Vector3(19. * s, 14., -109.), 4.11, .097)
	# Circular storm deck, bounded by an octagonal collision hull.
	var hull = ConvexPolygonShape3D.new()
	var poly = PackedVector3Array()
	var n = 36
	for i in n:
		var r = Basis(UP, PI2 * i / n)
		for y in [-3., 0.]:
			poly.push_back(r.z * 21.6 + UP * y)
		var base = BOSS_P + r.z * 20.91
		box(base - UP * 1.3, Vector3(3.81, 2.55, 1.66), "iron", r)
		box(base - UP * .45, Vector3(3.78, .36, 1.79), "red", r, false)
		box(base + UP * .023, Vector3(3.64, .034, .75), "grid", r, false)
		box(base + UP * .074, Vector3(1.55, .064, .158), "cyan", r, false)
		if i < 2 or i > 34:
			continue
		if i % 3 != 0:
			bevel(base + UP * .36, Vector3(3.55, .69, .765), "cement", r)
			box(base + UP * .51, Vector3(3.56, .21, .781), "red", r, false)
			collision(base + UP * .355, Vector3(3.53, .71, .762), r.get_euler())
		else:
			tube(base, base + UP * 1.84, .39, "iron")
			tube(base + UP * 1.84, base + UP * 2.11, .38, "lamp")
	hull.points = poly
	var shape = CollisionShape3D.new()
	shape.shape = hull
	static_body.add_child(shape)
	shape.position = BOSS_P
	var floor_mesh = CylinderMesh.new()
	floor_mesh.radial_segments = 72
	floor_mesh.height = 3.
	floor_mesh.top_radius = 21.61
	floor_mesh.bottom_radius = 21.61
	var node = MeshInstance3D.new()
	node.mesh = floor_mesh
	node.material_override = kit.palette.slab
	add_child(node)
	node.position = BOSS_P - UP * 1.5
	for rad in [3.6, 4., 9.9, 10.25, 15.94, 19.95]:
		for i in 80:
			var r = Basis(UP, i * PI2 / 80.)
			var p = BOSS_P + r.z * rad + UP * .014
			var hue = "paint" if rad in [3.6, 10.25, 19.95] else ("stripe" if rad == 4. else "iron")
			box(p, Vector3(rad * .077, .013, .093 if rad != 15.94 else .53), hue, r, false)
			if i % 2 == 0 and rad == 15.94:
				box(p + UP * .012, Vector3(.85, .02, .123), "cyan", r, false)
	for i in 16:
		var r = Basis(UP, i * PI2 / 16.)
		var p = BOSS_P + r.z * 11.91 + UP * .014
		box(p, Vector3(.044, .01, 15.75), "iron", r, false)
		for j in 4:
			box(p + r.z * .29 * j + UP * .014, Vector3(.32, .027, .11), "stripe", r, false)
		if i % 4 == 0:
			arrow(BOSS_P + r.z * 14.6 + UP * .023, r.get_euler().y, 1.48)
		if i % 4 == 2:
			var offset = BOSS_P + r.z * 11.9
			diverter(offset, r.get_euler().y)
		if i % 4 == 1:
			var offset = BOSS_P + r.z * 17.75
			cargo(offset, 1.14, "steel")
	for s in [-1, 1]:
		var side = BOSS_P + EAST * s * 17.4
		deck(side + UP * 2.45, 5.94, 8., "grid", .62)
		for z in [-1, 1]:
			ramp(16.85 * s, side.z + z * 11.2, side.z + z * 4., 6., 8.45, 4.82)
			solid(side + Vector3(0., .96, 3.16 * z), Vector3(4.83, 1.92, .91), "iron")
			box(side + Vector3(0., .96, 3.16 * z), Vector3(4.86, .16, .94), "cyan", Vector3.ZERO, false)
		rail(side + Vector3(2.81 * s, 2.45, 3.9), side + Vector3(2.81 * s, 2.45, -3.9))
		for z in [-1, 1]:
			var base = BOSS_P + Vector3(s * 19., 0., 10. * z)
			box(base - UP * 4., Vector3(2.3, 9.8, 2.37), "dark")
			tube(base, base + UP * 8.8, 1.18, "steel")
			tube(base + UP * 4.51, base + UP * 6.61, 1.31, "red")
			tube(base + UP * 8.8, base + UP * 9.59, 1.36, "cyan")
			tube(base + UP * 9.59, base + UP * 9.87, 1.64, "iron")
			banner(base + Vector3(-1.42 * s, 8.46, .36), 1.31, 4.39, 0., "f64619")
			collision(base + UP * 4., Vector3(1.3, 8., 1.3))
	label("HALO", BOSS_P + Vector3(0., .023, 6.97), 2.33, "f7eece", FLOOR_TEXT)
	label("SECTOR     03", BOSS_P + Vector3(0., .024, 8.86), .46, "ffe1a8", FLOOR_TEXT, kit.MONO)
	terminal(TERM_END, 3, 0., "Ø")
	recorder(Vector3(-17.84, 8.45, -119.), 2)
	ending_glow = at(self, TERM_END)
	flush()
