extends RefCounted

const GROW=preload("res://shore/shaders/orchard.gdshader")
const PALETTE={
    "leaves":["054635","90bc33",.23,.16,.62],
    "leaf":["00372e","77bd33",.13,.066,.73],
    "stem":["336229","a2c856",.0,.02,.33],
    "bloom":["c62214","ffb411",.47,.059,.09],
    "petal":["fe5181","ffcfbd",.62,.031,.32],
    "bark":["2d2b21","8f834a",.0,.0,.0]
}

var kit
var scene
var library={}
var mats={}
var tiles={}
var random=RandomNumberGenerator.new()
var plants=0


func init(s):
    scene=s
    kit=s.kit
    random.seed=153904
    for id in PALETTE:
        var params=PALETTE[id]
        var mat=ShaderMaterial.new()
        mat.shader=GROW
        mat.set_shader_parameter("grain",kit.noise)
        mat.set_shader_parameter("bark",kit.atlases.cedar[0])
        mat.set_shader_parameter("relief",kit.atlases.cedar[1])
        mat.set_shader_parameter("mulch",kit.atlases.garden[0])
        mat.set_shader_parameter("type",0 if id=="bark" else 1)
        mat.set_shader_parameter("base",Color(params[0]))
        mat.set_shader_parameter("tip",Color(params[1]))
        mat.set_shader_parameter("emission",params[2])
        mat.set_shader_parameter("motion",params[3])
        mat.set_shader_parameter("curl",params[4])
        mats[id]=mat
    return self


func fetch(id):
    if library.has(id):return library[id]
    var model=load("res://shore/foundry/%s.glb"%id).instantiate()
    var entries=[]
    for n in model.get_children():
        if n is MeshInstance3D:
            var m=n.mesh
            m.surface_set_material(0,mats[str(n.name)])
            entries.append([m,str(n.name)])
    model.free()
    library[id]=entries
    return entries


func put(id,p,scale=1.,yaw=.0,shade=true,root=null):
    var b=yaw if yaw is Basis else Basis.from_euler(yaw) if yaw is Vector3 else Basis(Vector3.UP,yaw)
    var s=scale if scale is Vector3 else Vector3.ONE*scale
    var t=Transform3D(b*Basis.from_scale(s),p)
    var cell=Vector2i(floor(p.x/21.),floor(p.z/21.))
    var ctx=scene if not root else root
    plants+=1
    for m in fetch(id):
        var k=[ctx,m[0],cell,shade,id]
        if not tiles.has(k):tiles[k]=[]
        tiles[k].append(t)


func flush():
    for k in tiles:
        var batch=tiles[k]
        var n=MultiMeshInstance3D.new()
        var mesh=MultiMesh.new()
        mesh.mesh=k[1]
        mesh.transform_format=MultiMesh.TRANSFORM_3D
        mesh.instance_count=batch.size()
        for i in batch.size():mesh.set_instance_transform(i,batch[i])
        n.multimesh=mesh
        k[0].add_child(n)
        if k[4]!="banyan":
            n.visibility_range_end=68. if k[4]!="tendrils" else 103.
            n.visibility_range_end_margin=9.
            n.lod_bias=.67
        if not k[3]:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    tiles.clear()
    library.clear()
