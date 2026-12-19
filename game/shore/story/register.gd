extends RefCounted

const NAMES=["HERMIT","SKATE","BELLMAN","MEDUSA","PRISM","BASTION","WARDEN","COURIER","SCRIBE","SPARK","SNOW OWL","PAPER CRANE","ORRERY","MANTA","NAUTILUS","WIND BELL"]
const FAMILY=["潮间带搬运","航道测绘","沉船搜救","近海维修","信标校准","桥梁维护","灯塔守卫","跨海邮龙","记忆存储","植被授粉","雪山测绘","空中邮差","海上授时","洋流检测","深海采样","气象观测"]
const BEHAVIOR=[
    "抬起前螯，随后沿地面扑来。",
    "在空中横移，双翼展开时会放出三束光。",
    "潜盔转向后，会连续送出三枚短促的光弹。",
    "用紫色光丝修复附近受损的机体。",
    "以红线标记光路，蓄满后照亮整个通道。",
    "厚甲能削弱普通命中。它会交替发出震波与扇形光弹。",
    "六条长腿护住灯室。钟声响起时，近海会升起震波。",
    "龙首引领二十二节脊椎，能在列车上方拐出急弯。",
    "展开双翼抄录记忆。掌心的光纹会分成两道弧线。",
    "体型小，常在低处集群出现。靠近后会突然加速。",
    "在高处盘旋，滑向一旁，留下一圈冰蓝色的光。",
    "先投下三道光，再向侧面滑翔。尾翼轻颤时会折返。",
    "四重星轨围绕日心反向旋转。八枚日冕会同时亮起。",
    "展鳍后能快速横移，用五道青光划出一片水幕。",
    "螺壳离开水面时，会在脚下投出潮汐标记。",
    "成对的铃声会引发两道光脉冲。喜欢出现在屋檐下方。"
]
const FIELD=[
    "它们把搁浅的贝壳按大小排好。最小的那枚永远留在原地。",
    "翼面上刻着浅滩的旧海图，多了一座地图上没有的岛。",
    "潜盔里始终存着一口气。林川说，那是留给最后一个人的。",
    "修不好同伴时，它们会守在旁边。电量耗尽也不肯走。",
    "雾大的夜晚，渔民靠它折出的第三道光认路。",
    "背甲下有几颗没掉完的螺丝。晃起来，像新年的爆竹。",
    "每隔六十秒，它就把所有窗户点亮一次。海面上能看见一个家。",
    "最后一节车厢里放着一只邮袋。里面是十七年来的退信。",
    "它会忘掉每一张面孔，但始终认得按下录音键的声音。",
    "一盏灯虫照不亮整座庭院。它们学会了等彼此。",
    "大雪封山前，天文台把回家的方位刻在它的左眼里。",
    "没人要求它们折起翅膀。那是它们自己学会的睡姿。",
    "日晷上有两个正午。一个属于海面，另一个属于沉没的城。",
    "它的背面有一道浅白的弧线。每年春天，那道弧线都会长一点。",
    "空腔里保存的第一件样品，是一段寄给海面的鲸歌。",
    "海风停下来的那年，它们合力把港口所有风铃摇了一遍。"
]
const COUNT=16
var visits=[]
var defeats=[]
var cores=[]
var changed=false
var focus=0
var marked=false
var previous="menu"
var index0=0
var grant=false


func _init():
    for entries in [visits,defeats,cores]:
        entries.resize(COUNT)
        entries.fill(0)


func read(cfg):
    var data=[visits,defeats,cores]
    for i in 3:
        var values=cfg.get_value("survey",["sightings","restored","precise"][i],[])
        data[i].fill(0)
        if not values is Array:continue
        for j in mini(values.size(),COUNT):
            if values[j] is int:data[i][j]=clampi(values[j],0,9999999)
    changed=false
    grant=false


func write(cfg):
    cfg.set_value("survey","sightings",visits)
    cfg.set_value("survey","restored",defeats)
    cfg.set_value("survey","precise",cores)


func record(i,clear=false,crit=false):
    if i<0 or i>=COUNT:return
    if not clear:visits[i]+=1
    else:
        defeats[i]+=1
        if crit:cores[i]+=1
        if defeats[i]==1 and count()==COUNT:grant=true
    changed=true


func count():
    var n=0
    for k in defeats:
        if k>0:n+=1
    return n
