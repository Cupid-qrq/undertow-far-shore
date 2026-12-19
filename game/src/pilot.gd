extends CharacterBody3D
const Rig = preload("res://src/rig.gd")
const CAPACITY = [32, 8, 5]
const PERIOD = [.095, .59, .855]
const VENT = [1.17, 1.43, 1.57]
const WEAPONS = ["弧光", "裂潮", "远星"]
const SERIES = ["ARC   /   09", "RIFT   /   04", "VANTA   /   17"]
const BASE_DMG = [24., 16., 148.]
const SPEED = 8.8
const DASH_TIME = .174
const DASH_RESET = 1.33
const HALF = .402
var run
var rig
var camera: Camera3D
var body: CollisionShape3D
var lean = 0.
var crouch = 0.
var slide = 0.
var slide_lock = 0.
var stride = 0.
var kick = 0.
var shake = 0.
var sway = 0.
var land = 0.
var yaw = 0.
var pitch = 0.
var double_jump = true
var jump_buffer = 0.
var coyote = .12
var dash = 0.
var dash_cd = 0.
var dash_count = 2
var dash_dir = Vector3.ZERO
var shield = 60.
var health = 100.
var recovery = 0.
var grace = 0.
var zoom = false
var moving = 0.
var fall_safe = Vector3.ZERO
var ground_time = 0.
var rapid = 0.
var step_cd = .2
var ammo = [32, 8, 5]
var selected = 0
var shot_lock = 0.
var vent = 0.
var charge = 0.
var surge = 0.
var attack = false
var health_cap = 100.
var shield_cap = 60.
var accuracy = 0.
var power = 1.
var regen = 1.
var dash_rate = 1.
var vent_rate = 1.
var hand = 1.
var config
var local_time = 0.
var banks = CAPACITY
var cadence = PERIOD
var refill = VENT
var magnify = [50.,56.,26.]
var recoil_up = [.0091, .037, .045]
var recoil_shake = [.116, .33, .375]


func create_rig():
	return Rig.new()


func build(session, bank, settings):
	run = session
	config = settings
	body = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.height = 1.83
	capsule.radius = HALF
	body.shape = capsule
	body.position.y = .915
	add_child(body)
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = .33
	floor_constant_speed = true
	floor_max_angle = deg_to_rad(47.)
	camera = Camera3D.new()
	add_child(camera)
	camera.near = .011
	camera.far = 890.
	camera.current = true
	camera.fov = config.fov
	camera.position.y = 1.64
	rig = create_rig()
	camera.add_child(rig)
	rig.build(bank)
	rig.tick(.01, 0., 0., 0., false, 0., ammo[0], 0., 0., 0., 0.)


func restore(spawn, sector, upgrades):
	power = 1.
	regen = 1.
	dash_rate = 1.
	vent_rate = 1.
	shield_cap = 60.
	health_cap = 100.
	for u in upgrades:
		equip(u)
	shield = shield_cap
	health = health_cap
	velocity = Vector3.ZERO
	global_position = spawn
	fall_safe = spawn
	yaw = 0.
	pitch = [.089, .018, .157, .187][sector]
	camera.rotation = Vector3(pitch, 0., 0.)
	rotation = Vector3.ZERO
	charge = 0. if sector == 0 else 62.
	surge = 0.
	ammo = banks.duplicate()
	dash = 0.
	vent = 0.
	grace = 1.45
	dash_count = 2
	dash_cd = 0.
	slide = 0.
	crouch = 0.
	shot_lock = .18
	double_jump = true
	jump_buffer = .0
	coyote = .12
	ground_time = .0
	slide_lock = .0
	recovery = .0
	sway = .0
	lean = .0
	rapid = .0
	moving = .0
	body.shape.height = 1.83
	body.position.y = .915
	kick = 0.
	shake = 0.
	land = 0.
	zoom = false
	rig.crossfade = .65
	rig.aim = 0.
	rig.visible = true
	rig.recoil = 0.
	rig.parry_phase = .0
	rig.focus_field.visible = false
	rig.plunge = .0
	rig.sway = Vector2.ZERO
	rig.sway_goal = Vector2.ZERO


