extends "res://shore/world/flotilla.gd"

# A ship moving in a local inertial frame. Interactive objects use the same
# world coordinates as their physical handles, chart, miniature and turntable.
const LOG=preload("res://shore/story/logbook.gd")
const Rig=preload("res://shore/crew/equipment.gd")
const FRONT=-11.61
const AFT=3.83
const CABIN=5.18
const CEILING=12.217
var stations=[]
var highlight=0
var tools=[]
var trophies=[]
var map_pieces=[]
var turntable=[]
var signals=[]
var display_lamps=[]
var scenario=0
var reel_arm
var range_station
var tape_kiosk
var aft_cam
var last_filter=.0
var range_light
var tally
var night=false
var miniature
var pod
var whales=[]
var spray=[]
var instruments=[]


func plan():
    return ["launch","form","engine","saloon","gallery","bridge","mast","training","stations_set"]


func launch():
    ship_paint()
    sea(true)
    hull_set=souvenir("cutter",ZERO,.0,"fc521c")
    frame(Vector3(-28.,16.,-38.),Vector3(.0,6.,.0),64.)
    frame(Vector3(28.,22.,37.),Vector3(.0,5.61,.0),61.)
    frame(Vector3(.0,5.48,17.),Vector3(.0,7.22,.0))
    frame(Vector3(.0,5.27,3.361),Vector3(.0,5.12,-5.81))
    frame(Vector3(-2.48,5.21,-4.1),Vector3(-4.6,4.88,-5.82),52.)
    frame(Vector3(2.4,5.31,-2.6),Vector3(4.53,5.01,-4.71),59.)
    frame(Vector3(.0,9.683,.665),Vector3(.0,9.61,-9.15),63.)
    frame(Vector3(.24,9.688,-5.84),Vector3(.0,9.13,-9.42),57.)
    frame(Vector3(-6.46,5.31,6.58),Vector3(-6.19,6.83,-9.03))
    frame(Vector3(1.34,5.25,-16.25),Vector3(-1.,5.37,-26.81))
    frame(Vector3(.0,5.3,-26.),Vector3(.0,7.38,-7.3))
    frame(Vector3(.0,5.31,9.41),Vector3(.0,6.4,29.))
    frame(Vector3(-2.48,5.19,-8.24),Vector3(-4.16,5.1,-9.41),61.)
    frame(Vector3(-1.52,6.483,-3.3),Vector3(-.06,4.33,-4.24),52.)
    frame(Vector3(5.72,10.16,-1.91),Vector3(1.,9.8,-12.5))
    frame(Vector3(.31,5.46,-9.2),Vector3(-.24,4.99,1.9))
    frame(Vector3(4.,5.19,12.83),Vector3(3.77,8.71,2.22))
    frame(Vector3(2.7,5.61,-7.),Vector3(4.42,5.49,-4.81))
    frame(Vector3(2.,9.69,-7.31),Vector3(2.4,9.39,-9.71),63.)
    frame(Vector3(-27.,10.,31.),Vector3(.0,6.91,1.7),73.)


