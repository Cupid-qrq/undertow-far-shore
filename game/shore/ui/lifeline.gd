extends "res://shore/ui/abyss.gd"

const MAYDAY=preload("res://shore/pictures/mayday.png")
const PASS=preload("res://shore/maps/channel.gd")
const SALT=Color("fcebc5")
const NAVY_BLUE=Color("091a2c")
const LANTERN=Color("ffb82e")
const NAVIGATION=["听潮","远航","破浪"]


func _draw():
    if not app or app.state not in app.atlas.harbor.PAGES:
        super()
        return
    sync()
    var v=app.atlas.harbor
    match app.state:
        "convoy":briefing(v)
        "relaunch":renew(v)
        "pilotage":harbour_chart(app.world)
        "beacons":summary_card(v)
    if app.note_time>.0:write(app.screenshot_note,center.x,69.,22,SALT,cn,1,true)


func briefing(v):
    front(MAYDAY,.46)
    var x=W*.066
    var y=(H-1080.)*.5+93.
    rect(x,y+7.,42.,4.,LANTERN)
    spaced("THE EGRET    /    LIFELINE",x+61.,y+15.,22,2.71,SALT,Tall)
    write("逐浪救援",x-6.,y+136.,114,LINEN,Fonts.BRUSH)
    write("一艘接送合唱团的渡轮，在浓雾里迷失了方向。",x,y+221.,25,MILK,cn)
    write("驾驶白鹭号穿过海峡，登岸点亮三座信号塔。",x,y+265.,25,MILK,cn)
    var width=568.
    stroke(x,y+328.,x+width,y+328.,tint(HAZE,.64))
    var lines=["4.51 公里","18 道浮标","3 处港区"]
    for i in 3:
        var bx=x+i*198.
        diamond(Vector2(bx+6.,y+363.),7.,LANTERN,true)
        write(lines[i],bx+26.,y+371.,21,SALT,cn_bold)
    stroke(x,y+397.,x+width,y+397.,tint(HAZE,.64))
    var by=y+445.
    if v.pending:
        var d=v.pending
        large_row(x,by,width,76.,"far.convoy_resume","继续救援","RESUME",v.PLACES[d.camp],AQUA)
        by+=91.
    for j in 3:
        large_row(x,by+81.*j,width,76.,"far.convoy_level."+str(j),NAVIGATION[j],["STORY","NORMAL","STORM"][j],["轻松航行","标准救援","强化机群"][j],LANTERN)
    if v.rounds:
        spaced("PERSONAL BEST",W-x-286.,H-257.,21,2.63,SALT,Tall)
        write("%06d"%v.best,W-x,H-166.,94,LINEN,Display,2)
        write("最长连过  %02d    ·    最快  %s"%[v.chain,clock(v.record_ms*.001)],W-x,H-121.,20,SALT,cn,2)
    bookend(true,"设有独立检查点    /    航行中途退出会回到本段起点")


func renew(v):
    front(MAYDAY,.77)
    var p=tabtitle("重新出航","RESET")
    write("新航程会替换「%s」的救援检查点。"%v.PLACES[v.pending.camp],p.x,p.y+241.,32,LINEN,cn_bold)
    write("你的主线、外传和历史纪录都会保留。",p.x,p.y+293.,22,MILK,cn)
    large_row(p.x,p.y+521.,534.,81.,"back","保留进度","CANCEL")
    large_row(p.x,p.y+612.,534.,81.,"far.convoy_reset","重新出航","RESTART","",LANTERN)
    bookend()


func loading():
    if app.next_action!="far" or not app.atlas.crossing:
        super()
        return
    front(MAYDAY,.49)
    var x=W*.067
    var y=H*.413
    spaced("LIFELINE   /   海 上 救 助 队",x,y-133.,21,2.71,SALT,cn_bold)
    write("逐浪救援",x-4.,y,114,LINEN,Fonts.BRUSH)
    write("航标依次点亮之前，请保持无线电畅通。",x,y+71.,26,MILK,cn)
    write("长按前进键提速。接近港口时，白鹭会自动接管船舵。",x,y+129.,23,MILK,cn)
    stroke(x,H-126.,W-x,H-126.,tint(SALT,.37))
    rect(x,H-128.,(W-2.*x)*app.load_progress,4.,LANTERN)
    write(app.load_text,x,H-157.,22,LINEN,cn_bold)
    write("%03d %%"%roundi(app.load_progress*100.),W-x,H-157.,24,MILK,Fixed,2)


