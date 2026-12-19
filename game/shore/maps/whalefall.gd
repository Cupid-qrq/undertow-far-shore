extends "res://shore/world/pelagic.gd"
# The bay has three independent neighbourhoods and a deep channel to the north.
# Scene coordinates represent the player's feet. Receivers sit at eye height.
const FLOWER=preload("res://shore/world/bloom.gd")
const BUS=Vector3(-16.61,5.81,6.4)
const EXIT_POINT=Vector3(.0,-8.11,-192.)
const MOON=Vector3(.0,-10.7,-190.)
var ferries=[]
var flags0=[]
var rope_fish=[]
var post_card
var seal_stand
var underliner
var aurora_lock
var tidal_bells=[]
var child_track=0.
var friends=[]
var pads_deep=[]
var rhythm=0
var shutter_camera
var chapter_fade=.0


func plan():
    return ["water_setup","sea_basin","roadstead","galleries","city_hall","cliffs","overtone","shoals","correspondence","coastal_path"]


func lamp(p,hue="ff7152",power=3.1,r=5.3):
    var n=point(p,hue,power,r)
    lights_async.append([n,power,rand(.0,5.)])
    return n


func breakwater(p,yaw,size0=1.):
    var f=Basis(UP,yaw)
    for x in [-1.,1.]:
        var b=p+f.x*x*5.436*size0
        var q=b+UP*7.21*size0
        tube(b,q,.578*size0,"bent")
        tube(q-UP*.471*size0,q+UP*.2*size0,.841*size0,"under_gold")
        part("s",q+UP*.533*size0,Vector3.ONE*.673*size0,"plankton")
        collision(b+UP*3.6*size0,Vector3(.53,7.42,.53)*size0)
        for j in 3:
            var z=b+UP*(.217+j*1.147)*size0
            part("o",z,Vector3.ONE*.936*size0,"metal_sun")
    for h in [5.33,6.227]:
        box(p+UP*h*size0,Vector3(13.27,.327,.435)*size0,"bent",f)


func finial(p,high=6.3):
    tube(p,p+UP*high,.115,"bent")
    for j in [0.,high-.31]:
        tube(p+UP*j,p+UP*(j+.283),.329,"brassgreen")
    var q=p+UP*(high+.313)
    tube(q-UP*.327,q+UP*.411,.471,"signalbell")
    tube(q+UP*.331,q+UP*.467,.58,"bent")
    for k in range(6):
        var u=q+Vector3(cos(k*PI/3.),0.,sin(k*PI/3.))*.247
        line(u-UP*.387,u+UP*.404,.039,"brassgreen")
    return q


