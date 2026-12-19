extends Node3D
const Listing=preload("res://shore/crew/equipment.gd")
var index=0
var model
var mat
var joints={}
var original={}
var wheel=.0
var age=.0
var vent=.0
var serial=0
var secondary
var label_node
var last_ammo=-1
var pointer
var last_color=""

var pair=false

func fit(kit,forge,id,skin=0,field=true,other=false):
    pair=other
    index=id
    var ink=Listing.pigments(id,skin)
    mat=forge.material(ink[0],ink[1],ink[2],1.06,.62,.51 if field else .13)
    if pair:mat.set_shader_parameter("paint",Color("14968c"))
    model=forge.mount("pisces_l" if pair else Listing.IDS[id],self,mat,2 if field else 1,not field)
    for m in model.get_children():
        joints[str(m.name)]=m
        original[str(m.name)]=m.transform
    pointer=Node3D.new()
    add_child(pointer)
    pointer.position.z=-Listing.LENGTH[index]
    if index==0:
        label_node=Label3D.new()
        label_node.font=kit.MONO
        label_node.pixel_size=.00018
        label_node.font_size=124
        label_node.outline_size=0
        label_node.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
        label_node.layers=2 if field else 1
        label_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        label_node.modulate=Color(ink[1])*1.25
        label_node.modulate.a=1.
        label_node.rotation_degrees.x=-23
        label_node.position=Vector3(-.004,.053,.12)+label_node.basis*Vector3(.0,.003,.0344)
        label_node.text="36"
        model.add_child(label_node)
    return self


func skin_color(index_skin):
    var ink=Listing.pigments(index,index_skin)
    mat.set_shader_parameter("paint",Color(ink[0]))
    mat.set_shader_parameter("inlay",Color(ink[1]))
    mat.set_shader_parameter("enamel",Color(ink[2]))
    last_ammo=-1


func joint(key,rotation_vector=Vector3.ZERO,translation=Vector3.ZERO,stretch=Vector3.ONE):
    if not joints.has(key):return
    var n=joints[key]
    var pose=original[key]
    n.transform=Transform3D(Basis.from_euler(rotation_vector)*pose.basis*Basis.from_scale(stretch),pose.origin+translation)


func motion(dt,kick,progress,surge,ammo,swap=.0):
    age+=dt
    var lift=sin(PI*clampf(progress*1.41,0.,1.))
    vent=lift
    wheel+=dt*(.66+kick*8.+lift*14.+clampf(surge,0.,1.)*2.2)
    mat.set_shader_parameter("heat",clampf(1.-float(ammo)/Listing.CAP[index],0.,1.)*.39)
    mat.set_shader_parameter("charged",kick*.76+lift*.48+clampf(surge,0.,1.))
    if label_node and last_ammo!=ammo:
        label_node.text="%02d"%ammo
        label_node.modulate=Color("ff6933") if ammo<9 else Color("96fffa")
        last_ammo=ammo
    var bloom=kick*.012+lift*.022
    match index:
        0:
            joint("rotor",Vector3(0.,0.,wheel))
            joint("left",Vector3(.0,bloom*2.7,-bloom*5.),Vector3(-bloom,.0,kick*.036))
            joint("right",Vector3(.0,-bloom*2.7,bloom*5.),Vector3(bloom,.0,kick*.036))
            joint("cell",Vector3(.13*lift,.1*lift,-.49*lift),Vector3(-.104,-.138,.013)*lift)
        1:
            joint("needle",Vector3(0.,0.,-1.41+2.77*(1.-float(ammo)/Listing.CAP[1])+kick*.32))
            joint("rotor",Vector3(0.,0.,lift*1.53+cadence_angle(kick,.785)),Vector3.FORWARD*(lift*.063-kick*.057))
            for s in [-1.,1.]:
                joint("left" if s<0 else "right",Vector3(0.,-s*lift*.37,-s*bloom*2.),Vector3(s*bloom*.67,kick*.018,.0))
            joint("cell",Vector3(lift*.29,lift*1.67,lift*.18),Vector3(-.089,-.145,.0)*lift)
        2:
            joint("rotor",Vector3(0.,0.,wheel*.136+kick*.25+lift*1.57))
            for s in [-1.,1.]:
                joint("left" if s<0 else "right",Vector3(.0,-s*bloom*6.,.0),Vector3(.0,.0,-kick*.079+lift*.123))
            joint("cell",Vector3(-.24*lift,-.39*lift,.16*lift),Vector3(-.084,-.121,-.053)*lift)
        3:
            joint("rotor",Vector3(-.056*sin(age*2.35)+.32*kick,-.08*cos(age*2.1),.0))
            for s in [-1.,1.]:
                joint("left" if s<0 else "right",Vector3(.0,s*(.067*sin(age*3.58)+bloom*16.),s*.21*lift))
            joint("cell",Vector3(lift*.74,lift*2.26,.0),Vector3(.0,-.065,-.033)*lift)
        4:
            joint("rotor",Vector3(.0,.0,wheel*.75))
            joint("halo",Vector3(cos(wheel*.3)*.48,.12*sin(wheel),-wheel),Vector3(0,0,-.057*lift))
            var phase=sin(age*2.43)
            joint("heart",Vector3(wheel*.13,wheel*.36,wheel*.55),Vector3(.0,.01*phase,-.093*lift),Vector3.ONE*(1.+.055*phase+kick*.14))
            joint("cell",Vector3(-.74*lift,1.7*lift,.05*lift),Vector3(.0,.034*lift,.0))
            for s in [-1.,1.]:
                joint("left" if s<0 else "right",Vector3(.04*phase,s*(-.077-.069*phase-bloom*10.),.02*s),Vector3(.0,kick*.018,.0))
        5:
            joint("rotor",Vector3(wheel*.39,.2*sin(age),wheel*.69))
            joint("halo",Vector3(.19*cos(age),-wheel*.29,-wheel*.61))
            joint("heart",Vector3(wheel*.23,-wheel*.483,wheel*.417),Vector3.ZERO,Vector3.ONE*(1.+.16*kick-.65*lift))
            for i in 4:
                var ang=PI*.25+PI*.5*i
                var push=Vector3(-sin(ang),cos(ang),0.)
                var axis=Vector3(cos(ang),sin(ang),0.)
                var opened=bloom*8.+.04*sin(age*2.1)
                joint(["left","right","low","high"][i],axis*opened,push*bloom*1.91+Vector3.BACK*kick*.057)
            joint("cell",Vector3(-lift*.11,lift*PI,.0),Vector3.DOWN*.125*lift)
    model.position.z=kick*.014


func cadence_angle(k,t):
    return smoothstep(.0,1.,k)*t
