extends "res://shore/ui/visor.gd"

const Fonts=preload("res://shore/world/letterpress.gd")
const LOGO=preload("res://shore/pictures/current.png")
const MORROW=preload("res://shore/pictures/morrow.png")
const HAZE=Color("adbdba")
const REDLEAD=Color("ff592e")
const PARCHMENT=Color("ffefcc")
const CIPHER=Color("86bfb9")
const OCEAN=Color("081b22")
const WAVE=preload("res://shore/ui/envelopes.gd")
const MEM_ART=[preload("res://shore/pictures/keepsakes.png"),preload("res://shore/pictures/reliquary.png")]
var studio
var preview={}
var art_size=Vector2.ZERO
var marker_tex={}
var legacy=false
var relaxed=false
var selected_panel=-1
var hover_age=.0
var sheet_id=0
var stamps={}
var album={}
var prior_mode=""
var small_font
var lens
var orbit=0.
var slide_index=0
var heading_frame=1.
var origin_point=Vector2.ZERO
var hovered=-1
var rig_lookup={}
var plotter=preload("res://shore/ui/nautical.gd").new()

func _ready():
    super()
    small_font=font_weight(433)


func _draw():
    if app==null:return
    var u=app.atlas
    if app.state!=prior_mode:
        if prior_mode=="wardrobe":hide_studio()
        if app.state=="tactics":plotter.invalidate()
        prior_mode=app.state
    if app.state not in u.FLAGS:
        super()
        return
    sync()
    match app.state:
        "dispatch":dispatch()
        "replace_shore":replace_far()
        "arrival":arrival()
        "chart":chart()
        "port":port()
        "wardrobe":wardrobe()
        "gallery":gallery()
        "airwaves":broadcast()
        "homebound":homebound()
        "radio":record()
        "manual":manual()
        "wheels":wheels()
        "tactics":tactics()
        "outro":outro()
        "letters":letters_menu()
        "epilogue":epilogue()
    if app.note_time>0.:
        write(app.screenshot_note,center.x,56.,23,MILK,cn,1,true)
    if app.config.fps:write("%d FPS"%Engine.get_frames_per_second(),W-28.,27.,17,TEAL,Fixed,2,true)


func picture(tex,x,y,w,h,align=Vector2(.5,.5),ink=Color.WHITE):
    var size=tex.get_size()
    var scale0=minf(size.x/w,size.y/h)
    var area=Vector2(w,h)*scale0
    draw_texture_rect_region(tex,Rect2(x,y,w,h),Rect2((size-area)*align,area),ink)


func atlas_picture(id):
    if not preview.has(id):
        var path="res://shore/pictures/coast_%d.jpg"%id
        preview[id]=load(path) if ResourceLoader.exists(path) else MORROW
    return preview[id]


func front(tex=null,dark=.3):
    rect(.0,.0,W,H,BLACK)
    var current=tex if tex else MORROW
    var sway0=.5+.5*sin(time*.31)
    var mov=56.*(1.-smoothstep(.0,3.3,app.page_time)) if app.state=="menu" else 0.
    var width=minf(H*2.3,W)
    var dx=W-width
    var overflow=17.+sway0*11.+mov
    if W>H*2.3:
        wash(shade_right,0,0,W,H,tint(OCEAN,.84))
    picture(current,dx-overflow,-overflow,width+overflow*2.,H+overflow*2.,Vector2(.69,.421))
    if dx>0.:
        rect(0.,0.,dx,W,BLACK)
        wash(shade_left,dx,0.,206.,H,BLACK)
    wash(shade_left,0.,0.,W*.585,H,tint(GLASS,dark))
    wash(shade_down,0.,H*.594,W,H*.406,tint(BLACK,.63))
    wash(vignette,.0,.0,W,H,tint(BLACK,.291))
    if tex:return
    # Front plane sea rain and ember motes, independently advected past the portrait.
    var gust=.73+.26*cos(time*.369)
    for i in 142:
        var a=i*489.121
        var speed=343.+fposmod(i*46.17,417.)
        var phase=time*speed+a*37.
        var x=fposmod(a*.813-time*speed*.336,W)
        var y=fposmod(phase,H+74.)-42.
        var alpha=(.5+.5*sin(i*1.326+time*.73))*.132
        var length=7.+speed*.041
        stroke(x,y,x-length*(.302+.062*gust),y+length,tint(MILK,alpha),.54+float(i%4)*.163)
    for i in 47:
        var phase=float(i)*77.36
        var speed=12.+i%11
        var x=fposmod(phase*3.-speed*time,W)
        var y=fposmod(i*149.-time*(.41+.61*sin(phase))*33.+cos(time+phase)*7.,H)
        var color=FIREFLY if i%3 else TEAL
        var alpha=(.31+.31*sin(time*1.2+phase))
        disk(x,y,1.+.77*absf(sin(phase)),tint(color,alpha))


func poster(shade_alpha=.17):
    if app.next_action in ["campaign","track","arena"] and app.state in ["level","replace","loading","success"]:
        super(shade_alpha)
        return
    front(null,shade_alpha+.1)


func bookend(back=true,note=""):
    var x=W*.067
    var y=H-67.
    stroke(x,y-32.,W-x,y-32.,tint(HAZE,.36))
    if back:
        var focus=button_area("back",x-16.,y-21.,151.,57.)
        keycap("B" if app.pad_mode else "ESC",x,y-12.,52.,32.,PARCHMENT,focus)
        write("返回",x+71.,y+11.,22,FIREFLY if focus else MILK,cn_bold)
    if note!="":write(note,x+(179. if back else .0),y+9.,20,tint(MILK,.8),small_font)
    spaced("UNDERTOW   /   FAR SHORE",W-x-265.,y+9.,17,1.6,tint(HAZE,.86),Tall)


func tabtitle(head,en):
    var x=W*.067
    var y=H*.5-453.
    var t=1.-smoothstep(.0,.37,app.page_time)
    rect(x,y+2.,31.,4.,REDLEAD)
    spaced("F A R   S H O R E    /    "+en,x+51.,y+11.,17,1.25,HAZE,Fixed)
    var display0=Fonts.HEAVY
    if en in ["ARCHIVE","SIGNAL","LETTERS","GALLERY","LOGBOOK","RADIO","HELM","VISTA"]:display0=Fonts.OLD
    if en in ["LIFELINE","NEW VOYAGE","SAFE HARBOUR","ARRIVAL","RETURN","FAR SHORE","DEEP DIVE"]:display0=Fonts.BRUSH
    write(head,x-4.,y+103.+t*13.,72,LINEN,display0)
    return Vector2(x,y)


func large_row(x,y,width,height,id,title,en,note="",accent=SIGNAL):
    var now=button_area(id,x,y,width,height)
    var shift=10. if now else 0.
    if now:
        wash(shade_left,x,y,width,height,tint(OCEAN,.91))
        rect(x,y+4.,4.,height-8.,accent)
    stroke(x,y+height,x+width-31.,y+height,tint(MILK,.214))
    var baseline=y+height*.5+10.
    write(title,x+27.+shift,baseline,29,LINEN if now else MILK,cn_bold if now else cn)
    spaced(en,x+254.+shift,baseline-3.,19,1.,accent if now else HAZE,Tall)
    if note!="":write(note,x+width-92.,baseline-3,20,accent if now else HAZE,cn,2)
    if now:chevron(Vector2(x+width-49.+sin(time*6.)*3.,baseline-9.),Vector2(8.,0.),accent,3.)
    return now