func equip(id):
	match id:
		0:
			power *= 1.21
		1:
			shield_cap += 35.
			shield = shield_cap
			regen *= 1.33
		2:
			dash_rate *= 1.46
			vent_rate *= 1.36


func look(motion):
	var sens = .00218 * config.sens
	if zoom:
		sens *= (.63 if selected != 2 else .31) * config.ads_sens
	yaw = wrapf(yaw - motion.x * sens, -PI, PI)
	pitch = clamp(pitch - motion.y * sens * (-1. if config.reverse else 1.), -1.455, 1.455)
	rig.sway_goal += motion * .0074 * config.sway
	rotation.y = yaw
	camera.rotation.x = pitch + kick


func aim_at(world_pos):
	var dir = (world_pos - camera.global_position).normalized()
	yaw = atan2(-dir.x, -dir.z)
	pitch = asin(clamp(dir.y, -1., 1.))


func pick(id):
	if id < 0 or id >= banks.size() or id == selected:
		return
	vent = 0.
	selected = id
	rig.select(id)
	shot_lock = max(.184, shot_lock * .49)
	run.sfx("switch", -.5)


func reload():
	if vent > 0 or ammo[selected] == banks[selected] or surge > 0:
		return
	vent = 1.
	run.sfx("vent", .0)


func energy(value):
	if surge > 0:
		return
	var prev = charge
	charge = min(100., charge + value)
	if prev < 100. and charge >= 100.:
		run.sfx("ready", .0)
		run.hint("潮汐已就绪    [ Q ]   扭转时间", 2.8)


func harm(amount, source, ignore_guard = false):
	if health <= 0.:
		return
	if not ignore_guard and (grace > 0 or dash > 0):
		return
	var damage = amount * ([.6, 1., 1.42][run.difficulty] if not ignore_guard else 1.)
	if surge > 0.:
		damage *= .35
	var pre = shield
	shield = max(0., shield - damage)
	health = max(0., health - max(damage - pre, 0.))
	shake = min(.85, .31 + damage * .018)
	recovery = 3.6
	grace = .153
	run.hurt(source, damage, pre > 0. and shield <= 0.)
	if health <= 0.:
		run.die()


func process_input(dt, cmd):
	local_time += dt
	grace = max(0., grace - dt)
	recovery = max(0., recovery - dt)
	if recovery <= 0.:
		shield = min(shield_cap, shield + dt * 16.5 * regen)
		if health < 35.:
			health = min(35., health + dt * 6.)
	surge = max(0., surge - dt)
	if cmd.pulse and charge >= 100.:
		surge = 5.75
		charge = 0.
		vent = 0.
		ammo = banks.duplicate()
		shield = shield_cap
		run.surge_start()
	if cmd.slot != -1:
		pick(cmd.slot)
	shot_lock = max(-.014, shot_lock - dt)
	if cmd.reload:
		reload()
	if vent > 0.:
		var was = vent
		vent = max(0., vent - dt / refill[selected] * vent_rate)
		if was > .324 and vent <= .324:
			ammo[selected] = banks[selected]
			run.sfx("latch", -2.)
	zoom = cmd.aim and vent <= 0. and dash <= 0. and slide <= .01 and rig.parry_phase < .23
	rig.overload = surge
	if run.immersed:
		swim(dt, cmd)
	else:
		move(dt, cmd)
	aim_camera(dt)
	rapid = max(0., rapid - dt * 2.17)
	if (cmd.shoot or cmd.tap) and shot_lock <= 0. and vent <= 0. and rig.crossfade < .23:
		if ammo[selected] <= 0:
			reload()
		else:
			if surge <= 0.:
				ammo[selected] -= 1
			var dir = -camera.global_basis.z
			accuracy = (1. - rig.aim) * (.003 + rapid * .011)
			if selected == 2:
				accuracy *= 1.37
			run.fire(camera.global_position, dir, selected, accuracy, rig.muzzle())
			rig.trigger()
			rapid = min(1., rapid + .318)
			kick = min(.069, kick + recoil_up[selected] * (.72 if zoom else 1.))
			shake = max(shake, recoil_shake[selected])
			shot_lock += cadence[selected] * (.759 if surge > 0. else 1.)
	if ammo[selected] <= 0 and shot_lock <= .037:
		reload()


