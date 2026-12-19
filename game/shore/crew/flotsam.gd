extends RefCounted
# Preserve the last pose of individual mechanical parts, with inexpensive
# swept contacts and buoyancy. This pool has no influence on player physics,
# hit testing, collision layers, the campaign random stream or save files.
const Surface=preload("res://shore/shaders/flotsam.gdshader")
const Finish=preload("res://shore/shaders/finish.gdshader")
const UP=Vector3.UP
var debris=[]
var rng=RandomNumberGenerator.new()
var headless=DisplayServer.get_name()=="headless"
var touched=0
var total=0
var peak=0


func reset():
    for piece in debris:
        if is_instance_valid(piece.mesh):piece.mesh.queue_free()
    debris.clear()


func coating(parent,cold):
    var paint=ShaderMaterial.new()
    paint.shader=Surface
    for key in ["atlas","patina","paint","enamel","inlay"]:
        paint.set_shader_parameter(key,parent.get_shader_parameter(key))
    paint.set_shader_parameter("salt",Color("41ecff" if cold else "ff7b28"))
    return paint


func depart(w,d,crit):
    if headless or not d.form or not d.is_visible_in_tree():return
    var tier=int(w.fx.level)
    var eye=w.pilot.camera.global_position
    var origin=d.global_position
    var distance=origin.distance_to(eye)
    if distance>94. or (tier==0 and distance>38.):return
    rng.seed=d.id*98783+int(d.type)*2377+239
    var selected=[]
    # Keep a spread of moving parts rather than sampling only the root,
    # especially for the carriages of the segmented sky train.
    for m in d.form.find_children("*","MeshInstance3D",true,false):
        if not m.mesh or not m.is_visible_in_tree():continue
        if not (m.material_override is ShaderMaterial) or m.material_override.shader!=Finish:continue
        var bounds=m.get_aabb()
        var extent=bounds.size*m.global_basis.get_scale().abs()
        var size=extent.length()
        if size<.107 or size>minf(7.4,distance*.71+.77):continue
        var pivot=bounds.get_center()
        var center=m.to_global(pivot)
        var priority=rng.randf()+.37*minf(size,1.45)
        selected.append([priority,m,center,pivot,extent,size])
    selected.sort_custom(func(a,b):return a[0]>b[0])
    var amount=mini([4,9,15][tier]*(2 if d.boss else 1),selected.size())
    var bound=[12,32,60][tier]
    var cold=crit or w.immersed
    var paints={}
    for j in amount:
        while debris.size()>=bound:debris.pop_front().mesh.queue_free()
        var sample=selected[j]
        var m=sample[1]
        var pt=sample[2]
        var length0=sample[5]
        var out=MeshInstance3D.new()
        var src=m.material_override
        if not paints.has(src):paints[src]=coating(src,cold)
        out.mesh=m.mesh
        out.material_override=paints[src]
        out.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        # One node with the GLB's rotation and its own centre of inertia.
        w.add_child(out)
        out.global_transform=m.global_transform
        var roll=Vector3(rng.randf_range(-1.,1.),rng.randf_range(-1.,1.),rng.randf_range(-1.,1.)).normalized()
        var spread=(pt-origin).normalized()+roll*.58
        var push=(d.velocity*.41+d.knock*.22).limit_length(4.6)
        var speed=rng.randf_range(2.44,7.94)/maxf(1.,sqrt(length0))
        var vel=push+spread*speed+UP*rng.randf_range(2.,5.26)
        var axis=roll.cross(UP).normalized().lerp(roll,.44).normalized()
        var limit=clampf(sample[4][sample[4].min_axis_index()]*.44+.018,.056,.774)
        var lifetime=rng.randf_range(1.56,2.87)*(1.23 if d.boss or w.immersed else 1.)
        debris.append({"mesh":out,"pivot":sample[3],"pt":pt,"basis":m.global_basis,
            "spin":axis,"speed":rng.randf_range(2.7,12.2)/maxf(1.,length0),
            "vel":vel,"r":limit,"length":length0,"life":lifetime,
            "age":.0,"bounces":0,"asleep":false,"cold":cold})
        total+=1
    peak=maxi(peak,debris.size())


func advance(w,dt):
    if dt<=.0:return
    var underwater=w.immersed
    for i in range(debris.size()-1,-1,-1):
        var f=debris[i]
        f.age+=dt
        if f.age>=f.life:
            f.mesh.queue_free()
            debris.remove_at(i)
            continue
        f.mesh.set_instance_shader_parameter("spent",f.age/f.life)
        if f.asleep:continue
        if underwater:
            f.vel*=exp(-1.81*dt)
            f.vel.y+=(1.31-f.length*1.82)*dt
            f.speed*=exp(-.82*dt)
        else:
            f.vel.y-=17.44*dt
            f.vel*=exp(-.44*dt)
        var delta=f.vel*dt
        var dir=delta.normalized()
        var next=f.pt+delta
        var hit=w.trace(f.pt,next+dir*f.r)
        if hit and dir.dot(hit.normal)<-.001:
            next=hit.position+hit.normal*(f.r+.006)
            var impact=-f.vel.dot(hit.normal)
            var along=f.vel.slide(hit.normal)
            f.vel=along*.69+hit.normal*impact*.29
            f.bounces+=1
            touched+=1
            f.speed*=-.56
            if impact>2.3 and f.bounces==1 and not underwater:
                var tint="cyan" if f.cold else "ember"
                var scale0=clampf(impact*.04,.11,.64)
                var cut=(along+hit.normal*2.4).normalized()
                w.fx.ray(hit.position,next+cut*scale0,.021,tint,.079)
            if (hit.normal.y>.55 and f.vel.length_squared()<1.24) or f.bounces>4:
                f.asleep=true
        f.pt=next
        f.basis=Basis(f.spin,f.speed*dt)*f.basis
        f.mesh.global_transform=Transform3D(f.basis,next-f.basis*f.pivot)
