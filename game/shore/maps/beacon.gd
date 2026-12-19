extends "res://shore/world/settlement.gd"

# Chapter 01 – an inhabited coast. The shore bends around the overgrown signal yard.
# Coordinates run inland along -Z. Elevation is shared by the visual mesh, props and nav.
const LIGHT=Vector3(-10.,13.,-181.)
var head
var dinghies=[]
var pennants=[]
var bell
var link

func plan():
    return ["coast","outlying","strand","village","crossing","islet","passage","revetment"]


func coast():
    palette(["oak","zinc","tile","cedar","plaster","shale","clay","rust","fir","lacquer","garden","shellstone"])
    dye("honey","plaster","ffd195",1.48)
    dye("plumwall","plaster","ce4a30",1.29)
    dye("surfwall","plaster","76b6b3",1.19)
    dye("shade","oak","60473a",1.52)
    dye("chalk","plaster","fff6d9",1.93)
    atmosphere("solstice",Vector3(-.743,.419,-.91),"ffddb1",3.35,"aac5d1",.00221,.0012,.863,{"height":.58,"stretch":1.62,"gain":1.16,"longitude":-.61,"sun_gain":.28})
    env.volumetric_fog_anisotropy=.39
    sun.light_specular=.076
    sun.light_volumetric_fog_energy=.214
    Bio.clump(kit,"reed",["3b4428","9f9a40","ffd89e"])
    mountain_shapes()
    env.volumetric_fog_albedo=Color("ecd7ca")
    env.fog_light_color=Color("abc9d8")
    env.ambient_light_color=Color("8fbdd7")
    env.ambient_light_energy=1.491
    env.fog_height=-1.24
    env.fog_height_density=.21
    env.glow_intensity=.32
    env.ambient_light_sky_contribution=.51
    climate="gold"
    fall_limit=-.89
    add_water(Vector3(0,-.06,-98),Vector2(340,367),314,.495,1.04,.735)
    ocean(Vector3(0,-1.35,-88),Vector2(2100,2100),198,1.04)
    terrain_material(["tide","shore","soil","cobbles"],{"gain":1.33})
    plot(Vector2(-30,-126),Vector2(49.,29),Vector2i(123,273))
    plot(Vector2(-62,-255),Vector2(39,-125),Vector2i(144,195))
    # invisible marks define the photographic walk
    frame(Vector3(1.,2.74,11.),Vector3(-3.,4.1,-24.))
    frame(Vector3(-6.,1.48,-18.),Vector3(-4.,5.73,-55.))
    frame(sample(-3.78,-32.)+UP*1.68,Vector3(-3.3,7.13,-58.))
    frame(sample(4.04,-83.4)+UP*1.63,Vector3(10.,11.,-111.))
    frame(Vector3(6.46,13.4,-111.2),Vector3(-10.,26.,-175.))
    frame(sample(-6.,-158.)+UP*1.67,Vector3(-13.,20.,-182.))
    frame(Vector3(-54.,74.,4.),Vector3(0.,4.,-80.),61.)
    frame(Vector3(-3.,3.43,-14.),Vector3(-20.,2.7,-29.),49.)
    frame(Vector3(-16.,2.9,-18.),Vector3(-20.,2.49,-29.),60.)


func lane(z):
    var s=-z
    return -1.8+3.27*sin(s*.091)+10.71*smoothstep(71.,110.,s)-19.*smoothstep(113.,161.,s)+5.6*smoothstep(163.,199.,s)


func height_at(x,z):
    var s=-z
    var dx=x-lane(z)
    var rough=.077*sin(x*1.16+.343*z)*sin(z*.78)+.037*cos(x*2.8+z*.8)+.043*sin(x*.6+z*1.93)
    var spread=1.26*sin(s*.195)+1.38*cos(s*.296)
    var trail=1.-smoothstep(2.,5.,absf(dx))
    var bed=.87+smoothstep(15.,52.,s)*3.24+smoothstep(57.,72.,s)*1.76+smoothstep(82.,112.,s)*5.64
    bed+=.137*sin(s*.221)
    var tide_edge=-8.-smoothstep(14.,27.,s)*5.-smoothstep(36.,69.,s)*4.+smoothstep(76.,114.,s)*19.2+spread
    tide_edge+=smoothstep(1.,11.,13.-absf(s+6.))*3.77
    var outside=smoothstep(.0,10.7,tide_edge+1.4-x)
    var sand=bed-(bed+1.77)*outside
    sand+=smoothstep(7.,20.,x-lane(z))*clampf(4.8+1.21*sin(x*.21-z*.23),3.,8.)
    sand-=smoothstep(116.,123.3,s)*16.+smoothstep(11.,24.,z)*4.5
    sand-=smoothstep(27.,46.,x)*17.7
    sand+=rough*(1.-.73*trail)
    var yard=smoothstep(32.,42.,s)*(1.-smoothstep(90.,100.,s))*(1.-smoothstep(15.,21.,x))*smoothstep(.1,5.5,x-tide_edge+7.)
    sand=lerpf(sand,bed+rough*.32,yard)
    if s>57. and s<88.:
        var tap=smoothstep(58.,66.,s)*(1.-smoothstep(81.,88.,s))
        if x>3.5:sand=lerpf(sand,5.855,tap*smoothstep(3.5,6.,x)*(1.-smoothstep(14.7,19.,x)))
        if x< -5.:sand=lerpf(sand,5.843,tap*smoothstep(5.,7.,-x)*(1.-smoothstep(16.,20.,-x)))
    if s<125.:return sand
    var radius=Vector2((x+9.)*.995,(s-178.)*.72).length()
    var height=13.-smoothstep(11.,39.,radius+spread*.63)*16.
    var ridge=12.9+smoothstep(140.,163.,s)*.1
    var lip=1.-smoothstep(4.,14.,absf(dx))
    var south=13.-smoothstep(142.,129.,s)*16.
    var ledge=lerpf(height,south,lip*(1.-smoothstep(144.,167.,s)))
    return lerpf(ledge,ridge,smoothstep(19.,10.,radius))+rough*smoothstep(7.,15.,radius)


