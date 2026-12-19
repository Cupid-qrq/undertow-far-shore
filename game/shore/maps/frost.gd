extends "res://shore/world/winter.gd"

const HEIGHT=13.76
const BUNKER=Vector3(.0,13.76,-237.4)
const PEAK=Vector3(-4.,13.76,-157.)
const DIALS=[Vector3(-32.,.674,-46.),Vector3(32.,.27,-94.),Vector3(-15.,13.76,-193.)]
const TARGETS=[Vector3(-23.4,.833,-40.17),Vector3(23.4,.41,-87.7),Vector3(-6.14,13.76,-187.1)]
var contacts=[]
var skydome=[]
var pilot_lights=[]
var side_pulses=[]
var twilight=0.
var gateway
var altar
var row_seats=[]
var archive_boss
var lift_gate


func plan():
    return ["mountains","camp_base","array_one","array_two","fault","hill","cathedral","pine_road"]


func mountains():
    rng.seed=188177
    winter_light()
    plot(Vector2(-78.,-129.),Vector2(80.,54.),Vector2i(183,224))
    plot(Vector2(-95.,-314.),Vector2(74.,-151.),Vector2i(171,191))
    # A cold ribbon of water between the split shelves.
    add_water(Vector3(.0,-11.76,-140.),Vector2(414.,215.),158,.737,.97,.882,
        {"clarity":.31,"deep":Color("031435"),"shallow":Color("0e455c"),"spume":Color("75b1ef")})
    ocean(Vector3(.0,-13.1,-121.),Vector2(1174.,1867.),141,.64)
    for i in 52:
        var a=TAU*i/52.
        var dir=Vector3(sin(a),.0,cos(a))
        var p=Vector3(.0,-27.,-111.)+dir*rand(173.,286.)*Vector3(.97,1.,1.58)
        var h=rand(93.,192.)
        if absf(sin(a))<.67:h*=.56
        peak(p,h,rand(28.,61.),i)
    for side in [-1.,1.]:
        for i in range(13):
            var q=Vector3(side*rand(80.,146.),-18.,49.-i*27.)
            var height=rand(39.,111.)
            if i in [4,5,6]:height*=.67
            part("butte"+str(i%5),q,Vector3(rand(22.,47.),height,rand(42.,64.)),"rocky"+str(sector),Vector3(0.,rand(0.,PI),0.),false)
        for j in range(29):
            var z=rand(-270.,34.)
            if z< -122. and z> -157.:continue
            var px=side*rand(51.,64.)
            var p=sample(px,z)-UP*rand(2.,3.41)
            var v=rand(5.,16.)
            part("butte"+str(j%5),p,Vector3(v,v*.86,v*1.37),"rocky"+str(sector),Vector3(0.,rand(.0,TAU),.0),true)
    for j in range(16):
        var sh=sample(rand(-44.,43.),rand(-119.,.0))
        var loc=sh+UP*rand(.46,1.29)
        var ctx=at(self,loc,Vector3(0.,rand(-.91,.91),0.))
        gust_cloud(ctx,Vector2(rand(23.,53.),rand(2.61,5.13)),.203)
    frame(sample(.0,17.4)+UP*1.64,Vector3(-7.31,8.31,-67.))
    frame(sample(.5,-1.)+UP*1.64,Vector3(-21.1,12.6,-61.))
    frame(sample(-14.2,-24.)+UP*1.63,Vector3(-31.,13.41,-46.),67.)
    frame(sample(-22.31,-37.)+UP*1.65,Vector3(17.,6.86,-86.),61.)
    frame(sample(-1.71,-63.)+UP*1.64,Vector3(32.,11.91,-94.),68.)
    frame(sample(17.96,-81.61)+UP*1.63,Vector3(33.,12.34,-94.61),64.)
    frame(sample(3.1,-108.11)+UP*1.64,Vector3(1.1,16.7,-164.1))
    frame(sample(.0,-121.4)+UP*1.64,Vector3(-8.,17.4,-198.))
    frame(Vector3(-19.1,15.4,-159.),Vector3(-.71,24.1,-194.))
    frame(PEAK+UP*1.62,Vector3(-4.4,21.27,-213.))
    frame(sample(5.01,-186.41)+UP*1.64,Vector3(.0,23.61,-222.4))
    frame(Vector3(.0,15.41,-213.6),Vector3(.0,19.2,-236.41))
    frame(Vector3(.0,15.4,-229.),Vector3(.0,19.1,-248.))
    frame(Vector3(12.1,15.44,-242.31),Vector3(.0,20.11,-237.31))
    frame(Vector3(94.,113.,28.),Vector3(0.,3.,-99.),62.)


