extends Node3D

const DRIFT=preload("res://shore/shaders/squall.gdshader")
var site
var player
var detail=2
var age=.0
var drifting=[]
var halted=false
var change=.0
var current=1.
var wind_speed=1.
var rng=RandomNumberGenerator.new()


func init(chart,pilot):
    site=chart
    player=pilot
    setup(site.detail)


func setup(level):
    detail=level
    rng.seed=93833+site.sector*31
    if not drifting.is_empty():
        for s in drifting:
            s[0].visible=false
            s[0].queue_free()
        drifting.clear()
    if DisplayServer.get_name()=="headless":return
    match site.climate:
        "furnace":
            field(0,1736,Vector3(57.,43.,57.),Vector2(.022,.163),Vector3(1.46,3.91,.81),1.43,"cf1707","ffe796",.897,3.1)
            field(2,3861,Vector3(49.,31.,49.),Vector2.ONE*.067,Vector3(.381,2.11,.47),1.63,"e33313","ffc451",.926,4.31)
        "autumn":
            field(1,2656,Vector3(49.,29.,49.),Vector2(.17,.226),Vector3(1.41,-1.14,.38),2.34,"b91406","ffad29",.931,1.29)
            field(2,2638,Vector3(53.,31.,53.),Vector2.ONE*.061,Vector3(.98,.31,.64),.71,"eeb550","fff9ab",.63,1.73)
        "oceanfloor":
            field(2,4271,Vector3(46.,29.,46.),Vector2.ONE*.071,Vector3(.079,.71,.31),.4,"36b4ff","bcffeb",.726,1.73)
            field(1,1931,Vector3(53.,33.,53.),Vector2(.033,.15),Vector3(.17,-.34,.13),1.1,"c7f3ec","fffceb",.74,1.391)
        "rain":
            field(0,13784,Vector3(43.,21.,43.),Vector2(.013,.561),Vector3(2.1,-28.,1.64),.12,"688eda","fbbbe7",.372,1.34,true)
            field(0,2910,Vector3(49.,24.,49.),Vector2(.029,1.11),Vector3(3.77,-34.,1.78),.19,"71aaff","f9f6e1",.255,1.42,true)
        "wind":
            field(0,1360,Vector3(71.,31.,77.),Vector2(.029,1.74),Vector3(.27,-1.79,36.),.63,"ffe08a","ffdbd2",.53,1.51)
            field(1,912,Vector3(58.,29.,58.),Vector2(.078,.139),Vector3(-2.1,-.55,21.),1.36,"ff8846","ffcf8b",.91,1.04)
        "snow":
            field(2,17330,Vector3(54.,28.,54.),Vector2.ONE*.084,Vector3(5.2,-2.16,-2.1),1.02,"82b5ea","eeffff",.81,1.35)
            field(0,7197,Vector3(63.,32.,63.),Vector2(.027,.154),Vector3(5.8,-3.8,-3.),.72,"a9cbfe","ffffff",.61,1.63)
        "verdant":
            field(1,1790,Vector3(53.,33.,54.),Vector2(.123,.213),Vector3(-1.23,-.79,.83),1.65,"f0b94a","fffbb5",.882,1.28)
            field(2,4618,Vector3(42.,25.,42.),Vector2.ONE*.081,Vector3(.33,.29,-.14),1.21,"6dffea","ffffc2",.63,2.17)
        "zenith":
            field(1,1363,Vector3(52.,39.,52.),Vector2(.17,.34),Vector3(.65,1.26,.51),1.1,"db5547","ffa876",.93,1.23)
            field(2,3370,Vector3(47.,31.,47.),Vector2.ONE*.107,Vector3(.22,.82,.54),.88,"deefff","fff4bd",.7,2.83)
        _:
            field(1,774,Vector3(54.,32.,54.),Vector2(.083,.121),Vector3(2.1,-.527,.8),1.65,"ffb338","ffe2b4",.823,1.35)
            field(2,2200,Vector3(41.,18.,41.),Vector2.ONE*.059,Vector3(.81,.15,.44),.94,"e08638","ffedb1",.73,1.66)


func field(mode,count,extent,dimensions,velocity,scatter,lo,hi,amount,glow,is_rain=false):
    var batch=MultiMeshInstance3D.new()
    var multi=MultiMesh.new()
    var material=ShaderMaterial.new()
    material.shader=DRIFT
    var params={"mode":mode,"field":extent,"meters":dimensions,"drift":velocity,"scatter":scatter,"color_a":Color(lo),"color_b":Color(hi),"opacity":amount,"energy":glow,"ice_mask":1. if site.climate=="snow" else .0,"car_mask":1. if site.climate=="wind" else .0,"rain_mask":1. if is_rain else .0}
    for key in params:material.set_shader_parameter(key,params[key])
    var sheet=QuadMesh.new()
    sheet.size=Vector2.ONE
    sheet.material=material
    multi.mesh=sheet
    multi.transform_format=MultiMesh.TRANSFORM_3D
    multi.use_custom_data=true
    multi.instance_count=roundi(count*[.23,.63,1.][detail])
    for k in multi.instance_count:
        multi.set_instance_transform(k,Transform3D.IDENTITY)
        multi.set_instance_custom_data(k,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
    multi.custom_aabb=AABB(Vector3.ONE*-1050.,Vector3.ONE*2100.)
    batch.multimesh=multi
    batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    batch.ignore_occlusion_culling=true
    add_child(batch)
    drifting.append([batch,material,amount])


func tick(dt,_under=false):
    age+=dt
    if detail!=site.detail:setup(site.detail)
    change=lerpf(change,current,1.-exp(-dt*3.5))
    for s in drifting:
        s[1].set_shader_parameter("age",age)
        s[1].set_shader_parameter("opacity",s[2]*change)
        s[1].set_shader_parameter("storm",wind_speed)
