extends "res://shore/world/frontier.gd"
const WATERROOF=preload("res://shaders/godwater.gdshader")
const LIMESTONE=preload("res://shore/shaders/reefstone.gdshader")
const SUNBEAM=preload("res://shore/shaders/well.gdshader")
var bell
var tide_schools=[]
var herring
var branch=[]
var fans=[]
var effervescence=[]
var wound=0.


func plan():
    return ["bluewater","floor_reef","canyon","temple","garden","migration","outpost"]


func bluewater():
    map_number=1
    climate="oceanfloor"
    palette(["tide","shore","soil","shale","shellstone","marble","pave","garden","grate","zinc","rust","mesh","plaster","tile","fir","cobbles"])
    for item in [["sea_sand","tide","f1cfb1",4.27],["chalkreef","shellstone","efa985",4.17],["mossblue","garden","90d8cb",3.14],["reef_floor","pave","e9f3d6",4.14],["oyster","marble","defff6",4.81]]:
        var stone=ShaderMaterial.new()
        stone.shader=LIMESTONE
        stone.set_shader_parameter("stone",kit.atlases[item[1]][0])
        stone.set_shader_parameter("relief",kit.atlases[item[1]][1])
        stone.set_shader_parameter("dye",Color(item[2]))
        stone.set_shader_parameter("metres",item[3])
        stone.set_shader_parameter("water",kit.noise)
        kit.palette[item[0]]=stone
    kit.solid("anemone","fa5463",.43,.16,.612)
    kit.solid("algae","038e83",.477,.186,.233)
    kit.solid("carmine","a32954",.47,.01,.457)
    kit.solid("lavender","b873ff",.437,.161,.71)
    kit.solid("plankton","76ffe4",.227,.164,2.977)
    kit.solid("shell","fff5e1",.63,.181,.396)
    kit.solid("sea_fan","ff8d3e",.354,.121,.593)
    kit.solid("halo_blue","39b9ff",.19,.14,2.711)
    kit.solid("under_gold","ebb855",.241,.653,.08)
    kit.solid("brassgreen","476153",.344,.482,.163)
    dye("deep_copper","zinc","136059",1.92)
    dye("bent","rust","925549",1.81)
    env.background_mode=Environment.BG_COLOR
    env.background_color=Color("09415f")
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=Color("72d4e5")
    env.ambient_light_energy=.66
    env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
    env.fog_light_color=Color("117898")
    env.fog_light_energy=.86
    env.fog_height=-8.
    env.fog_height_density=.138
    env.fog_sky_affect=.094
    env.glow_bloom=.046
    env.glow_intensity=.379
    env.ssao_radius=1.63
    env.ssao_intensity=2.317
    env.adjustment_saturation=1.134
    env.tonemap_exposure=1.02
    fog_density=.0153
    fog_vol=.0071
    env.volumetric_fog_albedo=Color("3b90a1")
    env.volumetric_fog_emission=Color("0c3651")
    env.volumetric_fog_length=86.
    env.volumetric_fog_anisotropy=.42
    env.volumetric_fog_emission_energy=.39
    sun.light_color=Color("8bdeff")
    sun.light_energy=2.526
    sun.look_at(Vector3(-.334,-1.,.423))
    sun.light_volumetric_fog_energy=.429
    sun.light_specular=.16
    key_light.light_color=Color("67e5ff")
    atmosphere_roof()
    safe_sea=-5.93
    rendezvous.assign(BASE_POINTS)
    approach=Vector3(.0,.0,17.137)


func atmosphere_roof():
    var surface=MeshInstance3D.new()
    surface.mesh=PlaneMesh.new()
    surface.mesh.size=Vector2(418.,418.)
    surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=ShaderMaterial.new()
    mat.shader=WATERROOF
    mat.set_shader_parameter("detail",kit.noise)
    surface.material_override=mat
    add_child(surface)
    surface.position.y=38.6
    for j in range(18):
        var n=MeshInstance3D.new()
        add_child(n)
        var sunbeam=ShaderMaterial.new()
        sunbeam.shader=SUNBEAM
        sunbeam.set_shader_parameter("seed",rand(0.,5.1))
        sunbeam.set_shader_parameter("cloud",kit.noise)
        sunbeam.set_shader_parameter("power",rand(.117,.219))
        sunbeam.set_shader_parameter("hue",Color("9beafe"))
        n.mesh=QuadMesh.new()
        n.mesh.size=Vector2(rand(4.17,18.3),43.16)
        n.position=Vector3(rand(-24.,22.),19.,rand(-34.,18.))
        n.rotation=Vector3(-.319,rand(-.58,.43),-.304)
        n.material_override=sunbeam
        n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        decor_cull.append([n,1])


