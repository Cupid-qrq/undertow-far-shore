extends "res://shore/maps/egret.gd"

# Keep crew, deck and contacts in the cutter's frame. The chart is moved
# under her. At the berth its inverse transform is exactly the identity for
# the dock, so the FPS movement solver sees stationary collision geometry.
const PORTS=["红沙船厂","听风台","长明角"]
const AREAS=["造船湾","薄暮岬","东外港"]
const LENGTHS=[1310.,1510.,1690.]
const CHANNELS=[
    [[.0,.0],[.0,168.],[-61.,345.],[-59.,518.],[19.,719.],[68.,899.],[22.,1094.],[.0,1310.]],
    [[.0,.0],[39.,170.],[111.,375.],[64.,612.],[-21.,780.],[-111.,973.],[-41.,1211.],[.0,1510.]],
    [[.0,.0],[-83.,223.],[21.,435.],[63.,648.],[-52.,891.],[-107.,1143.],[17.,1398.],[.0,1690.]]
]
const THRESHOLD=[36.,34.,34.]
const DOCK=Vector3(53.,DECK,10.)
const PANEL=Vector3(75.,DECK,10.)
const START_POS=Vector3(10.7,DECK+.33,10.)
const WATCH=[0,1,2]
var routes=[]
var berth=[]
var pylons=[]
var reefs=[]
var docks=[]
var moving_parts=[]
var glass_lights=[]
var race_gates=[]
var hazards=[]
var route_index=-1
var surface
var backdrop_time=.0
var wash_level=.0
var flash_burst=.0
var wheel_position=.0
var spray_pools=[]
var vehicle
var forward_speed=.0
var heading0=.0
var river_phase=.0


func plan():
    return ["launch","form","engine","saloon","gallery","bridge","mast","course_one","course_two","course_three","finalize"]


func launch():
    super()
    for obj in sea_front:obj[0].visible=false
    cruise_speed=.0
    ripples.material_override.set_shader_parameter("wake_speed",.0)
    surface=ripples.material_override
    surface.set_shader_parameter("driven",true)
    kit.solid("pilot_lamp","ffb82e",.31,.37,2.13)
    kit.solid("prismatic","51f8fa",.27,.11,1.64)
    kit.solid("crossing","11c9ca",.29,.44,.91)
    kit.solid("sea_red","fa4722",.37,.39,1.34)
    kit.solid("butter","ffdf95",.46,.34,.2)
    kit.solid("tile","132d39",.46,.54)
    kit.solid("saffron","ffa319",.39,.58)
    kit.solid("wetcliff","374347",.69,.26)
    kit.solid("mosscliff","4c5a47",.87,.05)
    kit.solid("pitch","0b191d",.38,.6)
    kit.solid("inkred","ac2a14",.51,.27)
    kit.solid("safety","fff3bd",.67,.18)
    kit.solid("silver","9bd5e2",.31,.81)
    kit.solid("glass_green","0bd9b1",.14,.24,.66)
    kit.solid("counter","384156",.41,.57)
    rng.seed=18664329


func course_one():
    lay(0)


func course_two():
    lay(1)


func course_three():
    lay(2)


func center_at(n,d):
    var stops=CHANNELS[n]
    for i in range(1,stops.size()):
        var a=stops[i-1]
        var b=stops[i]
        if d<=b[1]:
            return lerpf(a[0],b[0],smoothstep(a[1],b[1],d))
    return .0


