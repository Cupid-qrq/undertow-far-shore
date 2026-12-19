extends "res://shore/world/orchard.gd"

# Moss Ark, the seed bank in a tidal basin. Coordinates are world-space.
# The lower 34 m radius ring floods when the two west/east pumps are restored.
const ROOTS=Vector3(.0,.0,-116.)
const LOW=4.32
const HIGH=15.31
const OUTER=34.
const INNER=23.
const LIFT=Vector3(.0,4.32,-93.)
const PUMPS=[Vector3(-33.53,4.32,-119.4),Vector3(33.53,4.32,-119.4)]
const WITCH=Vector3(.0,15.31,-210.)
var waterway
var trellis
var lift
var high_tide=.0
var basin
var spill
var rising=false
var terrace
var bridge
var keeper
var containers=[]
var pylons=[]
var bell=[]
var petals_at=[]
var valves=[]
var seed_ball
var base_tide=1.495
var flooded=false
var sections=[]
var offset_index=0
var pump_status=0
var branch_target=-1
var wave_at=0.
var valve_clock=0.


func plan():
    return ["outlook","cloche","arboretum","lower_deck","canopy","seal_main","verandah","arrival","seal_entry","seed_house","seal_vault","route_ark"]


func sample(x,z):
    var y=LOW
    if z>7.:y=10.08
    elif z> -8.:y=lerpf(LOW,10.08,(z+8.)/15.)
    if z< -165. or (flooded and z< -67.):y=HIGH
    return Vector3(x,y,z)


func outlook():
    rng.seed=491851
    canopy_light()
    fall_limit=-1.44
    for k in range(39):
        var a=Basis(UP,k*TAU/39.)
        var v=ROOTS+Vector3(rand(.0,11.),-37.,rand(-7.,8.))+a.z*rand(147.,236.)*Vector3(1.,1.,1.43)
        peak(v,rand(56.,184.),rand(21.,56.),k)
    for k in range(13):
        for s in [-1.,1.]:
            var q=Vector3(rand(82.,138.)*s,-9.,45.-k*26.)
            part("butte"+str(k%5),q,Vector3(28.1,rand(27.,98.),41.8),"rocky"+str(sector),Vector3(0.,rand(.0,PI),.0),false)
    ocean(Vector3(0.,-2.5,-121.),Vector2(681.,741.),164,.86)
    frame(Vector3(.1,11.68,19.),Vector3(.0,12.1,-36.))
    frame(Vector3(2.26,6.11,-13.),Vector3(-8.4,11.78,-39.4))
    frame(Vector3(-3.11,5.94,-34.7),Vector3(-24.2,9.76,-33.1))
    frame(Vector3(1.74,5.98,-56.61),Vector3(-.69,15.2,-79.36))
    frame(Vector3(.0,5.97,-69.81),ROOTS+UP*20.32,72.)
    frame(Vector3(4.6,6.,-81.37),ROOTS+UP*13.86,75.)
    frame(Vector3(-23.68,5.97,-89.32),ROOTS+UP*12.34,66.)
    frame(Vector3(-34.11,5.96,-110.31),Vector3(-31.,8.27,-128.11),62.)
    frame(Vector3(.08,6.,-91.86),ROOTS+UP*23.41,72.)
    frame(Vector3(5.1,19.,-89.),ROOTS+UP*24.76,67.)
    frame(Vector3(23.81,16.93,-112.31),Vector3(-11.,20.,-123.),68.)
    frame(Vector3(-20.36,17.,-127.1),Vector3(-.0,20.3,-155.))
    frame(Vector3(-3.,16.97,-143.),Vector3(.0,21.,-177.),64.)
    frame(Vector3(1.72,16.97,-164.8),Vector3(.0,23.,-203.81))
    frame(Vector3(7.6,16.96,-195.),Vector3(-5.,20.63,-217.74))
    frame(Vector3(-49.,39.7,-76.),Vector3(.0,20.,-111.),61.)
    frame(Vector3(82.,92.,20.),Vector3(.0,13.,-91.),57.)


func arc_at(a,d,h=.0):
    return ROOTS+Vector3(sin(a)*d,h,cos(a)*d)


