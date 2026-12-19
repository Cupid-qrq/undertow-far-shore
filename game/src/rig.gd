extends "res://src/fabric.gd"

# Local units are metres in camera space, then uniformly compressed within
# the player's capsule. The emitter and both wrists move on separate pivots.
var chassis = []
var left_hand
var gauntlet
var focus_field
var parry_phase = .0
var overload = .0
var right_hand
var dispensers = []
var lenses = []
var spools = []
var pods = []
var ammo_labels = []
var aim = 0.
var sway = Vector2.ZERO
var sway_goal = Vector2.ZERO
var recoil = 0.
var pump = 0.
var plunge = 0.
var flash = 0.
var cycle = 0.
var crossfade = 0.
var barrel_fx
var rim
var fill
var active = 0
var clock = 0.
var hue = ["cyan", "ember", "violet"]
const FLASHES = ["7bfeff", "ff9631", "cb83ff"]
const RISE = [1., 2.7, 3.25]
const HIP = [Vector3(.218, -.235, -.452), Vector3(.244, -.244, -.445), Vector3(.235, -.266, -.511)]
const ADS = [Vector3(0., -.132, -.365), Vector3(0., -.133, -.402), Vector3(0., -.134, -.425)]
const UP = Vector3.UP
const Z = Vector3.BACK
const X = Vector3.RIGHT
const AXIS = Vector3(PI * .5, 0., 0.)
var scale_factor = .294
var last_shots = -1


func build(bank):
	kit = bank
	view_layer = true
	left_hand = at(self)
	right_hand = at(self)
	glove(left_hand, true)
	glove(right_hand, false)
	gauntlet = at(left_hand, Vector3(-.112, -.013, .092), Vector3(-.86, .0, .23))
	focus_field = at(gauntlet)
	for n in 2:
		part(
			"o",
			Vector3(0., .042, n * .016),
			Vector3.ONE * (.207 + n * .084),
			"cyan",
			Vector3(PI * .5, 0., 0.),
			false,
			focus_field
		)
	for i in 10:
		var b = Basis(Z, TAU * i / 10.)
		piece(focus_field, b.y * .133 + UP * .042, Vector3(.031, .064, .022), "ice" if i % 2 else "cyan", b)
	focus_field.visible = false
	for i in 3:
		var frame = at(self)
		chassis.append(frame)
		var carrier = at(frame)
		var core = at(frame)
		var emitter = at(frame, Vector3(0., 0., [-.683, -.564, -.839][i]))
		var cell = at(frame)
		dispensers.append(emitter)
		lenses.append(carrier)
		spools.append(core)
		pods.append(cell)
		construct(i, frame, carrier, core, emitter, cell)
		frame.visible = i == 0
	flush()
	scale = Vector3.ONE * scale_factor
	barrel_fx = point(Vector3.ZERO, FLASHES[0], .0, 1.97)
	barrel_fx.light_volumetric_fog_energy = 0.
	rim = point(Vector3(-.48, .79, .44), "afdbff", .064, 1.14)
	rim.omni_attenuation = .83
	rim.light_cull_mask = 2
	rim.light_specular = .59
	rim.light_volumetric_fog_energy = 0.
	# Separate the working surfaces from grazing solar glints on the ocean.
	fill = DirectionalLight3D.new()
	add_child(fill)
	fill.light_cull_mask = 2
	fill.light_color = Color("ffebd6")
	fill.light_energy = 1.48
	fill.light_specular = .058
	fill.light_volumetric_fog_energy = .0
	fill.rotation = Vector3(-.84, -.66, .0)
	select(0)
	crossfade = 0.


func piece(root, p, size, id, r = Vector3.ZERO):
	bevel(p, size, id, r, false, root)


func bead(root, p, dim, id, rot = Vector3.ZERO):
	part("s", p, dim, id, rot, false, root)


func hoop(root, p, diam, id, width = 1.):
	part("o", p, Vector3(diam, width * diam, diam), id, AXIS, false, root)


func coil(root, z1, z2, r, id, x = 0., y = 0.):
	tube(Vector3(x, y, z1), Vector3(x, y, z2), r, id, root, false)


