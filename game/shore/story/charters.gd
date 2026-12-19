extends RefCounted

# Each difficulty owns a ticket, an unfinished itinerary and a personal record.
# Only the four stops and drafts are generated. A loaded ticket is immutable.
const SITES=["朱弦观","沉钟海沟","天街渡口","残阳熔炉"]
const MAPS=["autumn","drowned","fair","crucible"]
const REGION=["VERMILION COURT","DROWNED BELFRY","MIDNIGHT FERRY","SOLAR CRUCIBLE"]
const TYPE=["回声标定","逐浪护送","捞取潮晶","逐日者"]
const BRIEF=[
    "在三个琥珀色光环内停留，稳定每一处信标。顺序不限。",
    "进入青色光圈，陪伴领航灯穿过五段航道。离开后它会等待。",
    "击败机体，靠近遗落的青色潮晶。回收十枚即可完成委托。",
    "穿过守卫阵列，阻止失控的日晷吞没海峡。"
]
const THREATS=["电暴","余烬","急流","重装","静潮","焰潮"]
const WARNINGS=[
    "落雷会追逐你的脚步。离开红色区域。",
    "机体解体后在原地留下短暂的热区。",
    "机体与光弹的移动速度提高。",
    "机体耐久提高，机动性降低。",
    "巡航区没有额外干扰。",
    "地面会周期性涌出热浪。跳跃越过光环。"
]
const LEAGUES=["浅滩巡检","远海接力","风暴远征"]
const BRACKETS=["SEA BREEZE","OPEN WATER","TYPHOON"]
const DIVISION=[
    "护甲与救助更强，适合熟悉航线。",
    "标准补给，变化的海况与机群。",
    "强化敌阵、加速光弹，巡航分数乘 1.45。"
]
const TIER=[.85,1.,1.45]
const CHIPS=["护舷","折返流","流星","夜航灯","逐电","落潮","回旋","冷却液","双重奏","远眺","金翎","互感","补给浮标","雪光","反照","风帆"]
const EN=["BULWARK","RETURN","METEOR","GUIDE","STRIKE","LOW TIDE","CYCLONE","COOLANT","DUO","HORIZON","FEATHER","COIL","BUOY","ICEBLINK","MIRROR","SAIL"]
const TEXT=[
    "护盾上限增加 42，恢复速度提高 20%。",
    "冲刺时回复 9 点护盾，冷却时间缩短。",
    "暴击使周围机体受到额外的电弧伤害。",
    "灯仔探测冷却减半，每次探测修复 25 点护盾。",
    "所有装备输出提高 22%。",
    "每次击毁回复 4 点体力和 7 点护盾。",
    "反制窗口延长，并击退周围的机体。",
    "换能速度提高 55%，收起的装备更快恢复。",
    "逆潮延长 2 秒，发动时回满全部装备。",
    "四米外的核心受到额外 35% 伤害。",
    "战利品吸引范围翻倍，击毁得分提高 20%。",
    "受到伤害时获得相当于损伤一半的逆潮能量。",
    "生命上限增加 40，入场时充满逆潮。",
    "首次命中未受损的机体会短暂冻结它。",
    "反制冷却减半，成功发动后补充当前装备。",
    "移动速度提高 24%，冲刺恢复加快 40%。"
]
const MOTIFS=["护盾","冲刺","连锁","灯仔","输出","续航","反制","换能","回声","核心","得分","潮能","体力","定身","反制","机动"]
const SPEECH=[["p01","p02"],["p03","p04"],["p05","p06"],["p07","p08"]]
var app
var available=[{},{},{}]
var best=[0,0,0]
var completions=[0,0,0]
var cleared=0
var last={}
var ticket=1
var cursor=0
var viewer="menu"
var previous="menu"
var record={}
var panel=0
var next_seeds=[0,0,0]
var chosen=0
var unlock_badge=false


func init(parent):
    app=parent
    var today=Time.get_date_dict_from_system()
    ticket=10000+posmod(today.year*373+today.month*39+today.day,89999)
    next_seeds=[ticket,ticket,ticket]


