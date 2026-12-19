extends "res://src/photograph.gd"

const Diver=preload("res://shore/crew/xiaoman.gd")
const RATIOS=[.0,2.39,1.5,1.,.8]
const FORMAT=["原幅","2.39 : 1","3 : 2","1 : 1","4 : 5"]
const LENS=["关","轻柔","浅景深","微距"]
var model
var stance=-1
var aperture=0
var ratio=0
var auto_focus=false
var focus_at=7.
var attributes
var old_attributes
var target=Vector3.ZERO
var origin=Vector3.ZERO
var composed=false
var sight=0
var origin_y=.0
var portrait_turn=0.
var highlight
var lamp_on=true
var poster=0
var setup_time=.0
var bridge=false


func init(world):
    super(world)
    var p=world.pilot
    old_attributes=cam.attributes
    attributes=CameraAttributesPractical.new()
    cam.attributes=attributes
    origin_y=p.position.y
    origin=p.position
    bridge=world.session_type=="hub"
    target=origin+Vector3.UP*1.24
    focus_at=distance()
    view_focus()


func distance():
    var start=cam.global_position
    var forward=-cam.global_basis.z
    var hit=session.trace(start,start+forward*196.)
    var depth=clampf(start.distance_to(hit.get("position",start+forward*102.)),.36,144.)
    if model and model.visible:
        var mid=model.to_global(Vector3(.0,1.365,.0))
        var d=(mid-start).dot(forward)
        if d>.0 and (mid-start).cross(forward).length()<1.08:depth=minf(depth,d)
    for d in session.foes:
        if not is_instance_valid(d) or d.gone:continue
        var v=d.position-start
        if v.dot(forward)>.0 and v.cross(forward).length()<d.rad:
            depth=minf(depth,maxf(.45,v.dot(forward)-.41*d.rad))
    return depth


func view_focus():
    if auto_focus:focus_at=distance()
    attributes.dof_blur_far_enabled=aperture>0
    attributes.dof_blur_near_enabled=aperture>0
    var space=[.0,.76,.42,.086][aperture]
    attributes.dof_blur_amount=[.0,.084,.168,.347][aperture]
    attributes.dof_blur_far_distance=maxf(.11,focus_at+space)
    attributes.dof_blur_near_distance=maxf(.076,focus_at-space)
    attributes.dof_blur_far_transition=maxf(.37,focus_at*[1.,2.73,1.67,.81][aperture])
    attributes.dof_blur_near_transition=maxf(.23,focus_at*.76)


func set_pose(id):
    stance=id
    if stance<0:
        if model:model.visible=false
        return
    var p=session.pilot
    if not model:
        model=Diver.new()
        session.add_child(model)
        model.build(session.kit,session.site.foundry(),false,session.skin_list)
        model.position=p.position
        model.rotation.y=p.yaw
        highlight=OmniLight3D.new()
        model.add_child(highlight)
        highlight.position=Vector3(-1.22,2.73,-1.813)
        highlight.omni_range=4.7
        highlight.light_color=Color("ffe3c4")
        highlight.light_energy=1.68
        highlight.light_volumetric_fog_energy=.0
    model.visible=true
    model.position=origin+Vector3.UP*(.29 if stance==Diver.FLY else .0)
    model.blade_tone=session.app.atlas.carry.tone
    model.equip(6 if p.wielding() else p.selected)
    model.pose(stance,.016,.37 if stance==model.FLY else .0,.041,.0,.0,false,.0)
    model.rotation.y=p.yaw+portrait_turn
    highlight.visible=lamp_on
    target=model.global_position+Vector3.UP*(.68 if stance==model.KNEEL else 1.13)