func height_at(x,z):
    var s=-z
    var rough=sin(.622*x+.4*sin(z*.661))*sin(z*1.16)*.137+cos(x*.334+z*.217)*.123+cos(x*.586-z*.79)*.041
    var ridge=sin(z*.11)*3.7+sin(z*.387)*1.6
    var ascent=4.16*(1.-smoothstep(6.,37.,s))+.224
    var depression=1.-smoothstep(26.,47.,absf(x))
    var lake=smoothstep(31.,48.,s)*(1.-smoothstep(92.,107.,s))*depression
    var ice=.334+sin(x*.53+z*.2)*.017
    var end_hill=smoothstep(93.,124.,s)*8.97
    var dist=absf(x)
    var height=lerpf(ascent+rough*1.51,ice,lake)+end_hill
    height+=smoothstep(26.,46.,dist)*(1.17+1.7*sin(s*.112+2.1))
    height+=smoothstep(42.,70.,dist+ridge)*(9.41+5.*cos(s*.11))
    height+=smoothstep(11.,41.,z)*(11.71+3.94*sin(x*.141))
    if s<130.:
        height=lerpf(height,4.31,smoothstep(22.,12.,dist)*smoothstep(14.,5.,s)*smoothstep(26.,18.,z))
        height+=smoothstep(117.,132.,s)*1.28
        for j in [0,1]:
            var range_j=Vector2(x-DIALS[j].x,z-DIALS[j].z).length()
            var f=smoothstep(21.,10.,range_j)
            height=lerpf(height,DIALS[j].y+rough*.43,f)
        if s>123.:
            var e=127.4+sin(x*.324)*.78
            height-=smoothstep(e,e+1.4,s)*26.
        return height
    var edge=152.96+sin(x*.49)*.61
    var snow=HEIGHT+rough*1.7+sin(z*.28)*.43+cos(x*.21)*.36
    snow+=smoothstep(18.,58.,dist+ridge)*(12.+sin(x*.31-z*.13)*4.61)
    snow-=smoothstep(edge+.66,edge-1.33,s)*32.
    snow=lerpf(snow,HEIGHT+rough*.16,smoothstep(22.,12.,Vector2(x-DIALS[2].x,z-DIALS[2].z).length()))
    snow=lerpf(snow,HEIGHT-.191,smoothstep(34.,23.,Vector2(x,z-BUNKER.z).length()))
    snow+=smoothstep(257.,286.,s)*19.16
    return snow


func blend_at(p):
    var edge=smoothstep(26.,49.,absf(p.x))
    var s=-p.z
    var lake=smoothstep(28.,48.,s)*(1.-smoothstep(86.,101.,s))*(1.-edge)
    var chill=lake*(.92+.183*sin(p.x*.26+p.z*.188)+.143*sin(p.x*1.4))
    var stone=edge+.257*sin(p.x*.37+p.z*.19)
    var path=minf(absf(p.x+2.33*sin(s*.122)),absf(p.x-6.4*cos(s*.16)))
    return Color(clampf(chill,.0,1.),clampf(stone,.0,1.),1.-smoothstep(.87,3.2,path),1.)


func gust_cloud(parent,size,opacity):
    var n=MeshInstance3D.new()
    parent.add_child(n)
    n.mesh=QuadMesh.new()
    n.mesh.size=size
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://shore/shaders/spindrift.gdshader")
    mat.set_shader_parameter("haze",kit.noise)
    mat.set_shader_parameter("intensity",opacity)
    mat.set_shader_parameter("pace",rand(.171,.374))
    n.material_override=mat
    n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return n


