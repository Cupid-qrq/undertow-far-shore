extends "res://src/interface.gd"

const Book=preload("res://shore/story/logbook.gd")
const SpeechPrint=preload("res://shore/audio/preview.gd")
const Gear=preload("res://shore/crew/equipment.gd")
const GLASS=Color("071318")
const LINEN=Color("fff5dc")
const SIGNAL=Color("ff8548")
const SEAFOAM=Color("73f9e3")
const FIREFLY=Color("ffcd77")
const TAU_HALF=PI*.5
const Resonance=preload("res://shore/crew/resonance.gd")
var tracking=Vector2.ZERO
var blink=.0
var alignment=0

func hud(w):
    if not w.expedition:
        super(w)
        return
    var p=w.pilot
    var c=p.camera
    if w.chapter_ended:
        var a=smoothstep(.0,1.21,w.chapter_complete)
        rect(0,0,W,94.*a,BLACK)
        rect(0,H-94.*a,W,94.*a,BLACK)
        subtitles_shore(w,H-84.)
        if w.chapter_complete>.77 and w.exit_time-w.chapter_complete>1.12:
            write("A   继续" if app.pad_mode else app.bindings.label(KEY_E)+"   继续",W-161.,H-43.,22,tint(LINEN,a*.81),cn)
        rect(0,0,W,H,tint(BLACK,w.veil))
        return
    if app.hide_hud:return
    if w.task.get("kind","")=="reel":
        var f=smoothstep(.0,.63,w.elapsed_task)*(1.-smoothstep(w.task.duration-.718,w.task.duration,w.elapsed_task))
        rect(0,0,W,100.*f,BLACK)
        rect(0,H-100.*f,W,100.*f,BLACK)
        subtitles_shore(w,H-83.)
        if w.elapsed_task>1.15:
            write("A   继续" if app.pad_mode else app.bindings.label(KEY_E)+"   继续",W-161.,H-43.,22,tint(LINEN,f*.79),cn)
        return
    var focus_view=p.selected==2 and p.rig.aim>=.675
    var safe=w.foes.is_empty() and w.events.is_empty()
    var reveal=smoothstep(.05,.73,app.page_time)
    effects(w,p)
    if focus_view:scope(w,p)
    else:
        wash(shade_up,.0,.0,W,H*.219,tint(GLASS,.36))
        wash(shade_down,.0,H*.739,W,H*.261,tint(GLASS,.418))
        if p.rig.glance<.66:
            mission_tracker(w)
            if w.boss_unit:guardian_bar(w)
            else:headings(w,c)
            health_panel(p,w)
            tools_panel(p,w)
            skills_panel(p,w)
            side_status(w)
            markers(w,c)
    world_events(w,c,focus_view)
    if p.rig.glance<.62:
        center_graph(w,p,focus_view)
        if w.prompt and not focus_view:
            var prompt_w=cn.get_string_size(w.prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+103.
            var x=center.x-prompt_w*.5
            var y=center.y+108.
            rect(x,y,prompt_w,53.,tint(GLASS,.877))
            rect(x,y,3.,53.,FIREFLY)
            keycap("X" if app.pad_mode else app.bindings.label(KEY_E),x+15.,y+10.,37.,33.,LINEN,true)
            write(w.prompt,x+68.,y+35.,23,LINEN,cn_bold)
        if w.toast_timer>.0 and w.prompt=="" and not focus_view:
            var txt=w.toast
            var width=cn.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+57.
            var top=H-313.
            var opacity=smoothstep(.0,.27,w.toast_timer)
            rect(center.x-width*.5,top,width,42.,tint(BLACK,.687*opacity))
            write(txt,center.x,top+31.,22,tint(MILK,opacity),cn,1,true)
    if p.rig.glance<.59 and not p.wielding():power_readout(w,p,focus_view)
    if w.journal_timer>.0:memory_banner(w)
    if w.task.kind=="gates":rail_guard(w)
    if w.current_zone==4 and not focus_view:cold_meter(w)
    if w.task.kind=="align":radio_scope(w)
    subtitles_shore(w)
    if w.session_type=="campaign" and w.camp==0 and w.chapter_timer>1.47 and w.focus==0 and safe:chapter_card(w)
    if reveal<1.:rect(0,0,W,H,tint(BLACK,1.-reveal))


func cold_meter(w):
    var v=w.warmth*.01
    var color=FIREFLY if w.warming else (SEAFOAM if v>.38 else Color("ff7047"))
    if v<.291:
        wash(vignette,.0,.0,W,H,tint(Color("5bcdff"),.56*(1.-v/.291)))
    var x=65.
    var y=H-224.
    if w.pilot.position.z< -217. and v>.97:return
    var label0=("回温中" if v<.99 else "供暖区") if w.warming else ("低温" if v<.26 else "保温")
    var beacon="  ·  %d m"%roundi(w.heat_range) if not w.warming and w.heat_range<120. else ""
    rect(x-16.,y-34.,301.,57.,tint(GLASS,.77))
    var center0=Vector2(x+12.,y-8.)
    for j in range(6):
        var axis=Vector2.from_angle(j*TAU/6.-PI*.5)
        draw_line(center0,center0+axis*14.,color,2.1,true)
        for s in [-1.,1.]:draw_line(center0+axis*7.,center0+axis*7.+axis.rotated(s*.74)*6.7,color,1.76,true)
    write(label0+beacon,x+41.,y-2.,19,color,cn_bold)
    write("%03d"%roundi(w.warmth),x+228.,y-2.,22,LINEN,cn_bold)
    rect(x+41.,y+9.,225.,4.,tint(MILK,.23))
    rect(x+41.,y+9.,225.*v,4.,color)


func radio_scope(w):
    var s=w.action_state
    if s.target<0:return
    var q=center+Vector2(.0,158.)
    var width=674.
    var start=q.x-width*.5
    var code=["北斗    /    72.8","参宿    /    87.3","长庚    /    96.1"][s.target]
    var top=q.y-94.
    rect(start-24.,top,width+48.,164.,tint(GLASS,.931))
    rect(start-24.,top,4.,164.,FIREFLY)
    write("频 段      "+code+"  MHz",start,top+36.,22,LINEN,cn_bold)
    var action="锁定信号" if s.tries<3 else "辅助锁定"
    keycap("X" if app.pad_mode else app.bindings.label(KEY_E),start+width-166.,top+13.,37.,31.,FIREFLY,true)
    write(action,start+width-113.,top+36.,22,FIREFLY,cn_bold)
    var y=q.y+4.
    for i in 113:
        var k=i/112.
        var a=exp(-absf(k-s.mark)*9.71)
        var h=3.+(6.+a*23.)*(.5+.5*absf(sin(time*4.+k*74.)*cos(time*6.71+k*162.)))
        rect(start+k*width-1.,y-h,2.76,h*2.,tint(SEAFOAM,.49+.37*a))
    var target=start+s.mark*width
    var lo=clampf(s.mark-s.radius,.0,1.)
    var hi=clampf(s.mark+s.radius,.0,1.)
    var ink=FIREFLY
    rect(start+lo*width,y-37.,(hi-lo)*width,74.,tint(ink,.32+.2*float(s.tone)))
    for x in [start+lo*width,start+hi*width]:
        rect(x-1.5,y-37.,3.,74.,ink)
    var cursor=start+s.cursor*width
    var tone=Color("ff5b35") if s.bad>0. else (SEAFOAM if s.tone else MILK)
    rect(cursor-2.,y-41.,4.,82.,tone)
    diamond(Vector2(cursor,y-41.),7.13,tone,true)
    diamond(Vector2(cursor,y+41.),7.13,tone,true)
    if s.bad>.0:write("偏离频段    ·    再试一次",center.x,top-17.,22,tint(tone,smoothstep(.0,.21,s.bad)),cn_bold,1,true)


func rail_guard(w):
    var state=w.action_state
    var q=center+Vector2(.0,-H*.259)
    if state.next<3 and state.distance<31.:
        var mag=w.site.line_gates[state.next].low
        var hue=FIREFLY if mag else Color("ff7372")
        var tag=("A    起跳" if app.pad_mode else app.bindings.label(KEY_SPACE)+"    起跳") if mag else ("B    下蹲" if app.pad_mode else app.bindings.label(KEY_CTRL)+"    下蹲")
        var ratio=clampf(1.-state.distance/31.,.0,1.)
        rect(q.x-132.,q.y-47.,264.,73.,tint(GLASS,.875))
        rect(q.x-132.,q.y+23.,264.*ratio,5.,hue)
        var w0=cn_bold.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,32).x
        write(tag,q.x-w0*.5,q.y+3.,32,hue,cn_bold)
    elif state.safe>.0 or state.blocked>.0:
        var m=state.safe>.0
        var a=clampf(maxf(state.safe,state.blocked)*3.,.0,1.)
        write("通过  +90" if m else "碰撞",q.x-42.,q.y,25,tint(SEAFOAM if m else Color("ff7559"),a),cn_bold,0,true)