func blend_at(p):
    var s=-p.z
    var road=(1.-smoothstep(1.77,4.,absf(p.x-lane(p.z))))*smoothstep(26.,52.,s)
    road=max(road,1.-smoothstep(8.,11.,(p-LIGHT).length()))
    road*=1.-smoothstep(113.,119.,s)*(1.-smoothstep(142.,146.,s))
    return Color(clampf(.15+smoothstep(.73,2.71,p.y)*.94+.25*sin(.54*p.x+.12*p.z),0.,1.),smoothstep(1.98,5.04,p.y)*.87,road,1.)


func outlying():
    for i in 28:
        var ph=TAU*i/28.+rand(-.06,.06)
        var p=Vector3(sin(ph),.0,cos(ph))*rand(201.,408.)+NORTH*101.
        p.y=rand(-9.,-3.)
        var h=rand(7.,18.)*(.71+.44*sin(ph*3.13+.43))
        peak(p,h*5.5,h*1.85,i)
    for i in 9:
        var p=Vector3(rand(-138.,-65.),-3.,rand(-190.,44.))
        var h=rand(2.4,9.3)
        peak(p,h*4.59,h*1.17,i,true)
        prop("outcrop",p+EAST*3.+UP,Vector3(9.,3.,6.),rand(-PI,PI),-1,false,null,.39)
    for i in 6:
        var z=12.-i*26.
        var p=Vector3(21.+sin(i*2.9)*2.+(6.3 if z<-21. else .0),-.68,z)
        prop("cliff",p,Vector3(.97,rand(1.28,2.79),1.9),-PI*.5+rand(-.17,.17),-1,true,null,.65)
        collision(p+UP*9.,Vector3(8.4,24.,29.))
        for j in 5:
            var x=rand(11.,16.)+(8.8 if z<-21. else 0.)
            var u=z+rand(-13.,12.)
            var sz=rand(.73,1.46)
            if absf(x-lane(u))<7.:continue
            prop("outcrop",sample(x,u)-UP*.84,Vector3(sz,sz*2.72,sz),rand(-PI,PI))
            if j%2==0:cliff_tree(x+.35,u,rand(1.4,2.4),rand(-PI,PI))
    for i in 8:
        var a=TAU*i/8.
        var p=Vector3(-10.+cos(a)*24.,-1.74,-181.+sin(a)*30.)
        if p.z>-168.:continue
        prop("cliff",p,Vector3(.81,1.36,1.33),-a+PI*.5,-1,true,null,.72)
    head=lantern_tower(LIGHT,47.,"chalk","red")
    collision(LIGHT+UP*19.,Vector3(10.,43.,10.))


