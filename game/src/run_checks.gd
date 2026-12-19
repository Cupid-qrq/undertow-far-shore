extends Node
# Test the same timed gates with a runner driven entirely by player commands.
var harness
var app
var latest_gate = 0
var run_style = 0
var launched = false
var second = false
var dashed = 0
var liftoff = .0
var driving = false
var lap = 0
var seen = false
var tour = false
var film = false
var featured = false
var previous = []
var trigger_missed = false
var complete = false
var sampling = false
var last_frame = 0
var timings = []


func setup(a, h):
	app = a
	harness = h
	tour = app.flags.has("tour")
	film = app.flags.has("movie")
	sampling = app.flags.has("benchmark")
	featured = tour or film or sampling
	if app.flags.has("boost"):
		run_style = 1
	if app.flags.has("clean"):
		run_style = 2
	app.profile_path = h.result_dir.path_join("night-test.cfg")
	start.call_deferred()


func start():
	if tour:
		app.ui.selection = 2
		await harness.shot("night_menu", 35)
	app.savepoint = {
		"zone": 1,
		"difficulty": 1,
		"mods": [0],
		"logs": [0],
		"kills": 11,
		"critical": 4,
		"score": 1345,
		"shots": 48,
		"hits": 34,
		"chain": 3,
		"attempts": 0,
		"time": 64.,
		"damage": 17.
	}
	app.command("track")
	while app.state == "loading":
		await get_tree().process_frame
	harness.expect("independent start", app.world.racing and not app.world.active)
	var w = app.world
	if tour:
		await harness.shot("night_start", 72)
		for j in [2, 5, 7, 11, 13, 15, 17]:
			w.next_gate = j + 1
			w.site.highlight(j + 1)
			w.pilot.position = w.Track.ROUTE[j] + Vector3.UP * .14
			w.pilot.aim_at(w.Track.ROUTE[j + 1] + Vector3.UP * (5. if j != 5 else 6.4))
			w.pilot.rotation.y = w.pilot.yaw
			w.update_route()
			w.begin_timer()
			w.step_ticks = round(2.7 * j * 120.)
			await harness.shot("night_%02d" % j, 25)
		w.pilot.aim_at(w.site.skyline + Vector3.UP * 42.)
		await harness.shot("night_core", 34)
		w.retry()
		tour = false
		run_style = 1
	if sampling:
		await harness.pause_frames(166)
		run_style = 1
	if film:
		await harness.pause_frames(178)
		run_style = 1
	if run_style == 0:
		await harness.pause_frames(18)
		harness.expect("timer waits", not w.active and w.seconds == .0)
		harness.key(KEY_G)
		harness.expect("toggle ghost", not w.pace.replay_on)
		harness.key(KEY_G)
		harness.key(KEY_E)
		await harness.pause_frames(6)
		harness.expect("no penalty before motion", w.penalty == .0)
	driving = true


