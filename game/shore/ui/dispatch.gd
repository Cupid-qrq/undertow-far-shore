extends "res://shore/ui/deck.gd"
const Route=preload("res://shore/story/charters.gd")
const ACCENT=[Color("6efedd"),Color("ffc167"),Color("ff7948")]
const TONES=[Color("ffa354"),Color("77f9e1"),Color("ff7bd6"),Color("ff552b")]
const OFFICE=["contract","charter_detail","draft","reroute","landfall","voyage_log"]
var seal_marks={}
var air_cue=.0
var log_page=0


func _draw():
    if not app:return
    if app.state not in OFFICE:
        super()
        return
    sync()
    if prior_mode!=app.state:
        if app.state=="voyage_log":plotter.invalidate()
        if studio:hide_studio()
        prior_mode=app.state
    var u=app.atlas.office
    match app.state:
        "contract":contract(u)
        "charter_detail":details(u)
        "reroute":reset_ticket(u)
        "draft":salvage(u)
        "landfall":landfall(u)
        "voyage_log":patrol_chart(app.world)
    if app.note_time>0.:
        write(app.screenshot_note,center.x,51.,23,MILK,cn,1,true)
    if app.config.fps:write("%d FPS"%Engine.get_frames_per_second(),W-28.,27.,17,TEAL,Fixed,2,true)


func handle(e):
    if app.state=="voyage_log" and plotter.input_event(e):return
    if app.state=="draft" and e is InputEventKey and e.pressed:
        if e.keycode in [KEY_LEFT,KEY_A,KEY_D,KEY_RIGHT]:
            selection=posmod(selection+(-1 if e.keycode in [KEY_LEFT,KEY_A] else 1),buttons.size())
            app.sound.one("hover",-2.)
            return
        if e.keycode>=KEY_1 and e.keycode<=KEY_3 and not e.echo:
            app.command("far.chip."+str(e.keycode-KEY_1))
            return
    super(e)


func flag_number(value,x,y,hue):
    # Compact printed route number with a punch and a thin microprint rule.
    border(x,y,247.,56.,tint(hue,.64),1.21)
    disk(x+18.,y+28.,5.,hue)
    write("NO. %05d"%value,x+41.,y+36.,22,hue,Fixed)
    for j in range(12):
        var thick=2.28 if ((value+j*17)%7)<3 else .86
        rect(x+174.+j*4.84,y+11.,thick,34.,hue)


func charter_id(u,d,p):
    var note="今日航线" if d.seed==u.ticket else "自选航线"
    write(note,W-p.x-282.,p.y+45.,21,LINEN,cn_bold,2,true)
    flag_number(d.seed,W-p.x-249.,p.y+7.,FIREFLY)


func contract(u):
    if selection>=0 and selection<3:u.cursor=selection
    var d=u.itinerary()
    var map=d.places[d.stop]
    front(atlas_picture(map+6),.947)
    wash(shade_left,0.,.0,W*.81,H,tint(BLACK,.752))
    wash(shade_down,.0,H*.43,W,H*.57,tint(BLACK,.79))
    var p=tabtitle("巡航委托","PATROL    /    ROUTE SELECT")
    var x=p.x
    var y=p.y
    charter_id(u,d,p)
    write("四站连航    ·    每站选一项强化，追击失控的日晷。",x,y+184.,24,MILK,cn_bold,0,true)
    var width=minf(661.,W*.347)
    for j in 3:
        var q=u.available[j]
        var t=y+253.+161.*j
        var on=button_area("far.details.%d"%j,x,t,width,142.)
        var c=GLASS if on else LINEN
        var h=REDLEAD if on else ACCENT[j]
        rect(x,t,width,142.,LINEN if on else tint(GLASS,.847))
        if on:rect(x,t,7.,142.,REDLEAD)
        for n in j+1:slant(x+37.+n*14.,t+47.,7.,42.,h)
        write(Route.LEAGUES[j],x+122.,t+65.,32,c,cn_bold)
        spaced(Route.BRACKETS[j],x+122.,t+101.,17,2.19,h if not on else c,Tall)
        var label0="领取委托" if q.is_empty() else "继续   %d / 4"%(q.stop+1)
        write(label0,x+width-68.,t+79.,21,c,cn_bold,2)
        chevron(Vector2(x+width-39.,t+70.),Vector2(8.,0.),h,2.84)
    write("完成   %02d  次        /        最高   %06d"%[u.completions[d.level],u.best[d.level]],x,y+802.,24,PARCHMENT,cn_bold,0,true)
    var left=W*.487
    var right=W-p.x
    var area=(right-left-33.)/4.
    var k0=y+584.
    write(Route.REGION[map],left,k0-112.,27,FIREFLY,Tall,0,true)
    write(Route.SITES[map],left,k0-32.,63,LINEN,cn_bold,0,true)
    write(Route.DIVISION[d.level],left,k0+32.,24,LINEN,cn,0,true)
    for j in 4:
        var x0=left+(area+11.)*j
        var i=d.places[j]
        var v=k0+83.
        var current=j==d.stop
        var passed=j<d.stop or d.choice and j==d.stop
        picture(atlas_picture(6+i),x0,v,area,126.,Vector2(.5,.494),tint(MILK,.94 if current else .761))
        rect(x0,v,area,126.,tint(BLACK,.22 if current else .47))
        if current:rect(x0,v+123.,area,4.,FIREFLY)
        write("0%d"%(j+1),x0+16.,v+36.,25,FIREFLY if current else MILK,Display,0,true)
        write(Route.SITES[i],x0+14.,v+103.,23,LINEN if current else MILK,cn_bold,0,true)
        if passed:diamond(Vector2(x0+area-29.,v+31.),9.,SEAFOAM,true)
    bookend(true,"各难度分别保存巡航进度。首次完成任意航线，解锁「曳日」涂装。")


