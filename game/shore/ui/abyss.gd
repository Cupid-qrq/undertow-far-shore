extends "res://shore/ui/observatory.gd"

const Mailbox=preload("res://shore/story/inbox.gd")
const Stamps=preload("res://shore/diegetic/whale_stamps.png")
const AQUA=Color("76f6fb")
const KELP=Color("1a4049")
var probes=[]
var projection_center=Vector2.ZERO
var projection_step=1.
var source_path="menu"
var follow_post=-1


func _draw():
    if not app:return
    if app.state=="vista" and app.atlas.vista:
        sync()
        vista_panel(app.atlas.vista)
        return
    if not app.state in Mailbox.PAGES:
        super()
        return
    if viewer:
        viewer.queue_free()
        viewer=null
    if studio:hide_studio()
    sync()
    var u=app.atlas.inbox
    match app.state:
        "diving":dive_page(u)
        "renew":renewal_page(u)
        "deep_guide":bay_chart(u)
        "stamps":postage(u)
        "homeward":goodnight(u)
    if app.note_time>.0:write(app.screenshot_note,center.x,57.,22,LINEN,cn,1,true)
    if app.config.fps:write("%d FPS"%Engine.get_frames_per_second(),W-28.,27.,17,TEAL,Fixed,2,true)


func handle(e):
    if app.state=="stamps" and e is InputEventKey and e.pressed and e.keycode in [KEY_A,KEY_LEFT,KEY_RIGHT,KEY_D]:
        selection=posmod(selection+(-1 if e.keycode in [KEY_A,KEY_LEFT] else 1),6)
        app.sound.one("hover",-3.)
        return
    if app.state=="deep_guide" and e is InputEventKey and e.pressed and e.keycode in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
        if not buttons.is_empty():selection=posmod(selection+(-1 if e.keycode in [KEY_UP,KEY_W] else 1),buttons.size())
        app.sound.one("hover",-3.)
        return
    super(e)


func deep_cover(fade=.73):
    front(atlas_picture(11),.996)
    rect(.0,.0,W,H,tint(OCEAN,fade*.31))
    wash(shade_left,.0,.0,W*.714,H,tint(BLACK,fade))
    wash(shade_up,.0,.0,W,H*.47,tint(KELP,.126))
    for j in range(64):
        var x=fposmod(31.*j*j+sin(time*.62+j)*11.,W)
        var y=H-fposmod(j*73.+time*(14.+j%7),H)
        disk(x,y,.73+float(j%5),tint(AQUA,.163*(.7+.3*sin(time*1.14+j))),1.14)


func dive_page(u):
    deep_cover(.85)
    var p=tabtitle("鲸眠港","DEEP DIVE")
    var x=p.x
    var y=p.y
    spaced("W H A L E F A L L     /     03",x,y+166.,19,1.973,AQUA,Tall)
    write("海里有一间仍在营业的邮局。",x,y+238.,33,LINEN,cn_bold,0,true)
    write("潜入旧港，关闭三处收音站，帮一头小鲸找回家人。",x,y+286.,23,MILK,cn,0,true)
    var top=y+334.
    if not u.saved.is_empty():
        large_row(x,top,677.,79.,"far.resume_bay","继续下潜","CONTINUE",Mailbox.LOCATION[u.saved.camp],AQUA)
        top+=83.
    for i in 3:
        var note=["跟随鲸歌","标准航程","强化机群"][i]
        large_row(x,top,677.,74.,"far.level_bay.%d"%i,["听潮","远航","风暴"][i],["STORY","STANDARD","STORM"][i],note)
        top+=78.
    large_row(x,top+6.,677.,76.,"far.stamps","邮票册","POSTMARKS","%d / 6"%u.total())
    if u.clears>0:write("完成  %d  次     ·     最高分  %06d"%[u.clears,u.best],x,y+849.,22,AQUA,cn_bold)
    var right=W-x
    draw_postmark(2,Rect2(right-267.,y+493.,251.,251.),true)
    write("候鸟号    /    末班渡轮",right-132.,y+812.,22,LINEN,cn_bold,1,true)
    bookend(true,"独立外传      /      单独存档      ·      可从白鹭号船舵启航")