func camp_base():
    var p=Vector3(.0,4.32,17.71)
    lab_pod(p+SOUTH*7.51,.0,28.71,8.94,"升降站   /   凝海",false)
    for side in [-1.,1.]:
        var q=p+EAST*12.61*side
        lab_pod(q+NORTH*5.31,-side*Q,18.67,6.42,"气象室" if side>0 else "晒衣房",true)
        box(q+UP*6.31,Vector3(.62,14.21,.76),"thermal")
        box(q+UP*5.31+NORTH*6.2,Vector3(.782,11.41,.84),"steel")
        box(q+UP*5.36+NORTH*6.2,Vector3(.96,1.91,.91),"snow")
        for i in [1.,3.,6.]:
            cable(q+UP*9.66+NORTH*i,q+UP*6.43+NORTH*21.,1.36,.051,"wire")
        var a=sample(8.76*side,-1.)
        prop("tool",a,.978,.24)
        obstacle("gen",a+NORTH*2.51,1.37,.41)
        obstacle("crate",a+NORTH*4.11,1.826,.0)
        var z=sample(22.*side,-11.)
        lab_pod(z,.14*side,10.84,9.13,"天线值班室" if side<0. else "货运组",true)
        if side>0.:
            trinket(sample(19.,-3.21),12)
            prop("case",sample(20.,-3.31),1.48,.37,"02_")
    cat(Vector3(-5.9,4.33,10.),.29)
    cat(sample(9.21,-21.58),-2.66,"2d7588",.93)
    for n in range(5):
        var root=Vector3(-3.64,4.32,16.11+n*.76)
        prop("case",root,1.52,.13*n,"01_")
    heater(p+EAST*4.69+NORTH*6.67,.0,10.61,"供 暖")
    heater(sample(-3.71,-16.),.33,7.61)
    hotzones.append([p,12.8])
    var sign0=Vector3(.0,10.4,3.41)
    for s in [-1.,1.]:
        var q=sign0+EAST*6.1*s
        box(q-UP*2.61,Vector3(.563,9.41,.552),"steel")
        box(q-UP*1.91,Vector3(.71,1.41,.714),"thermal")
        tube(q+UP*1.29,q+UP*2.63,.138,"sealed")
        part("s",q+UP*2.63,Vector3.ONE*.23,"tail",ZERO,false)
        collision(q-UP*3.12,Vector3(.62,7.43,.68))
    box(sign0,Vector3(12.67,2.16,.53),"thermal")
    box(sign0+SOUTH*.17,Vector3(10.74,1.84,.416),"sealed")
    var letters0=board("凝 海 天 文 台",sign0+SOUTH*.415+UP*.191,.811,.0,"effcff",true)
    letter(letters0,"meteor",.811,8.7,"d9faff",1.18)
    var lat=board("NORTH  •  46°51′     /     RADIO OBSERVATORY",sign0+SOUTH*.415-UP*.593,.203,.0,"85e3ff",true,null,kit.MONO)
    letter(lat,"registry",.224,8.91,"91f0ff",1.236,false)
    for k in [-1.,1.]:
        var cross=sign0+EAST*4.768*k+SOUTH*.458
        part("o",cross,Vector3(.621,.095,.621),"lupine",Vector3(Q,.0,.0),false)
        line(cross-UP*.414,cross+UP*.414,.027,"ice")
        line(cross-EAST*.414,cross+EAST*.414,.027,"ice")
    for s in [-1.,1.]:box(sign0+UP*.94*s,Vector3(12.33,.066,.623),"lupine",ZERO,false)
    point(sign0-UP*.92+SOUTH*1.67,"76d8ff",3.43,8.86)
    var a=sample(-6.72,-11.)
    var b=sample(-9.6,-25.)
    snow_fence(a,b,1.28)
    snow_fence(sample(3.96,-8.41),sample(6.67,-26.),1.31)
    for j in 3:
        var q=sample(-7.6+j*7.76,-27.8+j*1.47)
        prop("barrel",q,1.17,.32)
        obstacle("crate",q+EAST*.71,1.46,.07)
    fix_probe(Vector3(.0,8.,8.),Vector3(33.,16.,37.),false,.56)


func opener(id):
    var p=DIALS[id]
    var setup=array_base(p,[-.21,.34,-.69][id],id,1. if id<2 else 1.43,false)
    var t=TARGETS[id]
    var turn=[.29,-.411,.41][id]
    var label_name=["北斗","参宿","长庚"][id]
    var center=t+UP*1.19
    var core=console(t,turn,"0%d"%(id+1))
    var tag=at(self,t,Vector3(.0,turn,.0))
    var bulb=at(tag,UP*2.61+NORTH*.39)
    box(ZERO,Vector3(2.48,.731,.22),"ink",ZERO,true,bulb)
    board(label_name,SOUTH*.133,.42,.0,"ffd693",true,bulb)
    box(UP*.367,Vector3(2.53,.068,.29),"hotgold",ZERO,false,bulb)
    var done=at(tag,UP*2.61+NORTH*.39)
    box(ZERO,Vector3(2.48,.731,.22),"sealed",ZERO,true,done)
    board("已对准",SOUTH*.133,.366,.0,"84fff1",true,done)
    box(UP*.367,Vector3(2.53,.067,.32),"jade",ZERO,false,done)
    done.visible=false
    for side in [-1.,1.]:
        tube(EAST*side+NORTH*.45-UP*.44,EAST*side+NORTH*.45+UP*3.14,.099,"steel",tag)
        tube(EAST*side+NORTH*.45+UP*2.81,EAST*side+NORTH*.45+UP*3.33,.117,"lamp",tag,false)
    var ray=at(self,center)
    part("o",ZERO,Vector3.ONE*2.41,"orangehot",Vector3(Q,.0,.0),false,ray)
    ray.visible=false
    contacts.append([setup,tag,bulb,done,ray])
    hotzones.append([t,6.94])