func glove(root, left):
	# The forearm tapers into a hard sealing cuff and jointed glove.
	var d = 1. if left else -1.
	var start = Vector3(-.39 * d, -.29, .46) if left else Vector3(-.032, -.33, .365)
	var wrist = Vector3(-.112 * d, -.064, .109) if left else Vector3(.022, -.077, .094)
	var axis = (wrist - start).normalized()
	var right = Vector3.UP.cross(axis).normalized()
	var basis = Basis(right, axis, right.cross(axis))
	tube(start, wrist, .145, "rubber", root, false)
	for i in 11:
		var t = i / 10.
		var c = start.lerp(wrist, t)
		var radius = .186 - .056 * t
		part(
			"e",
			c,
			Vector3(radius, .129, radius * .95),
			"orange" if i % 3 != 1 else "maroon",
			basis * Basis(UP, t * .5),
			false,
			root
		)
		if i < 7:
			piece(root, c + basis.z * radius * .44, Vector3(.026, .117, .019), "orange", basis)
	for f in [
		[.58, .61, .19, "gunmetal"],
		[.65, .72, .18, "bone"],
		[.78, .93, .171, "rubber"],
		[.84, .91, .18, "alloy"],
		[.95, .985, .161, "wire"]
	]:
		tube(start.lerp(wrist, f[0]), start.lerp(wrist, f[1]), f[2], f[3], root, false)
	piece(root, wrist - UP * .012, Vector3(.136, .117, .167), "rubber", Vector3(.31, 0, .16 * d))
	piece(root, wrist + UP * .024, Vector3(.112, .06, .127), "gunmetal", Vector3(.31, 0, .16 * d))
	piece(root, wrist + UP * .056, Vector3(.08, .018, .087), "titanium", Vector3(.31, 0, .16 * d))
	piece(root, wrist + UP * .068, Vector3(.063, .009, .06), "obsidian", Vector3(.31, 0, .16 * d))
	for j in 3:
		piece(
			root,
			wrist + Vector3((j - 1) * .017, .074 + (j - 1) * .002, -.003),
			Vector3(.01, .006, .042),
			"cyan",
			Vector3(.31, 0, .16 * d)
		)
	if left:
		bead(root, Vector3(-.036, -.05, .012), Vector3(.161, .097, .175), "rubber", Vector3(.2, 0, .32))
		for i in 4:
			var z = -.042 + i * .032
			var q = Vector3(-.063, -.034, z)
			var b = Vector3(.046, -.015, z - .012)
			tube(q, b, .034, "wire", root, false)
			tube(b, b + Vector3(.013, .034, -.002), .033, "rubber", root, false)
			bead(root, b, Vector3.ONE * .037, "alloy")
		var thumb = Vector3(-.096, .023, -.051)
		tube(Vector3(-.107, -.026, .047), thumb, .052, "rubber", root, false)
		bead(root, thumb, Vector3(.053, .048, .079), "gunmetal", Vector3(.48, 0., 0.))
		piece(root, thumb + Vector3(-.026, .003, .006), Vector3(.009, .023, .051), "alloy", Vector3(.48, 0., 0.))
	else:
		bead(root, Vector3(.02, -.044, -.012), Vector3(.098, .139, .137), "rubber")
		for i in 4:
			var q = Vector3(.041, -.086 + .028 * i, .004)
			tube(q, q + Vector3(-.019, 0., -.075), .035, "wire", root, false)
			bead(root, q, Vector3.ONE * .039, "alloy")
			tube(q + Vector3(-.019, 0., -.075), q + Vector3(-.069, -.007, -.071), .029, "rubber", root, false)


