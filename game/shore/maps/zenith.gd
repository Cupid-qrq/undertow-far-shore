extends "res://shore/world/mirror.gd"

# A place where the memories first recorded on the islands have become buildings.
# Lower archive -> two-tide lock -> flying platforms -> relay -> the last shore.
const LOWLAND=4.81
const MID=13.42
const SUMMIT=21.21
const MIRROR=Vector3(-8.,LOWLAND,-76.)
const PARCHMENT=Vector3(9.4,MID,-151.1)
const SUNCOURT=Vector3(.0,SUMMIT,-243.)
const SEALS=[Vector3(-16.,LOWLAND,-78.41),Vector3(.0,LOWLAND,-78.41)]
const TRIO=[Vector3(-3.1,MID,-152.67),Vector3(19.61,MID,-157.11),Vector3(8.41,MID,-168.1)]
const LETTER=Vector3(.0,SUMMIT,-286.2)
const GUARDIAN=preload("res://shore/crew/bestiary.gd")
var tiles_air=[]
var seal_parts=[]
var relay_posts=[]
var tide_ring=[]
var far_clock=.0
var aligned=.0
var starway=.0
var preview_form
var tidal_bell
var eddies=[]
var echo_seal=false
var unfolded=false
var aperture=.0
var open_end=false
var returning_ship
var pointer_rings=[]
var sea_lilies=[]
var stage_fish=[]


func plan():
    return ["fable","palaces","letters","old_port","memory_lock","rail_yard","convergence","sequence"]


func fable():
    rng.seed=46155
    pale_sun()
    var v=add_water(Vector3(.0,-2.3,-143.),Vector2(827.,751.),193,.57,.84,.87,
        {"deep":Color("116172"),"shallow":Color("3eafa5"),"spume":Color("ffebbe"),"clarity":.19})
    # Holes in the heavenly floor show the clouds beneath; a shallow moving
    # sheet only runs beneath the arrival jetty and the library.
    v.scale=Vector3(.294,1.,.313)
    v.position=Vector3(-36.,-.61,-31.)
    v.material_override.set_shader_parameter("freq",1.21)
    for q in [[Vector3(-12.,31.3,-62.),2.31,3.21,1.],[Vector3(6.,43.71,-131.),2.7,7.32,-1.],
        [Vector3(-7.1,41.31,-207.),3.11,7.96,1.],[Vector3(9.1,49.61,-310.),4.11,12.1,-1.],
        [Vector3(-55.,17.6,-190.1),1.55,12.41,-1.],[Vector3(62.,21.21,-101.),1.61,1.1,1.]]:
        var animal=white_whale(q[0],q[1],q[2],q[3])
        animal.mat.set_shader_parameter("dorsal",Color("285560"))
    for j in range(5):
        var v0=white_whale(Vector3(77.+j*12.,42.+j*3.1,-137.-9.26*j),.51+.21*j,12.4+j*.43,-1.)
    frame(Vector3(.0,6.45,17.6),Vector3(-1.71,14.61,-56.),66.)
    frame(Vector3(-2.1,6.44,-4.3),Vector3(-8.17,12.41,-51.))
    frame(Vector3(.0,6.45,-23.),Vector3(-17.36,11.61,-48.))
    frame(Vector3(-4.1,6.45,-49.43),Vector3(-9.,14.,-93.))
    frame(Vector3(-12.,6.46,-66.),Vector3(-9.17,16.,-98.),70.)
    frame(Vector3(-14.71,6.46,-78.),Vector3(7.,8.31,-81.4),62.)
    frame(Vector3(-7.,7.,-94.81),Vector3(5.1,19.42,-133.31))
    frame(Vector3(9.31,15.07,-131.),Vector3(5.62,20.,-178.))
    frame(Vector3(-4.21,15.06,-152.),Vector3(19.,22.4,-167.))
    frame(Vector3(6.1,16.,-177.),Vector3(.0,28.,-215.))
    frame(Vector3(.51,22.94,-207.),Vector3(.0,31.,-252.),68.)
    frame(Vector3(-6.2,22.94,-227.),Vector3(.0,31.1,-251.),67.)
    frame(Vector3(13.61,22.84,-242.),Vector3(-3.36,30.,-246.),63.)
    frame(Vector3(.0,22.86,-262.),Vector3(.0,27.,-287.))
    frame(Vector3(5.3,23.61,-282.),Vector3(-.98,25.77,-289.3))
    frame(Vector3(-44.71,65.93,-190.),Vector3(.0,21.41,-248.))
    frame(Vector3(.0,8.1,-58.),Vector3(-8.1,31.41,-65.),68.)


