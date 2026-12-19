extends RefCounted

# Each family is an OFL subset of the glyphs in the game. Art boards have
# measured widths in their own plane. No texture-space stretching is applied
# to body text, captions, HUD instructions or user-selected bindings.
const BRUSH=preload("res://fonts/Brush.ttf")
const INK=preload("res://fonts/Ink.ttf")
const OLD=preload("res://fonts/Song.ttf")
const HEAVY=preload("res://fonts/Book.ttf")
const NEON=preload("res://fonts/Neon.ttf")
const FAIR=preload("res://fonts/Festival.ttf")
const PEN=preload("res://fonts/Chalk.ttf")
const CODE=preload("res://fonts/SpaceMono-Bold.ttf")
const TALL=preload("res://fonts/BarlowCondensed-SemiBold.ttf")
const BLOCK=preload("res://fonts/BarlowCondensed-ExtraBold.ttf")
const SC=preload("res://fonts/NotoSansSC.ttf")
const CHAPTER=[BRUSH,OLD,NEON,HEAVY,NEON,INK]
const FRONT=[BRUSH,OLD,NEON,HEAVY,NEON,INK,BRUSH,OLD,FAIR,NEON,HEAVY,PEN]
# Style, typeface, size, tracking, lean, horizontal width, edge, weight.
const FACES={
    "village":[BRUSH,1.193,3,-.034,1.,2,.0],
    "sea":[INK,1.389,7,-.064,1.,2,.013],
    "stencil":[NEON,1.146,3,-.076,1.053,2,.03],
    "imprint":[OLD,1.036,6,.0,1.,2,.037],
    "marquee":[OLD,1.167,4,-.087,1.036,3,.048],
    "heritage":[HEAVY,1.064,7,.0,.967,2,.027],
    "ribbon":[PEN,1.369,3,-.043,1.,3,.06],
    "summer":[FAIR,1.108,6,-.047,1.,2,.014],
    "projector":[NEON,1.147,8,.0,1.138,3,.022],
    "boardwalk":[BRUSH,1.216,8,-.083,1.,3,.018],
    "inked":[INK,1.26,3,-.093,1.,2,.047],
    "meteor":[HEAVY,.986,3,.0,1.,2,.034],
    "depot":[NEON,1.128,6,.0,1.19,2,.027],
    "flight":[BLOCK,1.032,6,-.174,1.,2,.0],
    "registry":[CODE,.986,2,.0,.879,1,.0],
    "screen":[TALL,1.069,6,.0,1.,2,.0],
    "counter":[BLOCK,1.039,2,.0,1.,1,.0],
    "lift":[NEON,1.108,8,.0,1.211,1,.021],
    "open":[SC,1.,4,.0,1.,2,.0]
}
const PLATES={
    "燃灯屿":["village","ffe6a4"],"灯下书屋":["imprint","fff6e3"],"船员食堂":["village","ffd4a6"],"照相馆":["ribbon","ffedbe"],"海岸电台":["projector","88f2f2"],"阿满修船":["village","ffe5c1"],"渡口茶室":["imprint","ffe2b1"],
    "鱼行":["inked","fff4c9"],"往灯塔":["ribbon","fff0c8"],"灯塔值班室":["heritage","f9dc98"],
    "浮灯市":["sea","fff0ad"],"海上影院":["marquee","ffd99c"],"天街":["summer","ffc6b5"],
    "海盐汽水":["summer","ffeb83"],"明日开演":["marquee","91fff4"],"渡口之夜":["sea","ffbcdb"],
    "苔庭":["inked","fff0bd"],"植物档案室":["imprint","f4e2bd"],"种子库":["heritage","ffefa6"],
    "东闸":["imprint","f8da96"],"西闸":["imprint","f8da96"],"水生馆":["imprint","f4e39a"],
    "票务处":["village","ffd198"],"乘务室":["heritage","ffe08c"],"换乘":["stencil","ffe7ae"],
    "凝海天文台":["meteor","c6f5ff"],"凝海·主观测室":["meteor","d9f7ff"],
    "天海":["sea","ffe396"],"留声":["sea","fff6dd"],"归信":["sea","ffdaad"],
    "昨":["village","ffbe5f"],"今":["village","7bfff5"],"朱弦观":["village","ffe09e"],
    "沉钟海沟":["imprint","b6faff"],"听潮街":["sea","fff1b1"],"海贝儿科":["summer","b9fff6"],
    "鲸眠港邮局":["heritage","fff6c4"],"西港支局":["imprint","97ffe1"],"邮政":["heritage","fff3bf"],
    "红沙船厂":["stencil","ffd66b"],"听风台":["village","ffe0a2"],"长明角":["meteor","cdffff"],
    "海上生存手册":["imprint","fbdfb9"],"灯光试炼":["stencil","ffd782"],"驾驶台":["depot","fff0c6"]
}
const TITLES={"旧影院":"marquee","一夜糖水":"ribbon","蓝线旅社":"depot","裁缝":"imprint",
    "鱼市":"inked","海鲜面":"boardwalk","修表":"projector","潮间社":"marquee",
    "海上影院":"marquee","旧梦相馆":"imprint","阿嬷茶":"village","来电":"summer",
    "天涯海角":"sea","光明剧院":"marquee","常青里":"heritage","大世界":"summer",
    "潮汐乐队":"stencil","三号渡口":"depot","北港浴室":"heritage","老冰棍":"summer",
    "最后一班车":"ribbon","一万年":"inked","海乐园":"summer"}
