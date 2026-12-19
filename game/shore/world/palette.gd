extends RefCounted

const SCANS={
    # meters per tile, perceptual roughness, metal, wet fraction, brightness
    "tide":[3.8,.54,.01,.5,1.42],
    "shore":[3.2,.73,.0,.28,1.36],
    "cobbles":[3.2,.54,.02,.44,1.52],
    "garden":[3.2,.71,.0,.42,1.46],
    "soil":[3.8,.84,.01,.26,1.19],
    "shale":[5.4,.77,.0,.25,1.08],
    "zinc":[3.,.42,.44,.28,1.52],
    "tile":[3.35,.56,.12,.55,1.25],
    "oak":[2.58,.59,.11,.53,1.45],
    "cedar":[2.85,.52,.08,.47,1.26],
    "lacquer":[1.8,.31,.12,.06,1.35],
    "clay":[3.2,.64,.07,.39,1.55],
    "pave":[3.45,.42,.05,.93,1.36],
    "plaster":[5.4,.62,.03,.19,1.29],
    "alley":[4.73,.39,.12,.91,1.64],
    "marble":[3.,.28,.13,.38,1.05],
    "shellstone":[4.7,.64,.01,.24,1.24],
    "fir":[2.5,.79,.02,.25,1.28],
    "snow":[4.6,.78,.02,.04,1.21],
    "frost":[12.,.62,.04,.12,.95],
    "mesh":[.42,.83,.03,.02,1.05],
    "hide":[.83,.64,.0,.05,1.05],
    "rust":[1.74,.49,.37,.47,1.4],
    "grate":[2.6,.45,.42,.49,1.35],
    "petal":[2.76,.72,.02,.38,1.5]
}

static func put(kit, keys):
    for id in keys:
        if kit.palette.has(id):continue
        kit.atlases[id]=[]
        for k in ["d","n","r"]:
            kit.atlases[id].append(load("res://shore/matter/%s_%s.jpg"%["lime" if id=="shellstone" else id,k]))
        var opts=SCANS[id]
        kit.surface(id,id,"ffffff",opts[0],.976,opts[1],opts[2],opts[3],.41,0.,opts[4],.79)
    if kit.palette.has("pearl"):return
    kit.solid("pearl","e1d3ae",.39,.39)
    kit.solid("paper","eeb677",.67,.12,.76)
    for n in 3:
        var m=ShaderMaterial.new()
        m.shader=preload("res://shore/shaders/lantern.gdshader")
        m.set_shader_parameter("tone",Color(["e02c11","ffa04b","ed3069"][n]))
        m.set_shader_parameter("grain",kit.noise)
        kit.palette["lantern"+str(n)]=m
    kit.solid("ochre","c04a28",.51,.2)
    kit.solid("ink","12222b",.36,.28)
    kit.solid("gold","ffc969",.28,.78)
    kit.solid("patina","4a7064",.44,.57)
    kit.solid("quartz","d5f4ed",.18,.46,.29)
    kit.solid("match","ff963a",.17,.16,4.7)
    kit.solid("tealmat","4edabb",.24,.16,2.32)
    kit.solid("hotgold","ffce68",.22,.19,2.86)
    kit.solid("ruby","ec1749",.34,.32,2.86)
    kit.solid("plum","301626",.31,.33)
    kit.solid("lacred","a51c1c",.25,.37)
    kit.solid("neon","ff3487",.28,.03,4.75)
    kit.solid("cobalt","374bfd",.25,.11,4.42)
    kit.solid("jade","39ffaa",.26,.19,3.12)
    kit.solid("seed","f7ff8b",.14,.15,3.55)
    kit.solid("duskglass","344962",.085,.73)
    var glass=kit.solid("crystal","7bc3d9",.135,.32)
    glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    glass.albedo_color.a=.184
    glass.cull_mode=BaseMaterial3D.CULL_DISABLED
    var disc=CylinderMesh.new()
    disc.height=1.
    disc.rings=1
    disc.radial_segments=64
    kit.shapes["disc"]=disc
    var cone=CylinderMesh.new()
    cone.height=1.
    cone.top_radius=.165
    cone.radial_segments=32
    cone.rings=1
    kit.shapes["taper"]=cone
    var coil=TorusMesh.new()
    coil.rings=80
    coil.ring_segments=8
    coil.inner_radius=.486
    coil.outer_radius=.5
    kit.shapes["filament"]=coil

static func dye(kit,id,atlas,tint,gain=1.):
    if kit.palette.has(id):return
    put(kit,[atlas])
    var mat=kit.palette[atlas].duplicate()
    mat.set_shader_parameter("tint",Color(tint))
    mat.set_shader_parameter("gain",SCANS[atlas][4]*gain)
    kit.palette[id]=mat