func draw_postmark(id,area,known,amount=1.):
    var tint0=tint(Color("ffecc0"),amount)
    var w=area.size.x
    var p=area.position
    var margin=w*.044
    var cw=w/13.
    var x=p.x
    var y=p.y
    rect(x+3.,y+6.,w,w,tint(BLACK,.46*amount))
    rect(x,y,w,w,tint0)
    for j in range(13):
        var u=(j+.5)*cw
        for q in [Vector2(u,.0),Vector2(u,w),Vector2(.0,u),Vector2(w,u)]:disk(x+q.x,y+q.y,w*.0176,tint(OCEAN,amount))
    var edge=area.grow(-margin)
    if known:
        var sc=Stamps.get_size()/Vector2(3.,2.)
        var from=Rect2(Vector2(id%3,id/3)*sc,sc).grow(-2.)
        draw_texture_rect_region(Stamps,edge,from,tint(Color.WHITE,amount))
        var pt=area.end-Vector2(.091,.061)*w
        write("0%d"%(id+1),pt.x,pt.y,maxi(13,roundi(w*.117)),tint0,Display,2,true)
    else:
        rect(x+margin,y+margin,edge.size.x,edge.size.y,tint(KELP,amount))
        compass_symbol(area.get_center(),w*.199,tint(MUTE,amount*.44))
        write("%02d"%(id+1),area.get_center().x,area.get_center().y+w*.051,roundi(w*.143),tint(MILK,amount*.74),Display,1)


func postage(u):
    brass_panel()
    var p=tabtitle("邮票册","MARITIME POST")
    var x=p.x
    var y=p.y
    var n=clampi(selection,0,5)
    write("%02d"%u.total(),x+287.,y+93.,40,FIREFLY,Display)
    write("/   06",x+334.,y+93.,23,MILK,Tall)
    var width=258.
    var sep=311.
    for i in 6:
        var a=x+sep*(i%3)
        var b=y+182.+347.*(i/3)
        var box=Rect2(a,b,width,width)
        var owned=bool(u.album&(1<<i))
        var lit=button_area("far.stamp.%d"%i,a-9.,b-9.,width+18.,width+88.)
        draw_postmark(i,box,owned,1. if lit or owned else .467)
        if lit:bracket(a-13.,b-13.,width+26.,width+26.,FIREFLY,27.,3.1)
        write(u.PRINTS[i],a+width*.5,b+303.,22,FIREFLY if lit else MILK,cn_bold,1)
    var left=W*.587
    var top=y+227.
    spaced("03    /    S E A   M A I L",left,top,18,1.74,CIPHER,Fixed)
    write(u.PRINTS[n],left-3.,top+101.,54,LINEN,cn_bold)
    var right=W-p.x
    stroke(left,top+157.,right,top+157.,tint(HAZE,.413))
    var playing=u.last_id==n and app.sound.playback.playing
    if u.album&(1<<n):
        var voice=Book.RADIO["d%d"%(n+34)]
        write("寄信人    /    "+voice[0],left,top+222.,23,AQUA,cn_bold)
        var line0=voice[1]
        var col=21 if W<2100. else 25
        if line0.length()>col:
            var stop=line0.rfind("。",col)
            if stop<8:stop=line0.rfind("，",col)
            if stop>7:col=stop+1
        write(line0.left(col),left,top+291.,25,LINEN,cn)
        if line0.length()>col:write(line0.substr(col),left,top+336.,25,LINEN,cn)
        for j in range(71):
            var level0=(6.+absf(sin(j*2.361+time*1.437))*26.)*(.63+.34*sin(time*3.1+j*.513)) if playing else 2.3
            var k=left+j*7.01
            rect(k,top+451.-level0*.5,3.,level0,AQUA)
        write("停止回放" if playing else "选择邮票，收听语音明信片",left,top+533.,24,FIREFLY,cn_bold)
    else:
        write("藏在    /    "+Mailbox.CLUE[n],left,top+226.,27,FIREFLY,cn_bold)
        write("点亮灯仔的声呐，就能看见海里闪烁的邮票。",left,top+306.,23,MILK,cn)
        write("在潜航海图中选择邮票，还可以标记方位。",left,top+353.,23,MILK,cn)
    bookend(true,"每枚邮票都附有一封语音明信片    /    随时可在这里重听")


