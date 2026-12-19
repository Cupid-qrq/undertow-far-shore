extends RefCounted
const GRASS=preload("res://shore/shaders/pampas.gdshader")
const STRATA=preload("res://shore/shaders/strata.gdshader")

static func tuft(seed_num):
    var r=RandomNumberGenerator.new()
    r.seed=seed_num
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in 19:
        var a=r.randf_range(0.,TAU)
        var o=Vector3(cos(a),0.,sin(a))
        var w=o.cross(Vector3.UP)
        var plume=i%7==0
        var foot=o*sqrt(r.randf())*.28
        foot.y=-.043
        var h=r.randf_range(.16,.41)+(.21 if plume else .0)
        var bend=r.randf_range(.03,.275)
        var widths=[.009,.009,.004,.001] if not plume else [.009,.004,.016,.001]
        var shade=r.randf_range(.63,1.27)
        var u=float(plume)*.98+.01
        for j in 3:
            var t0=float(j)*.33333
            var t1=float(j+1)*.33333
            var m0=foot+Vector3.UP*h*t0+o*bend*t0*t0
            var m1=foot+Vector3.UP*h*t1+o*bend*t1*t1
            var n=Vector3.UP-o*.77
            for index in [0,1,2,1,3,2]:
                var top=index>=2
                var side=1. if index%2 else -1.
                var tip=m1 if top else m0
                st.set_uv(Vector2(u,t1 if top else t0))
                st.set_normal((n+w*side*.38).normalized())
                st.set_color(Color(shade,.9,.9))
                st.add_vertex(tip+w*side*widths[j+(1 if top else 0)])
    st.index()
    return st.commit()


static func clump(kit,name,colors):
    var grass=ShaderMaterial.new()
    grass.shader=GRASS
    for j in 3:grass.set_shader_parameter(["roots","blades","heads"][j],Color(colors[j]))
    kit.palette[name]=grass
    if not kit.shapes.has("tuft"):
        kit.shapes["tuft"]=tuft(123076)


static func ridge_mat(kit,id,tint,top,snow):
    if kit.palette.has(id):return
    var mat=ShaderMaterial.new()
    mat.shader=STRATA
    mat.set_shader_parameter("noise",kit.noise)
    mat.set_shader_parameter("tone",Color(tint))
    mat.set_shader_parameter("crown",Color(top))
    mat.set_shader_parameter("bedrock",kit.atlases.rock[0])
    mat.set_shader_parameter("normal_tex",kit.atlases.rock[1])
    mat.set_shader_parameter("snowline",snow)
    kit.palette[id]=mat


static func column(seed_num,flute=.62):
    var sides=35
    var rings=22
    var points=PackedVector3Array()
    var uv=PackedVector2Array()
    var indices=PackedInt32Array()
    var r=RandomNumberGenerator.new()
    r.seed=seed_num
    var phase=r.randf_range(-PI,PI)
    var rake=Vector3(r.randf_range(-.412,.412),0.,r.randf_range(-.412,.412))
    for j in rings+1:
        var y=float(j)/rings
        var ledge=r.randf_range(.937,1.066)
        for i in sides:
            var a=TAU*float(i)/sides
            var out=Vector3(cos(a),.0,sin(a))
            var fold=sin(a*5.+phase)*.129+cos(a*13.+phase*.23)*.096+sin(3.*a+phase*1.48)*.184
            var lip=(.69+.085*cos(phase*2.)+.14*cos(y*11.+phase))*(1.-y*(.39+.36*sin(phase)))+.53*pow(1.-y,8.)+.115
            lip*=1.-pow(y,7.+5.*sin(phase))
            var offset=out*lip*(1.+fold+r.randf_range(-.065,.065))*ledge+rake*y
            offset.y=y*(.82+fold*.212+sin(a*2.+phase)*.061)+r.randf_range(-.021,.021)
            if j==rings:offset=rake+Vector3.UP*(.93+.07*sin(phase))
            points.push_back(offset)
            uv.push_back(Vector2(a,y))
            if j>0:
                var k=j*sides+i
                var m=j*sides+(i+1)%sides
                indices.append_array([k-sides,m-sides,k,m-sides,m,k])
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=points
    arrays[Mesh.ARRAY_TEX_UV]=uv
    arrays[Mesh.ARRAY_INDEX]=indices
    var tool=SurfaceTool.new()
    tool.create_from_arrays(arrays)
    tool.deindex()
    tool.set_smooth_group(-1)
    tool.generate_normals()
    tool.generate_tangents()
    return tool.commit()