func main_menu():
    var state=app.atlas
    front(null,.26)
    var base=(H-1080.)*.5
    var x=W*.061
    var y=base+73.
    var reveal=smoothstep(.0,.69,app.page_time)
    var shift=21.*(1.-reveal)
    var logo_w=446.
    draw_texture_rect(LOGO,Rect2(x-22.-shift,y-9.,logo_w,logo_w*.47472),false,tint(LINEN,reveal))
    var seal_x=x+419.-shift
    rect(seal_x,y+76.,42.,89.,tint(REDLEAD,reveal))
    border(seal_x+4.,y+80.,34.,81.,tint(LINEN,reveal*.72),1.21)
    write("远",seal_x+21.,y+113.,28,tint(LINEN,reveal),cn_bold,1)
    write("岸",seal_x+21.,y+148.,28,tint(LINEN,reveal),cn_bold,1)
    var edge=spaced("UNDERTOW",x+7.,y+240.,30,7.84,tint(MILK,reveal),Display)
    stroke(edge+12.,y+229.,edge+55.,y+229.,tint(SIGNAL,reveal),2.3)
    spaced("FAR SHORE",edge+76.,y+239.,24,6.,tint(PARCHMENT,reveal),Tall)
    var menu=[
        ["far.sail","继续远岸" if state.can_continue() else "启程","CONTINUE" if state.can_continue() else "NEW VOYAGE"],
        ["far.chart","航线图","CHAPTERS"],
        ["far.board","登上白鹭号","THE EGRET"],
        ["far.contract","巡航委托","PATROLS"],
        ["far.dive","鲸眠港","DEEP DIVE"],
        ["far.port","其他模式","MORE WATERS"],
        ["far.wardrobe","装备工坊","WORKSHOP"],
        ["far.gallery","遗音档案","ARCHIVE"],
        ["settings","设置","OPTIONS"],
        ["quit","退出游戏","EXIT"]
    ]
    var top=base+368.
    var step=59.6
    for i in menu.size():
        var token=menu[i]
        var cursor=top+step*i
        var active=button_area(token[0],x-22.,cursor-2.,453.,step)
        var m=1.-smoothstep(.0,.51,app.page_time-i*.05)
        var gap=9.+(22. if active else 0.)-m*31.
        var tint0=tint(LINEN if active else MILK,1.-m)
        if active:
            wash(shade_left,x-18.,cursor-1.,466.,step-3.,tint(LINEN,.103))
            var line_y=cursor+step*.5
            chevron(Vector2(x+4.+sin(time*4.25)*3.,line_y),Vector2(9.,.0),REDLEAD,4.2)
            stroke(x+gap,cursor+step-3.,x+gap+319.,cursor+step-3.,tint(SIGNAL,.63),1.07)
        write(token[1],x+gap,cursor+step*.5+11.,34 if active else 30,tint0,Fonts.HEAVY if active else cn,0,true)
        if active:
            spaced(token[2],x+214.,cursor+step*.5+9.,20,2.55,tint(FIREFLY,1.-m),Tall)
        if token[0]=="far.port" and not active:
            write("逐浪救援",x+171.,cursor+40.,18,FIREFLY,cn_bold,0,true)
        if token[0]=="far.dive" and not active:
            write("独立外传",x+171.,cursor+40.,18,CIPHER,cn_bold,0,true)
        if token[0]=="far.wardrobe" and not active:
            write("潮刃",x+171.,cursor+40.,18,SEAFOAM,cn_bold,0,true)
        if token[0]=="far.gallery" and state.count_all()>0 and not active:
            write("%02d / 18"%state.count_all(),x+181.,cursor+46.,17,HAZE,Fixed,0,true)
    if selection==0 and state.can_continue():
        var d=state.journey if not state.journey.is_empty() else state.pending
        write("0%d    /    %s   ·   %s"%[d.chapter+1,Book.NAMES[d.chapter],Book.TITLES[d.chapter]],x+10.,top-29.,20,PARCHMENT,cn,0,true)
    var bottom=H-58.
    var on=button_area("far.manual",x-7.,bottom-34.,191.,54.)
    disk(x+16.,bottom-7.,13.,FIREFLY if on else LINEN,1.77)
    write("?",x+16.,bottom+1.,22,FIREFLY if on else LINEN,Display,1)
    write("操作指南",x+45.,bottom+1.,20,FIREFLY if on else MILK,cn)
    var on2=button_area("credits",x+175.,bottom-34.,159.,54.)
    write("制作名单",x+187.,bottom+1.,20,FIREFLY if on2 else MILK,cn)
    stroke(x+156.,bottom-21.,x+156.,bottom+4.,tint(MILK,.41))
    var on3=button_area("study.open",x+318.,bottom-34.,164.,54.)
    write("机体图鉴",x+336.,bottom+1.,20,FIREFLY if on3 else MILK,cn)
    stroke(x+305.,bottom-21.,x+305.,bottom+4.,tint(MILK,.41))
    var on4=button_area("far.vista",x+472.,bottom-34.,174.,54.)
    write("观景台",x+489.,bottom+1.,20,FIREFLY if on4 else MILK,cn)
    stroke(x+452.,bottom-21.,x+452.,bottom+4.,tint(MILK,.41))
    var on5=button_area("far.recital",x+615.,bottom-34.,261.,54.)
    stroke(x+595.,bottom-21.,x+595.,bottom+4.,tint(MILK,.41))
    write("燕回",x+633.,bottom+2.,27,LINEN if on5 else SEAFOAM,Fonts.BRUSH)
    write("潮刃试演",x+706.,bottom+1.,19,FIREFLY if on5 else MILK,cn)
    var bx=W-342.
    for i in 13:
        var h=3.+absf(sin(time*1.7+i*.47)*sin(time*1.36+i*2.39))*21.
        rect(bx+i*4.,bottom-10.-h*.5,2.,h,tint(SEAFOAM,.86))
    spaced("OFFLINE   /   2.0",bx+76.,bottom-3.,15,1.3,MILK,Fixed)
    rect(.0,.0,W,H,tint(BLACK,1.-reveal))


func dispatch():
    var u=app.atlas
    front(atlas_picture(u.route),.93)
    var h=tabtitle("选择难度","DEPARTURE")
    var x=h.x
    var y=h.y
    write("%02d    /    %s    ·    %s"%[u.route+1,Book.NAMES[u.route],Book.TITLES[u.route]],x,y+178.,25,FIREFLY,cn_bold)
    var details=[
        ["听潮","STORY","更耐打，机体行动较慢。适合沿途探索。"],
        ["远航","STANDARD","利用机动、反制与回声控制战局。"],
        ["风暴","STORM","机体更加坚固，光弹速度和伤害提高。"]
    ]
    for i in 3:
        var y0=y+249.+i*149.
        var q=details[i]
        var sel=button_area("far.level."+str(i),x,y0,747.,132.)
        var color=GLASS if sel else MILK
        rect(x,y0,747.,132.,LINEN if sel else tint(OCEAN,.851))
        if sel:rect(x,y0,6.,132.,REDLEAD)
        for j in i+1:slant(x+35.+j*14.,y0+47.,7.8,38.,REDLEAD if sel else PARCHMENT)
        write(q[0],x+121.,y0+62.,36,color,cn_bold)
        spaced(q[1],x+123.,y0+96.,18,1.3,color,Tall)
        write(q[2],x+264.,y0+76.,20,color,cn)
    if u.route==0:
        write("可独立游玩。七号站前传在「其他模式」中。",x,y+765.,21,MILK,cn)
    bookend(true,"选择航行难度后出发")