func sample(x,z):
    var h=LOWLAND
    if z< -119.:h=MID
    if z< -173.4:h=lerpf(MID,SUMMIT,clampf((-z-173.4)/26.47,.0,1.))
    return Vector3(x,h,z)


func palaces():
    for side in [-1.,1.]:
        for i in 17:
            var a=Vector3(rand(74.,136.)*side,rand(-23.,-10.),19.-i*24.+rand(-4.2,5.9))
            var w=rand(9.,18.)
            var h=rand(35.,104.)*(.53+absf(sin(i*.73))*.47)
            palace(a,h,w,i)
            if i%3==1:
                var p=a+UP*rand(114.,178.)+EAST*side*rand(-22.,32.)
                var n=palace(p,rand(40.,89.),w*.82,i+3,true)
                mobiles.append([n,rand(.0,TAU),p.y,rand(.31,.51),2.361,.01])
            for j in 4:
                var q=a+Vector3(side*rand(26.,81.),-13.,rand(-13.,24.))
                var tower=Vector3(rand(8.,24.),rand(61.,129.),rand(8.,24.))
                box(q,tower,"salt" if j%2 else "biscuit",Vector3(.0,rand(.0,PI),.0),false)
                box(q+UP*tower.y*.45,Vector3(tower.x*.61,2.63,tower.z*.63),"gold",ZERO,false)
            if i%2==0:
                var q=Vector3(side*rand(41.,58.),rand(.9,27.),a.z)
                var b=at(self,q,Vector3(rand(-.06,.06),rand(-PI,PI),rand(-.16,.11)))
                var r=rand(2.61,7.34)
                tube(-UP*r,ZERO,r*2.01,"sugar",b,true,"disc")
                tube(-UP*r*.467,-UP*r*.411,r*2.08,"citrine",b,true,"disc")
                monument(ZERO,rand(4.,17.),r*.18,false,b)
                part("taper",-UP*r*1.74,Vector3(1.13,1.87,1.13)*r,"verdant",Vector3(PI,.0,.0),true,b)
                mobiles.append([b,rand(.0,PI),q.y,rand(.229,.41),1.83,rand(-.16,.12)])
    for j in range(12):
        var p=Vector3(rand(-121.,121.),rand(111.,141.),rand(-361.,38.))
        var r=rand(14.,31.)
        var n=palace(p,rand(17.,61.),r,j,true)
        mobiles.append([n,rand(.0,PI),p.y,rand(.17,.41),2.49,.011])
    for side in [-1.,1.]:
        for j in 9:
            var a=Vector3(rand(31.,42.)*side,rand(3.,26.),12.6-j*36.)
            clouds(a,Vector2(rand(19.,71.),rand(6.,18.)),"fdcca1",.22,rand(-1.,1.),.059)
    var light=Vector3(-42.,.0,-89.)
    lantern_tower(light,47.1,"sugar","lacquer_red",false)
    for k in range(5):
        var v=Vector3(-48.+k*4.38,-2.,-92.+rand(-4.,6.41))
        prop("outcrop",v,3.26,rand(-PI,PI),-1,true,null,.62)
    abyss_train=coach_set(self,Vector3(51.,51.1,-186.),Q,6,1.48,"2c7777",false)
    abyss_train.rotation.z=PI
    for s in [-1.,1.]:
        box(Vector3(.0,53.06,-186.+s*3.11),Vector3(578.,.77,.61),"salt",ZERO,false)
        box(Vector3(.0,52.61,-186.+s*3.11),Vector3(578.,.173,.611),"gold",ZERO,false)
    for j in range(-7,8):
        var p=Vector3(j*33.,53.3,-186.)
        box(p,Vector3(1.074,.334,8.14),"gold",ZERO,false)
        if abs(j)>1:
            box(p+UP*32.31,Vector3(4.21,63.,4.91),"biscuit")
            box(p+UP*21.,Vector3(4.42,1.41,5.11),"citrine")
        else:
            tube(p,p+UP*43.,.162,"gold")
    for j in range(6):
        var q=Vector3(-31.+j*13.1,48.+j*2.81,-309.)
        var boat0=boat("skiff",q,rand(.28,PI),"b63018",rand(1.37,2.11),false)
        mobiles.append([boat0,rand(.0,PI),q.y,rand(.339,.71),1.79,-.014])