func renewal_page(u):
    deep_cover(.96)
    var p=tabtitle("重新下潜？","DIVE AGAIN")
    write("上次的航程停在「"+u.LOCATION[u.saved.camp]+"」。",p.x,p.y+254.,33,LINEN,cn_bold)
    write("重新开始将替换鲸眠港的检查点。邮票和最高分会保留。",p.x,p.y+322.,23,MILK,cn)
    large_row(p.x,p.y+527.,537.,83.,"back","保留原航程","BACK")
    large_row(p.x,p.y+625.,537.,83.,"far.renew_bay","重新开始","RESTART")
    bookend(true)


func goodnight(u):
    deep_cover(.92)
    var r=u.recent
    var p=tabtitle("已投递","ALL MAIL DELIVERED")
    var x=p.x
    var y=p.y
    write("小鲸听到了家人的回音。",x,y+202.,28,LINEN,cn_bold)
    write("%06d"%r.points,x-3.,y+327.,111,AQUA,Display)
    if r.best:write("新纪录",x+356.,y+311.,26,FIREFLY,cn_bold)
    var cards=[["航程",clock(r.time)],["击毁","%d"%r.kills],["邮票","%d / 6"%u.total()],["重试","%d"%r.tries]]
    for i in cards.size():
        var a=x+i*179.
        write(cards[i][0],a,y+395.,21,HAZE,cn)
        write(cards[i][1],a,y+439.,33,LINEN,Tall)
    large_row(x,y+539.,579.,74.,"far.stamps","翻看邮票","POSTMARKS")
    large_row(x,y+625.,579.,74.,"far.again_bay","再来一次","DIVE AGAIN")
    large_row(x,y+711.,579.,74.,"home","返回主菜单","MAIN MENU")
    var side=minf(591.,W*.292)
    draw_postmark(5,Rect2(W-x-side-13.,y+139.,side,side),true)
    write("寄给海上的每一位收件人",W-x-side*.5,y+201.+side,24,LINEN,cn_bold,1,true)
    bookend(false,"鲸眠港    /    外传结束    ·    最高分  %06d"%u.best)


func zone_xy(loc):
    return projection_center+Vector2(loc.x,loc.z+77.)*projection_step