func form():
    ground(Vector3(0.,DECK,1.8),15.14,41.76,"deckmat",.115)
    for j in range(HULL_LINE.size()-1):
        var a=HULL_LINE[j]
        var b=HULL_LINE[j+1]
        var d=b[0]-a[0]
        for s in [-1.,1.]:
            var v=Vector3(s*a[1]*.983,DECK,a[0])
            var u=Vector3(s*b[1]*.983,DECK,b[0])
            guard(v,u,1.924,true,1.115)
            tube(v+UP*.084,u+UP*.084,.183,"orange")
            tube(v+UP*1.132,u+UP*1.132,.092,"brass")
            if absf(a[0]+9.)<.1:
                board("白 鹭   17",Vector3(s*7.712,2.39,4.6),.516,Q*s,"fff0cd",false)
        if b[0]<=-19. or a[0]>=22.6:
            var strips=maxi(1,ceili(d/.46))
            for i in strips:
                var u=(i+.5)/strips
                var width=maxf(.21,lerpf(a[1],b[1],u)-.057)
                ground(Vector3(.0,DECK,lerpf(a[0],b[0],u)),width*2.,d/strips+.006,"deckmat",.11)
    guard(Vector3(-4.6,DECK,26.03),Vector3(4.6,DECK,26.03),1.4)
    for s in [-1.,1.]:
        for j in range(8):
            var z=-17.74+j*5.31
            var p=Vector3(s*7.32,DECK,z)
            var mast=p+UP*1.36
            tube(p,mast,.123,"galv")
            tube(mast,mast+UP*.117,.172,"jade" if s>0 else "ruby")
            if j%2:ship_light(mast,"63fff9" if s>0. else "ff3821",1.57,3.2)
            if j in [1,3,5,7]:
                souvenir("float",p+UP*.741-EAST*s*.046,-s*Q,"ff5b28",1.042)
            if j in [1,2,5,6]:
                tube(p+EAST*s*.61-UP*2.4,p+EAST*s*.61-UP*.34,.683,"rubber")
                line(p+UP*.721,p+EAST*s*.61-UP*.41,.039,"brass")
        for z in [-16.,14.51,20.21]:
            var b=Vector3(6.81*s,DECK,z)
            souvenir("skiff_case",b,-Q if z<.0 else (.0 if s>0. else PI),"f5691c",.91)
            collision(b+UP*.46,Vector3(.815,.987,2.471))
        for i in 41:
            var q=Vector3(5.71*s,DECK+.012,-18.8+i*.968)
            box(q,Vector3(.071,.019,.664),"stripe",ZERO,false)
        for j in 4:
            var p=Vector3(5.6*s,DECK,-15.4+j*8.41)
            line(p,p+UP*3.157,.11,"hand")
            tube(p+UP*2.9,p+UP*3.3,.214,"lamp")
            ship_light(p+UP*2.88,"ffbc79",3.31,5.74)
    for z in [-13.8,4.59,10.1,23.2]:
        for s in [-1.,1.]:box(Vector3(4.18*s,DECK+.021,z),Vector3(2.86,.024,.071),"hand")
    var label0=Vector3(.0,DECK+.048,6.8)
    board("17     /     白 鹭 号",label0,.664,Vector3(-Q,.0,.0),"fee4a2",true)
    board("前   甲   板",Vector3(.0,DECK+.071,-17.77),.491,Vector3(-Q,.0,.0),"fff6d3")
    for j in 3:
        var z=-20.3-j*2.64
        for s in [-1.,1.]:
            line(Vector3(.0,DECK+.034,z),Vector3(1.2*s,DECK+.034,z+1.),.101,"stripe")
    for s in [-1.,1.]:
        var p=Vector3(3.16*s,DECK,-22.)
        souvenir("windlass",p,-Q,"f65d22",1.21,Vector3(1.46,1.43,1.36))
        stanchion(Vector3(2.48*s,DECK,-27.),EAST,"hand",1.079)
        for i in range(6):
            part("o",Vector3(3.47*s,DECK+.14+.09*i,-24.83),Vector3.ONE*(1.42-i*.041),"copperwood")
        for j in range(28):
            var q=p+UP*.662+NORTH*.19*j+WEST*s*.019*j
            q.y=maxf(DECK+.143,q.y-j*.078)
            part("o",q,Vector3(.166,.156,.297),"alloy",Vector3(.0,0.,Q*(j%2)),false)
    tube(Vector3(0.,DECK,-30.4),Vector3(.0,9.7,-30.4),.157,"hand")
    tube(Vector3(0.,9.7,-30.4),Vector3(0.,9.93,-30.4),.196,"lamp")
    line(Vector3(.0,9.4,-30.4),Vector3(.0,4.3,-31.89),.05,"brass")
    pennant(Vector3(.0,9.2,-30.4),Vector3(-6.87,5.1,-19.),.72,"cutterorange",9)
    for i in 6:
        var v=Vector3(rand(-.6,.6),DECK,-25.+i*.171)
        part("o",v+UP*.047*i,Vector3.ONE*(.763+.029*i),"brass")
    # Two stair flights flank the wide entrance to the lower deck.
    for s in [-1.,1.]:
        var start=Vector3(s*3.78,DECK+.012,12.73)
        var top=Vector3(s*3.78,HELM,AFT+.544)
        slope(start,top,2.274,"deckmat",.291,.179,"stripe")
        for k in [-1.,1.]:
            var q=EAST*1.076*k
            guard(start+q,top+q,1.11,true,1.084)
            strut(start+q-UP*.111,top+q-UP*.111,.223,"seaweed")
        for j in range(3):
            var q=start.lerp(top,.53+.125*j)
            tube(Vector3(q.x,DECK,q.z),q,.226,"galv")
        collision(Vector3(start.x,DECK+.754,6.21),Vector3(2.18,1.508,4.64))
        board("驾驶台",Vector3(start.x,DECK+.052,13.61),.391,Vector3(-Q,.0,.0),"ffdb96",true)


func cabin_wall(a,b,y,height,material,windows=0):
    var dir=(b-a).normalized()
    var length0=a.distance_to(b)
    var yaw=atan2(-dir.z,dir.x)
    var mid=(a+b)*.5+UP*y
    var base=mid+UP*height*.5
    var f=Basis(UP,yaw)
    var size=.234
    var bottom=1.082
    var top=height-.832
    collision(base,Vector3(length0,height,size),f.get_euler())
    if windows<=0:box(base,Vector3(length0,height,size),material,f)
    else:
        box(mid+UP*bottom*.5,Vector3(length0,bottom,size),material,f)
        box(mid+UP*(top+height)*.5,Vector3(length0,height-top,size),material,f)
        var wide=length0/windows
        var centre=(top+bottom)*.5
        for j in windows:
            var o=mid+f.x*wide*(j+.5-.5*windows)
            box(o+UP*centre,Vector3(wide-.11,top-bottom,.017),"crystal",f,false)
            box(o+UP*centre,Vector3(wide-.067,.051,.121),"galv",f)
            for side in [-1.,1.]:
                box(o+UP*centre+f.x*wide*.5*side,Vector3(.183,top-bottom+.12,size+.011),material,f)
                box(o+UP*centre+f.x*(wide*.5-.131)*side,Vector3(.087,top-bottom,size+.073),"galv",f)
        for h in [bottom,top]:
            box(mid+UP*h,Vector3(length0+.14,.142,.347),"galv",f)
            box(mid+UP*(h+.063),Vector3(length0,.047,.37),"brass",f)
    box(mid+UP*.16,Vector3(length0+.023,.312,.281),"seaweed",f)
    box(mid+UP*.431,Vector3(length0+.024,.094,.277),"orange",f)
    box(mid+UP*(height-.131),Vector3(length0+.041,.168,.289),"galv",f)