func letters():
    # Two streams of page fragments floating toward the final bell.
    for side in [-1.,1.]:
        for k in range(7):
            var p=Vector3(side*(26.3+rand(-8.,9.)),rand(6.,31.),8.1-k*46.7)
            var b=at(self,p,Vector3(rand(-.24,.16),rand(-.63,.63),rand(-.31,.31)))
            mobiles.append([b,rand(.0,TAU),p.y,rand(.37,.776),1.234,rand(-.083,.086)])
            for j in 43:
                var t=TAU*j/43.
                var r=rand(6.,14.)
                var q=Vector3(cos(t)*r,sin(t*2.)*3.7+rand(-2.,2.),sin(t)*r)
                var basis=Basis.from_euler(Vector3(rand(-.41,.76),t,rand(-1.22,.91)))
                var sz=rand(.31,1.11)
                box(q,Vector3(.477,.027,.731)*sz,choose(["paperwhite","aureate","living","paperwhite"]),basis,false,b)
            part("filament",ZERO,Vector3(21.,.41,21.),"citrine",ZERO,false,b)
    # A harp of suspended red silk between the island towers.
    for k in range(9):
        var a=Vector3(rand(-40.,-23.),rand(26.,47.)+(17. if k>=5 else .0),-12.41-k*34.)
        var b=Vector3(rand(21.,48.),a.y+rand(-4.,21.),a.z+rand(-17.,7.))
        silk(self,a,b,rand(.741,1.471),rand(3.17,8.1),1.24,false,"d51f0f")
        silk(self,a+UP*2.,b+UP*.451,.33,rand(2.61,6.71),.883,false,"e5a220")
        cable(a+UP*.91,b+UP*1.16,4.91,.061,"citrine")
        for p in [a,b]:
            var base=p-UP*rand(17.7,33.41)
            monument(base,p.y-base.y,1.161,false)
            part("taper",base-UP*3.37,Vector3(2.66,6.91,2.64),"verdant",Vector3(PI,.0,.0))


func old_port():
    altar_disc(Vector3(.0,LOWLAND,9.61),15.2,"biscuit")
    portico(Vector3(.0,LOWLAND,8.4),13.41,11.4,.0,1.16,"天  海")
    for s in [-1.,1.]:
        var q=Vector3(s*9.43,LOWLAND,13.42)
        monument(q,rand(4.4,7.65),1.03,true)
        prop("bench",q+NORTH*3.61,1.74,-s*Q)
        prop("case",q+WEST*.619*s+NORTH*1.69,1.84,-s*.38,"01_")
        for j in range(2):
            var u=Vector3(s*9.73,LOWLAND+1.1,-2.-j*8.)
            boat("skiff",u,-s*1.13,"da3516",1.29)
        var start=Vector3(s*3.4,LOWLAND,.0)
        var end=Vector3(s*3.4,LOWLAND,-16.21)
        edge_post(start,end)
    ground(Vector3(.0,LOWLAND,-9.61),7.1,20.1,"biscuit",1.41)
    altar_disc(Vector3(.0,LOWLAND,-29.81),15.91,"salt")
    var q=Vector3(.0,LOWLAND,-29.81)
    for j in range(20):
        var a=Basis(UP,j*TAU/20.)
        var v=q+a.z*13.61
        if absf(a.z.x)<.41:continue
        if j%3==1:
            monument(v,rand(4.19,9.71),1.13,true)
            prop("pot",v+a.x*1.53,1.41,rand(-PI,PI))
        else:
            tube(v-UP*.18,v+UP*.469,1.27,"verdant")
            tube(v+UP*.39,v+UP*.531,1.46,"citrine")
            part("s",v+UP*.846,Vector3.ONE*.678,"peach",ZERO,false)
    var tea=q+WEST*8.47
    prop("tea",tea,1.67,.13)
    prop("seat",tea+NORTH*1.71,1.2,PI)
    prop("seat",tea+SOUTH*1.71,1.2,.0)
    trinket(tea+WEST*1.36,15)
    prop("screen",tea+WEST*2.41,2.23,Q)
    for j in [-1.,1.]:
        var v=q+EAST*j*7.34+NORTH*4.76
        if j>.0:
            prop("jac",v,.68,-.18,-1,true,null,.48)
            collision(v+UP*1.123,Vector3(.91,3.47,.86))
        else:prop("tree",v,2.18,-.28)
        prop("outcrop",v-UP*.38,1.134,rand(-PI,PI))
    var a=Vector3(.0,LOWLAND,-40.14)
    var b=Vector3(-8.,LOWLAND,-62.21)
    crossing(a,b,7.81)
    fix_probe(q+UP*4.,Vector3(32.,8.,34.),false,.581)


