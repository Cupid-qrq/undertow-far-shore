extends RefCounted

# All gameplay, model rigging, workshop and HUD read the same catalogue.
const IDS=["kite","boiler","peregrine","pisces","canticle","eclipse"]
const TITLE=["折光","烬潮","针星","双鲤","鲸歌","蚀日"]
const CODE=["KITE","BOILER","PEREGRINE","PISCES","CANTICLE","ECLIPSE"]
const NUM=["03","11","17","22","05","00"]
const CATEGORY=["连发折射器","高压热浪","长距星针","双生闪光","谐振电弧","引力漩涡"]
const LINE=[
    "成对的陶瓷翼片交替开合。连续命中同一个核心，光束会逐渐增强。",
    "近距离释放一道扇形热浪。命中能把小型机体震开，贴近时威力最高。",
    "单发星针可以穿过多台机体。精确命中核心时返还能量。",
    "左、右两枚鱼形装置接力放光。移动更快，冲刺时恢复储能。",
    "引导一束持续的电弧，在相邻机体间跳跃。能量传回时修复自身护盾。",
    "向前抛出一颗微型奇点。它会聚拢周围的机体，随后坍缩。"
]
const HISTORY=[
    "舷号 03。渔民用它在厚雾里给后船引路。白鹭号的那一件，左边的铭牌是林川补的。",
    "灯塔的锅炉停了十七年。储热腔还能把一滴雨留在沸腾的那一刻。",
    "山顶观测台的寻星仪。小满小时候把上面第一个刻度叫作回家。",
    "夜市老板养过两条锦鲤。停电后，他把鱼的游姿录进了这对小东西。",
    "鲸群在海底相隔百里，也能听到彼此呼吸。这只共鸣环能让人听见它们的合唱。",
    "环心留下的最后一颗黑珍珠。透过它看故乡，所有的灯都还亮着。"
]
const CAP=[36,9,6,42,72,4]
const PERIOD=[.084,.54,.822,.062,.077,1.065]
const VENT=[1.24,1.52,1.62,1.12,1.58,1.93]
const DMG=[21.,18.,172.,16.,16.,227.]
const TONE=["58efff","ffaa39","ac8bff","ff5262","53ffd1","ba77ff"]
const PAINT=["ee4015","e57c19","5a3eb1","d82b29","0c877b","a65fce"]
const BODY=["dce2da","a7351b","394956","ebe6cc","eaddbe","423652"]
const PULSE=["cyan","ember","violet","rose","lime","violet"]
const ZOOM=[51.,56.,24.,58.,53.,46.]
const OFFSET=[
    Vector3(.211,-.219,-.449),Vector3(.224,-.227,-.482),Vector3(.196,-.225,-.484),
    Vector3(.253,-.195,-.456),Vector3(.225,-.234,-.461),Vector3(.253,-.253,-.502)
]
const AIM=[
    Vector3(0,-.112,-.386),Vector3(.027,-.156,-.442),Vector3(0,-.154,-.394),
    Vector3(.14,-.152,-.438),Vector3(.132,-.195,-.48),Vector3(.148,-.209,-.478)
]
const LENGTH=[.558,.501,.833,.414,.601,.637]
const RISE=[.97,2.24,2.89,.68,.27,2.86]
const WRIST=[
    Vector3.ZERO,Vector3(0,-.033,-.02),Vector3(.01,.009,-.071),
    Vector3.ZERO,Vector3(.007,-.008,-.084),Vector3(-.019,-.054,-.022)
]
const SKINS=["原厂","白鹭","月汐","珊瑚","鎏金","极光","曳日","霜鹤"]
const COATS=[
    [],["f76a20","ddfbf5","ddd9ca"],["3267a9","86edff","141f37"],["f33e50","ff9368","f1b0a1"],
    ["ffc46a","ffe695","1b242e"],["38dbb4","be8dff","233153"],["df2125","ffc454","281920"],["84edf8","ea3317","dae5ff"]
]
static func pigments(id,skin=0):
    if skin>0 and skin<COATS.size():return COATS[skin]
    return [PAINT[id],TONE[id],BODY[id]]