func roadstead():
    # West quay and the sunken Bird of Passage.
    var vessel=boat("ferry",BUS,-.376,"b7341b",1.211,false)
    vessel.rotation=Vector3(.154,-.497,.19)
    ferries.append(vessel)
    var f=vessel.basis.orthonormalized()
    collision(BUS+f*UP*3.,Vector3(10.161,10.3,27.1),f.get_euler())
    collision(BUS+f*UP*.46,Vector3(8.43,3.377,34.7),f.get_euler())
    for j in 5:
        var p=BUS+f*Vector3(5.931,4.162,j*4.43-9.)
        flower(p,1.27,1.81)
        if j%2==0:reef_group(p,1.81,j+.57,"lavender")
    for i in 12:
        var p=Vector3(-30.68,1.74,-6.+i*4.6)
        for s in [-1.,1.]:
            var q=p+EAST*2.81*s
            tube(q-UP*9.,q+UP*1.37,.613,"deep_copper")
            if i<10 and i%4!=1:
                strut(q-UP*5.,q+SOUTH*4.61,.21,"bent")
            if i%3==1:
                var a=finial(q+UP*1.17)
                if s>0:lamp(a,"ff8654",1.87,4.6)
        if i not in [6,9]:
            var rot=Vector3(.041*sin(i*2.6),.0,.094*cos(i))
            solid(p-UP*.361,Vector3(5.76,.57,4.46),"quay",rot)
            for j in 7:box(p+SOUTH*(j-3)*.591-UP*.1,Vector3(5.64,.17,.568),"metal_sun",rot)
    breakwater(Vector3(.0,-.66,17.),.0,2.147)
    var p=Vector3(26.,-6.,16.)
    for s in [0,1,2]:
        var q0=p+SOUTH*(s*11.)
        block_house(q0,17.,8.74,3+s%2,.711,["临海饭店","候鸟旅社","船运处"][s])
    # Central post tower. The gilded sorting lantern faces the open quay.
    var q=POST+NORTH*7.71
    var foot=Vector3(q.x,-6.1,q.z)
    solid(foot+UP*10.126,Vector3(11.41,20.21,10.31),"quay")
    box(foot+UP*20.29,Vector3(15.49,.7,13.661),"ruin")
    box(foot+UP*20.806,Vector3(14.,.312,12.96),"stamp_red")
    for s in [-1.,1.]:
        for k in [-1.,1.]:
            var corner=foot+EAST*s*5.731+SOUTH*k*5.11
            tube(corner,corner+UP*20.343,1.276,"oyster")
            tube(corner+UP*19.21,corner+UP*20.41,1.714,"under_gold")
            var v=corner+UP*20.37-EAST*s*.97-NORTH*-k
            colonnade(v,8.89,.861,.1)
    for j in range(5):
        var at0=foot+UP*(2.71+j*3.6)
        for k in range(4):
            var b=Basis(UP,k*Q)
            var breadth=5.207 if k%2==0 else 5.8
            for h in range(-2,3):
                var pos=at0+b.x*h*1.711+b.z*breadth
                box(pos,Vector3(1.41,2.16,.17),"stained",b)
                box(pos+UP*.43+b.z*.09,Vector3(1.33,.055,.05),"under_gold",b)
                if j%3==k and h%2:
                    box(pos+UP*.19+b.z*.088,Vector3(1.219,1.49,.041),"signalbell",b)
    for i in range(5):
        var v=q+UP*(6.854+i*.641)
        box(v,Vector3(16.01-i*2.17,.674,15.81-i*2.17),"aqua_tile" if i%2 else "quay")
        if not i:box(v-UP*.351,Vector3(16.36,.18,16.11),"under_gold")
    var spire=q+UP*8.89
    tube(spire,spire+UP*7.81,4.54,"stamp_red")
    tube(spire+UP*7.49,spire+UP*8.87,6.53,"under_gold")
    tube(spire+UP*8.67,spire+UP*9.81,5.81,"quay")
    tube(spire+UP*9.1,spire+UP*19.341,.233,"gold")
    for h in [10.,13.,16.]:
        var mark=spire+UP*h
        tube(mark-EAST*2.1,mark+EAST*2.1,.21,"brassgreen")
        part("s",mark,Vector3.ONE*.887,"neon_red")
    for j in 4:
        var b=Basis(UP,j*Q)
        var clk=spire+UP*4.73+b.z*2.27
        tube(clk-b.z*.23,clk+b.z*.29,4.67,"under_gold")
        tube(clk+b.z*.256,clk+b.z*.37,4.34,"porcelain")
        for k in 12:
            var n=b*Basis(SOUTH,k*PI/6.)
            box(clk+b.z*.387+n.y*1.827,Vector3(.107,.416,.13),"stamp_red",n,false)
        line(clk+b.z*.51,clk+b.z*.51+b.x*1.421-UP*.61,.13,"ink")
        line(clk+b.z*.51,clk+b.z*.51-b.x*.439+UP*1.164,.164,"ink")
    box(q+UP*5.941+SOUTH*5.691,Vector3(13.14,3.,.36),"stamp_red")
    var title0=board("鲸眠港邮局",q+UP*6.+SOUTH*6.03,1.773,.0,"ffe7be",true)
    letter(title0,"heritage",1.513,11.31,"ffecbd",1.124)
    for s in [-1.,1.]:
        line(q+EAST*6.381+UP*(5.941+s*1.318)+SOUTH*6.011,q+WEST*6.381+UP*(5.941+s*1.318)+SOUTH*6.011,.067,"under_gold")
    board("W H A L E F A L L     /     0 3",q+UP*4.081+SOUTH*6.03,.381,.0,"87fee8",true)
    lamp(q+UP*5.77+SOUTH*7.3,"ff854c",6.721,12.)
    for s in [-1.,1.]:
        for j in 3:
            var b=Vector3(s*(13.37+j*6.),-6.,-29.-j*1.187)
            tube(b,b+UP*21.37,1.267,"quay")
            part("o",b+UP*17.6,Vector3.ONE*1.87,"under_gold")
            strut(b+UP*21.7,b+UP*22.41+EAST*s*6.08,1.2,"quay")
    for j in range(5):
        var p0=Vector3(-32.+j*13.,14.27,-37.761)
        var w=1.31 if j%2 else 2.1
        rope_fish.append([p0,w])
    mail_station(POST,3,.0)


