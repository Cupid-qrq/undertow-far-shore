extends "res://src/fabric.gd"
# Positions are sampled on simulation time, with two samples around a penalty.
# An interpolated diver never influences collision, timing or gate state.
const WIDTH = 6
const RATE = 15
const LIMIT = 180000
const PHASE = preload("res://shaders/ghost.gdshader")
var past = PackedFloat32Array()
var live = PackedFloat32Array()
var splits = PackedInt32Array()
var step = 0
var last_sample = -1.
var record_ms = 0
var limbs = []
var body
var node
var replay_on = true


func install(bank):
	kit = bank
	for row in [["memory", "69caff", .53], ["silk", "b5eeff", .89]]:
		var mat = ShaderMaterial.new()
		mat.shader = PHASE
		mat.set_shader_parameter("color", Color(row[1]))
		mat.set_shader_parameter("density", row[2])
		kit.palette[row[0]] = mat
	node = at(self)
	body = at(node, Vector3.UP * .952)
	part("s", Vector3(0., .318, 0.), Vector3(.482, .723, .33), "memory", Vector3(.0, .0, .0), false, body)
	bevel(Vector3(.0, .338, .156), Vector3(.331, .441, .168), "memory", Vector3(.0, .0, .0), false, body)
	bevel(Vector3(.0, .38, .237), Vector3(.199, .027, .023), "silk", Vector3.ZERO, false, body)
	bevel(Vector3(.0, .276, .236), Vector3(.053, .161, .018), "silk", Vector3.ZERO, false, body)
	part("s", Vector3(0., .763, -.046), Vector3(.274, .319, .319), "memory", Vector3.ZERO, false, body)
	bevel(Vector3(0., .785, -.132), Vector3(.283, .126, .234), "silk", Vector3.ZERO, false, body)
	for s in [-1., 1.]:
		var arm = at(body, Vector3(s * .244, .538, .0))
		var fore = at(arm, Vector3(0., -.306, 0.))
		var leg = at(node, Vector3(s * .119, .933, .0))
		var shin = at(leg, Vector3(0., -.433, 0.))
		limbs.append([arm, fore, leg, shin, s])
		for section in [[arm, .306, .142], [fore, .275, .119], [leg, .433, .176], [shin, .421, .146]]:
			var root = section[0]
			var p = section[1]
			tube(Vector3.ZERO, Vector3.DOWN * p, section[2], "memory", root, false)
			part("s", Vector3.DOWN * p, Vector3.ONE * section[2], "memory", Vector3.ZERO, false, root)
		tube(Vector3.DOWN * .125, Vector3.DOWN * .179, .159, "silk", arm, false)
		tube(Vector3.DOWN * .29, Vector3.DOWN * .351, .156, "silk", shin, false)
		bevel(Vector3(.0, -.423, -.073), Vector3(.164, .131, .281), "memory", Vector3.ZERO, false, shin)
	flush()
	node.visible = false


func reset():
	live = PackedFloat32Array()
	node.visible = false
	step = 0
	last_sample = -1.


func capture(pilot, t, force = false):
	if live.size() >= LIMIT or not force and t - last_sample < 1. / RATE - .0004:
		return
	var p = pilot.position
	var gait = fposmod(pilot.stride, TAU) if pilot.is_on_floor() else -1.
	if pilot.crouch > .4 or pilot.slide > .0:
		gait = -2.
	live.append_array(PackedFloat32Array([t, p.x, p.y, p.z, pilot.yaw, gait]))
	last_sample = t


func follow(t):
	node.visible = false
	if not replay_on or past.size() < WIDTH * 2 or t > past[past.size() - WIDTH] or t <= .0:
		return
	while step + WIDTH * 2 < past.size() and t > past[step + WIDTH]:
		step += WIDTH
	var b = step + WIDTH
	var k = clamp((t - past[step]) / max(.0001, past[b] - past[step]), .0, 1.)
	var pos = Vector3(past[step + 1], past[step + 2], past[step + 3])
	var to = Vector3(past[b + 1], past[b + 2], past[b + 3])
	if pos.distance_squared_to(to) > 16.:
		return
	node.position = pos.lerp(to, k)
	node.rotation.y = lerp_angle(past[step + 4], past[b + 4], k)
	var gait = past[step + 5]
	var lift = gait == -1.
	var low = gait == -2.
	var sway = sin(lerp_angle(gait, past[b + 5], k))
	if lift or low:
		sway = .81
	var h = .484 if low else .933
	body.position.y = h + .019
	body.rotation = Vector3(-.42 if low else -.212, .174 * sway, .036 * sway)
	for pair in limbs:
		var s = pair[4]
		pair[0].rotation = Vector3(-.742 * s * sway - .02, .0, .167 * s)
		pair[1].rotation.x = 1.15
		pair[2].position.y = h
		pair[2].rotation.x = .82 * s * sway + .24 + (.47 if lift else 1.08 if low else .0)
		pair[3].rotation.x = -.23 - .91 * max(.0, -s * sway) - (.42 if lift else .826 if low else .0)
	node.visible = true


func read_run(path, expected):
	if path == "" or not FileAccess.file_exists(path):
		return
	var file = FileAccess.open(path, FileAccess.READ)
	if not file or file.get_length() > 1048576 or file.get_length() < 44:
		return
	if file.get_32() != 0x55543037 or file.get_32() != 1:
		return
	var ms = file.get_32()
	var count = file.get_32()
	if ms != expected or count < WIDTH * 2 or count % WIDTH != 0 or count > LIMIT:
		return
	if file.get_length() != 16 + 4 * (18 + count):
		return
	var previous = file.get_buffer(72).to_int32_array()
	var data = file.get_buffer(count * 4).to_float32_array()
	if previous.size() != 18 or previous[-1] != ms or not is_finite(data[count - WIDTH]):
		return
	if abs(data[count - WIDTH] * 1000. - ms) > 5.:
		return
	for k in count:
		if not is_finite(data[k]) or abs(data[k]) > 10000.:
			return
		if k >= WIDTH and k % WIDTH == 0 and data[k] < data[k - WIDTH]:
			return
	past = data
	splits = previous
	record_ms = ms


func replace_best(path, split_times):
	past = live.duplicate()
	splits = split_times.duplicate()
	record_ms = splits[-1]
	if path == "":
		return true
	var f = FileAccess.open(path, FileAccess.WRITE)
	if not f:
		return false
	f.store_32(0x55543037)
	f.store_32(1)
	f.store_32(record_ms)
	f.store_32(past.size())
	f.store_buffer(splits.to_byte_array())
	f.store_buffer(past.to_byte_array())
	f.flush()
	var ok = f.get_error() == OK
	f.close()
	return ok