func replace_far():
    var u=app.atlas
    front(atlas_picture(u.route),.92)
    wash(shade_left,.0,.0,W*.88,H,tint(BLACK,.76))
    var p=tabtitle("选择航程","ITINERARY")
    write("0%d    /    %s    ·    %s"%[u.route+1,Book.NAMES[u.route],Book.TITLES[u.route]],p.x,p.y+181.,27,FIREFLY,cn_bold)
    var options=[
        ["far.visit","只玩本章","保留现有主线进度。重访时找到的遗音与回信会永久保留。"],
        ["far.confirm","从这里重新启程","替换现有主线检查点及章节强化。已收集的遗音与涂装会保留。" if u.can_continue() else "从本章起开启一段新航程。可逐章选择强化。"]
    ]
    for i in 2:
        var y=p.y+282.+199.*i
        var sel=button_area(options[i][0],p.x,y,933.,172.)
        var ink=GLASS if sel else LINEN
        rect(p.x,y,933.,172.,LINEN if sel else tint(GLASS,.87))
        if sel:rect(p.x,y,6.,172.,REDLEAD)
        write(options[i][1],p.x+47.,y+71.,35,ink,cn_bold)
        write(options[i][2],p.x+47.,y+123.,22,ink,cn)
        chevron(Vector2(p.x+862.,y+85.),Vector2(12.,0.),REDLEAD if sel else FIREFLY,3.79)
    bookend(true)


func homebound():
    var u=app.atlas
    var d=u.summary
    var id=d.chapter
    front(atlas_picture(id),.925)
    wash(shade_left,0,0,W*.84,H,tint(GLASS,.7))
    var p=tabtitle("重访完成","RETURN TRIP")
    var x=p.x
    var y=p.y
    write("0%d    /    %s    ·    %s"%[id+1,Book.NAMES[id],Book.TITLES[id]],x,y+191.,25,FIREFLY,cn_bold)
    write("%06d"%d.score,x,y+362.,106,LINEN,Display)
    write("击毁  %02d     ·     用时  %s     ·     遗音  %d / 3"%[d.kills,clock(d.time),u.chapter_count(id)],x,y+424.,24,MILK,cn)
    large_row(x,y+601.,552.,89.,"home","返回主菜单","HOME")
    large_row(x,y+696.,552.,89.,"far.again","再来一次","REPLAY")
    bookend(false,"主线航程依然保留。已保存重访期间找到的遗音。")


func loading():
    if app.next_action!="far":
        super()
        return
    var id=app.atlas.target
    front(atlas_picture(id),.866)
    var x=W*.069
    var y=H*.51
    spaced("0%d   /   %s"%[id+1,Book.EN[id]],x,y-161,22,3.,PARCHMENT,Fixed)
    write(Book.NAMES[id],x-6.,y-52.,93,LINEN,Fonts.CHAPTER[id])
    var sentence=Book.DESC[id]
    var wrap=sentence.substr(0,23)
    if sentence.length()>23:
        var k=maxi(sentence.find("。"),sentence.find("，"))
        if k<9 or k>24:k=22
        wrap=sentence.substr(0,k+1)
    write(wrap,x,y+31.,26,MILK,cn,0,true)
    if sentence.length()>wrap.length():write(sentence.substr(wrap.length()),x,y+76.,26,MILK,cn,0,true)
    var bottom=H-111.
    var right=W-x
    stroke(x,bottom,right,bottom,tint(LINEN,.38),2.)
    stroke(x,bottom,x+(right-x)*app.load_progress,bottom,REDLEAD,3.)
    write(app.load_text,x,bottom-31.,23,MILK,cn_bold)
    write("%03d %%"%roundi(app.load_progress*100.),right,bottom-31.,24,MILK,Fixed,2)
    write("潮索    /    瞄准金环或机体，按下左摇杆" if app.pad_mode else app.bindings.caption("潮索    /    瞄准金环或机体，按 G 或鼠标中键。途中按空格脱离。"),x,bottom+52.,20,MILK,cn)


func pause_screen():
    var w=app.world
    if not w.expedition:
        super()
        return
    matte(.54)
    var p=tabtitle("已暂停","PAUSED")
    write("%02d   /   %s    ·    %s"%[w.current_zone+1,Book.NAMES[w.current_zone],w.station_name],p.x,p.y+168.,24,PARCHMENT,cn)
    write(w.objective,p.x,p.y+224.,31,MILK,cn_bold)
    var actions=[["resume","继续航行","RESUME"],["far.tactics","航海日志","NAVIGATION"],["photo","摄影模式","PHOTO MODE"],
        ["restart","重试检查点","RESTART"],["settings","设置","OPTIONS"],["far.manual","操作指南","CONTROLS"],["study.open","机体图鉴","SURVEY"],["home","返回主菜单","MAIN MENU"]]
    for i in actions.size():
        var a=actions[i]
        large_row(p.x,p.y+286.+71.*i,553.,68.,a[0],a[1],a[2])
    write(clock(w.seconds),W-p.x,p.y+101.,81,LINEN,Display,2)
    write("本章用时    /    遗音 %d · 3"%app.atlas.chapter_count(w.current_zone),W-p.x,p.y+151.,21,MUTE,cn,2)
    bookend(false,"单章重访    /    只在本次重访中保留检查点，主线进度不受影响" if app.atlas.offline else "本章已自动保存至「%s」"%w.station_name)


func result(victory):
    if not app.world.expedition:
        super(victory)
        return
    matte(.73)
    var p=tabtitle("信号中断","LOST AT SEA")
    var w=app.world
    write("上次停靠    /    %s     ·     %s"%[Book.NAMES[w.current_zone],w.station_name],p.x,p.y+189.,27,PARCHMENT,cn)
    write("点击重试后，将从这个检查点重新出发。",p.x,p.y+231.,22,MILK,cn)
    write("%06d"%w.score,p.x,p.y+406.,112,LINEN,Display)
    write("击毁  %d      核心击毁  %d      最长连锁  %d"%( [w.kills,w.criticals,w.best_chain] ),p.x,p.y+469.,23,MILK,cn)
    large_row(p.x,p.y+608.,569.,79.,"retry","重试检查点","RETRY")
    large_row(p.x,p.y+691.,569.,79.,"home","返回主菜单","MAIN MENU")
    bookend(false,"用 F 反制已经靠近的光弹，可补充护盾。")


