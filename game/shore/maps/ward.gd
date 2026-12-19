extends "res://shore/world/metropolis.gd"

# A false night returning every seventeen minutes. A street sewn into a seawall,
# a market around a flooded courtyard and a departure concourse above the water.
const DECK=3.4
const SQUARE=Vector3(-31.5,3.4,-98.)
const PLATFORM=Vector3(-8.,9.4,-206.)
const MENU_NAMES=["柳巷","锦鲤池","旧影院"]
var power=[]
var transit
var departing
var film=[]
var daysign
var late_show
var stage_time=.0
var lamps_on=0
var skyships=[]
var beamers=[]
var signs=[]
var ghost_train
var station_pulse=0.
var high_rail
var dinner
var highlights=[]
var backdrop_actors=[]

func plan():
    return ["gloaming","funicular","shophouses","island_market","old_cinema","last_stop","district_route"]


func sample(x,z):
    var h=DECK
    if z>4.:h=10.9
    elif z> -14.:h=lerpf(3.4,10.9,(z+14.)/18.)
    if z< -159.:h=3.4+clampf((-z-159.)/18.,.0,1.)*6.
    return Vector3(x,h,z)


func gloaming():
    city_sunset(Vector3(.21,.15,-1.),.832,true)
    climate="rain"
    fall_limit=-.72
    env.fog_height=-.83
    env.fog_height_density=.336
    env.volumetric_fog_density=.00376
    sun_distance=97.
    env.glow_intensity=.326
    env.glow_bloom=.048
    sun.light_angular_distance=1.24
    rng.seed=714447
    skyline(39.,-255.,78.,3,.94)
    for k in [0,1,2]:
        var x=-124.+k*13.
        for j in 12:
            x+=rand(15.,31.)
            var h=rand(22.,72.)+k*16.
            var z=-277.-k*23.+rand(-6.,6.)
            district(Vector3(x,-5.,z),rand(14.,25.),h,rand(12.,21.),rng.randi()%4,j%3==1)
    for j in 6:
        district(Vector3(34.+rand(-5.,7.),-5.,-23.-j*31.),18.,rand(31.,64.),16.,j,j%2==0)
    add_water(Vector3(-13.,.0,-107.),Vector2(286,347),219,.23,.76,.61,
        {"clarity":.49,"shallow":Color("162854"),"deep":Color("071331"),"spume":Color("8bb7da")})
    ocean(Vector3(-8.,-1.1,-105.),Vector2(980,1160),137,.71)
    # A kilometer-scale vertical beacon doubles as a point of orientation.
    for side in [-1.,1.]:
        var p=Vector3(-11.+side*14.27,-1.,-229.)
        district(p,11.1,94.,15.,3,true)
        box(p+UP*64.,Vector3(2.21,82.,2.22),"pearl")
        box(p+UP*95.,Vector3(1.51,27.,1.48),"ice",ZERO,false)
        part("s",p+UP*108.,Vector3.ONE*2.7,"tail",ZERO,false)
    for j in 3:
        var p=Vector3(-11.,74.+j*3.6,-229.)
        box(p,Vector3(31.,1.7,8.63),"ink")
        box(p+SOUTH*4.38,Vector3(33.,.51,.36),"neon",ZERO,false)
    for a in [Vector3(32.,14.,-47.),Vector3(-34.,9.,-41.),Vector3(-48.,14.,-147.)]:
        clouds(a,Vector2(64.,31.),"4c95da",.129,.0,.036)
    frame(Vector3(.0,12.61,14.4),Vector3(.0,10.,-37.),70.)
    frame(Vector3(-1.8,9.33,-4.),Vector3(3.6,8.4,-41.),64.)
    frame(Vector3(.0,5.04,-18.),Vector3(.0,8.34,-52.),65.)
    frame(Vector3(3.6,5.04,-34.),Vector3(-8.,7.4,-52.),66.)
    frame(Vector3(-3.6,5.04,-66.),Vector3(-14.,7.34,-83.5),66.)
    frame(Vector3(-8.2,5.08,-82.),Vector3(-33.,10.,-101.),67.)
    frame(Vector3(-28.,5.12,-83.),Vector3(-33.,15.,-116.),67.)
    frame(Vector3(-43.,5.12,-99.),Vector3(-31.,9.1,-99.),65.)
    frame(Vector3(-32.,5.06,-118.5),Vector3(-30.,7.7,-143.),65.)
    frame(Vector3(-30.66,5.04,-145.),Vector3(-24.,7.36,-169.),64.)
    frame(Vector3(-29.,10.99,-178.),Vector3(-11.,12.,-200.),65.)
    frame(Vector3(-11.,11.06,-197.),Vector3(-22.,12.1,-210.),65.)
    frame(Vector3(68.,107.,17.),Vector3(-9.,.0,-101.),61.)


