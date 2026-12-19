extends "res://shore/ui/lifeline.gd"
const DECALS=[preload("res://shore/pictures/wheel_item0.png"),preload("res://shore/pictures/wheel_item1.png"),
    preload("res://shore/pictures/wheel_item2.png"),preload("res://shore/pictures/wheel_item3.png"),
    preload("res://shore/pictures/wheel_item4.png"),preload("res://shore/pictures/wheel_item5.png"),
    preload("res://shore/pictures/wheel_item6.png")]
const EDGE=Color("88f7f5")
const TALLFACE=preload("res://fonts/Neon.ttf")
var painted={}
const SKY_INK=preload("res://fonts/Brush.ttf")
const TITLE_SONG=preload("res://fonts/Book.ttf")


func _draw():
    if app and app.state=="outfit":
        sync()
        wardrobe_edge()
        if app.note_time>.0:write(app.screenshot_note,center.x,47.,22,FIREFLY,cn,1,true)
        return
    if studio and studio.pick==6 and app and app.state!="wardrobe":hide_studio()
    super()


func preview_area():
    var width=minf(W*.563,H*1.108)
    return Rect2(W-W*.052-width,center.y-342.,width,width*782./1472.)


func handle(e):
    if app and app.state=="outfit" and studio and studio.pick==6:
        if e is InputEventMouseButton:
            var hit=preview_area().grow(-31.).has_point(get_global_mouse_position())
            if not e.pressed:
                if e.button_index==MOUSE_BUTTON_LEFT:studio.drag=false
            elif hit:
                if e.button_index==MOUSE_BUTTON_LEFT:
                    studio.drag=true
                    studio.turn=Vector2.ZERO
                    return
                if e.button_index==MOUSE_BUTTON_RIGHT:
                    studio.zoom=1.
                    studio.angle=.16
                    studio.slope=.167
                    studio.rotate_auto=true
                    studio.idle=.0
                    studio.turn=Vector2.ZERO
                    return
                if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
                    studio.zoom_by(.1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.1)
                    return
        if e is InputEventMouseMotion and studio.drag:
            if e.button_mask&MOUSE_BUTTON_MASK_LEFT:
                studio.rotate_by(e.relative)
                studio.turn=e.relative.limit_length(24.)*46.
                return
            studio.drag=false
        if e is InputEventKey and e.pressed and not e.echo:
            if e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D] and not buttons.is_empty():
                selection=posmod(selection+(1 if e.keycode in [KEY_D,KEY_RIGHT] else -1),buttons.size())
                app.sound.one("hover",-3.)
                return
            if e.keycode==KEY_I:
                studio.exercise()
                app.sound.one("petrel_play",-3.)
                return
    super(e)