func arrival():
    var u=app.atlas
    var data=u.summary
    var id=int(data.get("chapter",0))
    front(atlas_picture(id),.91)
    wash(shade_down,0,H*.25,W,H*.75,tint(BLACK,.83))
    var p=tabtitle("航程完成","CHAPTER CLEAR")
    var x=p.x
    var y=p.y
    write("0%d    /    %s    ·    %s"%[id+1,Book.NAMES[id],Book.TITLES[id]],x,y+166.,26,PARCHMENT,cn_bold)
    write("%06d"%data.score,x,y+289.,93,MILK,Display)
    write("击毁  %02d     ·     用时  %s     ·     遗音  %d / 3"%[data.kills-int(data.get("initial_kills",0)),clock(data.time),u.chapter_count(id)],x,y+346.,24,MILK,cn)
    write("选择一项强化，前往"+Book.NAMES[mini(5,id+1)],x,y+513.,33,MILK,cn_bold)
    var width=(W-2*x-36.)/3.
    for i in 3:
        var left=x+i*(width+18.)
        var top=y+568.
        var key=Book.DRAFTS[mini(id,4)][i]
        var sel=button_area("far.mod."+str(i),left,top,width,201.)
        rect(left,top,width,201.,LINEN if sel else tint(GLASS,.83))
        rect(left,top,width,4.,REDLEAD if sel else tint(HAZE,.6))
        var color=GLASS if sel else LINEN
        write("0%d"%(i+1),left+30.,top+52.,20,REDLEAD if sel else SIGNAL,Fixed)
        write(Book.MOD_CN[key],left+28.,top+111.,36,color,cn_bold)
        write(Book.MOD_HINT[key],left+28.,top+158.,21,color,cn)
    var sel2=button_area("home",x,y+819.,247.,46.)
    write("保存并返回主菜单",x,y+852.,22,FIREFLY if sel2 else MILK,cn)
    bookend(false,"强化在本次航程中持续生效")


func chart():
    var u=app.atlas
    var id=clampi(selection,0,5)
    if selection>=6:id=u.route
    else:u.route=id
    front(atlas_picture(id),.829)
    var x=W*.067
    var p=tabtitle("航线图","CHAPTER SELECT")
    var y=p.y
    for i in 6:
        var q=y+177.+111.*i
        var locked=i>u.opened
        var on=button_area("far.lock."+str(i) if locked else "far.depart."+str(i),x,q,531.,97.)
        var c=tint(MILK,.51 if locked else 1.)
        if on:
            wash(shade_left,x,q,594.,97.,tint(GLASS,.84))
            rect(x,q,5.,92.,REDLEAD)
        stroke(x+10.,q+99.,x+504.,q+99.,tint(HAZE,.22))
        write("0%d"%(i+1),x+24.,q+60.,34,FIREFLY if on else c,Display)
        write(Book.NAMES[i],x+106.,q+49.,29,c,cn_bold if on else cn)
        spaced(Book.EN[i],x+107.,q+76.,17,1.72,c,Tall)
        if locked:write("未抵达",x+482.,q+55.,19,c,cn,2)
        else:
            for j in 3:diamond(Vector2(x+407.+27*j,q+51.),7.,FIREFLY if u.has_memory(3*i+j) else c,u.has_memory(3*i+j))
    var rx=W*.492
    var ry=y+563.
    wash(shade_down,W*.357,H*.372,W*.643,H*.628,tint(BLACK,.79))
    spaced(Book.PLACE[id],rx,ry,16,1.82,FIREFLY,Fixed)
    write(Book.TITLES[id],rx,ry+87.,62,LINEN,cn_bold,0,true)
    var text=Book.DESC[id]
    var size=cn.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x
    var n=mini(text.length(),floori(text.length()*(W-rx-x-15.)/size))
    write(text.substr(0,n),rx,ry+144.,23,MILK,cn,0,true)
    if n<text.length():write(text.substr(n),rx,ry+181.,23,MILK,cn,0,true)
    if u.fastest[id]>0:write("最快抵达    "+stopwatch(u.fastest[id]),rx,ry+246.,21,FIREFLY,cn_bold)
    bookend(true,"选择已抵达的地点重新启程")


func port():
    var p=Vector2.ZERO
    var rows=[["far.convoy","逐浪救援","LIFELINE"]]
    if not app.savepoint.is_empty():rows.append(["continue","继续七号站","CONTINUE"])
    rows.append_array([["campaign","七号站前传","PROLOGUE"],["arena","无尽潮汐","ENDLESS"],["track","极光夜航","NIGHT RUN"]])
    if app.records.found:rows.append(["archive","黑匣子","BLACK BOX"])
    var id=rows[mini(selection,rows.size()-1)][0]
    if id=="far.convoy":front(preload("res://shore/pictures/mayday.png"),.34)
    else:super.poster(.816)
    wash(shade_left,0.,0.,W*.714,H,tint(BLACK,.54))
    p=tabtitle("其他模式","MORE WATERS")
    var x=p.x
    var y=p.y
    for i in rows.size():
        var r=rows[i]
        large_row(x,y+249.+i*89.,514.,81.,r[0],r[1],r[2])
    var info="关闭失控的海上设施，寻找林川留下的三段录音。"
    if id=="far.convoy":info="掌舵白鹭号，在 4.51 公里的航道上追逐风暴，登岸修复三座信号塔。"
    if id=="arena":info="在日冕环台迎战机群。最高纪录  %02d  波    /    %06d  分"%[app.records.round,app.records.best]
    elif id=="track":info="穿越极光下的 18 道门，与自己的最佳轨迹竞速。"
    elif id=="archive":info="收听在七号站找到的录音。"
    write(info,x,y+798.,25,LINEN,cn,0,true)
    bookend(true,"逐浪救援、七号站与远岸的存档独立保留")