func strand():
    for i in 28:
        var z=rand(-104.,11.)
        var x=rand(-22.,-11.)
        var p=sample(x,z)
        p.y=maxf(p.y,-1.14)
        var scale1=rand(.45,2.74)
        if absf(z+26.)>7. and absf(x-lane(z))>6.:prop("outcrop",p-UP*.33,scale1,rand(-PI,PI))
    for i in 117:
        var x=rand(-11.,11.)
        var z=rand(-54.,9.)
        var p=sample(x,z)
        if p.y<.08:continue
        prop("rock",p-UP*.024,rand(.51,2.3),rand(-PI,PI),-1,false)
    for i in 27:
        var z=rand(-51.,12.)
        var x=rand(5.9,12.1)
        if absf(x-lane(z))<5.:continue
        plant_area(x,z,rand(1.,3.1),17,rand(.83,1.74))
        var p=sample(x,z)
        prop("moss",p-UP*.21,rand(.89,2.18),rand(-PI,PI),i%7)
        meadow(x,z,rand(1.2,2.7),5.,1.47)
    cliff_tree(6.1,3.8,1.85,-.67,true)
    cliff_tree(6.8,-11.,1.65,1.19,true)
    cliff_tree(-8.,-41.,2.27,1.2,true)
    for i in 24:
        var z=rand(-52.,11.)
        var x=lane(z)+choose([-1.,1.])*rand(4.7,9.)
        meadow(x,z,rand(1.2,2.3),6.,1.24)
    prop("log",sample(-3.,-2.2),1.16,.39)
    prop("crate",sample(4.5,-.91),1.36,-.57)
    prop("cask",sample(5.34,-1.63),1.28,.28,0)
    prop("oil",sample(4.65,-.91)+UP*.479,.76)
    prop("cask",sample(6.41,-19.),1.14,.56,1)
    for i in 5:prop("pier",Vector3(-9.45-i*3.024,-2.37,-24.),1.,-PI*.5,2+i%3)
    collision(Vector3(-15.9,.56,-24.),Vector3(16.45,.622,2.27))
    boat("egret",Vector3(-18.,-.217,-30.7),1.53,"fa541b",.86)
    boat("skiff",Vector3(-7.85,.61,-7.1),.28,"eed068",.88,false)
    collision(Vector3(-18.,.09,-30.7),Vector3(13.66,2.08,4.35))
    collision(Vector3(-19.4,2.46,-30.7),Vector3(4.79,3.7,3.47))
    collision(Vector3(-7.85,.43,-7.1),Vector3(1.59,1.09,5.1),Vector3(0.,.28,0.))
    boat("skiff",Vector3(-16.25,.023,-18.97),-1.12,"db6936",1.)
    boat("egret",Vector3(-71.,-.143,-104.),-2.3,"11998a",.96)
    prop("crate",Vector3(-13.9,1.,-23.66),1.18,.5)
    prop("cask",Vector3(-17.,1.,-24.57),1.,0.,1)
    prop("oil",Vector3(-18.91,1.,-23.57),.7)
    mast(sample(-5.3,-18.5),5.65,"晒网滩",.1)
    mast(sample(6.21,-20.),5.87,"",-.47)
    festival(sample(-5.3,-18.5)+UP*5.3,sample(6.21,-20.)+UP*5.49,21,1.34,1.1)
    for j in 3:
        var a=sample(6.21,-20.)+UP*(4.3+j*.29)
        var b=sample(7.,-39.)+UP*(5.+j*.29)
        cable(a,b,1.1,.017)
    mast(sample(7.,-39.),6.18,"往灯塔",-.82)
    group_rope(sample(3.8,10.),sample(6.,-16.),2.94)
    group_rope(sample(6.,-16.),sample(5.6,-24.),2.94)
    for i in 12:
        var p=sample(rand(-8.,-5.),rand(-47.,-35.))
        plant_area(p.x,p.z,2.7,13,1.36)


