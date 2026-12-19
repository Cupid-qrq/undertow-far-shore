extends "res://shore/ui/dispatch.gd"

const AirCheck=preload("res://shore/audio/preview.gd")
const LANDSCAPES=[10,0,1,1,1,11,10,2,3,4,10,1]
const TABS=["显示","声音与字幕","操作","辅助功能","键位"]
const ENG=["DISPLAY","SOUND","INPUT","ACCESS","KEYBOARD"]
const PAGES=[
    ["quality","scale","sharpen","fs","vsync","cap","fov","fps"],
    ["master","music","fx","voices","sub","lettering","contrast","mix"],
    ["sens","ads_sens","toggle","reverse","assist","compat","deadzone","rumble"],
    ["motion","sway","flash","numbers","cue","reticle"]
]
const TITLES={
    "quality":"渲染质量","scale":"内部渲染比例","sharpen":"超分锐度","fs":"全屏显示",
    "vsync":"垂直同步","cap":"帧率上限","fov":"垂直视野","fps":"帧率计数",
    "master":"总音量","music":"配乐","fx":"环境与音效","voices":"角色对白","mix":"混音模式",
    "sub":"剧情字幕","lettering":"远岸字幕大小","contrast":"高对比字幕",
    "sens":"转向灵敏度","ads_sens":"聚焦灵敏度","toggle":"鼠标右键","reverse":"反转垂直视角",
    "assist":"远岸命中辅助","compat":"鼠标输入","deadzone":"摇杆死区","rumble":"手柄振动",
    "motion":"镜头晃动","sway":"手部晃动","flash":"闪光强度","numbers":"远岸伤害数字",
    "cue":"准星颜色","reticle":"准星大小"
}
const NOTES={
    "quality":["决定阴影距离、天气粒子和反射细节。","极致模式还会启用多重采样和间接光。"],
    "scale":["降低三维画面的像素数来提升流畅度。","自动模式按当前分辨率和质量选取比例。","文字与界面保持原生分辨率。"],
    "sharpen":["调节 FSR 空间放大后的轮廓锐度。","仅在内部渲染比例低于 100% 时生效。"],
    "fs":["按 F11 可随时切换窗口与全屏。"],
    "vsync":["将画面输出与显示器的刷新节奏对齐。","关闭后可能出现画面撕裂。"],
    "cap":["限制游玩时的每秒帧数。","菜单始终限制在每秒 60 帧以内。"],
    "fov":["较高的数值能让你看到两侧更多景物。","聚焦时视野会自动收窄。"],
    "fps":["在屏幕右上角显示帧率。","按 F3 随时切换。"],
    "master":["同时调节配乐、环境、音效与通话。"],
    "music":["交战时，乐曲会逐渐加入新的演奏声部。","登上白鹭号可以自由点播十二首原声。"],
    "fx":["控制风雨、机械、脚步和界面提示音。"],
    "voices":["调整角色对白、通话与遗音的音量。","按空格试听，逗号和句号切换片段。"],
    "mix":["影院保留环境、音乐与人声的层次。","对白优先会在说话时降低背景音。","夜间会减小强弱反差和突发音量。"],
    "sub":["显示无线电、剧情片段与结局的字幕。"],
    "lettering":["调整远岸战役、巡航和船上的对白字号。"],
    "contrast":["加深字幕底色，方便在亮处阅读。"],
    "sens":["调节鼠标和右摇杆转动视角的速度。"],
    "ads_sens":["单独调节装备聚焦时的转向速度。"],
    "toggle":["选择按住右键聚焦，或单击切换。","暂停或打开日志时会退出聚焦。"],
    "reverse":["改变鼠标和右摇杆控制上下视角的方向。"],
    "assist":["自动模式会为手柄和故事难度提供帮助。","加强模式放宽命中判定，不会转动镜头。"],
    "compat":["F8 在原始输入与指针位移间切换。","远程游玩或镜头失灵时可以尝试兼容。"],
    "deadzone":["过滤摇杆回中后残留的微小输入。","如果视角静止时会漂移，可适当增大。"],
    "rumble":["调节出现碰撞、共鸣等事件时的反馈。","设为 0 可关闭手柄振动。"],
    "motion":["减少跑动时的起伏、视野拉伸和受击抖动。"],
    "sway":["减小手套和装备随视角、步伐产生的位移。"],
    "flash":["降低冲击点、手边光源与屏幕边缘的闪光。","场景中的光照、闪电和亮色特效仍然可见。"],
    "numbers":["在目标附近显示本次命中的数值。"],
    "cue":["调整远岸模式下准星的颜色。","自动模式会跟随装备与聚焦状态变化。"],
    "reticle":["改变远岸模式下准星和中心点的大小。","不影响命中范围。"]
}
const LEVEL_KEYS=["master","music","fx","voices","motion","sway","flash","rumble","sharpen"]
const SCENES=[2,10,1,5]
var air_index=0
var option_tab=0
var option_fade=.0
var restore_prompt=false


