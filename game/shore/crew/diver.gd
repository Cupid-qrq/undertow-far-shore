extends "res://shore/crew/navigator.gd"
var glide=.0
var bubbles=.0
var near_end=.0
var heartbeat=.0
var approach=.0
var travel_dir=Vector3.ZERO
var liquid=.0
var muscle=.0
var buoyant=true


func restore(spawn,sector,upgrades):
    super(spawn,sector,upgrades)
    glide=.0
    approach=.0
    liquid=.0
    bubbles=.0
    near_end=.0


func select_hook():
    hook_target={}


func process_input(dt,cmd):
    if cmd.get("grapple",false):
        cmd.grapple=false
        if glide>.0:glide=.0
        elif hook_cooldown<=.0:
            glide=1.72
            hook_cooldown=3.19
            run.sfx("tether",-2.2,.73)
            run.app.pad.rumble(.23,.51,.16)
    if cmd.dash or cmd.aim or cmd.shoot or cmd.use or cmd.move.y>.37:glide=.0
    super(dt,cmd)


func move(dt,cmd):
    rotation.y=yaw
    var basis0=Basis(UP,yaw)*Basis(Vector3.RIGHT,pitch)
    var ctrl=Vector3(cmd.move.x,.0,cmd.move.y).limit_length()
    var upmove=float(cmd.get("rise",false) or cmd.jump)-float(cmd.duck)
    var dir=(basis0*ctrl+UP*upmove).limit_length()
    if glide>.0:
        dir=(-basis0.z+basis0.x*ctrl.x*.66+upmove*.741*UP).normalized()
        near_end=minf(1.,near_end+dt*4.71)
    else:near_end=maxf(.0,near_end-dt*3.61)
    phase_shift=near_end*.57
    glide=maxf(.0,glide-dt)
    if dash_count<2:
        dash_cd-=dt*dash_rate*1.58
        if dash_cd<=.0:
            dash_count+=1
            dash_cd=DASH_RESET if dash_count<2 else .0
    dash=maxf(.0,dash-dt)
    slide=.0
    slide_lock=.0
    crouch=.0
    if cmd.dash and dash<=.0 and dash_count>0:
        dash_dir=dir.normalized() if dir.length()>.12 else -basis0.z
        dash=.247
        grace=maxf(.29,grace)
        if dash_count==2:dash_cd=DASH_RESET
        dash_count-=1
        run.sfx("dash",-.64,.71)
        run.dash_fx()
    var thrust=(10.36 if selected==3 else 8.74)*(1.+stream_boost*.21)
    var speed=20.1 if glide>.0 else (5.66 if zoom else thrust)
    var rate=12.73 if dir.length_squared()<.04 else 8.67
    velocity=dash_dir*26.2 if dash>.0 else velocity.lerp(dir*speed,1.-exp(-dt*rate))
    move_and_slide()
    moving=minf(1.,velocity.length()*.107)
    lean=lerpf(lean,ctrl.x,1.-exp(-5.34*dt))
    stride+=dt*(1.413+moving*.82)
    land=sin(stride)*.056
    bubbles-=dt
    muscle+=dt
    if bubbles<=.0 and moving>.49:
        var forward=-basis0.z
        var a=camera.global_position+forward*(2.17+randf())+basis0.x*(1.63 if fmod(muscle,1.)<.5 else -1.63)
        run.fx.spark(a,-forward+UP*.317,2,"cyan",.387)
        bubbles=.071 if glide>.0 else .173
    if beyond():
        position=run.site.rest_points[run.camp][0]
        velocity=Vector3.ZERO
        glide=.0
        run.hint("灯仔已把你带回航标",1.63)
    if dir.length_squared()>.8 and velocity.length_squared()<.071:
        approach+=dt
        if approach>1.37:
            run.hint("前方受阻    /    尝试上浮或侧移",1.06)
            approach=.0
    else:approach=.0