func village():
    # The two piers, radio workshop and tea room flank the old ferry street.
    arcade(sample(-3.27,-42.1),9.29,5.93,-.18,"燃 灯 屿")
    village_house(Vector3(6.73,3.96,-49.6),8.84,7.3,-1.19,2,"honey","阿满修船",false,1)
    village_house(Vector3(7.13,4.82,-58.8),7.85,7.69,-Q,1,"surfwall","灯 下 书 屋",false,3)
    village_house(Vector3(-13.63,4.37,-54.),9.42,6.9,Q-.12,2,"chalk","船员食堂",false,2)
    village_house(Vector3(-14.47,5.26,-64.),8.74,6.21,Q+.16,1,"plumwall","鱼 行",false,1)
    village_house(Vector3(10.29,5.93,-71.3),9.44,7.84,-Q-.08,2,"chalk","海岸电台",true,2)
    village_house(Vector3(-11.8,5.91,-75.),10.11,7.53,Q+.02,2,"honey","渡 口 茶 室",true,3)
    village_house(Vector3(-10.9,6.34,-86.),8.67,7.34,1.09,1,"chalk","照 相 馆",false,0)
    village_house(Vector3(-2.82,6.39,-91.5),6.43,8.1,.37,2,"surfwall","",false,2)
    village_house(Vector3(15.42,6.21,-86.),9.46,8.33,-1.23,1,"plumwall","",false,1)
    wall(Vector3(-14.,1.94,-42.),Vector3(-11.24,1.94,-51.),2.24,.773,"shale","shellstone")
    wall(Vector3(-23.,.056,-45.),Vector3(-23.,.056,-89.),4.51,7.5,"shale","garden")
    for i in 5:
        var z=-49.7-i*8.28
        var gap=1.39 if i%2 else .65
        var p1=sample(-8.,z)+UP*(5.46+gap)
        var p2=sample(5.2+(1.77 if i==3 else .0),z-3.8)+UP*(5.21+gap)
        tube(p1-UP*7.,p1+UP*.27,.161,"shade")
        tube(p2-UP*7.,p2+UP*.27,.161,"shade")
        festival(p1,p2,9 if i%2 else 29,1.04+.32*gap,1.14,i%2==1)
        if i%2:
            cable(p1-UP*.456,p2-UP*.34,1.31,.022)
            cable(p1+UP*.17,p2+UP*.25,1.39,.041)
    # A second walk along the sea wall overlooks the west lane.
    for i in 13:
        var z=-43.-i*3.42
        prop("pier",Vector3(-18.08,1.98,z),1.18,.0,3+i%2)
    ground(Vector3(-18.2,5.78,-64.4),2.79,44.7,"oak",.47)
    slope(Vector3(-11.16,3.74,-41.1),Vector3(-18.,5.76,-45.8),2.51,"oak",.31,.18,"brass")
    slope(Vector3(-18.,5.79,-85.),Vector3(-12.7,6.25,-91.),2.72,"oak")
    group_rope(Vector3(-19.46,5.76,-42.9),Vector3(-19.46,5.76,-84.),3.22,1.2)
    for i in [0,1,2]:
        obstacle("cask",Vector3(-17.74,5.78,-60.-i*.884),1.,.14,i%2)
    prop("bench",Vector3(-18.12,5.78,-70.),1.4,-Q)
    prop("oil",Vector3(-17.72,5.78,-71.63),1.)
    # A shaded yard with places to cross between sight lines.
    for item in [[-7.73,-46.65,.54],[-1.62,-54.68,1.42],[1.1,-68.,-.68],[-5.73,-79.8,.41],[5.1,-94.,.37]]:
        market_stall(sample(item[0],item[1]),item[2])
    for item in [[1.,-30.3],[-5.86,-34.41],[3.61,-38.46],[-4.38,-51.5],[1.67,-62.8],[-4.44,-67.1],[.06,-84.3],[10.52,-89.]]:
        var p=sample(item[0],item[1])
        obstacle("gen" if item[1]<-62. else "crate",p,rand(1.83,2.13),rand(-.62,.62))
        prop("card",p+EAST*.246+UP*(1.17 if item[1]<-62. else .684),1.21,.23)
        obstacle("barrel",p+EAST*1.42,1.12)
    for j in 40:
        var z=rand(-102.,-35.)
        var x=lane(z)+choose([-1.,1.])*rand(4.4,9.74)
        var p=sample(x,z)
        if p.y<1.7 or (z< -62. and z> -83. and (x>4.89 or x< -7.)):continue
        meadow(x,z,rand(.58,2.51),6.,rand(.54,1.29))
        if j%3==1:
            plant_area(x,z,1.6,7,1.18)
        elif j%3==2:
            prop("rock",p-UP*.017,rand(.67,3.32),rand(.0,TAU))
    cliff_tree(-8.7,-39.,1.96,-1.24)
    cliff_tree(-5.68,-84.,1.76,.19,true)
    cliff_tree(12.6,-79.6,1.36,1.19)
    for j in 3:
        var x=[1.,-8.1,4.73][j]
        var z=[-45.,-69.,-80.][j]
        prop("lowpost",sample(x,z),1.17,j*.673)
        print_sheet("island_ink",j,sample(x,z)+UP*.825+SOUTH*.122,Vector2.ONE*.334,.0)
    for i in 2:
        var side=1. if i else -1.
        var z=-89.+i*2.1
        var p=sample(lane(z)+side*2.98,z)
        mast(p,5.1,"上 岛" if i==0 else "",.43)
        for j in 9:
            var u=z-j*2.74
            var x=lane(u)+side*(3.95+.65*sin(u*.23))
            prop("moss",sample(x,u)-UP*.16,rand(.72,1.48),rand(-PI,PI),j%7)
    mast(sample(11.16,-99.1),5.82,"断 桥",-.34)
    frame(Vector3(-4.09,5.97,-48.72),Vector3(-2.54,6.21,-66.))
    frame(Vector3(4.37,7.56,-71.8),Vector3(10.73,7.04,-71.1))
    frame(Vector3(-15.64,7.04,-43.),Vector3(-18.,6.7,-61.))


func market_stall(p,angle):
    var u=Basis(UP,angle)
    var n=at(self,p,Vector3(0.,angle,0.))
    var hue=choose(["blue","sun","lacred"])
    prop("table",ZERO,Vector3(2.36,1.64,1.88),.0,-1,true,n)
    collision(p+UP*.445,Vector3(2.14,.89,.82),Vector3(0.,angle,0.))
    for i in [-1.,1.]:
        tube(Vector3(i,-.32,-.3),Vector3(i,2.47,-.3),.071,"fir",n)
        strut(Vector3(i,1.61,-.3),Vector3(i,2.31,.43),.061,"shade",n)
        prop("crate",Vector3(i*.545,.875,.0),Vector3(1.23,.73,1.37),.0,-1,true,n)
        for k in 7:
            var item=Vector3(i*.55+rand(-.34,.34),1.14,rand(-.13,.15))
            part("s",item,Vector3(.173,.166,.171),choose(["orange","ochre","lacred"]),ZERO,true,n)
    for i in 9:
        var x=(i-4.)*.316
        var id="stripe" if i%3==1 else hue
        box(Vector3(x,2.39,-.053),Vector3(.319,.079,1.62),id,Vector3(.19,0,0),true,n)
        box(Vector3(x,2.125,.724),Vector3(.315,.31,.037),id,ZERO,true,n)
    prop("pot",Vector3(1.344,0,.281),1.36,.0,-1,true,n)
    prop("houseplant",Vector3(1.344,.147,.281),1.73,.0,0,true,n)
    prop("stool",Vector3(-.764,0,-1.),.98,.32,-1,true,n)