func effects(w,p):
    wash(vignette,.0,.0,W,H,tint(BLACK,.325))
    if w.hurt_flash>.0:wash(vignette,.0,.0,W,H,tint(Color("ff3116"),w.hurt_flash*(.29+.64*app.config.flash)))
    if p.health<32.:
        wash(vignette,.0,.0,W,H,tint(RED,.22+.118*sin(time*6.18)*app.config.flash))
    if w.healed>.0 or w.surge_flash>.0:
        wash(vignette,.0,.0,W,H,tint(SEAFOAM,maxf(w.healed,w.surge_flash)*.82*app.config.flash))
    var extra=maxf(p.dash/.174,p.phase_shift)
    if p.surge>.0:
        wash(vignette,.0,.0,W,H,tint(TEAL,.311+.084*sin(time*4.17)))
        var ratio=minf(1.,p.surge/(7.75 if w.session_type=="patrol" and 8 in w.upgrades else (7.15 if w.bonus.has("long_tide") else 5.75)))
        var width=372.
        var x=center.x-width*.5
        rect(x,H-156,width,3.,tint(GLASS,.7))
        rect(x+width*(1.-ratio)*.5,H-156,width*ratio,4.,SEAFOAM)
        write("逆  潮     %.1f"%p.surge,center.x,H-171,21,SEAFOAM,cn_bold,1,true)
        extra=maxf(extra,.236)
    if extra>.0 and app.config.motion>.03 and app.config.flash>.11:
        for i in 37:
            var v=Vector2.from_angle(i*1.943)*center
            var length=.585+fposmod(time*3.87+i*1.832,.527)
            draw_line(center+v*length,center+v*(length+.279),tint(MILK,extra*.33*app.config.motion),1.6,true)
    if w.reflect_timer>.0:
        disk(center.x,center.y,123.+w.reflect_timer*61.,tint(SEAFOAM,w.reflect_timer*.71),2.41)