func mail_station(p,index,yaw):
    var node=at(self,p,Vector3(.0,yaw,.0))
    var stand=at(node,UP*1.08)
    box(ZERO,Vector3(1.737,2.77,1.116),"stamp_red",ZERO,true,stand)
    for j in 3:
        box(UP*(1.284+j*.113),Vector3(1.863-j*.107,.133,1.216-j*.083),"under_gold" if j!=1 else "ink",ZERO,true,stand)
    box(UP*.487+SOUTH*.564,Vector3(1.276,.32,.109),"ink",ZERO,true,stand)
    box(UP*.451+SOUTH*.622,Vector3(1.143,.126,.023),"signalbell",ZERO,false,stand)
    board("邮 政",SOUTH*.566+UP*.947,.226,.0,"faf7be",true,stand)
    board("0%d"%(index+1),SOUTH*.567-UP*.691,.538,.0,"ffeeb9",true,stand)
    var pole=p-UP*32.
    tube(p-UP*.149,pole,.311,"bent")
    var n=at(node,UP*3.409)
    part("filament",ZERO,Vector3.ONE*1.816,"signalbell",Vector3(Q,.0,.0),false,n)
    part("e",ZERO,Vector3.ONE*.617,"signalbell",Vector3(PI*.25,.0,.0),false,n)
    var light=point(SOUTH*1.41+UP*1.57,"ff9953",2.77,4.66,node)
    var done=at(node,UP*3.4)
    part("filament",ZERO,Vector3.ONE*1.459,"biolume",Vector3(Q,.0,.0),false,done)
    diamond_done(done)
    done.visible=false
    survey_stops.append([index,node,n,done,light])


func diamond_done(n):
    line(Vector3(-.413,.0,.061),Vector3(-.08,-.277,.061),.09,"biolume",n)
    line(Vector3(-.08,-.277,.061),Vector3(.47,.321,.061),.09,"biolume",n)


func block_house(p,w,depth,floors,yaw,title=""):
    var f=Basis(UP,yaw)
    var height=floors*4.51
    var concrete=choose(["ruin","quay","mossblue","chalkreef"])
    var bg=choose(["stamp_red","deep_copper","bent","brassgreen"])
    var center=p+UP*(height*.5)
    solid(center,Vector3(w,height,depth),concrete,f.get_euler())
    var front=p+f.z*(depth*.5+.138)
    var spans=maxi(2,int(w/2.862))
    var dx=(w-.711)/float(spans)
    for j in floors:
        var b=front+UP*(2.266+j*4.51)
        for n in spans:
            var q=b+f.x*(.5+n-spans*.5)*dx
            var lit=rand()>.857
            box(q,Vector3(dx*.731,2.61,.346),bg,f)
            box(q+f.z*.172,Vector3(dx*.64,2.37,.097),"stained",f,false)
            box(q+f.z*.227+UP*.358,Vector3(dx*.611,.093,.138),bg,f,false)
            box(q+f.z*.227,Vector3(.084,2.41,.11),bg,f,false)
            if lit:box(q+f.z*.243+f.x*dx*.15-UP*.368,Vector3(dx*.248,1.41,.026),"signalbell",f,false)
        box(b+UP*1.83,Vector3(w+.361,.183,1.14),bg,f)
        box(b-UP*1.66,Vector3(w+.12,.134,1.37),concrete,f)
        for s in [-1.,1.]:
            var q=b+f.x*s*(w*.5-.137)
            box(q,Vector3(.431,4.53,.637),"quay",f)
    var top=p+UP*height
    box(top,Vector3(w+.86,.436,depth+1.09),bg,f)
    box(top+UP*.311,Vector3(w+.28,.29,depth+.316),concrete,f)
    if title:
        var q=front+UP*4.43+f.z*.793
        box(q,Vector3(w-.373,1.456,.282),bg,f)
        board(title,q+f.z*.17,.961,yaw,"fff0c9",true)
    if w>13.:
        var v=top+f.x*(w*.24)
        var k=rand(2.4,4.71)
        tube(v,v+UP*k,2.961,"bent")
        tube(v+UP*(k-.116),v+UP*(k+.173),3.361,"under_gold")
        part("o",v+UP*1.43,Vector3.ONE*3.32,"quay")
        for s in [-1.,1.]:line(v+f.x*s*1.417,v+UP*k+f.x*s*1.417,.163,"brassgreen")
    for i in range(3):
        var p0=top+UP*.417+f.x*rand(-.39,.39)*w+f.z*rand(-.46,.44)*depth
        flower(p0,rand(1.13,2.33),1.04)


