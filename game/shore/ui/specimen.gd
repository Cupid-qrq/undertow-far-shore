extends "res://shore/ui/bench.gd"

const Form=preload("res://shore/crew/bestiary.gd")
var target=Vector3.ZERO
var range0=1.
var user_angle=.0
var home_pitch=.0
var pose_time=.0
var paused=false
var studying=false
var gait=0.
var action=0.
var frame_focus=Vector3.ZERO
var hold=.0
var tracking_body=false


func install(bank):
    super(bank)
    size=Vector2i(1568,892)
    camera.near=.025
    camera.far=350.
    camera.fov=22.71
    for light in stage.get_children():
        if light is DirectionalLight3D and light.shadow_enabled:
            light.directional_shadow_max_distance=52.
            light.shadow_bias=.04
    var env=stage.get_child(0).environment
    env.ssao_radius=.831
    env.tonemap_exposure=1.087


func exhibit(id):
    if pick==id:return
    if prop:
        prop.visible=false
        prop.queue_free()
    prop=Form.new()
    turntable.add_child(prop)
    prop.init(owned,maker,id,0)
    pick=id
    prop.animate(.0001,Vector3.ZERO,.0,.0,.0)
    pose_time=.0
    studying=false
    paused=false
    action=.0
    measure()
    home()


func measure():
    var box=AABB()
    var first=true
    for m in prop.find_children("*","MeshInstance3D",true,false):
        if not m.mesh:continue
        var bounds=m.global_transform*m.get_aabb()
        box=bounds if first else box.merge(bounds)
        first=false
    target=box.get_center()
    var span=box.size
    user_angle=[-.63,-.67,-.65,-.463,-.711,-.77,-.641,-1.417,-.261,-.681,-.536,-.413,-.193,-.738,-.81,-.617][pick]
    home_pitch=[.326,.344,.156,.154,.127,.37,.245,.113,.104,.286,.273,.275,.084,.391,.211,.256][pick]
    var vertical=span.y+maxf(span.x,span.z)*sin(home_pitch)*.57
    var horizontal=maxf(span.x,span.z)*.599
    range0=maxf(vertical,horizontal)*(4.33 if pick in [0,6] else 3.94)
    if pick==7:
        target=Vector3(.0,1.41,10.5)
        range0=73.81
    frame_focus=target
    for light in stage.get_children():
        if light is DirectionalLight3D and light.shadow_enabled:
            light.directional_shadow_max_distance=range0*1.56


func home():
    angle=user_angle
    slope=home_pitch
    zoom=1.
    idle=.0
    turn=Vector2.ZERO
    drag=false
    rotate_auto=true
    tracking_body=false
    update_pose()


func exercise():
    action=2.51
    idle=.0
    paused=false


func _process(dt):
    if not prop:return
    dt=minf(dt,.044)
    if not paused:idle+=dt
    if not drag and turn.length()>.36:
        rotate_by(turn*dt)
        turn*=exp(-dt*8.6)
    if not paused:
        pose_time+=dt
        action=maxf(.0,action-dt)
        var t=fposmod(pose_time+3.73,7.19)
        if action>.0:t=2.51-action
        var wind=smoothstep(.0,1.36,t)*(1.-smoothstep(1.36,1.68,t))
        var strike=smoothstep(1.32,1.57,t)*(1.-smoothstep(1.58,2.09,t))
        var vel=Vector3(cos(pose_time*1.21)*1.06,.0,-2.36) if Form.GROUND[pick] else Vector3(sin(pose_time*1.6)*4.,.0,.0)
        prop.animate(dt,vel,wind,.0,strike,null,1 if pick in [6,7,8,12] else 0)
        gait=wind
    if idle>.47 and rotate_auto and not drag:
        angle=(-.67 if tracking_body else user_angle)+sin((idle-.47)*.381)*(.119 if pick==7 else .488)
    var desired=prop.eye_pos() if tracking_body else target
    frame_focus=frame_focus.lerp(desired,1.-exp(-dt*9.81))
    update_pose()


func update_pose():
    var r=range0/zoom
    camera.position=frame_focus+Vector3(sin(angle)*cos(slope),sin(slope),-cos(angle)*cos(slope))*r
    camera.look_at(frame_focus,Vector3.UP)


func detail():
    tracking_body=not tracking_body
    zoom=(4.51 if pick==7 else 1.63) if tracking_body else 1.
    idle=.0


func core_point():
    return camera.unproject_position(prop.eye_pos())/Vector2(size)