func lay(n):
    var lane=at(self)
    routes.append(lane)
    lane.visible=false
    pylons.append([])
    reefs.append([])
    var stops=CHANNELS[n]
    var length0=LENGTHS[n]
    for i in 35:
        var s=1. if i%2 else -1.
        var along=rand(-86.,length0+134.)
        var p=Vector3(center_at(n,along)+s*rand(139.,319.),-7.,-along)
        var node=at(lane,p)
        var size0=rand(16.,32.)
        var height=rand(31.,118.)
        for k in 5:
            var delta=Vector3(rand(-13.,13.),.0,rand(-31.,31.))
            var h=height*rand(.49,1.37)
            var extent=Vector3(size0*rand(.57,.99),h,size0*rand(.69,1.13))
            part("butte"+str((i+k)%5),delta,extent,"rocky"+str(sector),Vector3(.0,rand(-PI,PI),.0),false,node)
        for k in 3:
            var q=Vector3(-s*26.,6.,rand(-31.,31.))
            prop("outcrop",q,Vector3(28.,18.,31.),rand(-PI,PI),-1,false,node,.48)
        if n==0 and i%4==0:derrick(node,Vector3(-s*27.,5.,.0),s)
        elif n==1 and i%3==0:turbine(node,Vector3(-s*29.,5.,.0),rand(.74,1.29))
        elif n==2 and i%5==0:signal_tower(node,Vector3(-s*27.,4.,.0),.77,false)
    for j in range(1,stops.size()-1):
        var at0=Vector3(stops[j][0],.0,-stops[j][1])
        var m=at(lane,at0)
        pylons[n].append(m)
        fairway(m,j,n)
        var sides=[-1.,1.] if n>0 or j>2 else [1. if j%2==0 else -1.]
        for sign0 in sides:
            var distance=stops[j][1]+rand(-47.,37.)
            var x0=sign0*rand(64.,96.)+center_at(n,distance)
            var r=rand(12.,19.)
            var node=at(lane,Vector3(x0,.0,-distance))
            reefs[n].append([node,r,x0,distance])
            shoal_marker(node,r,j+n)
    for j in 74:
        var d=rand(.0,length0-17.)
        var x=center_at(n,d)
        var side=1. if j%2 else -1.
        var spread=rand(78.,114.)
        var position0=Vector3(x+spread*side,.0,-d)
        if j%7==2:
            var pos=at(lane,position0)
            var craft=foundry().mount("egret",pos,foundry().material("d76128","61f6ec","c4ddd7",1.24,.67))
            craft.rotation.y=rand(-2.,2.)
            craft.scale=Vector3.ONE*rand(.6,1.621)
            floaters.append([craft,.0,rand(.0,4.)])
        else:
            tube(position0-UP*.61,position0+UP*1.67,1.61,"orange",lane,false,"disc")
            tube(position0+UP*1.2,position0+UP*4.2,.24,"butter",lane,false)
            tube(position0+UP*3.78,position0+UP*4.4,.94,"cyan" if side>0. else "tail",lane,false)
    # Paired ports share only the final approach to the gangway.
    var pier=at(lane,Vector3(.0,.0,-length0))
    docks.append(pier)
    var body=StaticBody3D.new()
    add_child(body)
    body.collision_layer=0
    berth.append(body)
    commercial(pier,n)
    if n==0:yard(pier)
    if n==1:temple(pier)
    if n==2:headlight(pier)
    var board0=at(pier,PANEL)
    board0.rotation.y=-Q
    console_set(board0,n)


func fairway(node,id,n):
    var span0=THRESHOLD[n]
    for s in [-1.,1.]:
        var p=EAST*s*span0
        for k in 5:
            var base=p+UP*k*1.76
            tube(base-UP*.51,base+UP*1.62,2.74,"saffron" if k%2 else "pitch",node,true)
            tube(base+UP*.56,base+UP*1.16,2.81,"pilot_lamp" if k==3 else "silver",node,false)
        tube(p-UP*.93,p+UP*2.66,5.36,"saffron",node,true,"taper")
        tube(p+UP*7.1,p+UP*18.11,.43,"brass",node)
        tube(p+UP*8.21,p+UP*16.61,.89,"pilot_lamp",node,false)
        for h in [11.1,14.1]:
            var center=p+UP*h+EAST*s*4.63
            strut(center-EAST*s*2.2,center+UP*2.,.91,"pilot_lamp",node,false)
            strut(center-EAST*s*2.2,center-UP*2.,.91,"pilot_lamp",node,false)
        box(p+UP*20.47,Vector3(6.1,6.31,.86),"pitch",ZERO,true,node)
        board("%02d"%id,p+UP*20.46+SOUTH*.49,3.67,.0,"ffe7a7",true,node,kit.BOLD)
        tube(p+UP*23.37,p+UP*24.1,1.21,"lamp",node,false)
    var r=span0
    for k in 52:
        var a=PI*k/52.
        var b=PI*(k+1)/52.
        var x=EAST*cos(a)*r+UP*(sin(a)*21.7+8.11)
        var y=EAST*cos(b)*r+UP*(sin(b)*21.7+8.11)
        if k%4!=0:line(x,y,.318,"pilot_lamp",node)
        if k%2:line(x-UP*1.17,y-UP*1.17,.145,"pilot_lamp",node)


func shoal_marker(node,r,k):
    prop("outcrop",Vector3(.0,-1.66,.0),Vector3(r*1.39,r*1.44,r*1.46),k*.93,-1,true,node,.7)
    for i in 7:
        var p=Basis(UP,i*TAU/7.).x*r*.42-UP*1.46
        part("butte"+str(i%5),p,Vector3(r*.43,r*rand(.36,.92),r*.419),"rocky"+str(sector),ZERO,true,node)
    part("filament",UP*.97,Vector3.ONE*r*2.1,"tail",ZERO,false,node)
    for i in 12:
        var p=Basis(UP,i*TAU/12.).x*r+UP*.27
        tube(p-UP*.93,p+UP*2.91,.306,"counter",node,false)
        tube(p+UP*2.08,p+UP*3.12,.381,"tail",node,false)
    var pole=Vector3(.0,.0,r*.77)
    tube(pole,pole+UP*11.4,.516,"pitch",node)
    box(pole+UP*11.15,Vector3(4.6,4.6,.47),"inkred",Vector3(.0,.0,.785),true,node)
    for a in [-1.,1.]:
        strut(pole+UP*9.81-EAST*a*1.34+SOUTH*.313,pole+UP*12.49+EAST*a*1.34+SOUTH*.313,.56,"tail",node,false)