func cloche():
    var count=36
    var rim=48.
    var drum=31.71
    var cap=38.
    for j in count:
        var angle=TAU*j/count
        var mid=angle+PI/count
        var next=angle+TAU/count
        var at_base=arc_at(angle,rim)
        var forward=Basis(UP,angle)
        pillar(at_base,drum,1.81)
        var up=arc_at(angle,rim,drum)
        var opposite=arc_at(next,rim,drum)
        var span=up.distance_to(opposite)
        var breach=j in [0,17,18,35]
        if not breach:
            bay_window(self,(up+opposite)*.5-UP*drum*.5,span,drum,"verdigris",Vector3(0.,mid,0.))
            var floor_pt=(up+opposite)*.5-UP*(drum-2.96)
            solid(floor_pt,Vector3(span+.23,7.5,1.56),"cutstone",Vector3(.0,mid,.0))
            for k in range(1,6):
                var q=up.lerp(opposite,k/6.)
                strut(q,q-UP*28.,.124 if k%2==0 else .078,"vires",self,false)
            for y in [6.73,12.91,21.49,30.79]:
                var a=up-UP*(drum-y)
                var b=opposite-UP*(drum-y)
                strut(a,b,.45 if y<20. else .274,"vires")
                line(a+UP*.27,b+UP*.27,.087,"auric")
                line(a-UP*.27,b-UP*.27,.071,"honey")
            if j%3==1:
                var q=(up+opposite)*.5-UP*(drum-10.61)
                rose_window(q-Basis(UP,mid).z*.32,6.85,j%4,mid+PI,.7)
                if j%2==1:point(q-Basis(UP,mid).z*3.1,"ffb952",5.34,11.4)
            if j in [5,14,23,32]:
                var u=ROOTS+(at_base-ROOTS)*.943
                prop("jac",u-UP*.91,rand(.65,.84),rand(.0,PI),-1,false,null,.42)
        for y in [drum,drum+1.21,drum-1.21]:
            strut(arc_at(angle,rim,y),arc_at(next,rim,y),.561,"vires")
            line(arc_at(angle,rim-.35,y),arc_at(next,rim-.35,y),.123,"auric")
        var prev=up
        for i in range(1,15):
            var f=i*Q/14.
            var r=rim*cos(f)
            var h=drum+cap*sin(f)
            var dest=arc_at(angle,r,h)
            var lateral=arc_at(next,r,h)
            var prev_lat=arc_at(next,rim*cos(f-Q/14.),drum+cap*sin(f-Q/14.))
            strut(prev,dest,.38 if j%2==0 else .217,"vires")
            if j%2==0:line(prev-UP*.27,dest-UP*.27,.077,"honey")
            if i<14:
                line(dest,lateral,.141 if i%3 else .309,"viridian")
            if i<13 and (j+i*3)%13 not in [3,4]:
                var dir=Basis(UP,mid)
                var center=(prev+prev_lat+dest+lateral)*.25
                var vertical=((dest+lateral)-(prev+prev_lat)).normalized()
                var horizontal=dir.x
                var pane=Basis(horizontal,vertical,horizontal.cross(vertical))
                box(center,Vector3((dest.distance_to(lateral)+prev.distance_to(prev_lat))*.499,prev.distance_to(dest),.039),
                    "verdigris",pane,false)
            prev=dest
        if j%2==1:
            thicket(up+UP*.76,opposite+UP*.76,2,rand(1.41,2.34))
        # Graceful cantilever ribs supporting the upper walking ring.
        var a=arc_at(angle,47.6,19.3)
        var b=arc_at(angle,38.6,24.33)
        var c=arc_at(angle,31.1,38.66)
        strut(a,b,.56,"vires")
        strut(b,c,.43,"vires")
        strut(b,up,.25,"gold")
    var crown=ROOTS+UP*(drum+cap)
    tube(crown-UP*1.73,crown+UP*.14,13.7,"vires",self,true,"disc")
    tube(crown-UP*1.94,crown-UP*1.73,13.9,"auric",self,true,"disc")
    part("s",crown+UP*2.,Vector3(11.41,8.71,11.41),"viridian")
    part("o",crown+UP*7.4,Vector3.ONE*5.74,"gold",Vector3(Q,.0,.0))
    tube(crown+UP*5.,crown+UP*11.73,.313,"brass")
    for side in [-1.,1.]:
        var q=ROOTS+SOUTH*side*48.
        var h=LOW if side>0 else HIGH
        var r=.0 if side>0 else PI
        arched(q+UP*h,15.84,13.19,r,null,"gold",true)
        var angle=Vector3(.0,r,.0)
        for s in [-1.,1.]:
            var block=q+EAST*s*5.891+UP*(h-.364)
            solid(block,Vector3(3.93,10.97,2.43),"wetfloor")
            box(block+UP*5.67,Vector3(4.08,.54,2.61),"auric")
            pillar(q+EAST*8.51*s+UP*(h-1.43)+SOUTH*side*1.83,15.11,1.29)
        box(q+UP*(h+7.61),Vector3(16.23,2.1,1.28),"vires",angle)
        for t in [-1.,1.]:
            box(q+UP*(h+7.61+t*1.06),Vector3(16.31,.09,1.46),"auric",angle)
        board("苔   庭" if side>0 else "种  子  库",q+UP*(h+7.61)+SOUTH*side*.681,1.26,r,"ffefaf",true)
        rose_window(q+UP*(h+18.9),9.83,0 if side>.0 else 3,r,.83)
        rose_window(q+UP*(h+18.9)-SOUTH*side*.52,9.83,2,r+PI,.839)


func arboretum():
    var p=ROOTS+UP*1.4
    plants.put("banyan",p,Vector3(.904,1.115,.904),.398)
    collision(p+UP*12.,Vector3(10.,26.,11.))
    waterway=at(self)
    basin=add_water(ROOTS+UP*base_tide,Vector2(96.1,96.11),146,.157,.7,.683,
        {"shallow":Color("229978"),"deep":Color("063537"),"spume":Color("e8edd1"),"clarity":.87,"freq":.782})
    for q in range(33):
        var a=TAU*q/33.
        var v=arc_at(a,rand(8.,14.81),1.34)
        var sc=rand(.81,1.63)
        prop("moss",v-UP*.51,sc*1.63,a,q%7,true,null,.73)
        leafbed(v,.94*sc,4,sc*1.09,false)
        if q%3!=0:lotuses(arc_at(a,rand(15.6,24.1),base_tide+.04),4.19,7,1.,waterway)
        if absf(sin(a))<.21:continue
        var u=arc_at(a,44.,1.43)
        prop("outcrop",u-UP*2.11,rand(1.69,3.47),a,-1,true,null,.61)
        leafbed(u+UP*.26,1.18,5,rand(1.51,2.76),false)
    for item in [[.414,6.61],[-1.2,9.12],[2.74,8.89],[-2.4,6.21],[1.92,6.41],[-.79,5.38]]:
        var a=item[0]
        var base=arc_at(a,42.,.11)
        cascade(base,item[1],rand(29.88,34.17),a+PI,.97)
        tube(base+UP*30.,base+UP*32.,item[1]+1.16,"viridian")
        box(base+UP*30.4,Vector3(item[1]*1.13,.81,3.38),"vires",Vector3(.0,a,.0))
        var c=Color(.377,.834,.913,.138)
        shaft(self,base+UP*31.,arc_at(a,34.,2.),6.7,3.42,c)
    for j in 6:
        var a=TAU*j/6.+.21
        var top=arc_at(a,22.,44.)
        shaft(self,top+WEST*13.,arc_at(a,19.,.0)+EAST*8.,7.66,5.14,Color(1.,.834,.52,.113))
    for k in range(14):
        var p2=arc_at(k*TAU/14.,10.,rand(5.,31.))
        point(p2,"8afe92" if k%2 else "ffc460",rand(2.,6.41),11.4)
        clouds(p2,Vector2(16.,9.31),"daffc6",.118,k*TAU/14.,.077)
    for i in 4:
        fish_group(ROOTS+UP*(3.71+i*1.71),.611+.234*i,"2fb780","56f2c8",17.+2.1*i,.671,1.26*i)