func edge_post(a,b):
    var k=ceili(a.distance_to(b)/3.311)
    for j in k+1:
        var p=a.lerp(b,j/float(k))
        tube(p-UP*.327,p+UP*.847,.324,"sugar")
        tube(p+UP*.537,p+UP*.911,.381,"citrine")
        part("s",p+UP*1.031,Vector3.ONE*.336,"lacquer_red")
        if j:
            var q=a.lerp(b,(j-1.)/float(k))
            line(p+UP*.827,q+UP*.827,.078,"citrine")
            strut(p+UP*.309,q+UP*.309,.176,"salt")
        if j%3==1:
            box(p-UP*.847,Vector3(.69,1.87,.66),"path")
            box(p-UP*1.761,Vector3(.83,.394,.83),"citrine")


func crossing(a,b,w):
    var side=(b-a).cross(UP).normalized()
    slope(a,b,w,"biscuit",1.441)
    for s in [-1.,1.]:
        var d=side*s*(w*.5-.167)
        edge_post(a+d,b+d)
        strut(a+d-UP*.51,b+d-UP*.51,.241,"gold")
        strut(a+d-side*s*.71+UP*.019,b+d-side*s*.71+UP*.019,.107,"path")


func memory_lock():
    altar_disc(MIRROR,21.21,"biscuit")
    var base=MIRROR
    for j in range(18):
        var a=Basis(UP,j*TAU/18.)
        var u=base+a.z*17.76
        if absf(a.z.x)<.42:continue
        monument(u,rand(11.16,19.),1.31,true)
        if j in [2,5,13,16]:
            var w=base+a.z*14.73
            var tower=at(self,w)
            part("filament",UP*2.67,Vector3.ONE*2.67,"gold",Vector3(Q,.0,.0),false,tower)
            dynamics.append([tower,UP*.231])
            tube(w,w+UP*1.44,1.81,"path")
            tube(w+UP*1.23,w+UP*1.56,2.11,"citrine")
    portico(MIRROR+NORTH*13.41,15.14,12.71,.0,1.29,"留   声")
    for i in 2:
        var p=SEALS[i]
        var material="hotgold" if i==0 else "tealmat"
        tube(p-UP*.03,p+UP*.054,5.57,"verdant",null,true,"disc")
        tube(p+UP*.051,p+UP*.093,5.39,"citrine",null,true,"disc")
        tube(p+UP*.091,p+UP*.151,4.914,"ink",null,true,"disc")
        var active=at(self,p)
        var sky=at(active)
        var marked=at(active)
        marked.visible=false
        part("filament",UP*.194,Vector3.ONE*4.41,material,ZERO,false,sky)
        part("filament",UP*.18,Vector3.ONE*3.41,material,ZERO,false,sky)
        part("disc",UP*.196,Vector3(4.89,.043,4.89),"mintglass",ZERO,false,marked)
        board("昨" if i==0 else "今",UP*.185,1.244,Vector3(-Q,.0,.0),"ffc264" if i==0 else "75fffe",true,sky)
        var f=at(marked)
        for j in range(8):
            var a=Basis(UP,j*PI/4.)
            line(a.z*2.461,a.z*2.461+UP*2.66,.038,"gold",f)
        dynamics.append([f,UP*.711])
        seal_parts.append([p,sky,marked])
        collision(p+UP*.046,Vector3(4.34,.097,4.34))
        point(UP*1.37,"ffad46" if i==0 else "54ffeb",2.6,5.4,active)
    var q=Vector3(-8.,LOWLAND,-94.1)
    portico(q,7.83,7.86,.0,.73)
    for j in 7:
        var t=j/6.
        var v=q.lerp(Vector3(-3.7,LOWLAND,-104.41),t)
        var block=at(self,v)
        box(-UP*.55,Vector3(7.02,1.09,1.777),"salt",ZERO,true,block)
        box(-UP*.43,Vector3(7.14,.091,1.796),"citrine",ZERO,false,block)
        var body=StaticBody3D.new()
        block.add_child(body)
        var col=collision(-UP*.46,Vector3(6.93,.92,1.823),ZERO,body)
        tiles_air.append([block,v,col])
    hook(Vector3(6.7,MID+6.14,-128.27),Vector3(8.1,MID,-132.21))
    fix_probe(MIRROR+UP*5.33,Vector3(44.,12.14,46.),false,.784)


