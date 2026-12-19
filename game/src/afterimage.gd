extends "res://src/pace.gd"
# Store the last 4.5 s of the diver's pose and emission timing. During a
# surge the afterimage traverses those positions, discharging against live
# machines. It cannot see through cover or retain a reference to a dead drone.
const HISTORY = 4.5
var impulses = []
var queued = []
var delay = 0.
var launched = 0
var hits = 0
var emitting = false
var peak = .0


func clear():
	reset()
	past = PackedFloat32Array()
	impulses.clear()
	queued.clear()
	emitting = false
	visible = false
	peak = .0
	hits = 0
	launched = 0


func log_pulse(t, slot):
	impulses.append([t, slot])


func release(w):
	if live.size() < WIDTH * 2:
		return
	past = live.duplicate()
	step = 0
	visible = true
	emitting = true
	hits = 0
	launched = 0
	delay = w.seconds - past[0] - .0001
	queued = impulses.duplicate()
	var start = Vector3(past[1], past[2], past[3])
	w.fx.ring(start + Vector3.UP * .12, 1.57, "violet", .47)
	w.fx.shine(start + Vector3.UP, "cyan", 1.42, 3.)
	w.hint("战斗回声    /    重演刚才的行动", 1.81)


func record(w):
	var t = w.seconds
	if live.size() >= WIDTH and live[-WIDTH] < t - HISTORY:
		live = PackedFloat32Array()
	while live.size() > WIDTH and live[0] < t - HISTORY:
		live = live.slice(WIDTH)
	while not impulses.is_empty() and impulses.front()[0] < t - HISTORY:
		impulses.pop_front()
	capture(w.pilot, t)
	if not emitting:
		return
	var clock = t - delay
	if w.pilot.surge <= .0 or clock > past[-WIDTH] + .022:
		emitting = false
		visible = false
		node.visible = false
		queued.clear()
		return
	follow(clock)
	peak = max(.0, peak - .076)
	while not queued.is_empty() and queued.front()[0] <= clock:
		var pulse = queued.pop_front()
		if node.visible:
			discharge(w, pulse[1])
	if node.visible:
		projection(w)


func wrist():
	return limbs[1][1].global_position


func projection(w):
	limbs[1][0].rotation.x = 1.24 + peak * .34
	limbs[1][1].rotation.x = .49
	var q = wrist()
	w.fx.glint(q, .427 + peak * .74, "cyan")
	w.fx.stamp("o", "cyan", node.position + Vector3.UP * .055, Vector3(.94, .39, .94))
	if peak > .0:
		w.fx.stamp("s", "ice", q, Vector3.ONE * .163 * peak)


func discharge(w, slot):
	var source = wrist()
	var nearest = null
	var reach = 35.
	for d in w.foes:
		if not is_instance_valid(d) or d.gone or not d.active or d.shielded:
			continue
		var dist = source.distance_to(d.position)
		if dist < reach and w.trace(source, d.position).is_empty():
			nearest = d
			reach = dist
	launched += 1
	peak = 1.
	if not nearest:
		return
	var end = nearest.eye_pos()
	var amount = [7.5, 32., 45., 5.8, 5.4, 65.][slot] * w.pilot.power
	hits += 1
	w.fx.ray(source, end, .039, "cyan", .135)
	w.fx.spark(end, Vector3.UP, 3, "ice", .55)
	nearest.hit(amount, false, (end - source).normalized())
	w.popup(end, amount, false, nearest.id, true)
	if hits % 3 == 1:
		w.at_sound("hit", source, -8.)
