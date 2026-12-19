extends Node3D
# A small live projection room. Each of the 48 takes has a focal point, a
# camera path and a score. It uses the same builders as the playable scenes.
const Hero=preload("res://shore/crew/xiaoman.gd")
const Friend=preload("res://shore/crew/firefly.gd")
const Air=preload("res://shore/world/air.gd")
const UP=Vector3.UP
const Book=preload("res://shore/story/logbook.gd")
const Office=preload("res://shore/story/charters.gd")
const NAMES=["燃灯屿","浮灯市","蓝线快车","苔庭","凝海天文台","天海之间","朱弦观","沉钟海沟","天街渡口","残阳熔炉","白鹭号","鲸眠港"]
const EN=["FIREFLY ISLE","LANTERN WARD","BLUE LINE","VERDANT ARK","FROZEN SOUND","THE OTHER SEA","VERMILION SHRINE","BELL TRENCH","SKY FERRY","SOLAR FORGE","THE EGRET","WHALEFALL"]
const SCORE=[0,1,2,3,4,5,10,9,8,11,7,9]
const AMBIENCE=[0,1,2,3,4,5,10,9,1,11,7,9]
const SONG=["灯塔的收件人","今夜不打烊","末班车","种子保管人","未曾点到的名字","十七年后，收到","远岸","等船的人","第七道浪","蓝色回音","林中信使","逐日"]
const STOPS=[10,0,1,2,3,4,5,6,7,8,9,11]
const DURATION=8.36
# View index, lateral/vertical travel in metres, dolly, lens travel.
# Negative indices are portraits and choreographed scenes.
const PATHS=[
    [[-2],[-1],[2,1.8,.51,6.,-6.],[8,-1.16,.371,1.67,-4.]],
    [[1,.24,.78,4.1,-3.],[6,-5.6,3.96,9.2,-3.],[-1],[3,-2.7,.41,2.8,4.]],
    [[0,.18,.18,7.96,-6.],[4,.63,.79,22.,-9.],[9,-4.13,1.61,9.41,-7.],[13,2.47,-1.91,3.48,-5.]],
    [[1,.78,.41,4.16,-8.],[4,-3.4,2.36,7.4,-9.],[-1],[8,2.68,2.19,1.1,7.]],
    [[1,-3.93,.97,6.72,-5.],[-1],[4,4.83,.96,7.63,4.],[12,.83,.41,2.61,-6.]],
    [[0,-2.2,1.76,8.,-6.],[-1],[7,2.67,-1.48,7.44,7.],[11,-5.34,2.9,5.69,-13.]],
    [[0,-1.11,1.61,6.87,-3.],[1,-4.76,1.24,1.22,-6.],[4,2.31,.86,1.36,3.],[-6]],
    [[0,-1.21,3.84,8.61,-6.],[1,6.17,-.43,2.67,-4.],[4,-5.12,1.73,3.43,5.],[-6]],
    [[0,1.886,1.06,4.31,-9.],[1,-3.17,1.71,1.11,3.],[2,3.91,2.7,2.48,-4.],[-6]],
    [[0,-2.54,1.86,8.61,-5.],[5,3.47,1.8,4.41,-4.],[1,1.51,.631,2.28,-3.],[-6]],
    [[-3],[3,.73,.31,4.1,-4.],[6,-.71,.23,3.81,-7.],[-4]],
    [[0,8.,2.47,14.,-6.],[2,-7.43,3.1,8.64,-5.],[11,-4.1,2.478,1.36,8.],[-5]]
]
var app
var site
var weather
var camera
var pilot
var film=false
var length0=DURATION
var location=10
var mark=0
var seconds=.0
var intro=.0
var stop=false
var quiet=false
var building=false
var age=.0
var cursor_time=.0
var actor
var helper
var actor_light
var lens
var pressure=.0
var score=7
var zone=7
var retained=-1
var company=[]
var ui_delay=.0


func open(root,index,offline=false):
    app=root
    film=offline
    if film:
        length0=5.5
        quiet=true
    if not app.kit:app.kit=app.Kit.new()
    camera=Camera3D.new()
    add_child(camera)
    camera.current=true
    camera.far=921.
    camera.near=.047
    camera.cull_mask&=~2
    pilot={"camera":camera}
    lens=CameraAttributesPractical.new()
    camera.attributes=lens
    app.show_state("vista")
    load_scene(index)


func filename(id):
    if id<6:return Book.MAPS[id]
    if id<10:return Office.MAPS[id-6]
    return "egret" if id==10 else "whalefall"