func details(u):
    var d=u.itinerary()
    var position=d.stop
    var map=d.places[position]
    var ongoing=u.active()
    front(atlas_picture(map+6),.927)
    rect(.0,.0,W,H,tint(GLASS,.447))
    wash(shade_down,.0,H*.39,W,H*.61,tint(BLACK,.931))
    wash(shade_left,0.,0.,W*.82,H,tint(BLACK,.67))
    var p=tabtitle(Route.LEAGUES[d.level],"MANIFEST    /    "+Route.BRACKETS[d.level])
    var x=p.x
    var y=p.y
    charter_id(u,d,p)
    write("四座港口    /    途中退出会保留当站的出发进度。",x,y+182.,25,LINEN,cn_bold,0,true)
    var width=(W-2.*x-45.)/4.
    for j in 4:
        var left=x+(width+15.)*j
        var top=y+239.
        var index=d.places[j]
        var active=j==position
        var complete=j<position or (d.choice and active)
        var c=FIREFLY if active else HAZE
        picture(atlas_picture(index+6),left,top,width,271.)
        wash(shade_down,left,top,width,271.,BLACK)
        if complete:rect(left,top,width,271.,tint(GLASS,.43))
        rect(left,top,width,4. if active else 2.,c)
        rect(left,top+271.,width,83.,tint(GLASS,.89))
        write("0%d"%(j+1),left+21.,top+52.,34,c,Display,0,true)
        if complete:write("已完成",left+width-19.,top+47.,19,SEAFOAM,cn_bold,2,true)
        write(Route.SITES[index],left+22.,top+208.,34,LINEN,cn_bold,0,true)
        write(Route.TYPE[d.roles[j]],left+23.,top+247.,21,c,cn_bold,0,true)
        write("海况",left+25.,top+322.,20,MUTE,cn)
        write(Route.THREATS[d.effects[j]],left+width-24.,top+324.,23,TONES[index],cn_bold,2)
    var mission=Route.BRIEF[d.roles[position]]
    write(mission,x,y+665.,24,PARCHMENT,cn_bold)
    var note="额外结算分取决于用时、受到的损伤和最长连锁。"
    if ongoing:note="当前分数    %06d       /       强化    %02d       /       用时    %s"%[d.total,d.chips.size(),clock(d.seconds)]
    write(note,x,y+712.,21,MILK,cn)
    var opts=[["far.season.%d"%d.level,("选择强化" if d.choice else "继续委托") if ongoing else "出发"]]
    if not ongoing:
        opts.append(["far.mix","换条航线"])
        if d.seed!=u.ticket:opts.append(["far.date","今日航线"])
    else:opts.append(["far.reroute","重选航线"])
    for j in opts.size():
        var left=x+j*313.
        var top=y+771.
        var on=button_area(opts[j][0],left,top,295.,83.)
        rect(left,top,295.,83.,LINEN if on else tint(CIPHER,.16))
        write(opts[j][1],left+141.,top+53.,27,GLASS if on else LINEN,cn_bold,1)
        if on:chevron(Vector2(left+256.,top+41.),Vector2(8.,0.),REDLEAD,2.66)
    bookend(true,"航线编号相同且难度相同时，地点、任务、干扰与强化候选相同。")


