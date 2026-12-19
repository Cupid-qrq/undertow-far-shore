extends RefCounted

# Slots are mapped at the input boundary, never conflated with catalogue
# indices. The permanent light blade has no inventory or ammo slot.
const FREE=[0,1,2,3,4,5]
var slots=FREE.duplicate()
var selected=[0,3,2]
var count=6
var editing=0
var tone=0
var back="wardrobe"
var return_selection=0
var last_arc=-1
var listening=false
var dragged=false


func read(cfg):
    var limit=cfg.get_value("carry","count",6)
    var d=cfg.get_value("carry","selected",[0,3,2])
    var s=cfg.get_value("carry","petrel",0)
    if not d is Array or d.size()!=3:return
    var chosen=[]
    for n in d:
        if not n is int or n not in FREE or n in chosen:return
        chosen.append(n)
    selected=chosen
    count=limit if limit is int and limit in [2,3,6] else 6
    tone=s if s is int and s>=0 and s<=7 else 0
    update()


func write(cfg):
    cfg.set_value("carry","count",count)
    cfg.set_value("carry","selected",selected)
    cfg.set_value("carry","petrel",tone)


func update():
    slots=FREE.duplicate() if count==6 else selected.slice(0,count)
    editing=mini(editing,mini(2,count-1))


func resolve(id):
    return id if id in slots else slots[0]


func assign(id):
    if count==6:count=3
    var j=selected.find(id)
    if j>=0:selected[j]=selected[editing]
    selected[editing]=id
    editing=(editing+1)%count
    update()


func number(i):
    if i==count or i==6:return 6
    return slots[i] if i>=0 and i<count else -1


func roll(p,direction):
    var i=count if p.rig.petrel.on else maxi(0,slots.find(p.selected))
    return number(posmod(i+direction,count+1))


func invoke(owner,k,i):
    var app=owner.app
    match k:
        "outfit":
            back=app.state
            return_selection=app.ui.selection
            editing=0
            app.show_state("outfit")
            return true
        "capacity":
            count=i if i in [2,3,6] else 6
            update()
        "arrange":
            if i<0 or i>=3:return true
            if count==6 or (count==2 and i==2):
                count=3
                update()
            editing=i
        "assign":assign(clampi(i,0,5))
        "edgecoat":
            if not owner.available_skin(i):
                app.screenshot_note="该涂装尚未解锁"
                app.note_time=1.4
                return true
            tone=i
        "petrel":
            if app.world and app.world.expedition:
                if not app.world.pilot.wielding():app.world.pilot.toggle_blade()
                app.focus_game()
            return true
        _:return false
    owner.favorite=resolve(owner.favorite)
    if app.world and app.world.expedition:
        var p=app.world.pilot
        p.rig.petrel.coat(tone)
        if p.selected not in slots:p.pick(slots[0])
    app.write_profile()
    return true


func close(app):
    if app.state!="outfit":return false
    app.show_state(back)
    app.ui.selection=ring_size(app) if back=="wheels" else return_selection
    return true


func ring_size(app):
    if app.world and app.world.session_type=="hub" and app.world.range_on:return count
    return count+1


func enter_ring(app):
    var p=app.world.pilot
    last_arc=count if p.wielding() else maxi(0,slots.find(p.selected))
    listening=not app.pad_mode
    dragged=false
    app.ui.selection=last_arc


func angle_for(j,total):
    return PI*.5+TAU*(j+1.)/total


func guide(app,v):
    var n=ring_size(app)
    var target=posmod(roundi((v.angle()-PI*.5)*n/TAU)-1,n)
    if target!=app.ui.selection:
        app.sound.one("hover",-6.,.98+.041*target)
        app.ui.selection=target
    last_arc=target
    dragged=true


func confirm(app):
    var n=ring_size(app)
    if last_arc<0 or last_arc>=n or app.ui.selection==n:return
    var pick=number(last_arc)
    app.command("far.petrel" if pick==6 else "far.slot."+str(pick))


func choose(app,e):
    var area=app.get_viewport().get_visible_rect().size
    var n=ring_size(app)
    if e is InputEventKey and not e.pressed and e.keycode==KEY_TAB and listening:
        listening=false
        if dragged and app.page_time>.171:confirm(app)
        elif app.page_time>.316 and not dragged:app.focus_game()
        return true
    if e is InputEventMouseMotion or e is InputEventMouseButton:
        var v=e.position-area*.5+Vector2(.0,19.)
        if Rect2(area.x-381.,38.,314.,84.).has_point(e.position):
            dragged=false
            app.ui.selection=n
            if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
                listening=false
                app.command("far.outfit")
            return true
        if e is InputEventMouseMotion:
            if e.relative.length_squared()<.41 or app.page_time<.022:return true
            if v.length()>109. and (v.length()<538. or listening):guide(app,v)
            elif v.length()<95.:dragged=false
            return true
        if e.pressed:
            match e.button_index:
                MOUSE_BUTTON_LEFT:
                    if v.length()>114.:guide(app,v)
                    if dragged:confirm(app)
                MOUSE_BUTTON_RIGHT:app.focus_game()
                MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
                    var index=posmod(app.ui.selection+(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1),n)
                    guide(app,Vector2.from_angle(angle_for(index,n)))
        return true
    return false
