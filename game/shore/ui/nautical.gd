extends RefCounted
# The chart is projected from the same oriented boxes the diver walks on.
# Rebuild only on opening, zooming or changing course. No physics queries per frame.
const WATER=Color("06161f")
const DECK=Color("16383e")
const SAND=Color("2c5353")
const HOUSES=Color("10272e")
const EDGE=Color("45686b")
const LINE=Color("74b3ae")
const DANGER=Color("ff7057")
const LIGHT=Color("ffe3a6")
const FLAT=Vector3(1.,.0,1.)
var foreign=0
var focus=Vector2.INF
var bounds=Rect2()
var origin=Vector2.ZERO
var factor=.0
var display=0
var entries=[]
var detail=Rect2()
var edges=[]
var chart_colors=[]
var panels=[]
var roam=Vector2.ZERO
var drag=false
var frame_box=Rect2()
var station=-1
var fresh=true
var nav=[]
var north=true
var goal_hint=Vector2.ZERO
var size_ref=Vector2.ZERO


func point(p):
    return Vector2(p.x,p.z)


func project(p):
    return origin+point(p)*factor


func invalidate():
    fresh=true
    drag=false
    roam=Vector2.ZERO
    display=0


func choose(x):
    fresh=true
    roam=Vector2.ZERO
    display=posmod(x,3)


func input_event(e):
    if e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D,KEY_EQUAL,KEY_MINUS]:
        choose(display+(-1 if e.keycode in [KEY_LEFT,KEY_A,KEY_MINUS] else 1))
        return true
    if e is InputEventMouseButton:
        if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:drag=false
        if e.pressed and bounds.has_point(e.position):
            if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
                choose(clampi(display+(1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1),0,2))
                return true
            if e.button_index==MOUSE_BUTTON_LEFT:
                drag=true
                return true
            if e.button_index==MOUSE_BUTTON_RIGHT:
                roam=Vector2.ZERO
                fresh=true
                return true
    if e is InputEventMouseMotion and drag:
        if e.button_mask&MOUSE_BUTTON_MASK_LEFT:
            roam-=e.relative/maxf(.01,factor)
            fresh=true
            return true
        drag=false
    return false


func layout(w,area):
    foreign=w.site.get_instance_id()
    station=w.camp
    focus=point(w.pilot.position)
    bounds=area
    var center=area.get_center()
    var a=Rect2(focus,Vector2.ONE)
    nav.clear()
    nav.append(w.site.spawn_point)
    for item in w.site.route:
        if item.has("via"):nav.append_array(item.via)
        nav.append(item.p)
        for pt in item.get("stops",[]):
            if pt is Vector3:a=a.expand(point(pt))
    for obj in w.site.trinkets:a=a.expand(point(obj[0]))
    for pt in nav:a=a.expand(point(pt))
    a=a.grow(6.)
    if display==0:
        var bias=Vector2.ZERO
        if w.next_signal.is_finite():bias=(point(w.next_signal)-focus).limit_length(29.)*.46
        else:bias=Vector2.UP*4.
        factor=(area.size.y-12.)/74.
        goal_hint=focus+bias
    elif display==1:
        goal_hint=focus
        factor=(area.size.y-10.)/36.
    else:
        goal_hint=a.get_center()
        factor=minf((area.size.x-54.)/maxf(51.,a.size.x),(area.size.y-74.)/maxf(56.,a.size.y))
    var aim=(goal_hint+roam).clamp(a.position,a.end)
    roam=aim-goal_hint
    origin=center-aim*factor
    detail=Rect2((area.position-origin)/factor,area.size/factor)
    panels.clear()
    for shape in w.site.find_children("*","CollisionShape3D",true,false):
        if shape.disabled:continue
        if shape.shape is BoxShape3D:silhouette(w,shape)
        elif shape.shape is CylinderShape3D:
            var r=shape.shape.radius
            var m=shape.global_position
            if not detail.grow(r+.1).has_point(point(m)):continue
            var poly=PackedVector2Array()
            for j in 64:poly.append(project(m)+Vector2.from_angle(j*TAU/64.)*(r*factor))
            emit_panel(poly,m.y+shape.shape.height*.5,SAND,EDGE)
    panels.sort_custom(func(q,b):return q[0]<b[0])
    fresh=false


