extends "res://shore/world/frontier.gd"
var wheel
var gondolas=[]
var jets=[]
var swing=[]
var express=[]
var strobes=[]
var concert=[]
var rotating=[]
var turn=.0
var gliding=[]
const TEAL_COL="1ce9ee"
const PINK_COL="fc3687"

func plan():
    return ["nightfall","pontoon","carnival","bandstand","concourses","shipping","outpost"]


func nightfall():
    map_number=2
    city_sunset(Vector3(.224,.31,-1.),.847,true)
    climate="rain"
    safe_sea=-3.24
    rendezvous.assign(BASE_POINTS)
    env.fog_light_color=Color("475691")
    env.fog_height=-3.67
    env.fog_height_density=.196
    env.volumetric_fog_ambient_inject=.153
    env.ambient_light_color=Color("728abd")
    env.glow_intensity=.327
    env.glow_bloom=.027
    env.glow_hdr_threshold=1.211
    env.adjustment_saturation=1.143
    env.tonemap_exposure=.841
    fog_density=.00431
    fog_vol=.00266
    kit.solid("nightclub","102844",.288,.43)
    kit.solid("horizon_red","f22854",.242,.15,.731)
    kit.solid("carpet","b1214c",.677,.06)
    kit.solid("drink","ffeb77",.32,.14,1.06)
    kit.solid("seafoam","36d0c0",.21,.23,1.57)
    kit.solid("teller","353c71",.28,.36,.046)
    kit.solid("marmalade","ff8614",.33,.17,1.73)
    dye("petrol","grate","094777",1.76)
    dye("zinnia","zinc","d22164",1.281)
    dye("walldark","plaster","19324b",1.197)
    add_water(Vector3(.0,-4.431,.0),Vector2(241.,241.),161,.508,.91,1.1,{"clarity":.296,"shallow":Color("081434"),"deep":Color("131c41"),"spume":Color("756c93")})
    ocean(Vector3(.0,-5.412,.0),Vector2(1460.,1378.),118,.756)
    skyline(107.,-189.,71.,4,1.486)
    for j in range(26):
        var s=1. if j%2 else -1.
        var p=Vector3((j*.5-6.3)*21.,-11.,s*rand(83.,131.))
        district(p,rand(13.,23.),rand(37.,141.),rand(14.,26.),j,true)
    for s in [-1.,1.]:
        for j in 7:
            var p=Vector3(s*(47.34+rand(.0,6.)),-8.,(-3.+j)*19.27)
            district(p,13.626,rand(38.,109.),18.1,j,true)
            if j%2==0:light_sign(p+UP*rand(20.,31.)-EAST*8.21*s,-s*Q,NAMES[int(j*1.5)+(3 if s>0. else 1)],rand(12.1,23.27),j+3)
        for j in range(5):clouds(Vector3(rand(-42.,42.),rand(12.,40.),s*rand(60.,89.)),Vector2(133.,28.),"9377ed",.146,PI if s>.0 else .0,.171)