func engine():
    var dy=HELM-DECK-.237
    var high=CEILING-HELM-.163
    for s in [-1.,1.]:
        var x=s*CABIN
        cabin_wall(Vector3(x,0.,FRONT),Vector3(x,0.,AFT),DECK,dy,"hullwhite",7)
        for z in [FRONT,AFT]:
            cabin_wall(Vector3(1.35*s,.0,z),Vector3(x,.0,z),DECK,dy,"hullwhite",0)
            box(Vector3(3.412*s,DECK+1.83,z+(1. if z==AFT else -1.)*.158),Vector3(2.88,2.21,.109),"seaweed")
            var p=Vector3(3.412*s,DECK+1.83,z+(1. if z==AFT else -1.)*.236)
            if z==FRONT:
                board("17" if s>0 else "SAR",p,.989,PI,"ffedcf",false,null,kit.BOLD)
            else:
                souvenir("float",p,.0,"f35b29",1.23)
        cabin_wall(Vector3(x,.0,-10.83),Vector3(x,.0,.88),HELM,high,"cutterorange",5)
        cabin_wall(Vector3(x,.0,.88),Vector3(1.35*s,.0,.88),HELM,high,"cutterorange",2)
        var pipe=Vector3(5.385*s,DECK,2.74)
        tube(pipe,pipe+UP*4.32,.172,"galv")
        part("o",pipe+UP*.517,Vector3.ONE*.244,"gold")
        var b=Vector3(x,HELM,4.24)
        guard(b,Vector3(x,HELM,1.08))
        guard(b,b-EAST*s*.26,.5)
        guard(Vector3(.0,HELM,4.296),Vector3(s*2.64,HELM,4.296))
        var exhaust=Vector3(s*1.678,HELM,2.84)
        tube(exhaust,exhaust+UP*5.021,.666,"galv")
        for j in 4:
            tube(exhaust+UP*(3.84+j*.277),exhaust+UP*(4.027+j*.277),.71,"orange" if j%2==0 else "ink")
        collision(exhaust+UP*2.5,Vector3(.74,5.,.74))
    for z in [FRONT,AFT,.88]:
        var y=DECK if z!=.88 else HELM
        var h=dy if z!=.88 else high
        solid(Vector3(.0,y+(h+3.)*.5,z),Vector3(2.7,h-3.,.273),"hullwhite" if y==DECK else "cutterorange")
        hatch(Vector3(.0,y,z),PI if z==FRONT else .0,"白 鹭 号" if z==FRONT else ("航 海 室" if y==DECK else "驾 驶 台"))
    cabin_wall(Vector3(-CABIN,.0,-10.83),Vector3(CABIN,.0,-10.83),HELM,high,"cutterorange",5)
    ground(Vector3(.0,HELM,-3.843),11.08,16.442,"deckmat",.286)
    ground(Vector3(.0,CEILING,-4.943),11.33,12.88,"hullwhite",.271)
    box(Vector3(.0,CEILING-.246,-4.96),Vector3(11.41,.106,12.93),"galv")
    for s in [-1.,1.]:
        board("东 海 救 助   /   17",Vector3(s*5.449,8.742,-6.87),.365,s*Q,"fff5d8",true)
        for j in range(5):
            var a=Vector3(5.412*s,7.31,2.75-j*3.33)
            tube(a,a+EAST*s*.37,.037,"brass")
            part("c",a+EAST*s*.364,Vector3(.227,.31,.227),"lamp")
            ship_light(a+EAST*s*.416-UP*.104,"ffce82",1.43,3.3)
        for z in [AFT-1.,-3.,FRONT+1.]:
            tube(Vector3(5.22*s,DECK+.54,z),Vector3(s*5.22,HELM,z),.32,"seaweed")
    board("白 鹭   17",Vector3(.0,8.836,-10.976),.438,PI,"fff1c9",true)
    fix_probe(Vector3(.0,5.73,-4.),Vector3(10.32,4.22,14.99),true,.496)
    fix_probe(Vector3(.0,9.72,-5.12),Vector3(10.22,4.176,11.47),true,.447)