func reset_ticket(u):
    matte(.91)
    var p=tabtitle("放弃本次巡航？","RESET ROUTE")
    var d=u.itinerary()
    write("%s   /   第 %d 站   ·   当前得分 %06d"%[Route.LEAGUES[d.level],d.stop+1,d.total],p.x,p.y+231.,27,FIREFLY,cn_bold)
    write("将清空这条航线的进度和强化。主线、最高分及其他难度不受影响。",p.x,p.y+299.,25,LINEN,cn)
    large_row(p.x,p.y+446.,638.,86.,"far.details.%d"%d.level,"保留进度","KEEP")
    large_row(p.x,p.y+546.,638.,86.,"far.reset_route","确认放弃","REPLACE")
    bookend(false)


func chip_symbol(id,x,y,size,paint,focus=false):
    var axis=Vector2(x,y)
    var r=size
    var shape=id%4
    var corners=4+int(id/4)
    var phase=time*(.23 if focus else .0)
    disk(x,y,r,tint(paint,.131))
    disk(x,y,r*.864,tint(paint,.531),1.837)
    for k in corners:
        var a=TAU*k/corners+phase
        var b=TAU*(k+1)/corners+phase
        var c=axis+Vector2.from_angle(a)*r*.656
        if shape==0:diamond(c,r*.126,paint,k%2==0,1.86)
        elif shape==1:arc(x,y,r*.66,a+.211,b-.211,paint,4.4)
        elif shape==2:draw_line(c,axis+Vector2.from_angle(b)*r*.422,paint,2.41,true)
        else:draw_line(c,axis+Vector2.from_angle(a+.09)*r*.373,paint,2.41,true)
    diamond(axis,r*.274,paint,true)


func salvage(u):
    var d=u.itinerary()
    if not d.choice:return
    var map=d.places[d.stop]
    front(atlas_picture(map+6),.931)
    wash(shade_down,.0,H*.17,W,H*.83,tint(BLACK,.86))
    rect(.0,.0,W,H,tint(GLASS,.34))
    var p=tabtitle("补给靠港","PATROL    /    SUPPLIES")
    var x=p.x
    var y=p.y
    write("0%d    /    %s    ·    %s"%[d.stop+1,Route.SITES[map],Route.TYPE[d.roles[d.stop]]],x,y+188.,25,PARCHMENT,cn_bold)
    write("+ %06d"%d.recent_gain,x,y+294.,84,LINEN,Display,0,true)
    write("用时  %s      击毁  %02d      额外结算  +%04d"%[clock(d.recent_time),d.recent_kills,d.bonuses],x,y+356.,23,MILK,cn,0,true)
    write("下一站   /   "+Route.SITES[d.places[d.stop+1]],W-x,y+292.,34,FIREFLY,cn_bold,2,true)
    write("航线累计   %06d"%d.total,W-x,y+353.,23,MILK,cn,2,true)
    write("选择一项强化，保留到本次巡航结束。",x,y+458.,29,MILK,cn_bold)
    var span=(W-x*2.-38.)/3.
    for i in 3:
        var left=x+(span+19.)*i
        var top=y+503.
        var index=d.options[i]
        var on=button_area("far.chip.%d"%i,left,top,span,276.)
        var hue=REDLEAD if on else FIREFLY
        var ink=GLASS if on else LINEN
        rect(left,top,span,276.,LINEN if on else tint(GLASS,.914))
        rect(left,top,span,4.,hue)
        write("%02d"%(i+1),left+27.,top+45.,21,hue,Fixed)
        write(Route.MOTIFS[index],left+94.,top+45.,20,hue,cn_bold)
        write(Route.CHIPS[index],left+26.,top+122.,42,ink,cn_bold)
        spaced(Route.EN[index],left+31.,top+151.,18,1.56,ink,Tall)
        chip_symbol(index,left+span-87.,top+98.,54.,hue,on)
        var note=Route.TEXT[index]
        var count0=mini(note.length(),floori((span-57.)/21.))
        write(note.substr(0,count0),left+29.,top+209.,21,ink,cn)
        if note.length()>count0:write(note.substr(count0),left+29.,top+246.,21,ink,cn)
    var on=button_area("home",x-7.,y+807.,327.,58.)
    write("保存并返回主菜单",x,y+846.,23,FIREFLY if on else MILK,cn)
    bookend(false,"关卡已结算，强化选项已保存。")