func funicular():
    ground(Vector3(.0,10.9,15.1),22.,22.3,"flood",2.11)
    ground(Vector3(.0,10.93,17.28),12.24,10.1,"grate",.56)
    for s in [-1.,1.]:
        for i in [-1.,1.]:
            var q=Vector3(s*6.4,10.9,15.5+i*7.6)
            box(q+UP*2.,Vector3(.68,9.01,.71),"red")
            box(q-UP*6.1,Vector3(1.43,11.7,1.52),"cement")
            part("t",q+UP*5.7,Vector3(1.17,.51,1.17),"iron")
            collision(q+UP*2.,Vector3(.64,6.,.64))
            lightpost(q,1.)
        var v=Vector3(s*4.99,10.9,19.)
        box(v,Vector3(.51,13.1,.66),"steel")
        cable(v+UP*6.,Vector3(61.,39.,257.),18.,.1,"wire")
        group_rope(Vector3(s*10.74,10.9,5.1),Vector3(s*10.74,10.9,25.61),2.1,1.17,"steel")
        var a=Vector3(s*5.57,10.9,4.1)
        var b=Vector3(s*5.57,3.41,-14.1)
        group_rope(a,b,1.97,1.17,"steel")
        strut(a-UP*.16,b-UP*.16,.34,"red")
        strut(a+UP*.098,b+UP*.098,.138,"ice")
        strut(a+UP*1.09,b+UP*1.09,.064,"brass")
        for i in [0.,.5,1.]:
            var p=a.lerp(b,i)
            box(p-UP*5.64,Vector3(.581,11.27,.612),"steel")
            box(p-UP*1.38,Vector3(1.13,.91,1.21),"red")
            box(p-UP*1.416,Vector3(1.17,.11,1.24),"ice",ZERO,false)
            lightpost(p,.911)
    wall(Vector3(-11.,10.9,25.44),Vector3(11.,10.9,25.44),1.73,.49,"steel","brass")
    pitched(Vector3(.0,16.64,15.1),16.3,17.6,.0,"zinc",.183,"red")
    for j in 4:
        box(Vector3(.0,16.46,9.1+4.*j),Vector3(13.4,.25,.39),"ink")
        box(Vector3(.0,16.28,9.1+4.*j),Vector3(8.7,.084,.117),"lamp",ZERO,false)
    slope(Vector3(.0,10.9,4.1),Vector3(.0,3.4,-14.11),11.31,"flood",.641,.187,"brass")
    prop("case",Vector3(-4.3,10.9,7.71),1.47,.1,"01_")
    prop("bench",Vector3(4.37,10.9,9.1),1.58,-Q)
    prop("oil",Vector3(3.74,10.9,7.21),1.)
    point(Vector3(.0,15.4,12.4),"ffb573",6.44,9.)
    ghost_train=at(self)
    for side in [-1.,1.]:
        var q=Vector3(side*2.51,11.,22.7)
        box(q+UP*1.71,Vector3(.27,3.71,4.12),"red")
        box(q+UP*2.46,Vector3(.33,1.81,4.09),"duskglass")
        box(q+UP*3.19,Vector3(.41,.11,4.19),"ice",ZERO,false)
    solid(Vector3(.0,12.67,24.21),Vector3(5.17,3.57,.21),"blue")
    box(Vector3(.0,14.59,22.7),Vector3(5.34,.41,4.13),"red")
    board("37",Vector3(.0,13.13,24.02),.96,PI,"fff5b2",true,null,kit.BOLD)
    for j in 4:
        boat("skiff",Vector3(rand(-32.,-11.),.16,rand(-32.,7.)),rand(.0,TAU),"c85a31",rand(.93,1.55))
    boat("egret",Vector3(-17.,-.08,-46.),-1.61,"2d9490",1.23)
    boat("egret",Vector3(23.,-.04,3.),.34,"a01148",1.)
    var q=Vector3(.0,3.4,-17.63)
    for side in [-1.,1.]:
        box(q+EAST*6.9*side+UP*3.61,Vector3(.87,8.77,1.62),"ink")
        box(q+EAST*6.61*side+UP*3.49,Vector3(.53,8.16,1.72),"lacred")
        box(q+EAST*6.57*side+UP*3.62,Vector3(.133,8.14,1.81),"match",ZERO,false)
    pitched(q+UP*8.46,18.,4.5,.0,"tile",.37,"lacred")
    box(q+UP*7.52,Vector3(16.1,1.56,1.47),"lacred")
    box(q+UP*7.52+SOUTH*.663,Vector3(12.9,2.19,.48),"ink")
    var name_label=board("浮   灯   市",q+UP*7.62+SOUTH*.941,1.274,.0,"ffc774",true)
    letter(name_label,"boardwalk",1.224,8.43,"ffdb9e",1.46)
    imprint(q+UP*7.166+EAST*4.363+SOUTH*.958,.0,.526)
    for s in [-1.,1.]:
        for i in 3:
            box(q+EAST*(5.146+i*.381)*s+UP*7.66+SOUTH*.941,Vector3(.18,.18,.067),"lamp",Vector3(.0,.0,.785),false)
    for side in [-1.,1.]:
        box(q+UP*(7.51+1.03*side)+SOUTH,Vector3(12.9,.071,.091),"match",ZERO,false)
        paper_lamp(q+EAST*side*5.48+UP*5.4,2.47)
        point(q+EAST*side*5.61+UP*5.14+SOUTH,"ff491a",4.67,8.)
    point(q+UP*7.03+SOUTH*1.61,"ff761a",3.96,9.1)
    fish_group(Vector3(-3.,16.41,-26.1),1.61,"ff5f26","ffdc79",8.2,.913,.31)


func lightpost(p,sz):
    var root=at(self,p)
    root.scale=Vector3.ONE*sz
    tube(UP*.21,UP*3.21,.123,"steel",root)
    tube(-UP*.47,UP*.478,.262,"iron",root)
    tube(UP*3.12,UP*3.33,.271,"brass",root)
    box(UP*3.71,Vector3(.48,.918,.48),"lamp",ZERO,false,root)
    for s in [-1.,1.]:
        for a in [-1.,1.]:
            box(Vector3(s*.236,3.77,a*.239),Vector3(.049,1.11,.061),"ink",ZERO,true,root)
    part("taper",UP*4.36,Vector3(1.,.392,1.),"red",ZERO,true,root)
    point(UP*3.4,"ffa344",1.8,5.3,root)