func slats(area,depth,y,z):
    box(Vector3(.0,y+.017,z),Vector3(area,.041,depth),"pine")
    for j in range(-10,11):
        box(Vector3(j*.474,y+.042,z),Vector3(.016,.006,depth),"copperwood",ZERO,false)
    for side in [-1.,1.]:
        box(Vector3(side*4.88,y+.047,z),Vector3(.113,.014,depth),"brass")
    var h=y+4.013
    for j in range(ceilf(depth/2.1)):
        var at_z=z-depth*.5+.92+j*2.1
        box(Vector3(.0,h-.146,at_z),Vector3(10.32,.172,.171),"seaweed")
        for side in [-1.,1.]:
            box(Vector3(side*2.151,h-.251,at_z),Vector3(1.41,.091,.174),"galv")
            box(Vector3(side*2.151,h-.306,at_z),Vector3(1.211,.041,.114),"lamp",ZERO,false)
    for x in [-4.84,-3.9,3.88,4.79]:
        tube(Vector3(x,h-.33,z-depth*.5),Vector3(x,h-.33,z+depth*.5),.14,"brass")
        tube(Vector3(x,h-.472,z-depth*.5),Vector3(x,h-.472,z+depth*.5),.08,"galv")


func saloon():
    slats(10.23,15.192,DECK,-3.884)
    # Carpet, survey table, six photographic harbours and a pendulum light.
    var p=Vector3(.0,DECK,-4.64)
    box(p+UP*.052,Vector3(5.81,.031,4.63),"mohair")
    for s in [-1.,1.]:
        box(p+UP*.076+EAST*2.712*s,Vector3(.102,.011,4.427),"dais")
        box(p+UP*.076+SOUTH*2.116*s,Vector3(5.41,.011,.067),"dais")
    for s in [-1.,1.]:
        for k in [-1.,1.]:
            var v=p+Vector3(1.374*s,.0,.687*k)
            tube(v+UP*.061,v+UP*1.057,.181,"lacquer")
            tube(v+UP*.049,v+UP*.271,.203,"brass")
    collision(p+UP*.558,Vector3(3.57,1.124,1.986))
    bevel(p+UP*1.047,Vector3(3.683,.193,1.995),"lacquer")
    box(p+UP*1.149,Vector3(3.615,.041,1.946),"brass")
    box(p+UP*1.177,Vector3(3.513,.029,1.863),"seaweed")
    box(p+UP*1.191,Vector3(3.304,.012,1.717),"mohair")
    for j in 15:
        var a=p+UP*1.21+EAST*(j-7.)*.213
        line(a+NORTH*.8,a+SOUTH*.8,.006,"hand")
    for j in 8:
        var a=p+UP*1.21+SOUTH*(j-3.5)*.211
        line(a+WEST*1.57,a+EAST*1.57,.006,"hand")
    var prev=ZERO
    for j in 6:
        var a=p+Vector3(-1.39+j*.55,1.226,.391*cos(.18+1.417*j))
        if prev!=ZERO:line(prev+UP*.074,a+UP*.074,.018,"hotgold")
        tube(a,a+UP*.063,.191,"galv")
        part("o",a+UP*.061,Vector3.ONE*.21,"hotgold")
        tube(a,a+UP*.167,.024,"brass")
        var k=at(self,a+UP*.192)
        part("r",ZERO,Vector3.ONE*.072,"jade",Vector3(.785,.318,.785),false,k)
        route_pins.append(k)
        board("0%d"%(j+1),a+SOUTH*.171+UP*.017,.062,Vector3(-Q,0.,0.),"eee1b8",true,null,kit.MONO)
        prev=a
    prop("binocular",p+Vector3(1.216,1.227,.623),.97,-.153)
    var beam=at(self,p+UP*3.92)
    tube(ZERO,-UP*.86,.023,"brass",beam)
    tube(-UP*1.16,-UP*.821,.81,"seaweed",beam,true,"taper")
    tube(-UP*1.165,-UP*1.183,.73,"lamp",beam,false,"disc")
    part("o",-UP*1.171,Vector3.ONE*.831,"brass",ZERO,true,beam)
    lamps.append([beam,.0])
    point(p+UP*2.613,"ffb875",4.42,4.6)
    for s in [-1.,1.]:
        point(Vector3(2.813*s,DECK+2.819,-1.1),"ffb880",3.81,6.83)
        point(Vector3(3.064*s,DECK+2.628,-8.17),"ffd6a9",3.57,5.876)
    stations.append(["chart",p+UP*1.33,"展开航线图","CHART",3.37])
    # Port listening lounge, two vintage armchairs and a sunny reading light.
    cabinet(Vector3(-4.552,DECK,-4.986),4.371,.941,.957,Q)
    var platter=Vector3(-4.416,DECK+1.021,-5.137)
    var player=souvenir("record_deck",platter,Q,"f65321",1.193)
    skipper_record=player.find_child("record",true,false)
    card_tex("sleeve.png",Vector3(-4.816,DECK+1.647,-4.11),Vector2(1.082,1.082),Vector3(-.125,Q,.0),.188)
    board("留 声",Vector3(-4.003,DECK+.667,-5.077),.128,Q,"f0dfb4",true)
    for j in 13:
        var k=Vector3(-4.631,DECK+1.315,-6.44+j*.041)
        box(k,Vector3(.648,.612,.041),["galv","maroon","ink","seaweed","hand"][j%5],Vector3(.0,.0,-.038))
        box(k+EAST*.331,Vector3(.012,.246,.029),"dais")
    prop("oil",Vector3(-4.565,DECK+1.008,-3.12),.91,-.18)
    point(Vector3(-3.893,DECK+1.628,-3.331),"ff8230",2.57,2.57)
    stations.append(["vinyl",platter+UP*.396,"播放原声唱片","TURNTABLE",2.61])
    var radio=Vector3(-4.538,DECK,-9.338)
    cabinet(radio,2.806,.891,.978,Q)
    prop("radio",radio+UP*.953,1.32,Q)
    prop("tape",radio+UP*.957+SOUTH*.744,1.3,Q+.17)
    prop("desk",radio+NORTH*.824+UP*.95,.8,Q*.71)
    board("电 台    07",radio+UP*.54+EAST*.513,.132,Q,"fff09f",true)
    stations.append(["gallery",radio+UP*1.38,"查看遗音档案","ARCHIVE",2.58])
    obstacle("seat",Vector3(-3.18,DECK+.047,-10.317),.941,.55)
    prop("houseplant",Vector3(-4.716,DECK+.047,-7.36),1.28,.641)
    obstacle("seat",Vector3(3.588,DECK+.048,-9.822),.93,-.481)
    obstacle("tea",Vector3(3.319,DECK+.041,-8.177),1.071,.508)
    souvenir("tea_service",Vector3(3.226,DECK+.612,-8.124),.178,"e23d23",1.364)
    prop("houseplant",Vector3(4.64,DECK+.031,-10.413),1.593,.0)
    card_tex("morrow.png",Vector3(3.106,DECK+2.227,FRONT+.142),Vector2(2.779,1.743),ZERO,.103)
    card_tex("coast_0.jpg",Vector3(-3.106,DECK+2.267,FRONT+.142),Vector2(2.821,1.587),ZERO,.187)
    for s in [-1.,1.]:
        var mid=Vector3(s*3.106,DECK+2.227,FRONT+.143)
        for k in [-1.,1.]:
            box(mid+UP*.882*k,Vector3(2.992,.116,.121),"lacquer")
            box(mid+EAST*1.432*k,Vector3(.117,1.84,.121),"lacquer")
        box(mid+UP*1.121+SOUTH*.091,Vector3(1.14,.061,.19),"brass")
        line(mid+UP*1.088+SOUTH*.146+WEST*.46,mid+UP*1.088+SOUTH*.146+EAST*.46,.036,"lamp")
        point(mid+UP*.877+SOUTH*.61,"ffc87e",1.04,2.766)