func galleries():
    for j in range(6):
        var floors=3+(j%3)
        var q=Vector3(100.,-6.,7.-j*21.)
        block_house(q,19.26,13.41,floors,-Q,["渡口","潮 声 照 相","茶楼","街道办","水 产","书店"][j])
        if j<4:
            var u=Vector3(-105.,-6.,-6.-j*24.)
            block_house(u,19.26,15.4,5+j%3,Q)
    for j in range(4):
        var q=Vector3(37.+j*13.21,-6.,-70.61)
        block_house(q,12.77,9.16,3+j%3,.0,["邮递站","花 园 里","录像厅","早 茶"][j])
        if j%2==0:
            lamp(q+UP*7.31+SOUTH*7.01,"ff3a6d",9.41,12.64)
        var v=Vector3(39.4+j*14.011,-6.,-22.61)
        block_house(v,13.71,8.13,2+j%2,PI,"南堤")
    var street=Vector3(61.41,-5.876,-42.)
    ground(street,55.,39.16,"reef_floor",1.241)
    for j in range(-3,4):
        for side in [-1.,1.]:
            var p=street+EAST*j*7.+SOUTH*17.6*side
            var v=finial(p,11.73)
            if j%2==1:lamp(v,"ffd194",3.41,5.74)
    var q=Vector3(78.,-5.73,-44.)
    breakwater(q,-Q,3.47)
    var sign=q+UP*20.11+WEST*1.7
    box(sign,Vector3(1.17,4.484,22.71),"seablue")
    board("听  潮  街",sign+WEST*.661,2.81,-Q,"b6fff7",true)
    for h in [-2.1,2.1]:
        tube(sign+UP*h+NORTH*11.,sign+UP*h+SOUTH*11.,.166,"biolume")
    for i in 2:
        var u=q+SOUTH*((-1 if i else 1)*18.73)
        tube(u,u+UP*31.73,.47,"bent")
    for j in 3:
        var z=34.1+j*8.
        var left=Vector3(83.,14.12,-z)
        for n in range(11):
            var p=left+WEST*n*4.1+UP*(3.4*cos(n*.652)+6.)
            if n:
                var a=left+WEST*(n-1)*4.1+UP*(3.4*cos((n-1)*.652)+6.)
                line(a,p,.073,"bent")
            tube(p,p-UP*1.72,.083,"brassgreen")
            part("s",p-UP*1.93,Vector3(1.,1.231,1.),"signalbell" if (j+n)%2 else "neon_red")
            tube(p-UP*2.47,p-UP*2.71,.637,"under_gold")
    mail_station(EAST_END,0,-Q)
    for j in 7:
        var v=Vector3(28.53+j*9.1,-3.,-38.+cos(j)*12.)
        reef_group(v-UP*2.,2.74,j,"carmine" if j%2 else "lavender")
    for i in 8:
        var x=43.+i*7.
        var v=Vector3(x,3.71,-65.74)
        if i%2:print_sheet("whale_stamps",i%6,v,Vector2.ONE*3.38,.0,.436,null,3,2)
    frame(Vector3(15.,33.,49.),Vector3(-7.,14.4,-8.),61.)
    frame(Vector3(-2.31,13.81,24.),BUS+UP*4.61,61.)
    frame(Vector3(14.1,23.,9.4),POST+UP*6.,63.)
    frame(Vector3(40.,10.,-38.),EAST_END+UP*1.37,61.)
    frame(Vector3(74.,4.7,-36.),Vector3(51.,4.71,-69.),72.)