func shophouses():
    ground(Vector3(.0,DECK,-49.23),26.6,70.66,"wet",3.83)
    for side in [-1.,1.]:
        ground(Vector3(9.1*side,3.513,-44.5),6.9,59.71,"flood",.46)
        line(Vector3(side*5.63,3.44,-14.1),Vector3(side*5.63,3.44,-72.),.061,"brass")
        for j in 6:
            var z=-21.2-j*9.
            var key=j+(7 if side<0. else 0)
            bazaar(Vector3(side*11.21,3.48,z),-side*Q,3,key,3+(key*11)%4)
            if j%3==1:
                supper(Vector3(side*7.24,3.516,z),-side*Q+.17,true)
            if j%3==2:
                souvenir("moped",Vector3(side*6.78,3.514,z+1.41),rand(-.31,.71),choose(["e7a148","f34724","2579a2"]),1.,Vector3(.64,1.,1.7))
            if j%2==0:prop("trash",Vector3(side*9.21,3.53,z-3.11),1.29,.17)
            if j in [1,3]:
                prop("bench",Vector3(side*7.01,3.53,z-3.21),1.66,-side*Q)
        # An upper fire escape reachable from the awning and the west hook.
        var start=Vector3(8.37*side,8.63,-53.)
        ground(start,4.214,25.4,"grate",.314)
        for k in 5:
            var post=start+NORTH*(k-2)*5.78
            tube(post-UP*5.14,post,.219,"iron")
            tube(post-UP*.41,post,.437,"red")
            line(post-UP*.673,post-xdir(side)*1.55,.153,"steel")
        line(start+EAST*side*2.07+NORTH*12.1,start+EAST*side*2.07+SOUTH*12.1,.123,"neon")
        var q=Vector3(side*8.1,12.62,-39.3)
        cable(q,q+NORTH*36.,3.25,.068)
    for j in 5:
        var p=Vector3(-10.3,12.+(j%3)*1.32,-23.35-j*10.53)
        var q=Vector3(10.3,p.y+rand(-2.,2.),p.z-1.29)
        festival(p,q,17,2.21,1.36,true)
        for a in 3:cable(p+UP*(1.+a*.31),q+UP*1.317,rand(.77,3.33),rand(.039,.079))
        if j%2==0:point((p+q)*.5-UP*2.13,"e74426",1.27,6.3)
    ground(Vector3(.0,8.62,-53.4),20.,3.87,"grate",.58)
    for side in [-1.,1.]:
        group_rope(Vector3(-7.11,8.64,-53.4+1.75*side),Vector3(7.11,8.64,-53.4+1.75*side),1.41,1.02,"iron")
        box(Vector3(.0,8.423,-53.4+1.91*side),Vector3(17.1,.097,.098),"mintglass",ZERO,false)
    hook(Vector3(-5.86,11.24,-50.43),Vector3(-5.39,8.62,-53.12))
    hook(Vector3(6.33,11.21,-57.),Vector3(7.47,8.63,-60.1))
    trinket(Vector3(-7.28,8.632,-62.1),3)
    prop("case",Vector3(-7.87,8.63,-62.2),1.3,.3,"01_")
    for item in [[-3.8,-32.,.39],[3.1,-41.,-.42],[-2.34,-51.,-.22],[-3.86,-66.,.89]]:
        var p=sample(item[0],item[1])
        prop("card",p,1.76,item[2])
        obstacle("barrel",p+EAST*.96,1.23,item[2])
        obstacle("gen",p+NORTH,1.63,item[2])
    for j in 12:
        box(Vector3(.0,DECK+.009,-19.-j*5.),Vector3(.133,.018,1.78),"stripe",ZERO,false)
    for j in [-1.,1.]:
        var q=Vector3(j*6.11,3.41,-71.72)
        prop("post",q,1.57,-Q*j)
        point(q+UP*4.72,"68caff",3.91,7.9)
    clouds(Vector3(.0,4.12,-37.),Vector2(26.,4.57),"59bef4",.163,.0,.075)
    clouds(Vector3(.0,4.89,-68.),Vector2(26.,7.51),"c05576",.179,.0,.038)
    fix_probe(Vector3(.0,7.83,-29.),Vector3(23.,17.,36.))
    fix_probe(Vector3(.0,7.72,-61.),Vector3(23.,17.,28.))


func xdir(s):
    return EAST*s


