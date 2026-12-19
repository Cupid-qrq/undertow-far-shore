extends "res://shore/ui/system.gd"

const Study=preload("res://shore/ui/specimen.gd")
const Mechanism=preload("res://shore/crew/bestiary.gd")
const Enemy=preload("res://shore/crew/machine.gd")
const ATTENTION=[6,7,8,12]
const ORDER=[0,9,1,3,2,4,5,10,11,13,14,15,6,7,8,12]
var viewer
var survey_area=Rect2()
var depth_marks=[]
var survey_pos=0


func _draw():
    if not app:return
    if app.state!="survey":
        if viewer:
            viewer.queue_free()
            viewer=null
        super()
        return
    if prior_mode=="wardrobe":hide_studio()
    prior_mode="survey"
    sync()
    render_casebook()
    if app.config.fps:write("%d FPS"%Engine.get_frames_per_second(),W-28.,27.,17,TEAL,Fixed,2,true)


func study(key):
    var k=app.atlas.survey
    if key=="open":
        k.previous=app.state
        k.index0=selection
        app.show_state("survey")
        selection=ORDER.find(k.focus)
        return
    if key=="leave":
        app.show_state(k.previous)
        selection=k.index0
        return
    if key.begins_with("view."):
        k.focus=int(key.get_slice(".",1))
        selection=ORDER.find(k.focus)
        return
    if not viewer:return
    match key:
        "pose":viewer.exercise()
        "eye":viewer.detail()
        "pause":viewer.paused=not viewer.paused
        "home":viewer.home()


func glyph_case(id,point,c):
    var radius=12.73
    if Mechanism.GROUND[id]:
        for j in 2:
            var s=1. if j==0 else -1.
            draw_line(point+Vector2(11.*s,9.),point+Vector2(6.*s,2.),c,2.,true)
            draw_line(point+Vector2(13.*s,-5.),point+Vector2(8.*s,-2.),c,2.,true)
        disk(point.x,point.y,6.91,c,2.)
    elif id==7:
        for n in 4:
            var off=Vector2((n-1.5)*7.,sin(n*1.61)*4.)
            diamond(point+off,4.61-n*.58,c,true)
    elif id==12:
        disk(point.x,point.y,6.94,c,2.)
        for j in 8:
            var v=Vector2.from_angle(j*PI*.25)
            draw_line(point+v*9.,point+v*12.8,c,2.,true)
    else:
        for j in 2:
            var s=1. if j==0 else -1.
            var start=point+Vector2(13.*s,-6.)
            draw_line(point+Vector2(.0,7.),start,c,2.4,true)
            draw_line(start,point+Vector2(5.*s,-3.),c,2.,true)
        diamond(point+Vector2(.0,-4.),3.21,c,true)