func city_hall():
    # With only the entrance arch remaining, the bells are exposed from all sides.
    var p=Vector3(.0,-6.,-109.21)
    var mural_base=p+NORTH*7.86
    for s in [-1.,1.]:
        block_house(mural_base+EAST*16.36*s,13.61,12.7,6,.0,"鲸  眠  医  院" if s>0. else "海  贝  儿  科")
        var q=p+EAST*s*11.317
        colonnade(q,21.832,1.437,.0)
        colonnade(q+NORTH*5.461,21.832,1.437,.0)
        var a=q+UP*21.937
        strut(a,a+NORTH*5.46,1.136,"ruin")
        strut(a,p+UP*27.62,1.33,"oyster")
        strut(a+NORTH*5.46,p+UP*27.62+NORTH*5.46,1.411,"oyster")
        for k in 7:
            var u=q+UP*(21.54+.841*k)-EAST*s*(1.914*k)
            box(u+NORTH*2.74,Vector3(1.01,.37,5.83),"brassgreen")
        for j in range(4):
            var b=p+EAST*(26.+j*9.)*s+NORTH*.61
            colonnade(b,11.74,.76,.0)
            strut(b+UP*12.47,b+UP*12.47+EAST*9.*s,.716,"quay")
    var sign=p+UP*23.+SOUTH*.88
    box(sign,Vector3(15.3,2.17,.31),"deep_copper")
    board("海  贝  儿  科",sign+SOUTH*.21,1.481,.0,"d4ffee",true)
    for j in 3:
        var q=CHIMES[j]
        tube(q+UP*1.13,q+UP*(3.921 if j==1 else 5.71),.119,"under_gold")
        var n=at(self,q)
        tube(UP*.441,UP*1.27,1.261,"under_gold",n)
        tube(-UP*.686,UP*.47,1.64,"deep_copper",n)
        tube(-UP*.741,-UP*.566,1.776,"gold",n)
        tube(-UP*.91,-UP*.728,1.942,"under_gold",n)
        var core=at(n)
        part("s",-UP*.87,Vector3.ONE*.876,"plankton",ZERO,false,core)
        part("filament",ZERO,Vector3.ONE*3.173,"plankton",Vector3(Q,.0,.0),false,core)
        var light=point(SOUTH*1.041,"ffba46",.0,7.,n)
        var ring=at(n)
        part("filament",ZERO,Vector3.ONE*4.11,"signalbell",Vector3(Q,.0,.0),false,ring)
        part("filament",ZERO,Vector3.ONE*4.42,"signalbell",Vector3(Q,.0,.0),false,ring)
        part("s",ZERO,Vector3.ONE*2.266,"signalbell",ZERO,false,ring)
        ring.visible=false
        board(str(j+1),q+SOUTH*1.521,.936,.0,"ffffff",true)
        board(FIREFISH[j],q-UP*2.75+SOUTH*.931,.791,.0,"c6ffff",true)
        bells.append([n,light,ring,core,.0])
    for j in 7:
        var b=p+SOUTH*(4.+1.74*j)
        solid(b+UP*(2.74-j*.41),Vector3(22.1,.527,2.176),"quay")
    for s in [-1.,1.]:
        for j in range(4):
            var q0=Vector3(s*15.,-6.,-96.+j*8.)
            var a=finial(q0,11.83)
            lamp(a,"70b1ff",2.41,7.61)
            flower(q0,4.17,1.33)
            reef_group(q0+EAST*s*1.43,3.72,j*.713,"lavender")
    mail_station(CLINIC,2,.0)
    frame(Vector3(2.,11.43,-85.),Vector3(.0,9.81,-109.),66.)
    frame(Vector3(-21.,14.,-70.),Vector3(.0,5.,-111.),59.)


func cliffs():
    for j in 5:
        var f=Basis(UP,.261*j)
        var p=Vector3(-43.71-8.1*j,-6.,-5.-4.43*j)
        mass(p,11.+j*4.11,4.11+rand(.0,3.),true)
        var q=p+UP*(10.+j*4.011)
        reef_group(q,rand(2.3,4.1),j,"carmine")
        if j%2:lamp(q,"e263df",6.,9.146)
    for j in 8:
        var p=Vector3(-38.1,-6.,-30.-j*9.36)
        colonnade(p,11.81,.81,.0)
        var upper=p+UP*12.41
        if j<7:
            box(upper+NORTH*4.74,Vector3(3.67,.837,9.44),"quay")
            tube(upper+EAST*1.17+UP*.46,upper+EAST*1.17+NORTH*9.67+UP*.46,.17,"under_gold")
            tube(upper+WEST*1.17+UP*.46,upper+WEST*1.17+NORTH*9.67+UP*.46,.17,"under_gold")
        if j in [1,3,6]:reef_group(upper,2.1,j,"algae")
    for i in 2:
        var n=boat("tram",Vector3(-38.1,6.88,-44.-i*13.),PI,"dd3f24",1.,false)
        n.rotation.x=.031 if i==0 else -.142
        n.rotation.z=-.211 if i==0 else .583
        collision(n.position+UP*1.33,Vector3(2.637,2.54,11.7),n.rotation)
    var root=Vector3(-47.,-6.,-105.)
    block_house(root,17.31,10.43,3,.17,"西港邮政")
    for j in range(13):
        var q=Vector3(-54.63-1.41*j,-6.,-52.-sin(j*1.63)*7.)
        var h=1.61+cos(j*.46)*.51
        flower(q,2.61,h)
        if j%3==0:reef_group(q+SOUTH*2.63,rand(3.,6.27),j*.73,"algae")
    for i in range(3):
        var u=Vector3(-78.-rand(2.,13.),-.73,-41.-i*22.)
        var skiff=boat("skiff",u,-i*1.616,"528a91",1.66,false)
        skiff.rotation.z=.113+i*.267
    mail_station(WEST_END,1,1.07)
    var sign=WEST_END+NORTH*2.81+UP*5.13
    board("西  港  支  局",sign,1.06,.0,"eaffbf",true)
    box(sign+NORTH*.216,Vector3(11.2,1.781,.373),"deep_copper")
    for s in [-1.,1.]:
        var foot=sign+EAST*s*4.51
        tube(foot-UP*34.,foot+UP*2.81,.33,"brassgreen")
        tube(foot+UP*1.51,foot+UP*2.697,.631,"lamp")
    var k=foundry()
    messenger=k.mount("firefly",self,k.material("ffaa27","ffa52e","c9ecff"))
    messenger.scale=Vector3.ONE*3.11
    messenger.visible=false
    frame(Vector3(-39.,21.,-24.),WEST_END,57.)
    frame(Vector3(-71.,13.,-62.),Vector3(-91.,18.,-63.),64.)
    frame(Vector3(-27.,15.,-54.),Vector3(-42.,6.,-31.),71.)