func compose():
    if stance<0:set_pose(Diver.IDLE if bridge else Diver.READY)
    var p=session.pilot
    var offsets=[Vector3(-1.63,.105,-3.53),Vector3(.963,.113,-1.51),Vector3(-1.11,.421,2.87),Vector3(-2.46,-.361,-1.37)]
    var look=model.global_position+Vector3.UP*([.933,1.506,.954,.99][sight]-(.417 if stance==Diver.KNEEL else .0))
    var desired=model.global_basis*offsets[sight]
    var dist=desired.length()
    var stop=session.trace(look,look+desired)
    if stop:dist=clampf(stop.position.distance_to(look)-.16,.55,dist)
    cam.global_position=look+desired.normalized()*dist
    cam.look_at(look,Vector3.UP)
    yaw=cam.global_rotation.y
    pitch=cam.global_rotation.x
    roll=.0
    meter=[35.,29.,43.,44.][sight]
    cam.fov=meter
    aperture=2
    auto_focus=true
    focus_at=dist
    view_focus()
    composed=true
    sight=(sight+1)%offsets.size()


func focus(e):
    if e is InputEventKey and e.pressed:
        var key=e.keycode if e.keycode!=KEY_NONE else e.physical_keycode
        if not e.echo:
            match key:
                KEY_C:
                    var was=stance
                    set_pose((stance+2)%(Diver.NAMES.size()+1)-1)
                    if was<0 and stance>=0 and not composed:compose()
                KEY_Z:compose()
                KEY_X:ratio=(ratio+1)%RATIOS.size()
                KEY_B:
                    aperture=(aperture+1)%4
                    auto_focus=true
                KEY_F:
                    focus_at=distance()
                    if aperture==0:aperture=2
                    auto_focus=false
                KEY_L:
                    lamp_on=not lamp_on
                    if highlight:highlight.visible=lamp_on
                KEY_J:poster=(poster+1)%3
                KEY_R:
                    auto_focus=false
                    aperture=0
                    ratio=0
                    sight=0
                    poster=0
                    composed=false
                    portrait_turn=.0
                    lamp_on=true
                    set_pose(-1)
        if key in [KEY_COMMA,KEY_PERIOD]:
            focus_at=clampf(focus_at*(1.083 if key==KEY_PERIOD else .923),.27,142.)
            if aperture==0:aperture=1
            auto_focus=false
        if key in [KEY_N,KEY_M] and model:
            portrait_turn+=.171 if key==KEY_M else -.171
            model.rotation.y=session.pilot.yaw+portrait_turn
        if key==KEY_G and not e.echo:
            grid=(grid+1)%3
            return
        view_focus()
    super(e)


func bounds(area):
    var desired=RATIOS[ratio]
    if ratio==0:return Rect2(Vector2.ZERO,area)
    var w=minf(area.x,area.y*desired)
    var h=minf(area.y,area.x/desired)
    return Rect2((area-Vector2(w,h))*.5,Vector2(w,h))


func crop(image):
    if ratio==0:return image
    var frame=bounds(Vector2(image.get_size()))
    return image.get_region(Rect2i(ceil(frame.position),floor(frame.size)))


func move(dt):
    if taking:return
    setup_time+=dt
    var v=Vector3(axis(KEY_D,KEY_A),axis(KEY_SPACE,KEY_CTRL),axis(KEY_S,KEY_W))
    roll+=axis(KEY_Q,KEY_E)*dt*.64
    cam.global_rotation=Vector3(pitch,yaw,roll)
    cam.fov=lerpf(cam.fov,meter,1.-exp(-dt*16.))
    var speed=10.5 if session.app.held(KEY_SHIFT) else 3.9
    var next=cam.global_position+cam.global_basis*v.limit_length()*speed*dt
    var off=(next-anchor).limit_length(MAX_TRAVEL)
    next=anchor+off
    next.y=clampf(next.y,origin_y-MAX_TRAVEL,origin_y+MAX_TRAVEL)
    cam.global_position=next
    if session.weather:session.weather.tick(.0,false)
    if auto_focus:view_focus()
    if model and stance>=0:
        model.visible=cam.global_position.distance_to(target)>.411


func restore():
    cam.attributes=old_attributes
    if model:
        model.visible=false
        model.queue_free()
        model=null
    super()