# A ring is a sequence of touching chord colliders, with the surface built from
# annular trapezoids. Their inner arc stays clear of the next storey's lift.
func ring_path(radius,h,width,tile,steps=48,missing=0):
    var mesh=SurfaceTool.new()
    mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
    var outer=radius+width*.5
    var inner=radius-width*.5
    var apothem=cos(PI/steps)
    for j in range(missing,steps-missing):
        var a=j*TAU/steps
        var b=(j+1)*TAU/steps
        var center=(b+a)*.5
        var f=Basis(UP,center)
        var q=arc_at(center,radius,h)
        var v=[arc_at(a,outer/apothem,h),arc_at(b,outer/apothem,h),arc_at(a,inner/apothem,h),arc_at(b,inner/apothem,h)]
        for i in [0,2,1,1,2,3]:
            mesh.set_normal(UP)
            mesh.set_uv(Vector2(v[i].x,v[i].z)*.23)
            mesh.add_vertex(v[i])
        collision(q-UP*.31,Vector3(outer*tan(PI/steps)*2.+.029,.62,width+.031),Vector3(0.,center,.0))
        box(q-UP*.57,Vector3(outer*tan(PI/steps)*2.+.024,.89,width),"vires",f)
        for s in [-1.,1.]:
            var d=(radius+s*(width*.5-.03))/apothem
            var p=arc_at(a,d,h)
            var e=arc_at(b,d,h)
            var leg=f.z*s
            strut(p-UP*.241,e-UP*.241,.566,"cutstone")
            strut(p-UP*.57,e-UP*.57,.194,"auric")
            strut(p+UP*.04,e+UP*.04,.113,"honey",self,false)
            line(p-leg*.62+UP*.016,e-leg*.62+UP*.016,.056,"auric")
            var skip=false
            if h==LOW:
                skip=(absf(sin(a))<.39 or absf(cos(a))<.37)
            else:skip=(absf(sin(a))<.28 or absf(cos(a))<.53)
            if not skip:
                for k in 3:
                    var u=p.lerp(e,k/3.)
                    tube(u,u+UP*.93,.112,"viridian")
                    tube(u+UP*.26,u+UP*.74,.088,"auric")
                    part("s",u+UP*.94,Vector3.ONE*.159,"honey")
                for y in [.23,.74,.93]:line(p+UP*y,e+UP*y,.068,"gold" if y>.8 else "vires")
                if j%3==1:
                    flowerlamp(p+UP*.97,.824)
                    if j%2:point(p+UP*1.58,"ffba64",1.14,3.7)
            if j%2==1:
                var u=p-UP*.21
                strut(u,u-UP*2.4-leg*1.5,.246,"vires")
            if j%4==2 and not skip:
                var top=p-leg*1.29
                pollen_bowl(top,.81)
        if j%3==1:
            tube(q-UP*24.,q-UP*.48,.76,"stem")
            tube(q-UP*2.7,q-UP*1.06,1.14,"gold")
            for s in [-1.,1.]:strut(q-UP*4.1,q+f.z*s*width*.41-UP*.71,.362,"vires")
    mesh.generate_tangents()
    var path=MeshInstance3D.new()
    path.mesh=mesh.commit()
    path.material_override=kit.palette[tile]
    add_child(path)


func pollen_bowl(p,scale0=1.):
    var n=at(self,p)
    n.scale=Vector3.ONE*scale0
    tube(-UP*.31,UP*.36,1.51,"mortar",n,true,"disc")
    tube(UP*.27,UP*.51,1.77,"cutstone",n,true,"disc")
    tube(UP*.431,UP*.52,1.84,"auric",n,true,"disc")
    tube(UP*.518,UP*.56,1.64,"soil",n,true,"disc")
    leafbed(p+UP*.557*scale0,.43*scale0,4,.642*scale0,false)
    collision(p+UP*.224*scale0,Vector3(1.24,.523,1.24)*scale0)


func lower_deck():
    ring_path(OUTER,LOW,11.32,"wetfloor")
    ground(Vector3(.0,LOW,-77.72),22.1,20.84,"mortar",1.36)
    ground(Vector3(.0,LOW+.013,-78.39),6.57,19.81,"balsa",.32)
    for s in [-1.,1.]:
        line(Vector3(s*3.3,LOW+.051,-68.),Vector3(s*3.3,LOW+.051,-87.8),.091,"gold")
        for i in range(4):
            var p=Vector3(s*9.42,LOW+.02,-71.9-i*4.41)
            if i!=2:
                pollen_bowl(p,1.03)
                herbarium(p,s,i)
            else:prop("bench",p,1.73,-s*Q)
        var q=Vector3(s*14.74,LOW,-84.)
        prop("case",q,1.53,.2,"01_")
        obstacle("crate",q+EAST*s*1.06,1.47,.0)
        var base=Vector3(s*33.6,LOW,-116.)
        ground(base-UP*.017,14.71,22.42,"mortar",.88)
        pump(PUMPS[1 if s>0 else 0],s)
        for i in range(3):
            var p=Vector3(s*39.16,LOW,-107.7-i*7.1)
            pollen_bowl(p,1.09)
    var dock=Vector3(.0,LOW,-150.17)
    ground(dock,16.3,10.43,"balsa",1.17)
    arched(dock+NORTH*3.83,11.3,8.1)
    rose_window(dock+NORTH*4.84+UP*4.36,6.33,1,.0,.71)
    solid(dock+NORTH*4.91+UP*2.1,Vector3(6.73,4.31,.48),"mortar")
    board("植物档案室",dock+NORTH*4.28+UP*1.136,.537,.0,"fff4ca",true)
    prop("table",dock+WEST*2.3,1.63,.43)
    trinket(dock+EAST*3.48,10,"tape")
    for i in range(4):
        var a=(i*2+1)*PI*.25
        var p=arc_at(a,OUTER,LOW)
        hook(p+UP*4.36,p)
    lift=at(self,LIFT)
    var carrier=StaticBody3D.new()
    lift.add_child(carrier)
    collision(-UP*.44,Vector3(14.18,.88,10.46),ZERO,carrier)
    box(-UP*.44,Vector3(14.18,.88,10.46),"mortar",ZERO,true,lift)
    for s in [-1.,1.]:
        box(EAST*s*6.97,Vector3(.341,.18,10.48),"auric",ZERO,true,lift)
        box(NORTH*s*5.13,Vector3(14.26,.134,.24),"auric",ZERO,true,lift)
        box(EAST*s*6.97-UP*.637,Vector3(.612,.55,10.16),"vial",ZERO,false,lift)
        box(NORTH*s*5.13-UP*.637,Vector3(14.26,.511,.381),"vires",ZERO,false,lift)
        for k in [-1.,1.]:
            var v=EAST*s*6.71+NORTH*k*4.73
            for i in range(3):
                var q=v+UP*i*.36
                tube(q-UP*.35,q+UP*.26,.671-i*.073,"vires",lift)
                tube(q+UP*.26,q+UP*.31,.711-i*.073,"honey",lift)
            flowerlamp(v+UP*.913,.941,lift)
            collision(v+UP*.686,Vector3(.613,1.37,.623),ZERO,carrier)
            tube(LIFT+v-UP*4.41,LIFT+v+UP*22.,.083,"brass")
            tube(LIFT+v+UP*15.,LIFT+v+UP*24.,.271,"jewel")
    for i in range(20):
        var b=Basis(UP,i*TAU/20.)
        var c=Basis(UP,(i+1)*TAU/20.)
        for r in [2.97,3.31]:
            strut(b.x*r+UP*.033,c.x*r+UP*.033,.087,"gold" if r>3. else "vial",lift,false)
        var a=b.x*2.57+UP*.046
        if i%2==0:box(a,Vector3(.51,.076,.22),"auric",b,false,lift)
    var lift_panel=console(LIFT+NORTH*2.1,.0,"03")
    lift_panel.reparent(lift,true)
    var shape=static_body.get_child(static_body.get_child_count()-1)
    shape.reparent(carrier,true)
    point(UP*3.41,"fde095",4.73,8.1,lift)
    for s in [-1.,1.]:
        point(LIFT+EAST*4.11*s+UP*6.13+SOUTH*3.31,"ffca84",4.46,10.63)
        point(LIFT+EAST*7.1*s+UP*1.41+SOUTH*4.3,"75cbd7",2.93,8.19)
        for j in range(3):
            var q=LIFT+EAST*(7.68+j*2.81)*s+UP*9.11+SOUTH*1.22
            tube(q,q+UP*1.48,.136,"viridian")
            tube(q,q+UP*.267,.647,"gold")
            tube(q-UP*.23,q,.614,"lamp")
    fix_probe(ROOTS+SOUTH*28.+UP*9.,Vector3(54.,17.,34.),false,.71)