func select_page(which):
    if option_tab==1:app.sound.cancel_preview()
    option_tab=posmod(which,5)
    option_fade=time
    restore_prompt=false
    app.bindings.listening=-1
    reset_menu()


func option(key):
    if app.state!="settings":return
    var bits=key.split(".")
    match bits[1]:
        "page":select_page(int(bits[2]))
        "audio":sample_sound(int(bits[2]))
        "listen":
            app.bindings.listening=int(bits[2])
            app.bindings.hint=""
        "restore":
            restore_prompt=true


func restore_page():
    if option_tab==4:
        app.bindings.reset()
    else:
        for k in PAGES[option_tab]:
            if k!="fs":app.config[k]=app.DEFAULTS[k]
        app.apply()
    app.write_profile()
    restore_prompt=false
    app.screenshot_note="已恢复本页默认值"
    app.note_time=1.7


func value_text(k,v):
    match k:
        "quality":return QUALITY[v]
        "scale":return "自动" if v==0 else "%d %%"%roundi(app.SCALE[v]*100.)
        "cap":return "%d  FPS"%app.CAPS[v] if app.CAPS[v]>0 else "不限制"
        "fov":return "%d°"%roundi(v)
        "sens":return "%.1f  ×"%v
        "assist":return ["关","自动","加强"][v]
        "mix":return ["影院","对白优先","夜间"][v]
        "cue":return ["自动","薄荷","橘红","亮黄","玫红"][v]
        "lettering":return ["小","标准","大"][v]
        "compat":return "兼容" if v else "原始"
        "toggle":return "单击切换" if v else "按住聚焦"
    if v is bool:return "开" if v else "关"
    return "%d %%"%roundi(v*100.)


