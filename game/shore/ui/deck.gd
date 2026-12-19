extends "res://shore/ui/promenade.gd"

const SLEEVE=preload("res://shore/pictures/sleeve.png")
const SEA_ROOMS=["航线图","唱片机","遗音档案","装备工坊","收集墙","操作手册","船舵","气象","巡航","灯光试炼","观鲸"]
const BRIDGE_REGIONS=["天气控制","继续航程","巡航委托"]
var ship_icons={}


func _draw():
    if app==null:return
    if app.state not in ["directory","vinyl","range_intro","range_end","captain"]:
        super()
        return
    sync()
    if not app.world:return
    if app.state=="captain":captain()
    elif app.state=="vinyl":jacket()
    elif app.state=="directory":directory()
    else:range_panel()
    if app.note_time>.0:write(app.screenshot_note,center.x,56.,22,MILK,cn,1,true)


func captain():
    var u=app.atlas
    matte(.742)
    var p=tabtitle("选择去向","HELM")
    var msg="前往燃灯屿，寻找十七年前的来信。"
    if u.can_continue():
        var data=u.journey if not u.journey.is_empty() else u.pending
        msg="继续航程    /    "+Book.NAMES[data.chapter]+"    ·    "+Book.TITLES[data.chapter]
    write(msg,p.x,p.y+219.,28,LINEN,cn_bold)
    large_row(p.x,p.y+361.,597.,87.,"far.sail","继续远岸" if u.can_continue() else "启程","SET SAIL")
    large_row(p.x,p.y+464.,597.,87.,"far.chart","航线图","CHAPTERS")
    large_row(p.x,p.y+567.,597.,87.,"far.dive","鲸眠港","DEEP DIVE")
    large_row(p.x,p.y+670.,597.,87.,"far.convoy","逐浪救援","LIFELINE")
    large_row(p.x,p.y+773.,597.,87.,"back","离开船舵","RETURN")
    bookend(false,"启航时会暂时离开白鹭号。你可以随时从主菜单登船。")