func island_market():
    # The avenue turns west. A broad ring around the basin and a mezzanine
    # allow counter-clockwise and clockwise approaches to all three marquees.
    ground(Vector3(-17.42,3.4,-81.54),61.38,16.58,"wet",2.71)
    ground(Vector3(-31.5,3.4,-101.),43.,44.3,"flood",3.88)
    ground(Vector3(.0,3.42,-88.77),26.392,8.693,"wet",3.64)
    wall(Vector3(11.,3.4,-89.),Vector3(11.,3.4,-70.),1.28,.567,"tar","brass")
    wall(Vector3(11.,3.4,-91.),Vector3(-7.,3.4,-91.),1.41,.59,"tar","brass")
    for j in 3:
        var x=7.87-6.*j
        bazaar(Vector3(x,DECK,-91.1),.0,2,9+j,4)
    for j in 4:
        var z=-85.-j*9.
        bazaar(Vector3(-52.1,DECK,z),Q,3,(j+8)%15,2+(j%3))
    for s in [-1.,1.]:
        var street_x=-31.5+12.5*s
        bazaar(Vector3(street_x,DECK,-122.1),.0,5,(11 if s<.0 else 13),3)
        bazaar(Vector3(street_x,DECK,-75.21),PI,5,(9 if s<.0 else 1),3)
    # A mirror pond set into a metal plinth. Visible short walls are jumpable.
    var p=SQUARE
    part("disc",p+UP*.25,Vector3(11.,.5,11.),"slate",ZERO,true)
    part("disc",p+UP*.49,Vector3(10.49,.097,10.49),"duskglass",ZERO,false)
    for i in 24:
        var alpha=float(i)/24.*TAU
        var beta=alpha+TAU/24.
        var u=Vector3(cos(alpha),0.,sin(alpha))
        var v=Vector3(cos(beta),0.,sin(beta))
        var dir=Basis(UP,Q-alpha)
        var a=p+UP*.57+u*5.23
        var b=p+UP*.57+v*5.23
        line(a,b,.079,"tealmat")
        if not i%3:
            tube(a-UP*.073,a+UP*.674,.252,"lacred")
            part("s",a+UP*.761,Vector3.ONE*.312,"lamp",ZERO,false)
        if i%6 in [2,3,4]:
            strut(a+UP*.57,b+UP*.57,.096,"brass")
    var body=StaticBody3D.new()
    add_child(body)
    var cylinder=CollisionShape3D.new()
    body.add_child(cylinder)
    var shape=CylinderShape3D.new()
    shape.radius=5.47
    shape.height=.5
    cylinder.shape=shape
    cylinder.position=p+UP*.25
    # Thin ornamental cascade and the projector.
    add_water(p+UP*.55,Vector2(7.23,7.23),32,.03,.73,.047,{"deep":Color("0e3f58"),"shallow":Color("54b8c7"),"trim":.0})
    var base=p+UP*.87
    for j in 4:
        var r=4.79-.83*j
        tube(base+UP*.34*j,base+UP*(.34*j+.28),r,"stained",null,true,"disc")
        tube(base+UP*(.34*j+.28),base+UP*(.34*j+.34),r+.08,"gold",null,true,"disc")
    part("s",p+UP*2.19,Vector3(1.863,1.31,1.86),"ice",ZERO,false)
    shaft(self,p+UP*2.7,p+UP*14.2,5.4,.61,Color(.051,.326,1.,.487))
    for j in 3:
        var rotor=at(self,p+UP*(3.8+.43*j))
        dynamics.append([rotor,UP*(.411+j*.393)])
        part("filament",ZERO,Vector3.ONE*(4.2+.68*j),"mintglass" if j%2 else "ice",ZERO,false,rotor)
        for a in 8:
            var f=Basis(UP,TAU*a/8.)
            part("t",f.z*(2.1+.34*j),Vector3(.166,.31,.113),"gold",f,false,rotor)
    point(p+UP*3.68,"59dafa",8.72,11.33)
    point(p+UP*9.1,"ff7137",6.7,12.73)
    fish_group(p+UP*10.,2.36,"f9470a","ffde78",5.01,.91,-.453)
    fish_group(p+UP*8.3,1.47,"1b6bac","bffaff",7.48,1.07,2.481)
    for j in 7:
        var a=TAU/7.*j
        fish_group(p+UP*(12.41+2.46*sin(a)),rand(.29,.46),"ff5e11","ffbb57",rand(7.,9.),1.44,a)
    # The upper balcony connects to a sloping stair from the blue shop.
    ground(Vector3(-47.21,7.76,-99.1),4.69,28.87,"grate",.417)
    slope(Vector3(-41.4,3.42,-115.46),Vector3(-47.3,7.78,-110.14),3.3,"grate",.42,.192,"brass")
    for k in 5:
        var a=Vector3(-48.3,3.4,-86.-k*6.21)
        tube(a,a+UP*5.,.268,"ink")
        line(a+UP*.711,a+UP*3.88,.276,"rubyglass")
    strut(Vector3(-44.96,7.58,-84.68),Vector3(-44.96,7.58,-113.64),.123,"match")
    group_rope(Vector3(-44.99,7.77,-90.),Vector3(-44.99,7.77,-108.),2.41,.79,"lacred")
    hook(Vector3(-43.31,11.24,-96.6),Vector3(-46.74,7.76,-97.1))
    hook(Vector3(-18.61,10.4,-108.1),Vector3(-17.4,DECK,-110.1))
    # Three neon windows are addressed in the order heard on the PA.
    for j in 3:
        var q=[Vector3(-16.,8.83,-78.14),Vector3(-44.63,10.8,-102.1),Vector3(-22.4,7.75,-118.31)][j]
        var rot=[-2.61,Q-.17,-.31][j]
        var hue=[0,1,2][j]
        target_sign(j,q,rot,[3,5,6][j])
    for j in 5:
        var start=Vector3(-51.7,16.4+rand(0.,3.),-81.-j*9.1)
        var end=Vector3(-12.,17.51+rand(-1.,2.),-84.-j*8.43)
        festival(start,end,24,1.64,1.08,true)
        cable(start+UP*.571,end+UP*.86,1.77,.052)
    for i in range(4):
        var q=Vector3(-46.62+9.8*i,DECK,-79.)
        if i!=2:supper(q,rand(-.3,.3)+PI,i%2==0)
        var r=Vector3(-46.11+i*9.9,DECK,-117.1)
        if i==0 or i==3:supper(r,.19*i,false)
    for i in range(4):
        var a=Vector3(-15.11,DECK,-95.-i*6.51)
        prop("bench",a,1.51,-Q)
        prop("lowpost",a+SOUTH*1.7,1.21,-Q)
        point(a+UP*2.16+SOUTH*1.7,"3d9dfa",3.36,6.45)
    group_rope(Vector3(-11.34,DECK,-91.37),Vector3(-11.34,DECK,-123.),2.81,1.15,"steel")
    for item in [[-39.,-91.],[-40.6,-105.],[-21.,-102.],[-26.,-84.],[-17.9,-111.2]]:
        var v=sample(item[0],item[1])
        obstacle("barrel",v,1.24,.31)
        obstacle("crate",v+EAST,1.51,-.32)
        prop("card",v+UP*.52+EAST,1.43,.42)
    prop("tape",Vector3(-24.,DECK+.11,-104.),1.34)
    trinket(Vector3(-49.,DECK+.113,-110.),4,"hat")
    light_sign(Vector3(-6.9,10.,-86.),.66,"旧影院",8.19,0)
    box(Vector3(-4.,6.,-89.76),Vector3(2.17,.064,.15),"ice")
    fix_probe(SQUARE+UP*4.91,Vector3(43.,20.,43.))
    clouds(SQUARE+UP*2.64,Vector2(44.,14.),"ca4789",.176,-.79,.017)
    clouds(SQUARE+UP*1.61,Vector2(43.,9.),"255fb6",.196,.65,.074)