func manual():
    matte(.87)
    var p=tabtitle("操作指南","SURVIVAL")
    var left=[
        ["W A S D","左摇杆","移动"],["SPACE","A","跳跃 / 空中再次跳跃"],["SHIFT","LB","冲刺，可连续两次"],
        ["CTRL","B","按住蹲伏，奔跑时滑铲"],["G / 中键","LS","使用潮索，跳跃脱离"],["E","X","互动或拾取遗音"],["M","←","查看日志和当前位置"]
    ]
    var right=[
        ["左键","RT","发射 / 潮刃连挥"],["右键","LT","聚焦 / 潮刃回旋"],["1 – 6","Y","切换携带装备，也可滚轮切换"],
        ["TAB","→","装备轮盘，按住可指向切换" if not app.pad_mode else "轮盘 / 右摇杆选择，A 确认"],["R","X","换能"],["F","RB","反制飞近的光弹"],["Q","RS","逆潮，放出战斗回声"]
    ]
    left.append([app.bindings.label(KEY_X)+" / 鼠标5","长按 Y","潮刃出鞘 / 返回装备"])
    right.append([app.bindings.label(KEY_Z),"长按 Y","上件装备 / 收起潮刃" if not app.pad_mode else "收起潮刃"])
    if app.bindings.custom:
        var b=app.bindings
        left[0][0]=b.label(KEY_W)+" "+b.label(KEY_A)+" "+b.label(KEY_S)+" "+b.label(KEY_D)
        for i in 6:left[i+1][0]=b.label([KEY_SPACE,KEY_SHIFT,KEY_CTRL,KEY_G,KEY_E,KEY_M][i])
        for i in 4:right[i+3][0]=b.label([KEY_TAB,KEY_R,KEY_F,KEY_Q][i])
    for j in 2:
        var x=p.x+j*(W*.44)
        var list=left if not j else right
        for i in list.size():
            var top=p.y+188.+i*72.
            var entry=list[i]
            rect(x,top,138.,51.,tint(SEAFOAM,.086))
            var cap=entry[1 if app.pad_mode else 0]
            var text_size=clampi(roundi(22.*127./maxf(1.,cn_bold.get_string_size(cap,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x)),12,22)
            write(cap,x+69.,top+34.,text_size,SEAFOAM,cn_bold,1)
            write(entry[2],x+176.,top+34.,23,MILK,cn)
            stroke(x,top+63.,x+W*.38,top+63.,tint(HAZE,.263))
    write("↑  共鸣 / 长按检视      ·      ↓  灯仔探测      ·      BACK  摄影      ·      START  暂停" if app.pad_mode else app.bindings.caption("V    共鸣      /      I    检视装备      /      T    灯仔探测      /      P    摄影      /      H    隐藏界面      /      F12    截图      /      F11    全屏      /      F8    兼容鼠标"),p.x,p.y+808.,22,FIREFLY,cn)
    bookend(true,"远岸战役     ·     七号站和极光夜航的操作指南可从对应暂停菜单查看")


func wheels():
    var p=app.world.pilot
    var u=app.atlas
    wash(vignette,0.,0.,W,H,tint(BLACK,.73))
    rect(.0,.0,W,H,tint(GLASS,.58))
    disk(center.x,center.y,273.,tint(HAZE,.49),1.5)
    disk(center.x,center.y,186.,tint(GLASS,.83))
    var id=clampi(selection,0,5)
    for i in 6:
        var a=-PI*.5+TAU*i/6.
        var v=Vector2.from_angle(a)
        var center0=center+v*332.
        var x=center0.x
        var y=center0.y
        var here=button_area("far.slot."+str(i),x-142.,y-84.,284.,168.)
        var c=Color(Gear.TONE[i])
        arc(center.x,center.y,228.,a-.476,a+.476,c if here else tint(HAZE,.51),11. if here else 3.)
        diamond(center+v*228.,9.,c,here)
        rect(x-115.,y-59.,230.,118.,tint(GLASS,.71))
        write("0%d    /    %s"%[i+1,Gear.CODE[i]],x,y-26.,18,c,Fixed,1)
        write(Gear.TITLE[i],x-53.,y+22.,32,LINEN,cn_bold,1)
        write("%02d"%p.ammo[i],x+65.,y+24.,39,c,Display,1)
        if p.selected==i:rect(x-25.,y+43.,50.,3.,SIGNAL)
    write(Gear.TITLE[id],center.x,center.y-9.,46,LINEN,cn_bold,1)
    write(Gear.CATEGORY[id],center.x,center.y+44.,24,Color(Gear.TONE[id]),cn,1)
    write(Gear.LINE[id],center.x,H-87.,24,MILK,cn,1,true)
    write(("↑    " if app.pad_mode else app.bindings.label(KEY_V)+"    ")+Resonance.CAPTION[id]+"    /    "+Resonance.DESC[id],center.x,H-38.,22,Color(Gear.TONE[id]),cn_bold,1,true)


func tactics():
    var w=app.world
    var p=Vector2.ZERO
    matte(.85)
    p=tabtitle("航海日志","MISSION")
    write("0%d   /   %s    ·    %s"%[w.current_zone+1,Book.NAMES[w.current_zone],w.station_name],p.x,p.y+191.,26,FIREFLY,cn_bold)
    write(w.objective,p.x,p.y+281.,39,MILK,cn_bold)
    write(pad_text(w.subgoal) if app.pad_mode else w.subgoal,p.x,p.y+337.,23,MILK,cn)
    var relic=app.atlas.chapter_count(w.current_zone)
    write("遗音    %02d  /  03"%relic,p.x,p.y+430.,23,SEAFOAM,cn_bold)
    for i in 3:
        var k=w.current_zone*3+i
        var here=app.atlas.has_memory(k)
        var t=p.y+488.+i*50.
        diamond(Vector2(p.x+10.,t-9.),8.,FIREFLY if here else SEAFOAM,here)
        write(Book.MEMORIES[k][0] if here else "未发现",p.x+37.,t,22,LINEN if here else HAZE,cn_bold)
        write(Book.CLUES[k],p.x+264.,t,21,MILK,cn)
    write("本次强化",p.x,p.y+681.,23,SEAFOAM,cn_bold)
    var mods=[]
    for n in w.modifiers:mods.append(Book.MOD_CN[n])
    write("  /  ".join(mods) if mods else "尚未强化",p.x,p.y+742.,24,MILK,cn)
    var section=Rect2(W*.49,p.y+83.,W*.443,669.)
    plotter.compass(self,w,section)
    var legends=[["位置",LINEN],["目标",FIREFLY],["机体",RED],["遗音",SEAFOAM],["锚点",FIREFLY]]
    if w.current_zone==4:legends.append(["供暖",SIGNAL])
    var t=section.end.y+54.
    var step=section.size.x/legends.size()
    for j in legends.size():
        var x=section.position.x+step*j+12.
        var h=legends[j][1]
        if j==0:chevron(Vector2(x,t),Vector2.UP*9.,h,3.)
        elif j>=3:disk(x,t,8.,h,2.)
        else:diamond(Vector2(x,t),8.,h,j==2)
        write(legends[j][0],x+22.,t+7.,19,MILK,cn)
    bookend(true,"十字键左右切换比例" if app.pad_mode else app.bindings.label(KEY_M)+"   关闭日志       A   /   D   切换比例       鼠标拖动平移，右键复位")


func prep_studio():
    if studio:return
    if not app.kit:app.kit=app.Kit.new()
    studio=preload("res://shore/ui/bench.gd").new()
    add_child(studio)
    studio.install(app.kit)


func brass_panel():
    rect(.0,.0,W,H,Color("0b1e23"))
    wash(shade_left,.0,.0,W,H,tint(BLACK,.94))
    wash(shade_up,.0,.0,W,H*.53,tint(Color("1c383f"),.437))
    wash(shade_down,.0,H*.42,W,H*.58,tint(BLACK,.9))
    wash(vignette,.0,.0,W,H,tint(BLACK,.573))
    var steps=ceil(W/56.)
    for i in int(steps)+1:
        var x=i*56.
        stroke(x,0.,x,H,tint(TEAL,.022))
    for j in ceili(H/56.):
        var y=j*56.
        stroke(.0,y,W,y,tint(TEAL,.022))


func bench_box():
    var s=Vector2(minf(W*.619,H*1.406),.0)
    s.y=s.x*782./1472.
    return Rect2(Vector2(W*.635,H*.409)-s*.5,s)


func wardrobe():
    var u=app.atlas
    prep_studio()
    var id=u.variant
    var skin=u.colors[id]
    studio.set_part(id,skin)
    brass_panel()
    var r=bench_box()
    var p=r.get_center()
    var color=Color(Gear.pigments(id,skin)[1])
    var y0=center.y-453.
    var x=W*.063
    var ring=r.size.y*.417
    disk(p.x,p.y,ring,tint(CIPHER,.149),1.22)
    disk(p.x,p.y,ring*.774,tint(CIPHER,.077),1.4)
    for i in 84:
        var dir=Vector2.from_angle(i*TAU/84.)
        draw_line(p+dir*(ring+3.),p+dir*(ring+(16. if i%7==0 else 8.)),tint(CIPHER,.246),1.37,true)
    stroke(r.position.x+36.,p.y,r.end.x-38.,p.y,tint(CIPHER,.19))
    bracket(r.position.x+31.,r.position.y+47.,r.size.x-82.,r.size.y-105.,tint(CIPHER,.47),17.,1.53)
    var h=tabtitle("装备工坊","WORKSHOP")
    for i in 6:
        var top=y0+177.+88.*i
        var on=button_area("far.tool."+str(i),x,top,395.,82.)
        if id==i:
            wash(shade_left,x,top,396.,82.,tint(color,.146))
            rect(x,top+3.,4.,76.,color)
        if on:chevron(Vector2(x+381.,top+39.),Vector2(7.,0.),FIREFLY,2.6)
        var c=LINEN if on else (MILK if id==i else HAZE)
        write("0%d"%(i+1),x+21.,top+48.,21,tint(c,.86),Fixed)
        write(Gear.TITLE[i],x+85.,top+53.,28,c,cn_bold if on or id==i else cn)
        spaced(Gear.CODE[i],x+210.,top+50.,18,1.26,c,Tall)
        if u.favorite==i:diamond(Vector2(x+360.,top+39.),6.,FIREFLY,true)
        stroke(x+9.,top+84.,x+373.,top+84.,tint(MUTE,.161))
    var mark_x=r.position.x+47.
    var mark_y=y0+49.
    write(Gear.CODE[id],mark_x,mark_y,60,LINEN,Display)
    var ty=Display.get_string_size(Gear.CODE[id],HORIZONTAL_ALIGNMENT_LEFT,-1,60).x
    write("  /  "+Gear.NUM[id],mark_x+ty+14.,mark_y-4.,28,color,Fixed)
    write(Gear.CATEGORY[id],r.end.x-56.,mark_y-2.,22,HAZE,cn,2)
    var area=r
    draw_texture_rect(studio.get_texture(),area,false)
    var y=y0+609.
    var caption="方向键  切换装备" if app.pad_mode else "拖动  旋转      /      滚轮  缩放      /      右键  复位"
    write(caption,mark_x,y,19,tint(MUTE,.93),cn)
    var anim_focus=button_area("far.motion",r.end.x-267.,y-37.,211.,51.)
    write("演示动作    ↗",r.end.x-52.,y,22,FIREFLY if anim_focus else MILK,cn_bold,2)
    stroke(mark_x,y+31.,r.end.x-52.,y+31.,tint(HAZE,.31))
    write(Gear.LINE[id],mark_x,y+83.,24,LINEN,cn_bold)
    write(Gear.HISTORY[id],mark_x,y+119.,21,HAZE,cn)
    write(("↑    " if app.pad_mode else app.bindings.label(KEY_V)+"    ")+Resonance.CAPTION[id]+"    /    "+Resonance.DESC[id],mark_x,y+156.,20,Color(Gear.TONE[id]),cn_bold)
    y+=35.
    write("涂装",mark_x,y+198.,23,MILK,cn_bold)
    for j in Gear.SKINS.size():
        var hue=Gear.pigments(id,j)
        var u0=mark_x+96.+j*70.
        var top=y+166.
        var on=button_area("far.skin."+str(j),u0-7.,top-7.,58.,57.)
        var locked=not u.available_skin(j)
        if on or skin==j:border(u0-5.,top-5.,54.,47.,FIREFLY if on else LINEN,2.)
        rect(u0,top,44.,37.,Color(hue[2]))
        slant(u0+8.,top,20.,37.,Color(hue[0]),9.)
        if locked:
            rect(u0-1.,top-1.,46.,39.,tint(GLASS,.72))
            rect(u0+16.,top+16.,13.,10.,MILK)
            arc(u0+22.5,top+16.,4.5,PI,TAU,MILK,2.)
    var index=selection-7
    var viewed=index if index>=0 and index<Gear.SKINS.size() else skin
    var needs=["","","完成燃灯屿","收集 4 段遗音","完成远岸","收集 12 段遗音","完成一次巡航委托","归档 16 种机体"]
    write(Gear.SKINS[viewed]+("    /    "+needs[viewed] if not u.available_skin(viewed) else ""),mark_x+682.,y+195.,22,color,cn)
    var sel=button_area("far.favorite."+str(id),x,y0+750.,362.,69.)
    var eq=u.favorite==id
    rect(x,y0+750.,362.,69.,LINEN if sel else tint(color,.134))
    write("已设为出发装备" if eq else "设为出发装备",x+180.,y0+794.,23,GLASS if sel else LINEN,cn_bold,1)
    var loadout=button_area("far.outfit",x,y0+833.,362.,64.)
    rect(x,y0+833.,362.,64.,FIREFLY if loadout else tint(SIGNAL,.19))
    write("随身配置    /    潮刃",x+181.,y0+875.,23,GLASS if loadout else FIREFLY,cn_bold,1)
    bookend(true,"在对应章节收集两段遗音，解锁装备特性。")


func handle(e):
    if app.state=="tactics" and plotter.input_event(e):return
    if app.state=="airwaves" and e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
        app.atlas.listen_to(app.atlas.tuner+(-1 if e.keycode in [KEY_A,KEY_LEFT] else 1))
        return
    if app.state in ["gallery","radio"] and e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
        var change=-1 if e.keycode in [KEY_LEFT,KEY_A] else 1
        if app.state=="gallery":
            app.atlas.page=posmod(app.atlas.page+change,6)
            if selection<6:selection=app.atlas.page
            app.sound.one("hover",-1.6)
        else:app.command("far.adjacent."+str(change))
        return
    if app.state=="wardrobe" and studio:
        if e is InputEventMouseButton:
            var p=get_global_mouse_position()
            var inside=bench_box().grow(-67.).has_point(p)
            if not e.pressed:
                if e.button_index==MOUSE_BUTTON_LEFT:studio.drag=false
            elif inside:
                if e.button_index==MOUSE_BUTTON_LEFT:
                    studio.drag=true
                    studio.turn=Vector2.ZERO
                    return
                if e.button_index==MOUSE_BUTTON_RIGHT:
                    studio.angle=1.139
                    studio.slope=.153
                    studio.zoom=1.
                    studio.rotate_auto=true
                    studio.idle=.0
                    studio.turn=Vector2.ZERO
                    return
                if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
                    studio.zoom_by(.12 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.12)
                    return
        if e is InputEventMouseMotion and studio.drag:
            if e.button_mask&MOUSE_BUTTON_MASK_LEFT:
                studio.rotate_by(e.relative)
                studio.turn=e.relative.limit_length(27.)*47.
                return
            studio.drag=false
        if e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
            app.atlas.variant=posmod(app.atlas.variant+(-1 if e.keycode in [KEY_LEFT,KEY_A] else 1),6)
            selection=app.atlas.variant
            return
    if app.state in ["arrival","wheels"] and e is InputEventKey and e.pressed and e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D] and not buttons.is_empty():
        selection=posmod(selection+(-1 if e.keycode in [KEY_LEFT,KEY_A] else 1),buttons.size())
        app.sound.one("hover",-2.)
        return
    super(e)