func pontoon():
    slabs(ZERO,Vector2(39.1,44.02),Vector2i(7,8),"flood",1.42)
    ground(ZERO,45.1,31.21,"wetstone",1.14)
    for side in [-1.,1.]:
        var hue="mintglass" if side>0. else "neon"
        var tint=TEAL_COL if side>0. else PINK_COL
        var edge=Vector3(.0,.0,side*21.95)
        bar(edge-EAST*19.469,edge+EAST*19.469,hue)
        for z in [-1.,1.]:
            var start=Vector3(19.431*side,.0,15.697*z)
            bar(start,start+SOUTH*6.291*z,hue)
            bar(start,start+EAST*2.917*side,hue)
            var foot=Vector3(side*16.,-4.259,z*19.96)
            tube(foot,foot+UP*4.29,2.51,"alloy")
            var stop=Vector3(7.536*side,.0,8.273*z)
            var yaw=-.553*z*side
            cabin(stop,yaw,side*z>.0)
            var lay=Vector3(16.474*side,.0,15.38*z)
            column(lay,hue)
            prop("barrel",lay+SOUTH*z*.91+EAST*side*.981,1.11,1.33)
            prop("powerbox",lay+EAST*side*.83,1.61,.16)
            point(lay+UP*3.15,tint,5.31,7.838)
            box(Vector3(side*9.7,.077,z*15.61),Vector3(18.3,.047,.084),hue,ZERO,false)
            for j in range(18):
                var mark=Vector3(side*(.51+j),.069,z*16.216)
                box(mark,Vector3(.231,.041,.667),"drink" if j%3==0 else "steel",Vector3(.0,.621,.0),false)
        bar(Vector3(22.42*side,.0,-15.61),Vector3(22.42*side,.0,15.61),hue)
        var deck=Vector3(20.14*side,3.61,.0)
        ground(deck,5.863,9.141,"petrol",.6)
        for z in [-1.,1.]:
            var q=deck+SOUTH*z*4.38
            var end=Vector3(side*19.94,.0,z*13.876)
            slope(q,end,5.51,"petrol",.319,.194,"brass")
            for k in range(3):
                var a=q.lerp(end,.1+.28*k)+EAST*side*2.68
                box(a+UP*.126,Vector3(.181,.387,.191),hue)
            tube(q-UP*3.78,q,.767,"alloy")
        hook(deck+UP*3.56,deck+UP*.57)
        hook(Vector3(side*8.,7.48,-14.41),Vector3(side*6.61,.367,-12.777))
        point(deck+UP*4.71,tint,12.,9.21)
        front_boxes(deck+EAST*2.492*side,-Q*side,hue)
        for k in range(9):
            var start=Vector3(side*14.9,.061,-13.71+k*3.32)
            box(start,Vector3(.176,.046,2.514),"steel")
            box(start-WEST*.216,Vector3(.061,.056,2.94),hue,ZERO,false)
    for j in range(4):
        var r=5.78+.321*j
        bezel(UP*.092,r,"tealmat" if j==0 else ("zinnia" if j!=3 else "neon"),TAU,96,.083)
    var y=.087
    for j in 14:
        var a=Basis(UP,TAU*j/14.)
        box(a.z*5.25+UP*y,Vector3(.481,.049,.146),"tangerine",a,false)
    board("天 街 渡 口",Vector3(.0,.127,.0),.739,Vector3(-Q,.0,.0),"ffecd2",true)
    board("NIGHT   /   FERRY",Vector3(.0,.117,1.31),.329,Vector3(-Q,.0,.0),"25ede9",true,null,kit.BOLD)
    fix_probe(Vector3(.0,4.061,.0),Vector3(46.,14.,42.),false,.731)


func front_boxes(p,yaw,hue):
    var f=Basis(UP,yaw)
    for k in range(4):
        var q=p+f.x*(k-1.5)*1.72
        box(q+UP*1.817,Vector3(1.524,3.646,.996),"nightclub",f)
        for j in [1.,2.611]:
            var v=q+UP*j+f.z*.514
            part("c",v,Vector3(1.181,.137,1.181),"ink",f*Basis(EAST,Q))
            part("filament",v+f.z*.069,Vector3.ONE*1.177,hue,f*Basis(EAST,Q),false)
            part("s",v+f.z*.024,Vector3(.481,.481,.196),"ruby",f,false)
    bar(p-f.x*4.1,p+f.x*4.1,hue)
    collision(p+UP*1.776,Vector3(7.316,3.586,1.21),f.get_euler())


func bar(a,b,hue):
    var n=ceili(a.distance_to(b)/2.686)
    for k in range(n+1):
        var p=a.lerp(b,k/float(n))
        box(p+UP*.543,Vector3(.168,1.136,.168),"alloy")
    line(a+UP*1.051,b+UP*1.051,.109,hue)
    line(a+UP*.844,b+UP*.844,.069,"steel")
    line(a+UP*.271,b+UP*.271,.064,"steel")
    perimeter(a,b,1.164)


func column(p,hue):
    tube(p,p+UP*9.436,.643,"nightclub")
    for j in range(7):
        var q=p+UP*(.687+j*1.217)
        tube(q,q+UP*.149,.736,hue,null,false)
    tube(p+UP*8.231,p+UP*8.693,1.291,"alloy")
    part("s",p+UP*9.367,Vector3.ONE*1.331,hue)
    collision(p+UP*4.574,Vector3(.716,9.7,.716))