func array_one():
    opener(0)
    var q=sample(-23.,-55.)
    lab_pod(q,.21,13.11,6.17,"北 斗  01",true)
    heater(sample(-17.24,-47.61),.31,8.43,"01")
    cat(sample(-39.74,-30.31),-.83)
    for s in [-1.,1.]:
        var a=sample(-42.+s*1.42,-44.+12.43*s)
        scree(a-UP*1.21,9.92,.22,s>0)
    prop("case",sample(-20.3,-37.4),1.64,.334,"02_")
    prop("meter",sample(-24.71,-50.31),1.29,.1)
    var edge=sample(-21.8,-62.9)
    snow_fence(edge,edge+EAST*19.,1.13)
    for j in 4:
        var v=sample(-16.1-j*2.79,-61.93)
        prop("barrel",v,1.36,.1*j)
    heater(sample(-5.83,-61.42),.16,7.98)
    heater(sample(12.71,-70.58),-.23,8.17)
    for i in range(6):
        var k=sample(-23.44+i*8.77,-33.-i*10.7)
        tube(k-UP*.41,k+UP*1.61,.097,"sealed")
        tube(k+UP*1.29,k+UP*1.74,.131,"hazard")
        part("s",k+UP*1.89,Vector3.ONE*.21,"orangehot",ZERO,false)


func array_two():
    opener(1)
    var q=sample(40.17,-71.71)
    lab_pod(q,-1.14,17.3,6.89,"参 宿  02",true)
    heater(sample(26.864,-77.41),-1.24,8.34,"02")
    cat(sample(33.41,-77.4),-.71,"e8a927")
    trinket(sample(32.34,-71.61),13)
    prop("case",sample(33.61,-71.83),1.72,.914,"01_")
    prop("tape",sample(33.,-71.74),1.29,.24)
    for j in 5:
        var q1=sample(13.87+j*6.,-105.37)
        scree(q1-UP*2.17,rand(3.,8.),.0,j%3==0)
    for i in range(6):
        var v=sample(rand(-37.,-22.),rand(-95.,-72.9))
        if i%2:scree(v-UP*1.81,rand(4.71,9.21),.394,i%3==1)
        else:prop("rock",v-UP*1.48,1.91,rand(.0,2.1))
    cat(sample(-12.,-84.7),.862,"c63a24",.873)
    heater(sample(1.58,-98.),.0,8.26,"山 口")
    fix_probe(Vector3(.0,4.71,-69.),Vector3(73.,17.,44.),false,.744)


func fault():
    for j in range(-9,10):
        for side in [-1.,1.]:
            var p=Vector3(j*6.1,-16.,-140.+side*18.)
            var h=(26.46 if side>.0 else 29.7)+rand(-1.7,1.321)
            if absf(p.x)<11.:h-=3.91
            part("butte"+str((j+10)%5),p,Vector3(rand(6.,10.),h,9.4),"crystal_ice",Vector3(.0,rand(-PI,PI),.0),true)
    for j in range(11):
        var q=Vector3((j-5)*9.1,-10.31,-141.3+rand(-4.1,4.8))
        if absf(q.x)>11.:
            scree(q,rand(6.12,15.3),.12,j%2==1)
        if j%3==1:
            var v=q+UP*7.41
            point(v,"21b8ee",5.79,18.2)
            gust_cloud(at(self,v),Vector2(22.,6.84),.59)
    for s in [-1.,1.]:
        var a=sample(s*5.,-124.2)
        var b=PEAK+EAST*s*5.37+NORTH*1.41
        snow_fence(a+SOUTH*4.,a)
        snow_fence(b,b+NORTH*5.71)
        box(a+UP*3.41,Vector3(.76,8.17,.77),"thermal")
        box(b+UP*3.41,Vector3(.69,8.28,.76),"thermal")
        for p in [a,b]:
            box(p+UP*4.13,Vector3(.83,1.67,.816),"polar")
            box(p+UP*7.63,Vector3(.913,.613,.921),"orangehot",ZERO,false)
            collision(p+UP*3.9,Vector3(.746,7.97,.742))
            point(p+UP*3.63,"ff792b",3.48,7.81)
        cable(a+UP*6.61,b+UP*6.61,3.23,.131,"wire")
        cable(a+UP*6.94,b+UP*6.94,2.66,.081,"lamp")
    var a=sample(.0,-123.61)
    ground(a+UP*.203,8.77,8.831,"grate",.731)
    box(a+UP*.225+NORTH*4.34,Vector3(8.83,.131,.196),"ember")
    ground(PEAK+UP*.061,11.,8.07,"grate",.897)
    var h=PEAK+UP*5.87+SOUTH*2.86
    hook(h,PEAK)
    line(h,h+UP*2.31,.139,"brass")
    box(h+UP*2.42,Vector3(11.71,.51,.51),"steel")
    heater(sample(-3.4,-117.9),.1,7.91,"索 道")
    heater(PEAK+EAST*4.1+NORTH*1.38,-.361,8.9)