var fonts={}
var histogram={}
var signs=0
var originals={}


func font_for(name):
    if fonts.has(name):return fonts[name]
    var s=FACES[name]
    var face=FontVariation.new()
    face.base_font=s[0]
    face.variation_transform=Transform2D(Vector2(s[4],.0),Vector2(s[3],1.),Vector2.ZERO)
    face.spacing_glyph=s[2]
    face.variation_embolden=s[6]
    if s[0]!=SC:face.fallbacks=[SC]
    fonts[name]=face
    return face


func role(key,scene):
    if key.is_valid_int():
        return "registry" if scene in ["egret","whalefall","ark","drowned","frost"] else "flight" if scene in ["blue_line","fair","track","channel"] else "counter"
    var script0=false
    for i in key.length():
        if key.unicode_at(i)>0x3000:
            script0=true
            break
    if not script0:
        if "/" in key or "LINK" in key:return "registry"
        if scene in ["track","blue_line","fair","station","channel"]:return "flight"
        return "screen"
    if PLATES.has(key):return PLATES[key][0]
    match scene:
        "beacon":
            if "船" in key or "救助" in key:return "imprint"
            if "市" in key or "索" in key:return "depot"
            return "ribbon"
        "ward","fair":
            if "方向" in key or "候船" in key:return "lift"
            if "出口" in key:return "depot"
            return TITLES.get(key,"projector")
        "ark":
            if key.length()==1:return "village"
            return "heritage" if "避难所" in key else "imprint"
        "blue_line":
            if "海风" in key:return "boardwalk"
            return "stencil" if "跳" in key or "滑" in key else "depot"
        "frost":return "depot" if "北斗" in key or "已对准" in key else "meteor"
        "zenith","autumn":return "sea"
        "crucible":return "stencil"
        "channel":
            if "山海" in key:return "village"
            if "气象" in key:return "meteor"
            if "船舶" in key:return "stencil"
            return "depot"
        "egret":
            if "白鹭" in key:return "village"
            if "留声" in key or "遗音" in key:return "ribbon"
            if "工坊" in key:return "heritage"
            return "lift"
        "whalefall":
            if "街" in key or "号" in key:return "ribbon"
            if "书" in key:return "heritage"
            if "演" in key or "乐" in key:return "marquee"
            return "imprint" if posmod(hash(key),2)==0 else "village"
    return "imprint"


func typeset(l,scene,h,style="",width=.0,ink="",strength=1.,margin=true):
    var key=l.text.replace(" ","")
    if key=="":return l
    var id=style if not style.is_empty() else role(key,scene)
    var s=FACES[id]
    var desired=font_for(id)
    if not originals.has(l):originals[l]=[l.font,l.text,l.modulate]
    var prev=originals[l]
    var max_w=width
    if max_w<=.0:
        max_w=prev[0].get_string_size(prev[1],HORIZONTAL_ALIGNMENT_LEFT,-1,128).x*h/90.*(1.173 if id in ["ribbon","sea","village","inked"] else 1.083)
    var fs=160
    var measured=desired.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs)
    var f=128./fs
    var scale0=h/90.*f*s[1]
    if max_w>.0:scale0=minf(scale0,max_w/maxf(measured.x,1.))
    l.font=desired
    l.font_size=fs
    l.pixel_size=scale0
    var hue=Color(ink) if ink!="" else Color(PLATES[key][1]) if PLATES.has(key) and style=="" else prev[2]
    var film=l.shaded
    if id in ["sea","village","ribbon","boardwalk","inked"]:l.position.y+=h*.021
    if margin:
        l.outline_size=s[5]
        l.outline_modulate=Color("342117") if id in ["village","sea","heritage","ribbon"] else Color("11182b")
        if film and hue.get_luminance()<.41:l.outline_size=0
    else:l.outline_size=0
    l.modulate=Color(hue.r*strength,hue.g*strength,hue.b*strength,1.)
    l.set_meta("letter_style",id)
    l.set_meta("set_width",scale0*measured.x)
    histogram[id]=int(histogram.get(id,0))+1
    signs+=1
    return l