func render_casebook():
    var u=app.atlas.survey
    var id=u.focus
    var color=Color(Mechanism.LENS[id]).lerp(FIREFLY,.39) if id in ATTENTION else SEAFOAM
    brass_panel()
    var side=tabtitle("机体图鉴","SURVEY")
    var x=side.x
    var y=side.y
    write("%02d"%u.count(),x+345.,y+92.,38,FIREFLY,Display)
    write("/  16",x+394.,y+92.,22,CIPHER,Tall)
    for i in 16:
        var role=ORDER[i]
        var a=x+(i%2)*233.
        var b=y+177.+floori(i*.5)*74.+(36. if i>=12 else .0)
        if i==12:
            spaced("G U A R D I A N S",x+2.,b-17.,16,1.57,FIREFLY,Tall)
            stroke(x+169.,b-24.,x+454.,b-24.,tint(FIREFLY,.26))
        var on=button_area("study.view."+str(role),a,b,220.,66.)
        var active=id==role
        var seen=u.defeats[role]>0
        var tint0=FIREFLY if i>=12 else SEAFOAM
        if active:
            wash(shade_left,a,b,222.,66.,tint(tint0,.138))
            rect(a,b+2.,3.,62.,tint0)
        elif on:rect(a,b,219.,65.,tint(CIPHER,.091))
        var tone=LINEN if active or on else HAZE
        glyph_case(role,Vector2(a+31.,b+32.),tint0 if active or seen else tint(tone,.56))
        write(Mechanism.TITLE[role],a+59.,b+42.,24,tone,cn_bold if active else cn)
        if seen:diamond(Vector2(a+177.,b+33.),5.,tint0,true)
        if on:chevron(Vector2(a+204.,b+32.),Vector2(5.,.0),FIREFLY,2.07)
        stroke(a+5.,b+66.,a+219.,b+66.,tint(HAZE,.17))
    var complete=u.count()==16
    write("霜鹤    /    "+("全机体记录完成，已解锁涂装" if complete else "完成十六种机体记录后解锁涂装"),x,y+858.,20,FIREFLY if complete else CIPHER,cn)
    if not viewer:
        if not app.kit:app.kit=app.Kit.new()
        viewer=Study.new()
        add_child(viewer)
        viewer.install(app.kit)
    viewer.exhibit(id)
    var left=x+542.
    var width=W-x-left
    var right=W-x
    var height=569.
    var view_w=height*1568./892.
    var center0=Vector2(left+width*.5,y+318.)
    survey_area=Rect2(center0-Vector2(view_w,height)*.5,Vector2(view_w,height))
    var radius=238.
    stroke(left,center0.y,right,center0.y,tint(CIPHER,.22))
    for r in [radius,radius+23.,radius*.74]:
        disk(center0.x,center0.y,r,tint(HAZE,.13),1.)
    for j in range(100):
        var v=Vector2.from_angle(TAU*j/100.)
        draw_line(center0+v*radius,center0+v*(radius+(14. if j%5==0 else 6.)),tint(CIPHER,.32),1.3,true)
    for j in [-1.,1.]:
        var u0=center0.x+width*.5*j
        for i in range(25):
            var dx=14. if i%4==0 else 6.
            stroke(u0,y+146.+i*13.,u0-j*dx,y+146.+i*13.,tint(CIPHER,.49))
    bracket(left,y+111.,width,408.,tint(CIPHER,.483),17.,1.61)
    var crop=Rect2(survey_area.position+Vector2(0.,51.),survey_area.size-Vector2(.0,114.))
    var uv=Rect2((crop.position-survey_area.position)/survey_area.size*Vector2(viewer.size),crop.size/survey_area.size*Vector2(viewer.size))
    draw_texture_rect_region(viewer.get_texture(),crop,uv)
    var name0=Mechanism.TITLE[id]
    write(name0,left,y+54.,52,LINEN,cn_bold,0,true)
    spaced(u.NAMES[id],left+59.*name0.length()+12.,y+51.,26,2.23,color,Tall)
    write("第 %02d 号     /    "%[ORDER.find(id)+1]+u.FAMILY[id],right,y+49.,22,HAZE,cn,2)
    if viewer.tracking_body:
        var pt=survey_area.position+viewer.core_point()*survey_area.size
        if survey_area.grow(-29.).has_point(pt):
            var r=21.+sin(time*3.46)*3.
            disk(pt.x,pt.y,r,tint(LINEN,.83),1.74)
            stroke(pt.x+r,pt.y,pt.x+52.,pt.y,tint(LINEN,.91),1.51)
            write("感光核",pt.x+61.,pt.y+7.,19,LINEN,cn_bold,0,true)
    var toggles=[["pose","演示动作"],["eye","全貌" if viewer.tracking_body else "特写"],["pause","继续动作" if viewer.paused else "定格"],["home","复位"]]
    var by=y+549.
    write("投影    /    %d %%"%roundi(viewer.zoom*100.),left+1.,by+31.,18,HAZE,cn)
    for j in toggles.size():
        var a=right-507.+j*129.
        var hit=button_area("study."+toggles[j][0],a,by,121.,45.)
        if hit:rect(a,by,121.,45.,tint(color,.147))
        write(toggles[j][1],a+60.,by+31.,21,color if hit else LINEN,cn_bold,1)
    stroke(left,y+612.,right,y+612.,tint(HAZE,.263))
    var stats=[["标准耐久","%04d"%Enemy.HULL[id]],["遭遇","%03d"%u.visits[id]],["击毁","%03d"%u.defeats[id]],["核心终结","%03d"%u.cores[id]]]
    for j in 4:
        var a=left+width*j*.25
        write(stats[j][0],a,y+658.,19,CIPHER,cn)
        write(stats[j][1],a+108.,y+658.,27,LINEN,Fixed)
    write(u.BEHAVIOR[id],left,y+727.,25,MILK,cn_bold)
    stroke(left,y+767.,right,y+767.,tint(HAZE,.234))
    write("现场摘记" if u.defeats[id] else "未归档",left,y+818.,21,FIREFLY,cn_bold)
    var note=u.FIELD[id] if u.defeats[id] else "首次击毁这一机体后，可阅读白鹭号的现场记录。"
    write(note,left+136.,y+818.,22,LINEN if u.defeats[id] else HAZE,cn)
    bookend(true,"方向键选择       A 确认        右摇杆旋转        LT / RT 缩放" if app.pad_mode else "方向键选择机体    /    拖动旋转    /    滚轮缩放    /    右键复位    /    F 特写    /    空格定格")