func crossing():
    var far=Vector3(.1,13.,-146.)
    var near=Vector3(6.46,11.631,-112.)
    var axis=(far-near)*FLAT
    var along=axis.normalized()
    var right=along.cross(UP)
    var b=Basis(right,UP,-along)
    for face in [0,1]:
        var base=near if not face else far
        var fwd=along if face==0 else -along
        var length1=8.35 if not face else 7.6
        var m=base+fwd*(length1*.5)
        var rot=b.get_euler()
        solid(m-UP*.41,Vector3(7.13,.82,length1+.44),"wall",rot)
        box(m-UP*.21,Vector3(7.33,.18,length1+.51),"blue",b)
        for i in 14:
            box(m+fwd*(i-6.5)*length1/14.+UP*.015,Vector3(6.75,.031,.477),"oak",b)
        for s in [-1.,1.]:
            var a=base+right*s*3.34
            var end=a+fwd*length1
            group_rope(a,end,2.7,1.21,"rust")
            box(end-UP*10.,Vector3(1.14,20.,1.34),"cement",b)
            box(end-UP*1.1,Vector3(1.47,.67,1.68),"red",b)
            tube(end-UP*1.3,end+UP*4.79,.273,"rust")
            tube(end+UP*3.26,end+UP*3.96,.338,"paint")
            tube(end+UP*4.7,end+UP*5.12,.417,"lamp")
            if face==0:
                var q=far+right*s*3.34-along*7.6
                cable(end+UP*4.71,q+UP*4.71,3.31,.067,"iron")
                cable(end+UP*4.64,q+UP*4.64,3.53,.034,"wire")
            for j in 3:
                var t=end+right*((j-.8)*.54*s)
                var fall=t+fwd*rand(1.,2.47)-UP*rand(.71,2.91)
                strut(t,fall,.185,"rust")
                strut(t-UP*.419,fall-UP*.41,.271,"shade")
            var p=a+fwd*.5
            box(p-UP*.69,Vector3(.67,12.73,.72),"blue",b)
            box(p+UP*4.83,Vector3(.72,1.5,.76),"red",b)
            box(p+UP*4.61,Vector3(.751,.114,.789),"stripe",b)
            strut(p+UP*3.,p-right*s*2.41+UP*5.42,.289,"steel")
        box(base+UP*5.66,Vector3(8.1,.537,.931),"steel",b)
        if face==0:
            board("索 道   /   02",base+UP*5.67+b.z*.47,.235,rot,"fff3ba",true)
        for j in 9:
            var p=base+fwd*length1+right*rand(-2.9,2.9)
            box(p-UP*.32,Vector3(.342,.18,rand(.31,2.23)),"oak",b*Basis(EAST,rand(-1.,1.)))
    var pylon=Vector3(2.91,19.34,-132.)
    hook(pylon,far+NORTH*1.97)
    hook(near+UP*4.57+NORTH*.44,near+SOUTH*2.04)
    var rock=Vector3(19.,-1.57,-135.)
    peak(rock,17.7,6.1,2,true)
    for s in [-1.,1.]:
        var q=rock+UP*21.+EAST*s*2.1
        box(q,Vector3(.66,19.,.763),"ochre")
        strut(q-UP*8.,q+UP*8.+WEST*s*4.1,.382,"iron")
        cable(q+UP*7.,pylon+UP*.734,1.24,.058,"wire")
    strut(rock+UP*29.,pylon+UP*3.418,.57,"sun")
    strut(rock+UP*27.57,pylon+UP*2.52,.32,"iron")
    line(pylon+UP*3.35,pylon+UP*.52,.132,"iron")
    for j in 7:
        var a=(rock+UP*29.).lerp(pylon+UP*3.48,(j+.0)/7)
        var c=(rock+UP*27.57).lerp(pylon+UP*2.52,(j+1.)/7)
        strut(a,c,.19,"paint")
    for i in 21:
        var z=rand(-115.,-97.)
        var x=lane(z)+choose([-1.,1.])*rand(4.7,12.)
        meadow(x,z,rand(1.36,3.4),4.1,rand(.68,1.18))
    cliff_tree(14.2,-100.,1.81,.25,true)
    wall(Vector3(1.,7.31,-101.),Vector3(-.61,7.31,-109.),3.23,1.12,"clay","shellstone")
    prop("oil",Vector3(.714,10.761,-102.6),.86)
    for x in [-6.1,15.8]:
        var q=sample(x,-114.)
        prop("outcrop",q-UP*.72,2.21,rand(-PI,PI))
    frame(Vector3(6.48,13.5,-117.),Vector3(1.,17.,-144.))
    frame(Vector3(-16.,16.,-128.),Vector3(1.,14.,-137.))