func chapter_card(w):
    var in_time=5.1-w.chapter_timer
    var alpha=smoothstep(.28,.86,in_time)*(1.-smoothstep(2.28,3.38,in_time))
    if alpha<.002:return
    var id=w.current_zone
    var y=center.y-174.+(1.-alpha)*15.
    var c=tint(LINEN,alpha)
    write("第 %02d 章    /    %s"%[id+1,Book.NAMES[id]],center.x,y-51,21,c,cn_bold,1,true)
    write(Book.TITLES[id],center.x,y+21.,69,c,preload("res://shore/world/letterpress.gd").CHAPTER[id],1,true)
    stroke(center.x-57.,y+46.,center.x+57.,y+46.,tint(SIGNAL,alpha),4.)


func mission_tracker(w):
    var x=57.
    var y=63.
    var id=w.current_zone
    var t=w.task
    wash(shade_up,0,0,578.,224.,tint(GLASS,.21))
    var pulse=smoothstep(.0,.8,w.objective_pulse)
    diamond(Vector2(x+12.,y-7.),12.,SIGNAL,false,2.61)
    diamond(Vector2(x+12.,y-7.),4.71,LINEN,true)
    if pulse>.01:diamond(Vector2(x+12.,y-7.),26.-pulse*9.,tint(FIREFLY,pulse),false,2.04)
    write("0%d   /   %s"%( [id+1,Book.NAMES[id]] ),x+41.,y,21,LINEN,cn_bold,0,true)
    var shift=cn_bold.get_string_size(Book.NAMES[id],HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+139.
    if t.kind=="fight":
        var left=w.foes.size()+w.events.size()
        var msg="第 %d / %d 批    ·    剩余 %02d"%[w.wave_index,t.waves.size(),left]
        if w.wave_complete>.0:msg="区域安全" if not left else "下一批机体接近"
        write(msg,x+shift,y,19,FIREFLY,cn,0,true)
    else:
        write(w.station_name,x+shift,y,19,tint(LINEN,.876),cn,0,true)
    write(w.objective,x,y+47.,31,MILK,cn_bold,0,true)
    if w.subgoal!="":
        var note=w.subgoal
        if app.pad_mode:note=pad_text(note)
        else:note=app.bindings.caption(note)
        write(note,x,y+82.,20,tint(MILK,.935),cn,0,true)


func pad_text(s):
    return s.replace("按住 W","左摇杆").replace("SHIFT","LB").replace("空格","A").replace("右键","LT").replace("1 至 6","Y").replace("I 检视","↑ 检视").replace("按 F","按 RB").replace("Q 释放","RS 释放").replace("按 G 或鼠标中键","按 LS").replace("按 V","按 ↑").replace("按 E","按 X").replace("左键","RT")


func headings(w,c):
    var yaw=rad_to_deg(-w.pilot.yaw)
    var labels=["N","NE","E","SE","S","SW","W","NW"]
    for step in range(-10,11):
        var value=roundf(yaw/5.)*5.+step*5.
        var f=(value-yaw)/50.
        if absf(f)>1.:continue
        var a=.91*(1.-smoothstep(.55,1.,absf(f)))
        var x=center.x+f*262.
        var major=posmod(int(value),45)==0
        var secondary=posmod(int(value),15)==0
        var length=14. if major else (9. if secondary else 4.)
        rect(x-1.,64.-length,2.,length,tint(GLASS,a*.75))
        rect(x,63.-length,1.52,length,tint(MILK,a))
        if major:
            write(labels[posmod(roundi(value/45.),8)],x,42.,19,tint(MILK,a),Tall,1,true)
    draw_colored_polygon(PackedVector2Array([Vector2(center.x-5.,75.),Vector2(center.x+5.,75.),Vector2(center.x,66.)]),SIGNAL)
    for d in w.foes:
        if not d.active or d.gone:continue
        var v=c.to_local(d.position)
        var f=clampf(rad_to_deg(atan2(v.x,-v.z))/50.,-1.,1.)
        diamond(Vector2(center.x+f*262.,69.),5.07,RED,true)


func guardian_bar(w):
    var b=w.boss_unit
    var x=center.x-258.
    var y=64.
    var color=SEAFOAM if b.shielded else SIGNAL
    write(b.title,x,y,28,MILK,cn_bold,0,true)
    write("0%d  /  03"%(b.phase+1),x+114.,y-2.,19,tint(LINEN,.9),Fixed,0,true)
    if b.shielded:write("屏障",x+368.,y-1.,21,SEAFOAM,cn_bold,0,true)
    write("%d%%"%ceili(b.hp/b.cap*100.),x+518.,y,24,MILK,Fixed,2,true)
    rect(x-2,y+13,520,12,tint(BLACK,.8))
    rect(x,y+15,516*b.hp/b.cap,8,color)
    for u in [.287,.63]:rect(x+516*u-1.6,y+12,3.2,14,MILK)


func health_panel(p,w):
    var x=63.
    var y=H-76.
    var low=p.health<36.
    var pulse=.86+.14*sin(time*7.) if low else 1.
    wash(shade_left,.0,H-152.,481.,151.,tint(BLACK,.22))
    var c=tint(RED if low else MILK,pulse)
    rect(x,y-23.,23.,7.,c)
    rect(x+8.,y-31.,7.,23.,c)
    write(str(ceili(p.health)),x+38.,y+1.,56,c,Display,0,true)
    var start=x+130.
    var span=224.
    rect(start-1.,y-33.,span+2.,30.,tint(BLACK,.61))
    rect(start,y-31.,span*p.shield/p.shield_cap,10.,SEAFOAM)
    rect(start,y-16.,span*p.health/p.health_cap,11.,c)
    for i in range(1,10):
        rect(start+span*.1*i-1.,y-18.,2.,14.,tint(BLACK,.65))
    write("%02d"%ceili(p.shield),start+span,y-43,21,SEAFOAM,Fixed,2,true)
    for j in 2:
        var portion=1. if j<p.dash_count else 0.
        if j==p.dash_count:portion=clampf(1.-p.dash_cd/p.DASH_RESET,.0,1.)
        slant(x+4.+j*47.,y+17.,41.,6.,tint(BLACK,.85))
        if portion>.0:slant(x+4.+j*47.,y+17.,41.*portion,6.,TEAL)
    write("LB" if app.pad_mode else app.bindings.label(KEY_SHIFT),x+109.,y+27.,16,MILK,cn_bold,0,true)
    if w.companion_on:
        var d=w.follower
        var ready=d.ready_in<=.0
        var qx=x+210.
        var qy=y+23.
        var h=SEAFOAM if ready else MUTE
        if d.pulse>.0:
            disk(center.x,center.y,189.+fposmod(5.3-d.pulse,1.18)*H*.61,tint(TEAL,d.pulse*.071),2.27)
        disk(qx,qy,12.,tint(GLASS,.6))
        arc(qx,qy,12.,-PI*.5,-PI*.5+TAU*clampf(1.-d.ready_in/d.COOLDOWN,.001,1.),h,2.31)
        disk(qx,qy,3.,h)
        write(("↓" if app.pad_mode else app.bindings.label(KEY_T))+"  探测",qx+22.,qy+6.,17,h,cn_bold,0,true)
    if w.save_banner>.0:
        var a=smoothstep(.0,.34,w.save_banner)
        var q=Vector2(x+6.,y-88.)
        arc(q.x,q.y,9.,time*4.,time*4.+PI*1.53,tint(SEAFOAM,a),2.)
        write("检查点已保存",x+31.,y-82.,17,tint(LINEN,a),cn,0,true)


func tools_panel(p,w):
    var i=p.selected
    var x=W-64.
    var y=H-84.
    var tint0=Color(Gear.TONE[i])
    var low=p.ammo[i]<maxi(2,int(Gear.CAP[i]*.2))
    var c=SIGNAL if low or p.vent>0. else LINEN
    wash(shade_right,W-451.,H-167.,451.,166.,tint(GLASS,.37))
    write(Gear.TITLE[i],x-178.,y-19.,30,MILK,cn_bold,2,true)
    write(Gear.CODE[i],x-179.,y+4.,17,tint0,Tall,2,true)
    write("%02d"%p.ammo[i] if p.surge<=.0 else "∞",x-75.,y+2.,69,c,Display if p.surge<=.0 else cn_bold,2,true)
    stroke(x-64.,y-3.,x-54.,y-42.,tint(MILK,.83),1.9)
    write("%02d"%Gear.CAP[i],x,y,34,tint(MILK,.92),Tall,2,true)
    var line_w=293.
    rect(x-line_w,y+11.,line_w,5.,tint(BLACK,.72))
    rect(x-line_w,y+11.,line_w*(p.ammo[i]/float(Gear.CAP[i]) if p.vent<=.0 else 1.-p.vent),5.,tint0 if p.vent<=.0 else SIGNAL)
    if p.vent>.0:
        write("换能中",x,y-72.,22,FIREFLY,cn_bold,2,true)
    else:
        for j in 6:
            var q=x-19.-(5-j)*38.
            rect(q-12.,y+31.,27.,26.,tint(GLASS,.58) if j!=i else tint0)
            write(str(j+1),q+1.,y+51.,20,GLASS if j==i else MILK,Tall,1)
        write("Y" if app.pad_mode else app.bindings.label(KEY_TAB),x-245.,y+51.,17,MILK,cn_bold,2,true)


func glyph(id,q,size,c):
    var x=q.x
    var y=q.y
    var u=size
    if id==0:
        for n in [-1.,1.]:
            var d=Vector2(n,0.)
            var a=q+d*u
            var b=q+d*u*.23
            draw_polyline(PackedVector2Array([a+Vector2(0,-u*.61),b,a+Vector2(0,u*.61)]),c,2.44,true)
        stroke(x,y-u,x,y+u,c,2.8)
    elif id==1:
        compass_symbol(q,u,c)
    else:
        var a=q+Vector2(-.28,.28)*u
        arc(a.x,a.y,u*.74,-PI*.31,PI*1.38,c,2.59)
        stroke(a.x+.61*u,a.y+.45*u,x+u,y-.97*u,c,2.68)
        stroke(x+.321*u,y-.97*u,x+u,y-.97*u,c,2.4)
        stroke(x+u,y-.97*u,x+u,y-.29*u,c,2.4)


func power_readout(w,p,scope0):
    var f=w.resonator
    var active=f.mode>=0
    var n=f.mode if active else p.selected
    var c=Color(Gear.TONE[n])
    if f.mode==2:
        var cam=p.camera
        for enemy in w.foes:
            if not enemy.active or enemy.shielded or enemy.gone:continue
            var q=enemy.eye_pos()
            if cam.is_position_behind(q) or not w.trace(cam.global_position,q).is_empty():continue
            var a=cam.unproject_position(q)
            if not Rect2(61.,131.,W-122.,H-285.).has_point(a):continue
            if scope0 and a.distance_to(center)>H*.319:continue
            var r=16.6+sin(time*4.21)*3.14
            arc(a.x,a.y,r,time*1.71,time*1.71+1.71*PI,c,2.47)
            diamond(a,7.61,c,false,1.77)
    if scope0:
        if f.mode==2:write("星图  /  %d"%f.star_count,center.x,center.y+168.,24,c,cn_bold,1,true)
        return
    var right=W-65.
    var top=H-218.
    var lever=right-190.
    var full=not active and f.cooldown<=.0
    if full or active:
        var title=Resonance.CAPTION[n]
        var field=title+("    %.1f"%f.left if active else "    就绪")
        var width=cn_bold.get_string_size(field,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+88.
        lever=right-width
        rect(lever,top,width,47.,tint(GLASS,.672))
        if not active:keycap("↑" if app.pad_mode else app.bindings.label(KEY_V),lever+8.,top+8.,39.,30.,c,true)
        else:diamond(Vector2(lever+26.,top+22.),7.,c,true)
        write(field,right-17.,top+31.,20,c,cn_bold,2,true)
    else:
        rect(lever,top,190.,47.,tint(GLASS,.519))
        write("共鸣    %.1f  s"%f.cooldown,right-15.,top+31.,19,MILK,cn,2,true)
    var bar_w=right-lever
    rect(lever,top+45.,bar_w,3.,tint(MILK,.273))
    rect(lever,top+45.,bar_w*f.fraction(),3.,c)
    if f.release_timer>.0 and active and w.toast_timer<=.0 and w.journal_timer<=.0:
        var fade=clampf(minf(f.age*7.21,f.release_timer*2.69),.0,1.)
        write("共 鸣    /    "+Resonance.CAPTION[n],center.x,H-257.,23,tint(c,fade),cn_bold,1,true)


func skills_panel(p,w):
    var readies=[1.-w.parry_cd/(1.625 if w.session_type=="patrol" and 14 in w.upgrades else 3.25),p.charge/100.,1.-p.hook_cooldown/(3.19 if w.session_type=="dive" else 1.35)]
    var keys=["RB","RS","LS"] if app.pad_mode else [app.bindings.label(KEY_F),app.bindings.label(KEY_Q),app.bindings.label(KEY_G)]
    for j in 3:
        var center_skill=Vector2(568.+(j-1)*94.,H-93.)
        var value=clampf(readies[j],.0,1.)
        var r=38. if j==1 else 27.
        var lit=value>.996
        var color=(FIREFLY if j==1 else SEAFOAM) if lit else tint(MILK,.87)
        disk(center_skill.x,center_skill.y,r+1.71,tint(GLASS,.56))
        disk(center_skill.x,center_skill.y,r,tint(MILK,.27),2.)
        if value>.0:arc(center_skill.x,center_skill.y,r,-PI*.5,-PI*.5+TAU*value,color,3.)
        if j==1 and not lit:write("%02d"%roundi(p.charge),center_skill.x,center_skill.y+12.,34,MILK,Display,1)
        else:glyph(j,center_skill,r*.51,tint(color,1. if lit else .54))
        if lit and j==1:disk(center_skill.x,center_skill.y,r+4.+fposmod(time*9.,7.),tint(FIREFLY,.65*(1.-fposmod(time*9.,7.)/7.)),2.)
        write(keys[j],center_skill.x,H-40.,18 if keys[j].length()>2 else 20,color,cn_bold,1,true)


func side_status(w):
    var x=W-63.
    write("%06d"%w.score,x,74.,39,LINEN,Display,2,true)
    if w.session_type=="patrol":
        write(w.Bureau.THREATS[w.anomaly]+"    /    "+clock(w.seconds),x,107.,18,FIREFLY,cn_bold,2,true)
    else:
        for j in 3:diamond(Vector2(x-8.-j*22.,99.),6.3,FIREFLY if app.atlas.has_memory(w.current_zone*3+2-j) else tint(LINEN,.75),app.atlas.has_memory(w.current_zone*3+2-j),1.7)
    if w.streak>1 and w.streak_time>.0:
        write("×%02d"%w.streak,x-119.,70.,29,FIREFLY,Display,2,true)
        rect(x-143.,81.,38.*w.streak_time/4.25,3.,FIREFLY)
    var i=0
    for f in w.killfeed:
        var opacity=smoothstep(.0,.32,f[3])*(1.-i*.164)
        var s=f[0]+("    +%d"%f[1])
        write(s,x,141.+i*31.,20,tint(FIREFLY if f[2] else MILK,opacity),cn_bold,2,true)
        i+=1
        if i>=3:break


func markers(w,c):
    var avoid=[
        Rect2(0.,0.,516.,177.),Rect2(W-280.,0.,280.,236.),
        Rect2(center.x-83.,center.y-73.,166.,166.),
        Rect2(center.x-302.,.0,604.,111.),
    ]
    if w.prompt!="":avoid.append(Rect2(center.x-227.,center.y+81.,454.,111.))
    if w.toast_timer>.0:avoid.append(Rect2(center.x-313.,H-318.,626.,89.))
    if w.camp==0 and w.chapter_timer>1.47 and w.focus==0:
        avoid.append(Rect2(center.x-288.,center.y-299.,576.,197.))
    for h in w.site.anchors:
        var distance=h.p.distance_to(c.global_position)
        if c.is_position_behind(h.p) or distance>47.:continue
        var point=c.unproject_position(h.p)
        if not point.is_finite() or not Rect2(-33.,-33.,W+66.,H+66.).has_point(point):continue
        var active=w.pilot.hook_target.get("p",Vector3.INF)==h.p and w.pilot.cord.is_empty() and w.pilot.hook_cooldown<=.0
        var color=SEAFOAM if active else FIREFLY
        if active:
            disk(point.x,point.y,25.,tint(GLASS,.41),5.)
            for j in 4:
                var a=j*PI*.5+time
                arc(point.x,point.y,25.,a,a+1.,color,3.)
            if w.task.kind!="hook":
                keycap("LS" if app.pad_mode else app.bindings.label(KEY_G),point.x-18.,point.y+38.,36.,28.,SEAFOAM)
    for item in w.site.trinkets:
        if not item[2].visible or c.is_position_behind(item[0]):continue
        var distance=item[0].distance_to(c.global_position)
        var scanning=w.follower.pulse>.0
        if not scanning and (distance>13.37 or distance<2.52):continue
        var p=c.unproject_position(item[0])+Vector2(0,-31)
        if not p.is_finite() or not Rect2(14.,32.,W-28.,H-51.).has_point(p):continue
        var a=1. if scanning else 1.-smoothstep(9.6,13.37,distance)
        diamond(p,10.,tint(BLACK,a*.86),true)
        diamond(p,8.,tint(SEAFOAM,a),false,2.)
        if distance<8. or scanning:write("遗音",p.x,p.y-22.,17,SEAFOAM,cn_bold,1,true)
    for m in w.milestones:
        var v=c.to_local(m[0])
        var distance=v.length()
        if distance<2. and w.prompt!="":continue
        if w.task.kind=="hook" and not w.pilot.cord.is_empty():continue
        var p=c.unproject_position(m[0]) if v.z<-.1 else Vector2(W-12. if v.x>.0 else 12.,H*.5)
        var behind=v.z>=-.1 or not Rect2(35.,55.,W-70.,H-211.).has_point(p)
        var point=marker_location(p,avoid)
        var hue=RED if w.task.kind=="fight" else FIREFLY
        if behind:
            var face=Vector2(10. if point.x>center.x else -10.,.0)
            chevron(point+face*2.17,face,BLACK,5.)
            chevron(point+face*2.17,face,hue,2.95)
        elif (point-p).length()>35. and (point-p).length()<370. and w.task.kind!="hook":
            draw_line(point,p,tint(hue,.54),1.5,true)
            disk(p.x,p.y,3.3,hue)
        diamond(point,16.,tint(GLASS,.77),true)
        diamond(point,13.,hue,false,2.45)
        diamond(point,5.,LINEN,true)
        var name_tag=m[1]
        if w.task.kind!="fight" and distance<36.:name_tag=""
        var text=(name_tag+"   " if name_tag else "")+"%d m"%ceili(distance)
        var sw=cn_bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
        if sw>188.:
            text="%d m"%ceili(distance)
            sw=cn_bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
        rect(point.x-sw*.5-11.,point.y-59.,sw+22.,31.,tint(BLACK,.59))
        write(text,point.x,point.y-36.,20,MILK,cn_bold,1,true)
        avoid.append(Rect2(point.x-71.,point.y-58.,142.,91.))


func world_events(w,c,zoom):
    for d in w.foes:
        if d.gone or not d.active:continue
        if c.is_position_behind(d.position):continue
        if d.boss or (d.visible_hp<=.0 and d.wind<=.0 and d.buff<=.0):continue
        if w.follower.pulse>.0:
            var point=c.unproject_position(d.position)
            diamond(point,14.,tint(SIGNAL,.86),false,2.1)
        if d.search>.38:continue
        var u=c.unproject_position(d.position+Vector3.UP*(d.rad*1.42+.17))
        if (u-center).length()<36.:continue
        if zoom and (u-center).length()>H*.391:continue
        var width=clampf(131.-d.position.distance_to(c.global_position)*2.3,46.,105.)
        var color=FIREFLY if d.wind>.0 else (PURPLE if d.buff>.0 else SIGNAL)
        rect(u.x-width*.5-1.,u.y-1.,width+2.,7.,tint(BLACK,.86))
        rect(u.x-width*.5,u.y,width*d.hp/d.cap,4.5,color)
        if d.wind>.0:
            var v=clampf(1.-d.wind/d.PRIME[d.type],0.,1.)
            rect(u.x-width*.5,u.y+7.,width*v,2.2,RED)
        if d.type in [3,4,5] and d.visible_hp>1.86:write(d.title,u.x,u.y-9.,17,MILK,cn_bold,1,true)
    for f in w.floaters:
        if not app.config.numbers:break
        if c.is_position_behind(f.p):continue
        var u=c.unproject_position(f.p)
        if zoom and (u-center).length()>H*.411:continue
        var opacity=smoothstep(.0,.31,f.t)
        var hue=SEAFOAM if f.echo else FIREFLY if f.crit else MILK
        write(str(f.n),u.x+(-41. if f.echo else 34.),u.y-26.,32 if f.crit else 25,tint(hue,opacity),Display,1,true)
    for h in w.incoming:
        var v=c.to_local(h[0])
        var angle=atan2(v.z,v.x)
        var f=smoothstep(.0,.8,h[1])
        arc(center.x,center.y,136.,angle-.19,angle+.19,tint(RED,.93*f),5.7)
        var d=Vector2.from_angle(angle)
        chevron(center+d*148.,d*8.,tint(RED,f),3.6)


func center_graph(w,p,zoom):
    var id=-1 if p.wielding() else p.selected
    var x=center.x
    var y=center.y
    var bloom=p.rapid*9.+(1.-p.rig.aim)*p.moving*3.1
    if not zoom and p.rig.grappling<.6:
        var scale0=app.config.reticle
        var ink=Color(app.CUES[app.config.cue])
        var r=(8.3+bloom)*scale0
        if id==-1:
            var v0=p.rig.petrel
            var sweep=clampf(v0.shock,.0,1.)
            var cursor=(13.+sweep*7.)*scale0
            var ink0=TEAL
            arc(x,y,cursor,.412,.917*PI,tint(BLACK,.73),4.1)
            arc(x,y,cursor,.412,.917*PI,tint(ink0,.66+.31*sweep),1.86)
        elif id in [1,5]:
            var ring=28.14*(1.-p.rig.aim*.26)+bloom if id==1 else 19.+bloom
            for j in 4:
                var ang=PI*.5*j+.19
                arc(x,y,ring*scale0,ang,ang+1.15,tint(BLACK,.62),4.*scale0)
                arc(x,y,ring*scale0,ang,ang+1.15,ink,1.66*scale0)
        elif id==4:
            for j in 3:
                var ang=TAU*j/3.+time*.88
                arc(x,y,r+7.1*scale0,ang,ang+1.27,SEAFOAM if app.config.cue==0 else ink,2.31*scale0)
        elif p.rig.aim<.77 or id!=0:
            for v in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
                var from=center+v*r
                draw_line(from,from+v*7.88*scale0,tint(BLACK,.71),4.91*scale0,true)
                draw_line(from,from+v*7.88*scale0,ink,2.17*scale0,true)
        disk(x,y,3.98*scale0,tint(BLACK,.81))
        disk(x,y,2.45*scale0,ink if (p.rig.aim<.56 or app.config.cue!=0) else Color("ff5127"))
    if w.hit_flash>.0:
        var hue=SIGNAL if w.hit_kill else (FIREFLY if w.hit_crit else MILK)
        for j in 4:
            var v=Vector2.from_angle(PI*.25+PI*.5*j)
            var a=center+v*(10.+w.hit_flash*11.)
            draw_line(a,a+v*(14. if w.hit_kill else 9.),tint(hue,smoothstep(.0,.126,w.hit_flash)),3.,true)
    if p.vent>.0:
        arc(x,y,34.,-.5*PI,TAU*(1.-p.vent)-.5*PI,MILK,2.73)
    if w.last_blocked>.0:
        disk(x,y,21.,tint(SEAFOAM,.71),2.71)
        write("屏障",x,y+63.,18,SEAFOAM,cn_bold,1,true)
    if p.hook_target.get("type",-1)==1 and p.cord.is_empty() and p.hook_cooldown<=0. and not zoom and not w.hit_flash>.0:
        for s in [-1.,1.]:
            var n=Vector2(s,0.)
            chevron(center+n*47.,-n*6.,tint(SEAFOAM,.89),2.1)


func scope(w,p):
    var r=H*.409
    var x=center.x
    var y=center.y
    disk(x,y,r+maxf(W,H)*.86,BLACK,maxf(W,H)*1.72)
    disk(x,y,r+9.,tint(PURPLE,.45),3.)
    disk(x,y,r-1.,tint(INK,.84),8.)
    disk(x,y,r-8.,tint(TEAL,.55),1.6)
    for j in 120:
        var n=Vector2.from_angle(float(j)*TAU/120.)
        var a=center+n*(r-13.)
        draw_line(a,a-n*(21. if j%5==0 else 9.),tint(BLACK,.78),1.62,true)
    for j in 4:
        var v=Vector2.from_angle(j*PI*.5)
        draw_line(center+v*19.,center+v*(r-26.),tint(BLACK,.91),1.9,true)
        for i in range(1,9):
            var a=center+v*i*r*.104
            var b=v.orthogonal()*(13. if i%2==0 else 7.)
            draw_line(a-b,a+b,tint(BLACK,.91),1.73,true)
        draw_line(center+v*r*.79,center+v*r*.96,tint(BLACK,.94),4.91,true)
    var hue=SIGNAL if app.config.cue==0 else Color(app.CUES[app.config.cue])
    disk(x,y,15.*app.config.reticle,hue,1.93)
    disk(x,y,2.21*app.config.reticle,hue)
    var dist=220.
    if w.pilot.hook_target.has("dist"):dist=w.pilot.hook_target.dist
    else:
        var ray=w.end_of_line(p.camera.global_position,p.camera.global_position-p.camera.global_basis.z*220.)
        dist=ray.distance_to(p.camera.global_position)
    write("PEREGRINE   17",x+64.,y+109.,21,MILK,Tall,0,true)
    write("%03d M"%roundi(dist),x+64.,y+136.,19,SEAFOAM,Fixed,0,true)
    write("%02d  /  06"%p.ammo[2],x-66.,y+112.,20,MILK,Fixed,2,true)
    if w.boss_unit:guardian_bar(w)


func subtitles_shore(w,bottom=-1.):
    if w.transmission<=.0 or not app.config.sub:return
    var opacity=clampf(minf(w.transmission*5.,(w.radio_length-w.transmission)*8.),.0,1.)
    var fs=[21,25,32][app.config.lettering]
    var fs2=fs-2
    var len0=cn.get_string_size(w.line,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
    var len1=cn_bold.get_string_size(w.speaker,HORIZONTAL_ALIGNMENT_LEFT,-1,fs2).x
    var width=len0+len1+92.
    if width>W-396.:
        fs=maxi(19,floori((W-488.-len1)*fs/len0))
        len0=cn.get_string_size(w.line,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
        width=len0+len1+92.
    var x=center.x-width*.5
    var height=fs+29.
    var y=H-247. if bottom<.0 else bottom
    var base=y+height*.5+fs*.364
    var back=1. if app.config.contrast else .79
    rect(x,y,width,height,tint(BLACK if app.config.contrast else GLASS,back*opacity))
    rect(x,y,3.,height,tint(w.subtitle_color,opacity))
    write(w.speaker,x+23.,base,fs2,tint(w.subtitle_color,opacity),cn_bold)
    stroke(x+len1+39.,y+14.,x+len1+39.,y+height-14.,tint(MILK,.33*opacity),1.2)
    write(w.line,x+len1+56.,base,fs,tint(MILK,opacity),cn)
    var envelope=SpeechPrint.LEVELS.get(w.current_voice,[])
    if envelope.is_empty():return
    var stamp=(w.radio_length-w.transmission)/SpeechPrint.SECONDS[w.current_voice]*envelope.size()
    for i in 7:
        var moment=stamp+(i-4)*.8
        var frame=floori(moment)
        var h=2.
        if frame>=0 and frame+1<envelope.size():
            h+=.207*lerpf(envelope[frame],envelope[frame+1],moment-frame)
        rect(x-36.+i*4.,y+(height-h)*.5,2.,h,tint(w.subtitle_color,opacity))


func memory_banner(w):
    if w.journal_card<0:return
    var a=smoothstep(.0,.37,w.journal_timer)
    var entry=Book.MEMORIES[w.journal_card]
    var x=W-442.+(1.-a)*38.
    var y=216.
    wash(shade_right,x-90.,y,532.,111.,tint(GLASS,.91*a))
    write("遗音  %02d   /   %s"%[w.journal_card+1,entry[0]],W-62.,y+46.,26,tint(SEAFOAM,a),cn_bold,2,true)
    write("已收入船舱档案     %02d / 18"%app.atlas.count_all(),W-62.,y+85.,21,tint(MILK,a),cn,2,true)