func rail_yard():
    var q=PARCHMENT
    altar_disc(q,22.74,"biscuit")
    var near=q+WEST*9.4
    portico(q+SOUTH*11.78,15.,9.83,-.18,1.)
    for j in range(16):
        var b=Basis(UP,j*TAU/16.)
        var p=q+b.z*19.91
        if absf(b.z.x)<.52:continue
        var d=rand(6.14,12.44)
        monument(p,d,1.26)
        if j%2==1:paper_lamp(p+UP*(d+2.2),1.641,j%3)
    var car=coach_set(self,Vector3(-13.78,MID+1.53,-156.82),.24,3,1.24,"cb2c21")
    car.rotation.z=.11
    car.rotation.x=-.073
    collision(car.position+UP*2.26,Vector3(6.1,6.64,25.),car.rotation)
    var kiosk=q+EAST*16.51
    prop("table",kiosk,1.74,-.41)
    prop("radio",kiosk+UP*.973,.991,-.73)
    trinket(kiosk+SOUTH*1.79,16,"tape")
    for s in [-1.,1.]:
        var side=EAST*s
        var u=q+side*7.16+SOUTH*3.47
        obstacle("crate",u,1.71,.21)
        prop("case",u+SOUTH*1.07,1.54,-.41,"02_")
        var p=q+side*10.81+NORTH*1.01
        prop("screen",p+NORTH*4.1,1.36,Q*.73*s)
    for i in 3:
        var p=TRIO[i]
        tube(p-UP*.067,p+UP*.067,7.41,"path",null,true,"disc")
        var gold=at(self,p)
        var blue=at(self,p)
        blue.visible=false
        for j in range(3):
            var root=gold if j==0 else blue
            var size0=6.7-.47*j
            var tint="hotgold" if j==0 else "tealmat"
            part("filament",UP*.114,Vector3.ONE*size0,tint,ZERO,false,root)
            if j<2:
                for k in range(6):
                    var f=Basis(UP,k*TAU/6.)
                    box(f.x*3.29+UP*.113,Vector3(.637,.097,.224),tint,f,false,root)
        board("0%d"%(i+1),UP*.136,1.191,Vector3(-Q,.0,.0),"ffdd8a",true,gold,kit.BOLD)
        shaft(blue,UP*.21,UP*26.,.661,.111,Color(.111,1.,.716,.9))
        relay_posts.append([p,gold,blue])
    var a=Vector3(7.7,MID,-171.93)
    var b=Vector3(.0,SUMMIT,-199.87)
    crossing(a,b,9.41)
    for j in range(1,6):
        var w=a.lerp(b,j/5.)
        portico(w,8.77,6.3+j*.632,.268,.79)
    crossing(b,Vector3(.0,SUMMIT,-220.),10.27)
    fix_probe(q+UP*6.,Vector3(46.,15.,48.),false,.723)