func landfall(u):
    var d=u.last
    if d.is_empty():return
    front(atlas_picture(10),.932)
    wash(shade_left,.0,.0,W*.89,H,tint(BLACK,.741))
    var p=tabtitle("巡航完成","LANDFALL   /   "+Route.BRACKETS[d.level])
    var x=p.x
    var y=p.y
    flag_number(d.seed,W-x-248.,p.y+7.,FIREFLY)
    write("%s  ·  四站全部完成"%Route.LEAGUES[d.level],x,y+204.,28,FIREFLY,cn_bold)
    write("%06d"%d.final_score,x,y+386.,156,LINEN,Display,0,true)
    var sx=x+575.
    disk(sx,y+328.,86.,tint(GLASS,.72))
    disk(sx,y+328.,80.,FIREFLY,2.43)
    arc(sx,y+328.,72.,time*.76,time*.76+2.3,FIREFLY,2.3)
    write(d.rank,sx,y+368.,113,FIREFLY,Display,1)
    write("用时    %s       击毁    %03d       重试    %02d  /  −%d"%[clock(d.seconds),d.kills,d.restarts,d.restarts*750],x,y+475.,23,MILK,cn)
    write("本航线刷新最高分" if d.final_score>d.previous_best else "该难度最高分   %06d"%u.best[d.level],x,y+542.,27,SEAFOAM,cn_bold)
    if u.unlock_badge:write("获得装备涂装    /    曳日",x,y+592.,23,FIREFLY,cn_bold)
    large_row(x,y+659.,557.,81.,"far.another","新委托","NEW ROUTE")
    large_row(x,y+749.,557.,81.,"home","回到主菜单","HOME")
    bookend(false,"白鹭号归港。你的巡航纪录已经保存在本机。")


func mission_tracker(w):
    if w.session_type!="patrol":
        super(w)
        return
    var x=57.
    var y=63.
    var n=w.current_zone
    wash(shade_up,0.,0.,602.,219.,tint(GLASS,.22))
    diamond(Vector2(x+12.,y-7.),12.,SIGNAL,false,2.45)
    diamond(Vector2(x+12.,y-7.),5.,LINEN,true)
    write("巡航    0%d / 04    ·    %s"%( [w.rank_id+1,Route.SITES[n]] ),x+42.,y,21,LINEN,cn_bold,0,true)
    write(w.objective,x,y+48.,31,MILK,cn_bold,0,true)
    write(w.subgoal,x,y+85.,20,MILK,cn,0,true)
    if w.assignment==0 and w.capture_id>=0:
        rect(x,y+105.,281.,5.,tint(GLASS,.7))
        rect(x,y+105.,281.*w.claiming[w.capture_id],5.,FIREFLY)
    if w.warn_pulse>.0:write("热浪接近    /    跳跃",center.x,244.,26,FIREFLY,cn_bold,1,true)


func hud(w):
    super(w)
    if not w.expedition or w.session_type!="patrol" or app.hide_hud or w.chapter_ended:return
    if w.seconds<4.:
        var a=smoothstep(.0,.41,w.seconds)*(1.-smoothstep(2.96,4.,w.seconds))
        var top=H*.253
        write("0%d    /    %s"%( [w.rank_id+1,Route.TYPE[w.assignment]] ),center.x,top,33,tint(LINEN,a),cn_bold,1,true)
        write(Route.WARNINGS[w.anomaly],center.x,top+43.,23,tint(FIREFLY,a),cn,1,true)
    if w.assignment==2 and not w.finishing:
        var camera=w.pilot.camera
        for item in w.tokens:
            var pos=item[0].position
            if camera.is_position_behind(pos):continue
            var at=camera.unproject_position(pos)-Vector2(0.,27.)
            if Rect2(56.,148.,W-112.,H-319.).has_point(at):diamond(at,6.,SEAFOAM,true)