func bay_chart(u):
    var w=app.world
    brass_panel()
    var p=tabtitle("潜航海图","SOUNDINGS")
    var x=p.x
    var y=p.y
    write(w.objective,x,y+185.,29,LINEN,cn_bold)
    write("深度  %02d m    ·    收音站  %d / 3    ·    邮票  %d / 6"%[roundi(w.site.SURFACE-w.pilot.position.y),w.count_receivers(),u.total()],x,y+235.,22,AQUA,cn)
    write("追踪邮票",x,y+324.,26,FIREFLY,cn_bold)
    for i in 6:
        var top=y+355.+i*66.
        var done=bool(u.album&(1<<i))
        var hot=button_area("far.pin.%d"%i,x,top,667.,61.)
        if hot:wash(shade_left,x,top,655.,61.,tint(SEAFOAM,.141))
        var c=HAZE if done else MILK
        write("%02d"%(i+1),x+18.,top+39.,20,c,Fixed)
        write(u.PRINTS[i],x+94.,top+39.,22,c,cn_bold)
        write("已收到" if done else u.CLUE[i],x+306.,top+39.,21,c,cn)
        if i==w.pending_mail:diamond(Vector2(x+614.,top+31.),8.,FIREFLY,true)
        stroke(x,top+64.,x+633.,top+64.,tint(HAZE,.152))
    large_row(x,y+786.,575.,68.,"far.stamps","翻开邮票册","POSTMARKS")
    var area=Rect2(W*.488,y+39.,W*.449,806.)
    var mid=area.get_center()
    projection_center=mid
    projection_step=2.186
    rect(area.position.x,area.position.y,area.size.x,area.size.y,tint(Color("003243"),.49))
    for i in range(-8,9):
        var r=i*43.72
        stroke(mid.x+r,mid.y-367.,mid.x+r,mid.y+367.,tint(CIPHER,.117))
        stroke(mid.x-368.,mid.y+r,mid.x+368.,mid.y+r,tint(CIPHER,.117))
    # The chart shows the two shelf edges and the shape of the shipping channel.
    for i in range(10):
        var left=PackedVector2Array()
        var right=PackedVector2Array()
        for j in range(89):
            var a=PI*j/88.
            var v=.727+.217*cos(a*4.26)+.053*cos(a*13.1)
            var span=(87.+i*4.+sin(a*19.29+i*.19)*2.66)*v
            var z=sin(a+PI*.5)*142.
            left.append(mid+Vector2(-span,z)*projection_step)
            right.append(mid+Vector2(span,z)*projection_step)
        for strip in [left,right]:draw_polyline(strip,tint(SEAFOAM,.091),1.3,true)
    for item in w.site.static_body.get_children():
        if not item is CollisionShape3D or not item.shape is BoxShape3D:continue
        var dim=item.shape.size
        if dim.x>37. or dim.z>49. or dim.y<2. or dim.x<1. or dim.z<1.:continue
        var loc=zone_xy(item.position)
        if not area.grow(-31.).has_point(loc):continue
        var size=Vector2(dim.x,dim.z)*projection_step
        rect(loc.x-size.x*.5,loc.y-size.y*.5,size.x,size.y,tint(CIPHER,.273))
    var pts=PackedVector2Array()
    for loc in w.breadcrumb:pts.append(zone_xy(loc))
    if pts.size()>1:draw_polyline(pts,tint(SEAFOAM,.653),2.61,true)
    for group in [w.site.TRAVEL,w.site.SLIPWAY,w.site.DESCENT]:
        for pt in group:
            var coord=zone_xy(pt)
            disk(coord.x,coord.y,4.,tint(CIPHER,.73),1.66)
    for j in 5:
        var site_pos=[w.site.EAST_END,w.site.WEST_END,w.site.CLINIC,w.site.POST,w.site.TRENCH][j]
        var here=zone_xy(site_pos)
        var caption=["听潮街","西港支局","海贝儿科","鲸眠港邮局","月冠海沟"][j]
        var lit=bool(w.post&(1<<j)) if j<3 else w.camp>=(1 if j==3 else 4)
        var c=SEAFOAM if lit else FIREFLY
        diamond(here,11.,c,lit,2.)
        var base=here+Vector2(18.,7.)
        if j==1:base.x-=136.
        rect(base.x-7.,base.y-26.,cn.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+14.,34.,tint(BLACK,.75))
        write(caption,base.x,base.y,20,c,cn_bold)
    for i in 6:
        var q=zone_xy(w.site.MAIL[i])
        var col=FIREFLY if w.pending_mail==i else AQUA
        if i==selection or i==w.pending_mail:disk(q.x,q.y,21.+sin(time*4.)*4.,col,2.)
        rect(q.x-12.,q.y-12.,24.,24.,col if not u.album&(1<<i) else CIPHER)
        write(str(i+1),q.x,q.y+7.,17,INK,Fixed,1)
    var player=zone_xy(w.pilot.position)
    var aim=Vector2(-sin(w.pilot.yaw),-cos(w.pilot.yaw))
    var lateral=aim.orthogonal()
    disk(player.x,player.y,15.,GLASS)
    draw_colored_polygon(PackedVector2Array([player+aim*17.,player-aim*10.+lateral*10.,player-aim*5.,player-aim*10.-lateral*10.]),MILK)
    bracket(area.position.x,area.position.y,area.size.x,area.size.y,CIPHER,22.,1.74)
    write("N",area.position.x+47.,area.position.y+53.,23,FIREFLY,Fixed)
    spaced("BAY   03    /    20 M",area.end.x-236.,area.end.y-37.,16,1.07,HAZE,Fixed)
    bookend(true,"选择未收到的邮票，在海中显示方位与深度    ·    再次选择取消追踪")