func memory_art(id,x,y,side,ink=Color.WHITE):
    var tex=MEM_ART[0 if id<9 else 1]
    var cell=tex.get_size()/3.
    var at=Vector2(id%3,floori((id%9)/3.))*cell
    draw_texture_rect_region(tex,Rect2(x,y,side,side),Rect2(at+cell*.02,cell*.96),ink)


func memory_album(id,box,allowed=true):
    var n=box.size.x
    var x=box.position.x
    var y=box.position.y
    rect(x-13.,y-12.,n+26.,n+85.,tint(BLACK,.53))
    rect(x-18.,y-18.,n+36.,n+93.,PARCHMENT if allowed else tint(CIPHER,.31))
    if allowed:memory_art(id,x,y,n)
    else:
        rect(x,y,n,n,OCEAN)
        picture(atlas_picture(id/3),x,y,n,n,Vector2(.57,.52),tint(HAZE,.23))
        for j in 4:
            var r=(.18+.172*j+.07*sin(time*.81))*n*.5
            disk(x+n*.5,y+n*.5,r,tint(SEAFOAM,.54-.121*j),1.41)
        diamond(Vector2(x,y)+Vector2.ONE*n*.5,18.,LINEN,false,3.)
        diamond(Vector2(x,y)+Vector2.ONE*n*.5,7.,FIREFLY,true)
    var c=GLASS if allowed else MILK
    write(Book.SOCIAL[id/3],x+9.,y+n+46.,22,c,cn_bold)
    spaced("N.  %02d   /   18"%(id+1),x+n-185.,y+n+44.,17,1.,c,Fixed)
    rect(x+n*.41,y-34.,n*.29,47.,tint(LINEN,.43 if allowed else .23))