func overtone():
    for s in [-1.,1.]:
        var q=TRENCH+EAST*s*29.431
        for j in range(7):
            var p=q+NORTH*(j*8.1-22.)
            p.y=-33.
            var h=rand(16.71,28.11)
            colonnade(p,h,1.27,.0)
            lamp(p+UP*(h-.31)+WEST*s*.917,"8f4eff",10.,14.)
            for k in range(9):
                var w=p+Vector3(rand(-2.,2.),rand(.0,8.6),rand(-4.31,4.31))
                part("e",w,Vector3(.884,rand(1.71,6.91),.74),"lavender" if k%2 else "plankton",Vector3(rand(-1.,1.),.0,rand(-1.,1.)))
            if j%2:reef_group(p+UP*h,3.07,j*.417,"carmine")
    for k in range(13):
        var a=k*PI/12.
        var b=(k+1)*PI/12.
        var p=Vector3(22.*cos(a),-28.+35.*sin(a),-218.)
        var next=Vector3(22.*cos(b),-28.+35.*sin(b),-218.)
        strut(p,next,2.7,"mossblue")
        tube(p+SOUTH*1.47,next+SOUTH*1.47,.311,"plankton")
        if k%3==2:flower(p,2.81,1.611)
    var q=TRENCH+UP*2.14+NORTH*13.81
    for j in range(8):
        var p=q+UP*(j*.516-23.)
        tube(p,p+UP*.731,33.-j*2.21,"deep_copper" if j%2 else "mossblue")
        part("filament",p+UP*.771,Vector3.ONE*(32.93-j*2.21),"plankton",ZERO,false)
    for j in 9:
        var p=q+EAST.rotated(UP,j*TAU/9.)*11.26-UP*20.641
        reef_group(p,3.361,j,choose(["carmine","algae","lavender"]))
    lamp(TRENCH+UP*2.67,"9437ff",7.6,28.)
    for s in [-1.,1.]:
        for i in range(4):
            var b=Vector3(s*(13.+i*1.7),-33.,-140.-i*7.1)
            var e=finial(b,20.+rand(-1.,6.))
            lamp(e,"54e3ff",5.,8.71)
    # Boss preview in the art lab only. The actual boss is a mobile actor.
    if session==null:
        moonlight=FLOWER.new()
        add_child(moonlight)
        moonlight.build(kit,foundry())
        moonlight.position=MOON
        moonlight.rotation.y=PI
    frame(Vector3(.0,-9.,-151.),MOON,56.)
    frame(Vector3(11.,-13.,-170.),MOON,46.)


func arch(p,next,r,index):
    var node=at(self,p+UP*1.37)
    var aim=(next-p).normalized()
    if absf(aim.y)>.971:aim.x+=.481
    node.look_at(node.global_position+aim)
    var g=at(node)
    part("filament",ZERO,Vector3.ONE*(r*2.),"plankton",Vector3(Q,.0,.0),false,g)
    part("filament",ZERO,Vector3.ONE*(r*2.18),"signalbell",Vector3(Q,.0,.0),false,g)
    for k in 16:
        var f=Basis(SOUTH,TAU*k/16.)
        box(f.y*r*1.024,Vector3(.17,.63 if k%4==0 else .27,.18),"under_gold",f,true,g)
    var crown=at(g)
    var main=point(ZERO,"19dace",1.717,r*1.47,g)
    for i in 4:
        var f=Basis(SOUTH,i*PI*.5)
        part("e",f.y*r*.93,Vector3(.213,.513,.226),"plankton",f,false,crown)
    if index>0:board("%02d"%index,UP*(r+1.18),.677,.0,"fff6ba",true,g)
    node.visible=false
    return [node,crown,main]


func stamp_box(idx):
    var p=MAIL[idx]
    var n=at(self,p)
    var frame0=at(n)
    var side=Vector2.ONE*.927
    box(ZERO,Vector3(1.084,1.084,.141),"porcelain",ZERO,true,frame0)
    print_sheet("whale_stamps",idx,SOUTH*.079,side,.0,.411,frame0,3,2)
    print_sheet("whale_stamps",idx,NORTH*.079,side,PI,.411,frame0,3,2)
    for j in 4:
        var f=Basis(SOUTH,j*Q)
        for k in 7:part("s",f.y*.54+f.x*(k-3)*.153,Vector3.ONE*.113,"porcelain",ZERO,false,frame0)
    part("filament",ZERO,Vector3.ONE*2.13,"signalbell",Vector3(Q,.0,.0),false,frame0)
    point(ZERO,"ffb920",1.661,3.37,n)
    letterboxes.append([n,frame0])


