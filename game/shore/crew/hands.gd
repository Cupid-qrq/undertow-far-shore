extends "res://src/fabric.gd"

const Device=preload("res://shore/crew/device.gd")
const Gear=preload("res://shore/crew/equipment.gd")
const WRIST_L=Vector3(-.1,-.111,-.145)
const WRIST_R=Vector3(.055,-.114,.187)
const DUET=3
var chassis=[]
var forge
var left_hand
var right_hand
var sleeve_l
var sleeve_r
var gauntlet
var focus_field
var pulse_light
var rim
var reflection
var active=0
var clock=.0
var aim=.0
var recoil=.0
var spring=.0
var cadence=.0
var flash=.0
var crossfade=.0
var plunge=.0
var parry_phase=.0
var overload=.0
var sway=Vector2.ZERO
var sway_goal=Vector2.ZERO
var glance=.0
var inspect_t=.0
var grappling=.0
var fly_time=.0
var thrown=.0
var alternate=false
var scale_factor=.268
var holder
var fit_class
var skins=[0,0,0,0,0,0]
var free_arm
var offhand
var mate
var twin_fist
var pair_hit=.0
var resonating=-1
var res_time=.0
var radiance=1.
var petrel=preload("res://shore/crew/petrel.gd").new()

func build(bank):
    kit=bank
    view_layer=true
    scale=Vector3.ONE*scale_factor
    forge=preload("res://shore/foundry/finish.gd").new().init(kit)
    holder=at(self)
    var glove=forge.material("ef521a","88ffff","e9dfc7",1.43,.53,.71)
    left_hand=forge.mount("palm",holder,glove,2,false)
    right_hand=forge.mount("fist",holder,glove,2,false)
    sleeve_l=forge.mount("sleeve",self,glove,2,false)
    sleeve_r=forge.mount("sleeve",self,glove,2,false)
    gauntlet=forge.mount("reach",self,glove,2,false)
    gauntlet.visible=false
    focus_field=at(gauntlet,Vector3(0.,.036,-.054))
    for j in 3:
        part("filament",Vector3.UP*.006*j,Vector3.ONE*(.095+.06*j),"cyan",Vector3.ZERO,false,focus_field)
    for i in 12:
        var m=Basis(Vector3.UP,i*PI/6.)
        box(m.z*.115,Vector3(.007,.008,.029),"ice" if i%3==0 else "cyan",m,false,focus_field)
    flush()
    focus_field.visible=false
    for i in Gear.IDS.size():
        var enabled=ResourceLoader.exists("res://shore/foundry/%s.glb"%Gear.IDS[i])
        if not enabled:break
        var dev=Device.new()
        holder.add_child(dev)
        dev.fit(kit,forge,i,skins[i],true)
        dev.visible=false
        chassis.append(dev)
    if chassis.size()>DUET:
        offhand=at(self)
        mate=Device.new()
        offhand.add_child(mate)
        mate.fit(kit,forge,DUET,skins[DUET],true,true)
        if skins[DUET]>0:mate.skin_color(skins[DUET])
        twin_fist=forge.mount("fist",offhand,glove,2,false)
        twin_fist.scale=Vector3(-1,1,1)
        offhand.visible=false
    pulse_light=point(Vector3.ZERO,"adfaff",.0,1.85)
    pulse_light.light_volumetric_fog_energy=.0
    pulse_light.light_specular=.16
    pulse_light.omni_attenuation=.97
    rim=point(Vector3(-.63,.62,-.81),"a6eaff",.171,1.43)
    rim.light_cull_mask=2
    rim.omni_attenuation=1.32
    rim.light_specular=.28
    rim.light_volumetric_fog_energy=.0
    reflection=DirectionalLight3D.new()
    add_child(reflection)
    reflection.light_cull_mask=2
    reflection.light_color=Color("c3e8ff")
    reflection.light_energy=1.216
    reflection.light_specular=.18
    reflection.rotation=Vector3(-.68,.83,.0)
    reflection.light_volumetric_fog_energy=.0
    add_child(petrel)
    petrel.mount(self,glove)
    select(0)
    crossfade=.0