func floor_reef():
    ground(Vector3(.0,-.316,.0),151.,151.,"sea_sand",2.)
    var body=StaticBody3D.new()
    add_child(body)
    var col=CollisionShape3D.new()
    var wheel=CylinderShape3D.new()
    wheel.radius=22.086
    wheel.height=.856
    col.shape=wheel
    body.add_child(col)
    col.position=Vector3(.0,-.428,.0)
    tube(-UP*.796,ZERO,44.17,"reef_floor",null,true,"disc")
    tube(-UP*.263,-UP*.091,44.447,"under_gold",null,true,"disc")
    for j in range(36):
        var frame0=Basis(UP,j*TAU/36.)
        var v=frame0.z
        for i in 4:
            var r=4.342+4.361*i
            line(v*r+UP*.042,v*(r+4.216)+UP*.042,.033,"deep_copper")
        var p=v*19.517+UP*.047
        box(p,Vector3(.334,.057,1.516 if j%3==0 else .52),"under_gold",frame0)
        if j%3==0:
            part("r",v*18.314+UP*.053,Vector3(.291,.064,.291),"plankton",frame0*Basis(UP,.785),false)
    for r in [4.24,8.65,13.,17.44,21.769]:
        bezel(UP*.046,r,"brassgreen",TAU,96,.124)
    bezel(UP*.09,4.65,"plankton",TAU,54,.078)
    bezel(UP*.09,4.437,"under_gold",TAU,54,.078)
    for s in [-1.,1.]:
        for k in [-1.,1.]:
            var q=Vector3(s*9.4,.0,k*8.933)
            var yaw=s*k*rand(.31,.964)
            var f=Basis(UP,yaw)
            bevel(q+UP*.582,Vector3(3.113,1.187,1.464),"chalkreef",f)
            box(q+UP*1.171,Vector3(3.18,.226,1.57),"mossblue",f)
            collision(q+UP*.644,Vector3(3.231,1.291,1.627),f.get_euler())
            for j in range(3):
                var pin=q+UP*1.241+f.x*(j-1)*.791
                flower(pin,.7+j*.14,.77)
            tiles(q+UP*.13,f,1.187)
            var b=Vector3(16.92*s,.0,k*12.78)
            colonnade(b,11.7 if k*s>0. else 6.24,1.16,1.43*s)
            hook(b+UP*6.34-EAST*1.267*s,b-EAST*2.24*s+UP*.814)
        for j in range(6):
            var q=Vector3(s*22.916,-.47,(j-3)*6.761)
            prop("outcrop",q,Vector3(1.487,1.21,1.141),rand(-PI,PI))
    hook(UP*11.+NORTH*12.,NORTH*11.+UP*.713)
    hook(UP*10.+SOUTH*14.,SOUTH*12.+UP*.716)


func tiles(p,f,sc):
    for j in range(4):
        var v=p+f.x*(j-1.5)*.77*sc
        for side in [-1.,1.]:
            part("r",v+f.z*side*.694*sc+UP*.404,Vector3(.316,.317,.091),"brassgreen",f*Basis(SOUTH,.785),false)
            part("r",v+f.z*side*.759*sc+UP*.404,Vector3(.122,.136,.069),"plankton",f*Basis(SOUTH,.785),false)