func target_sign(index,p,yaw,tile):
    var node=at(self,p,Vector3(.0,yaw,.0))
    var q=at(node)
    box(ZERO,Vector3(3.53,3.53,.276),"ink",ZERO,true,node)
    print_sheet("ward_shop",tile,SOUTH*.151,Vector2.ONE*3.1,.0,.741,node,3,3)
    var part0=at(node,SOUTH*.245)
    for s in [-1.,1.]:
        box(UP*s*1.65,Vector3(3.41,.105,.09),"hotgold",ZERO,false,part0)
        box(EAST*s*1.65,Vector3(.105,3.41,.09),"hotgold",ZERO,false,part0)
    board("0%d"%(index+1),UP*2.13+SOUTH*.19,.437,.0,"ffedb1",true,node,kit.BOLD)
    var lens=at(node,UP*-2.17+SOUTH*.273)
    part("disc",ZERO,Vector3(1.126,.197,1.126),"ink",Vector3(Q,.0,.0),true,lens)
    part("o",ZERO,Vector3.ONE*1.268,"hotgold",Vector3(Q,.0,.0),false,lens)
    part("s",SOUTH*.141,Vector3.ONE*.64,"hotgold",ZERO,false,lens)
    var light=point(SOUTH*.629,"ffc265",2.13,5.43,lens)
    power.append([p+UP*-2.17+Basis(UP,yaw).z*.36,q,lens,part0,light])



func old_cinema():
    # A covered auditorium on the water. The stage spills into the street.
    ground(Vector3(-31.5,DECK,-140.),27.,38.18,"wetstone",3.61)
    for side in [-1.,1.]:
        var x=-31.5+side*12.96
        var a=Vector3(x,3.4,-123.1)
        wall(a,a+NORTH*34.94,13.62,.87,"tar")
        box(a+NORTH*17.+UP*6.4,Vector3(1.51,1.06,33.89),"lacred")
        line(a-EAST*side*.86+UP*6.4,a-EAST*side*.86+UP*6.4+NORTH*34.,.094,"neon")
        for j in 5:
            var v=a+NORTH*(1.68+j*7.76)-EAST*side*.86
            tube(v,v+UP*13.,.62,"lacred")
            for off in [1.32,6.61,11.45]:tube(v+UP*off,v+UP*(off+.33),.78,"brass")
            box(v-UP*.13,Vector3(1.83,2.46,1.89),"slate")
            collision(v+UP*4.61,Vector3(.78,9.23,.79))
            if j<4:
                var c=v+NORTH*3.79
                mural(c+UP*3.33,-side*Q,1 if j%2==1 else 7,4.59,1.14)
                point(c+UP*2.16-EAST*side*2.436,"bf2855" if j%2 else "2466b1",4.76,7.94)
        for j in 7:
            var q=Vector3(-31.5+side*6.32,3.43,-132.-j*2.44)
            ground(q,6.25,2.41,"stained",.217)
            for r in range(-2,3):
                var p=q+EAST*r*1.01
                bevel(p+UP*.52,Vector3(.927,.247,.784),"lacred")
                box(p+UP*.246,Vector3(.127,.49,.172),"steel")
                bevel(p+UP*1.07+SOUTH*.422,Vector3(.949,1.26,.236),"lacred",Vector3(.097,0,0))
                box(p+UP*.69+EAST*.48,Vector3(.083,.188,.84),"brass")
            collision(q+UP*.58,Vector3(5.07,1.3,1.06))
    box(Vector3(-31.5,17.33,-140.6),Vector3(27.29,1.,38.),"ink")
    for j in 8:
        var center=Vector3(-31.5,16.68,-124.37-j*4.34)
        box(center,Vector3(26.3,.49,.43),"brass")
        box(center-UP*.29,Vector3(21.48,.096,.096),"rubyglass",ZERO,false)
    for j in 3:
        var q=Vector3(-31.5,15.,-130.-j*10.3)
        prop("chimes",q-UP*1.1,2.79,j*.51)
        point(q-UP*1.9,"ffc088",4.79,10.8)
    var screen=Vector3(-34.63,10.39,-156.18)
    ground(Vector3(-34.63,4.21,-154.51),17.86,5.37,"stained",1.74)
    slope(Vector3(-30.,3.41,-149.63),Vector3(-30.,4.23,-152.38),4.6,"stained",.46,.16,"brass")
    box(screen,Vector3(17.8,10.16,.446),"lacred")
    box(screen+SOUTH*.276,Vector3(16.91,9.74,.242),"ink")
    solid(screen-UP*1.26-NORTH*.151,Vector3(17.86,12.91,.461),"iron")
    late_show=print_sheet("ward_shop",1,screen+SOUTH*.438,Vector2(9.04,9.04),.0,1.11,null,3,3)
    var curtain=at(self,screen)
    for s in [-1.,1.]:
        for j in 10:
            var q=Vector3.ZERO+EAST*s*(4.86+j*.377)+SOUTH*.571
            tube(q-UP*5.61,q+UP*5.17,.464,"lacred",curtain)
        tube(Vector3(-31.52,7.36,-122.18)+EAST*4.76*s,Vector3(-31.52,8.2,-122.18)+EAST*4.76*s,.961,"brass")
    film=[curtain,late_show]
    if ResourceLoader.exists("res://shore/diegetic/memory_reel.png"):
        for k in 4:
            var piece=print_sheet("memory_reel",k,screen+SOUTH*.495,Vector2(16.52,9.32),.0,1.35)
            piece.visible=false
            film.append(piece)
    shaft(self,Vector3(-31.6,14.74,-125.),screen+SOUTH*.81,6.1,.19,Color(.22,.49,1.,.448))
    point(screen+SOUTH*3.13,"ff5e33",6.41,11.2)
    box(Vector3(-31.5,12.21,-121.37),Vector3(11.5,6.9,2.31),"tar")
    box(Vector3(-31.5,9.35,-120.34),Vector3(17.64,2.65,1.14),"lacred")
    for side in [-1.,1.]:
        box(Vector3(-31.5,9.37+side*1.16,-119.733),Vector3(17.43,.09,.12),"lamp",ZERO,false)
    var fascia=Vector3(-31.5,9.354,-119.641)
    var marquee=board("海  上  影  院",fascia+UP*.177,1.08,.0,"ffefaa",true)
    letter(marquee,"marquee",1.124,11.44,"ffd99d",1.493)
    var subtitle=board("M A R I N E    P I C T U R E S",fascia-UP*.741,.194,.0,"ffdbcc",true,null,kit.MEDIUM)
    letter(subtitle,"screen",.17,6.41,"ffd1bb",1.24)
    for side in [-1.,1.]:
        var medallion=fascia+EAST*side*6.71
        part("o",medallion,Vector3(1.41,.113,1.41),"gold",Vector3(Q,.0,.0),false)
        part("disc",medallion,Vector3(1.181,.149,1.181),"ink",Vector3(Q,.0,.0),false)
        for k in 5:
            var d=Basis(SOUTH,TAU*k/5.)
            part("disc",medallion+d.y*.365+SOUTH*.116,Vector3(.291,.076,.291),"lamp",Vector3(Q,.0,.0),false)
        for i in 29:
            var pt=fascia+UP*1.477*side+EAST*(i-14)*.598
            part("s",pt,Vector3(.098,.098,.069),"lamp",ZERO,false)
    board("出口  →",Vector3(-24.43,6.1,-155.53),.56,.0,"39eeff",true)
    trinket(Vector3(-39.64,4.33,-153.52),5,"binocular")
    fix_probe(Vector3(-31.53,9.24,-140.),Vector3(26.,13.,37.),true,.738)
    frame(Vector3(-31.,5.1,-124.47),screen,68.)
    frame(Vector3(-21.6,5.1,-151.),Vector3(-31.,7.,-136.),67.)



