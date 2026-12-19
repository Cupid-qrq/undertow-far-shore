extends "res://shore/ui/fitting.gd"

const Piece=preload("res://shore/story/recital.gd")
const SONORA=Color("ff9b60")
const Chroma=[Color("7bfcff"),Color("ffbf5c"),Color("ff83aa")]
const PAPER=[Color("ffdfa6"),Color("87ffed"),Color("ff9f63")]


func _draw():
    if app and app.state in ["recital","coda"]:
        sync()
        if app.state=="coda":song_score(app.world)
        else:program()
        return
    super()


func simple_keys():
    if app.pad_mode:return ["RT","LT","Y"]
    return ["左键","右键",app.bindings.label(KEY_X)]


func wing_mark(pos,sz,col):
    for side in [-1.,1.]:
        var pts=PackedVector2Array()
        for a in [Vector2(0.,.016),Vector2(.44,-.281),Vector2(1.,-.42),Vector2(.547,-.169),Vector2(.188,.091),Vector2(.311,.437)]:
            pts.append(pos+Vector2(a.x*side,a.y)*sz)
        draw_colored_polygon(pts,col)
    diamond(pos+Vector2(0.,-.154*sz),.106*sz,col,true)


func program():
    var a=app.atlas.recital
    if selection<3 and selection>=0:a.index=selection
    var i=a.index
    var tones=PAPER[i]
    front(atlas_picture(Piece.PALETTES[i]),.976)
    wash(shade_left,.0,.0,W*.747,H,tint(GLASS,.816))
    wash(shade_down,0.,H*.5,W,H*.5,tint(BLACK,.671))
    var x=W*.066
    var y=H*.5-450.
    wing_mark(Vector2(x+23.,y+7.),27.,tones)
    spaced("P E T R E L    /    IN CONCERT",x+72.,y+14.,20,1.413,tones,Tall)
    write("燕回",x-7.,y+157.,144,LINEN,Fonts.BRUSH,0,true)
    write("潮刃试演",x+321.,y+128.,33,tones,Fonts.HEAVY,0,true)
    write("纸燕飞进光环时，按下环下方的按键。无需瞄准。",x,y+223.,23,MILK,cn,0,true)
    for k in 3:
        var bx=x+192.*k
        var cap=Chroma[k]
        keycap(simple_keys()[k],bx,y+263.,77.,39.,cap,true)
        write(Piece.NAMES[k],bx+92.,y+292.,23,MILK,cn_bold)
    var panel=636.
    for j in 3:
        var by=y+362.+j*93.
        var on0=button_area("far.meet."+str(j),x,by,panel,87.)
        var hi=on0 or a.index==j
        rect(x,by,panel,87.,LINEN if on0 else tint(GLASS,.684 if hi else .391))
        rect(x,by,4.,87.,PAPER[j] if not on0 else REDLEAD)
        var front0=GLASS if on0 else LINEN
        write("0"+str(j+1),x+21.,by+56.,33,front0,Display)
        write(Piece.PIECES[j],x+99.,by+55.,32,front0,Fonts.HEAVY)
        write(Piece.PLACES[j],x+421.,by+52.,20,front0,cn,2)
        write("%d   BPM"%Piece.TEMPOS[j],x+566.,by+53.,24,front0,Tall,2)
        if on0:chevron(Vector2(x+593.,by+43.),Vector2(9.,0.),REDLEAD,3.)
    var y0=y+658.
    var rehearse=button_area("far.sketch."+str(i),x,y0,panel,71.)
    var hue=GLASS if rehearse else tones
    rect(x,y0,panel,71.,LINEN if rehearse else tint(GLASS,.76))
    border(x,y0,panel,71.,tint(hue,.41))
    write("自由练习",x+29.,y0+46.,26,hue,cn_bold)
    write("随意走动    /    不计分",x+panel-33.,y0+45.,21,hue,cn,2)
    var by=y+789.
    write("判定偏移",x,by+33.,22,MILK,cn_bold)
    for j in 3:
        var bx=x+132.+j*136.
        var n=[-10,0,10][j]
        var on0=button_area("far.delay."+str(n),bx,by,123.,51.)
        rect(bx,by,123.,51.,tones if on0 else tint(GLASS,.677))
        write(["− 10","%+d ms"%a.delay,"+ 10"][j],bx+61.,by+34.,21,GLASS if on0 else tones,cn_bold,1)
    var end=W-x
    var side_y=y+527.
    if a.played[i]:
        spaced("PERSONAL BEST",end-236.,side_y+16.,22,2.741,tones,Tall)
        write("%06d"%a.best[i],end,side_y+132.,105,LINEN,Display,2,true)
        write("最长连击   %d      /      准确率   %.2f %%"%[a.chain[i],a.perfect[i]*.01],end,side_y+178.,24,MILK,cn,2,true)
    var pattern=Piece.STEPS[i]
    var dx=mini(11.,(end-panel-x-119.)/pattern.size())
    for j in pattern.size():
        var h0=pattern[j].length()-pattern[j].count(".")
        var now0=fposmod(time*Piece.TEMPOS[i]/240.,float(pattern.size()))
        var f=exp(-absf(now0-j)*.883)
        var v=(7.+h0*6.+21.*f+5.*sin(time*7.+j))
        var bx=end-(pattern.size()-j)*dx
        rect(bx,y+818.-v,dx*.713,v*1.01,tint(tones,.466+.527*f))
    write("%d 小节   /   %s   ·   %s"%[Piece.BARS[i],["舒缓","轻快","疾速"][i],Piece.PLACES[i]],end,y+861.,21,LINEN,cn_bold,2,true)
    bookend(true,"依次点按，连击可加分。觉得判定偏早时，可将偏移调高。选择中间的数字即可复位。")