func islet():
    var center=Vector3(-9.,13.,-173.)
    for j in 17:
        var a=-j*TAU/17.
        var r=rand(22.4,25.61)
        var p=LIGHT+Vector3(cos(a),0.,sin(a))*r
        if absf(p.x-lane(p.z))<8. and p.z> -179.:continue
        var down=sample(p.x,p.z)
        prop("karst",down-UP*3.21,Vector3(rand(1.,1.82),1.3,1.44),a)
        if j%2==0:prop("tree",down-UP*.49,rand(1.39,2.4),a)
    for i in 56:
        var a=rand(.0,TAU)
        var q=LIGHT+Vector3(cos(a),0.,sin(a))*rand(9.,22.1)
        if absf(q.x-lane(q.z))<5. and q.z> -180.:continue
        meadow(q.x,q.z,rand(1.,3.12),4.2,rand(.77,1.33))
        if not i%3:plant_area(q.x,q.z,2.4,6,1.34)
    for j in 9:
        var x=-13.-j*.8
        var z=-153.-j*3.21
        var p=sample(x,z)
        prop("moss",p-UP*.37,1.68,rand(.0,TAU),j%6)
    # A watch house, the lighthouse circuit, and a cable gondola on the far side.
    village_house(Vector3(6.,13.,-175.),8.63,6.43,-1.13,1,"chalk","更 衣 室",false,3)
    wall(Vector3(-19.,12.18,-172.),Vector3(-22.,12.18,-179.),2.14,.73,"shale","shellstone")
    wall(Vector3(-16.,12.87,-186.),Vector3(-13.,12.87,-189.),1.31,.84,"clay","shellstone")
    var p=Vector3(-10.,13.,-174.85)
    box(p+UP*2.3,Vector3(3.73,4.61,.87),"iron")
    box(p+UP*1.97+SOUTH*.47,Vector3(2.62,3.94,.41),"cedar")
    for side in [-1.,1.]:
        box(p+EAST*.59*side+UP*2.1+SOUTH*.69,Vector3(1.03,3.78,.088),"blue")
        tube(p+EAST*.27*side+UP*1.49+SOUTH*.78,p+EAST*.27*side+UP*2.41+SOUTH*.78,.081,"brass")
    board("灯  塔  值  班  室",p+UP*4.17+SOUTH*.62,.163,.0,"ffecac",true)
    box(p+UP*4.71,Vector3(4.35,.174,3.69),"ink")
    collision(p+UP*2.03,Vector3(3.78,4.64,1.55))
    ground(p+SOUTH*.53,5.15,3.34,"cobbles",.41)
    for item in [[-20.,-167.,.44],[-.16,-158.,1.25],[-4.,-171.,.41],[-8.,-154.,-.51]]:
        var q=sample(item[0],item[1])
        obstacle("gen",q,1.65,item[2])
        obstacle("cask",q+EAST*1.067,1.13,.6,0)
    for s in [-1.,1.]:
        var u=p+EAST*s*4.
        var v=u+EAST*s*7.+SOUTH*5.
        tube(v-UP*3.,v+UP*6.84,.183,"ink")
        tube(v+UP*6.71,v+UP*7.19,.265,"match")
        festival(u+UP*7.,v+UP*6.68,8,1.23,.86,true)
    console(Vector3(-10.,13.,-173.11),.0,"17")
    ground(Vector3(.2,13.,-188.8),7.62,20.,"oak",1.71)
    slope(Vector3(.2,12.29,-177.),Vector3(.2,13.,-180.1),5.37,"cobbles",.37,.16)
    for side in [-1.,1.]:
        group_rope(Vector3(.2+side*3.55,13.,-180.),Vector3(.2+side*3.55,13.,-197.3),2.63)
        var q=Vector3(.2+side*3.48,13.,-197.14)
        box(q-UP*1.27,Vector3(.57,16.1,.67),"red")
        strut(q+UP*3.12,q-WEST*side*1.33+UP*6.45,.26,"iron")
        box(q+UP*6.17,Vector3(.68,1.32,.71),"stripe")
        cable(q+UP*6.54-WEST*side*1.44,Vector3(63.,58.,-463.),22.,.104)
    box(Vector3(.2,19.731,-197.12),Vector3(10.77,.82,1.16),"iron")
    board("浮 灯 市    /    末 班 车",Vector3(.2,19.74,-196.52),.319,.0,"ffeeae",true)
    for i in 3:
        cable(Vector3(-13.,31.+i*2.,-181.),Vector3(-45.,53.,-268.),8.,.057)
    cable_car(Vector3(.2,13.,-198.83))
    frame(Vector3(-13.,14.76,-163.),Vector3(-9.,16.,-175.))
    frame(Vector3(-.21,14.8,-184.),Vector3(.2,15.,-197.4))
    fix_probe(Vector3(-.57,8.1,-61.),Vector3(29.,12.,51.))
    fix_probe(Vector3(-5.,13.,-168.),Vector3(41.,21.,42.))