func load_scene(id,frame0=0):
    if building:return
    building=true
    location=id
    score=SCORE[id]
    zone=AMBIENCE[id]
    mark=frame0
    intro=.0
    seconds=.0
    retained=-1
    if site:
        site.visible=false
        site.queue_free()
        site=null
    # Yield before assembling the next location, so memory and lighting
    # probes are returned before the next scene's resources are requested.
    await get_tree().process_frame
    await get_tree().process_frame
    site=load("res://shore/maps/%s.gd"%filename(id)).new()
    add_child(site)
    site.setup(app.kit,app.config.quality,id)
    var sections=site.plan()
    for idx in sections.size():
        site.call(sections[idx])
        if idx%2==1:await get_tree().process_frame
    site.finish()
    weather=Air.new()
    site.add_child(weather)
    weather.init(site,pilot)
    actor=null
    helper=null
    if id<6 and id!=2:
        actor=Hero.new()
        site.add_child(actor)
        actor.build(app.kit,site.foundry(),false,app.atlas.colors)
        helper=Friend.new()
        site.add_child(helper)
        helper.install(self)
        actor_light=OmniLight3D.new()
        actor.add_child(actor_light)
        actor_light.light_color=Color(["ffe399","ff9a77","ffeaba","c9ffaa","86efff","ff8963"][id])
        actor_light.light_energy=2.133
        actor_light.omni_range=4.4
        actor_light.position=Vector3(-1.1,2.741,-2.36)
        actor_light.light_volumetric_fog_energy=.0
        if id==4:actor.equip(2)
    company.clear()
    if id in [6,7,8,9]:
        var types=[[11,11,11,11,11],[13,14,13],[15,9,9,9],[12]][id-6]
        for k in types.size():
            var figure=preload("res://shore/crew/bestiary.gd").new()
            site.add_child(figure)
            figure.init(app.kit,site.foundry(),types[k],k*981)
            figure.visible=false
            company.append(figure)
    for i in 4:site.tick(1./60.)
    if app.testing:print("DIRECTOR AT ",location," frame=",Engine.get_process_frames()," shots=",site.shots.size())
    building=false


func move_to(n):
    var id=STOPS.find(location)
    load_scene(STOPS[posmod(id+n,12)])


func cut(n):
    if building:return
    mark+=n
    if mark<0 or mark>=4:
        var id=STOPS.find(location)
        load_scene(STOPS[posmod(id+n,12)],posmod(mark,4))
    else:
        intro=.0
        seconds=.0


func action(key):
    if key=="leave":
        app.atlas.vista=null
        app.show_state("menu")
        queue_free()
        return
    if building:return
    match key:
        "next":move_to(1)
        "last":move_to(-1)
        "forward":cut(1)
        "reverse":cut(-1)
        "pause":
            stop=not stop
            ui_delay=.0
        "hide":
            quiet=not quiet
            ui_delay=.0