func loading():
    if app.next_action!="far" or not app.atlas.performing:
        super()
        return
    var i=app.atlas.target
    front(atlas_picture(Piece.PALETTES[i]),.93)
    var x=W*.066
    var by=H*.54
    spaced("P E T R E L    /    SET %02d"%(i+1),x,by-147.,23,2.71,PAPER[i],Tall)
    write(Piece.PIECES[i],x-4.,by,111,LINEN,Fonts.BRUSH,0,true)
    write("燕回    /    %s       %d BPM"%[Piece.PLACES[i],Piece.TEMPOS[i]],x,by+83.,28,MILK,cn_bold,0,true)
    var right=W-x
    stroke(x,H-119.,right,H-119.,tint(LINEN,.441),2.)
    stroke(x,H-119.,x+(right-x)*app.load_progress,H-119.,PAPER[i],4.)
    write(app.load_text,x,H-156.,22,LINEN,cn_bold)
    write("%03d %%"%roundi(app.load_progress*100.),right,H-156.,25,PAPER[i],Fixed,2)


func song_score(w):
    var i=w.melodic
    var tone=PAPER[i]
    matte(.758)
    var x=W*.071
    var y=center.y-412.
    var right=W-x
    wing_mark(Vector2(x+28.,y+9.),31.,tone)
    spaced("P E T R E L    /    FINAL BAR",x+83.,y+17.,21,2.42,tone,Tall)
    write(Piece.PIECES[i],x-6.,y+159.,109,LINEN,Fonts.BRUSH)
    write("燕回    /    %s    ·    %s"%( [Piece.PLACES[i],"全连" if w.high==w.script0.size() else "演奏完毕"] ),x,y+223.,23,MILK,cn_bold)
    var old0=right-324.
    write(w.grade,right+2.,y+217.,244,tone,Display,2)
    write("%06d"%w.score,old0,y+157.,126,LINEN,Display,2)
    write("刷新纪录" if w.score>w.initial_mark else "最高纪录    %06d"%w.page.best[i],old0,y+215.,23,tone,cn_bold,2)
    stroke(x,y+309.,right,y+309.,tint(HAZE,.393))
    var items=[["准确率","%.2f %%"%(w.final_mark*.01)],["最长连击",w.high],["合拍",w.exact],["擦拍",w.near],["错过",w.missed],["多按",w.errors0]]
    for j in items.size():
        var q=x+(right-x)*j/float(items.size())
        write(items[j][0],q,y+378.,23,HAZE,cn_bold)
        write(str(items[j][1]),q,y+463.,67,Chroma[j-2] if j==2 or j==3 else LINEN,Tall)
    stroke(x,y+526.,right,y+526.,tint(HAZE,.393))
    large_row(x,y+577.,561.,82.,"restart","再演一次","REPLAY","",tone)
    large_row(x,y+669.,561.,82.,"far.return_score","更换曲目","PROGRAM","",tone)
    large_row(x,y+761.,561.,82.,"home","返回主菜单","MAIN MENU","",tone)
    write("燕过江面，水上还有一圈回音。",right,y+793.,37,LINEN,Fonts.PEN,2)
    bookend(false,"个人最高分和最长连击已保存在本地")


