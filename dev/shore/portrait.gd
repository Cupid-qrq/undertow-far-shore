extends SceneTree

# Use the workshop's cameras and materials for the illustrated equipment wheel,
# catalogue plates, and publication-size alphas of the 3D cast.
const Desk=preload("res://shore/ui/bench.gd")
const Case=preload("res://shore/ui/specimen.gd")
const Crew=preload("res://shore/crew/xiaoman.gd")
var bank
var folder
var stage
var previous=-1
var frames=[]
var apply=false
var small=false


func _initialize():
    var args=OS.get_cmdline_user_args()
    folder=args[0]
    apply=args.has("apply")
    small=args.has("small")
    call_deferred("start")


func desk(root_type,dim):
    if stage:
        stage.queue_free()
        await process_frame
    stage=root_type.new()
    root.add_child(stage)
    stage.install(bank)
    stage.size=dim
    stage.set_process(false)


func expose(tag,thumb=false):
    for k in 5:
        if previous==Engine.get_frames_drawn():RenderingServer.force_draw(false,1./60.)
        previous=Engine.get_frames_drawn()
        await process_frame
    if previous==Engine.get_frames_drawn():RenderingServer.force_draw(false,1./60.)
    var img=stage.get_texture().get_image()
    var r=img.get_used_rect()
    if r.size.x<20 or r.size.y<20:
        print("BLANK ",tag)
        quit(3)
        return
    var crop=img.get_region(r)
    var rc=crop.save_png(folder.path_join(tag+".png"))
    var cut=r.position.x<1 or r.position.y<1 or r.end.x>=img.get_width()-1 or r.end.y>=img.get_height()-1
    if thumb:
        crop.fix_alpha_edges()
        var s=384./float(crop.get_width())
        crop.resize(384,maxi(3,roundi(crop.get_height()*s)),Image.INTERPOLATE_LANCZOS)
        var path=("res://shore/pictures/" if apply else folder+"/")+"wheel_"+tag+".png"
        rc=crop.save_png(path)
    frames.append({"name":tag,"top":r.position.y,"left":r.position.x,"width":r.size.x,"height":r.size.y,"clipped":cut,"error":rc})
    print("PLATE ",tag," ",r," clip=",cut," result=",rc)


func start():
    bank=preload("res://src/kit.gd").new()
    await desk(Desk,Vector2i(2280,1344))
    for i in 7:
        if i==6:stage.feather(0)
        else:stage.set_part(i,0)
        stage.rotate_auto=false
        stage.settled=1.
        stage.angle=.076 if i==6 else 1.39
        stage.slope=.205 if i==6 else .113
        stage.slant=.073 if i==6 else -.17
        stage.zoom=.86
        for step in 31:stage._process(.038)
        await expose("item%d"%i,true)
        if apply:
            for coating in range(1,8):
                if i==6:stage.feather(coating)
                else:stage.set_part(i,coating)
                for step in 2:stage._process(.026)
                await expose("item%d_%d"%[i,coating],true)
    if small:
        finish()
        return
    for k in 8:
        stage.feather(k)
        stage.slant=.171
        stage.angle=.247
        stage.slope=.063
        stage.exercise()
        for step in 17:stage._process(.032)
        await expose("petrel%d"%k)
    await desk(Case,Vector2i(1976,1176))
    for i in 16:
        stage.exhibit(i)
        stage.rotate_auto=false
        stage.zoom=.87
        for k in 29:stage._process(.023)
        await expose("unit%02d"%i)
    await desk(Desk,Vector2i(1512,1976))
    var hero=Crew.new()
    stage.stage.add_child(hero)
    hero.build(bank,stage.maker)
    stage.camera.fov=27.3
    stage.camera.far=26.
    for n in stage.stage.get_children():
        if n is DirectionalLight3D:n.directional_shadow_max_distance=19.
    for i in range(6):
        if i==1:hero.equip(6)
        if i in [4,5]:hero.equip(3)
        var angle=[-.513,.677,PI-1.043,PI-.463,-.733,-.041][i]
        var pitch=[.029,-.071,.053,-.044,.153,-.017][i]
        var target=Vector3(.0,.944,.0)
        for k in range(27):hero.pose(i,1./60.,.66,.046,.0,.0,i==5)
        var dir=Vector3(sin(angle),pitch,-cos(angle)).normalized()
        stage.camera.position=target+dir*(5.83 if i in [4,5] else 5.4)
        stage.camera.look_at(target,Vector3.UP)
        await expose("crew%d"%i)
    finish()


func finish():
    var f=FileAccess.open(folder.path_join("catalogue.json"),FileAccess.WRITE)
    f.store_string(JSON.stringify(frames,"  "))
    f.close()
    print("PLATES DONE ",frames.size())
    quit()