func hud(w):
    if not w.expedition or w.session_type!="channel" or w.chapter_ended:
        super(w)
        return
    if not w.sailing:
        super(w)
        if w.shut>.0:rect(.0,.0,W,H,tint(BLACK,w.shut))
        return
    if app.hide_hud:return
    wash(shade_up,.0,.0,W,H*.29,tint(BLACK,.61))
    wash(shade_down,.0,H*.687,W,H*.313,tint(BLACK,.72))
    var p=Vector2(W*.034,H*.064)
    var x=p.x
    var y=p.y
    diamond(p+Vector2(11.,-6.),11.,LANTERN,false,2.6)
    write("0%d    /    %s"%[w.stretch+1,PASS.AREAS[w.stretch]],x+42.,y+1.,21,SALT,cn_bold,0,true)
    write(w.objective,x,y+53.,34,MILK,cn_bold,0,true)
    write("浮标  %02d  /  06    ·    累计通过  %02d"%[w.current_ring,w.rings],x,y+97.,21,SALT,cn,0,true)
    write(clock(w.seconds),W-x,y+11.,52,LINEN,Display,2,true)
    write("距港口    %04d m"%roundi(maxf(.0,w.finish_d-w.distance)),W-x,y+52.,22,LINEN,cn_bold,2,true)
    var bx=center.x-261.
    var by=y+4.
    var progress=clampf(w.distance/w.finish_d,.0,1.)
    stroke(bx,by,bx+522.,by,tint(SALT,.52),3.4)
    stroke(bx,by,bx+522.*progress,by,LANTERN,4.1)
    for j in 8:
        var c=PASS.CHANNELS[w.stretch][j]
        var pos=Vector2(bx+522.*c[1]/w.finish_d,by)
        diamond(pos,9.6 if j in [0,7] else 6.41,LINEN if c[1]>w.distance else LANTERN,true)
    disk(bx+522.*progress,by,8.,BLACK)
    disk(bx+522.*progress,by,6.71,LINEN)
    var point0=w.goal_point()
    var next=w.site.routes[w.stretch].to_global(Vector3(point0[0],33.,-point0[1]))
    var c=w.pilot.camera
    if not w.reached and not c.is_position_behind(next):
        var s=c.unproject_position(next)
        s.y=clampf(s.y-17.,y+93.,H*.53)
        s.x=clampf(s.x,191.,W-191.)
        var dist=roundi(maxf(.0,point0[1]-w.distance))
        rect(s.x-52.,s.y-31.,104.,42.,tint(BLACK,.73))
        write(str(dist)+" m",s.x,s.y,23,LANTERN,Fixed,1)
        chevron(s+Vector2(.0,18.),Vector2(.0,8.),SALT,3.)
    var u=Vector2(x+115.,H-165.)
    disk(u.x,u.y,115.,tint(NAVY_BLUE,.62))
    for i in 47:
        var dir=Vector2.from_angle(2.26+i*.108)
        var on=w.travel_speed>.944*i
        stroke(u.x+dir.x*88.,u.y+dir.y*88.,u.x+dir.x*(102. if i%5 else 108.),u.y+dir.y*(102. if i%5 else 108.),tint(AQUA if w.turbo>.1 else LANTERN,.96 if on else .21),5. if i%5 else 6.)
    write("%02d"%roundi(w.travel_speed*1.944),u.x,u.y+13.,84,LINEN,Display,1)
    spaced("KN",u.x-13.,u.y+49.,18,3.37,SALT,Fixed)
    var helm_line=u.x+177.
    write("加速储备",helm_line,u.y+17.,20,SALT,cn_bold,0,true)
    for i in 3:
        rect(helm_line+i*57.,u.y+37.,51.,8.,tint(HAZE,.394))
        rect(helm_line+i*57.,u.y+37.,51.*clampf(w.battery/.287-i,.0,1.),8.,AQUA if w.turbo>.0 else SALT)
    var hud_label="A / D   掌舵     W / S   航速"
    var note="Shift    加速      空格    视角      M    海图"
    if app.pad_mode:
        hud_label="左摇杆   航速 / 转向"
        note="LB    加速      A    视角      ←    海图"
    else:
        var b=app.bindings
        hud_label=b.label(KEY_A)+" / "+b.label(KEY_D)+"   掌舵      "+b.label(KEY_W)+" / "+b.label(KEY_S)+"   航速"
        note=b.label(KEY_SHIFT)+"    加速      "+b.label(KEY_SPACE)+"    视角      "+b.label(KEY_M)+"    海图"
    write(hud_label,W-x,H-123.,25,SALT,cn_bold,2,true)
    write(note,W-x,H-79.,20,MILK,cn,2,true)
    var label0=w.toast0
    if not w.started:label0="推左摇杆出航" if app.pad_mode else "按 "+app.bindings.label(KEY_W)+" 出航"
    if w.reached:label0="白鹭正在接管船舵    /    靠岸"
    if not w.started or w.reached or w.toast_span>.0:
        var tint0=LINEN if w.reached or not w.started else (LANTERN if w.clean_bell else Color("ff7244"))
        var ty=H*.679
        rect(center.x-247.,ty-42.,494.,63.,tint(BLACK,.744))
        rect(center.x-247.,ty-42.,4.,63.,tint0)
        write(label0,center.x,ty,25,tint0,cn_bold,1)
    if w.scrape>.0:wash(vignette,0.,0.,W,H,tint(REDLEAD,w.scrape*.73*app.config.flash))
    if w.flash>.0:wash(vignette,0.,0.,W,H,tint(LANTERN,w.flash*.62*app.config.flash))
    subtitles_shore(w,H-124.)
    if w.shut>.0:rect(.0,.0,W,H,tint(BLACK,w.shut))