func hill():
    opener(2)
    var l=sample(-20.,-172.83)
    lab_pod(l,.62,18.141,8.116,"长 庚  03",true)
    cat(sample(9.33,-170.41),.89,"943522",1.13)
    for i in range(4):
        var p=sample(13.4+i*2.81,-180.1-i*2.46)
        scree(p-UP*2.6,rand(5.1,11.7),rand(-PI,PI),i%2)
    var q=sample(18.66,-201.47)
    lab_pod(q,-.37,14.81,6.14,"档案室",true)
    heater(sample(6.36,-186.11),.12,7.43,"03")
    heater(sample(-3.7,-203.13),.22,9.83)
    for j in [Vector2(-10.,-169.),Vector2(-8.71,-174.),Vector2(3.4,-180.),Vector2(5.4,-196.),Vector2(11.6,-199.)]:
        var p=sample(j.x,j.y)
        prop("tool",p,.717)
        obstacle("crate",p+EAST,1.38,.22)
        prop("case",p+EAST*1.9,1.64,.31,"01_")
    trinket(sample(-16.31,-166.),14,"binocular")
    for side in [-1.,1.]:
        var a=sample(5.1*side,-208.)
        var b=Vector3(side*4.9,HEIGHT,-222.)
        snow_fence(a,b)
        tube(a-UP*1.1,a+UP*4.96,.31,"sealed")
        tube(a+UP*4.11,a+UP*5.,.336,"lamp",self,false)
        point(a+UP*3.13,"e8faff",2.11,7.14)


