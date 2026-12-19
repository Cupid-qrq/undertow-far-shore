extends SceneTree
# Art backgrounds are unadorned, high resolution in-engine frames. The loading
# screens and the tour reuse the exact chapter lighting and camera range.
const Book=preload("res://shore/story/logbook.gd")
const Shots=[[0,2,8,11,14],[1,3,5,6,13],[1,4,7,9,13],[1,4,6,8,11],[1,2,4,9,12],[0,4,7,10,11],[0,1,5],[0,1,4],[0,1,2],[0,1,5],[0,1,3,6,7,19],[0,1,2,3,5,10,11,12,13],[20,21,22,23,24]]
const EXTRA=["autumn","drowned","fair","crucible","egret","whalefall","channel"]
var camera
var folder
var first=0
var last=5
var delay=31
var last_drawn=-1
var full_report=[]


func _initialize():
    var args=OS.get_cmdline_user_args()
    folder=args[0]
    if args.size()>1:first=int(args[1])
    if args.size()>2:last=int(args[2])
    call_deferred("record")


func record():
    root.msaa_3d=Viewport.MSAA_4X
    root.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
    root.use_debanding=true
    camera=Camera3D.new()
    root.add_child(camera)
    camera.far=921.
    camera.near=.042
    camera.current=true
    for i in range(first,last+1):
        var name0=Book.MAPS[i] if i<6 else EXTRA[i-6]
        var scene=load("res://shore/maps/%s.gd"%name0).new()
        root.add_child(scene)
        var bank=preload("res://src/kit.gd").new()
        scene.setup(bank,2,i)
        for fn in scene.plan():scene.call(fn)
        scene.finish()
        var data={"id":i,"name":name0,"labels":[],"profiles":{},"geometry":scene.count,"props":scene.props.num}
        for l in scene.find_children("*","Label3D",true,false):
            if l.text.is_empty():continue
            var profile=l.get_meta("letter_style","model")
            data.profiles[profile]=int(data.profiles.get(profile,0))+1
            data.labels.append({"text":l.text,"family":l.font.get_font_name(),"style":profile,"width":snappedf(l.get_meta("set_width",0.),.001),"height":snappedf(l.pixel_size*l.font_size,.001),"ink":l.modulate.to_html()})
        full_report.append(data)
        print("LETTERING ",i," ",data.profiles)
        var special={
            3:[[Vector3(5.34,5.694,-71.26),Vector3(8.193,5.078,-71.92),48.]],
            6:[[Vector3(-2.41,2.418,-10.63),Vector3(.0,7.83,-21.),61.],[Vector3(-5.41,2.4,-17.36),Vector3(-8.599,4.31,-21.133),60.]],
            7:[[Vector3(-4.58,4.21,-12.1),Vector3(1.43,11.674,-21.37),57.]],
            9:[[Vector3(-9.21,1.648,-9.2),Vector3(-16.73,3.45,-16.26),52.]],
            12:[[Vector3(25.34,6.68,12.),Vector3(55.,6.61,7.76),63.],[Vector3(26.21,8.81,19.46),Vector3(66.,9.146,7.672),61.]]
        }
        var pending=Shots[i].duplicate()
        for j in special.get(i,[]).size():pending.append(40+j)
        for j in pending:
            if j<40 and j>=scene.shots.size():continue
            if i==12 and j>=22:
                var port=j-39 if j>=40 else 0
                scene.station(port)
                scene.moor(port)
            var shot=scene.shots[j] if j<40 else special[i][j-40]
            camera.position=shot[0]
            camera.look_at(shot[1])
            camera.fov=shot[2]
            for k in delay:
                scene.tick(1./60.)
                if last_drawn==Engine.get_frames_drawn():RenderingServer.force_draw(false,1./60.)
                last_drawn=Engine.get_frames_drawn()
                await process_frame
            if last_drawn==Engine.get_frames_drawn():RenderingServer.force_draw(false,1./60.)
            var view=root.get_texture().get_image()
            var file=folder.path_join("%02d.jpg"%(i*20+j if j<40 else i*20+j+300))
            var res=view.save_jpg(file,.955)
            print("CARD ",file," ",res)
        scene.queue_free()
        for k in 9:await process_frame
    var f=FileAccess.open(folder.path_join("lettering.json"),FileAccess.WRITE)
    f.store_string(JSON.stringify(full_report,"  "))
    f.close()
    print("CARDS DONE")
    quit()