func entrance(w):
    var film=w.overture
    var id=film.slot
    var f=smoothstep(.0,.718,film.age)
    var h=H*.091
    rect(.0,.0,W,h*f,BLACK)
    rect(.0,H-h*f,W,h*f,BLACK)
    subtitles_shore(w,H-h*.791)
    if film.stamp>.0 and not app.hide_hud:
        var x=W*.077
        var y=H*.59
        var alpha=film.stamp
        wash(shade_left,.0,.0,W*.49,H,tint(BLACK,alpha*.573))
        rect(x,y-41.,42.,4.,tint(SIGNAL,alpha))
        spaced("0%d    /    "%[id+1]+Book.EN[id],x+62.,y-33.,19,1.69,tint(FIREFLY,alpha),Fixed)
        write(Book.NAMES[id],x-6.,y+62.,87,tint(LINEN,alpha),Fonts.CHAPTER[id],0,true)
        write(Book.PLACE[id],x+1.,y+114.,22,tint(MILK,alpha),Fixed,0,true)
    if film.outro>.0 and not app.hide_hud:
        write(("A" if app.pad_mode else app.bindings.label(KEY_E))+"    跳过",W-64.,H-h*.39,21,tint(MILK,film.outro*.77),cn,2,true)
    if film.shield>0.:rect(.0,.0,W,H,tint(BLACK,film.shield))


func hud(w):
    if w.expedition and w.overture:
        entrance(w)
        return
    super(w)
    if not app.atlas.in_bay() or w.chapter_ended or app.hide_hud:return
    var p=w.pilot
    var c=p.camera
    if p.rig.glance>.67 or (p.selected==2 and p.rig.aim>.64):return
    var x=W-92.
    var y=H*.492
    var depth=w.site.SURFACE-p.position.y
    for j in range(-8,9):
        var a=roundi(depth)+j
        var k=1.-absf(j)*.086
        var dy=y+(a-depth)*11.11
        stroke(x,dy,x+(21. if a%5==0 else 9.),dy,tint(LINEN,k*.86),1.61)
    rect(x-93.,y-17.,97.,36.,tint(GLASS,.883))
    write("%04.1f"%depth,x-32.,y+8.,20,AQUA,Fixed,2,true)
    write("m",x-22.,y+7.,19,LINEN,Tall,0,true)
    var next=w.next_signal
    if next.is_finite():
        var delta=next.y-p.position.y
        if absf(delta)>2.51 and w.prompt=="":
            var text=("上浮" if delta>0 else "下潜")+"  %d m"%roundi(absf(delta))
            write(text,x+14.,y+138.,18,FIREFLY,cn_bold,2,true)
    if p.glide>0.:
        write("巡  游      %.1f"%p.glide,center.x,H-142.,21,AQUA,cn_bold,1,true)
    if w.curtains:
        var gap=absf(w.curtains[0][2]-p.position.y-1.)
        if gap<1.46:write("光幕靠近    /    改变深度",center.x,211.,25,FIREFLY,cn_bold,1,true)
    var u=app.atlas.inbox
    for i in 6:
        if u.album&(1<<i):continue
        var q=w.site.MAIL[i]
        var dist=q.distance_to(c.global_position)
        var pin=w.pending_mail==i
        if c.is_position_behind(q) or (not pin and dist>16. and (w.sweep_time<=.0 or dist>65.)):continue
        var v=c.unproject_position(q)
        if not Rect2(18.,91.,W-36.,H-242.).has_point(v) or dist<2.3:continue
        var col=FIREFLY if pin else AQUA
        border(v.x-11.,v.y-11.,22.,22.,col,2.17)
        var note="邮票  %d m"%roundi(dist)
        if pin:note+="    /    深度 %d m"%roundi(w.site.SURFACE-q.y)
        write(note,v.x,v.y+41.,19,col,cn_bold,1,true)
    if w.stamp_time>.0:
        var a=smoothstep(.0,.31,w.stamp_time)
        var q=Vector2(63.,H*.252)
        draw_postmark(w.stamp_id,Rect2(q,Vector2.ONE*149.),true,a)
        write(u.PRINTS[w.stamp_id],q.x+76.,q.y+187.,23,tint(LINEN,a),cn_bold,1,true)
        write("0%d   /   06"%u.total(),q.x+76.,q.y+221.,16,tint(AQUA,a),Fixed,1,true)