func derrick(node,p,s):
    for j in [-1.,1.]:
        var base=p+SOUTH*j*3.84
        for sign0 in [-1.,1.]:
            var v=base+EAST*sign0*4.71
            strut(v,v+UP*19.74-EAST*sign0*2.2,1.15,"saffron",node)
            box(v,Vector3(4.,4.,4.),"pitch",ZERO,true,node)
        for k in 3:
            var h=k*6.3
            var x=3.83-k*.46
            strut(base+UP*h+EAST*x,base+UP*(h+6.3)-EAST*x,.41,"saffron",node)
            strut(base+UP*h-EAST*x,base+UP*(h+6.3)+EAST*x,.41,"saffron",node)
    var u=p+UP*20.
    box(u,Vector3(9.,2.,11.),"saffron",ZERO,true,node)
    box(u+UP*3.,Vector3(6.,5.,6.),"orange",ZERO,true,node)
    box(u+UP*3.,Vector3(6.13,2.37,6.13),"glass",ZERO,true,node)
    var end=u-EAST*s*23.+UP*11.2
    for t in [-1.,1.]:
        strut(u+SOUTH*t,end+SOUTH*t,1.031,"saffron",node)
        line(u+UP*19.,end+SOUTH*t,.154,"pitch",node)
        line(u+UP*19.,u+EAST*s*9.1,.17,"pitch",node)
        line(end+SOUTH*t,end+SOUTH*t-UP*12.,.134,"pitch",node)
    tube(u,u+UP*19.,1.341,"saffron",node)
    strut(u+EAST*s*12.,u-EAST*s*4.,3.61,"saffron",node)
    box(u+EAST*s*10.41,Vector3(6.34,4.1,5.12),"counter",ZERO,true,node)
    box(end-UP*12.,Vector3(2.96,2.71,3.4),"orange",ZERO,true,node)
    tube(u+UP*19.,u+UP*20.,1.44,"tail",node,false)


func turbine(node,p,sc):
    var root=at(node,p)
    root.scale=Vector3.ONE*sc
    root.rotation.y=rand(-.61,.61)
    tube(ZERO,UP*7.,6.81,"inkred",root)
    tube(UP*6.,UP*61.,3.37,"hullwhite",root,true,"taper")
    tube(UP*14.,UP*15.14,3.197,"orange",root,true)
    var axis=UP*60.
    tube(axis+NORTH*4.01,axis+SOUTH*2.86,4.21,"hullwhite",root)
    var hub=at(root,axis+SOUTH*3.16)
    for i in 3:
        var b=Basis(SOUTH,i*TAU/3.)
        var top=b.y*27.+b.x*1.641
        strut(b.y*.84,b.y*14.32,1.87,"hullwhite",hub)
        strut(b.y*13.47,top,1.283,"hullwhite",hub)
        strut(top,top+b.y*2.17,1.29,"orange",hub)
    part("s",ZERO,Vector3.ONE*4.84,"hullwhite",ZERO,true,hub)
    part("s",UP*2.34,Vector3.ONE*.54,"rubyglass",ZERO,false,root)
    moving_parts.append([hub,rand(.637,.841),2])