func convergence():
    var p=SUNCOURT
    altar_disc(p,30.44,"biscuit",true,6.3)
    var basin=add_water(p+UP*.047,Vector2(35.,36.),93,.019,.64,.27,{"deep":Color("1c5c57"),"shallow":Color("76c6bc"),"trim":.0,"clarity":.824})
    for j in range(28):
        var f=Basis(UP,j*TAU/28.)
        var u=p+f.z*28.73
        if absf(f.z.x)<.35:continue
        var v=monument(u,rand(12.,23.6),1.47,true)
        if j%3==0:
            silk(self,v,v-UP*rand(8.3,14.9)+f.x*5.61,1.64,1.,1.491,true)
        if j%4==2:
            prop("tree",u-f.z*3.1,2.11,rand(-PI,PI))
            prop("outcrop",u-f.z*3.28-UP*.68,1.41,rand(.0,PI))
    for s in [-1.,1.]:
        var q=p+EAST*s*19.61
        hook(q+UP*5.01,q)
        for k in [-1.,1.]:
            var v=q+SOUTH*9.71*k
            tube(v-UP*.21,v+UP*.819,2.94,"path")
            tube(v+UP*.77,v+UP*.987,3.14,"brass")
            part("s",v+UP*1.463,Vector3.ONE*1.37,"peach",ZERO,false)
            collision(v+UP*.641,Vector3(2.42,1.31,2.42))
            point(v+UP*2.31,"fa4728",2.13,5.38)
    var shrine=p+NORTH*21.3
    for j in range(3):
        var n=at(self,shrine+UP*12.1+NORTH*1.21*j)
        var radius=14.71+j*1.61
        for k in 100:
            var b=Basis(SOUTH,TAU*k/100.)
            var c=Basis(SOUTH,TAU*(k+1)/100.)
            var last=b.y*radius
            var next=c.y*radius
            strut(last,next,.331 if j==0 else .246,["citrine","lacquer_red","path"][j],n,false)
            if k%4==0:
                box(last,Vector3(.296,.83,.442),"citrine",b,true,n)
                line(last,last*1.156,.071,"aureate",n)
                if j==2:part("s",last*1.132,Vector3.ONE*.281,"peach",ZERO,false,n)
        dynamics.append([n,SOUTH*[.077,-.062,.037][j]])
        tide_ring.append(n)
    crossing(p+NORTH*26.,LETTER+SOUTH*1.61,7.6)
    altar_disc(LETTER,8.74,"salt")
    portico(LETTER+SOUTH*4.,10.36,9.61,.0,.927,"归   信")
    var desk=LETTER
    prop("tea",desk,1.74,.0)
    prop("chair",desk+NORTH*1.91,1.16,PI)
    prop("radio",desk+UP*.921,1.51,.0)
    trinket(desk+EAST*4.07+SOUTH*.63,17,"tape")
    prop("hat",desk+EAST*3.17,1.41,.0)
    collision(desk+UP*.41,Vector3(2.1,.84,1.37))
    for s in [-1.,1.]:
        var v=desk+EAST*6.3*s+NORTH*2.
        monument(v,7.82,.83)
        paper_lamp(v+UP*9.69,2.23)
        silk(self,v+UP*9.,v+UP*1.21+EAST*1.23*s,.616,1.,1.42,true)
    returning_ship=boat("egret",LETTER+WEST*21.6+NORTH*8.,-.94,"dd3821",1.51,false)
    mobiles.append([returning_ship,3.2,LETTER.y-.931,.77,.479,.0])
    fix_probe(p+UP*5.11,Vector3(56.,13.,55.),false,.762)
    preview_form=GUARDIAN.new()
    add_child(preview_form)
    preview_form.init(kit,foundry(),8,47)
    preview_form.position=p+UP*9.14+NORTH*6.47
    preview_form.rotation.y=PI


