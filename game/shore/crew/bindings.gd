extends RefCounted

# Commands inside the simulation keep their canonical key codes. Translate
# keyboard input at the boundary. Menus and gamepad actions stay independent.
const KEYS=[KEY_W,KEY_S,KEY_A,KEY_D,KEY_SPACE,KEY_SHIFT,KEY_CTRL,KEY_E,KEY_G,KEY_R,KEY_F,KEY_Q,KEY_V,KEY_T,KEY_I,KEY_TAB,KEY_M,KEY_H,KEY_X,KEY_Z]
const LABELS=["前进","后退","向左","向右","跳跃","冲刺","蹲伏与滑铲","互动","潮索","换能","反制","逆潮","共鸣","呼叫灯仔","检视","装备轮盘","日志与海图","隐藏界面","切换潮刃","上件装备"]
const IDS=["forward","back","left","right","jump","dash","slide","use","hook","reload","counter","echo","bloom","beacon","examine","wheel","chart","hud","blade","previous"]
const SHORT={KEY_SHIFT:"SHIFT",KEY_SPACE:"空格",KEY_TAB:"TAB",KEY_CTRL:"CTRL",KEY_ALT:"ALT",KEY_BACKSPACE:"退格"}
var mapped=KEYS.duplicate()
var listening=-1
var hint=""
var ads=false
var custom=false


func permitted(k):
    return (k>=KEY_A and k<=KEY_Z and k!=KEY_P) or k in SHORT


func read(cfg):
    reset()
    var list=[]
    for i in KEYS.size():
        var k=cfg.get_value("bindings",IDS[i],KEYS[i])
        if typeof(k)!=TYPE_INT or not permitted(k) or k in list:return
        list.append(k)
    mapped=list
    custom=mapped!=KEYS


func write(cfg):
    for i in KEYS.size():
        cfg.set_value("bindings",IDS[i],mapped[i])


func reset():
    mapped=KEYS.duplicate()
    listening=-1
    ads=false
    custom=false
    hint=""


func physical(k):
    var i=KEYS.find(k)
    return mapped[i] if i>=0 else k


func name_of(k):
    if SHORT.has(k):return SHORT[k]
    return OS.get_keycode_string(k).to_upper()


func label(k):
    return name_of(physical(k))


func caption(s):
    if not custom:return s
    # Replace complete prompts only. Two passes ensure that swapping A/B
    # never translates a key twice. Compass directions and prose stay intact.
    var pairs={"按住 W":KEY_W,"SHIFT":KEY_SHIFT,"空格":KEY_SPACE,"CTRL":KEY_CTRL,"TAB":KEY_TAB}
    for i in KEYS.size():
        var v=KEYS[i]
        if v>=KEY_A and v<=KEY_Z and v!=KEY_W:
            pairs[name_of(v)+" "]=v
    for token in pairs:
        var key=pairs[token]
        if physical(key)==key:continue
        var marker="‹"+str(key)+"›"
        s=s.replace(token,("按住 " if key==KEY_W else "")+marker+(" " if token.ends_with(" ") else ""))
    for k in KEYS:
        if k!=physical(k):s=s.replace("‹"+str(k)+"›",label(k))
    return s


func translate(e,overlay):
    if not custom or not e is InputEventKey:return e
    var code=e.keycode if e.keycode!=KEY_NONE else e.physical_keycode
    var index=mapped.find(code)
    if index<0 and e.physical_keycode!=KEY_NONE and code not in KEYS:
        index=mapped.find(e.physical_keycode)
    var replacement=KEYS[index] if index>=0 else (KEY_NONE if code in KEYS else code)
    if overlay and replacement not in [KEY_TAB,KEY_M] and code not in [KEY_TAB,KEY_M]:return e
    if code==replacement and code!=KEY_NONE:return e
    var clone=e.duplicate()
    clone.keycode=replacement
    clone.physical_keycode=replacement
    return clone


func capture(e):
    if not e is InputEventKey or not e.pressed or e.echo:return false
    var key=e.keycode if e.keycode!=KEY_NONE else e.physical_keycode
    if key==KEY_ESCAPE:
        listening=-1
        hint=""
        return false
    if not permitted(key):
        hint="请选择字母键或修饰键，P 和数字键已保留"
        return false
    var swap=mapped.find(key)
    if swap>=0:mapped[swap]=mapped[listening]
    mapped[listening]=key
    hint=""
    custom=mapped!=KEYS
    listening=-1
    return true
