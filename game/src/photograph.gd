extends RefCounted
# Freeze the simulation without moving the collision body. Camera settings,
# render state, and the player's original view are restored on release.
var session
var cam
var anchor
var saved_fov
var saved_pose
var saved_rig
var saved_grade
var saved_ambient
var environment
var yaw
var pitch
var grid = 0
var grade = 0
var exposure = .0
var roll = .0
var guides = true
var meter = 0.
var taking = false
const NAMES = ["原色", "银盐", "海蓝", "高反差"]
const MAX_TRAVEL = 28.


func init(world):
	session = world
	cam = session.pilot.camera
	anchor = cam.global_position
	saved_fov = cam.fov
	saved_pose = cam.transform
	saved_rig = session.pilot.rig.visible
	session.pilot.rig.visible = false
	environment = session.depth.water_env if session.immersed else session.site.env
	saved_grade = Vector3(
		environment.tonemap_exposure, environment.adjustment_contrast, environment.adjustment_saturation
	)
	saved_ambient = environment.ambient_light_color
	yaw = cam.global_rotation.y
	pitch = cam.global_rotation.x
	roll = cam.global_rotation.z
	meter = cam.fov


func focus(e):
	if e is InputEventMouseMotion:
		var gain = .00176 * cam.fov / 70.
		var delta = session.app.pointer_delta(e)
		yaw -= delta.x * gain
		pitch = clamp(pitch - delta.y * gain, -1.54, 1.54)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			meter = max(17., meter - 3.)
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			meter = min(103., meter + 3.)
	if e is InputEventKey and e.pressed:
		match e.keycode if e.keycode != KEY_NONE else e.physical_keycode:
			KEY_H:
				if not e.echo:
					guides = not guides
			KEY_G:
				if not e.echo:
					grid = (grid + 1) % 3
			KEY_T:
				if not e.echo:
					grade = (grade + 1) % NAMES.size()
			KEY_BRACKETLEFT:
				exposure = max(-1.8, exposure - .1)
			KEY_BRACKETRIGHT:
				exposure = min(1.8, exposure + .1)
			KEY_R:
				cam.transform = saved_pose
				yaw = cam.global_rotation.y
				pitch = cam.global_rotation.x
				roll = .0
				grade = 0
				meter = saved_fov
				exposure = .0
		update_grade()


func update_grade():
	environment.tonemap_exposure = saved_grade.x * pow(2., exposure)
	environment.adjustment_contrast = saved_grade.y * [1., 1.127, 1.05, 1.2][grade]
	environment.adjustment_saturation = saved_grade.z * [1., 0., .76, 1.21][grade]
	environment.ambient_light_color = Color("5cbedd") if grade == 2 else saved_ambient


func axis(up, down):
	return float(session.app.held(up)) - float(session.app.held(down))


func move(dt):
	if taking:
		return
	var v = Vector3(axis(KEY_D, KEY_A), axis(KEY_SPACE, KEY_CTRL), axis(KEY_S, KEY_W))
	roll += axis(KEY_Q, KEY_E) * dt * .64
	cam.global_rotation = Vector3(pitch, yaw, roll)
	cam.fov = lerp(cam.fov, float(meter), 1. - exp(-dt * 16.))
	var speed = 10.5 if session.app.held(KEY_SHIFT) else 3.9
	var next = cam.global_position + cam.global_basis * v.limit_length() * speed * dt
	var off = (next - anchor).limit_length(MAX_TRAVEL)
	next = anchor + off
	next.y = clamp(next.y, -89., -64.) if session.immersed else clamp(next.y, -2.6, 37.)
	cam.global_position = next
	if session.weather:
		session.weather.tick(.0, session.immersed)
	if session.breach and session.breach.active:
		session.breach.tick(.0, cam, session.app.config.quality)


func restore():
	cam.transform = saved_pose
	cam.fov = saved_fov
	session.pilot.rig.visible = saved_rig
	environment.tonemap_exposure = saved_grade.x
	environment.adjustment_contrast = saved_grade.y
	environment.adjustment_saturation = saved_grade.z
	environment.ambient_light_color = saved_ambient
	if session.weather:
		session.weather.tick(.0, session.immersed)