func cable_car(p):
    var car=at(self,p)
    link=car
    bevel(UP*.135,Vector3(4.56,.39,4.72),"red",ZERO,true,car)
    bevel(UP*3.81,Vector3(4.61,.42,4.88),"white",ZERO,true,car)
    bevel(UP*4.09,Vector3(3.51,.32,3.352),"blue",ZERO,true,car)
    bevel(UP*5.11,Vector3(.41,1.92,1.47),"iron",ZERO,true,car)
    bevel(UP*6.19,Vector3(2.83,.41,1.78),"steel",ZERO,true,car)
    box(UP*3.56,Vector3(2.33,.063,.38),"lamp",ZERO,false,car)
    for s in [-1.,1.]:
        box(UP*1.01+EAST*2.05*s,Vector3(.21,1.86,4.37),"red",ZERO,true,car)
        box(UP*1.61+EAST*2.16*s,Vector3(.091,.183,4.41),"stripe",ZERO,true,car)
        box(UP*2.69+EAST*2.06*s,Vector3(.034,1.91,4.39),"crystal",ZERO,false,car)
        bevel(UP*.748+EAST*1.61*s,Vector3(.68,.572,3.74),"blue",ZERO,true,car)
        for j in range(-1,2):
            box(UP*2.51+EAST*2.09*s+SOUTH*2.14*j,Vector3(.226,2.46,.103),"white",ZERO,true,car)
        var q=UP*1.87+SOUTH*2.21+EAST*1.83*s
        box(q,Vector3(.821,3.51,.17),"red",ZERO,true,car)
        box(q+SOUTH*.097,Vector3(.19,3.31,.072),"lamp",ZERO,false,car)
    box(UP*1.097+NORTH*2.11,Vector3(4.18,1.91,.2),"red",ZERO,true,car)
    label("37",UP*1.25+SOUTH*2.316+EAST*1.612,.397,"ffffff",ZERO,null,car)
    point(UP*2.93,"ffbc66",3.29,5.,car)
    collision(p+UP*.097,Vector3(4.47,.467,4.76))



func passage():
    var desk=Vector3(12.16,5.93,-71.11)
    console(desk,-Q-.08,"07")
    trinket(Vector3(-16.1,1.02,-24.),0)
    trinket(Vector3(-13.73,6.61,-73.44),1)
    trinket(Vector3(-16.68,13.37,-182.43),2)
    prop("table",Vector3(-16.68,12.83,-182.43),1.,-.56)
    prop("oil",Vector3(-16.31,13.36,-182.27),.858)
    marker(Vector3(1.,1.38,11.),Vector3(-3.,4.1,-24.),"晒网滩")
    span(sample(.5,-11.),"walk","沿海岸前往燃灯屿","按住 W 前进    ·    SHIFT 冲刺    ·    空格二段跳",{"radius":5.1,"radio":["b01","b02","b03"]})
    span(sample(.0,-21.),"fight","清理晒网滩","右键聚焦发光的核心    ·    按 V 发动装备共鸣",
        {"radio":["b04"],"waves":[
            [[0,-2.,-18.],[0,3.,-21.],[1,-4.,-29.,5.6]],
            [[2,2.,-27.],[0,3.6,-19.],[1,-6.,-25.,5.2],[9,-1.,-31.,3.]]
        ]})
    marker(Vector3(.1,1.64,-21.41),Vector3(-5.,5.33,-42.),"旧渡口")
    span(sample(-3.16,-44.),"walk","进入渔村","过牌楼后沿主街向右    ·    I 检视装备",{"radio":["b05"],"radius":6.17})
    span(sample(.12,-56.),"fight","突破旧街","红光闪动时按 F 反制靠近的光弹",{"waves":[
        [[2,-4.3,-59.],[1,-6.,-66.,4.43],[0,.51,-61.],[0,-6.39,-58.]],
        [[3,1.67,-71.,4.81],[9,-4.73,-66.,3.93],[2,-1.9,-71.],[1,3.,-68.,4.41]]
    ]})
    marker(Vector3(-2.86,5.61,-64.),Vector3(9.,7.07,-71.),"电台来信")
    span(desk,"use","接听海岸电台","走进海岸电台，启动台内接收机",{"action":"播放来信","radius":2.66,"via":[Vector3(4.99,6.03,-71.3)]})
    span(Vector3(3.1,6.,-78.),"walk","带灯仔前往山顶","穿过集市，向山坡移动",{"radio":["b06","b07","b08"],"via":[Vector3(4.81,6.,-71.37)],"radius":5.4,"companion":true})
    span(sample(4.27,-84.),"fight","掩护灯仔穿过集市","Q 释放逆潮    ·    让过去的自己协同作战",{"waves":[
        [[2,7.44,-89.],[4,4.,-91.,6.37],[0,6.,-95.],[1,9.,-84.,5.66]],
        [[5,7.5,-94.9],[9,2.27,-89.,3.42],[9,6.4,-86.,2.97],[0,3.,-81.]]
    ]})
    marker(Vector3(6.66,7.71,-91.),Vector3(8.18,12.1,-107.),"跨海索道")
    span(Vector3(6.46,11.7,-113.),"walk","到达断桥","找到悬崖上的索道",{"radius":4.3})
    span(Vector3(.1,13.,-146.),"hook","越过海峡","瞄准空中的金环，按 G 或鼠标中键放出潮索",{"radio":["b09"],"anchor":0,"radius":5.83})
    marker(Vector3(.1,13.41,-146.3),Vector3(-9.,18.,-177.),"镇海")
    span(Vector3(-4.83,13.,-159.),"walk","靠近塔灯","保持移动    ·    环形冲击波可以跳过",{"radius":5.85,"radio":["b10"]})
    span(Vector3(-8.,13.,-163.),"fight","唤醒镇海","先解除屏障，再瞄准发光的核心",{"radio":["b11"],"waves":[[[6,-9.2,-165.]]],"guards":[[[1,-13.,-161.,4.21],[0,-3.,-168.]],[[2,-14.,-161.],[9,-6.,-154.,4.4],[1,-1.,-162.,5.35]]]})
    marker(Vector3(-8.53,13.39,-167.),Vector3(-10.,14.,-174.),"末班缆车")
    span(Vector3(-10.,13.,-173.11),"use","重启灯塔","接通值班室的潮汐电路",{"action":"恢复供电","radius":2.78,"radio":["b14"]})
    span(Vector3(.2,13.,-197.52),"exit","乘缆车前往浮灯市","从灯塔右侧绕行至栈桥",{"radio":["b15","b16"],"via":[Vector3(-1.52,13.04,-172.67),Vector3(.04,13.,-184.)],"radius":3.03,"action":"登上缆车"})


