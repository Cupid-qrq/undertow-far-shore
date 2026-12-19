extends "res://shore/world/mirror.gd"
const BASE_POINTS=[Vector3(-13.,.0,-6.),Vector3(12.,.0,-6.),Vector3(.0,.0,10.)]
const KEEPERS=[6,7,8,12]
const MUSIC=[10,9,1,11]
const AMBIENCE=[10,9,1,11]
const SIGNALS=[Vector3(-15.,.0,11.),Vector3(14.,.0,12.),Vector3(-14.,.0,-13.),Vector3(15.,.0,-14.),Vector3(.0,.0,-17.),Vector3(16.,.0,.0),Vector3(-16.,.0,.0),Vector3(.0,.0,17.)]
const FIELD_NAMES=["朱弦观","沉钟海沟","天街渡口","残阳熔炉"]
const FIELD_ID=["autumn","drowned","fair","crucible"]
var map_number=0
var cache_nodes=[]
var pads=[]
var pickup_roots=[]
var trip=0
var rendezvous=[]
var launchpad=[]
var drifter
var boss_pillar
var trail=[]
var floor_sigils=[]
var echo_gate
var wisp={}
var arc_lamps=[]
var safe_sea=-3.7
var approach=Vector3(0,0,18.7)
var spawning=[]
var patrol_floor=ZERO
var swirl=0.
var truce=.0
var tracker=0
var mapping=[]
var cameo
var underlit=[]
var buoys=[]


func outpost():
    fall_limit=safe_sea
    marker(approach+UP*.19,Vector3(.0,3.4,-14.),FIELD_NAMES[map_number])
    span(ZERO,"charter","巡航委托","",{"phase_1":[],"phase_2":[]})
    for v in rendezvous:
        var node=at(self,v)
        var top=at(node,UP*.051)
        for n in [4.6,4.48,3.934]:
            part("filament",ZERO,Vector3.ONE*n,"hotgold" if n>4. else "gold",ZERO,false,top)
        for j in 24:
            var f=Basis(UP,TAU*j/24.)
            box(f.z*2.091,Vector3(.11,.057,.167 if j%3 else .378),"match",f,false,top)
        var crystal=at(node,UP*1.271)
        part("e",ZERO,Vector3.ONE*.429,"hotgold",Vector3(.785,.785,.785),false,crystal)
        for k in 3:part("filament",ZERO,Vector3.ONE*(.793+.079*k),"tealmat",Vector3(.0,.0,Q*k*.62),false,crystal)
        pads.append([node,top,crystal])
        node.visible=false
    for j in range(3):
        var node=at(self,ZERO)
        var cap=at(node)
        for k in range(3):
            part("o",ZERO,Vector3.ONE*(.459+.047*k),"brass",Vector3(.0,k*.74,k*.54),true,cap)
        part("s",ZERO,Vector3(.253,.47,.253),"jade",ZERO,false,node)
        part("filament",ZERO,Vector3.ONE*.864,"ice",Vector3(Q,0.,0.),false,cap)
        pickup_roots.append([node,cap])
        node.visible=false
    echo_gate=at(self,ZERO)
    for j in range(4):
        part("filament",UP*(j*.071),Vector3.ONE*(6.042+j*.372),"jade" if j==0 else "quartz",ZERO,false,echo_gate)
    var light=point(UP*.6,"42eaca",2.86,3.57,echo_gate)
    echo_gate.visible=false
    var kit0=foundry()
    drifter=kit0.mount("firefly",echo_gate,kit0.material("ffa726","67ffe4","92f3e1",1.44,.51))
    drifter.position.y=1.63
    drifter.scale=Vector3.ONE*1.83
    # Floating energy capsules are pooled and recycled by the contract.
    for j in 28:
        var n=at(self)
        var b=at(n)
        part("e",ZERO,Vector3.ONE*.368,"jade",Vector3(.0,.0,.785),false,b)
        for k in 2:
            part("filament",ZERO,Vector3.ONE*(.664+.134*k),"hotgold" if k else "ice",Vector3(Q*k,.0,.785),false,b)
        part("filament",-UP*.712,Vector3.ONE*.867,"tealmat",ZERO,false,n)
        cache_nodes.append([n,b])
        n.visible=false
    frame(approach+UP*1.731,Vector3(.0,3.9,-9.2))
    frame(Vector3(-11.7,2.11,13.2),Vector3(.0,3.11,-2.14),66.)
    frame(Vector3(13.,2.19,-11.16),Vector3(-3.,4.,1.73),63.)
    frame(Vector3(-19.,8.51,-4.1),Vector3(2.,3.,6.),62.)
    frame(Vector3(.0,2.43,.0),Vector3(-1.77,15.14,-34.),74.)
    frame(Vector3(7.25,1.681,11.2),Vector3(-7.11,2.61,-19.8),60.)
    frame(Vector3(-30.31,42.47,36.11),Vector3(.0,2.,-.661),66.)
    frame(Vector3(3.7,2.61,-13.72),Vector3(-3.,3.31,9.6),66.)
    if spawning.is_empty():spawning.assign(SIGNALS)
    if trail.is_empty():trail=[Vector3(.0,.0,13.1),Vector3(-11.,.0,6.),Vector3(-12.,.0,-5.),Vector3(.0,.0,-11.),Vector3(13.,.0,-4.),Vector3(.0,.0,6.)]