func gallery():
    var base=Vector3(4.497,DECK,-3.819)
    cabinet(base,6.31,.978,1.053,-Q)
    box(base+EAST*.43+UP*2.241,Vector3(.18,2.461,6.252),"rigging")
    for i in range(35):
        for j in range(10):
            if i%2==0 and j%2==1:continue
            var p=base+UP*(1.28+j*.174)+SOUTH*(-2.919+i*.173)+EAST*.319
            box(p,Vector3(.027,.023,.028),"brass",ZERO,false)
    for j in range(7):
        var q=base+EAST*.279+UP*2.243+SOUTH*(j-3)*1.014
        box(q,Vector3(.101,2.362,.04),"galv")
    for j in range(6):
        var a=base+UP*2.24+SOUTH*(j-2.5)*1.013+EAST*.217
        var part0=foundry()
        var color=part0.material(Rig.PAINT[j],Rig.TONE[j],Rig.BODY[j],1.13,.58)
        var instance=part0.mount(Rig.IDS[j],self,color)
        instance.position=a
        instance.rotation.x=-1.19
        instance.scale=Vector3.ONE*(1.22 if j!=2 else 1.01)
        tools.append(instance)
        box(a-UP*.824,Vector3(.093,.214,.821),"watch")
        board("%02d   %s"%[j+1,Rig.TITLE[j]],a+WEST*.081-UP*.817,.091,-Q,"fff1bb",true)
        box(a+UP*1.072,Vector3(.188,.081,.734),"brass")
        box(a+UP*1.023+WEST*.069,Vector3(.111,.044,.691),"lamp")
        point(a+WEST*.441+UP*.724,"ffdd94",1.76,1.978)
    prop("tool",base+UP*1.043+SOUTH*2.511,.849,-Q)
    prop("meter",base+UP*1.046+NORTH*2.66,.361,-Q)
    prop("desk",base+UP*1.041+SOUTH*1.58,.712,-Q)
    prop("card",base+UP*1.048+NORTH*1.732,.441,-Q+.217)
    board("装备工坊",base+WEST*.566+UP*.604,.163,-Q,"ffeda1",true)
    stations.append(["wardrobe",base+UP*1.838,"打开装备工坊","WORKSHOP",3.477])
    # Every retrieved keepsake fills a brass slot. No spoiler art on an empty save.
    var wall0=Vector3(-3.221,DECK+2.11,AFT-.203)
    box(wall0,Vector3(3.526,2.51,.073),"copperwood")
    box(wall0+NORTH*.061,Vector3(3.369,2.35,.063),"mohair")
    board("遗 音   /   17",wall0+UP*.964+NORTH*.103,.143,PI,"ffeac1",true)
    for j in 18:
        var p=wall0+NORTH*.114+EAST*(2.5-j%6)*.512+UP*(.431-floori(j/6.)*.551)
        var known=not session or session.app.atlas.has_memory(j)
        var r=rand(-.091,.091)
        box(p,Vector3(.483,.491,.019),"print" if known else "rigging",Vector3(.0,.0,r))
        if known:
            var card=card_tex("keepsakes.png" if j<9 else "reliquary.png",p+NORTH*.022+UP*.019,Vector2.ONE*.426,Vector3(.0,PI,-r),.297,null,j%9,3,3)
            records.append(card)
        else:board("%02d"%(j+1),p+NORTH*.021,.127,PI,"a6b2ad",false,null,kit.BOLD)
        part("s",p+UP*.219+NORTH*.037,Vector3.ONE*.048,"brass")
    for s in [-1.,1.]:
        var p=wall0+EAST*1.39*s+UP*1.48
        prop("pendant",p+NORTH*.346,.71,.0)
        point(p+NORTH*.82-UP*.449,"ffb361",2.64,3.76)
    stations.append(["gallery",wall0+NORTH*.197,"查看收集墙","MEMORIES",3.19])
    var corner=Vector3(3.39,DECK+.04,2.91)
    cabinet(corner,3.11,1.014,.98,PI,"copperwood")
    prop("case",corner+UP*1.094+EAST*.68,.97,PI*.99)
    prop("hat",corner+UP*1.103+WEST*.441,.98,-.12)
    prop("oil",corner+UP*1.12+WEST*1.271,.667,.4)
    prop("stool",corner+NORTH*1.15+EAST*.641,1.,.29)
    prop("houseplant",Vector3(-4.31,DECK+.041,.906),1.711,.17)
    prop("clock",corner+UP*2.896+SOUTH*.691,1.461,PI)
    prop("seat",Vector3(-3.16,DECK+.043,1.281),1.041,1.88)
    prop("table",Vector3(-4.442,DECK+.043,-1.216),1.067,1.651)
    prop("houseplant",Vector3(4.481,DECK+.045,.08),1.281,.07)
    board("海上生存手册",corner+UP*1.866+SOUTH*.646,.167,PI,"fff2b8",true)
    stations.append(["manual",corner+UP*1.41,"翻阅操作指南","FIELD GUIDE",2.429])


