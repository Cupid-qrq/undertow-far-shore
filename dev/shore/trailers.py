"""Edit decision lists for the three 1080p60 presentation films.
Capture the source material first with dev/shore/film.py.
"""
from cut import *
sys.path.insert(0,str(Path(__file__).parent/'dub'))
from timedtext import trim,register_moves


def in_game(edit,key,start,length,db,**kw):
    a,span=trim(key,start,length)
    return edit.add(key,a,span,db,**kw)


def petrel():
    e=Timeline("Petrel","逆潮 · 远岸    /    潮刃与燕回")
    e.chapter("浮灯市    /    原速")
    # One uninterrupted passage with dialogue, in-game music and unmodified timing.
    x=in_game(e,"petrel",.383,17.40,-1.,fi=.085,fo=.17)
    x.plate(73,72,398,264,DARK,62,0.,3.37)
    x.imprint("07    /    PETREL","潮刃","浮灯市    /    原速",MINT,hold=3.375)
    x.plate(82,941,262,60,DARK,43,3.62,6.22)
    x.title("左键   /   连挥",213,971,33,SONG,CREAM,start=3.62,end=6.22)
    x.plate(82,941,262,60,DARK,43,6.36,8.6)
    x.title("右键   /   回旋",213,971,33,SONG,GOLD,start=6.36,end=8.6)
    x.plate(82,941,262,60,DARK,43,10.33,14.92)
    x.title("X   /   切刀",213,971,33,SONG,MINT,start=10.33,end=14.92)
    e.chapter("燃灯屿    /    半速回放")
    start=e.n/FPS
    x=e.add("lapis",.395,6.525,-90.,.5,fi=.153)
    x.plate(80,83,481,109,DARK,59,0,3.97)
    x.title("燃灯屿   /   半速回放",110,119,37,SONG,CREAM,4,2.,end=3.97)
    x.title("120  FPS     /     HALF SPEED",111,162,27,TALL,GOLD,4,3.,end=3.97)
    for s,key in [(.355,"wake"),(1.032,"catch"),(2.12,"return"),(2.776,"wake"),(3.29,"catch"),(3.826,"return"),(4.322,"wake"),(4.991,"catch"),(5.718,"edge0")]:
        e.place("petrel_"+key,start+s,-5.2)
    e.add("glide",4.24,8.814,-90.,.5)
    e.place('place_0',start,-12.6,len0=6.66,fo=.21)
    e.place('place_1',start+6.31,-13.26,len0=9.412,fi=.31,fo=.33)
    for s,key in [(.131,"edge0"),(.532,"edge1"),(.989,"edge2"),(1.56,"play"),(4.47,"play"),(5.462,"catch"),(6.71,"edge3"),(7.742,"edge0"),(8.232,"edge1"),(8.456,"edge2")]:
        e.place("petrel_"+key,start+6.525+s,-4.82)
    e.place('master/11',start,-3.481,start=12.06,len0=15.383,fi=.33,fo=.52)
    e.chapter("蓝线快车    /    原速")
    x=in_game(e,"station",7.982,9.813,-1.,fo=.279)
    x.plate(81,84,359,104,DARK,70,0,3.251)
    x.title("蓝线快车    /    原速",111,132,32,SONG,CREAM,4,1.,end=3.251)
    e.chapter("燕回    /    潮刃试演")
    e.add("solstice",5.116,5.043,0.,fi=.214)
    e.add("show",9.714,8.432,.0)
    e.add("salute",8.64,6.131,.0,fo=.36)
    e.chapter("远岸")
    start=e.n/FPS
    x=e.add("map1",6.007,4.21,-90.,fi=.18)
    x.credits()
    x.title("主菜单    /    燕回      ·      装备工坊    /    随身配置",960,871,33,SONG,MINT,5,3.,1.01)
    e.place("place_1",start,-6.,len0=4.135,fo=.93)
    e.place("petrel_play",start+.1,-3.)
    e.place("petrel_catch",start+.58,-4.)
    e.place("postmark",start+.68,-4.8)
    register_moves(e)
    return e