func colonnade(p,h,r,yaw):
    var f=Basis(UP,yaw)
    box(p+UP*.416,Vector3(2.663,.911,2.663)*r,"chalkreef",f)
    tube(p+UP*.561,p+UP*h,1.561*r,"oyster")
    tube(p+UP*.667,p+UP*1.614,2.277*r,"mossblue")
    for j in range(14):
        var u=EAST.rotated(UP,j*TAU/14.)*.763*r
        tube(p+UP*1.712+u,p+u+UP*(h-.66),.128*r,"chalkreef")
    for k in range(4):
        tube(p+UP*(h-.767+.261*k),p+UP*(h-.581+.261*k),r*(1.681+.31*k),"under_gold" if k==2 else "chalkreef")
    box(p+UP*(h+.43),Vector3(2.58,.46,2.58)*r,"mossblue",f)
    part("o",p+UP*(h*.66),Vector3.ONE*1.731*r,"plankton",ZERO,false)
    collision(p+UP*h*.5,Vector3(1.883,h,1.883)*r,f.get_euler())
    if r>=1.2:
        collision(p+UP*.703,Vector3(2.53,1.396,2.53)*r,f.get_euler())
    return p+UP*h


func canyon():
    for j in range(30):
        var f=Basis(UP,j*TAU/30.)
        var p=f.z*rand(44.,64.)-UP*8.71
        var h=rand(.69,2.863)
        prop("cliff",p,Vector3(rand(.693,2.071),h,1.236),j*TAU/30.,-1,j%3==1,null,.46)
        prop("bluff",p-UP*3.61-f.z*9.,Vector3(1.37,h*.761,1.1),j*TAU/30.,-1,false,null,.46)
    for j in 24:
        var f=Basis(UP,j*TAU/24.)
        var p=f.z*rand(27.314,34.91)
        if j in [11,12,13]:continue
        var v=p-f.z*3.
        if j%2==0:
            var h=rand(3.,13.)
            colonnade(p-UP*.641,h,rand(1.,1.5),j)
        var rocks=Vector3(rand(2.7,5.336),rand(1.,3.772),rand(3.6,6.13))
        prop("moss",v-UP*.81,rocks,rand(-PI,PI),j)
        prop("outcrop",v-UP*1.25+f.x*2.13,Vector3(3.21,3.83,4.79),rand(-PI,PI))
        perimeter(f.z*27.61-f.x*4.3,f.z*27.61+f.x*4.3,5.317)


func temple():
    var center=Vector3(.0,.0,-25.29)
    for s in [-1.,1.]:
        var q=center+EAST*10.1*s
        colonnade(q-UP*.41,17.131,1.816,0.)
        colonnade(q-NORTH*3.168,17.031,1.053,.0)
        strut(q+UP*13.61,center+UP*18.16,1.737,"chalkreef")
        strut(q+UP*13.784+SOUTH*.41,center+UP*18.811+SOUTH*.41,.296,"under_gold")
        var v=center+EAST*15.*s
        colonnade(v,16.76,1.367,.4*s)
        box(v+UP*16.911+EAST*1.4*s,Vector3(12.684,2.48,3.771),"mossblue",Vector3(.0,.0,s*.131))
        perimeter(q+EAST*s*11.,q+WEST*.3*s,3.774)
    box(center+UP*17.48,Vector3(28.41,1.611,4.1),"chalkreef")
    box(center+UP*18.51,Vector3(28.71,.526,4.386),"brassgreen")
    box(center+UP*16.681+SOUTH*2.476,Vector3(22.431,.173,.216),"plankton")
    perimeter(center-EAST*11.,center+EAST*11.,2.481)
    var lintel=center+UP*17.57+SOUTH*2.087
    box(lintel,Vector3(12.36,1.64,.316),"mossblue")
    var lettering=board("沉   钟   海   沟",lintel+SOUTH*.189,.87,.0,"b6faff",true)
    letter(lettering,"imprint",.996,8.441,"b9f8e6",1.26)
    for sign0 in [-1.,1.]:
        for k in 3:
            var q=lintel+EAST*(4.37+k*.536)*sign0+SOUTH*.211
            part("o",q,Vector3(.347,.087,.347),"plankton",Vector3(Q,.0,.0),false)
    drowned_chimes(center)
    bell=at(self,center+UP*16.263)
    part("o",-UP*.3,Vector3.ONE*3.311,"under_gold",Vector3(Q,.0,.0),true,bell)
    for k in range(17):
        var r=2.343+sqrt(k*.071)*2.743+pow(k*.061,4.)*2.046
        var a=-UP*(1.46+.433*k)
        var mat="deep_copper" if k%6!=4 else "under_gold"
        tube(a,a-UP*.486,r,mat,bell,true,"disc")
        if k in [2,8,12]:
            part("filament",a,Vector3.ONE*(r+.21),"plankton",ZERO,false,bell)
    tube(-UP*7.74,-UP*10.611,.286,"under_gold",bell)
    part("s",-UP*10.742,Vector3.ONE*1.772,"plankton",ZERO,false,bell)
    point(center+UP*7.172,"25f4ed",16.,14.713)
    for i in range(12):
        var p=Vector3(28.,.0,-28.+i*5.216)
        var e=p+UP*11.51
        colonnade(p,10.826,1.,i*.341)
        if i!=11:box(e+SOUTH*2.607,Vector3(2.411,1.443,5.526),"chalkreef")
    var wreck=at(self,Vector3(-30.8,-.939,3.316),Vector3(.113,.297,.422))
    var hull=foundry().mount("cutter",wreck,foundry().material("623623","ebb663","b6985c",.59,1.76))
    hull.scale=Vector3.ONE*.716
    box(Vector3(.0,3.461,-4.21),Vector3(6.911,3.184,8.31),"bent",ZERO,true,wreck)
    box(Vector3(.0,5.041,-4.21),Vector3(7.394,.367,8.68),"ink",ZERO,true,wreck)
    for j in 5:
        box(Vector3(3.48,4.141,-7.41+j*1.671),Vector3(.123,1.31,1.381),"ink",ZERO,true,wreck)
    tube(Vector3(.0,4.,-4.),Vector3(.0,15.,-4.),.387,"bent",wreck)
    for j in range(4):
        var u=Vector3(.0,8.+j*1.567,-4.)
        tube(u-EAST*(4.-j*.631),u+EAST*(4.-j*.631),.23,"brassgreen",wreck)
    for q in [Vector3(24.,1.71,-11.),Vector3(-25.,2.317,5.),Vector3(-22.,1.73,-14.)]:
        point(q,"da35aa" if q.x>0. else "ff6329",5.41,7.14)


