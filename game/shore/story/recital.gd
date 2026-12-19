extends RefCounted

# A score is stored per piece. Calibration changes only the local listening
# clock. The game never writes this page to a voyage or patrol checkpoint.
const MAPS=["autumn","fair","crucible"]
const PLACES=["朱弦观","天街渡口","残阳熔炉"]
const TRACK=[10,1,11]
const TEMPOS=[108,116,124]
const PIECES=["林中信使","今夜不打烊","逐日"]
const MARKS=["春燕","锦鲤","乌金"]
const INKS=["61fbfc","ffc061","ff7195"]
const NAMES=["掠影","回旋","飞燕"]
const PALETTES=[6,8,9]
const BARS=[24,32,40]
# 8 subdivisions per measure. L is a pass, R a loop, X a fresh draw.
# Each group covers four measures, repeated phrases gain syncopation.
const STEPS=[
    ["L...L...","R...R...","L...R...","L.......",
     "L.L.L...","R...L...","R...L.L.","R.......",
     "X...L...","L.L.R...","L...R...","L.L.X...",
     "R...L.L.","R...L...","L.L.L...","X.......",
     "L.R.L...","L.L.R...","L.R.X...","R...X...",
     "L.L.L.R.","X...L.L.","R...L.R.","X......."],
    ["L.L.R...","L.L.R...","L...R.L.","X...R...",
     "L.L.L.R.","L...L.R.","L.R.L...","R...X...",
     "X...L.R.","L.L.R...","L...R.L.","X.L.L...",
     "L..LR...","R.L.L...","X.L.R...","L.R.L...",
     "L.L.R.L.","R...X...","L.L.R.L.","R...X...",
     "L..L..R.","L..L..R.","X...L.L.","L...R...",
     "L.L.R.L.","L.R.X...","L.R.X.L.","R.L.L...",
     "L.L.L.R.","X...L.R.","L..LR...","X......."],
    ["L.L.L.R.","X...L.L.","L.R.L.R.","X...R...",
     "L..LR.L.","L..LR...","X.L.R.L.","R.L.X...",
     "X.R.L.L.","R...L.R.","X.R.L.L.","R...L.R.",
     "L.L.R.L.","L..L..R.","L.L.R.L.","L..L..R.",
     "R...L.R.","L.L.R...","X...L.R.","L..L..X.",
     "R.L.L.R.","L.R.X...","R.L.L.R.","L.R.X...",
     "L..LR.L.","L..LR.L.","X.L.L.R.","L.R.X...",
     "L.L.R.X.","R.L.L.R.","L.L.R.X.","R.L.L.R.",
     "X...L.R.","L.L.L.R.","X.L.L.R.","L..LR.L.",
     "L.R.L.R.","X.R.L.R.","X.R.L.R.","X......."]]
var best=[0,0,0]
var chain=[0,0,0]
var played=[0,0,0]
var perfect=[0,0,0]
var delay=0
var index=0
var previous="menu"
var previous_id=0


func read(cfg):
    for k in ["best","chain","played","perfect"]:
        var values=cfg.get_value("recital",k,[])
        if values is Array and values.size()==3:
            for i in 3:
                if values[i] is int:get(k)[i]=clampi(values[i],0,999999)
    var d=cfg.get_value("recital","delay",0)
    delay=clampi(d,-200,200) if d is int else 0


func write(cfg):
    for k in ["best","chain","played","perfect","delay"]:
        cfg.set_value("recital",k,get(k))


func chart(n):
    var result=[]
    var measure=0
    for bar in STEPS[n]:
        for i in 8:
            var k="LRX".find(bar[i])
            if k>=0:
                var beat=4.*(measure+2)+i*.5
                result.append({"beat":beat,"at":beat*60./TEMPOS[n],"key":k})
        measure+=1
    return result


func invoke(owner,k,i):
    var a=owner.app
    match k:
        "recital":
            if a.world:return true
            previous=a.state
            previous_id=a.ui.selection
            a.show_state("recital")
            a.ui.selection=index
        "meet","sketch":
            if a.world:return true
            index=clampi(i,0,2)
            owner.begin_voyage({"recital":true,"improv":k=="sketch","chapter":index,"slot":owner.favorite,"difficulty":0})
        "delay":
            delay=clampi(delay+i,-200,200) if i!=0 else 0
            a.write_profile()
        "return_score":
            if a.world:a.home()
            previous="menu"
            previous_id=0
            a.show_state("recital")
            a.ui.selection=index
        _:return false
    return true


func back(a):
    if a.state=="recital":
        a.show_state(previous)
        a.ui.selection=previous_id
        return true
    if a.state=="coda":
        invoke(a.atlas,"return_score",0)
        return true
    return false
