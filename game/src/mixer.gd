extends Node
var streams = {}
var players = []
var spatial = []
var lanes = {}
var radio
var playback
var preview
var night
var night_index = 0
var coda
var config
var idx = 0
var last_fx = {}
var enabled = true
var paused = false


func init(settings):
	config = settings
	for i in 28:
		var p = AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	for i in 27:
		var q = AudioStreamPlayer3D.new()
		add_child(q)
		q.max_distance = 55.
		q.unit_size = 7.82
		q.max_db = 0.
		q.attenuation_filter_cutoff_hz = 8900
		spatial.append(q)
	coda = AudioStreamPlayer.new()
	add_child(coda)
	playback = AudioStreamPlayer.new()
	add_child(playback)
	radio = AudioStreamPlayer.new()
	add_child(radio)
	preview = AudioStreamPlayer.new()
	add_child(preview)
	for key in ["theme", "ocean", "room", "drift", "drive", "polar"]:
		var m = AudioStreamPlayer.new()
		add_child(m)
		m.volume_db = -74.
		m.stream = clip(key)
		m.stream.loop = true
		lanes[key] = m
	if enabled:
		lanes.theme.play()
		lanes.ocean.play()
		lanes.room.play()
	night = AudioEffectCompressor.new()
	night.threshold = -15.75
	night.ratio = 2.18
	night.attack_us = 2700.
	night.release_ms = 153.
	night.gain = 3.3
	night_index = AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, night)
	var limit = AudioEffectLimiter.new()
	limit.ceiling_db = -.56
	limit.threshold_db = -1.
	AudioServer.add_bus_effect(0, limit)
	apply()


func clip(id):
	if not streams.has(id):
		streams[id] = load("res://audio/%s.ogg" % id)
	return streams[id]


func apply():
	AudioServer.set_bus_volume_db(0, db(config.master))
	var mode = config.get("mix", 0)
	AudioServer.set_bus_effect_enabled(0, night_index, mode == 2)
	radio.volume_db = [-.85, .5, .33][mode] + db(config.voices)
	playback.volume_db = radio.volume_db
	preview.volume_db = radio.volume_db


func talking():
	return config.voices > .001 and ((radio.playing and not radio.stream_paused) or (playback.playing and not playback.stream_paused) or preview.playing)


func preview_line(id):
	preview.stop()
	preview.stream = clip("vo_" + id)
	if enabled and config.voices > .001:
		preview.play()


func cancel_preview():
	preview.stop()
	preview.stream = null


func world_gain():
	var mode = config.get("mix", 0)
	return [1., .93, .69][mode] * ([.75, .50, .61][mode] if talking() else 1.)


func db(gain):
	return linear_to_db(max(.0001, float(gain)))


func one(id, vol = .0, rate = 1.):
	if not enabled:
		return
	var p = players[idx % players.size()]
	idx += 1
	p.stream = clip(id)
	var gain = -7.1
	if id in ["hover", "step1", "step2"]:
		gain = -14.
	elif id in ["hit", "critical", "break", "prime", "click", "jump"]:
		gain = -11.1
	elif id in ["arc", "rift", "vanta"]:
		gain = -6.
	p.volume_db = gain + vol + db(config.fx * world_gain())
	p.pitch_scale = rate
	p.play()


func at(id, pos, vol = .0, rate = 1.):
	if not enabled:
		return
	if id == "pulse":
		var now = Time.get_ticks_msec()
		if now - last_fx.get("pulse", 0) < 74:
			return
		last_fx.pulse = now
	var p = spatial[idx % spatial.size()]
	idx += 1
	p.stream = clip(id)
	p.global_position = pos
	p.volume_db = -5. + vol + db(config.fx * world_gain())
	p.pitch_scale = rate
	p.play()


func begin():
	if not enabled:
		return
	for key in ["drift", "drive"]:
		lanes[key].play()
	paused = false


func run_score():
	if enabled:
		lanes.polar.play()


func voice(id):
	radio.stream = clip("vo_" + id)
	radio.pitch_scale = 1.
	if enabled:
		radio.play()
	return radio.stream.get_length()


func play_log(id):
	playback.stream = clip("vo_log%d" % id)
	playback.play()


func harbor():
	if enabled:
		coda.stream = clip("coda")
		coda.volume_db = -80.
		coda.play()


func stop_voice():
	radio.stop()
	coda.stop()


func update(dt, state, world):
	var in_world = world != null and world.pilot != null
	var menu = not in_world
	var hush = in_world and state != "play"
	if hush != paused:
		paused = hush
		radio.stream_paused = hush
		coda.stream_paused = hush
		for p in spatial:
			if p.playing:
				p.stream_paused = hush
	var speaking = talking()
	var combat = 0.
	var indoor = 0.
	var ending = false
	if in_world:
		combat = clamp(world.foes.size() * .19 + .34, 0., 1.) if world.foes.size() > 0 else .0
		if world.boss_unit:
			combat = 1.
		if world.racing:
			combat = .91 if world.active else .16
		if world.pilot.surge > 0.:
			combat *= .55
		var z = world.pilot.position.z
		indoor = smoothstep(19., 29., -z) * (1. - smoothstep(77., 85., -z))
		ending = world.mode == world.RETURN
		if world.racing:
			indoor = .61 if world.current_leg == 1 else 0.
		if world.immersed:
			indoor = .89
	var fade_quiet = (.42 if hush else 1.) * ([.51,.30,.43][config.get("mix", 0)] if speaking else 1.)
	var fx_gain = config.fx * fade_quiet
	var music_gain = config.music * fade_quiet
	var returning = ending and world.cove != null and world.cove.visible
	if returning:
		coda.volume_db = db(.55 * music_gain)
	var vols = {
		"theme": .328 * music_gain if menu else 0.,
		"ocean": .152 * fx_gain * (1. - indoor * .95),
		"room": .123 * fx_gain * indoor,
		"drift": music_gain * (.241 if not ending else .42) if in_world else 0.,
		"drive": music_gain * combat * .39,
		"polar": .0
	}
	if in_world and world.racing:
		vols.drive = .0
		vols.drift = .17 * music_gain if not world.active else .0
		vols.polar = .402 * music_gain if world.active else .0
	if returning:
		vols.drift = .0
		vols.ocean = .263 * fx_gain
	for key in lanes:
		var p = lanes[key]
		var value = vols[key]
		var speed = 1.74 if key == "drive" else (5.6 if speaking else 2.55)
		p.volume_db = db(lerp(db_to_linear(p.volume_db), value, 1. - exp(-dt * speed)))


func release():
	enabled = false
	for p in players + spatial + lanes.values() + [radio, playback, preview, coda]:
		p.stream_paused = false
		p.stop()
		p.stream = null
	streams.clear()