func swim(dt, cmd):
	rotation.y = yaw
	var steer = Vector3(cmd.move.x, 0., cmd.move.y)
	var swim_dir = Basis.from_euler(Vector3(pitch, yaw, 0.)) * steer
	if cmd.get("rise", false) or cmd.jump:
		swim_dir.y += 1.
	if cmd.duck:
		swim_dir.y -= 1.
	# Movement uses the camera forward axis and optional vertical trim.
	swim_dir = swim_dir.limit_length()
	crouch = .0
	body.shape.height = 1.83
	body.position.y = .915
	slide = .0
	slide_lock = .0
	dash = max(.0, dash - dt)
	if dash_count < 2:
		dash_cd -= dt * dash_rate * 1.41
		if dash_cd <= .0:
			dash_count += 1
			dash_cd = DASH_RESET if dash_count < 2 else 0.
	if cmd.dash and dash_count > 0 and dash <= .0:
		dash_dir = swim_dir.normalized() if swim_dir.length() > .1 else -camera.global_basis.z
		dash = DASH_TIME
		grace = .24
		if dash_count == 2:
			dash_cd = DASH_RESET
		dash_count -= 1
		run.sfx("dash", -2., .73)
		run.dash_fx()
	if dash > 0.:
		velocity = dash_dir * 23.
	else:
		velocity = velocity.lerp(swim_dir * (7.21 if not zoom else 4.65), 1. - exp(-6.7 * dt))
	move_and_slide()
	stride += dt * 1.62
	lean = lerp(lean, steer.x, 1. - exp(-4. * dt))
	moving = min(1., velocity.length() * .121)
	land = sin(stride) * .051


func move(dt, cmd):
	rotation.y = yaw
	var floor_now = is_on_floor()
	var local = Vector3(cmd.move.x, 0., cmd.move.y).limit_length()
	var dir = basis * local
	var horizontal = Vector3(velocity.x, 0., velocity.z)
	var prev_y = velocity.y
	if floor_now:
		double_jump = true
		coyote = .095
		ground_time += dt
		if ground_time > .128 and safe_spot():
			fall_safe = position
	else:
		coyote = max(0., coyote - dt)
		ground_time = 0.
	if dash_count < 2:
		dash_cd -= dt * dash_rate
		if dash_cd <= 0.:
			dash_count += 1
			dash_cd = DASH_RESET if dash_count < 2 else 0.
	dash = max(0., dash - dt)
	slide = max(0., slide - dt)
	slide_lock = max(0., slide_lock - dt)
	if cmd.dash and dash <= 0. and dash_count > 0:
		dash_dir = dir.normalized() if dir.length_squared() > .02 else -basis.z
		dash = DASH_TIME
		slide = 0.
		if dash_count == 2:
			dash_cd = DASH_RESET
		dash_count -= 1
		velocity.y = clamp(velocity.y, 0., 4.)
		grace = max(grace, .23)
		run.sfx("dash", 1.)
		run.dash_fx()
	if cmd.slide and floor_now and horizontal.length() > 5. and slide_lock <= 0. and dash <= 0.:
		slide = .66
		slide_lock = 1.05
		horizontal = horizontal.normalized() * 15.75
		run.sfx("slide", -1.)
	if cmd.jump:
		jump_buffer = .115
	jump_buffer = max(0., jump_buffer - dt)
	if jump_buffer > 0. and (coyote > 0. or double_jump):
		var air = coyote <= 0.
		velocity.y = 8.73 if not air else 7.73
		if air:
			double_jump = false
		coyote = 0.
		slide = 0.
		jump_buffer = 0.
		run.sfx("jump2" if air else "jump", -1.)
		land = -.026
	if dash > 0.:
		horizontal = dash_dir * 28.
	elif slide > 0. and floor_now:
		horizontal = horizontal.move_toward(dir * SPEED * .85, dt * 13.6)
	else:
		var rate = 4.95 if zoom else sprint_speed()
		if cmd.duck and floor_now:
			rate = 3.83
		var accel = 61. if floor_now else 25.
		if horizontal.length() > SPEED * 1.51:
			accel = 119.
		if dir == Vector3.ZERO:
			accel = 52. if floor_now else 14.
		horizontal = horizontal.move_toward(dir * rate, dt * accel)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if dash <= 0.:
		velocity.y = max(-29., velocity.y - 22.4 * dt)
	move_and_slide()
	# Coplanar modular floors can exhaust the slide solver with six copies of
	# the same up normal. Re-seat the capsule with a short swept movement.
	# Never do this on slopes, under a ceiling or against an actual wall.
	if is_on_floor() and get_slide_collision_count() == max_slides and velocity.length_squared() > .1 and get_position_delta().length_squared() < .0000001:
		var flat = true
		for i in get_slide_collision_count():
			if get_slide_collision(i).get_normal().y < .9999:
				flat = false
				break
		if flat:
			move_and_collide(Vector3.UP * .012, false, .00002)
			if run.app.testing:print("FLOOR CONTACT RESTORED ",position)
	if is_on_floor() and not floor_now and prev_y < -3.:
		land = clamp(prev_y * .012, -.168, 0.)
		run.sfx("land", clamp(-prev_y - 11., -8., 1.))
	crouch = lerp(crouch, 1. if (cmd.duck or slide > .0) and is_on_floor() else 0., 1. - exp(-17. * dt))
	body.shape.height = 1.83 - .64 * crouch
	body.position.y = body.shape.height * .5
	lean = lerp(lean, local.x, 1. - exp(-8. * dt))
	moving = min(1., Vector2(velocity.x, velocity.z).length() / SPEED)
	if is_on_floor() and dash <= 0 and slide <= 0:
		stride += dt * moving * 13.
		step_cd -= dt * moving
		if step_cd <= 0.:
			step_cd = .264
			run.sfx("step1" if hand > 0 else "step2", -4., randf_range(.91, 1.083))
			hand *= -1.
	if not run.racing and beyond():
		position = fall_safe + Vector3.UP * .19
		velocity = Vector3.ZERO
		dash = 0.
		harm(21., position + Vector3.DOWN, true)
		run.hint("安全索已拉回    /    避开平台边缘", 1.9)