func settings():
    matte(.869)
    var p=tabtitle("设置","SYSTEM   /   "+ENG[option_tab])
    var x=p.x
    var y=p.y
    var available=W-2.*x
    var w=available*.576
    var area=Rect2(x,y+238.,w,575.)
    if option_tab==4:
        keyboard_rows(area,available)
    else:
        var entries=PAGES[option_tab]
        for j in entries.size():
            var k=entries[j]
            var value=app.config[k]
            var h=area.position.y+j*70.
            var lit=button_area("set_"+k,x,h,w,67.)
            if lit:
                wash(shade_left,x,h,w,67.,tint(SEAFOAM,.127))
                rect(x,h+3.,4.,61.,SEAFOAM)
            stroke(x,h+67.,x+w,h+67.,tint(HAZE,.179))
            var right=x+w-196.
            var muted=(k=="sharpen" and app.config.scale==5) or (k in ["contrast","lettering"] and not app.config.sub)
            var hue=SEAFOAM if lit else (HAZE if muted else MILK)
            write(TITLES[k],x+27.,h+43.,26,hue,cn_bold if lit else cn)
            if k in LEVEL_KEYS:
                var from=x+286.
                var span=right-217.-from
                for a in range(20):
                    var bar_h=11.+a*.56
                    var pos=from+a*span/20.
                    rect(pos,h+36.-bar_h*.5,maxf(2.,span/20.-4.),bar_h,hue if value>(a+.46)*.05 else tint(HAZE,.18))
            var text=value_text(k,value)
            write(text,right,h+43.,24,hue,cn_bold,1)
            chevron(Vector2(right-146.,h+34.),Vector2(-7.,.0),hue,2.17)
            chevron(Vector2(right+148.,h+34.),Vector2(7.,.0),hue,2.17)
        var focus=clampi(selection,0,entries.size()-1) if selection<entries.size() else 0
        option_card(Rect2(x+w+96.,area.position.y+2.,available-w-96.,566.),entries[focus])
    for i in TABS.size():
        var left=x+256.*i
        var top=y+146.
        var active=button_area("option.page."+str(i),left,top,243.,61.)
        var col=FIREFLY if active else (LINEN if option_tab==i else HAZE)
        var side=cn_bold.get_string_size(TABS[i],HORIZONTAL_ALIGNMENT_LEFT,-1,26).x
        write(TABS[i],left+5.,top+38.,26,col,cn_bold)
        spaced(ENG[i],left+side+21.,top+37.,17,1.21,col,Tall)
        if option_tab==i:rect(left,top+57.,219.,3.,SIGNAL)
        elif active:rect(left,top+57.,219.,2.,FIREFLY)
    stroke(x,y+206.,W-x,y+206.,tint(HAZE,.31))
    var over=button_area("option.restore",W-x-244.,y+145.,244.,59.)
    if over:rect(W-x-244.,y+145.,244.,59.,tint(FIREFLY,.125))
    write("恢复本页默认值",W-x-19.,y+183.,22,FIREFLY if over else HAZE,cn,2)
    bookend(true,"LB  /  RB    切换分类        ←  →    调整数值        A    确定" if app.pad_mode else ("Q  /  E    切换分类          回车或单击修改按键          与已有按键冲突时自动交换" if option_tab==4 else "Q  /  E    切换分类          ←  →   或滚轮调整数值          自动保存"))
    if restore_prompt:confirm_defaults()
    if app.bindings.listening>=0:capture_keys()


func option_card(box,k):
    var x=box.position.x
    var y=box.position.y
    var width=box.size.x
    var art=atlas_picture(LANDSCAPES[air_index] if option_tab==1 else SCENES[option_tab])
    var t=smoothstep(.0,.21,time-option_fade)
    var off=(1.-t)*7.
    picture(art,x,y+off,width,264.,Vector2(.52,.48),tint(Color.WHITE,.58+t*.35))
    if option_tab==3:
        var q=Vector2(x+width*.5,y+132.+off)
        var scale0=app.config.reticle
        var c=Color(app.CUES[app.config.cue])
        for j in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
            draw_line(q+j*scale0*12.,q+j*scale0*23.,tint(BLACK,.71),scale0*5.7,true)
            draw_line(q+j*scale0*12.,q+j*scale0*23.,c,scale0*2.86,true)
        disk(q.x,q.y,4.6*scale0,BLACK)
        disk(q.x,q.y,3.2*scale0,c)
    if option_tab==1:
        draw_audition(x,y+off,width)
    else:
        stroke(x,y+282.,x+width,y+282.,tint(HAZE,.28))
        rect(x,y+280.,51.,4.,SIGNAL)
    write(TITLES[k],x,y+351.,31,LINEN,cn_bold)
    if k in ["compat","fs","fps"]:
        var txt={"compat":"F8","fs":"F11","fps":"F3"}[k]
        keycap(txt,x+width-60.,y+322.,59.,34.,FIREFLY)
    for i in NOTES[k].size():write(NOTES[k][i],x,y+406.+i*41.,22,HAZE,cn)
    if option_tab==0:
        var window=DisplayServer.window_get_size()
        var base=Vector2(window)*app.get_viewport().scaling_3d_scale
        var view="%d × %d    /    3D   %d × %d"%[window.x,window.y,roundi(base.x),roundi(base.y)]
        write(view,x,y+552.,18,CIPHER,Fixed)