func last_stop():
    var a=Vector3(-22.15,3.4,-159.)
    var b=Vector3(-22.15,9.4,-177.)
    slope(a,b,7.61,"flood",.458,.16,"brass")
    for s in [-1.,1.]:
        var left=a+EAST*3.69*s
        var right=b+EAST*3.69*s
        group_rope(left,right,2.,1.06,"ink")
        strut(left-UP*.19,right-UP*.19,.338,"steel")
        strut(left+UP*.027,right+UP*.027,.133,"ice")
        for j in range(4):
            var q=left.lerp(right,j/3.)
            tube(q-UP*10.,q+UP*.1,.391,"wall")
            lightpost(q,.81)
    ground(Vector3(-14.6,9.4,-184.71),24.,15.63,"flood",1.327)
    wall(Vector3(-25.96,9.4,-176.6),Vector3(-25.96,9.4,-192.5),1.24,.54,"steel","tealmat")
    wall(Vector3(-3.73,9.4,-177.33),Vector3(-3.73,9.4,-190.81),1.27,.41,"ink","brass")
    for j in range(7):
        var p=Vector3(-23.1+j*2.94,9.53,-190.36)
        bevel(p+UP*.371,Vector3(.564,1.11,2.08),"steel")
        box(p+UP*.896,Vector3(.574,.181,1.724),"blue")
        box(p+UP*.994+SOUTH*.39,Vector3(.337,.071,.581),"ink")
        part("t",p+UP*1.047+SOUTH*.42,Vector3(.217,.041,.217),"jade" if j in [3,4,5] else "ruby",ZERO,false)
        collision(p+UP*.391,Vector3(.547,1.146,1.98))
    console(Vector3(-15.97,9.4,-187.97),.0,"B")
    ground(PLATFORM+WEST*5.1+SOUTH*4.83,59.,21.46,"wetstone",1.21)
    ground(PLATFORM+WEST*5.1+NORTH*5.41,59.,.762,"paint",.331)
    for i in range(80):
        box(PLATFORM+WEST*34.3+NORTH*5.31+EAST*.743*i+UP*.009,Vector3(.296,.018,.681),"ink",Vector3(.0,.32,.0),false)
    var sign_center=Vector3(-13.,15.67,-190.33)
    for side in [-1.,1.]:
        var p=sign_center+EAST*10.38*side
        box(p-UP*4.17,Vector3(.57,9.14,.57),"steel")
        collision(p-UP*3.15,Vector3(.57,6.31,.57))
        box(p-UP*1.36+SOUTH*.198,Vector3(.12,5.41,.2),"ice",ZERO,false)
    box(sign_center,Vector3(21.16,2.21,.54),"blue")
    for side in [-1,1]:box(sign_center+UP*side*.937,Vector3(21.29,.078,.573),"ice",ZERO,false)
    board("蓝 线    ·    苔 庭 方 向",sign_center+SOUTH*.283,.844,.0,"daffff",true)
    board("B   17",sign_center+EAST*8.41+SOUTH*.294,.99,.0,"ffdc64",true,null,kit.BOLD)
    for x in range(-39,16,9):
        var base=Vector3(x,9.4,-201.)
        for s in [-1.,1.]:
            var p=base+NORTH*7.7*s
            box(p-UP*7.,Vector3(.937,26.7,.918),"steel")
            box(p+UP*.71,Vector3(1.087,1.54,1.08),"blue")
            box(p+UP*1.437,Vector3(1.12,.128,1.14),"lamp",ZERO,false)
            collision(p+UP*3.,Vector3(1.,6.3,1.))
            strut(p+UP*4.81,p+UP*6.91-SOUTH*s*3.24,.297,"ink")
        strut(base+UP*6.61+SOUTH*5.81,base+UP*6.61+NORTH*8.17,.326,"steel")
        box(base+UP*6.41,Vector3(.147,.086,12.17),"ice",ZERO,false)
        point(base+UP*5.64,"71adff",2.23,9.64)
        prop("bench",base+NORTH*2.83,1.58,.0)
    box(Vector3(-13.,16.44,-201.),Vector3(59.,.412,19.62),"iron")
    for j in 18:
        box(Vector3(-41.+j*3.26,16.72,-201.),Vector3(.361,.211,19.6),"alloy")
    for j in range(4):
        var q=Vector3(-32.41+j*12.3,9.4,-198.63)
        obstacle("case",q,1.57,j*.684,"02_")
        prop("card",q+SOUTH,1.65,.21*j)
        prop("tool",q+WEST*.762,.92)
    for i in range(-10,11):
        var p=Vector3(-9.+i*16.,8.056,-214.64)
        box(p,Vector3(16.,1.41,6.81),"dark")
        box(p-UP*6.,Vector3(1.42,14.1,2.7),"wall")
        for s in [-1.,1.]:
            box(p+SOUTH*s*1.941+UP*.83,Vector3(16.,.38,.17),"steel")
            box(p+SOUTH*s*3.42,Vector3(16.,.14,.16),"cobalt",ZERO,false)
    transit=coach_set(self,Vector3(-29.31,9.62,-214.64),Q,5,1.12,"1d5f9d")
    collision(Vector3(-11.,11.34,-214.63),Vector3(59.,4.86,5.33))
    point(Vector3(-12.41,11.296,-211.55),"ffe3a3",3.176,7.62)
    frame(Vector3(-37.11,10.92,-209.44),Vector3(-26.,11.47,-214.),55.)
    frame(Vector3(-28.73,12.48,-198.),Vector3(-6.,11.57,-211.),55.)
    var tower=Vector3(-10.1,9.41,-184.86)
    solid(tower+UP*2.35-NORTH*(-.31),Vector3(4.85,4.81,.49),"ink",Vector3(0.,.19,0.))
    mural(tower+UP*2.41,.19,6,4.6,1.56)
    prop("meter",tower+WEST*2.7,1.557,.1)
    fix_probe(Vector3(-15.,12.47,-202.6),Vector3(48.,10.,21.))
    for i in range(3):
        var q=Vector3(-62.+i*23.,31.+i*13.,-183.)
        var car=coach_set(self,q,-Q,3,.87,"ac285c" if i==0 else "135484",false)
        skyships.append([car,q,19.+i*7.,i*.17])
        box(q-UP*1.61,Vector3(388.,.981,5.92),"dark",ZERO,false)
        for side in [-1.,1.]:
            box(q-UP*1.23+SOUTH*3.03*side,Vector3(388.,.089,.113),"cobalt",ZERO,false)


