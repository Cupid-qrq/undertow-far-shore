extends "res://src/afterimage.gd"

# Keep the original six-channel path format and its precision. Additional
# posture samples are owned by the live echo and never enter a race replay.
const Diver=preload("res://shore/crew/xiaoman.gd")
var actress
var voyage
var stance=[]
var playback=[]
var next_stance=0
var chosen=-1
var old_time=.0


func install(bank):
    kit=bank
    node=at(self)
    node.visible=false
    voyage=get_parent()
    actress=Diver.new()
    node.add_child(actress)
    actress.build(kit,voyage.site.foundry(),true,voyage.app.atlas.colors)


func clear():
    super()
    stance.clear()
    playback.clear()
    next_stance=0
    chosen=-1


func capture(pilot,t,force=false):
    var was=last_sample
    super(pilot,t,force)
    if last_sample==was:return
    var edge=pilot.rig.petrel
    stance.append([t,pilot.pitch,pilot.moving,pilot.crouch,6 if edge.on else pilot.selected,pilot.lean,edge.shock])
    while not stance.is_empty() and stance.front()[0]<t-HISTORY:stance.pop_front()


func release(w):
    if live.size()<WIDTH*2:return
    playback=stance.duplicate()
    next_stance=0
    old_time=past[0] if past.size() else .0
    super(w)
    old_time=past[0]


func follow(t):
    node.visible=false
    if not replay_on or past.size()<WIDTH*2 or t>past[-WIDTH] or t<=.0:return
    while step+WIDTH*2<past.size() and t>past[step+WIDTH]:step+=WIDTH
    var b=step+WIDTH
    var k=clampf((t-past[step])/maxf(.0001,past[b]-past[step]),.0,1.)
    var a0=Vector3(past[step+1],past[step+2],past[step+3])
    var a1=Vector3(past[b+1],past[b+2],past[b+3])
    if a0.distance_squared_to(a1)>16.:return
    node.position=a0.lerp(a1,k)
    node.rotation.y=lerp_angle(past[step+4],past[b+4],k)
    node.visible=true
    while next_stance+1<playback.size() and playback[next_stance+1][0]<t:next_stance+=1
    if playback.is_empty() or not actress:return
    var sample=playback[next_stance]
    var next=playback[mini(playback.size()-1,next_stance+1)]
    var mix0=clampf((t-sample[0])/maxf(.0001,next[0]-sample[0]),.0,1.)
    var gait=past[step+5]
    var alpha=lerp_angle(gait,past[b+5],k)
    var pitch=lerpf(sample[1],next[1],mix0)
    var speed=lerpf(sample[2],next[2],mix0)
    var low=lerpf(sample[3],next[3],mix0)
    if sample[4]!=chosen or actress.kind!=sample[4]:
        chosen=sample[4]
        actress.equip(chosen)
    actress.edge_time=lerpf(sample[6],next[6],mix0)
    actress.pose(Diver.READY,clampf(t-old_time,.0,.1),alpha,pitch,speed,low,gait==-1.,peak,sample[5])
    old_time=t


func wrist():
    if actress:return actress.cast_point()
    return node.to_global(Vector3(.14,1.373,-.61))


func projection(w):
    var q=wrist()
    var amount=clampf(w.pilot.camera.global_position.distance_to(node.global_position)-.9,.0,1.)
    if amount<=.01:return
    w.fx.glint(q,(.341+peak*.537)*amount,"cyan")
    w.fx.stamp("filament","cyan",node.position+Vector3.UP*.05,Vector3(.914,.67,.914))
    if peak>.0:w.fx.stamp("s","ice",q,Vector3.ONE*.111*peak)