func bridge():
    slats(10.23,11.51,HELM,-4.96)
    var origin=Vector3(.0,HELM+.053,-8.943)
    var wheel=souvenir("binnacle",origin,.0,"ef5421",1.021,Vector3(1.46,1.36,.962))
    helm_wheel=wheel.find_child("rim",true,false)
    stations.append(["sail",origin+UP*1.235+SOUTH*.38,"掌舵    /    启程","SAIL",2.97])
    for side in [-1.,1.]:
        var v=origin+EAST*1.84*side+NORTH*.171
        var tilt=-.176*side
        var f=Basis(UP,tilt)
        souvenir("radar_desk",v,tilt,"ff4418",1.071,Vector3(1.936,1.46,1.17))
        board("气 象" if side<0. else "巡 航",v+UP*.654+f.z*.471,.149,tilt,"f9dda8",true)
        point(v+UP*1.391+f.z*.616,"40edf7",.81,1.68)
        var terminal="weather" if side<0. else "contract"
        stations.append([terminal,v+UP*1.43+f.z*.41,"切换天色" if side<0. else "巡航委托","SKY" if side<0. else "PATROL",2.77])
        cabinet(Vector3(4.374*side,HELM,-6.712),4.81,.851,1.051,-Q*side,"seaweed")
        prop("radio",Vector3(side*4.532,HELM+.944,-7.34),1.1,-Q*side)
        prop("binocular",Vector3(side*4.132,HELM+.923,-5.94),1.53,-Q*side)
        prop("desk",Vector3(side*4.473,HELM+.914,-4.95),1.01,-Q*side)
        var q=Vector3(side*4.449,HELM,-1.809)
        cabinet(q,3.541,.679,1.09,-Q*side,"copperwood")
        for j in range(3):
            bevel(q+UP*.899+SOUTH*1.131*(j-1),Vector3(1.16,.332,1.123),"leather")
            bevel(q+UP*1.216+SOUTH*1.131*(j-1)+EAST*.477*side,Vector3(.239,.979,1.123),"leather")
        var r=Vector3(side*3.121,HELM+.066,.249)
        prop("houseplant",r,1.481,.63)
        for j in [0,1]:
            var p=Vector3(3.31*side,HELM+2.746,-3.61-j*4.893)
            point(p,"ffd28e",3.073,5.97)
    for j in 5:
        var p=Vector3((j-2)*2.064,HELM+3.27,-10.512)
        box(p,Vector3(1.986,.61,.366),"seaweed")
        box(p+SOUTH*.191,Vector3(1.812,.441,.066),"ink")
        var display0=board(["北纬 23° 19′","频道   07","白 鹭    /    17","航速   11.5 kn","顺风   03 级"][j],p+SOUTH*.229,.161,.0,"ffc160" if j==2 else "82faf1",true)
        instruments.append(display0)
        tube(p-UP*.267,p-UP*2.141+EAST*.529,.039,"galv")
        tube(p-UP*.748+EAST*.34,p-UP*2.297+WEST*.064,.044,"ink")
    var chair=Vector3(.0,HELM,-5.9)
    # Narrow raised back and a circular footrest leave a walkable centre line.
    for side in [-1.,1.]:
        var q=chair+EAST*side*1.894
        tube(q,q+UP*.69,.193,"titanium")
        tube(q,q+UP*.084,.696,"ink")
        part("o",q+UP*.24,Vector3.ONE*.923,"brass")
        bevel(q+UP*.741,Vector3(.9,.174,.756),"mohair")
        bevel(q+UP*1.183+SOUTH*.312,Vector3(.912,.881,.172),"mohair",Vector3(.101,0.,0.))
        collision(q+UP*.634,Vector3(.957,1.291,.892))
        for k in [-1.,1.]:
            box(q+EAST*.422*k+UP*.882,Vector3(.04,.31,.387),"galv")
            bevel(q+EAST*.422*k+UP*1.031,Vector3(.103,.089,.533),"leather")
    board("当 心 台 阶",Vector3(.0,HELM+.081,2.681),.318,Vector3(-Q,0.,0.),"fff8c3")
    prop("houseplant",Vector3(4.36,HELM+.081,-9.78),1.169)
    prop("case",Vector3(-4.383,HELM+.081,-9.725),1.14,-.17)