func mission_tracker(w):
    if not app.atlas.in_bay():
        super(w)
        return
    var x=57.
    var y=66.
    diamond(Vector2(x+12.,y-9.),11.,AQUA,false,2.6)
    write("鲸眠港    /    "+w.station_name,x+41.,y,21,MILK,cn_bold,0,true)
    write(w.objective,x,y+46.,32,LINEN,cn_bold,0,true)
    var note=w.subgoal
    if app.pad_mode:
        note=note.replace("空格上浮","A 上浮").replace("CTRL 下潜","B 下潜").replace("G ","LS ").replace("M ","← ")
    else:note=app.bindings.caption(note)
    write(note,x,y+81.,20,MILK,cn,0,true)
    if w.task.kind=="swim" and w.seconds<7.3:
        write("面对光圈，推左摇杆" if app.pad_mode else "按住 "+app.bindings.label(KEY_W)+"，鼠标控制下潜角度",x,y+119.,20,AQUA,cn_bold,0,true)
    if w.station==2:
        for j in range(w.ORDER.size()):
            var lit=w.tuned==j
            var col=FIREFLY if lit else (AQUA if j<w.tuned else HAZE)
            var xx=x+j*51.
            rect(xx,y+109.,42.,41.,tint(BLACK,.751))
            border(xx,y+109.,42.,41.,col,2.1 if lit else 1.)
            write(str(w.ORDER[j]+1),xx+21.,y+138.,22,col,Fixed,1)


func loading():
    if app.next_action!="far" or not app.atlas.diving:
        super()
        return
    deep_cover(.71)
    var x=W*.067
    var y=H*.49
    spaced("03   /   WHALEFALL",x,y-133.,22,3.,AQUA,Fixed)
    write("鲸眠港",x,y,97,LINEN,cn_bold)
    write("独立外传    ·    水下邮局",x,y+81.,28,FIREFLY,cn_bold)
    write("用视角控制下潜方向，松开方向键后会慢慢停下。",x,y+162.,25,LINEN,cn)
    stroke(x,H-126.,W-x,H-126.,tint(HAZE,.53))
    rect(x,H-128.,(W-2.*x)*app.load_progress,4.,AQUA)
    write(app.load_text,x,H-157.,22,LINEN,cn_bold)


func pause_screen():
    if app.world.expedition and app.world.overture:
        matte(.73)
        var p0=tabtitle("已暂停","CINEMATIC")
        write(Book.NAMES[app.world.current_zone]+"    /    "+Book.TITLES[app.world.current_zone],p0.x,p0.y+186.,31,FIREFLY,cn_bold)
        large_row(p0.x,p0.y+317.,581.,83.,"resume","继续观看","RESUME")
        large_row(p0.x,p0.y+419.,581.,83.,"far.omit","跳过片头","SKIP")
        large_row(p0.x,p0.y+521.,581.,83.,"settings","设置","OPTIONS")
        large_row(p0.x,p0.y+623.,581.,83.,"home","返回主菜单","MAIN MENU")
        bookend(false,"游戏进度从本章的第一个检查点开始。")
        return
    if not app.atlas.in_bay():
        super()
        return
    var w=app.world
    matte(.741)
    var p=tabtitle("鲸眠港","PAUSED")
    var rows=[["resume","继续下潜","RESUME"],["far.soundings","潜航海图","CHART"],["far.stamps","邮票册","POSTMARKS"],["photo","摄影模式","PHOTO"],
        ["restart","重试检查点","RETRY"],["settings","设置","OPTIONS"],["far.manual","操作指南","CONTROLS"],["home","返回主菜单","MAIN MENU"]]
    write(w.objective,p.x,p.y+181.,28,LINEN,cn_bold)
    for j in rows.size():
        var a=rows[j]
        large_row(p.x,p.y+238.+j*73.,591.,69.,a[0],a[1],a[2])
    bookend(false,"面向目标前进    /    A 上浮    B 下潜    LS 巡游" if app.pad_mode else app.bindings.caption("空格上浮    /    CTRL 下潜    /    G 巡游    /    T 探测邮票    /    M 打开海图"))