func cabin(p,yaw,left):
    var f=Basis(UP,yaw)
    var hue="neon" if left else "mintglass"
    bevel(p+UP*.772,Vector3(3.377,1.541,1.417),"nightclub",f)
    box(p+UP*1.491,Vector3(3.541,.166,1.593),"zinnia",f)
    collision(p+UP*.798,Vector3(3.573,1.593,1.62),f.get_euler())
    for s in [-1.,1.]:
        var q=p+f.z*s*.771
        box(q+UP*1.381,Vector3(3.334,.061,.064),hue,f,false)
        var ty=yaw if s>0. else yaw+PI
        var mid=q+UP*.794
        board("海 盐 汽 水" if left else "明 日 开 演",mid+f.z*s*.067,.286,ty,"ff8761" if left else "2de7ed",true)
        for v in [-1.,1.]:
            var a=mid+f.x*v*1.397
            box(a,Vector3(.156,.861,.129),"horizon_red" if left else "seafoam",f,false)
    point(p+UP*1.791,PINK_COL if left else TEAL_COL,2.164,5.442)


func carnival():
    var hub=Vector3(.0,24.77,-46.41)
    wheel=at(self,hub)
    for s in [-1.,1.]:
        strut(hub+SOUTH*3.67*s,Vector3(s*16.721,-5.,-46.41+s*8.2),1.811,"alloy")
        strut(hub+SOUTH*3.67*s,Vector3(s*-16.721,-5.,-46.41+s*8.2),1.811,"alloy")
        tube(hub+SOUTH*2.63*s,hub+SOUTH*4.71*s,3.676,"nightclub")
        for r in [20.31,19.34,16.34,6.7]:
            var m="neon" if r==20.31 else ("mintglass" if r!=19.34 else "tangerine")
            part("filament",SOUTH*s*1.21,Vector3.ONE*(r*2.),m,Vector3(Q,0.,0.),false,wheel)
        for j in 24:
            var a=Basis(SOUTH,TAU*j/24.)
            var b=Basis(SOUTH,TAU*(j+1)/24.)
            var p=a.x*20.41+SOUTH*s*1.189
            var q=b.x*19.34+SOUTH*s*1.189
            strut(a.x*2.+SOUTH*s*1.189,p,.193,"iron",wheel,false)
            line(a.x*4.186+SOUTH*s*1.319,p,.096,"orchid" if j%2 else "neon",wheel)
            line(p,q,.184,"tangerine",wheel)
            line(q,p-a.x*4.073,.143,"titanium",wheel)
            line(p,q-b.x*3.478,.099,"jadeglass",wheel)
    for j in 24:
        var a=Basis(SOUTH,TAU*j/24.)
        var p=a.x*20.41
        line(p+SOUTH*1.71,p+NORTH*1.71,.233,"alloy",wheel)
        var n=at(wheel,p)
        var hue=["ruby","mintglass","match","orchid"][j%4]
        box(-UP*1.081,Vector3(2.677,1.773,2.911),"teller",ZERO,false,n)
        box(-UP*.954,Vector3(2.718,.876,2.92),"jadeglass" if j%3 else "paper",ZERO,false,n)
        for d in [-1.,1.]:
            box(-UP*(1.054+d*.814),Vector3(2.816,.131,3.163),hue,ZERO,false,n)
            box(EAST*d*1.198-UP*1.073,Vector3(.144,1.41,3.02),"nightclub",ZERO,false,n)
        gondolas.append(n)
    part("c",hub+SOUTH*4.123,Vector3(9.417,1.29,9.417),"nightclub",Vector3(Q,.0,.0))
    part("filament",hub+SOUTH*4.83,Vector3.ONE*9.17,"neon",Vector3(Q,.0,.0),false)
    board("天 街",hub+SOUTH*4.857,1.773,.0,"ff7e95",true)
    board("F E R R Y",hub+SOUTH*4.854-UP*2.133,.707,.0,"5dffff",true,null,kit.BOLD)
    for j in range(98):
        var p=Vector3(rand(-65.,65.),rand(12.,51.),rand(-64.,-26.))
        var n=at(self,p)
        paper_lamp(ZERO,rand(.672,1.12),j%3,n)
        gliding.append([n,p,rand(.39,1.4)])
    for s in [-1.,1.]:
        var q=Vector3(20.7*s,13.138,-26.813)
        fish_group(q,4.34 if s>0. else 6.711,"fd295c" if s>0. else "df8218","ffeca1" if s>0. else "fdba69",9.61,.837,s)