func reset_signs():
    lamps_on=0
    for bundle in power:
        bundle[2].visible=true
        bundle[3].visible=true
        bundle[4].light_color=Color("ffc265")


func light_switch(i):
    power[i][2].visible=false
    power[i][3].visible=false
    power[i][4].light_color=Color("4cffe2")
    lamps_on+=1


func restart_scene(flags):
    reset_signs()
    if flags.get("market",false):
        for i in power.size():light_switch(i)
    stage_time=.005 if flags.get("projector",false) else .0
    project()
    station_pulse=0. if not flags.get("platform",false) else 8.
    transit.position.x=-29.31 if station_pulse>7. else 166.6
    ghost_train.visible=true


func reveal(flag_name):
    if flag_name=="platform":station_pulse=.02
    if flag_name=="projector":stage_time=.005


func project():
    if film.size()<6:return
    var f=smoothstep(.0,.975,stage_time)
    film[0].scale.x=1.+f*.92
    late_show.visible=f<.25
    var step=clampi(int((stage_time-.38)/3.25),0,3)
    for i in 4:
        var active=stage_time>.285 and i==step
        var slide=film[2+i]
        slide.visible=active
        if active:
            var t=stage_time-.38-i*3.25
            var brightness=(.5+.85*smoothstep(.0,.42,t))*(.954+.046*sin(stage_time*74.32))
            if i<3:brightness*=1.-.81*smoothstep(2.87,3.25,t)
            slide.material_override.emission_energy_multiplier=brightness
            slide.scale=Vector3.ONE*(1.+.026*smoothstep(.0,3.25,t))


func screenplay(task,t):
    var f=smoothstep(.0,task.duration,t)
    var q=Vector3(-33.56,6.57,-132.74).lerp(Vector3(-34.63,8.31,-140.24),f)
    return [q,task.p+UP*.24,lerpf(49.,41.,f)]