func sequence():
    marker(Vector3(.0,LOWLAND+.281,17.6),Vector3(-1.71,14.61,-56.),"仰海台")
    span(sample(.0,-20.),"walk","沿着鲸群的航迹前行","从天海牌楼下穿过    ·    寻找最初的电台",{"radio":["z01","z02","z03"]})
    span(sample(.0,-28.7),"fight","穿过归航的纸鹤","追踪成群的纸鹤    ·    逆潮可召唤几秒前的自己",{"waves":[
        [[11,-3.,-29.,4.73],[11,4.2,-34.,6.43],[2,.0,-33.],[9,-9.,-26.,4.43]],
        [[3,-8.1,-35.,5.8],[10,.0,-41.,7.91],[11,11.,-37.,4.95],[2,-1.61,-28.],[4,5.26,-39.,4.96],[9,-7.,-31.,4.6]]
    ]})
    marker(sample(.0,-34.)+UP*.39,MIRROR+UP*4.41,"回声渡")
    span(sample(-8.,-67.),"walk","找到时间的两端","穿过长桥，抵达「留声」门前",{"via":[sample(.0,-41.1),sample(-7.4,-61.)],"radio":["z04","z05"],"radius":4.23})
    span(MIRROR,"fight","夺回留声台","先清理空中的护卫",{"waves":[
        [[5,-6.41,-78.],[11,-14.,-81.,6.41],[10,4.,-79.,6.71],[2,-1.61,-66.41],[0,-12.,-73.]],
        [[3,-11.,-85.,5.13],[11,-.43,-77.,4.18],[11,-6.3,-88.,6.41],[2,-21.,-82.],[0,-16.,-83.],[9,5.,-71.,5.1]]
    ]})
    marker(Vector3(-9.41,LOWLAND+.51,-71.38),MIRROR+NORTH*4.41+UP*1.24,"昨日与今朝")
    span(SEALS[0],"echo","让昨日和今天同时亮起","站到左边的「昨」印上",{"radio":["z06","z07"],"flag":"echo","stops":SEALS})
    span(sample(-4.11,-103.),"walk","踏上浮起的石阶","从回声之间穿过，追上蓝线列车",{"radio":["z08"],"via":[sample(-8.,-92.81)],"radius":2.871})
    span(sample(8.1,-132.21),"hook","飞向第十七节车厢","瞄准上层的金环按 G    ·    或按 E 自动连接",{"anchor":0,"radius":4.27})
    marker(Vector3(8.1,MID+.46,-132.21),PARCHMENT+UP*3.81,"蓝线尽头")
    span(PARCHMENT,"accord","恢复三处回声","站进金环，守住信号，击退来袭的守卫",{"stops":TRIO,"flag":"hymn","radio":["z09","z10"],"guards":[
        [[11,3.3,-162.,6.71],[11,-.31,-143.,5.],[10,9.,-149.,7.31],[2,8.,-144.21],[0,-6.,-151.]],
        [[4,9.,-161.,6.3],[1,23.,-151.,5.2],[5,17.,-150.],[3,11.,-165.,4.41],[9,21.,-140.,4.11]],
        [[0,15.,-162.],[2,-.61,-161.],[11,3.,-157.41,6.33],[10,19.,-155.,7.61],[1,7.,-149.,5.41],[3,4.31,-150.,4.94]]
    ]})
    marker(Vector3(8.4,MID+.464,-167.),Vector3(.0,25.,-209.),"长阶")
    span(Vector3(.0,SUMMIT,-210.),"walk","跟随潮声登上长阶","穿过五道潮闸，接近最后的听众",{"via":[Vector3(7.61,MID,-172.),Vector3(.0,SUMMIT,-200.)],"radius":4.13,"radio":["z12","z13"]})
    span(SUNCOURT+UP*8.74+NORTH*6.47,"reel","最后的听众","",{"duration":7.31,"radio":["z14","z15"],"flag":"wake"})
    marker(SUNCOURT+UP*.331+SOUTH*22.13,SUNCOURT+UP*8.41,"录潮人")
    span(SUNCOURT+SOUTH*14.21,"walk","进入浅水庭","踏过金色圆环",{"radius":4.31})
    span(SUNCOURT,"fight","唤醒录潮人","击破光幕    ·    对准胸前的录音盘",{"radio":["z16"],"waves":[[[8,.0,-248.,8.94]]],
        "guards":[[[11,8.,-237.,5.46],[11,-9.,-246.,6.71],[10,5.,-256.,7.1],[1,1.,-231.,4.83]],[[3,-4.,-247.,5.43],[4,13.,-250.,6.37],[11,-8.,-232.,5.7],[10,-9.,-253.,7.9],[2,5.,-239.]]],
        "phase_1":["z17"],"phase_2":["z18"],"flag":"dawn"})
    marker(SUNCOURT+NORTH*12.31+UP*.39,LETTER+UP*2.31,"归信处")
    span(SUNCOURT+NORTH*26.31,"walk","去见十二岁的自己","从金环下方走向电台",{"radio":["z19","z20"],"radius":5.54})
    span(LETTER,"exit","回答十七年前的呼叫","按 E 接通电台    ·    每个回答都有自己的远岸",{"radio":["z21","z22"],"action":"接通电台","radius":3.04,"hold":4.31})