func signal_tower(node,p,size0,main0):
    var n=at(node,p)
    n.scale=Vector3.ONE*size0
    tube(-UP*3.,UP*4.7,20.41,"tile",n,true,"taper")
    for i in 7:
        var pos=UP*(4.1+5.6*i)
        var d=11.87-i*.63
        tube(pos,pos+UP*5.86,d,"hullwhite" if i%2==0 else "inkred",n)
        tube(pos,pos+UP*.27,d+.24,"titanium",n)
        if i%2==0:
            for j in 8:
                var b=Basis(UP,j*TAU/8.)
                box(pos+b.z*(d*.5)+UP*2.34,Vector3(.91,2.31,.24),"glass",b,true,n)
    var top=UP*42.84
    tube(top,top+UP*1.24,13.71,"inkred",n)
    tube(top+UP,top+UP*8.,7.76,"glass",n)
    tube(top+UP*8.,top+UP*11.66,11.36,"inkred",n,true,"taper")
    tube(top+UP*11.,top+UP*17.,.29,"brass",n)
    for j in 24:
        var a=Basis(UP,j*TAU/24.)
        var b=Basis(UP,(j+1)*TAU/24.)
        tube(top+a.z*6.51,top+a.z*6.51+UP*3.,.151,"brass",n)
        line(top+a.z*6.51+UP*3.,top+b.z*6.51+UP*3.,.18,"brass",n)
        if j%3==0:tube(top+a.z*4.127+UP,top+a.z*4.127+UP*8.,.337,"brass",n)
    var window=at(n,top+UP*4.61)
    tube(UP*-2.67,UP*2.67,7.881,"lamp",window,false)
    if main0:
        for k in [-1.,1.]:
            var base=Vector3(.0,.0,k*4.1)
            part("s",base,Vector3(2.41,2.41,1.36),"whitehot",ZERO,false,window)
        var beam=SpotLight3D.new()
        window.add_child(beam)
        beam.position=NORTH*5.2
        beam.rotation.x=-.31
        beam.spot_range=128.
        beam.spot_angle=19.7
        beam.light_energy=11.64
        beam.light_color=Color("ffdb89")
        beam.light_volumetric_fog_energy=2.41
        moving_parts.append([window,.812,1])
        glass_lights.append(window)
    return n


func landing(node,id,p,dim,color0,block=true):
    box(p,dim,color0,ZERO,true,node)
    if block:collision(p,dim,ZERO,berth[id])


func commercial(node,id):
    var m=["zinc","pine","deckmat"][id]
    var center=DOCK+EAST*2.
    landing(node,id,center-UP*.648,Vector3(61.,1.296,58.),m)
    landing(node,id,Vector3(16.48,DECK-.34,10.),Vector3(16.27,.68,6.4),"zinc")
    for i in 18:
        var t=Vector3(8.87+i*.911,DECK+.013,10.)
        box(t,Vector3(.854,.026,6.27),"deckmat",ZERO,true,node)
    for j in [-1.,1.]:
        var g=Vector3(8.62,DECK+.0,10.+j*3.17)
        var end=g+EAST*16.
        line(g+UP*.11,end+UP*.11,.163,"pilot_lamp",node)
        line(g+UP*1.1,end+UP*1.1,.12,"saffron",node)
        for k in 8:tube(g+EAST*k*2.,g+EAST*k*2.+UP*1.1,.113,"silver",node)
        collision(g+UP*.52+EAST*8.,Vector3(16.,1.04,.15),ZERO,berth[id])
        var edge=center+SOUTH*28.96*j
        box(edge,Vector3(61.,.19,.48),"orange",ZERO,false,node)
        box(edge-UP*1.48,Vector3(61.,1.29,.56),"pitch",ZERO,true,node)
        for i in 13:
            var p=edge+EAST*(i-6)*4.91
            tube(p-UP*6.,p+UP*.39,1.15,"pitch",node)
            tube(p+UP*.37,p+UP*.688,1.19,"brass",node)
            if i%3==0:
                tube(p,p+UP*7.41,.23,"titanium",node)
                tube(p+UP*5.36,p+UP*7.76,.44,"jade" if id else "pilot_lamp",node,false)
                point(p+UP*5.3,"ffd071" if id!=2 else "79e6ff",2.69,10.71,node)
        along_band(node,center+SOUTH*j*24.,49.3,"safety")
        along_band(node,center+SOUTH*j*3.37,58.7,"saffron")
        for x in [25.21,84.71]:
            var mark=Vector3(x,DECK,10.)
            for n in range(11):
                var q=mark+SOUTH*j*(4.1+n*2.3)
                line(q,q+UP*1.39,.118,"saffron",node)
            for y in [.34,.91,1.39]:
                var start=mark+SOUTH*j*4.1+UP*y
                tube(start,start+SOUTH*j*23.,.116,"hand",node)
        for x in [33.,65.]:
            var q=Vector3(x,DECK,10.+j*18.3)
            if id==0:
                prop("crate",q,1.95,.123,-1,true,node)
            else:prop("case",q,2.37,.06,-1,true,node)
            landing(node,id,q+UP*.42+SOUTH*2.76,Vector3(2.21,.84,1.94),"tile",false)
            box(q+UP*.86+SOUTH*2.76,Vector3(2.13,.112,1.92),"saffron",ZERO,true,node)
        for x in [32.4,50.7,68.81]:
            var p=Vector3(x,DECK,10.+j*(8.28 if x!=50.7 else 17.))
            prop("bench",p,1.58,.0,-1,true,node)
        var loc=Vector3(27.46,DECK,10.+j*5.7)
        landing(node,id,loc+UP*4.1,Vector3(1.41,8.2,1.46),"tile" if id!=1 else "inkred")
        for y in [.07,2.91,7.74]:
            box(loc+UP*y,Vector3(1.57,.317,1.78),"saffron",ZERO,true,node)
    var arch=Vector3(27.44,DECK+8.78,10.)
    box(arch,Vector3(1.6,2.36,16.83),"tile",ZERO,true,node)
    box(arch+UP*1.29,Vector3(1.76,.241,17.47),"orange" if id!=1 else "brass",ZERO,true,node)
    board(PORTS[id],arch+WEST*.91,1.41,-Q,"fff2c9",true,node)
    board("0%d      /      0 3"%(id+1),arch+EAST*.88,.88,Q,"f8eed6",true,node,kit.BOLD)
    line(arch-UP*1.22+SOUTH*7.84,arch-UP*1.22+NORTH*7.84,.114,"pilot_lamp",node)
    for k in 11:
        var a=Vector3(11.61+5.28*k,DECK+.034,10.)
        for s in [-1.,1.]:
            strut(a+SOUTH*s*1.09,a+EAST*.87,.146,"pilot_lamp" if k<3 else "safety",node,false)
    for i in 29:
        var angle=TAU*i/29.
        var c=Basis(UP,angle)
        var p=center+c.z*48.-UP*6.91
        if p.x<27.:continue
        var h=rand(5.61,19.)
        part("butte"+str(i%5),p,Vector3(11.71,h,13.71),"rocky"+str(sector),c,false,node)
    signal_tower(node,Vector3(99.,-.7,10.),[.844,.723,1.61][id],true)
    var star=Vector3(84.33 if id==2 else 88.7,11.84 if id==2 else 9.81,10.)
    box(star,Vector3(1.41,5.31,34.7),"inkred" if id==1 else "tile",ZERO,true,node)
    line(star-UP*2.78+SOUTH*16.9,star-UP*2.78+NORTH*16.9,.327,"pilot_lamp",node)
    var names=["红 沙   ·   船 舶 修 造","山 海 无 恙","海 峡 气 象 台"]
    var sign0=board(names[id],star+WEST*.836+UP*.49,2.18,-Q,"fff1d8",true,node)
    letter(sign0,["stencil","village","meteor"][id],2.24,23.61,["ffeec2","ffdfac","bbecff"][id],1.124)
    var smallnames=["H O N G S H A     /     M A R I N E    W O R K S","T I N G F E N G     /     T I D A L    B E L L","C H A N G M I N G     /     W E A T H E R    S T A T I O N"]
    letter(board(smallnames[id],star+WEST*.837-UP*1.681,.36,-Q,"fff1d8",true,node),"screen",.471,21.14,"9bdeff" if id==2 else "ffbd77")
    for k in [-1.,1.]:
        var post=star+SOUTH*k*15.82
        tube(post-UP*10.74,post,.914,"inkred" if id==1 else "tile",node)
        tube(post-UP*3.53,post-UP*3.24,1.198,"brass",node)
        for j in 4:
            var v=post+WEST*.805+UP*(.74*j-1.1)
            box(v,Vector3(.189,.259,1.42),"crossing" if id==2 else "pilot_lamp",ZERO,false,node)
    if id==1:imprint(star+SOUTH*10.39-UP*.396+WEST*.788,-Q,1.381,node)