func drive(cmd, dt):
	if tour or not driving or complete:
		return
	var w = app.world
	var p = w.pilot
	var i = w.next_gate
	var target = w.Track.ROUTE[i]
	var previous_gate = w.Track.ROUTE[i - 1]
	var gap = (target - p.position) * Vector3(1, 0, 1)
	var back = (p.position - previous_gate) * Vector3(1, 0, 1)
	var dir = gap.normalized()
	var port = w.site.ports[i - 1]
	if latest_gate != i:
		latest_gate = i
		launched = false
		second = false
		dashed = 0
		liftoff = .0
		print(
			"GATE ",
			i,
			" pos=",
			p.position,
			" time=",
			w.clock_ms(),
			" missed=",
			w.misses,
			" recall=",
			w.attempts,
			" y=",
			p.velocity.y
		)
	if w.pace.node.visible:
		seen = true
	if featured:
		var line = port.dir
		var turn = 1. - smoothstep(1., 7., gap.length())
		line = line.lerp(w.site.route_dir(i), .592 * turn).normalized()
		var bias = clamp((target.y + 2.26 - p.camera.global_position.y) / max(13., gap.length()), -.22, .174)
		var goal = atan2(-line.x, -line.z)
		if port.lock and gap.length() > 11. and not i in [5, 11, 17]:
			var dir_to = (port.orb.global_position - p.camera.global_position).normalized()
			bias = asin(dir_to.y)
			goal = atan2(-dir_to.x, -dir_to.z)
		p.yaw = lerp_angle(p.yaw, goal, 1. - exp(-14. * dt))
		p.pitch = lerp(p.pitch, bias, 1. - exp(-12. * dt))
	else:
		p.aim_at(port.orb.global_position if port.lock else target + Vector3.UP * 1.7)
	var steering = dir.rotated(Vector3.UP, -p.yaw)
	cmd.move = Vector2(steering.x, steering.z).normalized()
	var clean = run_style == 2
	var speed = run_style == 1 or lap > 0
	if port.lock:
		if not clean and not speed and i == 3:
			pass
		elif i in [5, 11, 17] and gap.length() < 5.6:
			cmd.parry = true
		elif not i in [5, 11, 17] and gap.length() > 13. and p.shot_lock <= .0:
			cmd.shoot = (
				not featured
				or (
					(-p.camera.global_basis.z).dot(
						(port.orb.global_position - p.camera.global_position).normalized()
					)
					> .99915
				)
			)
	if not speed and not clean and i == 2 and not trigger_missed:
		# Run into the first long gap without jumping.
		if w.attempts == 0:
			return
		trigger_missed = true
		launched = false
	if speed and p.dash_count == 2 and back.length() > 1.3 and back.length() < 2.77 and dashed == 0:
		cmd.dash = true
		dashed = 1
		cmd.jump = true
		launched = true
	if not launched and p.is_on_floor() and back.length() >= 6.85 and gap.length() > 9.:
		cmd.jump = true
		launched = true
	if launched:
		liftoff += dt
		if speed and dashed == 1 and liftoff > .22 and gap.length() > 7.21:
			cmd.dash = true
			dashed = 2
		if liftoff > (.447 if speed else .384) and not second:
			second = true
			cmd.jump = true
	if w.attempts > 2 or w.clock_time() > 97.:
		print("RUN BLOCKED ", i, " ", p.position, " next ", target, " velocity ", p.velocity)
		app.quit_clean(2)


func frame():
	if tour or complete or not driving:
		return
	var w = app.world
	if sampling and w.active:
		var now = Time.get_ticks_usec()
		if last_frame != 0:
			timings.append((now - last_frame) * .001)
		last_frame = now
	if app.state == "time_result":
		if sampling and not timings.is_empty():
			timings.sort()
			var mean = float(timings.reduce(func(a, b): return a + b, 0.)) / timings.size()
			print(
				"NIGHT PERF samples=",
				timings.size(),
				" mean=",
				mean,
				" fps=",
				1000. / mean,
				" p95=",
				timings[int(timings.size() * .95)]
			)
		driving = false
		print(
			"RUN FINISH style=",
			run_style,
			" lap=",
			lap,
			" splits=",
			w.splits,
			" time_ms=",
			w.clock_ms(),
			" disables=",
			w.releases,
			" counters=",
			w.reflections,
			" faults=",
			w.misses,
			" recall=",
			w.attempts,
			" penalty=",
			w.penalty
		)
		harness.expect("all gates", w.splits.size() == 18 and app.records.run_ms > 0)
		harness.expect("timing ledger", abs(w.penalty - w.attempts * 2. - w.misses * 1.5) < .001)
		harness.expect("campaign retained", app.savepoint.zone == 1 and app.savepoint.score == 1345)
		if run_style == 0 and lap == 0:
			harness.expect("recovery path", w.attempts == 1 and w.misses == 1)
			previous = [w.clock_ms(), w.pace.past.size()]
			lap += 1
			app.command("home")
			await harness.pause_frames(4)
			app.records.run_ms = 0
			app.read_profile()
			app.command("track")
			while app.state == "loading":
				await get_tree().process_frame
			w = app.world
			harness.expect(
				"stored best",
				(
					app.records.run_ms == previous[0]
					and w.pace.past.size() == previous[1]
					and w.pace.splits.size() == 18
				)
			)
			driving = true
			return
		if run_style == 0:
			harness.expect("ghost playback", seen and w.difference_valid)
			harness.expect("improved run", w.is_personal_best and w.clock_ms() < previous[0])
		harness.expect("all six released", w.releases == 6 and w.misses == 0 and w.attempts == 0)
		harness.expect("close counter", w.reflections > 0)
		if featured and not film and not sampling:
			await harness.shot("night_result", 25)
		if film:
			await harness.pause_frames(175)
		complete = true
		print("NIGHT ", harness.audit_checks, " errors=", harness.errors)
		app.quit_clean(0 if harness.errors == 0 else 1)