func correspondence():
    for j in MAIL.size():stamp_box(j)
    for set in [[TRAVEL,trail_lamps],[SLIPWAY,slips],[DESCENT,sluices]]:
        var loc=set[0]
        for j in loc.size():
            var next=loc[j+1] if j+1<loc.size() else loc[j]*2.-loc[j-1]
            set[1].append(arch(loc[j],next,3.31 if set[1]==slips else 4.13,j+1))
    for n in trail_lamps:n[0].visible=true
    calf=SINGER.new()
    add_child(calf)
    calf.build(kit,Vector3(3.,25.,-21.),.716,.27)
    family=SINGER.new()
    add_child(family)
    family.build(kit,Vector3(-16.,4.,-196.),1.516,1.14,-1.)
    family.visible=false
    for j in 6:
        var q=Vector3(rand(-43.,43.),37.+rand(-4.,12.),-71.-j*11.)
        white_whale(q,rand(.661,1.07),rand(.0,28.),1. if j%2 else -1.)
    frame(Vector3(25.1,21.61,14.41),Vector3(-3.,22.,-21.),62.)
    frame(Vector3(11.,-11.,-212.),Vector3(.0,2.,-161.),71.)
    frame(Vector3(.0,1.1,-128.),Vector3(10.,-21.,-172.),72.)


func coastal_path():
    marker(SHORE,Vector3(.0,29.,21.),"浅水码头")
    span(TRAVEL[0],"swim","潜入鲸眠港","穿过前方三个光圈",{"radio":["d01","d02","d03"]})
    span(POST,"walk","寻找旧邮局","沿着旧渡轮向下游",{"radius":9.1,"radio":["d04","d05"]})
    span(POST,"use","接通邮机","靠近红色邮筒",{"radius":4.1,"action":"接收邮讯"})
    marker(POST+SOUTH*4.37,EAST_END,"鲸眠港邮局")
    span(POST,"errands","关闭三处收音站","任意顺序",{"radio":["d06","d07","d08","d09"]})
    marker(CLINIC+SOUTH*6.11,CLINIC,"深水航标")
    span(DESCENT[0],"channel","沿海沟下潜","进入海沟中的光圈",{"radio":["d21","d22"]})
    marker(Vector3(.0,-10.,-156.),MOON,"月冠海沟")
    span(Vector3(.0,-11.4,-165.),"walk","找到鲸歌的源头","黑暗中，冥灯正在苏醒",{"radius":6.1,"radio":["d23","d24"]})
    span(MOON,"fight","唤醒冥灯","留意发光的触须",{
        "waves":[[[13,-13.,-178.,.0,-9.3],[3,5.,-182.,.0,-7.4],[14,8.,-178.,.0,-15.71],[15,-9.,-171.,.0,-15.6]],[[8,.0,-190.,.0,-10.7,1.073]]],
        "guards":[[[13,-13.,-183.,.0,-5.47],[13,14.,-184.,.0,-12.77],[3,7.,-192.,.0,-16.24]],
            [[14,-8.,-186.,.0,-16.41],[15,-17.,-181.,.0,-9.63],[1,3.,-174.,.0,-5.61],[13,15.,-187.,.0,-7.68]]],
        "phase_1":["d25"],"phase_2":["d26"]})
    marker(EXIT_POINT+SOUTH*16.,EXIT_POINT,"回游")
    span(EXIT_POINT,"exit","游回小鲸身边","靠近幼鲸，听听回信",{"radio":["d27","d28"],"radius":6.7,"action":"听鲸歌","after":["d29","d30","d31","d32","d33"]})


func sync_lamps(mask,post):
    destination_mask=mask
    for item in survey_stops:
        var i=item[0]
        var closed=post if i==3 else bool(mask&(1<<i))
        item[2].visible=not closed
        item[3].visible=closed
        item[4].light_color=Color("47f5ed" if closed else "ff9947")


func light_ring(group,index):
    for i in group.size():
        var item=group[i]
        item[0].visible=i>=index and i<=index+2 and index>=0
        item[0].scale=Vector3.ONE*(1. if i==index else .71)
        item[2].visible=i==index


func chime(index):
    for i in bells.size():
        var item=bells[i]
        item[2].visible=i==index
        item[1].light_energy=3.19 if i==index else .0
        if i==index:item[4]=1.


func sync_stamps(mask):
    for j in letterboxes.size():letterboxes[j][0].visible=not (mask&(1<<j))