func along_band(n,p,span0,tint):
    line(p-EAST*span0*.5+UP*.032,p+EAST*span0*.5+UP*.032,.091,tint,n)


func console_set(n,id):
    box(UP*.68,Vector3(2.49,1.427,1.74),"tile",ZERO,true,n)
    box(UP*1.4,Vector3(2.71,.29,1.93),"saffron",ZERO,true,n)
    box(UP*2.079,Vector3(2.31,1.12,.24),"pitch",ZERO,true,n)
    box(UP*2.079+SOUTH*.117,Vector3(2.13,.99,.081),"crossing",ZERO,true,n)
    board("信号灯   0%d"%(id+1),UP*2.096+SOUTH*.203,.321,.0,"061b24",false,n)
    for side in [-1.,1.]:
        var p=EAST*side*1.21
        tube(p,p+UP*4.34,.237,"hullwhite",n)
        tube(p+UP*3.31,p+UP*4.46,.274,"cyan",n,false)
        for i in 4:
            box(UP*1.61+EAST*(i-1.51)*.31+SOUTH*(.51+.214*side),Vector3(.226,.11,.137),"cyan" if i==1 else "butter",ZERO,false,n)
    part("filament",UP*.036,Vector3.ONE*5.81,"pilot_lamp",ZERO,false,n)
    point(UP*2.61+SOUTH*1.33,"27fff4",4.71,7.81,n)