func loading():
    if app.next_action!="far" or not app.atlas.sailing_patrol:
        super()
        return
    var u=app.atlas.office
    var d=u.itinerary()
    var map=d.places[d.stop]
    front(atlas_picture(6+map),.96)
    wash(shade_left,.0,.0,W*.79,H,tint(GLASS,.66))
    var x=W*.067
    var y=H*.47
    spaced("0%d   /   %s"%[d.stop+1,Route.REGION[map]],x,y-146.,21,2.5,FIREFLY,Fixed)
    write(Route.SITES[map],x-3.,y-23.,89,LINEN,cn_bold)
    var type=d.roles[d.stop]
    write(Route.TYPE[type],x,y+69.,33,PARCHMENT,cn_bold)
    write(Route.BRIEF[type],x,y+132.,23,LINEN,cn,0,true)
    write(Route.WARNINGS[d.effects[d.stop]],x,y+195.,23,FIREFLY,cn_bold,0,true)
    stroke(x,H-117.,W-x,H-117.,tint(MILK,.331))
    stroke(x,H-117.,x+(W-x*2.)*app.load_progress,H-117.,REDLEAD,4.)
    write(app.load_text,x,H-143.,22,LINEN,cn_bold)
    write("%03d %%"%roundi(app.load_progress*100.),W-x,H-143.,24,MILK,Fixed,2)


func patrol_chart(w):
    matte(.853)
    var p=tabtitle("巡航日志","ROUTE LOG")
    var x=p.x
    var y=p.y
    write("0%d   /   %s    ·    %s"%[w.rank_id+1,Route.SITES[w.current_zone],Route.LEAGUES[w.difficulty]],x,y+179.,26,FIREFLY,cn_bold)
    write(w.objective,x,y+263.,33,MILK,cn_bold)
    write(w.subgoal,x,y+318.,23,LINEN,cn)
    write("海况    /    "+Route.THREATS[w.anomaly],x,y+403.,23,SEAFOAM,cn_bold)
    write(Route.WARNINGS[w.anomaly],x,y+452.,22,LINEN,cn)
    write("本次强化    /    %d"%w.upgrades.size(),x,y+539.,23,SEAFOAM,cn_bold)
    for j in w.upgrades.size():
        var k=w.upgrades[j]
        var top=y+607.+71.*j
        chip_symbol(k,x+18.,top-6.,19.,FIREFLY)
        write(Route.CHIPS[k],x+71.,top,21,LINEN,cn_bold)
        write(Route.TEXT[k],x+181.,top,19,HAZE,cn)
    if w.upgrades.is_empty():write("在第一站靠港后选择强化。",x,y+607.,23,HAZE,cn)
    plotter.compass(self,w,Rect2(W*.498,y+117.,W*.435,685.))
    bookend(true,"按左右调整海图比例，拖动平移。")


func pause_screen():
    if not app.atlas.on_patrol():
        super()
        return
    var w=app.world
    matte(.674)
    var p=tabtitle("巡航暂停","PATROL   /   PAUSED")
    var x=p.x
    var y=p.y
    write("0%d   /   %s   ·   %s"%[w.rank_id+1,Route.SITES[w.current_zone],w.objective],x,y+194.,26,FIREFLY,cn_bold)
    var rows=[["resume","继续巡航","RESUME"],["far.detail_log","巡航日志","LOG"],["photo","摄影模式","PHOTO"],
        ["restart","重试本站","RESTART"],["settings","设置","OPTIONS"],["far.manual","操作指南","CONTROLS"],["study.open","机体图鉴","SURVEY"],["home","回到主菜单","HOME"]]
    for i in rows.size():
        var a=rows[i]
        large_row(x,y+249.+74.*i,583.,70.,a[0],a[1],a[2])
    bookend(false,"退出会保留本站的出发进度和强化。每次重试扣除 750 分。")


func result(victory):
    if not app.atlas.on_patrol():
        super(victory)
        return
    var w=app.world
    var u=app.atlas.office
    matte(.742)
    var p=tabtitle("巡航中断","PATROL    /    SIGNAL LOST")
    write("0%d    /    %s    ·    %s"%[w.rank_id+1,Route.SITES[w.current_zone],Route.TYPE[w.assignment]],p.x,p.y+199.,26,FIREFLY,cn_bold)
    write("已完成的港口及强化都已保存。",p.x,p.y+316.,29,LINEN,cn_bold)
    write("累计重试    %d    /    结算扣除   %d  分"%[u.itinerary().restarts,u.itinerary().restarts*750],p.x,p.y+394.,24,MILK,cn)
    large_row(p.x,p.y+567.,583.,84.,"retry","重试本站","RETRY")
    large_row(p.x,p.y+663.,583.,84.,"home","返回主菜单","HOME")
    bookend(false,"可以稍后从巡航委托继续。")