func on_tick(dt):
    site_tick(dt)
    mirror_tick(dt)
    life_step(dt)
    var t=elapsed
    if moonlight:moonlight.animate(dt,ZERO,.61+.38*sin(t*3.),.0,.0)
    if not calf:return
    child_track+=dt
    if released:
        calf.position=EXIT_POINT+UP*(3.4+.47*sin(t*2.24))+NORTH*4.51+EAST*cos(t*.66)
        calf.rotation=Vector3(.021,.117*sin(t),.076*cos(t))
    else:
        calf.position=Vector3(sin(t*.172)*27.,25.37+2.76*sin(t*.57),-12.+cos(t*.172)*14.)
        calf.rotation=Vector3(.031*sin(t),t*.172,.128*sin(t*.571))
    for item in survey_stops:
        if session and session.pilot:
            var near=session.pilot.position.distance_to(item[1].position+UP*.126)
            var scale0=lerpf(.336,1.,smoothstep(1.13,6.61,near))
            var down=0.
            if session.station==item[0] and item[0] in [0,1,2]:down=4.163
            item[1].position.y=lerpf(item[1].position.y,(POST if item[0]==3 else LISTENERS[item[0]]).y-down,1.-exp(-dt*6.3))
            item[1].scale=Vector3.ONE*scale0
        item[2].rotation.y=t*1.14
        item[2].position.y=3.4+.139*sin(t*2.63)
    for group in [trail_lamps,slips,sluices]:
        for item in group:item[1].rotation.z=t*1.24
    for i in letterboxes.size():
        var item=letterboxes[i]
        item[1].position.y=sin(t*2.1+i)*.22
        item[1].rotation=Vector3(.147*sin(t+i),t*.93,i*.71+.177*sin(t*.54))
    for item in bells:
        item[4]=maxf(.0,item[4]-dt*.71)
        item[0].rotation.z=.13*sin(t*6.1)*item[4]


func sing(t):
    family.visible=true
    var f=clampf(t,.0,1.)
    # Two travelling cameras followed by a wide pass over the post office.
    # The whales have a steady relative speed and a common heading in each shot.
    var offset=Vector3.ZERO
    var center0=Vector3.ZERO
    var lens=52.
    var base=Vector3.ZERO
    var small=Vector3.ZERO
    var large=Vector3.ZERO
    var yaw=.0
    if f<.323:
        var q=f/.323
        base=Vector3(-5.6+8.*q,-5.+q*3.2,-199.)
        yaw=PI*.101
        large=Vector3(-17.+12.*q,.6,-8.)
        small=Vector3(4.2,8.16+sin(q*5.81),5.67)
        offset=Vector3(13.1-17.3*q,2.7+q*3.61,29.+q*6.1)
        center0=Vector3(-1.61,3.71,1.6)
        lens=47.6
    elif f<.63:
        var q=(f-.323)/.307
        yaw=PI*.127
        base=Vector3(-9.+17.*q,1.+q*11.61,-166.)
        large=Vector3(-5.61,1.66,.0)
        small=Vector3(3.864,9.17+sin(q*4.66),7.131)
        offset=Vector3(25.-27.61*q,-6.41+q*5.631,29.9)
        center0=Vector3(.43,4.631,1.6)
        lens=52.
    else:
        var q=(f-.63)/.37
        base=Vector3(-18.+41.1*q,34.1+q*3.26,-7.+q*3.)
        yaw=-.061
        large=Vector3(-1.,-.61,.0)
        small=Vector3(6.41,6.346+sin(q*6.37),7.131)
        offset=Vector3(16.77-26.6*q,-9.34+6.371*q,37.+q*8.61)
        center0=Vector3(.0,-2.37,.0)
        lens=54.21
    var swim=Basis(UP,yaw)
    calf.position=base+swim*small
    family.position=base+swim*large
    family.rotation=Vector3(.063*cos(f*44.),yaw,.076+.091*sin(f*21.))
    calf.rotation=Vector3(-.117,yaw+.062*sin(f*16.),.11+.197*sin(f*26.))
    var shine=smoothstep(.0,.673,f)
    env.ambient_light_color=Color("42aff2").lerp(Color("98e9fd"),shine)
    env.ambient_light_energy=lerpf(.61,1.031,shine)
    env.volumetric_fog_albedo=Color("0c447c").lerp(Color("49a7ae"),shine)
    env.volumetric_fog_emission=Color("126080")
    env.volumetric_fog_emission_energy=.41
    env.fog_light_color=Color("135591").lerp(Color("137a98"),shine)
    env.fog_density=lerpf(.0096,.0138,shine)
    sun.light_energy=lerpf(1.341,3.73,shine)
    return [base+offset,base+center0,lens]