func container_set(n,id,base,angle,color0,mark):
    var k=at(n,base,Vector3(.0,angle,.0))
    box(UP*1.81,Vector3(7.41,3.62,3.41),color0,ZERO,true,k)
    collision(base+UP*1.81,Vector3(7.41,3.62,3.41),k.rotation,berth[id])
    for i in 25:
        var a=EAST*(i-12)*.29+UP*1.81
        box(a,Vector3(.127,3.68,3.54),color0,ZERO,true,k)
    for s in [-1.,1.]:
        for h in [.09,3.57]:
            box(UP*h+SOUTH*s*1.74,Vector3(7.61,.17,.244),"tile",ZERO,true,k)
        for j in [-1.,1.]:
            box(EAST*s*3.63+UP*1.87+SOUTH*1.71*j,Vector3(.204,3.79,.244),"saffron",ZERO,true,k)
        board(mark,UP*1.81+SOUTH*1.81*s,.731,.0 if s>.0 else PI,"fff5db",false,k,kit.BOLD)


func yard(n):
    for s in [-1.,1.]:
        var q=DOCK+SOUTH*s*34.
        derrick(n,q+EAST*7.,s)
        for i in 4:
            var spot=DOCK+EAST*(i-1.5)*10.27+SOUTH*s*24.
            container_set(n,0,spot,.0,["orange","rigging","cutterorange","tile"][i],"HS // %02d"%[11+i])
            if i==1 or i==3:container_set(n,0,spot+UP*3.71,.0,"pine","AIR")
        for j in 12:
            var pos=q+EAST*(j-5.21)*5.17+UP*14.81
            tube(pos-UP*19.73,pos,.336,"titanium",n)
            line(pos,pos+EAST*5.17,.081,"wire",n)
            line(pos-UP*.47,pos+EAST*5.17-UP*.47,.091,"pilot_lamp",n)
        container_set(n,0,DOCK+EAST*3.41*s+SOUTH*14.71*s,Q*.81,"rigging" if s>0. else "inkred","HS  17")


func temple(n):
    for s in [-1.,1.]:
        var q=DOCK+SOUTH*s*25.7
        var roof=q+UP*8.24
        for i in 11:
            var p=q+EAST*(i-5)*5.
            tube(p,p+UP*8.31,.93,"inkred",n)
            tube(p,p+UP*1.23,1.37,"zinc",n)
            tube(p+UP*6.37,p+UP*7.31,1.61,"brass",n)
            collision(p+UP*3.74,Vector3(.81,7.41,.74),ZERO,berth[1])
            var lantern=p+UP*6.67+NORTH*s*1.64
            for j in range(2):
                var tail=lantern+EAST*(j-.5)*2.49
                part("s",tail,Vector3(1.11,1.413,1.11),"sea_red",ZERO,true,n)
                tube(tail-UP*.861,tail-UP*1.671,.056,"pilot_lamp",n)
                tube(tail+UP*.53,tail+UP*1.761,.148,"brass",n)
            if i%2:
                point(lantern-NORTH*-s,"ff6731",3.64,9.647,n)
                prop("tree",p+SOUTH*s*5.81-UP*2.78,3.71,rand(-PI,PI),-1,true,n,.613)
        for i in [-1.,1.]:
            var angle=.37*i
            box(roof+SOUTH*i*2.41,Vector3(58.,.67,5.41),"tile",Vector3(angle,.0,.0),true,n)
            box(roof+SOUTH*i*4.87-UP*.93,Vector3(59.,.24,.386),"brass",ZERO,true,n)
        turbine(n,q+EAST*36.+SOUTH*s*14.,.741)
    var c=DOCK+EAST*1.74+UP*12.37
    for j in [-1.,1.]:
        for s in [-1.,1.]:
            var p=c+SOUTH*s*10.+EAST*j*4.37
            tube(p-UP*12.37,p,.783,"inkred",n)
            tube(p-UP*12.37,p-UP*11.14,1.384,"brass",n)
            collision(p-UP*6.3,Vector3(.74,12.6,.74),ZERO,berth[1])
        box(c+EAST*j*4.37,Vector3(.81,1.294,24.7),"inkred",ZERO,true,n)
    box(c+UP*1.1,Vector3(13.,.81,26.4),"tile",ZERO,true,n)
    tube(c-UP*1.3,c,.63,"brass",n)
    tube(c-UP*5.41,c-UP*1.36,4.33,"brass",n,true,"taper")
    tube(c-UP*5.53,c-UP*4.87,4.81,"brass",n)
    tube(c-UP*5.61,c-UP*5.57,3.87,"pitch",n)