func mast(p,h,caption="",yaw=.0):
    tube(p-UP*.29,p+UP*h,.155,"shade")
    tube(p+UP*(h-.72),p+UP*(h-.18),.189,"red")
    tube(p+UP*(h-.17),p+UP*(h+.041),.172,"paint")
    tube(p-UP*.2,p+UP*.56,.28,"rust")
    for j in 4:
        tube(p+UP*(1.+j*.063),p+UP*(1.045+j*.063),.185,"pearl",null,true,"t")
    if not caption:return
    var f=Basis(UP,yaw)
    var n=at(self,p,Vector3(.0,yaw,.0))
    box(UP*2.46,Vector3(2.36,.74,.166),"blue",ZERO,true,n)
    box(UP*2.14,Vector3(2.39,.071,.18),"paint",ZERO,true,n)
    box(UP*2.79,Vector3(2.39,.083,.18),"pearl",ZERO,true,n)
    board(caption,UP*2.46+SOUTH*.09,.253,.0,"ffeed1",false,n)
    tube(p+UP*(h-.097),p+UP*(h-.097)+f.x*1.51,.056,"iron")
    banner(p+UP*(h-.12)+f.x*.79,1.2,1.94,yaw,"f44814")
    collision(p+UP*.94,Vector3(.21,1.91,.21))


func revetment():
    # Sea-facing side of the breakwater, weathered courses and rub piles.
    var start=Vector3(-26.71,.0,-44.94)
    var local_rng=RandomNumberGenerator.new()
    local_rng.seed=17521
    for side in range(12):
        var q=start+NORTH*(side*3.81)
        var h=local_rng.randf_range(4.71,5.12)
        var b=q+UP*h
        tube(q-UP*.91,b,.451,"shade")
        for j in range(3):
            var p=b-UP*(.414+j*.16)
            tube(p,p+UP*.081,.533,"brass")
        if side:
            var c=q+SOUTH*1.91
            box(c+UP*4.314,Vector3(.51,.413,3.421),"cedar")
            box(c+UP*.86,Vector3(.373,1.79,3.61),"garden")
            for i in 4:
                var a=c+UP*(1.61+i*.684)
                var skew=WEST*local_rng.randf_range(-.16,.037)
                box(a+skew,Vector3(.349,.647,3.61),"shellstone")
            if side%2:
                part("o",c+WEST*.31+UP*2.73,Vector3.ONE*1.46,"ink",Vector3(.0,.0,Q))
                line(b,c+WEST*.31+UP*3.04,.077,"oak")
            if side%3==0:
                var p=q+UP*3.51
                tube(p,b+UP*.76,.17,"shade")
                paper_lamp(b+UP*1.03,1.14,0)
            for j in 4:
                var p=c+SOUTH*local_rng.randf_range(-1.63,1.71)+WEST*local_rng.randf_range(.376,2.44)
                var k=local_rng.randf_range(.81,1.586)
                prop("outcrop",p-UP*.64,Vector3(k,k*.754,k*.73),local_rng.randf_range(-PI,PI),-1,false,null,.4)
        if side==0 or side==11:
            for k in 6:
                var p=q+EAST*(k*1.22)
                var val=local_rng.randf_range(1.18,2.47)
                prop("outcrop",p+SOUTH*.57*(1. if not side else -1.)-UP*.62,Vector3(val,val*.711,val),k,-1,false,null,.54)
    for j in range(4):
        var p=Vector3(-31.-j*3.48,-.16,-43.-j*8.61)
        var n=boat("skiff",p,.33+j*.17,"f37d27" if j%2 else "1b697b",.764+float(j%2)*.17,true)
        n.rotation.z=.043*j
    frame(Vector3(-43.,5.61,-29.),Vector3(-19.,5.87,-62.),54.)
