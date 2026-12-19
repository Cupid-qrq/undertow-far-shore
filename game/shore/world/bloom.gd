extends Node3D

const DEEP=preload("res://shore/shaders/moonveil.gdshader")
var maker
var nacre
var clock=.0
var petals=[]
var cone
var veil
var stream
var globe
var crown
var ranges=[]
var aura


func build(bank,forge):
    maker=forge
    nacre=maker.material("c41869","77fcff","e8d4ff",.17,.61,.17)
    crown=maker.mount("lantern",self,nacre)
    for i in 12:
        var m=crown.get_node("petal"+str(i))
        petals.append([m,m.position])
    cone=MeshInstance3D.new()
    add_child(cone)
    var mesh=SurfaceTool.new()
    mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
    var points=[]
    for i in 26:
        var t=i/25.
        var a=t*PI*.531
        for j in 97:
            var b=j*TAU/96.
            var r=sin(a)*(5.74+.303*sin(b*12.)*t)
            var y=cos(a)*3.84+1.24+.267*cos(12.*b)*t
            mesh.set_uv(Vector2(j/96.,t))
            mesh.set_normal(Vector3(sin(b)*sin(a),cos(a),cos(b)*sin(a)))
            mesh.add_vertex(Vector3(r*sin(b),y,r*cos(b)))
            if i and j:
                var k=i*97+j
                for idx in [k-98,k-97,k,k-98,k,k-1]:mesh.add_index(idx)
    cone.mesh=mesh.commit()
    cone.extra_cull_margin=3.
    cone.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    veil=ShaderMaterial.new()
    veil.shader=DEEP
    veil.set_shader_parameter("lace",bank.noise)
    veil.set_shader_parameter("bell",true)
    cone.material_override=veil
    globe=MultiMeshInstance3D.new()
    add_child(globe)
    var strands=SurfaceTool.new()
    strands.begin(Mesh.PRIMITIVE_TRIANGLES)
    for j in 32:
        var t=j/31.
        for s in [-1.,1.]:
            var r=.116+sin(t*16.)*.047
            strands.set_normal(Vector3(0.,.0,-1.))
            strands.set_uv(Vector2(.5+.5*s,t))
            strands.add_vertex(Vector3(s*r*(1.-t*t*.71),-11.08*t,.841*sin(t*2.47)))
        if j:
            var k=j*2
            for idx in [k-2,k-1,k,k-1,k+1,k]:strands.add_index(idx)
    stream=ShaderMaterial.new()
    stream.shader=DEEP
    stream.set_shader_parameter("lace",bank.noise)
    globe.material_override=stream
    var mm=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_custom_data=true
    mm.mesh=strands.commit()
    mm.instance_count=56
    for j in 56:
        var f=Basis(Vector3.UP,TAU*j/56.)
        var v=f.z*(3.66+cos(j*4.13)*1.14)+Vector3.UP*1.54
        var orient=f*Basis(Vector3.UP,1.173*sin(j*3.361))*Basis.from_scale(Vector3(1.1,.86+.287*cos(j*2.81),1.131))
        mm.set_instance_transform(j,Transform3D(orient,v))
        mm.set_instance_custom_data(j,Color(j/56.,.37,.0,1.))
    globe.multimesh=mm
    globe.extra_cull_margin=7.
    globe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    aura=OmniLight3D.new()
    add_child(aura)
    aura.position=Vector3(.0,-2.31,-1.677)
    aura.light_color=Color("ee29ac")
    aura.light_energy=5.18
    aura.omni_range=14.731
    aura.light_volumetric_fog_energy=1.73


func eye_pos():
    return to_global(Vector3(.0,.06,-3.47))


func animate(dt,_vel,wind,impact,kick,_world=null,mode=0):
    clock+=dt
    var t=clock
    for j in petals.size():
        var q=petals[j]
        var a=TAU*(j+.5)/12.
        var lean=sin(t*2.31+j*.523)
        var spin=Basis(Vector3.UP,a)
        var axis=spin.x
        q[0].basis=Basis(axis,.136*lean+.164*wind-.361*kick+.145*mode)
        q[0].position=q[1]+Vector3.UP*.143*cos(t*1.61+j)
    for m in [veil,stream]:
        m.set_shader_parameter("age",t)
        m.set_shader_parameter("flare",wind)
    aura.light_energy=2.8+wind*4.43+1.16*cos(t*2.59)
    nacre.set_shader_parameter("luminosity",.297+.417*wind)
    nacre.set_shader_parameter("impact",impact*.253)
    globe.rotation.y=t*.24