func pump(p,s):
    var n=at(self,p,Vector3(.0,-s*.443,.0))
    box(UP*.276,Vector3(2.89,.556,1.74),"viridian",ZERO,true,n)
    tube(UP*.18,UP*1.65,.656,"vires",n)
    var wheel=at(n,UP*1.42+SOUTH*.42)
    part("o",ZERO,Vector3.ONE*1.62,"nectarine",Vector3(Q,.0,.0),true,wheel)
    for j in 6:
        var v=Basis(SOUTH,TAU*j/6.).x
        tube(ZERO,v*.743,.094,"auric",wheel)
        part("s",v*.72,Vector3.ONE*.153,"hotgold",ZERO,false,wheel)
    var badge=at(n,UP*1.416+SOUTH*.536)
    part("disc",ZERO,Vector3(.584,.188,.584),"honey",Vector3(Q,.0,.0),true,badge)
    board("东" if s>0 else "西",SOUTH*.12,.336,.0,"291c16",false,badge)
    var lamp=at(n,UP*2.48)
    part("s",ZERO,Vector3.ONE*.436,"nectar",ZERO,false,lamp)
    var done=at(n,UP*2.48)
    part("s",ZERO,Vector3.ONE*.436,"vial",ZERO,false,done)
    done.visible=false
    var lamp0=point(SOUTH*1.17,"ff8133",2.33,3.71,lamp)
    board("东  闸" if s>0 else "西  闸",UP*3.72,.611,.0,"ffda79",true,n)
    box(UP*3.72+NORTH*.17,Vector3(2.37,1.09,.299),"viridian",ZERO,true,n)
    for k in [-1,1]:
        var a=Vector3(1.11*k,.43,-.39)
        tube(a,a+UP*3.54,.113,"auric",n)
        tube(a,a+UP*.74,.433,"vires",n)
        tube(a,a-UP*7.,.33,"honey",n)
    collision(p+UP*.91,Vector3(2.476,1.91,1.471),n.rotation)
    valves.append({"p":p,"wheel":wheel,"dark":lamp,"lit":done,"value":0.,"goal":0.})


func canopy():
    ring_path(INNER,HIGH,7.21,"balsa",44,2)
    for s in [-1.,1.]:
        var p=Vector3(8.61*s,HIGH,-93.03)
        ground(p,3.09,6.71,"wetfloor",1.05)
        var u=Vector3(23.4*s,HIGH,-116.)
        ground(u-UP*.097,16.61,22.14,"mortar",1.21)
        for j in 6:
            var q=u+EAST*s*7.23+NORTH*(j-2.5)*3.89
            # The footings sit below the cantilever on the basin side.
            # Keep a full walking lane between both rims and each valve.
            var pier=q-EAST*s*3.61
            pillar(pier-UP*16.,15.73,1.116,null,true)
            pillar(q,10.,1.116,null,true)
            strut(pier-UP*4.31,q-UP*.71,.69,"viridian")
            strut(pier-UP*3.78,q-UP*.32,.16,"auric")
            if j%2:pollen_bowl(q-EAST*s*1.83,.76)
            if j<5:
                strut(q+UP*7.44,q+UP*7.44+NORTH*3.89,.166,"gold")
                thicket(q+UP*7.41,q+UP*7.41+NORTH*3.89,3,1.136)
        var other=u-EAST*s*7.36
        wall(other+NORTH*10.36,other+SOUTH*10.36,.883,.341,"vires","auric")
        for j in [-1.,1.]:
            var q=u+NORTH*j*6.73+EAST*s*3.57
            prop("bench",q,1.49,-Q*s)
            obstacle("crate",q+SOUTH*1.52,1.51,.3*s)
        if s>0.:
            trinket(u+NORTH*2.2+EAST*3.9,11,"radio")
        hook(u+SOUTH*1.76+UP*3.91,u)
        fix_probe(u+UP*3.21,Vector3(19.,9.,28.),false,.462)
    ground(ROOTS+NORTH*31.7+UP*(HIGH-.01),14.22,16.187,"wetfloor",1.23)
    ground(ROOTS+NORTH*48.63+UP*HIGH,8.16,17.96,"balsa",1.32)
    for s in [-1.,1.]:
        var p=arc_at(PI,30.,HIGH)+EAST*s*6.11
        pollen_bowl(p,.97)
        pollen_bowl(p+NORTH*6.01,.82)
        var a=arc_at(PI,40.,HIGH)+EAST*s*3.918
        group_rope(a,a+NORTH*17.34,2.1,1.19,"vires")
        line(a+UP*.06,a+NORTH*17.34+UP*.06,.136,"vial")
        for j in 5:pillar(a+NORTH*j*4.31-UP*16.,15.9,1.08)
    for j in 11:
        var a=TAU*j/11.+.33
        var q=arc_at(a,rand(13.,17.),rand(9.76,21.84))
        line(q,q+UP*14.,.044,"gold")
        flowerlamp(q,.963)
        if j%2:point(q+SOUTH*.58,"ffb840",2.54,6.7)
    hook(arc_at(PI,33.1,HIGH+4.53),arc_at(PI,35.1,HIGH))
    fix_probe(ROOTS+NORTH*26.+UP*19.,Vector3(37.,12.,21.),false,.62)