func sprint_speed():
	return SPEED


func beyond():
	return position.y < (-2.48 if position.z > -96. else 2.3)


func safe_spot():
	if position.z > 18.:
		return abs(position.x) < 3.88 and position.z < 40.5
	if position.z > -21.5:
		return abs(position.x) < 20.9
	if position.z > -38.:
		return abs(position.x) < 4.
	if position.z > -80.:
		return abs(position.x) < 21.
	if position.z > -101.:
		return abs(position.x) < 4.
	return Vector2(position.x, position.z + 119.).length() < 19.75


func aim_camera(dt):
	var moving_on_ground = moving if is_on_floor() and slide <= .0 else 0.
	var f = 1. - exp(-13. * dt)
	land = lerp(land, 0., f * .8)
	kick = lerp(kick, 0., f)
	shake = lerp(shake, 0., f)
	var jitter = shake * config.motion
	sway = lerp(sway, max(dash / DASH_TIME, slide / .68), f * 1.12)
	var bob = sin(stride * 2. - PI * .5) * .021 * moving_on_ground
	camera.position.y = 1.64 - crouch * .65 + (bob + land) * config.motion
	camera.rotation = Vector3(
		pitch + kick + sin(local_time * 107.) * jitter * .022,
		cos(local_time * 77.) * jitter * .014,
		(-.021 * lean - .064 * sway) * config.motion + sin(local_time * 54.) * jitter * .023
	)
	rig.tick(
		dt, moving_on_ground, lean, velocity.y, zoom, vent, ammo[selected], stride, jitter, config.motion * config.sway, sway
	)
	var goal = lerp(float(config.fov), magnify[selected], rig.aim)
	camera.fov = clamp(goal + config.motion * (sway * 9. + moving * 1.2 + min(1., surge) * 2.24), 24., 104.)
	rig.visible = selected != 2 or rig.aim < .77