func flower(p,sc,h):
    for j in 6:
        var d=Basis(UP,j*TAU/6.)
        var end=p+(d.x*rand(.123,.311)+UP*rand(.191,h))*sc
        tube(p,end,sc*.151,"carmine",null,false,"t")
        part("s",end,Vector3.ONE*sc*.199,"anemone",ZERO,false)
        part("s",end+UP*.071*sc,Vector3.ONE*sc*.112,"shell",ZERO,false)


func reef_group(p,sc,yaw,hue):
    var n=at(self,p,Vector3(.0,yaw,.0))
    var root=UP*.511*sc
    tube(ZERO,root,.137*sc,hue,n,false,"t")
    for j in range(6):
        var v=Vector3((j-2.5)*.411,rand(.614,1.461),rand(-.176,.163))*sc
        var point0=root
        for k in range(4):
            var d=(v*.186+UP*.097*sc)
            var tip=point0+d+Vector3(rand(-.061,.061),.0,rand(-.066,.066))*sc
            line(point0,tip,sc*(.114-k*.019),hue,n)
            var end=tip+Vector3(rand(-.247,.193),rand(.213,.466),.0)*sc
            line(tip,end,sc*.054,hue,n)
            part("s",end,Vector3.ONE*.085*sc,"sea_fan" if hue=="carmine" else "plankton",ZERO,false,n)
            point0=tip


func garden():
    for j in range(49):
        var a=(j+rand(-.5,.5))*TAU/49.
        var radius=rand(18.26,24.416)
        if absf(cos(a))<.62 and radius<20.61:continue
        var p=EAST.rotated(UP,a)*radius-UP*.21
        var scale0=rand(.437,1.896)
        if j%2:reef_group(p,scale0,a,choose(["carmine","lavender","algae"]))
        else:flower(p,scale0,1.39)
        for k in 6:
            var x=p+Vector3(rand(-1.48,1.5),.0,rand(-1.513,1.516))
            var f=Basis(UP,a)*Basis(SOUTH,rand(-.51,.51))
            var h=rand(.286,1.541)
            part("s",x+UP*h*.5,Vector3(.091,h,.317),choose(["algae","brassgreen","sea_fan"]),f,false)
        if j%4==1:
            arc_lamps.append([point(p+UP*1.14,"f65883",2.41,4.41),2.41,j])
            for k in range(9):
                var bubble=at(self,p)
                part("s",ZERO,Vector3.ONE*.123,"crystal",ZERO,false,bubble)
                part("s",UP*.05-EAST*.041,Vector3.ONE*.043,"plankton",ZERO,false,bubble)
                effervescence.append([bubble,p,rand(.0,11.),rand(1.13,2.776)])


