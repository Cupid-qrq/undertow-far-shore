extends Node
var rig
var config={}
var scenario=0
var selected=0
var time=0.
var fov=69.
var angle=0.
var listing=preload("res://shore/crew/equipment.gd")

func setup(lab):
    if lab.extra:selected=int(lab.extra)
    rig=preload("res://shore/crew/hands.gd").new()
    lab.camera.add_child(rig)
    lab.camera.near=.011
    rig.build(lab.bank)
    print("Loaded models ",rig.chassis.size())
    var first=lab.scene.shots[0]
    lab.scene.shots=[]
    for i in 8*(rig.chassis.size() if selected==-1 else 1):lab.scene.shots.append(first)


func cut(lab,n):
    rig.select(floori(n/8.) if selected<0 else selected)
    n=n%8
    rig.crossfade=0.
    rig.cadence=.0
    rig.recoil=.0
    rig.spring=.0
    rig.glance=.0
    rig.parry_phase=.0
    rig.aim=.0
    rig.grappling=.0
    rig.fly_time=.0
    if n in [2,3]:
        rig.inspect_t=1.04 if n==2 else 1.98
        rig.glance=1.
    if n==1:rig.aim=1.
    if n==5:rig.grappling=1.
    if n==6:rig.counter()


func step(lab,n,t):
    n=n%8
    var vent=.47 if n==4 else .0
    if n==7 and t==lab.steps-4:rig.trigger()
    rig.tick(.016666,.0,.0,.0,n==1,vent,listing.CAP[rig.active],0.,.0,.8,.0)
    lab.camera.fov=lerpf(fov,listing.ZOOM[rig.active],rig.aim)
