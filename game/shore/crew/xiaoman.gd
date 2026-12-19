extends Node3D

const Suit=preload("res://shore/crew/hands.gd")
const Gear=preload("res://shore/crew/equipment.gd")
const Tool=preload("res://shore/crew/device.gd")
const SHIMMER=preload("res://shore/shaders/diver.gdshader")
const X=Vector3.RIGHT
const UP=Vector3.UP
const F=Vector3.FORWARD
const IDLE=0
const READY=1
const WATCH=2
const WAVE=3
const KNEEL=4
const FLY=5
const NAMES=["甲板","迎战","远眺","挥手","低姿","腾跃"]
var kit
var forge
var finish
var figure
var bones={}
var original={}
var after=false
var left
var right
var case_l
var case_r
var kind=-1
var tool
var twin
var palette=[0,0,0,0,0,0]
var tip=Vector3.ZERO
var flame=0.
var t=.0
var roll=.0
var light
var helmet
var shadow_only=false
var feather
var palm0
var blade_tone=0
var edge_time=.0


func build(bank,work,is_memory=false,skins=[]):
    kit=bank
    forge=work
    after=is_memory
    if skins.size()==6:palette=skins.duplicate()
    if after:
        finish=ShaderMaterial.new()
        finish.shader=SHIMMER
    else:
        finish=forge.material("f35516","40faff","e3e4d9",1.09,.79,.113)
        finish.set_shader_parameter("gloss",.86)
    figure=forge.mount("salvager",self,finish,1,not after)
    for child in figure.get_children():
        bones[str(child.name)]=child
        original[str(child.name)]=child.position
    case_r=Node3D.new()
    case_l=Node3D.new()
    add_child(case_r)
    add_child(case_l)
    right=forge.mount("fist",case_r,finish,1,not after)
    left=forge.mount("palm",case_l,finish,1,not after)
    case_r.visible=false
    case_l.visible=false
    helmet=bones.helm
    pose(IDLE,.0)
    return self


func equip(id):
    if id==kind:return
    kind=id
    if tool:
        tool.visible=false
        tool.queue_free()
        tool=null
    if twin:
        twin.visible=false
        twin.queue_free()
        twin=null
    if feather:
        feather.visible=false
        palm0.visible=false
    right.visible=kind!=6
    if left:left.visible=kind!=6
    if kind<0:return
    if kind==6:
        if not feather:
            var ink=Gear.pigments(0,blade_tone)
            if blade_tone==0:ink=["ff5a26","31efff","f2ead7"]
            var mat=finish if after else forge.material(ink[0],ink[1],ink[2],2.73,.637,.127)
            if not after:mat.set_shader_parameter("luminosity",.57)
            feather=forge.mount("petrel",case_r,mat,1,not after)
            palm0=forge.mount("petrel_hand",case_r,finish,1,not after)
        feather.visible=true
        palm0.visible=true
        return
    tool=Tool.new()
    case_r.add_child(tool)
    tool.fit(kit,forge,id,palette[id],false)
    if id==3:
        twin=Tool.new()
        case_l.add_child(twin)
        twin.fit(kit,forge,id,palette[id],false,true)
    if left:left.queue_free()
    left=forge.mount("fist" if twin else "palm",case_l,finish,1,not after)
    left.scale=Vector3(-1.,1.,1.) if twin else Vector3.ONE
    left.position=Vector3.ZERO if twin else Gear.WRIST[id]
    if after:
        forge.assign(tool.model,finish,1,false)
        if twin:forge.assign(twin.model,finish,1,false)
        if tool.label_node:tool.label_node.visible=false


func joint(node,a,b,axis,base_length):
    var y=(a-b).normalized()
    var z=axis.cross(y).normalized()
    if z.length_squared()<.01:z=y.cross(F).normalized()
    if z.length_squared()<.01:z=Vector3.BACK
    var x=y.cross(z).normalized()
    var ratio=clampf(a.distance_to(b)/base_length,.76,1.28)
    node.transform=Transform3D(Basis(x,y*ratio,z),a)


func solve(first,second,start,end,pole,u,v,axis):
    var dir=(end-start).normalized()
    var dist=maxf(.01,start.distance_to(end))
    var bend=maxf(.021,(dist*dist+u*u-v*v)/(2.*dist))
    var out=pole-dir*dir.dot(pole)
    var joint_loc=start+dir*bend+out.normalized()*sqrt(maxf(.0001,u*u-bend*bend))
    joint(first,start,joint_loc,axis,u)
    joint(second,joint_loc,end,axis,v)
    return joint_loc


func aim_device(dt,hips,basis0,mode,pitch,shoot,low,move):
    if kind==6:
        var arc0=clampf(pitch,-.74,.7)
        var center=hips+basis0*Vector3(.0,.461,.0)
        var sweep=clampf(edge_time,.0,1.)
        var local=Vector3(.327-.47*sweep,.026+.14*sweep-.081*move,-.363-.081*sweep)
        if mode==KNEEL:local+=Vector3(.0,.011,-.083)
        if mode==FLY:local+=Vector3(.077,.19,.047)
        case_r.transform=Transform3D(Basis.from_euler(Vector3(-.276+arc0-.49*sweep,-.61+.32*sweep,-.47+1.41*sweep)),center+local)
        case_l.visible=false
        tip=case_r.transform*(UP*.314)
        return
    var arc=clampf(pitch,-.684,.84)
    var turn=Basis(UP,-.047 if kind!=3 else .0)
    var tilt=Basis(X,arc+shoot*.104)
    var grip=Vector3(.13,.451,-.352)+Vector3(.0,.0,.046)*shoot
    if mode==KNEEL:grip.y-=.04
    if kind==3:grip=Vector3(.257,.439,-.427)
    if mode==FLY:grip=Vector3(.263,.331,-.32)
    var chest=hips+basis0*Vector3(.0,.426,.0)
    var device_basis=tilt*turn*Basis(Vector3.BACK,-.066-move*.071)
    var local_hand=tilt*(grip-UP*.423)
    # Keep the body sockets at real-world scale. View devices in first
    # person have their own close camera, so no view-layer scale leaks here.
    case_r.transform=Transform3D(device_basis, chest+local_hand)
    case_r.scale=Vector3.ONE*.944
    if kind==3:
        case_l.transform=Transform3D(tilt*Basis(Vector3.BACK,.073),chest+local_hand*Vector3(-1.,1.,1.))
        case_l.scale=Vector3.ONE*.944
    else:case_l.transform=case_r.transform
    if tool:
        tool.motion(dt,shoot,.0,.0,Gear.CAP[kind])
        if twin:twin.motion(dt,shoot*.64,.0,.0,Gear.CAP[kind])
    tip=case_r.transform*(F*Gear.LENGTH[kind])