func handle(e):
    if app.state!="survey" or not viewer:
        super(e)
        return
    if e is InputEventKey and e.pressed:
        var k=e.keycode
        if k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_W,KEY_S,KEY_UP,KEY_DOWN]:
            var dir=-1 if k in [KEY_LEFT,KEY_A,KEY_W,KEY_UP] else 1
            if selection<16:
                if k in [KEY_W,KEY_S,KEY_UP,KEY_DOWN]:
                    if selection<2 and dir<0:selection=20
                    else:selection+=dir*2
                else:
                    selection=posmod(selection+dir,16)
                if selection<16:study("view."+str(ORDER[selection]))
            else:
                if k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:selection=16+posmod(selection-16+dir,5)
                elif dir<0:selection=ORDER.find(app.atlas.survey.focus)
                elif selection==20:selection=ORDER.find(app.atlas.survey.focus)
                else:selection=20
            app.sound.one("hover",-3.)
            return
        if not e.echo:
            if k==KEY_SPACE:
                study("pause")
                return
            if k==KEY_F:
                study("eye")
                return
            if k==KEY_R:
                study("home")
                return
            if k==KEY_ENTER and selection<16:
                if ORDER[selection]==app.atlas.survey.focus:study("pose")
                else:study("view."+str(ORDER[selection]))
                return
    if e is InputEventMouseMotion and viewer.drag:
        if e.button_mask&MOUSE_BUTTON_MASK_LEFT:
            viewer.rotate_by(-e.relative)
            viewer.turn=-e.relative.limit_length(34.)*43.
            return
        viewer.drag=false
    if e is InputEventMouseButton:
        if not e.pressed:
            viewer.drag=false
        elif survey_area.grow(-68.).has_point(get_global_mouse_position()):
            if e.button_index==MOUSE_BUTTON_LEFT:
                viewer.drag=true
                viewer.turn=Vector2.ZERO
            elif e.button_index==MOUSE_BUTTON_RIGHT:viewer.home()
            elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
                viewer.zoom=clampf(viewer.zoom*(1.139 if e.button_index==MOUSE_BUTTON_WHEEL_UP else .878),.61,5.1)
            return
    super(e)