func mast():
    var p=Vector3(.0,CEILING,-3.7)
    box(p+UP*.51,Vector3(3.11,1.01,2.91),"galv")
    for j in 3:
        var v=p+UP*(1.361+j*2.093)
        tube(v-UP*.76,v+UP*2.171,1.372-j*.293,"hand")
        tube(v+UP*1.35,v+UP*1.811,1.412-j*.293,"orange")
        for s in [-1.,1.]:
            var dir=EAST*s*(3.746-.591*j)
            strut(v+UP*1.387,v+dir+UP*1.387,.248,"hand")
            tube(v,v+dir+UP*1.373,.111,"hand")
            tube(v+dir+UP*1.362,v+dir+UP*2.076,.126,"ink")
            tube(v+dir+UP*2.051,v+dir+UP*2.331,.203,"jade" if s>.0 else "ruby")
            if j==0:pennant(v+dir+UP*.941,Vector3(s*6.87,6.95,7.),1.01,"cutterorange",9)
    rotor=at(self,p+UP*8.14)
    box(ZERO,Vector3(5.61,.361,.531),"hand",ZERO,true,rotor)
    for s in [-1.,1.]:box(EAST*s*2.564,Vector3(.364,.38,.547),"orange",ZERO,true,rotor)
    tube(p+UP*7.,p+UP*10.73,.222,"galv")
    part("s",p+UP*10.942,Vector3.ONE*.421,"ruby")
    for side in [-1.,1.]:
        var q=p+EAST*3.114*side+NORTH*4.076
        tube(q,q+UP*.557,1.482,"galv")
        part("s",q+UP*.942,Vector3.ONE*1.849,"hand")
        part("o",q+UP*1.183,Vector3.ONE*1.861,"brass")
        line(q+UP*1.047,p+UP*6.341,.091,"ink")
        var fence=Vector3(side*5.381,CEILING,1.16)
        guard(fence,fence+NORTH*12.,1.4,false,.898)
        guard(fence+NORTH*12.,Vector3(0.,CEILING,-10.84),1.4,false,.898)
    board("E G R E T",Vector3(.0,CEILING-.724,1.124),.347,.0,"ffffe1",true,null,kit.BOLD)