def gameplay():
    e=Timeline("Gameplay","逆潮 · 远岸    /    实机航行记录")
    # These longer cuts preserve the rendered HUD, dialogue and mix.
    e.chapter("燃灯屿    /    林小满的第一封信")
    in_game(e,"suit",.47,22.906,-.88,fi=.286,fo=.19)
    e.chapter("晒网滩与旧街")
    in_game(e,"letter",.45,37.167,-1.29,fi=.085,fo=.23)
    e.chapter("浮灯市    /    海上影院")
    in_game(e,"tickets",.426,35.405,-1.3,fi=.084,fo=.244)
    e.chapter("潮刃    /    常驻近战")
    # Same market as the preceding passage. Do not repeat w05/w06.
    # The clean take has no HUD and its gestures retain the original timing.
    blade_at=e.n/FPS
    e.add("petrel",.707,9.247,-90.,fi=.226,fo=.154)
    e.place("place_1",blade_at,-10.4,start=12.7,len0=9.242,fi=.124,fo=.248)
    e.place("master/03",blade_at,-4.9,start=36.69,len0=9.24,fi=.203,fo=.289)
    # Motion/Wings shares this exact gesture timeline, timed to the first X.
    # Its stereo track contains the action events alone, with no dialogue.
    e.place('motion/foley',blade_at,-3.281,len0=9.239,fi=.034,fo=.171)
    e.chapter("蓝线快车    /    横越两列车")
    in_game(e,"skyway",11.953,16.992,-1.83,fi=.117)
    in_game(e,"railcar",7.721,16.811,-1.7,fo=.135)
    in_game(e,"serpent",.46,22.602,-1.67,fi=.084,fo=.277)
    e.chapter("苔庭    /    两岸水闸")
    in_game(e,"lift",7.436,16.143,-1.66,fi=.173,fo=.241)
    e.chapter("凝海天文台    /    星图校准")
    in_game(e,"winter",1.167,23.788,-1.5,fi=.238,fo=.214)
    e.chapter("天海之间    /    昨日与今天")
    in_game(e,"echo",.64,13.387,-1.09,fi=.267,fo=.281)
    e.chapter("逐浪救援    /    船厂、海峡与驾驶台")
    # The ferry calls just as the first beacon lights up. Follow the call
    # across the cut into the captain's reply before the storm arrives.
    in_game(e,"shore",1.5,22.936,-1.746,fi=.091,fo=.101,style="fade=t=in:st=0.101:d=0.118")
    in_game(e,"evening",4.83,9.91,-1.2,fi=.088,fo=.131)
    in_game(e,"fleet",14.952,12.39,-1.2,fi=.14,fo=.182)
    e.chapter("鲸眠港    /    收音站与冥灯")
    in_game(e,"deep",3.95,12.106,-.7,fi=.253,fo=.159)
    in_game(e,"moon",2.114,17.06,-1.3,fi=.086,fo=.369)
    e.chapter("燕回    /    今夜不打烊")
    e.add("show",1.014,17.959,-.48,fi=.261,fo=.481)
    e.chapter("白鹭号    /    远岸")
    t=e.n/FPS
    x=e.add("map10",16.968,4.877,-80.,fi=.237)
    x.credits()
    x.title("逆潮    /    远岸    ·    实机航行记录",960,857,35,SONG,CREAM,5,2.3,.912)
    e.place("place_7",t,-3.,len0=x.dur,fo=.827)
    e.place("seabird_choir",t,-6.,start=.49,len0=x.dur,fi=.52,fo=1.19)
    register_moves(e)
    return e