func headlight(n):
    for s in [-1.,1.]:
        for j in 5:
            var p=DOCK+SOUTH*s*26.41+EAST*(j-2)*11.7
            box(p+UP*3.64,Vector3(10.76,7.28,4.94),"tile",ZERO,true,n)
            collision(p+UP*3.64,Vector3(10.76,7.28,4.94),ZERO,berth[2])
            for k in 3:
                var window=p+UP*(1.43+k*1.92)
                box(window,Vector3(10.93,1.37,4.971),"glass",ZERO,true,n)
                box(window+UP*.79,Vector3(10.933,.126,5.21),"crossing",ZERO,false,n)
            tube(p+UP*6.74,p+UP*14.47,.413,"silver",n)
            tube(p+UP*11.1,p+UP*15.2,.267,"cyan",n,false)
            if j%2==0:
                var disk0=at(n,p+UP*14.71)
                var dish=at(disk0,UP*.44,Vector3(-.87,.0,.0))
                part("disc",ZERO,Vector3(9.1,.814,9.1),"hullwhite",ZERO,true,dish)
                part("filament",UP*.13,Vector3.ONE*9.31,"cyan",ZERO,false,dish)
                for k in 6:
                    var b=Basis(UP,TAU*k/6.)
                    line(b.x*4.21,UP*4.31,.17,"silver",dish)
                tube(UP*3.67,UP*4.71,.73,"sea_red",dish)
                moving_parts.append([disk0,.341,1])
        for j in 6:
            var b=Basis(UP,j*TAU/6.)
            var a=DOCK+b.x*18.44+UP*.026
            var c=DOCK+Basis(UP,(j+1)*TAU/6.).x*18.44+UP*.026
            line(a,c,.082 if s<0 else .124,"crossing",n)
        point(DOCK+UP*6.12+SOUTH*s*11.36,"70f7ff",6.31,18.31,n)


func finalize():
    for n in 3:
        var code=PORTS[n]
        marker(START_POS,DOCK+UP*2.71,AREAS[n])
        span(START_POS,"helm","驶往"+code,"跟着金色浮标",{"radio":[["r01","r02","r03","r04","r05"],["r09","r10","r11"],["r15","r16","r17"]][n],"leg":n})
        marker(START_POS,DOCK+UP*2.71,code)
        span(Vector3(38.,DECK,10.),"walk","登上"+code,"从跳板进入码头，接通信号塔",{"radio":[["r07","r08"],["r13","r14"],["r19","r20"]][n],"leg":n,"radius":3.74})
        var groups=[
            [[[1,56.,2.,7.],[0,49.,14.],[9,55.,16.,5.1],[1,51.,-4.,6.2],[2,64.,10.]],
             [[1,59.,17.,6.4],[3,68.,10.,6.1],[4,61.,2.,5.4],[0,72.,7.],[0,72.,13.],[5,68.,16.]]],
            [[[11,49.,4.,6.45],[11,53.,14.,6.41],[2,63.,16.],[3,64.,3.,5.21],[4,69.,8.,4.81],[9,53.,1.,6.]],
             [[15,58.,16.,7.],[15,53.,3.,6.36],[0,62.,16.],[11,59.,5.,3.6],[10,73.,6.,8.16],[2,69.,12.]],
             [[13,57.,16.,7.],[14,66.,10.,5.11],[10,56.,2.,7.61]]],
            [[[11,53.,14.,6.],[2,56.,3.],[3,69.,9.,7.],[1,61.,-4.,5.51],[9,62.,2.,6.43],[0,65.,17.],[5,71.,10.]],
             [[12,68.,10.,8.7]]]
        ][n]
        span(DOCK,"fight",["接近船台","夺回山门","解除风暴预警"][n],"离开跳板，清理失控的巡航机体",{"leg":n,"waves":groups,
            "guards":[[[1,57.,-1.,6.8],[1,52.,21.,6.3],[9,69.,13.,3.91]],[[11,60.,4.,5.6],[4,57.,18.,7.],[13,71.,17.,7.]]],"phase_1":[],"phase_2":[]})
        span(PANEL,"use","点亮信号灯","接通电源后，白鹭号将自动起航" if n!=2 else "把航道的位置发给渡轮",{"leg":n,"action":"接通电源","radius":3.16})
    for s in [-1.,1.]:
        hook(Vector3(53.,14.81,10.+s*10.),Vector3(57.,DECK,10.+s*10.))
    for item in anchors:item.node.visible=false
    for side in [-1.,1.]:
        var spray0=[]
        var parent=at(self,Vector3(6.51*side,.0,-23.7))
        for i in 77:
            var chip=MeshInstance3D.new()
            parent.add_child(chip)
            chip.mesh=kit.shapes.s
            chip.material_override=kit.palette["bone" if i%3 else "hullwhite"]
            chip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            spray0.append([chip,Vector3(rand(1.46,6.31)*side,rand(3.76,10.35),rand(12.,32.)),rand(.0,1.),rand(.079,.271)])
        spray_pools.append([parent,spray0])
    var mat=foundry().material("ff820c","33ffff","fff0ba",.721,.44)
    vehicle=foundry().mount("egret",self,mat)
    vehicle.scale=Vector3.ONE*1.23
    vehicle.visible=false
    station(0)
    if not session:move_chart(0,.0,682.,.0,32.,.0)
    for s in [[Vector3(-36.,26.,48.),UP*6.],[Vector3(.0,27.,75.),NORTH*91.],[Vector3(9.74,5.41,10.),DOCK+UP*9.],[Vector3(46.,6.61,18.),PANEL+UP*7.61],[Vector3(49.,35.,63.),DOCK]]:
        frame(s[0],s[1],62.)


