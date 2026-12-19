extends RefCounted

# Local navigation is rebuilt at each encounter, so foot placement follows
# this chapter's generated ground and current door states.
const UP=Vector3.UP
const FLAT=Vector3(1.,.0,1.)
const SIZE=1.94
const COUNT=16
var graph=AStar3D.new()
var center=Vector3.ZERO
var cells={}
var serial=0
var valid=false

func sample(w,p,rise,depth):
    var q=w.trace(p+UP*rise,p-UP*depth)
    if q.is_empty() or q.normal.y<.582 or w.site.lost(q.position):return Vector3.INF
    return q.position


func clear(w,a,b,rad=.0):
    if not w.trace(a,b).is_empty():return false
    if rad<.02:return true
    var offset=(b-a).cross(UP).normalized()*rad
    return w.trace(a+offset,b+offset).is_empty() and w.trace(a-offset,b-offset).is_empty()


func bake(w,p):
    graph.clear()
    cells.clear()
    center=p
    serial=0
    for z in range(-COUNT,COUNT+1):
        for x in range(-COUNT,COUNT+1):
            var k=Vector2i(x,z)
            var q=p+Vector3(x,0.,z)*SIZE
            var floor_p=sample(w,q,3.3,6.65)
            if not floor_p.is_finite():continue
            if absf(floor_p.y-p.y)>5.9:continue
            var point=floor_p+UP*.846
            if not w.trace(floor_p+UP*.19,point+UP*.76).is_empty():continue
            graph.add_point(serial,point)
            cells[k]=serial
            for delta in [Vector2i(-1,0),Vector2i(0,-1),Vector2i(-1,-1),Vector2i(1,-1)]:
                var prev=cells.get(k+delta,-1)
                if prev<0:continue
                var b=graph.get_point_position(prev)
                if absf(point.y-b.y)>1.373:continue
                if clear(w,point,b,.29):graph.connect_points(serial,prev)
            serial+=1
    valid=serial>2


func nearest(w,p):
    var c=Vector2i(roundi((p.x-center.x)/SIZE),roundi((p.z-center.z)/SIZE))
    var id=-1
    var best=INF
    for x in range(-2,3):
        for z in range(-2,3):
            var idx=cells.get(c+Vector2i(x,z),-1)
            if idx<0:continue
            var point=graph.get_point_position(idx)
            var dist=p.distance_squared_to(point)
            if dist<best and w.trace(p,point).is_empty():
                id=idx
                best=dist
    return graph.get_closest_point(p) if id<0 else id


func pursue(w,start,goal,rad):
    if not valid:return goal
    var ia=nearest(w,start)
    var ib=nearest(w,goal)
    if ia<0 or ib<0:return goal
    var route=graph.get_point_path(ia,ib,true)
    for i in range(mini(8,route.size()-1),-1,-1):
        if clear(w,start,route[i],minf(.58,rad)):return route[i]
    return goal


func resolve(w,origin,foot,h):
    var pos=origin
    for j in 24:
        var phi=2.39996*j
        var ring=sqrt(j)*1.06
        var option=origin+Vector3(cos(phi),0.,sin(phi))*ring
        var q=sample(w,option,1.42,9.3)
        if not q.is_finite():continue
        pos=q+UP*maxf(h,.661)
        if not foot:pos.y=maxf(pos.y,origin.y)
        if not w.trace(q+UP*.22,pos+UP*.336).is_empty():continue
        var fit=true
        for dir in [Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD]:
            if not w.trace(pos,pos+dir*.5).is_empty():fit=false
        if fit:return pos
    return origin+UP*maxf(.0,h)