func silhouette(w,shape):
    var half=shape.shape.size*.5
    var m=shape.global_transform
    var top=m.origin+m.basis.y*half.y
    var height=top.y
    var dist=height-w.pilot.position.y
    if dist< -9.5 and display!=2:return
    if half.x*half.z<.16 and display!=1:return
    var r=Vector2(half.x,half.z).length()
    if not detail.grow(r+.1).has_point(point(m.origin)):return
    var span_x=point(m.basis.x)*half.x
    var span_z=point(m.basis.z)*half.z
    var pos=project(top)
    if span_x.length_squared()*span_z.length_squared()<.0000004:return
    var x=span_x*factor
    var z=span_z*factor
    var wide=half.x*half.z>2.3
    var floor0=wide and (half.y<1.14 or absf(dist)<.36)
    var color=DECK.lerp(SAND,clampf(.28+dist*.066,.0,1.)) if floor0 else HOUSES
    var stroke=EDGE if floor0 else Color("2e555a")
    if display!=2 and absf(dist)>6.5:
        color=WATER.lerp(color,.56)
        stroke=WATER.lerp(stroke,.61)
    var poly=PackedVector2Array([pos-x-z,pos+x-z,pos+x+z,pos-x+z])
    emit_panel(poly,height+(.0 if floor0 else .12),color,stroke)


func emit_panel(poly,height,color,stroke):
    var result=Geometry2D.intersect_polygons(poly,framing(bounds.grow(-1.)))
    for ring in result:
        if ring.size()<3 or absf((ring[1]-ring[0]).cross(ring[2]-ring[0]))<.001:continue
        var edge=ring.duplicate()
        edge.append(ring[0])
        panels.append([height,ring,color,stroke,edge])


func framing(box):
    return PackedVector2Array([box.position,Vector2(box.end.x,box.position.y),box.end,Vector2(box.position.x,box.end.y)])


func segment(ui,a,b,c,width,dotted=false):
    var line=PackedVector2Array([project(a),project(b)])
    if line[0].distance_squared_to(line[1])<1.:return
    for s in Geometry2D.intersect_polyline_with_polygon(line,framing(bounds.grow(-1.))):
        if s.size()<2:continue
        if dotted:ui.draw_dashed_line(s[0],s[1],c,width,6.)
        else:ui.draw_line(s[0],s[1],c,width,true)


func edge(ui,where,paint):
    var p=bounds.get_center()
    var delta=where-p
    var lim=bounds.size*.5-Vector2.ONE*21.
    var f=maxf(absf(delta.x)/lim.x,absf(delta.y)/lim.y)
    if f<1.:return where
    var v=delta.normalized()
    var spot=p+delta/f
    ui.chevron(spot+v*10.,v*6.,paint,2.41)
    return spot-v*4.