func wardrobe_edge():
    var a=app.atlas
    var c=a.carry
    prep_studio()
    studio.feather(c.tone)
    brass_panel()
    var x=W*.062
    var y=center.y-452.
    var w=minf(W*.284,573.)
    var p=tabtitle("随身配置","LOADOUT")
    var b=app.bindings
    var accent=EDGE
    var field=preview_area()
    var cx=field.get_center()
    var r=field.size.y*.436
    for i in [1.,.78,.57]:disk(cx.x,cx.y,r*i,tint(accent,.146),1.47)
    for k in 68:
        var d=Vector2.from_angle(k*TAU/68.+time*.031)
        draw_line(cx+d*r,cx+d*(r+(14. if k%4==0 else 6.)),tint(accent,.327),1.54,true)
    stroke(field.position.x+23.,cx.y,field.end.x-23.,cx.y,tint(accent,.23))
    bracket(field.position.x+16.,field.position.y+32.,field.size.x-32.,field.size.y-64.,tint(accent,.49),21.,1.63)
    var left=field.position.x+26.
    var right=field.end.x-25.
    write("潮刃",left,y+63.,77,LINEN,SKY_INK)
    spaced("PETREL    /    07",left+189.,y+57.,22,2.17,accent,Fixed)
    write("常驻近战    ·    不占携带位",right,y+56.,22,SALT,cn_bold,2)
    draw_texture_rect(studio.get_texture(),field,false)
    var line_y=y+159.
    write("携带方式",x,line_y+19.,21,SALT,cn_bold)
    for i in 3:
        var n=[2,3,6][i]
        var bx=x+i*(w+14.)/3.
        var width=(w-28.)/3.
        var hi=button_area("far.capacity."+str(n),bx,line_y+53.,width,62.)
        var selected=n==c.count
        rect(bx,line_y+53.,width,62.,LINEN if hi else tint(EDGE,.157 if selected else .039))
        border(bx,line_y+53.,width,62.,EDGE if selected else tint(HAZE,.34),2. if selected else 1.)
        write(["双携","三携","全装备"][i],bx+width*.5,line_y+93.,23,NAVY_BLUE if hi else (EDGE if selected else MILK),cn_bold,1)
    var small=22 if app.pad_mode else 21
    if c.count==6:
        write("六件装备全开。选中下方的装备会启用三携。",x,y+333.,small,HAZE,cn)
    else:
        write("先选携带位，再选择装备。点选后自动保存。",x,y+333.,small,HAZE,cn)
    for k in 3:
        var top=y+366.+k*67.
        var now=button_area("far.arrange."+str(k),x,top,w,61.)
        var enabled=k<c.count and c.count!=6
        var active=c.editing==k and enabled
        var id=c.selected[k]
        var hue=Color(Gear.TONE[id])
        rect(x,top,w,61.,tint(hue,.19 if now else .084 if active else .017))
        if active or now:rect(x,top,4.,61.,LINEN if now else hue)
        write("0%d"%(k+1),x+21.,top+41.,23,LINEN if now else HAZE,Fixed)
        write(Gear.TITLE[id] if enabled else ("切到三携" if k==2 and c.count==2 else "全部可用"),x+103.,top+41.,24,LINEN if enabled or now else HAZE,cn_bold)
        if enabled:
            write(Gear.CODE[id],x+w-37.,top+41.,22,hue,Tall,2)
        if active:diamond(Vector2(x+w-16.,top+31.),5.6,EDGE,true)
        stroke(x,top+63.,x+w,top+63.,tint(MILK,.191))
    for i in 6:
        var xx=x+(w+12.)*(i%2)*.5
        var ww=(w-12.)*.5
        var top=y+606.+i/2*71.
        var here=button_area("far.assign."+str(i),xx,top,ww,63.)
        var col=Color(Gear.TONE[i])
        rect(xx,top,ww,63.,LINEN if here else tint(col,.116))
        rect(xx+6.,top+7.,5.,49.,col)
        write(Gear.TITLE[i],xx+28.,top+41.,24,NAVY_BLUE if here else LINEN,cn_bold)
        var equipped=c.slots.find(i)
        if equipped>=0:write("0%d"%(equipped+1),xx+ww-16.,top+40.,18,NAVY_BLUE if here else col,Fixed,2)
    var h=y+631.
    var action=button_area("far.motion",right-213.,h-38.,213.,56.)
    write("光翼展开   ↗",right,h,22,FIREFLY if action else MILK,cn_bold,2)
    write("拖动旋转    /    滚轮缩放    /    右键复位",left,h,19,HAZE,cn)
    stroke(left,h+33.,right,h+33.,tint(HAZE,.32))
    write("燕子掠过潮头，会在浪上留下一道青色的弧。",left,h+91.,27,LINEN,TITLE_SONG)
    var hint=("长按 Y  切刀     RT  连挥     LT  回旋     长按 ↑  检视" if app.pad_mode else
        "%s  切刀     %s  上件装备     左键  连挥     右键  回旋     %s  检视"%[b.label(KEY_X),b.label(KEY_Z),b.label(KEY_I)])
    write(hint,left,h+138.,22,EDGE,cn_bold)
    for k in 8:
        var ink=Gear.pigments(0,k)
        var at=left+k*67.
        var row=h+189.
        var focus=button_area("far.edgecoat."+str(k),at-5.,row-7.,60.,53.)
        rect(at,row,47.,39.,Color(ink[2]))
        slant(at+9.,row,21.,39.,Color(ink[0]),9.)
        if focus or k==c.tone:border(at-5.,row-5.,57.,49.,FIREFLY if focus else LINEN,2.)
        if not a.available_skin(k):
            rect(at,row,47.,39.,tint(BLACK,.67))
            arc(at+23.,row+19.,6.,PI,TAU,MILK,2.1)
            rect(at+15.,row+18.,16.,11.,MILK)
    var skin0=clampi(selection-13,0,7) if selection>=13 and selection<21 else c.tone
    write("涂装   /   "+Gear.SKINS[skin0],left+568.,h+218.,21,SALT,cn_bold)
    var comment="双携时按 3 切刀，三携时按 4，全装备时按 7。鼠标侧键 5 也可切换。"
    if app.pad_mode:comment="轻按 Y 切换装备    /    长按 Y 切换潮刃"
    if not app.world:
        var dance=button_area("far.recital",right-213.,h+177.,213.,59.)
        rect(right-213.,h+177.,213.,59.,LINEN if dance else tint(EDGE,.128))
        write("燕回   /   试演",right-106.,h+215.,22,GLASS if dance else EDGE,cn_bold,1)
    bookend(true,comment)