func gallery():
    var u=app.atlas
    front(atlas_picture(u.page),.94)
    rect(.0,.0,W,H,tint(GLASS,.724))
    wash(shade_left,0.,.0,W*.91,H,tint(BLACK,.83))
    var p=tabtitle("遗音档案","THE VOICE ARCHIVE")
    write("%02d"%u.count_all(),p.x+340.,p.y+97.,41,FIREFLY,Display)
    write("/   18",p.x+392.,p.y+97.,25,MILK,Tall)
    var right=W-p.x
    var step=minf(178.,W*.088)
    for j in 6:
        var x=p.x+j*step
        var k=button_area("far.page."+str(j),x-9.,p.y+169.,step-1.,84.)
        write(Book.NAMES[j],x,p.y+215.,24,FIREFLY if j==u.page else LINEN if k else HAZE,cn_bold)
        if j==u.page:rect(x,p.y+239.,step*.78,3.,SIGNAL)
        elif k:rect(x,p.y+239.,step*.78,2.,HAZE)
    var focus=selection-6 if selection>=6 and selection<9 else 0
    for i in 3:
        var id=3*u.page+i
        var y=p.y+291.+132.*i
        var x=p.x
        var known=u.has_memory(id)
        var width=minf(885.,W*.459)
        var hot=button_area("far.record."+str(id),x,y,width,127.)
        if hot:
            rect(x,y,width,126.,tint(CIPHER,.14))
            rect(x,y,5.,126.,SIGNAL)
        stroke(x,y+129.,x+width,y+129.,tint(MILK,.22))
        if known:memory_art(id,x+26.,y+17.,92.)
        else:
            border(x+26.,y+17.,92.,92.,tint(HAZE,.38))
            diamond(Vector2(x+72.,y+63.),12.,SEAFOAM)
        write("%02d"%(id+1),x+145.,y+74.,27,FIREFLY if known else MUTE,Fixed)
        write(Book.MEMORIES[id][0] if known else "未发现",x+222.,y+56.,28,LINEN if known else HAZE,cn_bold)
        write(Book.CLUES[id],x+222.,y+93.,20,HAZE,cn)
        if known:
            write("00:%02d"%ceili(WAVE.CLIPS[id][0]),x+width-72.,y+71.,19,FIREFLY,Fixed,2)
            chevron(Vector2(x+width-37.,y+63.),Vector2(8.,.0),FIREFLY,2.86)
    if u.won[u.page]>0:large_row(p.x,p.y+694.,668.,78.,"far.tune","本章电台","RADIO PLAY")
    if u.cycles>0:large_row(p.x,p.y+781.,668.,74.,"far.postmark","回信集","LETTERS")
    elif u.won[u.page]==0:write("航程结束后，来这里重听本章电台与回信。",p.x,p.y+782.,22,HAZE,cn)
    var a=3*u.page+focus
    var side=minf(539.,W*.272)
    memory_album(a,Rect2(right-side-47.,p.y+209.,side,side),u.has_memory(a))
    large_row(right-579.,p.y+12.,579.,79.,"study.open","机体图鉴","SURVEY","%02d / 16"%u.survey.count())
    bookend(true,"A   /   D    切换地点        ·        让灯仔扫描四周，找到失散的声音")


func broadcast():
    var u=app.atlas
    var keys=u.dial
    var i=u.tuner
    var lane=u.page
    front(atlas_picture(lane),.92)
    wash(shade_down,0,H*.36,W,H*.64,tint(BLACK,.93))
    wash(shade_left,0.,0.,W*.82,H,tint(BLACK,.71))
    var p=tabtitle(Book.TITLES[lane],"RADIO    /    "+Book.EN[lane])
    var x=p.x
    var y=p.y
    var envelope=SpeechPrint.LEVELS[keys[i]]
    var f=clampf((u.voice_span-u.voice_left)/SpeechPrint.SECONDS[keys[i]],.0,1.)
    var step=minf(8.,(W-2.*x)/envelope.size())
    for s in envelope.size():
        var amplitude=2.2+envelope[s]*.34
        var active_bar=s<envelope.size()*f
        rect(x+step*s,y+239.-amplitude*.5,step*.46,amplitude,FIREFLY if active_bar else tint(MILK,.31))
    write("0%d    /    %s      ·      %02d  /  %02d"%[lane+1,Book.NAMES[lane],i+1,keys.size()],x,y+186.,26,FIREFLY,cn_bold)
    for j in range(-1,2):
        if i+j<0 or i+j>=keys.size():continue
        var row=Book.RADIO[keys[i+j]]
        var active=j==0
        var t=y+445.+136.*j
        var off=tint(MILK,.61)
        if active:rect(x,t-52.,5.,90.,REDLEAD)
        write(row[0],x+32.,t-20.,23,FIREFLY if active else off,cn_bold,0,true)
        write(row[1],x+32.,t+31.,32 if active else 25,LINEN if active else off,cn_bold if active else cn,0,true)
    var cell=(W-2.*x)/keys.size()
    for j in keys.size():
        var begin=x+cell*j
        rect(begin,y+687.,cell-5.,4.,tint(CIPHER,.42))
        if j<=i:rect(begin,y+687.,(cell-5.)*(f if j==i else 1.),4.,FIREFLY)
    var actions=[["far.radio_pause",("从头收听" if u.voice_left<=.0 else "继续收听") if u.dial_paused else "暂停播放"],["far.seek.-1","上一句"],["far.seek.1","下一句"],["far.repeat","循环    开" if u.tuner_repeat else "循环    关"]]
    for j in 4:
        var xx=x+232.*j
        var h=button_area(actions[j][0],xx,y+743.,206.,79.)
        rect(xx,y+743.,206.,79.,LINEN if h else tint(GLASS,.81))
        write(actions[j][1],xx+103.,y+793.,24,GLASS if h else LINEN,cn_bold,1)
    bookend(true,"A   /   D    切换语音")