func pause_screen():
    if not app.atlas.in_song():
        super()
        return
    var w=app.world
    var x=W*.066
    var y=center.y-369.
    matte(.751)
    spaced("P E T R E L    /    PAUSE",x,y+6.,21,2.6,EDGE,Tall)
    write("燕回",x-8.,y+142.,116,LINEN,Fonts.BRUSH)
    write(("自由练习" if w.improv else Piece.PIECES[w.melodic])+"    ·    "+Piece.PLACES[w.melodic],x,y+219.,24,SALT,cn_bold)
    var labels0=[["resume","继续","RESUME"],["restart","从头开始","RESTART"],["far.return_score","更换曲目","PROGRAM"],["photo","摄影模式","PHOTO"],["settings","设置","OPTIONS"],["home","返回主菜单","MAIN MENU"]]
    for j in labels0.size():
        var item=labels0[j]
        large_row(x,y+276.+j*81.,532.,74.,item[0],item[1],item[2])
    bookend(false,"音乐与节拍会在继续时同步恢复")


func hud(w):
    if not app.atlas.in_song():
        super(w)
        return
    if app.hide_hud:return
    var x=57.
    var y=76.
    var right=W-x
    var mid=center.x
    var i=w.melodic
    var tone=PAPER[i]
    var beat=w.song_time/w.period
    var q=pow(maxf(.0,.5+.5*cos(TAU*beat)),5.)
    wash(shade_up,.0,.0,W,244.,tint(BLACK,.673))
    wash(shade_down,.0,H-177.,W,177.,tint(BLACK,.731))
    wing_mark(Vector2(x+24.,y-19.),26.+4.*q,tone)
    write("燕回",x+73.,y+1.,51,LINEN,Fonts.BRUSH,0,true)
    write("%s    /    %s"%[Piece.PLACES[i],"自由练习" if w.improv else Piece.PIECES[i]],x,y+49.,23,LINEN,cn_bold,0,true)
    if w.improv:
        tools_panel(w.pilot,w)
        write("换装    /    "+("方向键右" if app.pad_mode else app.bindings.label(KEY_TAB))+"       检视    /    "+("长按方向键上" if app.pad_mode else app.bindings.label(KEY_I)),x,H-68.,20,MILK,cn_bold,0,true)
        disk(center.x,center.y,3.,LINEN)
        return
    var span0=minf(W*.357,733.)
    stroke(mid-span0*.5,y-18.,mid+span0*.5,y-18.,tint(MILK,.393),3.)
    var place=mid-span0*.5+span0*clampf(w.song_time/w.song_end,.0,1.)
    stroke(mid-span0*.5,y-18.,place,y-18.,tone,4.)
    diamond(Vector2(place,y-18.),7.+2.041*q,tone,true)
    for k in 4:
        var fill=k==posmod(floori(beat),4)
        diamond(Vector2(mid+(k-1.5)*26.,y+12.),6.+q if fill else 3.24,tone if fill else tint(LINEN,.696),true)
    write("%06d"%w.score,right,y+9.,63,LINEN,Display,2,true)
    write("连击   %03d"%w.in_line,right,y+51.,24,tone,cn_bold,2,true)
    if beat<6.5:
        var next=maxi(1,ceili((8.-beat)*.5))
        var hint="光环重合时点按" if beat<4. else "准备"
        slant(mid-161.,H*.195-40.,312.,62.,tint(GLASS,.743),13.)
        write(hint,mid,H*.195,31,LINEN,cn_bold,1,true)
        if beat>=3.8:write(str(ceili(8.-beat)),mid,H*.287,64,tone,Display,1,true)
    if w.message_left>.0:
        var p=smoothstep(.0,.086,w.message_left)
        var hue=HAZE if w.quality==0 else (FIREFLY if w.quality==1 else EDGE)
        var cy=H*.729+w.message_left*23.
        slant(mid-105.,cy-53.,198.,69.,tint(GLASS,.846*p),15.)
        write(w.sign0,mid-26.,cy,52,tint(hue,p),Fonts.BRUSH,1,true)
        if w.quality>0:write("%+d"%w.delta_ms,mid+61.,cy-8.,22,tint(LINEN,p),Fixed,1,true)
        else:diamond(Vector2(mid+64.,cy-17.),6.,hue,true)
    var keys=simple_keys()
    var c=w.pilot.camera
    for k in 3:
        var point=w.flock.perch(k)
        var loc=c.unproject_position(point)
        var r=loc.distance_to(c.unproject_position(point+Vector3.UP*.465))
        var color0=Chroma[k]
        var next=4.
        for j in range(w.cursor,mini(w.cursor+12,w.script0.size())):
            if w.script0[j].key==k:
                next=w.script0[j].at-w.song_time
                break
        var shine=1.-smoothstep(.0,.886,absf(next))
        var active0=absf(next)<w.WINDOWS[i]
        var base=loc.y+r+28.
        if next>.236:disk(loc.x,loc.y,r-5.,tint(GLASS,.239*smoothstep(.236,.817,next)))
        disk(loc.x,loc.y,r+1.7,tint(GLASS,.822),6.17)
        disk(loc.x,loc.y,r,tint(color0,.64),2.1)
        if next<1.22:
            var radius=r*(1.+.563*clampf(next/1.22,.0,1.))
            disk(loc.x,loc.y,radius,tint(color0,.367+.571*shine),3.66+shine*2.4)
            arc(loc.x,loc.y,r+7.,-PI*.5,-PI*.5+TAU*clampf(1.-next/1.22,.0,1.),color0,3.3)
        rect(loc.x-46.,base-5.,92.,41.,color0 if active0 else tint(GLASS,.89))
        write(keys[k],loc.x,base+24.,22,GLASS if active0 else color0,cn_bold,1)
    var spread=216.
    for j in range(3):
        var k=[0,2,1][j]
        var bx=mid+(j-1)*spread
        var hi=w.last_lane==k and w.message_left>.0 and w.quality>0
        diamond(Vector2(bx-66.,H-67.),6.84,Chroma[k],hi)
        write(keys[k]+"    "+Piece.NAMES[k],bx+15.,H-59.,22,Chroma[k] if hi else LINEN,cn_bold,1,true)
    write("%03d  BPM"%Piece.TEMPOS[i],x,H-56.,27,tone,Tall,0,true)
    write("暂停   START" if app.pad_mode else app.bindings.label(KEY_T)+"   重来",right,H-57.,21,LINEN,cn,2,true)