func blade_icon(pos,s,ink):
    var e=Vector2(-.337,-.941)
    var n=e.orthogonal()
    disk(pos.x,pos.y,6.*s,ink,2.4*s)
    var tip=pos+e*37.*s
    for k in [-1.,1.]:
        var a=pos+(e*9.+n*9.1*k)*s
        draw_line(a,tip,ink,2.32*s,true)
        draw_line(a,pos+(e*3.+n*4.*k)*s,ink,2.31*s,true)
        draw_line(a,pos+(n*13.*k-e*3.)*s,ink,2.43*s,true)
    draw_line(pos-e*6.*s,pos-e*21.*s,ink,4.*s,true)
    disk(pos.x-e.x*24.*s,pos.y-e.y*24.*s,4.*s,ink,2.14*s)


func tools_panel(p,w):
    var selected=p.selected
    var c=app.atlas.carry
    var n=c.count
    var x=W-64.
    var y=H-84.
    var tint0=Color(Gear.TONE[selected])
    var knife=p.wielding()
    var blade=p.rig.petrel
    var glowing=Color(blade.TINT[c.tone])
    var low=p.ammo[selected]<maxi(2,int(Gear.CAP[selected]*.2))
    var hue=SIGNAL if low or p.vent>0. else LINEN
    wash(shade_right,W-486.,H-195.,486.,195.,tint(GLASS,.47))
    if knife:
        blade_icon(Vector2(x-253.,y-21.),1.18,glowing)
        write("潮刃",x-141.,y-17.,36,MILK,SKY_INK,2,true)
        write("PETREL",x-140.,y+6.,18,glowing,Tall,2,true)
        var mode="回旋" if blade.mode==3 else ("连挥" if blade.mode>=0 else ("检视" if blade.state=="flourish" else "飞燕"))
        write(mode,x,y-10.,26,LINEN,cn_bold,2,true)
        for j in 3:
            rect(x-291.+j*99.,y+15.,93.,4.,glowing if blade.mode==3 or (blade.chain>=j and blade.chain>=0) else tint(MILK,.48))
        write("RT   连挥      LT   回旋" if app.pad_mode else "左键   连挥      右键   回旋",x,y-87.,18,glowing,cn_bold,2,true)
    else:
        write(Gear.TITLE[selected],x-178.,y-19.,30,MILK,cn_bold,2,true)
        write(Gear.CODE[selected],x-179.,y+4.,17,tint0,Tall,2,true)
        write("%02d"%p.ammo[selected] if p.surge<=.0 else "∞",x-75.,y+2.,69,hue,Display if p.surge<=.0 else cn_bold,2,true)
        stroke(x-64.,y-3.,x-54.,y-42.,tint(MILK,.83),1.9)
        write("%02d"%Gear.CAP[selected],x,y,34,tint(MILK,.92),Tall,2,true)
        var line_w=293.
        rect(x-line_w,y+11.,line_w,5.,tint(BLACK,.72))
        rect(x-line_w,y+11.,line_w*(p.ammo[selected]/float(Gear.CAP[selected]) if p.vent<=.0 else 1.-p.vent),5.,tint0 if p.vent<=.0 else SIGNAL)
        if p.vent>.0:write("换能中",x,y-72.,22,FIREFLY,cn_bold,2,true)
    var start=x-302.
    for j in n:
        var pos=start+j*32.
        var pick=c.slots[j]==selected and not knife
        rect(pos-12.,y+31.,26.,26.,tint0 if pick else tint(GLASS,.59))
        write(str(j+1),pos+1.,y+51.,20,GLASS if pick else MILK,Tall,1)
    write("Y" if app.pad_mode else app.bindings.label(KEY_TAB),start-23.,y+51.,17,MILK,cn_bold,2,true)
    var edge_key="长按 Y" if app.pad_mode else app.bindings.label(KEY_X)
    if w.session_type=="hub" and w.range_on:return
    write(edge_key+"    潮刃",x-4.,y+51.,18,glowing if knife else SALT,cn_bold,2,true)