func hud(w):
    if not w.expedition or w.session_type!="hub":
        super(w)
        return
    if app.hide_hud:return
    if w.sightseeing>.0:
        var f=smoothstep(.0,1.36,w.sightseeing)*(1.-smoothstep(22.8,24.,w.sightseeing))
        rect(0,0,W,96.*f,BLACK)
        rect(0,H-96.*f,W,96.*f,BLACK)
        write("A   继续" if app.pad_mode else app.bindings.label(KEY_E)+"   继续",W-166.,H-39.,21,tint(LINEN,f*.81),cn)
        subtitles_shore(w,H-85.)
        rect(.0,.0,W,H,tint(BLACK,1.-smoothstep(.0,.6,absf(13.5-w.sightseeing))))
        return
    var p=w.pilot
    if w.range_on:
        range_hud(w,p)
        subtitles_shore(w)
        return
    var x=66.
    var y=71.
    wash(shade_up,.0,.0,W,H*.25,tint(BLACK,.459))
    wash(shade_down,.0,H*.77,W,H*.23,tint(BLACK,.46))
    var label0="白 鹭   /   17"
    diamond(Vector2(x+12.,y-9.),13.,SIGNAL)
    diamond(Vector2(x+12.,y-9.),6.,LINEN,true)
    write(label0,x+43.,y,24,LINEN,cn_bold,0,true)
    write(w.area_name,x,y+51.,33,MILK,cn_bold,0,true)
    write("23°19′ N    /    11.5 KN",W-x,y-4.,18,MILK,Fixed,2,true)
    write("海上救助队     ·     "+w.COPIES[app.atlas.sun_time],W-x,y+39.,20,FIREFLY,cn_bold,2,true)
    var c=p.camera
    var near=w.current_station
    for j in w.site.stations.size():
        var item=w.site.stations[j]
        var q=item[1]
        var d=q.distance_to(c.global_position)
        if d>24. or c.is_position_behind(q):continue
        if absf(q.y-c.global_position.y)>3.06:continue
        if d>10. and item[0]!="range":continue
        if j!=near and (not w.trace(c.global_position,q).is_empty() or d<1.38):continue
        var s=c.unproject_position(q)
        if not Rect2(69.,113.,W-138.,H-263.).has_point(s):continue
        var hue=FIREFLY if j==near else LINEN
        var a=1. if j==near else .66
        if j==near and s.distance_to(center)<63.:continue
        disk(s.x,s.y,13.,tint(GLASS,.623*a))
        diamond(s,7.,tint(hue,a),j==near,1.8)
        if j!=near and d<6.17:
            write(SEA_ROOMS[j],s.x,s.y-29.,19,tint(hue,.95),cn_bold,1,true)
    disk(center.x,center.y,3.,LINEN)
    disk(center.x,center.y,8.,tint(BLACK,.46),1.4)
    if w.prompt:
        var length0=cn_bold.get_string_size(w.prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+111.
        var left0=center.x-length0*.5
        var top=center.y+116.
        rect(left0,top,length0,61.,tint(GLASS,.916))
        rect(left0,top,4.,61.,REDLEAD)
        keycap("X" if app.pad_mode else app.bindings.label(KEY_E),left0+17.,top+13.,42.,34.,LINEN,true)
        write(w.prompt,left0+79.,top+40.,24,LINEN,cn_bold)
    var caption=app.bindings.label(KEY_M)+"   船内导览        P   摄影模式        ESC   暂停"
    if app.pad_mode:caption="←   船内导览       BACK   摄影模式       START   暂停"
    write(caption,x,H-51.,20,LINEN,cn,0,true)
    if w.listening:
        var t=H-63.
        for j in 9:
            var d=4.+absf(sin(time*6.68+j*.56))*21.
            rect(W-x-342.+5.*j,t-d*.5,2.743,d,FIREFLY)
        write("唱片机    /    "+w.NAMES[w.vinyl_id],W-x,t+7.,21,LINEN,cn_bold,2,true)
    if w.toast_timer>.0:write(w.toast,center.x,H-156.,24,PARCHMENT,cn_bold,1,true)
    elif w.deck_intro>.0:
        var a=smoothstep(.0,.78,w.deck_intro)*(1.-smoothstep(5.,6.,w.deck_intro))
        var msg="前方进入航海室    /    沿两侧舷梯登上驾驶台    /    船尾有灯光试炼"
        rect(center.x-414.,H-187.,828.,62.,tint(GLASS,.727*a))
        write(msg,center.x,H-147.,23,tint(MILK,a),cn_bold,1)
    subtitles_shore(w,H-269.)
    if w.blink_time>.0:rect(.0,.0,W,H,tint(BLACK,.74*w.blink_time))
    rect(.0,.0,W,H,tint(BLACK,1.-smoothstep(.0,.61,w.seconds)))


func loading():
    if app.next_action!="far" or not app.atlas.boarding:
        super()
        return
    rect(.0,.0,W,H,GLASS)
    var w=minf(H*.74,W*.421)
    var x=W*.071
    var top=H*.5-w*.5
    picture(SLEEVE,W-x-w,top,w,w)
    spaced("17    /    WHITE EGRET",x,center.y-147.,20,3.1,SEAFOAM,Fixed)
    write("白 鹭 号",x-4.,center.y-23.,84,LINEN,cn_bold)
    write("吹吹海风，听张唱片。",x,center.y+69.,29,MILK,cn)
    write("驾驶台在楼上。",x,center.y+122.,27,MILK,cn)
    stroke(x,H-116.,x+736.,H-116.,tint(MILK,.31))
    stroke(x,H-116.,x+736.*app.load_progress,H-116.,SIGNAL,3.2)
    write(app.load_text,x,H-146.,22,PARCHMENT,cn)


func pause_screen():
    var w=app.world
    if not app.atlas.on_ship():
        super()
        return
    matte(.65)
    var p=tabtitle("白 鹭 号","EGRET   /   PAUSED")
    var rows=[["resume","继续","RESUME"]]
    if w.range_on:
        rows.append(["far.lights","重新试炼","RESTART"])
        rows.append(["far.stop","结束试炼","STOP"])
    else:
        rows.append(["far.directory","船内导览","DECK PLAN"])
        rows.append(["photo","摄影模式","PHOTO MODE"])
        rows.append(["study.open","机体图鉴","SURVEY"])
        rows.append(["restart","返回甲板","RESET"])
    rows.append_array([["settings","设置","OPTIONS"],["far.manual","操作指南","CONTROLS"],["home","离开白鹭号","MAIN MENU"]])
    for j in rows.size():
        var a=rows[j]
        large_row(p.x,p.y+185.+82.*j,542.,76.,a[0],a[1],a[2])
    bookend(false,"登船与试炼都不会改变主线进度")


func directory():
    var w=app.world
    matte(.86)
    var p=tabtitle("船内导览","WHITE EGRET    /    DECK PLAN")
    var x=p.x
    var y=p.y
    var rows=[["船首","观鲸台","沿中间过道穿过航海室"],["上层","驾驶台","从主甲板左右两侧舷梯登船"],
        ["主层","航海室","查看航线、工坊、档案与唱片"],["船尾","灯光试炼","站在雷达台旁，参加限时挑战"]]
    for j in 4:
        var r=rows[j]
        var py=y+226.+147.*j
        write("0%d   /   %s"%( [j+1,r[0]] ),x,py,20,FIREFLY,cn_bold)
        write(r[1],x,py+52.,32,MILK,cn_bold)
        write(r[2],x+206.,py+49.,22,HAZE,cn)
        stroke(x,py+87.,x+675.,py+87.,tint(HAZE,.38))
    write("当前位置   /   "+w.area_name,x,y+840.,22,SEAFOAM,cn_bold)
    var scale0=11.79
    var cx=W*.696
    var origin=Vector2(cx,y+467.)
    var poly=PackedVector2Array()
    for k in w.site.HULL_LINE:poly.append(origin+Vector2(k[1],k[0])*scale0)
    for j in range(w.site.HULL_LINE.size()-1,-1,-1):
        var k=w.site.HULL_LINE[j]
        poly.append(origin+Vector2(-k[1],k[0])*scale0)
    draw_colored_polygon(poly,tint(SEAFOAM,.126))
    poly.append(poly[0])
    draw_polyline(poly,tint(SEAFOAM,.621),2.21,true)
    for sign0 in [-1.,1.]:
        for j in 10:
            var yy=origin.y+64.+j*9.81
            stroke(cx+sign0*29.,yy,cx+sign0*57.,yy,tint(MILK,.67))
    border(cx-62.,origin.y-137.,124.,184.,LINEN)
    rect(cx-36.,origin.y-62.,72.,29.,tint(FIREFLY,.61))
    disk(cx,origin.y+213.,55.,FIREFLY,2.)
    var pilot=w.pilot.position
    var here=origin+Vector2(pilot.x,pilot.z)*scale0
    disk(here.x,here.y,17.,tint(SEAFOAM,.47))
    disk(here.x,here.y,8.,LINEN)
    chevron(here+Vector2.UP.rotated(-w.pilot.yaw)*21.,Vector2.UP.rotated(-w.pilot.yaw)*9.,MILK,3.)
    var signs=[[-29.7,"观鲸台"],[-9.6,"驾驶台    /    巡航委托"],[-4.6,"航线图    /    航海室"],[2.7,"遗音墙    /    手册"],[8.5,"舷梯"],[16.3,"灯光试炼"]]
    for j in signs.size():
        var q=signs[j]
        var v=origin.y+q[0]*scale0
        stroke(cx+87.,v,cx+154.,v,tint(LINEN,.71))
        disk(cx+87.,v,3.,FIREFLY)
        write(q[1],cx+173.,v+7.,20,LINEN,cn_bold)
    for j in 3:
        var name0=["电台","唱片机","装备工坊"][j]
        var v=origin.y+[-9.6,-4.6,1.7][j]*scale0
        stroke(cx-87.,v,cx-142.,v,tint(LINEN,.73))
        disk(cx-87.,v,3.,FIREFLY)
        write(name0,cx-163.,v+8.,20,LINEN,cn_bold,2)
    bookend(true,"靠近物件按 X 互动" if app.pad_mode else app.bindings.caption("M    关闭导览        ·        靠近物件按 E 互动"))


func jacket():
    var w=app.world
    matte(.92)
    var p=tabtitle("白鹭号唱片机","SOUNDTRACK")
    var x=p.x
    var y=p.y
    var width=minf(W*.389,757.)
    var right=W-p.x
    var active=w.listening
    var a=w.vinyl_id
    var side=minf(W*.296,569.)
    var art_x=right-side-222.
    var art_y=center.y-side*.555
    var mx=art_x+side*.889
    var my=art_y+side*.492
    var r=side*.481
    disk(mx,my,r,Color("080c0e"))
    for j in range(86):
        var rad=r*(.98-j*.00793)
        var color=tint(CIPHER,.106 if j%4 else .17)
        disk(mx,my,rad,color,.78)
    disk(mx,my,r*.281,REDLEAD)
    disk(mx,my,r*.211,OCEAN,.93)
    disk(mx,my,r*.068,LINEN)
    var roll=time*3.491 if active else 1.42
    for j in 8:
        var ph=roll+PI*j/4.
        arc(mx,my,r*.211,ph,ph+.338,LINEN,2.01)
    for ph in [-1.24,1.83]:
        for j in 39:
            var rad=r*(.342+j*.01592)
            arc(mx,my,rad,ph,ph+.387,tint(HAZE,.036),4.)
    rect(art_x+12.,art_y+16.,side+3.,side+2.,tint(BLACK,.646))
    picture(SLEEVE,art_x,art_y,side,side)
    for j in w.RECORDS.size():
        var id=w.RECORDS[j]
        var y0=y+149.+49.36*j
        var on=button_area("far.disc."+str(id),x,y0,width,48.)
        var c=GLASS if on else (FIREFLY if id==a and active else LINEN)
        if on:rect(x,y0,width,48.,LINEN)
        else:stroke(x,y0+48.,x+width,y0+48.,tint(MILK,.189))
        write("%02d"%(j+1),x+24.,y0+31.,19,REDLEAD if on else SIGNAL,Fixed)
        write(w.NAMES[id],x+106.,y0+33.,23,c,cn_bold if on else cn)
        write(clock(w.LENGTHS[id]),x+width-28.,y0+33.,22,c,Tall,2)
        if id==a and active:
            for k in 8:
                var h=3.+absf(sin(time*6.2+k*.54))*22.
                rect(x+width-155.+5.*k,y0+23.-.5*h,2.66,h,c)
    var has_b=a not in [6,7]
    if has_b:
        large_row(x,y+766.,width,76.,"far.flip","切换声部","EXPLORATION" if w.record_mix else "ACTION","探索" if w.record_mix else "交战")
    else:write("单面唱片    /    钢琴和室内乐",x,y+816.,21,HAZE,cn)
    var cy=art_y+side+48.
    var text="未播放"
    if active:text="正在播放    /    "+w.NAMES[a]+("    ·    交战" if w.record_mix else "")
    write(text,art_x,cy,22,PARCHMENT,cn_bold)
    var elapsed0=w.vinyl_played if active else .0
    stroke(art_x,cy+29.,right-55.,cy+29.,tint(MILK,.36),2.)
    if active:stroke(art_x,cy+29.,lerpf(art_x,right-55.,elapsed0/w.LENGTHS[a]),cy+29.,FIREFLY,3.92)
    bookend(true,"选择曲目播放，再次选择停止。离开唱片机后仍可收听。")


func range_panel():
    var w=app.world
    var finish=app.state=="range_end"
    matte(.746)
    var p=tabtitle("试炼完成" if finish else "灯光试炼","LIGHT CHASER")
    var x=p.x
    var y=p.y
    if finish:
        write("命中  %03d       /       中心  %03d       /       最长连击  %03d"%[w.on_target,w.precision_hits,w.sustained],x,y+193.,25,PARCHMENT,cn_bold)
        write("%06d"%w.points,x,y+361.,131,LINEN,Display)
        if w.previous_best<w.points:write("刷新纪录",x+512.,y+347.,31,FIREFLY,cn_bold)
        write("命中率   %d%%        /        漏掉   %02d"%[roundi(100.*w.on_target/maxi(1,w.shots)),w.missed],x,y+441.,23,MILK,cn)
    else:
        write("45   秒",x,y+248.,89,LINEN,cn_bold)
        write("点亮海面上浮动的灯环，尽量保持连击。",x,y+349.,29,PARCHMENT,cn_bold)
        write("命中圆心有额外得分。较大的金色光核分数翻倍。",x,y+413.,24,MILK,cn)
        write("可以自由切换全部六件装备，试炼期间站位固定。",x,y+464.,23,HAZE,cn)
    write("个人最高   %06d     /    最长连击  %d"%[app.atlas.range_best,app.atlas.range_chain],x,y+574.,22,SEAFOAM,cn_bold)
    large_row(x,y+633.,564.,84.,"far.lights","再来一次" if finish else "开始试炼","REPLAY" if finish else "START")
    large_row(x,y+725.,564.,84.,"far.stop","回到甲板","LEAVE")
    bookend(false,"试炼纪录与航程分开保存")


func range_hud(w,p):
    var focus_view=p.selected==2 and p.rig.aim>=.675
    wash(shade_up,.0,.0,W,H*.24,tint(BLACK,.44))
    wash(shade_down,.0,H*.71,W,H*.29,tint(GLASS,.44))
    effects(w,p)
    if focus_view:scope(w,p)
    else:tools_panel(p,w)
    center_graph(w,p,focus_view)
    var x=74.
    var y=93.
    if w.prep>.0:
        write(str(ceili(w.prep)),center.x,center.y-41.,134,LINEN,Display,1,true)
    else:
        write("灯 光 试 炼",x,y-29.,23,PARCHMENT,cn_bold,0,true)
        write("%06d"%w.points,x,y+41.,65,LINEN,Display,0,true)
        write("%02d.%01d"%[floori(w.left),int(w.left*10.)%10],center.x,99.,59,RED if w.left<8. else LINEN,Display,1,true)
        stroke(center.x-166.,122.,center.x+166.,122.,tint(HAZE,.47),3.)
        stroke(center.x-166.,122.,center.x-166.+332.*w.left/w.RANGE,122.,FIREFLY,4.)
        write("连续命中    /   %02d"%w.chain_len,W-x,y-8.,27,FIREFLY,cn_bold,2,true)
        write("中心  %02d      命中  %02d"%[w.precision_hits,w.on_target],W-x,y+31.,22,MILK,cn,2,true)
        if w.note_age>.0:
            var color=FIREFLY if w.note_center else LINEN
            var a=smoothstep(.0,.21,w.note_age)
            write(("中心  " if w.note_center else "")+"+%03d"%w.note_value,center.x,center.y+116.-36.*(.67-w.note_age),26,tint(color,a),cn_bold,1,true)