func mission_tracker(w):
    if not app.atlas.on_channel():
        super(w)
        return
    var x=62.
    var y=66.
    diamond(Vector2(x+11.,y-7.),11.,LANTERN,false,2.37)
    write("逐浪    /    "+w.station_name,x+39.,y,21,SALT,cn_bold,0,true)
    if w.task.kind=="fight":
        write("第 %d / %d 批    ·    剩余 %02d"%[w.wave_index,w.task.waves.size(),w.foes.size()+w.events.size()],x+243.,y,19,LANTERN,cn_bold,0,true)
    write(w.objective,x,y+46.,33,LINEN,cn_bold,0,true)
    write(w.subgoal,x,y+84.,21,MILK,cn,0,true)


func harbour_chart(w):
    rect(.0,.0,W,H,tint(NAVY_BLUE,.951))
    var p=tabtitle("海峡航道","PILOTAGE")
    var box0=Rect2(p.x,p.y+178.,W-p.x*2.,456.)
    var x=box0.position.x
    var y=box0.position.y
    var right=box0.end.x
    for j in 23:stroke(lerpf(x,right,j/22.),y,lerpf(x,right,j/22.),box0.end.y,tint(HAZE,.117))
    for j in 7:stroke(x,y+76.*j,right,y+76.*j,tint(HAZE,.117))
    var l=w.stretch
    var mid=y+228.
    var points=PackedVector2Array()
    for j in 141:
        var d=j/140.*w.finish_d
        points.append(Vector2(lerpf(x+62.,right-62.,j/140.),mid+w.site.center_at(l,d)*1.38))
    draw_polyline(points,tint(AQUA,.126),71.,true)
    draw_polyline(points,AQUA,2.61,true)
    var totalx=box0.size.x-124.
    for obstacle in w.site.hazards:
        var a=Vector2(x+62.+totalx*obstacle[3]/w.finish_d,mid+1.38*obstacle[2])
        diamond(a,11.,REDLEAD,false,1.63)
        disk(a.x,a.y,3.,REDLEAD)
    for j in 8:
        var c=PASS.CHANNELS[l][j]
        var a=Vector2(x+62.+totalx*c[1]/w.finish_d,mid+1.38*c[0])
        diamond(a,15.,OCEAN,true)
        diamond(a,13.,LANTERN if j<=w.current_ring else LINEN,false,3.)
        if j>0 and j<7:write("%02d"%j,a.x,a.y-31.,18,SALT,Fixed,1)
        else:write(PASS.PORTS[l] if j==7 else "起航",a.x,a.y-38.,24,SALT,cn_bold,1)
    var t=Vector2(x+62.+totalx*w.distance/w.finish_d,mid+w.lateral*1.38) if w.sailing else Vector2(right-62.,mid)
    disk(t.x,t.y,6.,LINEN)
    disk(t.x,t.y,18.+sin(time*4.)*3.,AQUA,2.33)
    chevron(t+Vector2(24.,.0).rotated(w.angle0),Vector2(12.,.0).rotated(w.angle0),AQUA,3.)
    write("红色表示礁区    ·    沿青色航线驶过金色灯门，越靠中央得分越高。",x,y+512.,24,LINEN,cn)
    write("浮标   %02d / 18       穿心   %02d       最长连过   %02d       触礁或偏航   %02d"%[w.rings,w.caught_glints,w.streak_max,w.contacts],x,y+578.,22,SALT,cn)
    bookend(true,"全程 4.51 公里    /    "+PASS.AREAS[l]+"    ·    "+w.station_name)