func sample_sound(delta):
    if option_tab!=1 or app.state!="settings":return
    if not delta and app.sound.preview.playing:
        app.sound.cancel_preview()
        return
    air_index=posmod(air_index+delta,AirCheck.CUES.size())
    if app.config.voices<=0.001 or app.config.master<=0.001:
        app.screenshot_note="请先调高总音量和角色对白音量"
        app.note_time=1.86
        return
    app.sound.preview_line(AirCheck.CUES[air_index])


func draw_audition(x,y,width):
    var key=AirCheck.CUES[air_index]
    var entry=Book.RADIO[key]
    var font_size=[21,25,31][app.config.lettering]
    var player=app.sound.preview
    var running=player.playing and player.stream!=null
    var mark=.0
    if running:
        mark=clampf(player.get_playback_position()/maxf(player.stream.get_length(),.001),.0,1.)
    rect(x,y,width,47.,tint(GLASS,.817))
    spaced("VO   /   %02d    %s    12"%[air_index+1,"·"],x+17.,y+31.,17,1.23,SEAFOAM,Fixed)
    write(entry[0],x+width-17.,y+32.,22,MILK,cn_bold,2)
    if app.config.sub:
        var fs=font_size
        while cn.get_string_size(entry[1],HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>width-43. and fs>16:fs-=1
        var sw=minf(width,cn.get_string_size(entry[1],HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x+39.)
        rect(x+(width-sw)*.5,y+184.,sw,55.,tint(GLASS,1. if app.config.contrast else .79))
        write(entry[1],x+width*.5,y+211.+fs*.365,fs,MILK,cn,1)
    var amps=AirCheck.LEVELS[key]
    var pitch=width/float(amps.size())
    for j in amps.size():
        var height=2.+amps[j]*.216
        var colour=tint(SEAFOAM,.59 if not running else .34)
        if running and float(j)/amps.size()<mark:colour=FIREFLY
        rect(x+j*pitch,y+286.-height*.5,maxf(1.,pitch*.57),height,colour)
    if running:rect(x+width*mark-1.,y+270.,2.,32.,LINEN)
    var outer=(width-18.)*.286
    for i in 3:
        var tx=x+[.0,outer+9.,width-outer][i]
        var span=width-outer*2.-18. if i==1 else outer
        var active=button_area("option.audio."+str(i-1),tx,y+506.,span,54.)
        var ink=FIREFLY if active else (SEAFOAM if i==1 else LINEN)
        rect(tx,y+506.,span,54.,tint(ink,.164 if active else .065))
        border(tx,y+506.,span,54.,tint(ink,.54 if active else .2))
        var keys=["","X","Y"] if app.pad_mode else [",","空格","."]
        var words=["上一段","停止" if running else "试听","下一段"]
        var hint=keys[i]+"   " if not keys[i].is_empty() else ""
        write(hint+words[i],tx+span*.5,y+541.,20,ink,cn_bold,1)


func keyboard_rows(area,available):
    var map=app.bindings
    var width=(available-104.)*.5
    for i in map.KEYS.size():
        var x=area.position.x+(width+104.)*float(i>=10)
        var y=area.position.y+(i%10)*58.41
        var on=button_area("option.listen." +str(i),x,y,width,56.)
        if on:
            wash(shade_left,x,y,width,56.,tint(SEAFOAM,.132))
            rect(x,y+4.,4.,53.,SEAFOAM)
        write(map.LABELS[i],x+32.,y+39.,24,SEAFOAM if on else MILK,cn_bold if on else cn)
        var caption=map.name_of(map.mapped[i])
        var changed=map.mapped[i]!=map.KEYS[i]
        var ink=SEAFOAM if on else (FIREFLY if changed else MILK)
        if changed:
            write("原始",x+width-287.,y+37.,18,HAZE,cn)
            write(map.name_of(map.KEYS[i]),x+width-197.,y+38.,18,HAZE,cn_bold,1)
        var r=Rect2(x+width-149.,y+9.,126.,43.)
        rect(r.position.x,r.position.y,r.size.x,r.size.y,tint(ink,.102))
        border(r.position.x,r.position.y,r.size.x,r.size.y,tint(ink,.34))
        write(caption,r.get_center().x,y+38.,22,ink,cn_bold,1)
        stroke(x,y+57.,x+width,y+57.,tint(HAZE,.216))


func capture_keys():
    var binding=app.bindings
    var x=center.x-429.
    var y=center.y-148.
    rect(.0,.0,W,H,tint(BLACK,.792))
    rect(x,y,858.,296.,OCEAN)
    stroke(x,y,x+858.,y,SEAFOAM,2.6)
    spaced("KEYBOARD    /    "+binding.IDS[binding.listening].to_upper(),x+51.,y+59.,18,2.3,CIPHER,Fixed)
    write("为「"+binding.LABELS[binding.listening]+"」按下新键",x+51.,y+134.,38,LINEN,cn_bold)
    write("字母键、空格、Shift、Ctrl、Alt、Tab 或退格",x+51.,y+192.,22,HAZE,cn)
    write(binding.hint if binding.hint else "ESC    取消",x+51.,y+256.,21,FIREFLY,cn_bold)


func confirm_defaults():
    var x=center.x-411.
    var y=center.y-141.
    rect(.0,.0,W,H,tint(BLACK,.818))
    rect(x,y,822.,282.,OCEAN)
    rect(x,y,822.,3.,REDLEAD)
    write("重置「"+TABS[option_tab]+"」设置？",x+58.,y+91.,38,MILK,cn_bold)
    write("只会更改当前分类，窗口模式将保持不变。",x+58.,y+151.,23,HAZE,cn)
    write(("A" if app.pad_mode else "回车")+"    确认",x+58.,y+233.,25,FIREFLY,cn_bold)
    write(("B" if app.pad_mode else "ESC")+"    取消",x+485.,y+233.,25,MILK,cn_bold)


func handle(e):
    if app.state=="settings":
        if restore_prompt:
            if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
                restore_page()
            if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
                var pos=get_global_mouse_position()-center
                if pos.y>29. and absf(pos.x)<402. and pos.y<144.:
                    if pos.x<.0:restore_page()
                    else:restore_prompt=false
            return
        if e is InputEventKey and e.pressed:
            if option_tab==1 and e.keycode in [KEY_SPACE,KEY_COMMA,KEY_PERIOD] and not e.echo:
                sample_sound(0 if e.keycode==KEY_SPACE else (-1 if e.keycode==KEY_COMMA else 1))
                return
            if e.keycode in [KEY_Q,KEY_PAGEUP,KEY_E,KEY_PAGEDOWN] and not e.echo:
                select_page(option_tab+(-1 if e.keycode in [KEY_Q,KEY_PAGEUP] else 1))
                app.sound.one("click",-4.)
                return
            if option_tab==4 and selection<20 and e.keycode in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
                selection=(selection+10)%20
                app.sound.one("hover",-3.)
                return
    super(e)


func credits():
    front(MORROW,.81)
    wash(shade_left,.0,.0,W*.81,H,tint(BLACK,.929))
    var p=tabtitle("制作名单","CREW")
    var x=p.x
    var y=p.y
    var lines=[
        ["设计与制作","逆潮 · 远岸    /    Codex"],
        ["引擎","Godot Engine    ·    Forward+"],
        ["视觉","原创三维模型与场景    /    图像生成辅助绘制"],
        ["环境素材","Poly Haven    /    CC0"],
        ["演奏音色","Versilian Studios Chamber Orchestra 2    /    CE"],
        ["中文配音","Qwen3-TTS    /    本地合成"],
        ["字体","思源黑体系列 Noto Sans SC    ·    Barlow Condensed    ·    Space Mono"]
    ]
    for j in lines.size():
        var top=y+215.+j*76.
        stroke(x,top-37.,x+922.,top-37.,tint(HAZE,.25))
        write(lines[j][0],x,top+7.,22,FIREFLY,cn_bold)
        write(lines[j][1],x+204.,top+7.,23,LINEN,cn)
    write("献给每一个打开收音机，等待远方回信的人。",x,y+809.,27,LINEN,cn_bold)
    bookend(true,"完整授权与素材来源收录于发行目录的 licenses 文件夹")