func cathedral():
    var p=BUNKER
    hotzones.append([p,25.63])
    var r=21.4
    var foot=p-UP*2.741
    tube(foot,p,r*2.04,"sealed",null,true,"disc")
    tube(p-UP*.33,p+UP*.013,r*2.07,"grate",null,true,"disc")
    var floor_body=StaticBody3D.new()
    add_child(floor_body)
    var col=CollisionShape3D.new()
    floor_body.add_child(col)
    var shape=CylinderShape3D.new()
    shape.radius=r*1.031
    shape.height=1.63
    col.shape=shape
    col.position=p-UP*.796
    var sky_height=10.61
    var arc=18.81
    for j in range(40):
        var t=TAU/40.
        var a=Basis(UP,t*j)
        var b=Basis(UP,t*(j+1))
        var c=Basis(UP,t*(j+.5))
        var w=tan(t*.5)*r*2.
        var q=p+c.z*r
        var m=p+a.z*r
        var u=p+b.z*r
        var entrance=j in [0,1,38,39]
        if not entrance:
            solid(q+UP*1.56,Vector3(w+.038,3.44,.861),"inked",c.get_euler())
            solid(q+UP*5.61,Vector3(w+.066,5.73,.33),"glacier",c.get_euler())
            box(q-c.z*.241+UP*4.56,Vector3(w-.66,3.41,.19),"noct",c)
            for k in range(7):
                var v=q+UP*(3.24+.431*k)-c.z*.357
                box(v,Vector3(w-.851,.116,.134),"steel",c)
                if k%3==j%2:box(v-c.z*.081,Vector3(w*.573,.051,.034),"lupine",c,false)
            box(q+UP*5.61+c.z*.271,Vector3(w-.631,5.26,.257),"chart",c)
            for k in [-1.,1.]:
                box(q+UP*(5.61+2.12*k)+c.z*.418,Vector3(w-.82,.151,.107),"lamp" if j%3 else "lupine",c,false)
            for h in [.51,2.41,6.73]:
                box(q+UP*h,Vector3(w+.18,.146,.99),"polar" if h>.7 else "thermal",c)
            if j%2:box(q+c.z*.874+UP*.27,Vector3(w*.89,.38,2.41),"snow",c)
            if j%5==3:
                var x=q-c.z*2.91
                board("N   %02d"%j,q+UP*7.26-c.z*.627,.457,t*(j+.5)+PI,"cdfcff",true,null,kit.BOLD)
                point(x+UP*4.68,"36baff",3.32,8.4)
            if j%4==2:
                var x=q-c.z*2.11
                command_post(x,t*(j+.5)+PI,j)
        if j not in [0,1,39]:
            box(m+UP*5.4,Vector3(.68,13.21,1.71),"sage",a)
            box(m+UP*6.,Vector3(.787,2.83,1.86),"thermal_panel",a)
            box(m+UP*3.73-a.z*.862,Vector3(.241,6.57,.23),"lupine",a,false)
            box(m+UP*7.7+a.z*.88,Vector3(.24,5.28,.257),"orangehot",a,false)
        box(q+UP*(sky_height-.81),Vector3(w+.33,2.51,1.97),"thermal_panel",c)
        for h in [-2.13,.36]:
            box(q+UP*(sky_height+h),Vector3(w+.47,.186,2.21),"polar",c)
            box(q+UP*(sky_height+h-.116),Vector3(w+.46,.139,2.19),"lupine",c,false)
        for dist0 in [5.2,7.3,13.7,17.83,18.72]:
            var base=p+UP*.064
            line(base+a.z*dist0,base+b.z*dist0,.063 if dist0<13. else .104,"gold" if dist0!=18.72 else "lupine")
        var prev=m+UP*sky_height
        for k in range(1,13):
            var before=Q*(k-1)/12.
            var tilt=Q*k/12.
            var spot=p+a.z*r*cos(tilt)+UP*(sky_height+arc*sin(tilt))
            var edge=p+b.z*r*cos(tilt)+UP*(sky_height+arc*sin(tilt))
            strut(prev,spot,.316 if j%2 else .449,"sealed",self,true)
            if j%4==2:
                line(prev-UP*.16,spot-UP*.16,.116,"lupine")
            if k%3==1:line(spot,edge,.137,"steel")
            if k in [1,2] or j%10 in [0,1,8,9]:
                var side=(spot-prev).normalized()
                var frame0=Basis(a.x,side,a.x.cross(side))
                var dim=Vector3(w*cos((tilt+before)*.5)+.34,spot.distance_to(prev)+.064,.227)
                var hinge=(prev+spot)*.5+a.x*dim.x*.45
                box(hinge,dim,"sage" if j%3 else "polar",frame0)
                box(hinge-a.z*.269,dim*Vector3(.91,.931,1.),"sealed",frame0)
                if j%5==1 and k%2:box(hinge+a.z*.18,dim*Vector3(.97,.16,1.),"thermal",frame0)
            prev=spot
        if not entrance:
            box(q+UP*.9-c.z*1.59,Vector3(w+.23,1.83,1.41),"ink",c)
            box(q+UP*1.93-c.z*1.54,Vector3(w+.17,.24,1.47),"steel",c)
            box(q+UP*1.83-c.z*2.31,Vector3(w*.9,.093,.129),"lupine",c,false)
    var entry=BUNKER+SOUTH*21.31
    for s in [-1.,1.]:
        box(entry+EAST*s*6.331+UP*3.69,Vector3(2.39,9.71,5.47),"sage")
        solid(entry+EAST*s*4.97+UP*3.91,Vector3(.81,7.81,5.13),"thermal_panel")
        box(entry+EAST*s*4.461+UP*3.93+SOUTH*2.61,Vector3(.168,7.91,.137),"lamp",ZERO,false)
        box(entry+EAST*s*5.31+UP*3.472+SOUTH*2.62,Vector3(1.04,1.96,.263),"polar")
        point(entry+EAST*s*3.4+UP*4.1+SOUTH*3.01,"ff843d",4.87,8.7)
        line(entry+EAST*2.64*s+SOUTH*9.81+UP*.164,entry+EAST*2.64*s+NORTH*11.+UP*.164,.137,"lupine")
    ground(entry+SOUTH*2.,9.44,14.81,"grate",.36)
    box(entry+UP*7.46,Vector3(16.37,2.31,6.1),"sealed")
    box(entry+UP*8.57,Vector3(16.5,.31,6.22),"snow")
    board("凝海   ·   主观测室",entry+UP*7.54+SOUTH*3.131,.977,.0,"effeff",true)
    box(entry+UP*8.42+SOUTH*3.19,Vector3(16.11,.109,.09),"lupine",ZERO,false)
    box(entry+UP*6.49+SOUTH*3.19,Vector3(16.11,.11,.094),"orangehot",ZERO,false)
    var eye=p+UP*8.47
    tube(p+UP*.017,p+UP*.64,6.63,"sealed",null,true,"disc")
    tube(p+UP*.63,p+UP*.79,6.26,"lupine",null,true,"disc")
    tube(p+UP*.77,p+UP*1.43,5.74,"thermal_panel",null,true,"disc")
    tube(p+UP*1.31,p+UP*1.68,4.19,"glacier",null,true,"disc")
    collision(p+UP*.67,Vector3(5.13,1.36,5.13))
    part("s",p+UP*1.61,Vector3(2.76,.873,2.67),"glacier",ZERO,false)
    shaft(self,p+UP*1.83,eye+UP*7.71,7.69,.73,Color(.17,.73,1.,.483))
    point(p+UP*2.3,"32caff",3.16,8.13)
    point(p+UP*12.31,"427af7",7.9,27.3)
    altar=at(self,eye)
    # An orrery whose brass orbital rails precess separately from the star field.
    for j in range(5):
        var tilt=Vector3(rand(-1.91,1.91),rand(-PI,PI),rand(-.78,1.11))
        var orbit=at(altar,ZERO,tilt)
        var ad=3.47+j*.862
        for k in 84:
            var a=Basis(UP,k*TAU/84.)
            var b=Basis(UP,(k+1)*TAU/84.)
            line(a.z*ad,b.z*ad,.039+j*.005,"lupine" if j%2 else "gold",orbit)
            if k%7==0:
                box(a.z*ad,Vector3(.096,.096,.396),"polar",a,true,orbit)
        dynamics.append([orbit,Vector3(.024,.18+j*.047,.05)])
        var satellite=at(orbit,EAST*ad)
        var size0=rand(.47,1.17)
        part("s",ZERO,Vector3.ONE*size0,["orangehot","lupine","lamp","ice","thermal"][j],ZERO,false,satellite)
        if j==2:
            part("filament",ZERO,Vector3.ONE*size0*2.14,"gold",Vector3(.411,.0,.43),false,satellite)
    for k in range(3):
        var spoke=at(altar)
        var v=Basis(UP,TAU*k/3.).z
        line(v*2.27,v*4.41,.052,"jade",spoke)
        part("s",v*4.44,Vector3.ONE*.873,"jade",ZERO,false,spoke)
        cosmic.append(spoke)
    part("s",ZERO,Vector3.ONE*4.38,"noct",ZERO,true,altar)
    for j in range(14):
        var f=Basis(EAST,j*PI/14.)
        part("filament",ZERO,Vector3.ONE*4.47,"lupine",f,false,altar)
    for j in range(148):
        var dir=Vector3(rand(-1.,1.),rand(-1.,1.),rand(-1.,1.)).normalized()
        var x=dir*rand(3.,11.39)
        if x.y< -4.31:x.y*=-1.
        part("s",x,Vector3.ONE*rand(.051,.147),choose(["lupine","lamp","ice"]),ZERO,false,altar)
    console(p+SOUTH*6.23,.0,"17")
    console(p+NORTH*12.6,.0,"00")
    gateway=at(self,p+NORTH*15.14+UP*3.73)
    for i in range(6):
        var part1=at(gateway)
        var size0=6.67+i*.35
        part("filament",ZERO,Vector3.ONE*size0,"cyan" if i%2 else "brass",Vector3(Q,.0,.0),false,part1)
        dynamics.append([part1,Vector3(.0,.0,(1. if i%2 else -1.)*(.4+i*.13))])
        for j in range(16):
            var f=Basis(SOUTH,j*TAU/16.)
            box(f.x*size0*.5,Vector3(.316,.539,.397),"steel" if j%2 else "lupine",f,true,part1)
    gateway.visible=false
    fix_probe(p+UP*8.36,Vector3(40.,18.,40.),true,.716)