func photo_controls():
    var s=app.still
    if not s or not app.world.expedition:
        super()
        return
    var a=s.bounds(Vector2(W,H))
    if not s.taking and s.ratio>0:
        rect(.0,.0,a.position.x,H,BLACK)
        rect(a.end.x,.0,W-a.end.x,H,BLACK)
        rect(.0,.0,W,a.position.y,BLACK)
        rect(.0,a.end.y,W,H-a.end.y,BLACK)
    if s.poster:
        var title=app.atlas.target_title
        var x=a.position.x+minf(56.,a.size.x*.057)
        var bottom=a.end.y-54.
        var sz=clampf(a.size.x/1540.,.62,1.)
        var hue=tint(LINEN,.96)
        if s.poster==1:
            draw_texture_rect(LOGO,Rect2(x-6.,bottom-86.*sz,189.*sz,89.*sz),false,hue)
            rect(x+188.*sz,bottom-61.*sz,21.*sz,48.*sz,REDLEAD)
            write("远",x+198.*sz,bottom-43.*sz,roundi(15*sz),hue,cn_bold,1)
            write("岸",x+198.*sz,bottom-22.*sz,roundi(15*sz),hue,cn_bold,1)
        else:
            stroke(x,bottom-51.*sz,x+221.*sz,bottom-51.*sz,hue,2.1)
            write(title,x,bottom-12.*sz,roundi(26.*sz),hue,cn_bold,0,true)
            spaced("FAR SHORE",x+6.*sz,bottom+16.*sz,roundi(15.*sz),2.7,hue,Fixed)
    if s.taking or not s.guides:return
    if s.grid==1:
        for j in [1.,2.]:
            stroke(a.position.x+j*a.size.x/3.,a.position.y,a.position.x+j*a.size.x/3.,a.end.y,tint(MILK,.36))
            stroke(a.position.x,a.position.y+j*a.size.y/3.,a.end.x,a.position.y+j*a.size.y/3.,tint(MILK,.36))
    if s.grid==2:
        var r=H*.28
        for k in range(20):
            var v=Vector2.from_angle(k*TAU/20.)
            draw_line(center+v*H*.11,center+v*r,tint(LINEN,.25),1.1,true)
        disk(center.x,center.y,r,tint(MILK,.25),1.1)
        disk(center.x,center.y,H*.11,tint(MILK,.25),1.1)
    wash(shade_up,.0,.0,W,187.,tint(BLACK,.74))
    wash(shade_down,.0,H-204.,W,204.,tint(BLACK,.92))
    write("摄影",61.,73.,37,LINEN,cn_bold)
    spaced("FAR SHORE   /   CAMERA",163.,67.,18,1.41,CIPHER,Fixed)
    var pose0="空镜" if s.stance<0 else "小满  ·  "+s.Diver.NAMES[s.stance]
    write(pose0,center.x,69.,23,LINEN,cn_bold,1,true)
    var info="%02d°    /    EV %+.1f    /    %s    /    %s"%[roundi(s.cam.fov),s.exposure,s.NAMES[s.grade],s.FORMAT[s.ratio]]
    write(info,W-64.,68.,24,MILK,cn_bold,2,true)
    var dof=s.LENS[s.aperture]
    if s.aperture>0:dof+="   /   "+"%s  %.2f m"%["追焦" if s.auto_focus else "定焦",s.focus_at]
    write("景深    "+dof,W-64.,107.,19,SEAFOAM,cn_bold,2,true)
    if s.auto_focus and s.aperture>0:bracket(center.x-36.,center.y-24.,72.,48.,tint(SEAFOAM,.79),9.,1.52)
    var first="WASD  平移    空格 / CTRL  升降    SHIFT  加速    Q / E  倾斜    滚轮  变焦    [  ]  曝光    T  色调    G  构图    X  画幅    H  隐藏    R  重置"
    var second="Z  人像机位    C  姿势 / 空镜    N / M  转身    B  景深    F  锁定焦点    , / .  焦距    L  补光    J  题签"
    if app.pad_mode:
        first="左摇杆  平移    右摇杆  视角    RB / LB  升降    LT / RT  变焦    左右  曝光    X  色调    Y  构图    下  隐藏    上  重置"
        second="按下左摇杆  人像机位    按下右摇杆  姿势 / 空镜"
    write(first,61.,H-99.,21,LINEN,cn,0,true)
    write(second,61.,H-52.,21,FIREFLY,cn,0,true)
    write("A  拍摄      /      B  返回" if app.pad_mode else "F12  拍摄      /      P  返回",W-61.,H-52.,24,SEAFOAM,cn_bold,2,true)