func display_pads(past,present):
    for j in range(2):
        var f=past if j==0 else present
        seal_parts[j][1].visible=not f
        seal_parts[j][2].visible=f


func update_relays(mask):
    for j in range(3):
        var lit=bool(mask&(1<<j))
        relay_posts[j][1].visible=not lit
        relay_posts[j][2].visible=lit


func set_arch(f):
    for j in tiles_air.size():
        var piece=tiles_air[j]
        var u=smoothstep(j*.063,j*.063+.51,f)
        piece[0].position.y=piece[1].y-11.9*(1.-u)
        piece[0].rotation.z=(1.-u)*(.84 if j%2==0 else -.72)
        piece[2].set_deferred("disabled",u<.997)


func restart_scene(flags):
    echo_seal=flags.has("echo")
    aligned=1. if echo_seal else .0
    display_pads(echo_seal,echo_seal)
    set_arch(aligned)
    update_relays(7 if flags.has("hymn") else 0)
    preview_form.visible=not flags.has("wake")
    open_end=flags.has("dawn")
    aperture=1. if open_end else .0
    red_gateway=null
    far_clock=.0


func reveal(event):
    match event:
        "echo":echo_seal=true
        "wake":preview_form.visible=false
        "dawn":open_end=true


func screenplay(task,t):
    var f=smoothstep(.0,task.duration,t)
    var a=Vector3(-8.1,25.33,-217.).lerp(Vector3(7.13,30.7,-231.),f)
    return [a,task.p,64.71-19.3*f]


func depart(t,pilot):
    var f=smoothstep(.0,2.77,t)
    pilot.camera.global_position=LETTER+Vector3(1.46,1.66,3.41).lerp(Vector3(-.33,2.11,1.83),f)
    pilot.camera.look_at(LETTER+UP*(1.11+.17*f))


func on_tick(dt):
    mirror_tick(dt)
    far_clock+=dt
    if echo_seal and aligned<1.:
        aligned=move_toward(aligned,1.,dt*.572)
        set_arch(aligned)
    if open_end:
        aperture=move_toward(aperture,1.,dt*.13)
    var shadow=0.
    if session and is_instance_valid(session.boss_unit):
        var face=session.boss_unit
        shadow=(1.-face.hp/face.cap)*.436
    daystar.set_shader_parameter("tide",shadow)
    sky_mat.set_shader_parameter("breaking",shadow*.82)
    if aperture>.0:
        for j in tide_ring.size():
            var u=1.+(.23+.04*j)*smoothstep(.0,1.,aperture)
            tide_ring[j].scale=Vector3.ONE*u
    if preview_form and preview_form.visible:
        preview_form.position.y=SUNCOURT.y+9.41+sin(far_clock*1.1)*.633
        preview_form.animate(dt,ZERO,.24,.0,.0)