func construct(i, frame, carrier, core, emitter, cell):
	var light = hue[i]
	var skin = ["ivory", "safety", "carbon"][i]
	var trim = ["orange", "bone", "titanium"][i]
	var span = [.47, .405, .647][i]
	var thick = [.136, .164, .125][i]
	piece(frame, Vector3(0., -.025, -.164), Vector3(.136, .129, .627), "gunmetal")
	piece(frame, Vector3(0., -.109, .029), Vector3(.087, .224, .104), "rubber", Vector3(-.21, 0., 0.))
	piece(frame, Vector3(0., -.047, -span * .643), Vector3(.136, .091, span * .69), "alloy")
	piece(frame, Vector3(0., .021, .056), Vector3(thick + .021, .099, .219), skin)
	piece(frame, Vector3(0., .035, .142), Vector3(.151, .091, .071), "gunmetal")
	piece(frame, Vector3(0., .032, .177), Vector3(.116, .075, .022), "titanium")
	piece(frame, Vector3(0., .032, .191), Vector3(.105, .064, .018), "obsidian")
	var glyph = label("32", Vector3(-.009, .032, .201), .043, FLASHES[i], Vector3.ZERO, kit.BOLD, frame, true)
	ammo_labels.append(glyph)
	for n in 5:
		box(
			Vector3(.037, .012 + n * .009, .2015),
			Vector3(.009, .005, .003),
			light if n != 4 else trim,
			Vector3.ZERO,
			false,
			frame
		)
	piece(frame, Vector3(0., -.031, .151), Vector3(.117, .049, .085), "rubber")
	for side in [-1, 1]:
		var outer = thick * .5
		piece(frame, Vector3((outer + .003) * side, .004, -.076), Vector3(.036, .121, .289), skin)
		piece(
			frame,
			Vector3((outer + .011) * side, .005, -.181),
			Vector3(.035, .119, .049),
			trim,
			Vector3(.23, 0., 0.)
		)
		piece(frame, Vector3((outer + .018) * side, -.026, -.071), Vector3(.016, .036, .192), "gunmetal")
		box(
			Vector3((outer + .028) * side, -.026, -.073),
			Vector3(.008, .011, .136),
			light,
			Vector3.ZERO,
			false,
			frame
		)
		for n in 5:
			piece(
				frame,
				Vector3((outer + .023) * side, .038, -.14 + n * .0155),
				Vector3(.008, .028, .009),
				"iron",
				Vector3(.38, 0., 0.)
			)
		for z in [.043, -.148]:
			tube(
				Vector3((outer + .018) * side, .038, z),
				Vector3((outer + .026) * side, .038, z),
				.014,
				"gunmetal",
				frame,
				false,
				"t"
			)
			tube(
				Vector3((outer + .026) * side, .038, z),
				Vector3((outer + .028) * side, .038, z),
				.007,
				"titanium",
				frame,
				false,
				"t"
			)
		for n in 3:
			piece(frame, Vector3(.048 * side, .070, .126 + n * .011), Vector3(.024, .006, .006), "wire")
		label(
			["A R C  /  09", "RIFT  /  4", "V - 17"][i],
			Vector3((outer + .023) * side, .011, -.029),
			.013,
			"242e32" if i != 2 else "e2edff",
			Vector3(0, PI * .5 * side, 0.),
			kit.MONO,
			frame
		)
		piece(frame, Vector3(.056 * side, -.077, -.208), Vector3(.024, .041, .188), "titanium")
	for j in 10:
		piece(frame, Vector3(0., .072, -.157 + j * .016), Vector3(.085, .017, .011), "alloy")
	piece(carrier, Vector3(0., .084, .049), Vector3(.102, .038, .117), "wire")
	for s in [-1, 1]:
		piece(carrier, Vector3(.046 * s, .091, .048), Vector3(.016, .021, .1), trim)
		piece(carrier, Vector3(.046 * s, .091, .1), Vector3(.008, .007, .006), light)
	if i != 2:
		# Open frame holographic sight.
		for s in [-1, 1]:
			piece(
				carrier,
				Vector3(.046 * s, .129, .027),
				Vector3(.012, .073, .04),
				"gunmetal",
				Vector3(0, 0, .14 * s)
			)
			piece(
				carrier,
				Vector3(.044 * s, .136, .047),
				Vector3(.005, .02, .004),
				"titanium",
				Vector3(0, 0, .14 * s)
			)
			piece(
				carrier, Vector3(.033 * s, .165, .027), Vector3(.027, .012, .04), "alloy", Vector3(0, 0, -.56 * s)
			)
		piece(carrier, Vector3(0., .171, .027), Vector3(.049, .009, .04), "alloy")
	else:
		for q in [
			[-.276, .124, .01],
			[-.29, .139, .19],
			[-.169, .161, .039],
			[-.033, .142, .182],
			[.105, .154, .035],
			[.135, .153, .022]
		]:
			coil(carrier, q[0], q[0] + q[2], q[1], "gunmetal", 0., .143)
		coil(carrier, .15, .162, .127, "alloy", 0., .143)
		coil(carrier, .162, .166, .11, "obsidian", 0., .143)
		hoop(carrier, Vector3(0., .143, .167), .102, light, .5)
		for j in 5:
			coil(carrier, .04 + j * .018, .048 + j * .018, .157, "titanium", 0., .143)
		tube(Vector3(0., .19, -.024), Vector3(0., .231, -.024), .059, "titanium", carrier, false)
		tube(Vector3(-.058, .149, -.014), Vector3(-.098, .149, -.014), .063, "gunmetal", carrier, false)
	coil(cell, -.313, -.203, .124, "titanium", 0., .013)
	coil(cell, -.29, -.217, .133, light, 0., .013)
	for j in 6:
		var basis = Basis(Z, j * PI / 3.)
		piece(cell, basis.x * .066 + Vector3(0, .013, -.256), Vector3(.015, .023, .112), "gunmetal", basis)
	piece(cell, Vector3(0, -.079, -.226), Vector3(.103, .115, .107), "gunmetal", Vector3(.22, 0., 0.))
	piece(cell, Vector3(0, -.128, -.24), Vector3(.117, .045, .119), trim, Vector3(.22, 0., 0.))
	var length = -emitter.position.z
	coil(core, -length, -.31, .082 if i != 1 else .133, "alloy")
	coil(core, -length + .011, -.323, .089 if i != 1 else .14, light)
	for j in 4 if i == 0 else 6:
		var basis = Basis(Z, j * PI2 / (4 if i == 0 else 6) + PI * .25)
		piece(
			core,
			basis.x * (.053 if i != 1 else .078) + Vector3(0., 0., -(length + .31) * .5),
			Vector3(.027, .036, length - .288),
			"gunmetal",
			basis
		)
	for j in 4:
		var z = -length + .027 * j
		coil(carrier, z, z + .018, thick + .007 if j % 2 == 0 else thick - .009, "gunmetal" if j != 2 else trim)
	for s in [-1, 1]:
		piece(carrier, Vector3(.069 * s, .015, -span + .01), Vector3(.045, .093, span - .192), skin)
		piece(
			carrier,
			Vector3(.049 * s, .064, -span + .054),
			Vector3(.059, .031, span - .173),
			skin,
			Vector3(0., 0., -.241 * s)
		)
		piece(carrier, Vector3(.044 * s, .069, -span - .012), Vector3(.048, .027, .036), trim)
		for j in range(6):
			piece(
				carrier,
				Vector3(.072 * s, .063, -span + .09 - j * .025),
				Vector3(.017, .015, .012),
				"gunmetal",
				Vector3(0., 0., -.241 * s)
			)
		if i == 1:
			piece(carrier, Vector3(s * .093, -.027, -.368), Vector3(.065, .11, .252), "maroon")
			for n in 5:
				piece(
					carrier,
					Vector3(s * .111, -.003, -.473 + n * .039),
					Vector3(.045, .095, .023),
					"alloy",
					Vector3(.26, 0., 0.)
				)
		if i == 2:
			coil(carrier, -.781, -.359, .034, "titanium", .056 * s, .046)
			coil(carrier, -.611, -.504, .039, light, .056 * s, .046)
	hoop(carrier, Vector3(0., 0., -length + .029), thick + .011, light)
	for j in 2:
		bead(
			emitter,
			Vector3(0., 0., -.062 * j),
			Vector3(.128 - .052 * j, .128 - .052 * j, .153),
			light if j == 0 else "whitehot"
		)