func verandah():
    # A daylit propagation hall entered through a narrow rose gallery.
    var c=Vector3(.0,LOW,-29.41)
    ground(c,50.2,42.89,"mortar",2.37)
    ground(c+UP*.028,18.21,42.81,"wetfloor",.273)
    ground(c+UP*.024,48.6,9.11,"balsa",.29)
    greenhouse(Vector3(.0,LOW,-8.),48.,42.82,13.41,9.73,6)
    for s in [-1.,1.]:
        var bed=c+EAST*15.8*s
        for t in [-1.,1.]:
            var pt=bed+SOUTH*10.74*t
            ground(pt,12.89,11.44,"topsoil",.631)
            for j in [-1.,1.]:
                line(pt+EAST*j*5.52+UP*.057+SOUTH*5.61,pt+EAST*j*5.52+UP*.057+NORTH*5.61,.116,"auric")
                line(pt+SOUTH*j*5.52+UP*.057+EAST*5.57,pt+SOUTH*j*5.52+UP*.057+WEST*5.57,.114,"vires")
                leafbed(pt+EAST*j*3.41,2.14,6,1.33,false)
            prop("tree",pt-UP*.21,rand(1.9,2.67),rand(.0,TAU),-1,true,null,.71)
            collision(pt+UP*2.72,Vector3(.9,5.41,.89))
            if t*s<0.:pollen_bowl(pt-EAST*s*6.8,1.26)
        var kiosk=c+EAST*s*21.77
        var f=Basis(UP,-s*Q)
        for a in [-1.,1.]:
            prop("bench",kiosk+NORTH*3.16*a,1.66,-s*Q)
            prop("pot",kiosk+NORTH*5.1*a,1.72,-s*Q)
        rose_window(kiosk+UP*6.44+EAST*s*.41,7.24,2 if s<0. else 1,-s*Q,.923)
        box(kiosk+UP*2.16+EAST*s*.41,Vector3(.56,4.41,7.3),"mortar")
        collision(kiosk+UP*4.41+EAST*s*.41,Vector3(.56,9.31,7.3))
        board("水 生 馆" if s<.0 else "票 务 处",kiosk+UP*2.03,.524,-s*Q,"fff397",true)
        prop("table",kiosk-EAST*s*1.29,1.59,.0)
        prop("tool",kiosk-EAST*s*1.16+UP*.92+NORTH*.4,.76,.0)
        if s<0.:trinket(kiosk-EAST*s*2.4,9,"tape")
        else:prop("tape",kiosk-EAST*s*2.66,1.41,.39)
        for j in 4:
            var p=c+EAST*s*7.36+NORTH*(j-1.5)*10.38
            if j==1 or j==2:
                pollen_bowl(p,1.12)
                prop("chair",p+SOUTH*1.96,.93,-s*Q)
            else:
                obstacle("crate",p,1.82,.112*s)
                prop("case",p+EAST*s*.641+NORTH,1.349,.03,"02_")
        for i in range(22):
            var q=c+NORTH*(i-10.5)*1.82+EAST*(4.86*s)
            box(q+UP*.041,Vector3(.116,.043,.841),"auric")
        shaft(self,bed+UP*20.,c+EAST*4.21*s,5.74,1.67,Color(1.,.91,.58,.163))
    var door=Vector3(.0,LOW,-50.52)
    arched(door,11.74,11.41,.0,null,"honey",true)
    gallery_gate(door,24.,16.,6.15)
    gallery_gate(Vector3(.0,LOW,-8.47),24.,15.,6.45,PI)
    ground(Vector3(.0,LOW,-59.28),13.,17.61,"wetfloor",1.32)
    greenhouse(Vector3(.0,LOW,-50.72),12.48,17.86,7.91,6.04,4,false)
    for side in [-1.,1.]:
        var base=Vector3(side*5.66,LOW,-50.68)
        group_rope(base,base+NORTH*17.36,1.4,1.09,"vires")
        strut(base+UP*.03,base+UP*.03+NORTH*17.36,.104,"auric")
        for j in 4:
            var p=base+NORTH*(j*4.33+2.)
            if j%2==0:pollen_bowl(p-EAST*.783*side,.83)
            else:prop("bench",p-EAST*.64*side,1.51,-side*Q)
            flowerlamp(p+UP*1.16,.881)
        var q=Vector3(25.*side,.34,-58.)
        for i in 6:prop("outcrop",q+EAST*i*6.2*side,2.91+rand(.0,1.32),rand(-PI,PI),-1,true,null,.54)
    for i in [[-3.1,-24.],[3.71,-35.]]:
        var u=Vector3(i[0],LOW+.057,i[1])
        obstacle("gen",u,1.43,.17)
        prop("card",u+WEST*.94,1.57,-.27)
        prop("barrel",u+NORTH*1.16,1.03,.04)
    fix_probe(c+UP*6.1,Vector3(48.,17.,44.),false,.65)


func gallery_gate(p,half,ht,gap,yaw=.0):
    var d=Basis(UP,yaw)
    for s in [-1.,1.]:
        var q=p+EAST*s*(half+gap)*.5
        var w=half-gap
        wall(q+WEST*w*.5,q+EAST*w*.5,3.2,.64,"cutstone","auric")
        collision(q+UP*ht*.5,Vector3(w,ht,.41))
        bay_window(self,q+UP*(ht+3.23)*.5,w,ht-3.23)
        for j in 7:
            var u=q+EAST*(w/6.)*(j-3.)
            strut(u+UP*3.,u+UP*ht,.196,"vires")
        for y in [6.2,9.67,ht]:
            box(q+UP*y,Vector3(w,.22,.38),"viridian")
        for j in 3:
            var a=q+d.z*.63+EAST*(j-1)*5.52
            leafbed(a+UP*2.31,.69,4,1.42,false)
            thicket(a+UP*ht,a+EAST*3.7+UP*ht,3,1.239)
        rose_window(q+UP*8.37+d.z*.47,6.21,1 if s>0 else 2,yaw,.767)
    box(p+UP*(ht-.41),Vector3(gap*2.,1.39,.678),"vires")
    thicket(p+UP*(ht-.5)-EAST*gap,p+UP*(ht-.5)+EAST*gap,9,1.63)