func result(victory):
    if not app.atlas.in_bay():
        super(victory)
        return
    matte(.764)
    var p=tabtitle("失去联络","SIGNAL LOST")
    write("白鹭号已定位到「"+app.world.station_name+"」的救生信号。",p.x,p.y+246.,26,LINEN,cn_bold)
    large_row(p.x,p.y+447.,567.,83.,"retry","返回检查点","RETRY")
    large_row(p.x,p.y+551.,567.,83.,"home","返回主菜单","MAIN MENU")
    bookend(false,"已经收到的邮票会保留")


func vista_panel(v):
    if v.film:return
    var name0=v.NAMES[v.location]
    var n=v.STOPS.find(v.location)
    if v.building:
        rect(.0,.0,W,H,BLACK)
        write(name0,center.x,center.y,48,LINEN,cn_bold,1)
        write("观景台    /    %02d    —    12"%(n+1),center.x,center.y+66.,21,SIGNAL,cn,1)
        return
    var alpha=1.-smoothstep(.0,.42,v.intro)
    if not v.stop:alpha=maxf(alpha,smoothstep(v.length0-.46,v.length0,v.seconds))
    rect(.0,.0,W,H,tint(BLACK,alpha))
    if v.quiet:return
    var x=W*.047
    var y=H-153.
    var show=1.-smoothstep(3.67,4.57,v.ui_delay)
    var hint=maxf(show,1.-smoothstep(2.7,4.3,v.intro))
    var head=1.-smoothstep(3.7,5.1,v.age)
    wash(shade_down,.0,H*.71,W,H*.29,tint(BLACK,.811*hint))
    wash(shade_up,.0,.0,W,H*.21,tint(BLACK,.811*maxf(head,show)))
    if hint>.0:
        rect(x,y-18.,39.,4.,tint(SIGNAL,hint))
        spaced("VISTA   /   %02d    "%(n+1)+v.EN[v.location],x+58.,y-9.,21,1.81,tint(LINEN,hint),Tall)
        write(name0,x-3.,y+61.,56,tint(LINEN,hint),Fonts.FRONT[v.location],0,true)
        var pos=x
        for i in 4:
            rect(pos,y+89.,80.,3.,tint(PARCHMENT,hint*.33))
            if i==v.mark:rect(pos,y+89.,80.*maxf(.031,v.seconds/v.length0),3.,tint(SIGNAL,hint))
            elif i<v.mark:rect(pos,y+89.,80.,3.,tint(PARCHMENT,hint))
            pos+=89.
        var stop_text="继续" if v.stop else "定镜"
        var nav=[["pause",stop_text,"空格"],["reverse","上个镜头","←"],["forward","下个镜头","→"],["last","上一站","A"],["next","下一站","D"],["hide","全景","H"],["leave","返回","Esc"]]
        var left=W-x-1070.
        if app.pad_mode:
            var mapping=["A","←","→","LB","RB","Y","B"]
            for k in nav.size():nav[k][2]=mapping[k]
        for j in nav.size():
            var g=nav[j]
            var selected=button_area("far.pan."+g[0],left-10.,y+24.,151.,77.)
            var f=tint(SIGNAL if selected else LINEN,show)
            write(g[2],left,y+44.,17,tint(PARCHMENT,show*.86),cn_bold)
            write(g[1],left,y+84.,22,f,cn_bold if selected else cn,0,true)
            if selected:rect(left,y+96.,56.,3.,tint(SIGNAL,show))
            left+=159.
    var strength=maxf(head,show)
    if strength>.0:
        var title=v.SONG[v.score]
        write("观 景 台",x,81.,26,tint(LINEN,strength),cn_bold)
        stroke(x+123.,56.,x+123.,84.,tint(MILK,strength*.38))
        write("环海航线    /    实时画面",x+152.,80.,20,tint(MILK,strength),cn)
        for k in 13:
            var h=6.+absf(sin(k*3.36+time)*cos(time*2.7+k*.89))*20.
            rect(W-x-312.+k*6.,71.-h*.5,3.,h,tint(SIGNAL,strength))
        write(title,W-x,80.,22,tint(LINEN,strength),cn,2)
    if app.note_time>.0:write(app.screenshot_note,center.x,74.,21,LINEN,cn,1,true)
    if app.config.fps:write("%d FPS"%Engine.get_frames_per_second(),W-24.,24.,16,TEAL,Fixed,2,true)