func compass(ui,w,box):
    if fresh or bounds!=box or foreign!=w.site.get_instance_id() or point(w.pilot.position)!=focus or station!=w.camp:
        layout(w,box)
    var frame=box.grow(-16.)
    var x=box.position.x
    var y=box.position.y
    var right=box.end.x
    var bottom=box.end.y
    ui.rect(x,y,box.size.x,box.size.y,WATER)
    if w.current_zone in [0,4] and w.session_type=="campaign":
        for sheet in w.site.hydrography:
            var extent=sheet[0]
            var available=detail.intersection(extent)
            if not available.has_area():continue
            var scale=sheet[1].get_size()/extent.size
            ui.draw_texture_rect_region(sheet[1],Rect2(origin+available.position*factor,available.size*factor),Rect2((available.position-extent.position)*scale,available.size*scale))
    for part in panels:
        ui.draw_colored_polygon(part[1],part[2])
        ui.draw_polyline(part[4],part[3],1.2,true)
    var unit=10. if display==0 else (5. if display==1 else 25.)
    var step=unit*factor
    var cursor=x+fposmod(origin.x-x,step)
    while cursor<right:
        ui.stroke(cursor,y,cursor,bottom,ui.tint(LINE,.118))
        ui.stroke(cursor,y,cursor,y+6.,ui.tint(LINE,.61),1.6)
        ui.stroke(cursor,bottom,cursor,bottom-5.,ui.tint(LINE,.47),1.6)
        cursor+=step
    cursor=y+fposmod(origin.y-y,step)
    while cursor<bottom:
        ui.stroke(x,cursor,right,cursor,ui.tint(LINE,.12))
        ui.stroke(x,cursor,x+6.,cursor,ui.tint(LINE,.54),1.6)
        ui.stroke(right,cursor,right-5.,cursor,ui.tint(LINE,.41),1.6)
        cursor+=step
    if display==2:
        for j in range(1,nav.size()):segment(ui,nav[j-1],nav[j],ui.tint(ui.LINEN,.39),1.5,true)
    var track=w.breadcrumb
    if track.size()>=2:
        for j in range(1,track.size()):
            segment(ui,track[j-1],track[j],ui.tint(ui.SEAFOAM,.64),2.)
    for i in w.site.rest_points.size():
        var a=w.site.rest_points[i]
        var c=project(a[0])
        if frame.has_point(c):
            var hue=ui.SEAFOAM if i<=station else ui.HAZE
            if display!=1:
                ui.rect(c.x-3.,c.y-3.,6.,6.,hue)
                ui.border(c.x-7.,c.y-7.,14.,14.,hue,1.45)
                if c.y>y+59. and c.x+161.<right and (c.distance_to(project(w.pilot.position))>42. or display==2):
                    ui.write(a[3].left(8),c.x+16.,c.y+7.,17,hue,ui.cn,0,true)
    if w.current_zone==4:
        for heater in w.site.hotzones:
            var c=project(heater[0])
            var r=heater[1]*factor
            if not frame.has_point(c):continue
            if box.grow(-r-1.).has_point(c):
                ui.disk(c.x,c.y,r,ui.tint(ui.SIGNAL,.106))
                ui.disk(c.x,c.y,r,ui.tint(ui.SIGNAL,.47),1.4)
            ui.disk(c.x,c.y,6.,ui.SIGNAL)
            ui.stroke(c.x-3.,c.y,c.x+3.,c.y,ui.LINEN,2.)
            ui.stroke(c.x,c.y-3.,c.x,c.y+3.,ui.LINEN,2.)
    for a in w.site.anchors:
        var c=project(a.p)
        if frame.has_point(c):
            ui.disk(c.x,c.y,6.,ui.FIREFLY,2.)
            ui.disk(c.x,c.y,2.,LIGHT)
    for a in w.site.trinkets:
        var c=project(a[0])
        var id=a[1]
        var collected=w.app.atlas.has_memory(id)
        if not collected and not (w.scouted & (1<<id)):continue
        if frame.has_point(c):
            var color=ui.MUTE if collected else ui.SEAFOAM
            ui.disk(c.x,c.y,13.,ui.tint(WATER,.81))
            ui.disk(c.x,c.y,10.,color,2.)
            for j in range(-1,2):
                var d=6. if j==0 else 3.
                ui.stroke(c.x+j*4.,c.y-d,c.x+j*4.,c.y+d,color,1.93)
    for d in w.foes:
        if d.gone:continue
        if not d.boss and not d.seen and d.exposed<=.0:continue
        var c=project(d.position)
        if frame.has_point(c):
            ui.diamond(c,10. if d.boss else 6.,DANGER,true)
            if d.boss:ui.disk(c.x,c.y,13.,DANGER,1.5)
    var targets=[]
    if w.next_signal.is_finite():targets.append(w.next_signal)
    for target in w.milestones:
        if targets.size()>3:break
        if not targets or target[0].distance_to(targets[0])>4.:targets.append(target[0])
    for dest in targets:
        var c=edge(ui,project(dest),ui.FIREFLY)
        ui.diamond(c,14.,ui.FIREFLY,false,2.2)
        ui.diamond(c,5.,ui.FIREFLY,true)
    var user=edge(ui,project(w.pilot.position),ui.SEAFOAM)
    var dir=Vector2.UP.rotated(-w.pilot.yaw)
    var v=Vector2(-dir.y,dir.x)
    ui.disk(user.x,user.y,19.,ui.tint(ui.SEAFOAM,.29))
    ui.draw_colored_polygon(PackedVector2Array([user+dir*15.,user-dir*9.+v*10.,user-dir*5.,user-dir*9.-v*10.]),ui.LINEN)
    ui.border(x,y,box.size.x,box.size.y,ui.tint(LINE,.51))
    ui.write("N",x+37.,y+39.,18,ui.LINEN,ui.Fixed,1,true)
    ui.chevron(Vector2(x+37.,y+60.),Vector2.UP*10.,ui.LINEN,2.74)
    ui.stroke(x+37.,y+58.,x+37.,y+80.,ui.LINEN,1.88)
    ui.stroke(x+23.,bottom-26.,x+23.+step,bottom-26.,LIGHT,3.)
    ui.write("%d m"%int(unit),x+24.,bottom-37.,16,LIGHT,ui.Fixed,0,true)
    ui.rect(right-155.,y+13.,141.,36.,ui.tint(ui.BLACK,.76))
    ui.write(["周边水域","精细海图","全章航线"][display],right-84.,y+39.,18,ui.PARCHMENT,ui.cn_bold,1)