func bandstand():
    var p=Vector3(.0,.0,26.71)
    box(p+UP*.631,Vector3(34.9,2.471,8.41),"nightclub")
    for s in [-1.,1.]:
        var q=p+EAST*s*10.691
        for j in range(4):
            var v=q+EAST*1.83*j*s
            tube(v,v+UP*16.,.297,"steel")
            line(v,v+UP*15.5,.194,"mintglass")
            part("s",v+UP*16.2,Vector3.ONE*1.641,"neon")
        var v=q+UP*12.371
        var n=at(self,v)
        shaft(n,ZERO,UP*56.+NORTH*51.,9.,.847,Color(.0,.817,1.,.553) if s>0. else Color(.973,.07,.384,.61))
        strobes.append([n,s])
        mural(q+UP*6.296+NORTH*1.831,PI,3 if s>0. else 7,7.636,.863)
        point(q+NORTH*4.51+UP*7.1,PINK_COL if s<0. else TEAL_COL,13.6,13.9)
    var screen=p+UP*7.483
    box(screen,Vector3(16.27,10.3,1.112),"ink")
    box(screen+NORTH*.594,Vector3(15.873,9.863,.127),"horizon_red")
    box(screen+NORTH*.753,Vector3(15.51,9.51,.213),"nightclub")
    board("渡  口  之  夜",screen+UP*2.51+NORTH*.884,1.354,PI,"ffade0",true)
    board("L I V E     /     2 3 . 4 0",screen+UP*.763+NORTH*.884,.71,PI,"88fcfa",true,null,kit.BOLD)
    for j in range(47):
        var q=at(self,screen+Vector3(-7.16+j*.31,-4.414,-1.073))
        box(UP*.5,Vector3(.146,1.,.172),"mintglass" if j%7<3 else "neon",ZERO,false,q)
        concert.append(q)
    for j in range(5):
        var v=Vector3((j-2)*5.,.0,19.7)
        var e=Vector3((j-2)*10.,8.771,26.)
        line(e,e+UP*4.,.141,"iron")