func select(id):
    for i in chassis.size():chassis[i].visible=i==id
    if offhand:offhand.visible=id==DUET
    active=id
    crossfade=1.
    aim=.0
    glance=.0
    inspect_t=.0
    flash=.0
    alternate=false
    recoil=.0
    spring=.0
    pulse_light.light_color=Color(Gear.TONE[id])


func inspect():
    if crossfade<.16 and inspect_t<=.0:inspect_t=2.49


func counter():
    parry_phase=1.
    inspect_t=.0


func trigger():
    if active==DUET and not alternate:
        pair_hit=1.
    else:spring+=Gear.RISE[active]*27.
    flash=1.
    cadence=1.
    inspect_t=.0
    alternate=not alternate


func muzzle():
    if active==DUET and not alternate:return mate.pointer.global_position
    return chassis[active].pointer.global_position


func hook_origin():
    return focus_field.global_position


func orient_arm(node,wrist,elbow,twist):
    var along=(elbow-wrist).normalized()
    var side=Vector3.UP.cross(along).normalized()
    node.transform=Transform3D(Basis(side,along.cross(side),along)*Basis(Vector3.BACK,twist),wrist)
    node.scale.z=clampf(elbow.distance_to(wrist)/.398,.76,2.14)


func tick(dt,move_speed,strafe,air_y,zoom,vent,shots,bob,shake,stride,boost):
    clock+=dt
    if zoom or vent>0. or boost>.36 or grappling>.1:inspect_t=.0
    inspect_t=maxf(.0,inspect_t-dt)
    var wf=sin(PI*clampf(inspect_t/2.49,.0,1.))
    var f=1.-exp(-16.*dt)
    glance=lerpf(glance,smoothstep(.04,.63,wf),f)
    crossfade=maxf(0.,crossfade-dt*5.62)
    aim=lerpf(aim,1. if zoom and vent<=.0 and crossfade<.27 and parry_phase<=.22 else .0,f)
    spring+=(-recoil*607.-spring*34.)*dt
    recoil=clampf(recoil+spring*dt,-.066,2.04)
    cadence=maxf(.0,cadence-dt*(9.43 if active in [0,3,4] else 4.37))
    flash=maxf(.0,flash-dt*17.7)
    plunge=lerpf(plunge,clampf(air_y,-12.,12.),f*.41)
    sway=sway.lerp(sway_goal.limit_length(1.2),f*.78)
    sway_goal=sway_goal.lerp(Vector2.ZERO,f*.76)
    var id=active
    var shift=(1.-aim)
    var s=shift*move_speed*stride*(1.-glance*.61)
    var move=Vector3(sin(bob)*.013,absf(cos(bob))*.018-.008,cos(bob)*.012)*s
    var slide=Vector3(-sway.x*.016,-sway.y*.013+plunge*.0021-shake*.008,0.)*(1.-aim*.93)
    var pos=Gear.OFFSET[id].lerp(Gear.AIM[id],aim)+move+slide
    var tilt=Vector3(-.038,-.035,.034)
    var reload_pose=sin(PI*clampf(vent*1.26,0.,1.))
    var latch=sin(PI*clampf((vent-.07)*1.84,0.,1.))
    var swap=smoothstep(.0,1.,crossfade)
    var lift=sin(PI*clampf((1.-crossfade)*1.45,0.,1.))
    parry_phase=maxf(.0,parry_phase-1.86*dt)
    fly_time=lerpf(fly_time,grappling,1.-exp(-19.*dt))
    var guard=maxf(sin(parry_phase*PI),fly_time)
    pos+=Vector3(-.054,.013,-.007)*reload_pose+tilt*latch
    pos+=Vector3(.014,-.337,.089)*swap+Vector3(-.019,.021,.0)*lift
    pos+=Vector3(.027,-.031,.056)*boost+Vector3(.069,-.05,.045)*guard
    pos+=Vector3(.0,.0045,.033)*recoil
    pos.y+=sin(clock*2.16)*.003*shift
    var inspect_angle=sin((1.-inspect_t/2.49)*TAU-1.07)
    var angle=Vector3(.045*recoil-.37*boost-.65*swap+plunge*.002+.258*reload_pose,
        .139*shift+.343*reload_pose+.053*sway.x*shift+.181*guard,
        -.059*strafe-.94*reload_pose+.041*sway.x+.341*swap+.143*lift)
    var feature=Vector3(.093,-.039,-.492)
    var twist=Vector3(.17+.09*inspect_angle,1.03+.23*inspect_angle,-.36+.46*inspect_angle)
    holder.position=pos.lerp(feature,glance)
    holder.rotation=angle.lerp(twist,glance)
    var dev=chassis[id]
    res_time+=dt
    if resonating==active and res_time<.62:
        var fanout=sin(PI*res_time/.62)
        holder.rotation.z-=.34*fanout
        holder.position.y+=.029*fanout
        holder.position.z-=.018*fanout
        guard=maxf(guard,fanout*.82)
    dev.motion(dt,cadence if id!=DUET or not alternate else .0,vent,overload,shots,swap)
    pair_hit=maxf(.0,pair_hit-dt*8.62)
    if id==DUET:
        offhand.visible=guard<=.09
        var draw=Vector3(-pos.x,pos.y+.009,pos.z+.019)
        draw.x-=move.x*1.44
        draw.x+=.008*shift
        draw.y+=.012*pair_hit
        draw.z+=.041*pair_hit
        offhand.position=draw.lerp(Vector3(-.204,-.065,-.46),glance)
        offhand.rotation=Vector3(.074*pair_hit+.28*reload_pose-.47*swap-.34*boost,-.185*shift-.25*reload_pose,1.171*reload_pose)
        offhand.rotation=offhand.rotation.lerp(Vector3(.57,-.33,.621),glance)
        holder.position=pos.lerp(Vector3(.21,-.055,-.46),glance)
        holder.rotation=angle.lerp(Vector3(.41,.36,-.63),glance)
        mate.motion(dt,pair_hit,vent,overload,shots,swap)
    pulse_light.position=to_local(mate.pointer.global_position if id==DUET and alternate else dev.pointer.global_position)+Vector3.BACK*.032
    pulse_light.light_energy=flash*(.049 if id==DUET else .073)*radiance
    var release=sin(PI*clampf(vent*1.407,0.,1.))
    left_hand.position=Gear.WRIST[id]+Vector3(-.074,-.155,.133)*release
    left_hand.rotation=Vector3(-.31,.11,-.24)*release
    right_hand.position=Vector3.ZERO
    var l=holder.transform*(left_hand.transform*WRIST_L)
    var r=holder.transform*(right_hand.transform*WRIST_R)
    gauntlet.rotation=Vector3(.58+guard*.15,.0,-.38+.16*guard)
    gauntlet.position=Vector3(-.182,-.221,-.316).lerp(Vector3(-.129,-.137,-.491),guard)
    focus_field.visible=guard>.13
    focus_field.rotation.y=clock*4.12
    focus_field.scale=Vector3.ONE*(.33+guard*.84)
    gauntlet.visible=guard>.09
    left_hand.visible=not gauntlet.visible and id!=DUET
    if id==DUET:l=offhand.transform*(WRIST_R*Vector3(-1,1,1))
    if gauntlet.visible:l=gauntlet.position
    orient_arm(sleeve_l,l,Vector3(-.268,-.377,-.147),-.427+.39*release)
    orient_arm(sleeve_r,r,Vector3(.369,-.474,-.018),-1.44)
    petrel.pose(dt,bob,s,guard,boost)