func command_post(p,angle,id):
    var n=at(self,p,Vector3(.0,angle,.0))
    var k=Basis(UP,angle)
    bevel(UP*1.1+SOUTH*.581,Vector3(3.07,.196,1.317),"titanium",ZERO,true,n)
    box(UP*1.784+SOUTH*.479,Vector3(2.37,1.316,.191),"noct",Vector3(-.117,.0,.0),true,n)
    box(UP*1.771+SOUTH*.598,Vector3(2.094,1.073,.066),"chart",Vector3(-.117,.0,.0),false,n)
    for j in range(12):
        var q=Vector3((j-5.5)*.161,1.906,.642)
        box(q,Vector3(.087,rand(.114,.549),.043),"lupine" if j%3 else "jade",ZERO,false,n)
    board("NORTH   /   %02d"%id,UP*1.41+SOUTH*.719,.124,.0,"afffee",true,n,kit.BOLD)
    for j in range(18):
        var q=Vector3((j-8.5)*.134,1.219,.937)
        box(q,Vector3(.078,.057,.141),"orangehot" if j%3==0 else "alloy",ZERO,false,n)
    prop("chair",p+k.z*1.71,1.37,angle+PI+.1)
    prop("tape",p+k.x*1.231+k.z*.92+UP*1.236,1.06,angle+.113)
    collision(p+k.z*.47+UP*.71,Vector3(2.97,1.64,1.3),Vector3(.0,angle,.0))


