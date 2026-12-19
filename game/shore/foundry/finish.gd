extends RefCounted

const FINISH=preload("res://shore/shaders/finish.gdshader")
const MaterialBank=preload("res://shore/world/palette.gd")

# Albedo / roughness / metallic / radiant energy / coating type.
# UV1 and UV2 carry the IDs, edge weights and offline hemisphere occlusion.
const SWATCH=[
    ["121923",.39,.53,0.,1.],["1d292f",.31,.63,0.,1.],["0d1318",.57,.17,0.,1.],
    ["425261",.41,.57,0.,1.],["7d858a",.27,.83,0.,1.],["c5c6bf",.24,.8,0.,1.],
    ["cac6ae",.466,.33,0.,1.],["d7e2e1",.326,.42,0.,1.],["fb4617",.36,.36,0.,1.],
    ["f48022",.294,.34,0.,1.],["f0ad38",.44,.31,0.,1.],["cf8551",.28,.71,0.,1.],
    ["efbc6a",.22,.86,0.,1.],["3d5847",.51,.29,0.,1.],["18736f",.36,.42,0.,1.],
    ["23526a",.37,.44,0.,1.],["c11d19",.33,.32,0.,1.],["141821",.72,.045,0.,2.],
    ["28201d",.49,.13,0.,2.],["d34e21",.62,.056,0.,2.],["25303b",.73,.048,0.,2.],
    ["111b21",.86,.098,0.,2.],["0e1015",.58,.22,0.,0.],["297687",.097,.58,.13,3.],
    ["0a1520",.085,.69,0.,3.],["eff2df",.51,.12,0.,1.],["ff2411",.19,.15,5.4,0.],
    ["ff821e",.23,.05,4.65,0.],["ffea9b",.27,.03,3.85,0.],["69ffbb",.16,.21,3.74,0.],
    ["46f7ed",.21,.23,3.51,0.],["92feff",.13,.12,6.05,0.],["9161ff",.27,.25,4.85,0.],
    ["192939",.24,.76,0.,1.],["eddfb9",.26,.36,0.,1.],["731720",.29,.43,0.,1.],
    ["7f4229",.59,.13,0.,2.],["128376",.27,.61,0.,1.],["b61c26",.25,.52,0.,1.],
    ["1a3f9d",.315,.53,0.,1.],["d0e2da",.47,.22,0.,1.],["381831",.21,.53,0.,1.],
    ["ff5925",.28,.31,2.6,0.],["b6f9fe",.18,.26,2.83,0.],["fff6cb",.12,.11,8.7,0.],
    ["79cfff",.16,.09,3.42,0.],["3c3649",.28,.88,0.,1.],["0b1213",.52,.16,0.,0.],
    ["e6e2cb",.48,.29,.19,0.],["ffb22c",.36,.27,.21,0.],["1e3533",.46,.4,0.,1.],
    ["43ffe1",.29,.12,2.16,0.],["c59e65",.54,.15,0.,2.],["a1361b",.55,.12,0.,2.],
    ["603f2a",.71,.06,0.,2.],["c59068",.69,.0,0.,0.],["4b545b",.34,.86,0.,1.],
    ["93a59f",.36,.51,0.,1.],["79d9f8",.26,.49,.53,3.],["fa3742",.175,.26,4.13,0.],
    ["ff3a7d",.26,.16,3.65,0.]
]
var atlas
var kit
var masters={}
var shared={}


func init(bank):
    kit=bank
    MaterialBank.put(kit,["rust","mesh"])
    var pixels=Image.create(64,2,false,Image.FORMAT_RGBAF)
    for i in SWATCH.size():
        var rec=SWATCH[i]
        pixels.set_pixel(i,0,Color(rec[0]).srgb_to_linear())
        pixels.set_pixel(i,1,Color(rec[1],rec[2],rec[3],rec[4]))
    atlas=ImageTexture.create_from_image(pixels)
    return self


func material(tint="e44d1b",highlight="39edef",base="e1e8dc",scale=1.,abrasion=.74,focus=.0):
    var mat=ShaderMaterial.new()
    mat.shader=FINISH
    mat.set_shader_parameter("atlas",atlas)
    mat.set_shader_parameter("wear_map",kit.atlases.rust[0])
    mat.set_shader_parameter("fine_map",kit.atlases.mesh[0])
    mat.set_shader_parameter("patina",kit.noise)
    mat.set_shader_parameter("paint",Color(tint))
    mat.set_shader_parameter("inlay",Color(highlight))
    mat.set_shader_parameter("enamel",Color(base))
    mat.set_shader_parameter("grain_scale",scale)
    mat.set_shader_parameter("distressed",abrasion)
    mat.set_shader_parameter("focus",focus)
    return mat


func mount(key,parent,mat,layer=1,shadow=true):
    if not masters.has(key):
        masters[key]=load("res://shore/foundry/%s.glb"%key)
    var n=masters[key].instantiate()
    parent.add_child(n)
    assign(n,mat,layer,shadow)
    return n


func assign(n,mat,layer,shadow):
    if n is MeshInstance3D:
        n.layers=layer
        n.material_override=mat
        if not shadow:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if layer==2:
            n.ignore_occlusion_culling=true
            n.lod_bias=8.
    for child in n.get_children():assign(child,mat,layer,shadow)