func depart(t,pilot):
    var f=smoothstep(.0,2.74,t)
    transit.position.x=-29.31-f*f*43.
    pilot.camera.position.y=1.63+f*.682
    pilot.camera.look_at(Vector3(-19.-f*21.,12.41,-214.6))



func district_route():
    var ticket=Vector3(-15.97,DECK+6.,-187.97)
    var vintage=Vector3(-33.2,DECK,-129.71)
    console(vintage,.0,"17")
    marker(Vector3(.0,11.33,14.9),Vector3(.0,10.,-37.),"天台码头")
    span(sample(.17,-24.3),"walk","走进浮灯市","沿缆车坡道下行，寻找末班车站",{"radio":["w01","w02","w03"],"radius":4.6})
    span(sample(.0,-31.),"fight","穿越柳巷","巷口有伏兵    ·    连续按空格二段跳",{"waves":[
        [[2,2.,-38.],[0,-.96,-33.],[1,-5.,-36.,6.13],[9,.0,-46.,3.37]],
        [[4,-2.34,-47.,6.],[3,3.4,-46.,5.1],[0,-2.7,-39.],[2,.71,-42.],[0,.0,-33.]]
    ]})
    marker(Vector3(-.77,3.71,-38.64),Vector3(.0,8.,-55.),"灯笼街")
    span(sample(.78,-56.87),"walk","穿过天桥","上层走廊有遗音    ·    按 T 呼叫灯仔扫描",{"radio":["w04"],"radius":5.26})
    span(sample(.12,-64.),"fight","排除封街机群","先打断白色水母的修复光束",{"waves":[
        [[0,2.4,-63.],[5,.0,-68.],[9,3.,-58.,3.91],[9,-1.64,-60.,4.51]],
        [[3,-.58,-74.,4.11],[2,1.3,-69.],[1,3.13,-71.,5.],[2,-3.4,-72.],[9,1.,-59.,3.8]]
    ]})
    marker(Vector3(-1.,3.8,-68.42),Vector3(-9.,6.,-81.),"锦鲤池")
    span(sample(-23.87,-92.),"walk","找到锦鲤池","从旧影院招牌下方左转",{"radius":5.73,"via":[sample(-.65,-81.),sample(-16.4,-83.41)],"radio":["w05","w06"]})
    span(sample(-24.,-95.),"tune","点亮三盏暗号灯","瞄准招牌下方的金色圆灯射击",{"radio":["w07","w08"],"labels":["金鲤","白鹤","列车"],"flag":"market"})
    marker(Vector3(-23.91,3.78,-93.5),Vector3(-32.1,9.76,-99.),"鲤鱼跃龙门")
    span(SQUARE,"fight","让银幕重新亮起","利用鱼池东侧和西侧的潮索变换位置",{"radio":["w09"],"waves":[
        [[1,-24.,-110.,5.7],[4,-42.,-94.,6.41],[0,-19.,-100.],[2,-35.,-109.],[0,-37.,-84.]],
        [[5,-32.,-112.],[1,-39.,-89.,5.3],[3,-22.,-106.,5.17],[2,-20.,-94.],[9,-25.,-107.,4.2],[9,-18.,-104.,3.77]]
    ]})
    span(vintage,"use","进入海上影院","找到正中走道的放映台",{"action":"放映旧胶片","radius":3.07,"radio":["w10"],"via":[sample(-23.,-104.),sample(-31.6,-116.),sample(-31.5,-123.4)],"flag":"projector"})
    marker(Vector3(-31.59,3.7,-129.),Vector3(-34.63,10.2,-156.1),"十七年前")
    span(Vector3(-34.63,10.2,-156.1),"reel","看完最后一场电影","倾听广播里的告别",{"radio":["w11","w12","w13"],"duration":13.62})
    span(sample(-22.15,-165.),"walk","从银幕右侧离开","沿右侧台阶，登上车站",{"via":[sample(-31.5,-147.87),sample(-22.15,-149.72)],"radio":["w14","w15"],"radius":3.8})
    marker(Vector3(-22.33,9.73,-181.5),Vector3(-14.7,11.76,-191.),"蓝线站台")
    span(ticket,"use","唤醒售票机","核验第十七号车票",{"action":"检票","radius":2.83,"radio":["w16"]})
    span(sample(-12.7,-199.46),"walk","进入蓝线车站","前往 B17 站台",{"via":[sample(-13.,-192.1)],"radius":4.77,"flag":"platform"})
    span(PLATFORM+WEST*5.+SOUTH*4.3,"fight","掩护末班列车进站","在站台上迎战    ·    注意脚下水面",{"radio":["w17"],"waves":[
        [[2,-4.,-202.],[9,-21.,-204.,3.71],[4,4.,-201.,5.01],[1,-30.,-199.,4.41],[0,-23.,-203.]],
        [[0,-2.,-201.],[3,-29.,-202.,4.67],[5,-25.,-200.],[5,-.15,-202.],[9,-12.,-205.,3.63],[9,-20.,-202.,4.31]]
    ]})
    span(sample(-10.11,-210.33),"exit","上车","靠近蓝线列车，前往苔庭",{"action":"登上列车","radio":["w18","w19"],"radius":3.1})


func on_tick(dt):
    city_tick(dt)
    if stage_time>.0:
        stage_time+=dt
        project()
    for item in skyships:
        item[0].position.x=fposmod(city_time*item[2]+item[3]*744.,390.)-175.
    if station_pulse>.0:
        station_pulse+=dt
        transit.position.x=-29.31+pow(1.-clampf(station_pulse/6.31,.0,1.),2.3)*196.
    for j in power.size():
        var o=power[j]
        o[2].rotation.z=sin(city_time*1.6+j)*.14
        o[4].light_energy=2.21+sin(city_time*3.2+j)*1.16