func pause_screen():
    if not app.atlas.on_channel():
        super()
        return
    var w=app.world
    matte(.71)
    var p=tabtitle("逐浪救援","PAUSED")
    write(w.objective,p.x,p.y+181.,28,LINEN,cn_bold)
    var mode0=["far.bridge_view","切换驾驶视角","VIEW"] if w.sailing else ["photo","摄影模式","PHOTO"]
    var rows=[["resume","继续救援","RESUME"],["far.pilotage","海峡航道","CHART"],mode0,["restart","重试检查点","RETRY"],["settings","设置","OPTIONS"],["home","返回主菜单","MAIN MENU"]]
    for j in rows.size():
        var a=rows[j]
        large_row(p.x,p.y+246.+j*86.,621.,78.,a[0],a[1],a[2])
    bookend(false,"已保存至「%s」    /    救援进度与远岸战役分开保存"%w.station_name)


func result(victory):
    if not app.atlas.on_channel():
        super(victory)
        return
    matte(.741)
    var p=tabtitle("信号离线","LIFELINE")
    write("白鹭号仍在「%s」等待。"%app.world.station_name,p.x,p.y+234.,29,LINEN,cn_bold)
    large_row(p.x,p.y+491.,554.,76.,"retry","重试检查点","RETRY")
    large_row(p.x,p.y+582.,554.,76.,"home","返回主菜单","MAIN MENU")
    bookend(false,"已通过的浮标会在每次靠港时记录。")


func summary_card(log0):
    front(MAYDAY,.84)
    var r=log0.last
    var p=tabtitle("渡轮已靠岸","SAFE HARBOUR")
    var x=p.x
    var y=p.y+238.
    write("三座塔灯重新亮起，渡轮上的二十三个孩子平安到港。",x,y-33.,24,SALT,cn)
    write("%06d"%r.points,x-3.,y+119.,119,LINEN,Display)
    if r.best:write("个人最佳",x+329.,y+113.,24,LANTERN,cn_bold)
    var lines=[["救援用时",clock(r.time)],["掌舵时间",clock(r.drive)],["通过浮标","%02d / 18"%r.hits],["穿心","%02d"%r.clean],["最长连过","%02d"%r.streak],["击毁机体","%02d"%r.kills]]
    for k in lines.size():
        var x0=x+338.*(k%2)
        var y0=y+221.+k/2*78.
        write(lines[k][0],x0,y0,23,MILK,cn)
        write(lines[k][1],x0+278.,y0,34,LINEN,Tall,2)
        stroke(x0,y0+21.,x0+278.,y0+21.,tint(SALT,.31))
    large_row(x,y+479.,578.,73.,"home","返回主菜单","HOME")
    large_row(x,y+559.,578.,73.,"far.convoy_again","再次出航","AGAIN")
    bookend(false,"航行纪录已保存在本机")
