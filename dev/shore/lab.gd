extends SceneTree
# Render real materials, lights and collision proxies without UI or save access.
var scene
var bank
var camera
var folder
var selected=[]
var fov
var rig
var ambient
var offset=0
var label_name
var steps=29
var extra
var detail=2
var phase=0
var module
var view="land"

func _initialize():
    var args=OS.get_cmdline_user_args()
    label_name=args[0]
    folder=args[1]
    for s in args.slice(2):
        if s.begins_with("quality="):detail=s.get_slice("=",1).to_int()
        elif s.begins_with("wait="):steps=s.get_slice("=",1).to_int()
        elif s.begins_with("type="):view=s.get_slice("=",1)
        elif s.begins_with("extra="):extra=s.get_slice("=",1)
        elif s.is_valid_int():selected.append(int(s))
    call_deferred("set_scene")


func set_scene():
    root.msaa_3d=Viewport.MSAA_2X if detail==2 else Viewport.MSAA_DISABLED
    root.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
    root.use_debanding=true
    bank=preload("res://src/kit.gd").new()
    scene=load("res://shore/maps/%s.gd"%label_name).new()
    root.add_child(scene)
    camera=Camera3D.new()
    root.add_child(camera)
    camera.far=1480.
    camera.near=.047
    camera.current=true
    var started=Time.get_ticks_msec()
    scene.setup(bank,detail,0)
    for fn in scene.plan():scene.call(fn)
    scene.finish()
    print("Build ms ",Time.get_ticks_msec()-started)
    if view!="land":
        module=load("res://../dev/shore/%s.gd"%view).new()
        root.add_child(module)
        module.setup(self)
    var n=0
    for shot in scene.shots:
        if not selected.is_empty() and n not in selected:
            n+=1
            continue
        camera.position=shot[0]
        camera.look_at(shot[1])
        camera.fov=shot[2]
        if module:module.cut(self,n)
        for t in steps:
            scene.tick(1./60.)
            if module:module.step(self,n,t)
            await process_frame
        await RenderingServer.frame_post_draw
        var image=root.get_texture().get_image()
        var path=folder+"/%02d.jpg"%n
        image.save_jpg(path,.95)
        print("FRAME ",n," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," memory MB ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576.)
        n+=1
    print("LAB DONE")
    quit()
