extends Node3D

var creatures=[]
var keys=[]
var time=.0
var arena
func setup(lab):
    arena=lab.scene
    var roles=lab.extra.split(",") if lab.extra else ["0","1","2"]
    arena.shots=[]
    for key in roles:
        var i=int(key)
        var actor=preload("res://shore/crew/bestiary.gd").new()
        add_child(actor)
        actor.init(lab.bank,arena.foundry(),i,27)
        actor.visible=false
        var base=arena.sample(1.,-6.)
        var size=actor.HIT[i]
        actor.position=base+Vector3.UP*(actor.BODY[i] if actor.GROUND[i] else size*2.61)
        actor.rotation.y=PI-.44
        creatures.append(actor)
        var eye=actor.position
        arena.shots.append([eye+Vector3(.31,.52,4.39)*size,eye,47.])
        arena.shots.append([eye+Vector3(-2.65,.68,4.1)*size,eye,49.])
        arena.shots.append([eye+Vector3(.0,.13,4.1)*size,eye,49.])


func cut(lab,i):
    for j in creatures.size():
        creatures[j].visible=j==floori(i/3.)
        if i%3==2:creatures[j].rotation.y=PI


func step(lab,i,t):
    time+=1./60.
    var c=creatures[floori(i/3.)]
    c.animate(1./60.,Vector3.ZERO,.94 if i%3==2 else .0,.0,.0,self)

func trace(a,b):
    return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1))