func valid(d):
    if typeof(d)!=TYPE_DICTIONARY or d.is_empty():return false
    for k in ["seed","level","stop","total","kills","restarts","slot"]:
        if not d.get(k) is int:return false
    if d.level<0 or d.level>2 or d.stop<0 or d.stop>3 or d.slot<0 or d.slot>5:return false
    if typeof(d.get("seconds")) not in [TYPE_FLOAT,TYPE_INT]:return false
    if not d.get("choice") is bool or not d.get("chips") is Array or not d.get("options") is Array:return false
    if not d.get("places") is Array or not d.get("roles") is Array or not d.get("effects") is Array:return false
    if d.places.size()!=4 or d.roles.size()!=4 or d.effects.size()!=4:return false
    for n in d.places+d.roles:
        if not n is int or n<0 or n>3:return false
    if d.places[3]!=3 or d.roles[3]!=3:return false
    if d.choice and (d.stop==3 or d.options.size()!=3):return false
    for r in d.effects:
        if not r is int or r<0 or r>=THREATS.size():return false
    for ch in d.options+d.chips:
        if not ch is int or ch<0 or ch>=CHIPS.size():return false
    return true


func read(cfg):
    var bookings=cfg.get_value("patrol","available",[])
    var high=cfg.get_value("patrol","best",[])
    var totals=cfg.get_value("patrol","trips",[])
    available=[{},{},{}]
    for i in range(3):
        if bookings is Array and i<bookings.size() and valid(bookings[i]) and bookings[i].level==i:
            available[i]=bookings[i].duplicate(true)
        if high is Array and i<high.size() and high[i] is int:best[i]=maxi(0,high[i])
        if totals is Array and i<totals.size() and totals[i] is int:completions[i]=maxi(0,totals[i])
    var mask=cfg.get_value("patrol","charted",0)
    if mask is int:cleared=mask&15
    var report=cfg.get_value("patrol","report",{})
    if valid(report):last=report.duplicate(true)


func write(cfg):
    cfg.set_value("patrol","available",available)
    cfg.set_value("patrol","best",best)
    cfg.set_value("patrol","trips",completions)
    cfg.set_value("patrol","charted",cleared)
    cfg.set_value("patrol","report",last)


func active():
    return not available[cursor].is_empty()


func shuffle_array(items,r):
    var result=items.duplicate()
    for i in range(result.size()-1,0,-1):
        var pos=r.randi_range(0,i)
        var item=result[i]
        result[i]=result[pos]
        result[pos]=item
    return result


func layout(code,league):
    var r=RandomNumberGenerator.new()
    r.seed=code*93193+league*187+5117
    var maps=shuffle_array([0,1,2],r)
    var missions=shuffle_array([0,1,2],r)
    var effects=shuffle_array([0,1,2,3,4,5],r).slice(0,4)
    if league==0:
        effects[0]=4
        effects[1]=4
    maps.append(3)
    missions.append(3)
    return {"seed":code,"level":league,"places":maps,"roles":missions,"effects":effects,
        "stop":0,"choice":false,"options":[],"chips":[],"total":0,"kills":0,"seconds":.0,"restarts":0,
        "slot":app.atlas.favorite,"recent_gain":0,"recent_kills":0,"recent_time":.0,"bonuses":0}


func itinerary():
    if active():return available[cursor]
    return layout(next_seeds[cursor],cursor)


func open():
    previous=app.state
    viewer="play" if app.atlas.on_ship() else "menu"
    cursor=clampi(int(app.config.level),0,2)
    for offset in range(3):
        var k=posmod(cursor+offset,3)
        if not available[k].is_empty():
            cursor=k
            break
    app.show_state("contract")
    app.ui.selection=cursor


func overview():
    app.show_state("contract")
    app.ui.selection=cursor


func shuffle():
    # Generate a preview without altering a running ticket.
    next_seeds[cursor]=10000+posmod((next_seeds[cursor]*1664525+1013904223),90000)