func arrival():
    var start=Vector3(.0,10.08,18.77)
    ground(start,37.6,24.11,"pave",2.32)
    ground(start+UP*.09+SOUTH*9.4,37.68,1.51,"auric",.66)
    var car=coach_set(self,Vector3(-23.11,10.36,33.63),Q,4,1.19,"185590")
    collision(Vector3(.0,12.11,33.61),Vector3(39.,4.96,6.11))
    for j in range(-7,8):
        var p=Vector3(j*17.,8.2,33.67)
        box(p,Vector3(17.,1.91,7.31),"cement")
        box(p-UP*6.,Vector3(2.64,10.31,4.21),"cutstone")
        for s in [-1.,1.]:
            box(p+SOUTH*2.21*s+UP*1.15,Vector3(17.,.61,.27),"iron")
    for s in [-1.,1.]:
        var a=start+EAST*s*6.23
        var b=Vector3(s*5.246,LOW,-8.)
        var t=Vector3(s*5.246,10.08,7.)
        for j in range(4):
            var q=a+NORTH*(j-1.5)*5.72
            pillar(q,6.29,1.031,null,true)
            strut(q+UP*4.,q+UP*6.31-EAST*2.27*s,.316,"gold")
            if j%2==0:
                prop("bench",q+EAST*1.91*s,1.937,-s*Q)
                prop("case",q+EAST*2.44*s+NORTH*2.1,1.33,.13,"01_")
            if j==1:prop("clock",q+UP*3.23-EAST*s*.42,2.1,-s*Q)
        leafbed(a+EAST*s*8.17,3.91,11,2.42)
        pollen_bowl(a+EAST*s*5.17,1.61)
        group_rope(t,b,1.73,1.29,"viridian")
        strut(t-UP*.31,b-UP*.31,.64,"mortar")
        strut(t+UP*.08,b+UP*.08,.13,"gold")
        for i in range(7):
            var k=t.lerp(b,i/6.)
            flowerlamp(k+UP*1.12,.76)
            tube(k-UP*12.,k,.641,"cutstone")
            if i%2:
                prop("tree",k+EAST*s*7.3-UP*5.51,3.301,rand(-PI,PI),-1,true,null,.61)
        var wallbase=start+EAST*17.6*s+SOUTH*10.14
        wall(wallbase,wallbase+NORTH*21.,1.05,.582,"vires","gold")
        for j in range(3):
            var u=Vector3(31.*s,-3.,25.-j*24.)
            prop("bluff",u,.714,rand(-PI,PI),-1,true,null,.65)
    slope(Vector3(.0,10.08,7.04),Vector3(.0,LOW,-8.03),10.59,"pave",.68,.166,"gold")
    arched(start+NORTH*10.41,12.43,8.64)
    box(start+UP*6.31,Vector3(15.91,.438,21.83),"viridian")
    for j in range(14):
        var p=start+UP*6.08+SOUTH*(j-6.5)*1.51
        box(p,Vector3(14.81,.281,.24),"gold")
        if j%3==0:box(p-UP*.13,Vector3(7.33,.061,.17),"neck",ZERO,false)
    var head=Vector3(.0,13.1,-6.7)
    box(head,Vector3(14.61,2.72,.86),"vires")
    for y in [-1.,1.]:
        box(head+UP*y*1.32,Vector3(14.77,.123,.98),"auric")
    var ark_name=board("苔 庭",head+SOUTH*.466+WEST*3.67,1.026,.0,"ffefac",true)
    letter(ark_name,"village",1.323,4.42,"ffe196",1.03)
    box(head+SOUTH*.457+WEST*.87,Vector3(.051,1.63,.048),"gold",ZERO,false)
    var seed_name=board("植 物 避 难 所",head+SOUTH*.46+EAST*2.568+UP*.313,.64,.0,"def7c6",true)
    letter(seed_name,"heritage",.638,5.74,"def7c6")
    board("V E R D A N T     A R K     /     0 4",head+SOUTH*.46+EAST*2.568-UP*.588,.184,.0,"fbe7ac",true,null,kit.MEDIUM)
    for s in [-1.,1.]:
        tube(head+EAST*6.61*s,head+EAST*6.61*s+UP*6.49,.146,"gold")
        prop("case",start+EAST*3.21*s+SOUTH*5.31,1.613,.1,"02_")
    point(start+UP*4.42,"ffdc9d",2.53,10.2)
    var water=add_water(Vector3(.0,.81,-6.41),Vector2(144.,111.),143,.379,.76,.87,{"deep":Color("144f41"),"shallow":Color("2c9d6e")})


func seed_house():
    # A long high scriptorium. A tower of seed drawers turned into a vault.
    var q=Vector3(.0,HIGH,-206.08)
    ground(q,45.05,67.23,"mortar",1.924)
    ground(q+UP*.026,19.61,67.19,"wetfloor",.31)
    greenhouse(Vector3(.0,HIGH,-172.53),44.,67.12,17.47,13.31,8)
    gallery_gate(Vector3(.0,HIGH,-172.73),22.,16.,5.63,PI)
    arched(Vector3(.0,HIGH,-172.81),11.43,9.61,.0,null,"gold",true)
    for s in [-1.,1.]:
        for j in range(7):
            var p=Vector3(s*17.,HIGH,-180.87-j*8.36)
            var f=Basis(UP,-Q*s)
            if j==3:
                rose_window(p+UP*6.83+EAST*4.23*s,9.7,0 if s<0 else 2,-s*Q,.718)
                pollen_bowl(p,1.46)
                continue
            bank(p,-s*Q,j)
            if j%2==0:
                var stool=p-EAST*4.96*s
                obstacle("crate",stool,1.58,.168*s)
                prop("tool",stool+NORTH*1.07,.78,.31)
                prop("case",stool+SOUTH*1.236,1.11,.2,"02_")
        for j in 4:
            var a=Vector3(8.42*s,HIGH,-182.-j*15.53)
            pollen_bowl(a,1.284)
            prop("bench",a+NORTH*3.31,1.57,-s*Q)
        for j in range(3):
            var u=Vector3(s*3.9,HIGH,-192.41-j*11.41)
            if (j%2==0)==(s>0):
                obstacle("gen",u,1.67,.13*s)
                prop("barrel",u+SOUTH*1.21,1.287,.21)
        shaft(self,q+EAST*14.48*s+UP*21.7,q+EAST*5.91*s+NORTH*7.,4.87,2.8,Color(1.,.863,.433,.197))
    var door=Vector3(.0,HIGH,-237.)
    solid(door+UP*10.1,Vector3(43.78,20.2,1.47),"cutstone")
    rose_window(door+UP*12.54+SOUTH*1.12,14.69,0,.0,.814)
    for j in [-1.,1.]:
        rose_window(door+UP*9.91+EAST*14.66*j+SOUTH*1.14,9.69,1 if j<0. else 3,.0,.73)
        pillar(door+EAST*8.67*j+SOUTH*2.16,21.31,1.67)
        prop("jac",door+EAST*j*13.73+SOUTH*5.41,.791,rand(-1.,1.),-1,false,null,.52)
        leafbed(door+EAST*9.89*j+SOUTH*6.6,2.87,9,1.73,false)
    arched(door+SOUTH*2.31,14.93,16.21)
    var base=door+SOUTH*8.06
    console(base,.0,"01")
    board("种子库    ·    通讯记录",base+UP*4.39,.737,.0,"fff6c1",true)
    box(base+UP*4.34+NORTH*.34,Vector3(10.11,1.81,.64),"vires")
    for s in [-1.,1.]:
        tube(base+EAST*s*4.4,base+EAST*s*4.4+UP*5.61,.236,"auric")
    capsule(base+UP*1.81+NORTH*3.81)
    fix_probe(q+UP*7.36,Vector3(37.61,17.21,53.14),false,.816)
    frame(Vector3(.0,16.97,-210.81),base+UP*5.31,61.)