def feature():
    e=Timeline("UNDERTOW-FarShore","逆潮 · 远岸    /    海在的地方")
    # 40 bars in D minor, bar 20 falls into a pocket of quiet below the waves.
    bar=240./99.
    def shot(n,key,start,db=-85.,**kw):
        # Cut in rhythm without bleeding fragmented in-game conversation into
        # the voiceover. All action sounds in these shots are re-cued below.
        if key not in ('show','solstice','salute'):db=-90.
        return e.to(key,start,n*bar,gain=db,**kw)
    def fx(n,key,db=-9.,length=0.,at=0.,fade=.176,reverse=False):
        e.place(key,n*bar,db,at,length,.041,fade,reverse=reverse)
    e.chapter("第一乐章    /    呼叫")
    shot(2.,"map0",.362,fi=.967)
    shot(3.25,"map0",7.343)
    shot(5.,"map10",.68)
    shot(6.,"map0",17.6)
    shot(7.5,"map1",.646)
    shot(9.,"map1",6.193)
    shot(10.,"map1",12.393)
    e.chapter("第二乐章    /    换乘")
    shot(11.,"fisher",4.94,-11.)
    shot(12.,"koi",4.047,-13.)
    shot(13.,"koi",20.314,-14.)
    shot(14.,"glide",.431,-90.)
    shot(15.,"map2",1.89)
    shot(16.,"map2",6.333)
    shot(17.,"skyway",18.982,-9.)
    shot(18.,"railcar",4.102,-10.)
    shot(19.25,"map2",17.344)
    shot(20.,"serpent",6.69,-10.,fo=.38)
    e.chapter("第三乐章    /    海的另一面")
    shot(21.5,"map11",.573,fi=.479)
    shot(22.5,"map11",6.737)
    shot(23.5,"map11",12.012)
    shot(24.5,"map3",.732)
    shot(25.5,"map3",12.732)
    shot(26.5,"map3",7.84)
    shot(27.25,"map6",12.435)
    shot(28.,"solstice",8.929,-15.)
    shot(28.75,"show",11.128,-12.)
    shot(29.5,"map9",17.929)
    shot(30.5,"boss",16.53,-12.)
    shot(31.5,"map7",12.494)
    shot(32.5,"moon",10.922,-11.)
    shot(33.5,"fleet",10.941,-14.)
    shot(34.,"fleet",22.882,-12.)
    shot(35.,"evening",9.039,-13.)
    shot(36.,"echo",8.146,-13.)
    shot(37.,"map5",18.737,fo=.177)
    e.chapter("第四乐章    /    回音")
    shot(38.5,"map4",.936,fi=.256)
    shot(39.5,"map4",7.847)
    shot(41.25,"map5",11.966)
    shot(42.75,"map10",17.51)
    logo=shot(44.75,"map0",.407,fi=.37)
    logo.credits()
    # Diegetic sound and the restored answerphone form a dialogue over the
    # original full-length score. Long sustained layers are faded at the cut.
    e.place("master/07",.0,-2.2,fi=.234,fo=.54)
    fx(0.,"place_0",-6.,10.762,1.,.934)
    fx(1.91,"engine_call",-14.)
    fx(2.91,"place_7",-7.,7.169,0.,.55)
    fx(3.21,"engine_spray",-13.,4.27)
    fx(5.89,"place_1",-10.,11.361,.78,.537)
    fx(8.96,"chirp",-8.)
    fx(9.90,"swoop",-9.)
    fx(11.4,"align",-10.)
    fx(12.88,"petrel_return",-5.)
    fx(13.093,"petrel_wake",-1.)
    fx(13.24,"petrel_catch",-3.1)
    fx(13.577,"petrel_return",-4.51)
    fx(13.63,"petrel_wake",-4.)
    fx(13.75,"petrel_catch",-4.1)
    fx(13.98,"place_2",-8.,10.62,0.,.67)
    fx(14.83,"engine_call",-8.)
    fx(15.92,"dash",-7.)
    fx(17.884,"rift",-7.2)
    fx(18.74,"wave",-8.)
    fx(19.414,"shatter",-9.)
    fx(19.9,"place_9",-5.,9.163,0.,1.137)
    fx(20.47,"polar",-10.)
    fx(22.69,"scan",-11.)
    fx(23.39,"place_3",-7.,8.82,0.,1.13)
    fx(24.73,"chirp",-13.)
    fx(26.379,"petrel_wake",-7.)
    fx(27.45,"petrel_catch",-8.)
    fx(28.54,"pulse",-10.)
    fx(28.711,"rift",-9.)
    fx(30.281,"bloom_5",-10.)
    fx(31.421,"scan",-10.)
    fx(32.342,"engine_spray",-6.,6.768,0.,.917)
    fx(32.545,"place_1",-8.,4.162,.96,.83)
    fx(33.37,"gate",-6.)
    fx(34.78,"swoop",-7.)
    fx(35.85,"wave",-7.)
    fx(36.12,"arrival",-12.)
    fx(36.88,"place_4",-7.,5.946,3.,.914)
    fx(39.18,"place_5",-11.,6.273,1.6,.74)
    fx(39.04,"seabird_choir",-5.,12.619,.47,3.64)
    fx(41.1,"place_7",-7.,8.78,0.,.849)
    fx(42.52,"engine_spray",-10.,4.984,.0,2.35)
    fx(42.71,"petrel_play",-6.)
    fx(43.02,"postmark",-7.)
    for n,key,db in [(10.1,"far_0",-11.8),(10.3,"far_0",-13.3),(10.63,"critical",-14.),
        (11.23,"far_3",-12.37),(11.47,"far_3",-13.11),(12.445,"chirp",-12.),
        (16.21,"tether",-9.25),(16.414,"swoop",-12.66),(17.14,"far_4",-9.1),
        (17.616,"far_4",-9.7),(19.372,"bloom_2",-10.96),(30.03,"far_4",-9.57),
        (30.29,"critical",-14.38),(32.118,"bloom_4",-10.89),(33.195,"engine_call",-13.58),
        (34.65,"engine_spray",-8.3),(35.054,"bloom_5",-8.32)]:
        fx(n,key,db)
    e.voice("o01",.783,-1.5)
    e.voice("o02",5.321,-2.54)
    e.voice("o05",11.413,-1.83)
    e.voice("o06",15.047,-1.83)
    e.voice("o07",18.661,-1.5)
    e.voice("o14",49.67,-1.13)
    e.voice("o15",90.177,-1.372)
    e.voice("o16",94.434,-1.15)
    register_moves(e)
    return e


EDITS={'blade':petrel,'gameplay':gameplay,'trailer':feature}
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('targets',nargs='+',choices=EDITS.keys())
    p.add_argument('--list',action='store_true')
    p.add_argument('--preview',type=int,nargs='+')
    p.add_argument('--sound',action='store_true')
    p.add_argument('--verify',action='store_true')
    p.add_argument('--threads',type=int,default=6)
    p.add_argument('--at',type=float,default=1.31)
    opt=p.parse_args()
    for target in opt.targets:publish(EDITS[target](),opt)