func start(i):
    if i<0 or i>2:return
    cursor=i
    if not active():
        available[i]=itinerary()
        app.write_profile()
    if available[i].choice:app.show_state("draft")
    else:launch()


func launch():
    var d=available[cursor]
    var map=d.places[d.stop]
    if app.testing:print("PATROL START ",d.seed," stop=",d.stop," map=",map," work=",d.roles[d.stop]," effect=",d.effects[d.stop]," chips=",d.chips)
    app.atlas.begin_voyage({"chapter":map,"patrol":true,"difficulty":d.level,"slot":d.slot,"camp":0})


func lost():
    if not active():return
    available[cursor].restarts+=1
    app.write_profile()


func arrive(w):
    var data=available[cursor]
    if not valid(data) or data.choice:return
    var stage=data.stop
    cleared|=(1<<data.places[stage])
    var n=data.level
    data.recent_time=w.seconds
    data.recent_kills=w.kills
    var chain=mini(w.best_chain,22)
    var extra=roundi(maxf(.0,140.-w.seconds)*33.7)+maxi(0,roundi(2901.-w.damage_taken*7.))+chain*84
    if w.damage_taken<1.:extra+=1666
    data.bonuses=extra
    data.recent_gain=roundi((w.score+extra)*TIER[n])
    data.total+=data.recent_gain
    data.kills+=w.kills
    data.seconds+=w.seconds
    data.slot=w.pilot.selected
    if app.testing:print("PATROL PORT ",stage," kills=",w.kills," bonus=",extra," total=",data.total," contacts=",w.connects," shots=",w.shots," time=",snappedf(w.seconds,.01))
    if stage==3:
        data.choice=false
        data.final_score=maxi(1,data.total-750*data.restarts)
        data.rank=grade(data)
        data.previous_best=best[n]
        best[n]=maxi(data.final_score,best[n])
        unlock_badge=completions.max()==0
        completions[n]+=1
        last=data.duplicate(true)
        available[n]={}
        app.write_profile()
        app.show_state("landfall")
        if app.testing:print("PATROL HOME rank=",last.rank," earned=",last.final_score," records=",best)
    else:
        var draft_rng=RandomNumberGenerator.new()
        draft_rng.seed=data.seed*1763+stage*1121+n*117
        var pool=[]
        for i in CHIPS.size():
            if i not in data.chips:pool.append(i)
        data.choice=true
        data.options=shuffle_array(pool,draft_rng).slice(0,3)
        app.write_profile()
        app.show_state("draft")


func take(i):
    if i<0 or i>=3 or not active():return
    var d=available[cursor]
    if not d.choice or d.stop>=3:return
    d.chips.append(d.options[i])
    d.choice=false
    d.options.clear()
    d.stop+=1
    app.write_profile()
    launch()


func grade(d):
    var total=d.final_score/TIER[d.level]
    if total>=81500 and d.restarts==0:return "S"
    if total>=65500:return "A"
    if total>=50300:return "B"
    return "C"


func back():
    match app.state:
        "contract":
            if app.atlas.on_ship():app.focus_game()
            else:app.home()
        "charter_detail","reroute":overview()
        "draft","landfall":app.home()
        "voyage_log":app.focus_game()
        _:return false
    return true


func command(key,i):
    match key:
        "contract":open()
        "details":
            cursor=clampi(i,0,2)
            app.show_state("charter_detail")
        "season":start(i)
        "mix":
            if not active():shuffle()
        "date":
            if not active():next_seeds[cursor]=ticket
        "reroute":
            if active():app.show_state("reroute")
        "reset_route":
            available[cursor]={}
            app.write_profile()
            shuffle()
            app.show_state("charter_detail")
        "chip":take(i)
        "another":
            app.home()
            cursor=last.level
            shuffle()
            app.show_state("charter_detail")
        "detail_log":app.show_state("voyage_log")
        _:return false
    return true