func bank(p,yaw,number):
    var n=at(self,p,Vector3(.0,yaw,.0))
    box(UP*4.96,Vector3(7.64,10.14,2.51),"balsa",ZERO,true,n)
    for k in range(6):
        var y=.872+k*1.62
        for j in range(5):
            var a=Vector3((j-2)*1.461,y,1.341)
            box(a,Vector3(1.338,1.436,.19),"vires" if (j+k)%3 else "viridian",ZERO,true,n)
            box(a+SOUTH*.121+UP*.341,Vector3(.619,.289,.064),"gold",ZERO,true,n)
            box(a+SOUTH*.171+UP*.341,Vector3(.518,.181,.034),"pearl",ZERO,false,n)
            box(a+SOUTH*.19-UP*.137,Vector3(.592,.131,.136),"auric",ZERO,true,n)
        line(UP*(y-.746)+WEST*3.71+SOUTH*1.422,UP*(y-.746)+EAST*3.71+SOUTH*1.422,.051,"honey",n)
    for side in [-1.,1.]:
        var a=EAST*3.68*side+SOUTH*1.42
        tube(a,a+UP*11.,.28,"viridian",n)
        line(a+SOUTH*.161,a+UP*11.+SOUTH*.161,.056,"neck",n)
    box(UP*10.41,Vector3(7.62,1.12,2.97),"vires",ZERO,true,n)
    board("A   0%d"%(number+1),UP*10.417+SOUTH*1.52,.642,.0,"e2fff4",true,n,kit.BOLD)
    collision(p+UP*5.37,Vector3(7.77,10.76,2.92),n.rotation)
    var top=p+UP*11.
    var x=Basis(UP,yaw).x
    thicket(top-x*3.44,top+x*3.44,5,1.11)
    leafbed(top,1.26,3,1.73,false)


func capsule(p):
    var n=at(self,p)
    tube(-UP*2.4,-UP*.34,4.73,"viridian",n,true,"disc")
    tube(-UP*.61,-UP*.28,4.91,"gold",n,true,"disc")
    tube(-UP*.27,UP*.03,4.36,"vial",n,true,"disc")
    tube(ZERO,UP*5.33,4.14,"crystal",n,false,"disc")
    seed_ball=at(n,UP*2.31)
    plants.put("lotus",ZERO,2.31,.0,true,seed_ball)
    part("s",UP*.866,Vector3.ONE*.414,"nectar",ZERO,false,seed_ball)
    for j in range(6):
        var v=Basis(UP,j*TAU/6.).z*2.156
        tube(v,v+UP*5.53,.176,"auric",n)
        tube(v+UP*.52,v+UP*4.71,.186,"vires",n)
    tube(UP*5.31,UP*5.646,4.61,"viridian",n,true,"disc")
    part("o",UP*5.39,Vector3.ONE*5.61,"gold",ZERO,false,n)
    collision(p+UP*1.8,Vector3(3.94,7.2,3.97))
    point(p+UP*2.1+SOUTH*2.63,"8effae",4.61,8.47)


func seal_main():
    finish_section(-207.,-12.)


func seal_entry():
    finish_section(-105.,160.)


func seal_vault():
    finish_section(-480.,-109.)


func finish_section(zmin,zmax):
    flush()
    props.flush()
    plants.flush()
    var set0=[]
    for i in range(offset_index,get_child_count()):
        var n=get_child(i)
        if n is MeshInstance3D or n is MultiMeshInstance3D or n is Label3D:
            var mat=n.material_override if not n is Label3D else null
            if mat==sky_mat:continue
            # Let the canopy silhouette and the sky remain visible from the train.
            if zmin== -207. and n is MultiMeshInstance3D and n.multimesh.get_aabb().size.y>28.:continue
            if n in currents:continue
            if n.visible:set0.append(n)
    offset_index=get_child_count()
    sections.append({"set":set0,"low":zmin,"high":zmax,"last":true})


func route_ark():
    marker(Vector3(.0,10.41,19.),Vector3(.0,8.1,-36.),"苔庭车站")
    span(sample(.0,-19.6),"walk","在苔庭下车","穿过正门，进入植物避难所",{"radius":4.12,"radio":["a01","a02","a03"]})
    span(sample(.0,-28.),"fight","保护育苗馆","白色水母会为附近的机体修复装甲",{"waves":[
        [[0,-2.4,-25.],[9,3.7,-28.,3.72],[2,-5.,-32.41],[3,5.11,-37.,5.14],[9,-2.,-35.,4.24]],
        [[4,4.3,-39.,6.41],[5,1.6,-34.2],[1,-4.6,-36.,5.3],[1,7.41,-23.,4.2],[0,-2.,-31.],[9,9.,-32.,4.3]]
    ]})
    marker(Vector3(.0,LOW+.46,-35.),Vector3(.0,10.,-61.),"榕树环廊")
    span(sample(.0,-76.7),"walk","沿连廊进入水生馆","穿过苔庭拱门    ·    水闸在东西两翼",{"radius":4.3,"radio":["a04","a05"],"via":[sample(.0,-50.),sample(.0,-66.)]})
    span(sample(.0,-81.3),"fight","接近浮台","使用上方锚环迂回    ·    可用 T 呼叫急救",{"waves":[
        [[2,-7.2,-78.],[3,4.93,-85.,5.3],[2,9.16,-79.4],[1,-11.,-83.,4.83],[9,-.48,-90.,5.73]],
        [[1,13.22,-84.,5.36],[4,9.67,-89.,7.54],[5,-12.4,-85.],[0,4.,-81.86],[0,-4.72,-81.16]]
    ]})
    marker(Vector3(.0,LOW+.38,-81.),ROOTS+UP*14.,"双生闸")
    span(sample(.0,-86.11),"sluice","开启两岸水闸","沿下层环廊行走，转动东西两侧闸轮",{"radio":["a06","a07"],"flag":"flow","stops":PUMPS,"labels":["西闸","东闸"]})
    span(LIFT+NORTH*2.1,"use","返回中央浮台","顺着环廊回到入口    ·    在金色圆环内启动浮台",{"action":"开启潮汐泵","radius":2.77,"radio":["a10"],"ring":OUTER,"flag":"launch"})
    span(ROOTS+UP*25.,"reel","随潮水上升","",{"duration":8.74,"radio":["a11","a12"],"flag":"float"})
    marker(Vector3(.0,HIGH+.43,-92.31),Vector3(-13.7,17.,-95.),"树冠上层")
    span(Vector3(.0,HIGH,-142.17),"walk","绕过古榕树","沿任一侧木廊抵达对面    ·    或利用金色锚环",{"radio":["a13"],"ring":INNER,"radius":5.63})
    span(Vector3(.0,HIGH,-145.21),"fight","掩护灯仔过桥","使用空中锚环靠近高处的机体",{"waves":[
        [[1,7.,-151.,4.61],[2,-2.7,-148.],[9,2.,-153.,4.63],[4,-13.,-139.,6.24],[1,12.,-139.,6.33]],
        [[5,1.,-151.],[1,-8.,-146.,4.16],[9,-5.,-137.,5.14],[9,6.43,-147.,5.31],[0,1.6,-154.]]
    ]})
    marker(Vector3(.0,HIGH+.414,-148.69),Vector3(.0,19.76,-173.),"种子库")
    span(Vector3(.0,HIGH,-189.36),"walk","查找撤离名册","通过北侧吊桥，抵达种子库",{"radio":["a14","a15"],"via":[Vector3(.0,HIGH,-164.),Vector3(.0,HIGH,-176.)],"radius":4.96})
    span(Vector3(.0,HIGH,-204.),"fight","解除档案封锁","注意两旁的机群    ·    逆潮可连锁传导能量",{"waves":[
        [[5,3.51,-197.],[3,-7.1,-201.,6.14],[0,-2.,-195.],[2,-4.42,-203.],[1,10.,-207.,4.41]],
        [[3,2.,-216.,6.1],[4,-6.,-217.,6.2],[1,5.,-211.,4.61],[5,-3.,-209.],[9,1.,-202.,3.41]],
        [[5,-6.3,-219.],[0,2.3,-216.],[2,9.,-221.],[4,1.9,-227.,7.],[9,-1.,-210.,5.7],[9,-7.,-213.,4.1]]
    ]})
    marker(Vector3(.0,HIGH+.43,-211.),Vector3(.0,19.1,-229.),"第一份登记")
    span(Vector3(.0,HIGH,-228.94),"use","调阅守护人签名","查看核心休眠舱前的通讯记录",{"action":"读取记录","radius":2.98,"radio":["a16"]})
    span(Vector3(.0,HIGH,-229.14),"exit","前往凝海天文台","将种子的遗传档案送往山顶    ·    等待通讯完成",{"action":"搭乘升降机","radius":3.31,"radio":["a17","a18","a19"],"hold":8.1})