func migration():
    white_whale(Vector3(.0,19.58,-8.97),1.116,2.13,1.)
    white_whale(Vector3(.0,24.673,10.481),.814,11.53,-1.)
    white_whale(Vector3(.0,16.94,23.3),.53,17.28,-1.)
    white_whale(Vector3(.0,24.,-28.),1.34,26.,1.)
    for j in range(9):
        var n=at(self)
        n.scale=Vector3.ONE*rand(.36,.81)
        for k in range(31):
            var v=Vector3(rand(-4.87,5.4),rand(-1.361,1.813),rand(-1.857,1.981))
            var sc=rand(.591,1.327)
            var h=choose(["oyster","algae","brassgreen","under_gold"])
            part("s",v,Vector3(.667,.204,.113)*sc,h,ZERO,false,n)
            part("e",v-EAST*.316*sc,Vector3(.162,.236,.038)*sc,h,Vector3(0.,0.,.737),false,n)
        tide_schools.append([n,j*.811,rand(12.6,33.6),rand(10.84,21.37),rand(.136,.291)])


func on_tick(dt):
    site_tick(dt)
    mirror_tick(dt)
    if bell:bell.rotation.z=.134*sin(elapsed*.879)
    for item in tide_schools:
        var u=item[1]+item[4]*elapsed
        item[0].position=Vector3(sin(u)*item[2],item[3]+sin(u*2.14),cos(u)*item[2])
        item[0].rotation=Vector3(.0,u,.09*cos(u*6.16))
    for item in effervescence:
        var t=fposmod(item[2]+elapsed*item[3],12.)
        item[0].position=item[1]+UP*t+Vector3(sin(t*2.67+item[2])*.271,.0,.16*cos(t*3.11))
        item[0].scale=Vector3.ONE*(.676+.436*item[3])*(1.-smoothstep(8.,12.,t))


func drowned_chimes(center):
    # Echoes from the submerged tide observatory. Bronze graduations
    # sit level with the old watermarks on the two original pylons.
    for s in [-1.,1.]:
        var x0=center+EAST*10.1*s+SOUTH*4.121
        var p=x0+UP*7.81
        box(p,Vector3(1.03,11.8,.159),"brassgreen")
        box(p+SOUTH*.093,Vector3(.866,11.62,.027),"deep_copper")
        for j in 32:
            var pt=p+UP*(j-15.5)*.352+SOUTH*.119
            var w=.459 if j%4==0 else .201
            box(pt-EAST*s*(.414-w*.5),Vector3(w,.046,.036),"plankton" if j%4==0 else "under_gold",ZERO,false)
            if j%4==0:
                letter(board(str(32-j),pt+EAST*s*.221,.221,.0,"b4eddc",true),"registry",.221,.357,"bcffe8",1.,false)
        for i in range(3):
            var b=center+EAST*(4.183+i*1.567)*s+UP*16.44+SOUTH*.41
            var drop=4.536+2.067*i+(.616 if s<.0 else .0)
            var tip=b-UP*drop
            tube(b,tip,.053,"under_gold")
            for t in 5:
                var v=b.lerp(tip,(t+.6)/5.)
                part("filament",v,Vector3.ONE*(.947-.096*t),"brassgreen",Vector3(Q,.0,.0),false)
                part("s",v,Vector3.ONE*.194,"plankton",ZERO,false)
            part("e",tip,Vector3(.497,1.143,.497),"plankton",ZERO,false)
            part("o",tip,Vector3.ONE*1.186,"under_gold",Vector3(Q,.0,.0),false)
    for i in 8:
        var f=Basis(UP,i*TAU/8.)
        var b=f.z*16.644+UP*.081
        var rot=(f*Basis(UP,PI)*Basis(EAST,-Q)).get_euler()
        var mark0=board(["S","SW","W","NW","N","NE","E","SE"][posmod(-i,8)],b,.618,rot,"ffe3a5",true)
        letter(mark0,"registry",.78,1.324,"e9bf73",.99,false)
