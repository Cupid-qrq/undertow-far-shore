extends RefCounted

# Import the original sub-mesh pivot hierarchy once, then instance groups in cells.
const LEAF = preload("res://shore/shaders/leaves.gdshader")
const NAMES = {
    "cliff":"coastal_cliff_02","bluff":"coastal_cliff_01","karst":"namaqualand_cliff_01",
    "outcrop":"coast_rocks_05","moss":"rock_moss_set_02","rock":"rock_09",
    "tree":"island_tree_02","jac":"jacaranda_tree","log":"dead_tree_trunk",
    "fern":"fern_02","leaf":"shrub_sorrel_01","shrub":"shrub_03","weed":"weed_plant_02",
    "daisy":"flower_empodium","gold":"flower_gazania","houseplant":"potted_plant_04",
    "crate":"wooden_crate_01","pier":"modular_wooden_pier","cask":"wooden_barrels_01",
    "oil":"vintage_oil_lamp","stool":"folding_wooden_stool","ladder":"wooden_ladder_02",
    "trash":"trashbag","barrel":"barrel_03","gen":"portable_generator","card":"cardboard_box_01",
    "bench":"painted_wooden_bench","chair":"painted_wooden_chair_01","table":"small_wooden_table_01",
    "pot":"planter_pot_clay","screen":"chinese_screen_panels","round":"chinese_stool",
    "tea":"chinese_tea_table","seat":"chinese_armchair","chimes":"chinese_chandelier",
    "pole":"modular_electricity_poles","block":"modular_urban_apartments_facade",
    "fire":"modular_fire_escape","meter":"utility_box_02","lowpost":"street_lamp_02","post":"street_lamp_01",
    "powerbox":"power_box_01","lamp":"wooden_lantern_01","binocular":"binoculars","case":"vintage_suitcase",
    "radio":"vintage_radio_transceiver","tape":"portable_cassette_player","hat":"fishermans_hat",
    "clock":"wall_clock","desk":"desk_lamp_arm_01","tool":"metal_toolbox","pendant":"hanging_industrial_lamp"
}
const FOLIAGE=["tree","jac","fern","leaf","shrub","weed","daisy","gold"]
const SPLIT=["moss","fern","leaf","shrub","weed","daisy","gold","block","pole","pier","fire"]
var library={}
var instances={}
var leaf_colors={}
var num=0
var cell=26.


func fetch(key):
    if library.has(key):
        return library[key]
    var folder=NAMES[key]
    var path="res://shore/props/%s/%s.gltf"%[folder,folder]
    var prefab=load(path).instantiate()
    var parts=[]
    gather(prefab,Transform3D.IDENTITY,parts,key)
    prefab.free()
    library[key]=parts
    return parts


func gather(node,base,parts,key):
    if node is Node3D:
        base=base*node.transform
    if node is MeshInstance3D and node.mesh:
        var mesh=node.mesh
        for s in mesh.get_surface_count():
            var mat=mesh.surface_get_material(s)
            if not mat is StandardMaterial3D:
                continue
            if key in FOLIAGE and (key not in ["tree","jac"] or "leav" in mat.resource_name.to_lower()):
                if s==0 and mesh.has_meta(&"foliage"):
                    continue
                var leaf=ShaderMaterial.new()
                leaf.shader=LEAF
                leaf.set_shader_parameter("pigment",mat.albedo_texture)
                leaf.set_shader_parameter("grain",mat.roughness_texture)
                leaf.set_shader_parameter("relief",mat.normal_texture)
                var src="res://shore/matter/%s_a.jpg"%NAMES[key]
                leaf.set_shader_parameter("mask",ResourceLoader.exists(src))
                if ResourceLoader.exists(src):
                    leaf.set_shader_parameter("cutout",load(src))
                leaf.set_shader_parameter("dye",leaf_colors.get(key, Color("ecffda")))
                leaf.set_shader_parameter("amplitude",.066 if key in ["tree","jac"] else .037)
                leaf.set_shader_parameter("crown",key in ["tree","jac"])
                mesh.surface_set_material(s,leaf)
                mesh.set_meta(&"foliage",true)
            elif "glass" in mat.resource_name.to_lower():
                mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
                mat.albedo_color=Color(.3,.53,.63,.28)
                mat.roughness=.18
            else:
                mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
        parts.append([mesh,base,str(node.name),base*mesh.get_aabb()])
    for c in node.get_children():
        gather(c,base,parts,key)


func group(key,variant):
    var parts=fetch(key)
    if variant is String:
        return parts.filter(func(par):return variant in par[2])
    if variant>=0 or key in SPLIT:
        return [parts[maxi(0,variant)%parts.size()]]
    return parts


func bounds(parts):
    var b=parts[0][3]
    for par in parts:
        b=b.merge(par[3])
    return b


func stamp(parent,key,p,scale,rot,variant=-1,cast=true,lod=1.,pivots=false):
    var parts=group(key,variant)
    var b=bounds(parts)
    var frame=rot if rot is Basis else (Basis.from_euler(rot) if rot is Vector3 else Basis(Vector3.UP,float(rot)))
    var offset=Vector3.ZERO
    if not pivots:
        offset=b.get_center()
        offset.y=b.position.y
    if not scale is Vector3:
        scale=Vector3.ONE*scale
    frame=frame*Basis.from_scale(scale)
    var t=Transform3D(frame,p-frame*offset)
    var radius=0.
    if key in ["daisy","gold","leaf","weed","fern","shrub"]:
        radius=56.
    elif key in ["rock","card","trash","pot","cask"]:
        radius=117.
    var tile=Vector2i(floor(p.x/cell),floor(p.z/cell))
    for par in parts:
        var k=[parent,par[0],cast,lod,tile,radius]
        if not instances.has(k):instances[k]=[]
        instances[k].append(t*par[1])
    num+=1
    return b.size*scale


func flush():
    for k in instances:
        var transforms=instances[k]
        var node
        if transforms.size()==1:
            node=MeshInstance3D.new()
            node.mesh=k[1]
            node.transform=transforms[0]
        else:
            node=MultiMeshInstance3D.new()
            var m=MultiMesh.new()
            m.transform_format=MultiMesh.TRANSFORM_3D
            m.mesh=k[1]
            m.instance_count=transforms.size()
            for i in transforms.size():m.set_instance_transform(i,transforms[i])
            node.multimesh=m
        if not k[2]:node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.lod_bias=k[3]
        if k[5]>0.:
            node.visibility_range_end=k[5]
            node.visibility_range_end_margin=9.
        k[0].add_child(node)
    instances.clear()