func training():
    var base=Vector3(.0,DECK,18.019)
    for j in range(96):
        var d=Basis(UP,TAU*j/96.)
        var e=Basis(UP,TAU*(j+1)/96.)
        var v=base+UP*.034
        line(v+d.z*5.136,v+e.z*5.136,.079,"print")
        if j%3:line(v+d.z*4.731,v+e.z*4.731,.131,"stripe")
        if j%4==0:line(v+d.z*5.297,v+d.z*5.587,.093,"stripe")
    for s in [-1.,1.]:
        var a=base+EAST*5.892*s+SOUTH*3.884
        var h=6.81
        tube(a,a+UP*h,.171,"hand")
        tube(a,a+UP*1.1,.416,"galv")
        tube(a+UP*(h-.43),a+UP*h,.351,"lamp")
        tube(a+UP*(h-1.061),a+UP*(h-.54),.311,"orange")
        ship_light(a+UP*(h-.61),"ffca92",3.81,9.1)
        collision(a+UP*3.,Vector3(.367,6.,.367))
        for j in [-1.,1.]:
            var v=a+NORTH*3.696*j
            tube(v+UP*.217,a+UP*4.38,.071,"galv")
    var p=base+EAST*3.81+NORTH*2.344
    range_station=souvenir("radar_desk",p,PI,"f6902e",1.,Vector3(1.66,1.361,1.076))
    board("灯 光 试 炼",p+UP*.612+NORTH*.431,.133,PI,"ffc066",true)
    board("灯 光 试 炼",base+UP*.083,.667,Vector3(-Q,PI,.0),"ffbd56",true)
    board("R A N G E    /    4 5   S",base+UP*.083+SOUTH*1.04,.254,Vector3(-Q,PI,.0),"f4e9b6",true,null,kit.BOLD)
    stations.append(["range",p+UP*1.355+NORTH*.31,"开始灯光试炼","RANGE",3.773])
    for j in 10:
        var n=at(self)
        var pivot=at(n)
        var front=at(n)
        var r=Vector3(Q,0.,0.)
        part("c",ZERO,Vector3(1.47,.19,1.47),"ink",r,true,pivot)
        part("filament",ZERO,Vector3.ONE*1.621,"jade",r,false,pivot)
        part("filament",NORTH*.106,Vector3.ONE*1.187,"hotgold",r,false,pivot)
        part("s",ZERO,Vector3(.664,.664,.451),"lamp",ZERO,false,front)
        for k in range(4):
            var u=Basis(SOUTH,k*Q+.7854)
            box(u.x*.839,Vector3(.483,.176,.267),"orange",u,true,pivot)
            box(u.x*1.141,Vector3(.151,.467,.127),"jade",u,true,pivot)
        n.visible=false
        targets.append([n,pivot,front])
    tally=board("",base+UP*3.21+SOUTH*7.877,.391,PI,"fff4be",true,null,kit.BOLD)


func stations_set():
    marker(Vector3(.0,DECK+.13,8.771),Vector3(.0,5.41,.0),"白鹭号")
    span(Vector3(.0,HELM,-8.91),"walk","探索白鹭号")
    pod=at(self)
    for j in range(3):
        var whale=preload("res://src/leviathan.gd").new()
        pod.add_child(whale)
        whale.build(kit,Vector3(.0,.0,.0),[1.231,.756,.47][j],j*2.31,1.,false)
        whales.append(whale)
        var q=at(pod)
        var droplets=[]
        for k in range(78):
            var amp=rand(3.4,9.41)
            var dir=Vector3(rand(-1.72,1.72),rand(2.16,amp+3.67),rand(-1.78,1.81))
            var m=MeshInstance3D.new()
            m.mesh=kit.shapes.s
            m.material_override=kit.palette.quartz
            m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            q.add_child(m)
            droplets.append([m,dir,rand(-.1,2.7),rand(.028,.142)])
        spray.append([q,droplets])
    pod.visible=false
    stations.append(["view",Vector3(.0,DECK+1.7,-29.73),"观鲸    /    船首","LOOKOUT",4.96])


func whale_frame(t):
    for j in whales.size():
        var a=whales[j]
        var u=t-j*2.24
        a.tick(t)
        var rise=sin(clampf((u-1.17)/8.91,.0,1.)*PI)
        a.position=Vector3(-21.+3.612*u-j*4.1,-5.4+rise*(10.1-j*1.81),-58.-j*8.779+cos(t*.24)*3.91)
        a.rotation.z=.482*cos((u-1.17)*PI/8.91)
        a.rotation.x=.229*sin(u*.7)
        var group=spray[j]
        group[0].position=Vector3(a.position.x+4.,maxf(.47,a.position.y+1.41*a.scale.y),a.position.z)
        for row in group[1]:
            var sec=u-2.541-row[2]
            row[0].visible=sec>.0 and sec<1.47
            if row[0].visible:
                row[0].position=row[1]*sec-UP*6.12*sec*sec-EAST*sec*1.72
                row[0].scale=Vector3(.81,1.679,.81)*row[3]*sin(PI*sec/1.47)


func on_tick(dt):
    tick_ocean(dt)
    if rotor:rotor.rotation.y=elapsed*1.03
    if helm_wheel:helm_wheel.rotation.z=sin(elapsed*.633)*.081
    if skipper_record:skipper_record.rotation.y+=dt*3.49*play_speed
    for j in lamps:
        j[0].rotation.z=.037*cos(elapsed*1.592+j[1])
        j[0].rotation.x=.026*sin(elapsed*1.391+j[1])
    for k in route_pins:k.rotation.y=elapsed*1.914
    for f in flags:
        f[0].rotation=Vector3(-.907+.173*sin(4.51*elapsed+f[1]),.41*sin(3.91*elapsed+f[1]),.41*cos(2.87*elapsed+f[1]))