func station(n):
    route_index=n
    for i in 3:
        routes[i].visible=n==i
        berth[i].collision_layer=0
        glass_lights[i].visible=false
    race_gates=pylons[n]
    hazards=reefs[n]
    for m in race_gates:m.visible=true
    for item in anchors:item.node.visible=false
    var c=WATCH[n]
    day(c)
    climate=["gold","gold","rain"][n]
    if n==2:
        atmosphere("stormcity",Vector3(.7,.36,-1.),"90c8ff",1.671,"4773a7",.00341,.0024,1.06,{"longitude":.14,"stretch":1.43,"height":.617,"gain":.786,"sun_gain":.0,"wash":Vector3(.61,.871,1.16),"air":.149})
        env.ambient_light_color=Color("7aa1c9")
        env.volumetric_fog_albedo=Color("7392ca")
        env.ambient_light_energy=.764
        for lamp in deck_lights:lamp[0].light_energy=lamp[1]
    backdrop_time=sky_mat.get_shader_parameter("longitude")
    vehicle.visible=false
    surface.set_shader_parameter("amp",[.96,1.21,1.66][n])
    surface.set_shader_parameter("chop",[1.03,1.136,1.316][n])
    flash_burst=.0


func move_chart(n,x,d,angle0,speed,steer):
    var b=Basis(UP,angle0)
    routes[n].transform=Transform3D(b,b*Vector3(-x,.0,d))
    if absf(angle0-heading0)>.0006:sky_mat.set_shader_parameter("longitude",backdrop_time-angle0)
    forward_speed=speed
    wheel_position=steer
    heading0=angle0
    surface.set_shader_parameter("helm",steer*.59)
    surface.set_shader_parameter("power",clampf(speed/36.,.0,1.14))


func moor(id):
    move_chart(id,.0,LENGTHS[id],.0,.0,.0)
    berth[id].collision_layer=1
    for m in race_gates:m.visible=false
    for item in anchors:item.node.visible=true
    for j in spray_pools:j[0].visible=false


func set_free():
    vehicle.visible=true
    climate="gold"
    glass_lights[2].visible=true
    day(0)
    vehicle.rotation.y=-1.36


func sample(x,z):
    return Vector3(x,DECK,z)


func is_safe(p):
    return p.y>3.41 and p.y<8.3 and ((p.x>=26. and p.x<84. and absf(p.z-10.)<28.) or (p.x>9. and p.x<=26. and absf(p.z-10.)<2.91))


func lost(p):
    return p.y<1.23 or p.x>96. or p.x<7.22 or absf(p.z-10.)>42.


func on_tick(dt):
    super(dt)
    if route_index<0:return
    var t=elapsed
    if helm_wheel:helm_wheel.rotation.z=-wheel_position*1.63+.039*sin(t*3.67)
    if frame_count%12==0 and instruments.size()==5:
        instruments[3].text="航速   %.1f kn"%(forward_speed*1.944)
        instruments[4].text=["东风   02 级","侧风   04 级","阵风   06 级"][route_index]
        instruments[1].text="航向   %03d°"%posmod(roundi(rad_to_deg(heading0)),360)
    for m in moving_parts:
        if m[0].is_visible_in_tree():m[0].rotation[m[2]]+=dt*m[1]
    river_phase=fposmod(river_phase+forward_speed*dt,8519.)
    surface.set_shader_parameter("flow",river_phase)
    var power=clampf(forward_speed*.031,.0,1.21)
    for k in spray_pools:
        k[0].visible=power>.1
        if not k[0].visible:continue
        for o in k[1]:
            var a=fposmod(t*.78+o[2],1.)
            var v=o[1]
            o[0].position=v*a*power-UP*(9.*a*a)
            o[0].scale=Vector3(.93,1.169,1.84)*(o[3]*(1.08-a)*power)
    if route_index==2 and not vehicle.visible:
        var phase0=fmod(elapsed,13.84)
        var flash0=(1.-smoothstep(.0,.26,absf(phase0-9.36)))+(1.-smoothstep(.0,.114,absf(phase0-9.74)))*.77
        if session:flash0*=session.app.config.flash
        sun.light_energy=1.671+flash0*2.84
        env.ambient_light_energy=.764+flash0*.531
        flash_burst=flash0