func keys(e):
    if e is InputEventMouseButton and e.pressed:
        if e.button_index==MOUSE_BUTTON_RIGHT or quiet:
            action("hide")
            return true
        if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
            cut(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
            return true
    if e is InputEventMouseMotion and e.relative.length()>1.:ui_delay=.0
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_A:action("last")
            KEY_D:action("next")
            KEY_LEFT:action("reverse")
            KEY_RIGHT:action("forward")
            KEY_SPACE:action("pause")
            KEY_H:action("hide")
            _:
                ui_delay=.0
                return false
        ui_delay=.0
        return true
    return false


func portrait(u,dt):
    var pos=[Vector3(-4.33,.796,1.83),Vector3(.0,11.01,14.9),Vector3(.0,1.67,15.),Vector3(.0,10.08,19.),Vector3(.0,4.31,17.4),Vector3(.0,4.81,17.6)][location]
    var f=[-.71,.421,.0,-.411,.631,-.311][location]
    var m=[Hero.IDLE,Hero.IDLE,Hero.IDLE,Hero.KNEEL,Hero.READY,Hero.WAVE][location]
    actor.visible=true
    actor.position=pos
    actor.rotation.y=f
    actor.pose(m,dt,age*6.4,-.09+u*.18)
    actor.bones.helm.rotation.y=-.439+smoothstep(.11,.89,u)*.63
    var transform0=actor.basis
    if location==1 or location==3:
        helper.visible=true
        helper.position=pos+transform0*Vector3(.689+.063*sin(age*1.7),(1.49 if location==1 else 1.06)+sin(age*2.34)*.088,-.381)
        helper.age=age
        helper.animate(dt,pos+UP*1.51-helper.position)
    match location:
        0:return [pos+Vector3(2.11-u*1.04,1.26+u*.33,-3.19+u*1.981),pos+UP*(1.16+.361*u),34.91-u*3.31,.138]
        1:return [pos+transform0*Vector3(-1.531+u*1.37,1.54+u*.106,-2.576+u*.89),pos+Vector3(.11,1.454,-.173),39.18-u*4.31,.072]
        3:return [pos+Vector3(-1.36-u*.611,.483+u*.39,-2.61+u*.391),pos+Vector3(.16,.896,-.28),39.21+u*2.7,.083]
        4:return [pos+Vector3(-1.84+u*.547,.976+u*.41,-2.86+u*.456),pos+Vector3(-.07,1.22,-.23),35.647-u*5.61,.11]
        _:return [pos+Vector3(1.97-u*1.41,1.61+u*.24,-1.82-u*.71),pos+Vector3(.27,1.41,.0),37.7-u*3.91,.146]


func travel(u,dt):
    if actor:
        actor.visible=false
        helper.visible=false
    var path=PATHS[location][mark]
    var id=path[0]
    var side=u-.5
    for m in company:m.visible=id==-6
    if id==-6:return migration(u,dt)
    if location==10:site.pod.visible=id==-4
    if location==11:site.family.visible=id==-5
    if id==-1:return portrait(u,dt)
    if id==-2:
        return [Vector3(-49.,6.68,11.).lerp(Vector3(-22.,3.11,-6.6),u),Vector3(-8.,5.31,-58.).lerp(Vector3(-6.,8.41,-81.),u),52.-u*4.,.0]
    if id==-3:
        var pivot=Vector3(.0,6.29,1.7)
        var point=Basis(UP,-.84+u*.81)*Vector3(.0,7.61-3.61*u,45.-u*7.74)
        return [pivot+point,pivot,63.+u*6.,.0]
    if id==-4:
        site.whale_frame(.933+u*9.831)
        return [Vector3(-17.31+u*4.37,5.84-u*2.34,-32.77-u*4.23),Vector3(-13.+u*24.,2.41,-54.),52.+u*9.71,.0]
    if id==-5:
        var shot=site.sing(.642+.35*u)
        return [shot[0],shot[1],shot[2],.0]
    var s=site.shots[id]
    var toward=(s[1]-s[0]).normalized()
    var x=toward.cross(UP).normalized()
    var loc=s[0]+side*(x*path[1]+UP*path[2])+u*toward*path[3]
    var subject=s[1]+x*(.16*side*path[1])+toward*(path[3]*u*.62)
    if location==2 and mark in [2,3]:
        var head=site.dragon
        if mark==2:
            head.position=Vector3(-10.+sin(u*3.4)*6.,9.61+sin(7.*u)*2.64,-261.+u*22.)
            head.look_at(Vector3(-6.,4.81,-221.))
        else:
            head.position=Vector3(-10.,11.1+sin(u*5.)*1.561,-249.+sin(u*2.71)*3.21)
            head.look_at(Vector3(-4.3,4.83,-224.4))
        subject=subject.lerp(head.position,.427)
    if location==1 and mark==1:
        var fish=site.shoal[1][0].position
        loc=Vector3(-19.11-u*7.68,7.76+u*6.71,-76.3-u*4.63)
        subject=fish.lerp(Vector3(-31.5,12.37,-99.7),.47)
    if location==3 and mark==1:
        loc.y+=1.76+4.8*u
        subject.y+=3.47+u*3.81
    if location==3 and mark==3:loc.y+=1.71
    if location==5 and mark==0:loc.y+=1.76+u*.64
    return [loc,subject,s[2]+u*path[4],.0]


func migration(u,dt):
    var id=location-6
    var height0=[4.81,5.63,5.31,7.1][id]
    var off=Vector3(-3.8+6.61*u,height0+sin(5.4*u)*1.076,3.66-7.*u)
    var radius=[7.48,9.21,5.61,21.47][id]
    if id==3:off=Vector3(.0,height0+u*1.8,-.41)
    var point0=off+Basis(UP,.69-.893*u)*Vector3(.0,-1.37+.89*u,radius-1.761*u)
    for idx in company.size():
        var n=company[idx]
        var k=float((idx+1)/2)
        var side=1. if idx%2==0 else -1.
        n.position=off+Vector3(k*2.8*side,k*.44+sin(idx+age*2.61)*.16,-k*1.91)
        n.look_at(point0+Vector3(2.3*side*(1. if idx>0 else .23),.0,.0))
        var face=.89 if id==3 else .317
        n.animate(dt,Vector3.ZERO,face*smoothstep(.12,.99,u),.0,.0,null,1 if id==3 else 0)
    return [point0,off,54.-u*3.67,.034 if id<3 else .0]


func tick(dt):
    if building:return
    if not stop:seconds+=dt
    intro+=dt
    age+=dt
    ui_delay+=dt
    if seconds>length0:
        if film and mark==3:
            seconds=length0
            stop=true
        else:cut(1)
    if building:return
    var u=clampf(seconds/length0,.0,1.)
    u=lerpf(u,smoothstep(.0,1.,u),.43)
    if mark!=retained:
        retained=mark
        if app.testing:print("SHOT ",location,".",mark," frame=",Engine.get_process_frames())
    var s=travel(u,dt)
    var change=s[0].distance_to(s[1])
    camera.global_transform=Transform3D(Basis.IDENTITY,s[0]).looking_at(s[1])
    camera.fov=s[2]
    lens.dof_blur_far_enabled=s[3]>.0
    lens.dof_blur_near_enabled=s[3]>.0
    if s[3]>.0:
        lens.dof_blur_far_distance=change+.35
        lens.dof_blur_far_transition=maxf(2.,change*1.46)
        lens.dof_blur_near_distance=maxf(.17,change-.486)
        lens.dof_blur_near_transition=maxf(.61,change*.39)
        lens.dof_blur_amount=s[3]
    pressure=.36*smoothstep(.0,.4,u) if mark==3 else .0
    site.tick(dt)
    weather.tick(dt)