func record():
    var u=app.atlas
    var id=u.memo
    var entry=Book.MEMORIES[id]
    front(atlas_picture(u.page),.91)
    rect(.0,.0,W,H,tint(GLASS,.719))
    wash(shade_left,0.,.0,W,H,tint(BLACK,.93))
    var p=tabtitle(entry[0],"RECORDING     /     %02d"%(id+1))
    var x=p.x
    var y=p.y
    var side=minf(586.,W*.313)
    memory_album(id,Rect2(W-p.x-side-38.,p.y+115.,side,side))
    write("0%d    /    %s      ·      %s"%[u.page+1,Book.NAMES[u.page],Book.CLUES[id]],x,y+195.,23,FIREFLY,cn_bold)
    write(entry[1],x,y+270.,26,MILK,cn)
    write("“"+entry[2]+"”",x,y+406.,32,LINEN,cn_bold)
    var data=WAVE.CLIPS[id]
    var cursor=clampf(u.replay_age/maxf(.001,u.archive_duration),.0,1.)
    var step=minf(6.04,W*.003)
    var now=x+step*data[1].size()*cursor
    var y0=y+573.
    for i in data[1].size():
        var h=4.+data[1][i]*1.08
        var px=x+step*i
        rect(px,y0-.5*h,step*.55,h,FIREFLY if px<now else tint(CIPHER,.621))
    stroke(now,y0-78.,now,y0+78.,MILK,2.2)
    var length0=data[0]
    write("00:%02d.%02d   /   00:%02d.%02d"%[floori(length0*cursor),int(length0*cursor*100.)%100,floori(length0),int(length0*100.)%100],x+step*data[1].size(),y+688.,18,HAZE,Fixed,2)
    large_row(x,y+730.,394.,82.,"far.listen","停止播放" if u.archive_started else "再听一次","STOP" if u.archive_started else "PLAY")
    if u.count_all()>1:
        for j in 2:
            var x0=x+444.+j*189.
            var on=button_area("far.adjacent."+str(j*2-1),x0,y+730.,166.,82.)
            rect(x0,y+730.,166.,82.,LINEN if on else tint(CIPHER,.17))
            write("上一段" if j==0 else "下一段",x0+83.,y+781.,24,GLASS if on else MILK,cn_bold,1)
    bookend(true,"A   /   D    切换已收录的遗音")


func hide_studio():
    if studio:
        studio.queue_free()
        studio=null


func letter_art(id):
    if not album.has(id):
        var path="res://shore/pictures/%s.png"%Book.END_ART[id]
        album[id]=load(path) if ResourceLoader.exists(path) else MORROW
    return album[id]


func letter_options(replay):
    var u=app.atlas
    var focus_i=clampi(selection,0,2)
    front(letter_art(focus_i) if replay and (u.endings&(1<<focus_i)) else atlas_picture(5),.941)
    wash(shade_left,0,0,W*.77,H,tint(BLACK,.847))
    var p=tabtitle("回信集" if replay else "十七年后，收到","CORRESPONDENCE" if replay else "THE LAST TRANSMISSION")
    var x=p.x
    var y=p.y
    if replay:
        write("%02d    /    03    封回信"%[int(bool(u.endings&1))+int(bool(u.endings&2))+int(bool(u.endings&4))],x,y+199.,25,FIREFLY,cn_bold)
        write("在这里重听你留下的回答。",x,y+263.,32,LINEN,cn_bold)
    else:
        write("小满    /    十二岁",x,y+187.,22,FIREFLY,cn_bold)
        write("“能带我去看看，十七年后的海吗？”",x,y+259.,36,MILK,cn_bold)
    for i in 3:
        var by=y+337.+143.*i
        var can_reply=i<2 or u.count_all()==18
        var unlocked=bool(u.endings&(1<<i)) or (i==2 and can_reply)
        var allowed=unlocked if replay else can_reply
        var id=("far.scene." if replay else "far.reply.")+str(i)
        var selected=button_area(id,x,by,774.,125.)
        var text_color=GLASS if selected else MILK
        rect(x,by,774.,125.,LINEN if selected else tint(OCEAN,.773))
        if selected:rect(x,by,6.,125.,REDLEAD)
        write("0%d"%(i+1),x+31.,by+74.,31,REDLEAD if selected else FIREFLY,Display)
        var head=Book.END_ACTION[i] if not replay else Book.END_NAME[i]
        var detail=Book.END_PROMISE[i]
        if not allowed:
            if replay and can_reply:
                head="尚未写下"
                detail="在终章的电台前选择另一个回答"
            else:
                head="未寄出的信"
                detail="遗音    %02d / 18    ·    集齐后可从档案中直接回信"%u.count_all()
        write(head,x+111.,by+54.,31,text_color,cn_bold)
        write(detail,x+111.,by+94.,21,tint(text_color,.88),cn)
        if allowed:chevron(Vector2(x+726.,by+61.),Vector2(8.,0.),REDLEAD if selected else MILK,2.59)
        else:diamond(Vector2(x+723.,by+61.),11.,tint(text_color,.7),false,2.1)
    bookend(true,"返回档案" if replay else "你的选择会留在遗音档案里    ·    可重玩终章写下另一封信")


func outro():
    letter_options(false)


func letters_menu():
    letter_options(true)


func epilogue():
    var u=app.atlas
    var id=u.ending_id
    rect(0.,0.,W,H,BLACK)
    if not u.film_complete:
        var t=u.film_position
        var alpha=smoothstep(.0,1.66,t)
        var size0=Vector2(minf(W,H*2.34),H)
        var x=(W-size0.x)*.5
        picture(letter_art(id),x,.0,size0.x,H,Vector2(.64,.48),tint(MILK,alpha))
        wash(shade_down,.0,H*.633,W,H*.367,tint(BLACK,.82))
        wash(vignette,.0,.0,W,H,tint(BLACK,.24))
        var k=u.film_line
        if app.config.sub and k>=0:
            var instant=u.film_line_span-u.film_wait
            var line0=Book.RADIO[Book.END_RADIO[id][k]]
            var opacity=clampf(minf(u.film_wait*2.41,instant*3.71),.0,1.)
            var fs=[27,33,41][app.config.lettering]
            if app.config.contrast:
                var span=cn.get_string_size(line0[1],HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x+81.
                rect(center.x-span*.5,H-210.,span,135.,tint(BLACK,opacity))
            write(line0[0],center.x,H-166.,fs-8,tint(FIREFLY,opacity),cn_bold,1,true)
            write(line0[1],center.x,H-110.,fs,tint(MILK,opacity),cn,1,true)
        if t>.87:
            var over=button_area("far.credits",W-211.,H-89.,175.,57.)
            write("跳过",W-131.,H-51.,21,FIREFLY if over else HAZE,cn,1,true)
        return
    front(letter_art(id),.92)
    wash(shade_left,.0,.0,W*.65,H,tint(BLACK,.683))
    var p=tabtitle(Book.END_NAME[id],"LETTER   0%d   /   03"%[id+1])
    var d=u.summary
    var y=p.y
    var x=p.x
    for j in 2:
        write(Book.END_TEXT[id][j],x,y+213.+j*59.,27,MILK,cn,0,true)
    stroke(x,y+363.,x+622.,y+363.,tint(MILK,.46))
    var duration=d.get("time",0.)+d.get("previous",0.)
    write("航行  "+clock(duration)+"     /     遗音  %02d / 18     /     记录  %06d"%[u.count_all(),d.get("score",0)],x,y+426.,23,PARCHMENT,cn_bold,0,true)
    write("送给每一个在岸上等过船的人。",x,y+542.,24,SEAFOAM,cn,0,true)
    large_row(x,y+641.,561.,88.,"home","回到港口","HOME")
    large_row(x,y+734.,561.,88.,"far.postmark","回信集","LETTERS")
    bookend(false,"逆潮  ·  远岸     /     航程结束")