func wedge(start,stop,lo,hi,color0):
    var shape=PackedVector2Array()
    var n=32
    for i in range(n+1):
        shape.append(center+Vector2.from_angle(lerpf(start,stop,i/float(n)))*hi)
    for i in range(n,-1,-1):
        shape.append(center+Vector2.from_angle(lerpf(start,stop,i/float(n)))*lo)
    draw_colored_polygon(shape,color0)


func cutout(id,pos,w,h,ink):
    var tex=DECALS[id]
    var tone=app.atlas.carry.tone if id==6 else app.atlas.colors[id]
    if tone>0:
        var key=id*8+tone
        if not painted.has(key):painted[key]=load("res://shore/pictures/wheel_item%d_%d.png"%[id,tone])
        if painted[key]:tex=painted[key]
    var dim=Vector2(tex.get_size())
    dim*=minf(w/dim.x,h/dim.y)
    draw_texture_rect(tex,Rect2(pos-dim*.5+Vector2(3.,7.),dim),false,tint(BLACK,.54))
    draw_texture_rect(tex,Rect2(pos-dim*.5,dim),false,ink)


func wheels():
    center.y-=19.
    var p=app.world.pilot
    var pack=app.atlas.carry
    var count=pack.ring_size(app)
    var index=clampi(selection if selection<count else pack.last_arc,0,count-1)
    var pick=pack.number(index)
    var knife=pick==6
    var active0=EDGE if knife else Color(Gear.TONE[pick])
    var grow=smoothstep(.0,.142,app.page_time)
    var radius=lerpf(319.,337.,grow)
    var outer=radius+85.
    var inner=radius-107.
    var opacity=.891 if count>=6 else .847
    wash(vignette,0.,0.,W,H,tint(BLACK,.86))
    rect(.0,.0,W,H,tint(GLASS,.651*grow))
    disk(center.x,center.y,inner-15.,tint(GLASS,.908))
    disk(center.x,center.y,inner-17.,tint(active0,.429),1.71)
    disk(center.x,center.y,inner-23.,tint(active0,.152),1.)
    for j in range(count):
        var i=pack.number(j)
        var a=pack.angle_for(j,count)
        var angle=PI/count-.017
        var dir=Vector2.from_angle(a)
        var pt=center+dir*(radius-9.)
        var x=pt.x
        var y=pt.y
        var edge=i==6
        var here=button_area("far.petrel" if edge else "far.slot."+str(i),x-99.,y-60.,198.,120.)
        var equipped=(p.wielding() and edge) or (not p.wielding() and p.selected==i)
        var c=EDGE if edge else Color(Gear.TONE[i])
        wedge(a-angle,a+angle,inner,outer,tint(GLASS,opacity))
        if here:wedge(a-angle,a+angle,inner,outer,tint(c,.178))
        arc(center.x,center.y,inner,a-angle,a+angle,c if here else tint(HAZE,.44),4.21 if here else 1.57)
        arc(center.x,center.y,outer,a-angle,a+angle,c if here else tint(HAZE,.36),6.31 if here else 2.)
        if equipped:diamond(center+dir*(outer+11.),7.3,c,true)
        if here:
            arc(center.x,center.y,outer+6.,a-.091,a+.091,c,3.)
            pt+=dir*4.37
        var ink=LINEN if here or equipped else Color("abbebb")
        cutout(i,Vector2(x,y-6.),163. if here else 147.,71. if i==3 else 66.,Color.WHITE if here or equipped else Color("e1edf0"))
        var key0=("Y" if app.pad_mode else app.bindings.label(KEY_X)) if edge else "0"+str(j+1)
        if j==0 or j==count-2:
            if count>5:pt.y+=3.
        write(key0,x-43.,pt.y+53.,18,c,cn_bold,2,true)
        write("潮刃" if edge else Gear.TITLE[i],x-6.,pt.y+54.,26,ink,SKY_INK if edge else cn_bold,1,true)
        write("◇" if edge else "%02d"%p.ammo[i],x+52.,pt.y+55.,24,c,cn_bold if edge else Tall,1,true)
    var code="PETREL" if knife else Gear.CODE[pick]
    write(code,center.x,center.y-130.,30,active0,Tall,1)
    cutout(pick,center+Vector2(.0,-31.),278.,129.,Color.WHITE)
    write("潮刃" if knife else Gear.TITLE[pick],center.x,center.y+107.,54,LINEN,SKY_INK if knife else Fonts.HEAVY,1)
    write("飞燕    /    常驻近战" if knife else Gear.CATEGORY[pick],center.x,center.y+148.,22,active0,cn,1)
    var caption0="右摇杆选择    /    A 确认" if app.pad_mode else "按住 "+app.bindings.label(KEY_TAB)+" 指向装备，松开切换"
    write(caption0,76.,89.,22,LINEN,cn_bold,0,true)
    write("双携" if pack.count==2 else "三携" if pack.count==3 else "全装备",76.,136.,21,active0,Fonts.HEAVY,0,true)
    center.y+=19.
    var caption="拾起一对发光的燕翼。按住连挥，也可以回旋一周。" if knife else Gear.LINE[pick]
    write(caption,center.x,H-87.,23,MILK,cn,1,true)
    if knife:
        write("RT   连挥     LT   回旋     长按 ↑   检视" if app.pad_mode else "左键   连挥     右键   回旋     "+app.bindings.label(KEY_I)+"   检视",center.x,H-38.,21,EDGE,cn_bold,1,true)
    else:
        write(("↑    " if app.pad_mode else app.bindings.label(KEY_V)+"    ")+Resonance.CAPTION[pick]+"    /    "+Resonance.DESC[pick],center.x,H-38.,21,Color(Gear.TONE[pick]),cn_bold,1,true)
    var equip=button_area("far.outfit",W-381.,38.,314.,84.)
    write("随身配置    ↗",W-84.,89.,23,FIREFLY if equip else LINEN,cn_bold,2,true)