func pose(mode,dt,gait=.0,pitch=.0,speed=.0,crouch=.0,air=false,shoot=.0,lean=.0):
    t+=dt
    var ready=kind>=0 and mode in [READY,KNEEL,FLY]
    case_r.visible=ready
    case_l.visible=ready
    var drive=clampf(speed,.0,1.)
    var wave=sin(gait)
    var jog=drive*wave
    var swing=cos(gait)
    var low=clampf(crouch,.0,1.)
    if mode==KNEEL:low=1.
    if mode==FLY:air=true
    var breath=.004*cos(t*2.78)
    var pelvis_frame=Basis(UP,-.167*jog)*Basis(Vector3.BACK,-.029*jog)
    var waist=Vector3(.0,.904+breath-.432*low-.086*drive*absf(wave),.012+.072*low)
    if mode==READY:waist.y-=.037
    if air:waist.y=.831
    bones.pelvis.transform=Transform3D(pelvis_frame,waist)
    var turn0=.16*jog
    if mode==WATCH:turn0+=.397
    elif mode==READY and kind!=3:turn0-=.272
    var chest_frame=Basis.from_euler(Vector3(-.053-.183*drive-.254*low+pitch*.117,turn0,-.088*lean-.048*jog))
    bones.upper.transform=Transform3D(chest_frame,waist+chest_frame*Vector3(.0,.094,.0))
    var view=clampf(pitch,-.538,.56)
    if mode==WATCH:view=.176
    if mode==WAVE:view=.053
    var face=Basis.from_euler(Vector3(view,.086*sin(t*1.44)+turn0*.44,.021*cos(t*1.76)-lean*.078))
    var neck=waist+chest_frame*Vector3(.0,.577,-.019)
    bones.helm.transform=Transform3D(face,neck+face*Vector3(.0,.124,-.008))
    if ready:aim_device(dt,waist,chest_frame,mode,pitch,shoot,low,jog)
    for side in [-1.,1.]:
        var key="L" if side<.0 else "R"
        var hip=waist+pelvis_frame*X*side*.099
        var phase=side*jog
        var support=Vector3(side*(.147+.051*low),.114+maxf(.0,swing*side)*drive*.201,side*.067-.313*phase)
        if mode==READY:
            support.x+=side*.035
            support.z+=side*.146*(1.-drive)
        if low>.0:support.z+=.278*side*low
        if air:support=Vector3(side*.223,.247 if side<.0 else .548,.291 if side>.0 else -.213)
        var end=hip+(support-hip).limit_length(.817)
        var pole=Vector3(side*(.193+.62*low),.0,-1.)
        solve(bones["thigh"+key],bones["shin"+key],hip,end,pole,.417,.402,X)
        var shoe=Basis(UP,-.167*side)
        if air:shoe=shoe*Basis(X,-.74)
        elif drive>.0:shoe=shoe*Basis(X,-maxf(.0,swing*side)*.42*drive)
        bones["boot"+key].transform=Transform3D(shoe,end)
        var shoulder=waist+chest_frame*Vector3(side*.223,.467,.002)
        var wrist=shoulder+Vector3(side*.111,-.549,-.092+.314*phase)
        var elbow_hint=Vector3(side*.31,-.101,.88)
        if mode==WAVE and side>0.:
            wrist=shoulder+Vector3(.237+sin(t*8.1)*.088,.426,-.131)
            elbow_hint=Vector3(.91,-.53,.47)
        elif mode==WATCH and side<.0:
            wrist=shoulder+Vector3(-.043,.242,-.247)
            elbow_hint=Vector3(-.93,-.566,.061)
        if ready:
            if kind==6:
                if side>.0:wrist=case_r.transform*Vector3(.036,-.019,.097)
                else:wrist=shoulder+Vector3(-.239,.064-.139*low,-.317+.131*jog)
            elif side>.0:wrist=case_r.transform*Suit.WRIST_R
            elif kind==3:wrist=case_l.transform*(Suit.WRIST_R*Vector3(-1.,1.,1.))
            else:wrist=case_l.transform*(Gear.WRIST[kind]+Suit.WRIST_L)
            elbow_hint=Vector3(.719*side,-1.,.66)
        var hand=bones["hand"+key]
        hand.visible=not ready or (side<.0 and kind==6)
        var midpoint=solve(bones["arm"+key],bones["fore"+key],shoulder,wrist,elbow_hint,.308,.274,X)
        if hand.visible:
            hand.transform=Transform3D(bones["fore"+key].basis.orthonormalized(),wrist)
            if side>0.:tip=wrist


func cast_point():
    return to_global(tip)
