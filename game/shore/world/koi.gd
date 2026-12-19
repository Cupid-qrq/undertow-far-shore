extends Node3D
const Halo=preload("res://shore/shaders/ichor.gdshader")
var bank
var fins=[]
var core
var stroke
var clock=0.
var amp=1.
var rate=1.
var marks=[]
var scale_mm=1.

func place(k,s,light,accent,phase,tempo=1.):
    bank=k
    scale=Vector3.ONE*s
    rate=tempo
    core=ShaderMaterial.new()
    core.shader=Halo
    core.set_shader_parameter("grain",bank.noise)
    core.set_shader_parameter("gild",Color(light))
    core.set_shader_parameter("belly",Color(accent))
    core.set_shader_parameter("phase",phase)
    core.set_shader_parameter("pace",tempo)
    var fin=core.duplicate()
    fin.set_shader_parameter("fin",1.)
    fin.set_shader_parameter("intensity",1.43)
    var profile=[Vector3(0.,.03,.012),Vector3(.034,.432,.052),Vector3(.12,.722,.111),Vector3(.287,.914,.136),
        Vector3(.452,.83,.137),Vector3(.623,.533,.068),Vector3(.706,.298,.012),Vector3(.81,.186,.0),
        Vector3(.89,.083,.0)]
    var body=[]
    for i in 58:
        var u=float(i)/57.*.89
        var index=1
        while index<profile.size()-1 and profile[index].x<u:index+=1
        var a=profile[index-1]
        var b=profile[index]
        var factor=clampf((u-a.x)/(b.x-a.x),.0,1.)
        var r=lerpf(a.y,b.y,factor)
        var y=lerpf(a.z,b.z,factor)
        body.append([Vector3(2.861-7.01*u,y,.0),Vector3.UP*r,Vector3.BACK*r*.653,u])
    strip(body,36,core)
    for side in [-1.,1.]:
        var trail=[]
        var fan=[]
        for i in 23:
            var u=float(i)/22.
            var f=sin(PI*u*.957+.08)
            var tailp=Vector3(-2.43-u*1.74,side*(.04+u*.83),side*.18*sin(PI*u))
            trail.append([tailp,Vector3(.15,.51*side,.0)*(.07+f*u+.11),Vector3.BACK*(f*.079+.016),.74+.31*u])
            var p=Vector3(1.46-1.289*u,-.26-.68*u-.27*sin(u*PI),side*(.42+.816*u))
            fan.append([p,Vector3(.158,.359,.055*side)*f,Vector3.BACK*.06,.241+.177*u])
        strip(trail,12,fin)
        strip(fan,12,fin)
        var whisker=[]
        for i in 17:
            var f=float(i)/16.
            var p=Vector3(2.77+sin(f*PI)*.376-.38*f,-.044-.82*f,side*(.13+f*.46))
            whisker.append([p,Vector3(.026,.0,.0)*(1.-f*.77),Vector3.BACK*.017,.13+f*.42])
        strip(whisker,7,fin)
    var crest=[]
    for i in 28:
        var u=i/27.
        var w=sin(u*PI)
        crest.append([Vector3(1.46-3.87*u,.72+sin(u*PI)*.56-u*.49,.0),Vector3.UP*(.322*w+.02),Vector3.BACK*.059,.28+.53*u])
    strip(crest,12,fin)
    return self


func strip(samples,n,mat):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for row in samples:
        for j in n+1:
            var v=float(j)/n
            var a=v*TAU
            st.set_uv(Vector2(row[3],v))
            st.add_vertex(row[0]+row[1]*cos(a)+row[2]*sin(a))
    for i in range(samples.size()-1):
        for j in n:
            var q=i*(n+1)+j
            for index in [q,q+n+1,q+1,q+1,q+n+1,q+n+2]:st.add_index(index)
    st.generate_normals()
    var child=MeshInstance3D.new()
    child.mesh=st.commit()
    child.material_override=mat
    child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    child.extra_cull_margin=1.3
    add_child(child)