func pine_road():
    marker(sample(.0,17.4)+UP*.38,Vector3(-7.31,8.31,-67.),"山麓")
    span(sample(.0,-18.),"walk","走出升降站","寻找冰湖边的天线    ·    橙色供暖站可以回温",{"radio":["s01","s02","s03"],"radius":4.37})
    span(sample(.0,-26.),"fight","护送灯仔穿过风口","雪鸮会标记地面    ·    躲开红圈",{"radio":["s04"],"waves":[
        [[0,1.6,-25.],[0,-3.,-27.],[10,-6.4,-33.,8.1],[1,6.4,-34.,5.53]],
        [[2,-2.,-34.],[4,7.,-43.,5.93],[10,1.2,-42.,7.],[9,-4.42,-32.,3.87],[0,2.,-33.],[1,-8.,-42.,4.52]]
    ]})
    marker(sample(.0,-31.83)+UP*.38,Vector3(-21.54,7.3,-47.),"凝海冰湖")
    span(TARGETS[0],"align","对准冰湖上的天线","从任意一座开始    ·    在圆盘前按 E 校准",{"radio":["s05","s06"],"stops":[0,1],"flag":"pair"})
    marker(sample(1.97,-66.41)+UP*.46,Vector3(8.,3.11,-92.),"测绘站")
    span(sample(1.81,-99.71),"walk","赶在下一场雪前抵达山口","沿冰面朝两束索道灯靠近    ·    T 回温",{"radio":["s09"],"radius":6.7})
    span(sample(2.31,-104.),"fight","守住山口","借助附近的供暖站维持体温",{"waves":[
        [[5,-5.,-110.],[3,-9.,-116.,6.7],[0,2.,-107.],[10,7.38,-111.,6.8],[1,-3.,-114.,6.6]],
        [[10,-16.31,-109.,7.],[10,13.17,-110.,7.8],[4,3.6,-119.,5.17],[2,6.21,-115.17],[2,-7.1,-112.],[1,2.,-103.,6.38]]
    ]})
    marker(sample(.38,-109.)+UP*.46,PEAK+UP*5.4,"冰隙")
    span(sample(.0,-124.),"walk","抵达断裂的索道","在发光的护栏前停下",{"radio":["s10"],"radius":3.31})
    span(PEAK,"hook","越过冰隙","瞄准对岸的金环按 G    ·    或按 E 自动连接",{"anchor":0,"radius":4.2})
    marker(PEAK+UP*.47,Vector3(-15.,HEIGHT+5.4,-195.),"长庚台")
    span(TARGETS[2],"align","校准第三座天线","接通长庚台，找回最后一段录音",{"radio":["s11","s12"],"stops":[2],"flag":"third"})
    span(Vector3(.0,HEIGHT,-205.),"walk","前往主观测室","跟随信号光束，进入山顶穹顶",{"radio":["s13","s14"],"radius":5.03})
    marker(Vector3(.0,HEIGHT+.87,-203.1),BUNKER+UP*5.1,"主观测室")
    span(BUNKER+SOUTH*6.23,"use","播放最后一次点名","接通星轨仪的十七号频段",{"via":[Vector3(.0,HEIGHT,-215.91)],"radio":["s15"],"action":"读取点名册","radius":2.91})
    span(BUNKER+UP*7.51,"reel","一点星光","",{"radio":["s16","s17","s18"],"duration":13.31,"flag":"starmap"})
    marker(BUNKER+SOUTH*8.7+UP*.41,BUNKER+UP*4.81,"回声深处")
    span(BUNKER,"fight","稳定通道","让光束在星轨仪上汇合",{"radio":["s19"],"waves":[
        [[2,-9.,-236.],[4,11.,-233.,6.41],[9,-6.,-239.,5.6],[9,5.,-236.,4.63],[10,.0,-245.,7.]],
        [[5,8.,-246.],[5,-9.,-242.],[3,1.6,-244.,7.71],[0,7.,-237.],[1,-9.,-248.,5.3],[9,-11.,-232.,3.1]],
        [[10,8.,-237.,6.86],[10,-9.,-246.,7.43],[4,-2.,-251.,7.7],[2,4.,-246.],[1,11.,-243.,4.71],[2,-7.,-241.]]
    ],"flag":"open"})
    span(BUNKER+NORTH*12.6,"exit","穿过星门","从星轨仪右侧绕行，跟随未被点到的名字",{"radio":["s20","s21"],"via":[BUNKER+EAST*5.81+SOUTH*1.8,BUNKER+EAST*5.8+NORTH*7.67],"action":"进入天海之间","radius":2.89})


func sync_array(id,value,snap=false):
    var bits=contacts[id]
    bits[0].active=value
    if snap:bits[0].amount=1. if value else .0
    bits[2].visible=not value
    bits[3].visible=value
    bits[4].visible=false
    cosmic[id].visible=value


func restart_scene(flags):
    for i in contacts.size():sync_array(i,flags.has("third") if i==2 else flags.has("pair"),true)
    gateway.visible=flags.has("open")
    for n in footprints:n.visible=false
    last_step=Vector3.INF
    winter_time=0.
    drifting_snow=0.
    twilight=.0


func reveal(tag):
    if tag=="open":gateway.visible=true
    if tag=="starmap":twilight=1.


func screenplay(task,t):
    var f=smoothstep(.0,task.duration,t)
    var a=TAU*.461*f-.348
    var p=BUNKER+Basis(UP,a).z*(15.-6.2*f)+UP*(4.63+f*5.14)
    return [p,altar.global_position+UP*.11,68.-f*19.1]


func depart(t,pilot):
    var u=smoothstep(.0,2.62,t)
    var a=BUNKER+NORTH*(10.1+5.07*u)+UP*(1.79+u*1.66)
    pilot.camera.global_position=a
    pilot.camera.look_at(BUNKER+NORTH*16.+UP*3.69)
    gateway.scale=Vector3.ONE*(1.+u*u*1.58)
    env.tonemap_exposure=1.16+u*u*1.73


func on_tick(dt):
    snow_tick(dt)
    altar.rotation.y=winter_time*.162
    altar.position.y=HEIGHT+8.47+sin(winter_time*.58)*.547