func select(id):
	for i in 3:
		chassis[i].visible = i == id
	active = id
	crossfade = 1.
	aim = 0.
	last_shots = -1
	barrel_fx.light_color = Color(FLASHES[id])
	flash = 0.


func counter():
	parry_phase = 1.


func trigger():
	recoil = min(recoil + RISE[active], 4.)
	flash = 1.
	pump = 1.
	cycle += .45


func muzzle():
	return dispensers[active].global_position


func tick(dt, move_speed, strafe, air_y, zoom, vent, shots, bob, shake, stride, boost):
	clock += dt
	var f = 1. - exp(-17. * dt)
	aim = lerp(aim, 1. if zoom and vent <= 0 and crossfade < .28 else 0., f)
	crossfade = max(0., crossfade - dt * 5.54)
	recoil = move_toward(recoil, 0., dt * (7.6 + recoil * 7.5))
	pump = max(0., pump - dt * (5.5 if active == 1 else 9.3))
	flash = max(0., flash - dt * 18.)
	plunge = lerp(plunge, clamp(air_y, -11., 11.), f * .52)
	sway = sway.lerp(sway_goal.limit_length(1.2), f * .78)
	sway_goal = sway_goal.lerp(Vector2.ZERO, f * .72)
	var a = active
	var moving = move_speed * stride * (1. - aim * .82)
	var swing = Vector3(sin(bob) * .021, abs(cos(bob)) * .021 - .011, cos(bob) * .014) * moving
	var lean = Vector3(-sway.x * .029, -sway.y * .021 + plunge * .0021 - shake * .01, 0.) * (1. - aim * .91)
	var offset = HIP[a].lerp(ADS[a], aim) + swing + lean
	var reload_pose = sin(PI * clamp(vent * 1.28, 0., 1.))
	var reset = sin(PI * clamp((vent - .1) * 1.25, 0., 1.))
	offset += Vector3(-.032, -.043, .043) * reset
	offset += Vector3(.024, -.31, .06) * crossfade
	offset += Vector3(0., -.045, .055) * boost
	offset += Vector3(0., .008, .044) * recoil
	offset.y += sin(clock * 2.48) * .0034 * (1. - aim)
	position = offset * scale_factor
	rotation = Vector3(
		recoil * .051 - boost * .33 - crossfade * .62 + plunge * .003 + .243 * reset,
		.083 * (1. - aim) + .297 * reset + .053 * sway.x * (1. - aim),
		-.054 * strafe - .71 * reset + .034 * sway.x
	)
	left_hand.position = (
		Vector3(-.007, -.063, [-.374, -.336, -.416][a]) + Vector3(-.064, -.198, .159) * reload_pose
	)
	left_hand.rotation = Vector3(-.38 * reload_pose, 0., -.36 * reload_pose)
	if parry_phase > 0.:
		parry_phase = max(.0, parry_phase - dt * 1.81)
		var thrust = sin(parry_phase * PI)
		left_hand.position += Vector3(-.109, .134, -.132) * thrust
		left_hand.rotation += Vector3(.64, .21, -.31) * thrust
		position += Vector3(.089, -.038, .04) * thrust * scale_factor
		rotation.z -= .33 * thrust
		focus_field.scale = Vector3.ONE * max(.006, thrust)
		focus_field.rotation.z = clock * 11.
		focus_field.visible = parry_phase > .0
	right_hand.position = Vector3(0., -.082, .055)
	lenses[a].position.z = pump * .034
	spools[a].rotation.z = cycle + clock * (2.94 if overload > .0 else .23) + reload_pose * PI
	pods[a].position.y = -.163 * reload_pose
	pods[a].rotation.x = -.27 * reload_pose
	dispensers[a].visible = flash > .037
	dispensers[a].scale = Vector3.ONE * max(.001, flash * 1.42)
	barrel_fx.position = dispensers[a].position - Z * .13
	barrel_fx.light_energy = flash * .36
	if last_shots != shots:
		ammo_labels[a].text = "%02d" % shots
		ammo_labels[a].modulate = Color("ff6841") if shots < 4 else Color(FLASHES[a])
		last_shots = shots