func perimeter(a,b,h=2.141):
    var v=(a+b)*.5
    var dir=b-a
    var yaw=atan2(-dir.z,dir.x)
    collision(v+UP*h*.5,Vector3(dir.length()+.034,h,.233),Vector3(.0,yaw,.0))


func slabs(mid,span,count0,mat,thick=.781,level=.0):
    var size=Vector2(span.x/count0.x,span.y/count0.y)
    ground(mid,span.x,span.y,mat,thick)
    for j in count0.x:
        for k in count0.y:
            var p=mid+Vector3(size.x*(j+.5-count0.x*.5),.017+level,size.y*(k+.5-count0.y*.5))
            box(p,Vector3(size.x-.061,.044,size.y-.061),mat)


func bezel(p,r,hue,span=TAU,slices=84,width=.076,angle=.0,parent=null):
    var a=p+EAST.rotated(UP,angle)*r
    for j in slices:
        var v=p+EAST.rotated(UP,angle+span*(j+1.)/slices)*r
        line(a,v,width,hue,parent)
        a=v


func high_hooks(width,height):
    for k in [-1.,1.]:
        var q=Vector3(k*width,height,0.)
        hook(q+UP*2.414,q+UP*.414)
        hook(Vector3(k*8.,8.4,-14.),Vector3(k*7.,.3,-12.))
        for j in [-1.,1.]:
            var a=q+SOUTH*4.41*j
            var b=q-UP*height+SOUTH*13.5*j
            slope(a,b,5.863,"grate",.28,.225,"brass")


func site_tick(dt):
    var t=elapsed
    for j in pads:
        if j[0].visible:
            j[2].rotation.y=t*2.051
            j[2].position.y=1.32+.249*sin(t*2.91)
            j[1].rotation.y=t*.691
    for j in cache_nodes:
        if j[0].visible:
            j[1].rotation=Vector3(t*.93,t*2.381,t*.38)
            j[1].position.y=sin(t*3.771+j[0].position.z)*.153
    if echo_gate and echo_gate.visible:
        drifter.position.y=1.731+.164*sin(t*3.98)
        drifter.rotation.z=.094*cos(t*5.)
    for n in arc_lamps:
        n[0].light_energy=n[1]*(1.+.057*sin(t*3.421+n[2])+.087*sin(7.134*t+n[2]*2.))


func trial_objective_map():
    for a in pads:
        a[0].visible=false
        a[2].visible=true
    for a in cache_nodes:a[0].visible=false
    echo_gate.visible=false
    if cameo:clear_cameo()


func clear_cameo():
    if is_instance_valid(cameo):cameo.queue_free()
    cameo=null


func is_safe(p):
    return p.y>-.71 and absf(p.x)<24.7 and absf(p.z)<24.7


func lost(p):
    return p.y<safe_sea or absf(p.x)>53. or absf(p.z)>54.