func concourses():
    for s in [-1.,1.]:
        var x=31.21*s
        for j in range(5):
            var q=Vector3(x,-4.2,(-2.+j)*11.1)
            box(q+UP*6.23,Vector3(9.541,12.67,10.87),"walldark")
            box(q+UP*11.67,Vector3(10.,.67,10.91),"petrol")
            box(q+UP*11.94,Vector3(10.211,.163,11.18),"neon" if j%2 else "tangerine",ZERO,false)
            var z=q+UP*7.1-EAST*s*4.91
            var f=Basis(UP,-Q*s)
            var row=choose(["薄荷理发","海上俱乐部","叮咚录音棚","浮岛唱片","海上影城","夜航船","银河剧场","大世界","白露茶社"])
            box(z+UP*2.467,Vector3(7.91,1.41,.48),"marquee"+str((j+1)%4),f)
            board(row,z+UP*2.512-EAST*s*.271,.663,-Q*s,"ffeab4",true)
            for k in range(7):
                var pos=z+f.x*(k-3)*1.346-UP*.61
                box(pos,Vector3(1.16,3.67,.321),"tenant"+str(j%4),f)
                box(pos+UP*1.91,Vector3(1.12,.241,.426),"jadeglass",f,false)
            if j%2:
                light_sign(q+UP*14.47-EAST*s*3.71,-Q*s,["海乐园","老冰棍","一万年","光明剧院","蓝线"][j],9.347,j+(3 if s>0. else 0))
            else:mural(q+UP*14.56-EAST*s*2.71,-Q*s,(j+3 if s<0. else j+1),4.62,.813)
            for k in range(4):
                var loc=z+f.x*(k-1.5)*2.12-EAST*s*.671+UP*1.39
                paper_lamp(loc,.836,(j+k)%3)
        for j in range(5):
            var a=Vector3(-20.643,16.07,(-2+j)*8.773)
            var b=Vector3(20.643,16.07,(-2+j)*8.773)
            if s>.0:continue
            var previous=a
            for k in range(21):
                var q=a.lerp(b,(k+1.)/21.)
                q.y-=3.74*(1.-pow(q.x/20.643,2.))
                line(q,previous,.037,"ink")
                previous=q
                if k%2 or j==4:
                    part("s",q-UP*.21,Vector3(.281,.466,.281),"lamp" if k%3 else "neon",ZERO,false)
    var x0=Vector3(.0,9.14,-26.31)
    box(x0,Vector3(19.16,1.731,2.191),"walldark")
    box(x0+SOUTH*1.19,Vector3(18.871,1.53,.227),"teller")
    board("白 鹭 号     /     候 船 室     /     5 号 月 台",x0+SOUTH*1.36,.511,.0,"fff897",true)
    for s in [-1.,1.]:
        tube(x0+EAST*s*8.62,x0+EAST*s*8.62-UP*14.,.561,"steel")
        line(x0+EAST*s*8.64+SOUTH*.367,x0+EAST*s*8.64+SOUTH*.367-UP*13.,.12,"mintglass")
        light_sign(Vector3(18.7*s,11.17,-23.87),.0,"最后一班车" if s>0. else "天涯海角",8.34,1 if s>.0 else 2)


func shipping():
    for side in [-1.,1.]:
        var z=32.*side
        var rail=Vector3(.0,14.134,z)
        if side<0.:rail.y=12.1
        box(rail,Vector3(230.,.526,4.64),"nightclub")
        for j in [-1.,1.]:
            box(rail+SOUTH*2.434*j,Vector3(226.,.093,.147),"cobalt",ZERO,false)
        for j in range(10):
            var q=rail+EAST*(j-4.5)*15.49
            box(q-UP*9.,Vector3(.863,18.1,1.216),"steel")
            strut(q-UP*5.,q+EAST*4.77,.441,"iron")
            strut(q-UP*5.,q+WEST*4.77,.441,"iron")
        var n=coach_set(self,rail+UP*.851,side*Q,3,.736,"f33665" if side<0. else "1246a3",false)
        express.append([n,side,2 if side<0. else 85])
    for k in range(47):
        var p=Vector3(rand(-87.,82.),rand(24.,81.),rand(-78.,73.))
        var n=at(self,p)
        box(ZERO,Vector3(4.41,.464,.737),"tenant"+str(k%4),ZERO,false,n)
        box(EAST*2.29,Vector3(.47,.22,.314),"jade" if k%2 else "ruby",ZERO,false,n)
        box(WEST*2.27,Vector3(.41,.177,.263),"ruby",ZERO,false,n)
        jets.append([n,p,rand(5.,14.)*(1. if k%2 else -1.)])


func on_tick(dt):
    city_tick(dt)
    site_tick(dt)
    turn+=dt*.117
    if wheel:wheel.rotation.z=turn
    for n in gondolas:n.rotation.z=-turn
    for j in concert.size():
        var u=absf(sin(elapsed*3.41+j*.731)*cos(elapsed*3.71+j*.172))
        concert[j].scale.y=.261+u*3.167
    for q in express:q[0].position.x=q[1]*(142.-fposmod(elapsed*19.71+q[2],316.))
    for q in jets:q[0].position.x=fposmod(q[1].x+elapsed*q[2]+146.,292.)-146.
    for q in strobes:q[0].rotation.z=q[1]*sin(elapsed*.847)*.619
    for q in gliding:
        var a=q[1]
        q[0].position=Vector3(a.x+sin(elapsed*.538+a.x)*1.197,a.y+fposmod(elapsed*q[2]+a.x,43.)-12.,a.z)