func control(id,active,instant=false):
    var g=valves[id]
    g.dark.visible=not active
    g.lit.visible=active
    g.goal=1. if active else .0
    if instant:g.value=g.goal


func reset_tide(f):
    high_tide=f
    basin.position.y=base_tide+(HIGH-LOW)*f
    waterway.position.y=(HIGH-LOW)*f
    lift.position.y=LOW+(HIGH-LOW)*f
    for j in shoal.size():shoal[j][1].y=3.71+j*1.71+(HIGH-LOW)*f
    flooded=f>.92
    if flooded:fall_limit=HIGH-3.44
    else:fall_limit=.031


func restart_scene(flags):
    for id in valves.size():control(id,flags.has("flow"),true)
    reset_tide(1. if flags.has("float") else .0)


func reveal(what):
    if what=="float":
        reset_tide(1.)
        var start=LIFT+UP*(HIGH-LOW+.36)+SOUTH*1.29
        session.pilot.position=start
        session.pilot.fall_safe=start
        session.pilot.aim_at(Vector3(-14.,17.1,-98.1))
        session.pilot.rotation.y=session.pilot.yaw
        session.pilot.aim_camera(.016)


func ring_direction(from,to,r):
    var a=from-ROOTS
    var b=to-ROOTS
    var theta=atan2(a.x,a.z)
    var goal=atan2(b.x,b.z)
    var delta=wrapf(goal-theta,-PI,PI)
    if absf(delta)<.38:
        if (a*FLAT).length()>r-3.5 and (b*FLAT).length()<r-7.1 and absf(a.x)>4.31:
            return arc_at(goal,r,to.y)
        return to
    # Keep a tangential component when recovering from the inside edge.
    # A radial-only waypoint used to alternate across the turn threshold.
    var width=(a*FLAT).length()
    var lead=lerpf(.12,.34,smoothstep(r-7.3,r-.45,width))
    var radius=r
    # Round the inside of the two pump consoles on the return leg.
    if r==OUTER and a.x*b.x<=5. and absf(a.z)<17. and width<r+1.12:
        radius-=2.77*(1.-smoothstep(7.,17.,absf(a.z)))
    return arc_at(theta+sign(delta)*minf(lead,absf(delta)),radius,to.y)


func screenplay(task,t):
    var f=smoothstep(.0,task.duration-.88,t)
    reset_tide(f)
    var a=Vector3(2.1,7.9,-88.1).lerp(Vector3(7.53,19.8,-90.63),f)
    var b=ROOTS+UP*(13.+16.6*f)
    return [a,b,68.3-13.33*f]


func depart(t,pilot):
    var f=smoothstep(.0,2.7,t)
    pilot.camera.global_position=Vector3(.0,HIGH+2.11,-225.34).lerp(Vector3(-1.4,HIGH+6.71,-228.),f)
    pilot.camera.look_at(Vector3(.0,HIGH+5.,-232.73))


func on_tick(dt):
    var cam=get_viewport().get_camera_3d()
    if cam:
        for region in sections:
            var z=cam.global_position.z
            var show_section=cam.global_position.y>30. or z>=region.low and z<=region.high
            if show_section!=region.last:
                for obj in region.set:obj.visible=show_section
                region.last=show_section
    for g in valves:
        g.value=move_toward(g.value,g.goal,dt*.893)
        g.wheel.rotation.z=smoothstep(.0,1.,g.value)*TAU*1.54
    city_tick(dt)
    springtime+=dt
    seed_ball.rotation.y=springtime*.46
    seed_ball.position.y=2.31+.17*sin(springtime*1.23)


func herbarium(p,s,i):
    var names0=["小叶榕","白玉兰","蕨","山茶"] if s<.0 else ["红豆杉","银杏","荷","海桐"]
    var r=-s*Q
    var f=Basis(UP,r)
    var stem=p+f.z*.607
    var anchor=stem+UP*.558+f.z*1.131
    tube(stem+UP*.377,anchor,.036,"auric")
    tube(anchor-UP*.557,anchor,.04,"auric")
    tube(anchor-UP*.557,anchor-UP*.491,.324,"auric")
    var bp=anchor+f.z*.051
    box(bp,Vector3(.992,.392,.066),"auric",f)
    box(bp+f.z*.034,Vector3(.948,.351,.017),"vires",f,false)
    var line1=board(names0[i],bp+f.z*.047+UP*.056,.107,r,"f7ecb4",true)
    letter(line1,"heritage",.136,.751,"ffecc2",.987,false)
    var tag0="F L O R A    /    %s 0%d"%["A" if s<0. else "B",i+1]
    letter(board(tag0,bp+f.z*.047-UP*.103,.054,r,"82cfab",true),"screen",.051,.754,"9ae2b7",1.,false)
