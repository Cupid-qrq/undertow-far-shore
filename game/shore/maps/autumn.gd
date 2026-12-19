extends "res://shore/world/frontier.gd"
const JOINT=Vector3(.0,.0,.0)
var bell_posts=[]
var gold_branches=[]
var pagoda_clock=[]
var wheel_station=[]
var foliage=[]
var streamers=[]
var crown_mat


func plan():
    return ["morning","cliffs","steps","courtyard","shrine","maples","outpost"]


func morning():
    map_number=0
    var remote_star=pale_sun()
    remote_star.visible=false
    disk.visible=false
    climate="autumn"
    palette(["oak","grate","garden","clay","shale","soil","fir","petal","lime","tide"])
    atmosphere("lateautumn",Vector3(-.58,.37,-1.),"ffda9d",3.12,"dbdddc",.00261,.00161,.819,{"longitude":-.417,"height":.614,"stretch":1.647,"horizon":.69,"gain":1.03,"air":.117,"sun_gain":.416})
    env.ambient_light_color=Color("9bc2e2")
    env.ambient_light_sky_contribution=.41
    env.ambient_light_energy=1.142
    env.fog_height=-8.
    env.fog_height_density=.126
    env.volumetric_fog_albedo=Color("fbe3b9")
    env.volumetric_fog_ambient_inject=.361
    env.volumetric_fog_anisotropy=.46
    env.glow_bloom=.016
    env.adjustment_saturation=1.173
    sun.look_at(Vector3(.63,-.921,-.41))
    sun.light_specular=.078
    sun.light_volumetric_fog_energy=.36
    sun.shadow_bias=.029
    dye("court","pave","f1d7a3",1.31)
    dye("temple","oak","8b1e13",1.76)
    dye("henna","oak","ba3920",1.7)
    dye("lacwood","lacquer","b7240f",1.37)
    dye("laterite","clay","d0a377",1.29)
    dye("shade","oak","614033",1.41)
    dye("leafgold","petal","fd9b37",1.39)
    dye("incense","garden","d4913a",1.7)
    dye("bronze","zinc","7a6238",1.73)
    dye("pineink","tile","394952",1.37)
    kit.solid("lemon","ffab37",.73,.0,.116)
    kit.solid("maple","cf290d",.753,.0,.156)
    kit.solid("orangeleaf","f5580e",.68,.0,.149)
    mountain_shapes("8f9ba7","536d49")
    safe_sea=-5.7
    rendezvous.assign(BASE_POINTS)
    make_maples()
    props.leaf_colors.jac=Color("ff8125")
    props.leaf_colors.tree=Color("f78023")
    props.leaf_colors.shrub=Color("ffdc7c")
    approach=Vector3(.0,.0,19.74)


func cliffs():
    for j in 35:
        var d=EAST.rotated(UP,TAU*j/35.)
        var q=d*rand(68.,281.)-UP*94.
        var h=rand(87.,219.)*(.71+.33*sin(j*5.34))
        if d.z<-.81:h*=.67
        peak(q,h,h*rand(.103,.23),j)
    for j in range(11):
        var f=Basis(UP,j*TAU/11.+.2)
        var base=f.z*rand(39.,69.)
        base.y=rand(-14.,4.)
        var radius=rand(4.,8.)
        peak(base-UP*47.,47.1,radius*1.24,j)
        if j%2:
            box(base,Vector3(radius*1.62,2.,radius*1.62),"laterite",f)
            tower(base+UP,radius*.923,3+j%3,rand(-PI,PI),false)
        else:
            prop("jac",base-UP*2.1,rand(.884,1.07),rand(-PI,PI),-1,false,null,.28)
    for j in range(17):
        var u=TAU*j/17.
        var p=EAST.rotated(UP,u)*22.281-UP*24.
        prop("cliff",p,Vector3(1.26,2.896,1.31),u-1.7,-1,true,null,.49)


func steps():
    ground(ZERO,46.1,46.4,"laterite",8.)
    slabs(ZERO,Vector2(39.,42.183),Vector2i(11,13),"court",.031)
    for s in [-1.,1.]:
        for w in [-1.,1.]:
            for j in range(7):
                var v=Vector3((4.608+j*2.497)*s,.046,18.6*w)
                box(v,Vector3(2.49,.022,2.396),"incense",ZERO,false)
                for k in range(8):
                    var pos=v+Vector3(rand(-1.106,1.102),.026,rand(-.936,1.094))
                    part("r",pos,Vector3(.121,.018,.171),choose(["maple","orangeleaf","lemon"]),Vector3(.041,rand(-PI,PI),.061),false)
            var p=Vector3(17.437*s,.0,16.131*w)
            var base=p+UP*.172
            box(base,Vector3(4.016,.412,4.526),"salt")
            box(base+UP*.28,Vector3(3.661,.211,4.079),"soil")
            collision(base+UP*.147,Vector3(3.948,.607,4.322))
            prop("jac",p+UP*.343,.976 if s==w else .856,rand(-PI,PI),-1,true,null,.54)
            for j in range(12):
                part("maplegroup",p+Vector3(rand(-3.41,3.41),rand(4.,9.4),rand(-2.41,2.41)),Vector3.ONE*rand(.77,1.417),"leafA" if j%3 else "leafB",Vector3(0.,rand(-PI,PI),.0),true)
            collision(p+UP*2.788,Vector3(1.071,5.61,.959))
            for j in range(5):
                prop("shrub",p+Vector3(rand(-1.56,1.61),.487,rand(-1.617,1.596)),rand(.66,1.13),rand(-PI,PI))
            var screen=Vector3(7.04*s,.0,6.776*w)
            var f=Basis(UP,s*w*-.378)
            var center=screen+UP*.689
            solid(center,Vector3(3.066,1.343,1.262),"laterite",f.get_euler())
            box(center+UP*.641,Vector3(3.242,.167,1.429),"salt",f)
            box(center+UP*.402,Vector3(3.111,.101,1.327),"gold",f)
            for k in [-1.,1.]:
                var t=center+f.x*1.119*k+UP*.741
                censer(t,.61)
        var a=Vector3(-22.,.0,22.91*s)
        var b=Vector3(22.,.0,22.91*s)
        fence(a,b)
        var upper=Vector3(20.412*s,3.413,0.)
        ground(upper,5.87,9.19,"pineink")
        for j in [-1.,1.]:
            var start=upper+j*SOUTH*4.5
            var finish=Vector3(start.x,0.,j*12.754)
            slope(start,finish,5.473,"salt",.357,.187,"brass")
            tube(upper-UP*3.61+SOUTH*3.44*j,upper+SOUTH*3.44*j,.86,"temple")
        fence(upper+NORTH*4.316+EAST*2.546*s,upper+SOUTH*4.316+EAST*2.546*s)
        hook(upper+UP*2.917,upper+UP*.281)
        hook(Vector3(s*8.,7.69,-14.07),Vector3(s*7.,.36,-11.771))
    for n in [4.31,4.71,5.37,14.1]:
        bezel(UP*.082,n,"lacquer_red" if n>5. else "citrine",TAU,104,.113)
    for j in range(8):
        var f=Basis(UP,PI*j*.25)
        var direction=["震","艮","坎","乾","兑","坤","离","巽"][j]
        var spot=f.x*5.041+UP*.123
        var angle=Basis(UP,PI*j*.25-Q)*Basis(EAST,-Q)
        var heading=board(direction,spot,.414,angle.get_euler(),"662917")
        letter(heading,"village",.484,.559,"7e2112",.972,false)
        var q=f.x*3.471+UP*.061
        for t in range(3):
            if j&(1<<t):box(q+f.x*(t-1)*.241,Vector3(.137,.047,1.491),"lacquer_red",f)
            else:
                for k in [-1.,1.]:box(q+f.x*(t-1)*.241+f.z*.433*k,Vector3(.137,.047,.59),"lacquer_red",f)
    altar_disc(UP*.031,2.341,"pineink",false,.19)
    bezel(UP*.101,2.211,"gold",TAU,52,.08)


func fence(a,b):
    var count0=ceili(a.distance_to(b)/2.53)
    for j in count0+1:
        var c=a.lerp(b,j/float(count0))
        var upper=c+UP*1.39
        tube(c,upper,.233,"temple")
        tube(upper-UP*.171,upper+UP*.04,.31,"brass")
        part("s",upper+UP*.144,Vector3.ONE*.31,"citrine")
        box(c+UP*.101,Vector3(.467,.203,.467),"salt")
        if j%3==1:paper_lamp(upper+UP*.46,.814,1)
    strut(a+UP*1.094,b+UP*1.094,.177,"lacwood")
    strut(a+UP*.466,b+UP*.466,.127,"lacwood")
    perimeter(a,b,1.211)


func censer(p,sc=1.):
    var n=at(self,p)
    n.scale=Vector3.ONE*sc
    tube(ZERO,UP*.127,.981,"ink",n)
    tube(UP*.131,UP*.792,.521,"bronze",n)
    tube(UP*.776,UP*.896,.926,"brass",n)
    part("s",UP*1.11,Vector3(1.421,.87,1.421),"bronze",ZERO,true,n)
    tube(UP*1.281,UP*1.452,1.381,"verdant",n)
    part("o",UP*1.45,Vector3.ONE*1.41,"gold",ZERO,true,n)
    for j in range(6):
        var start=UP*1.341+Vector3(rand(-.24,.24),.0,rand(-.173,.21))
        var end=start+Vector3(rand(-.16,.16),rand(.54,.97),rand(-.09,.093))
        tube(start,end,.032,"living",n)
        part("s",end,Vector3.ONE*.049,"tail",ZERO,false,n)
    for s in [-1.,1.]:part("o",UP*1.341+EAST*.758*s,Vector3.ONE*.419,"gold",Vector3(Q,.0,.0),true,n)


func courtyard():
    for side in [-1.,1.]:
        for k in range(8):
            var p=Vector3(24.34*side,-1.81,(-3.5+k)*6.04)
            box(p+UP*.783,Vector3(4.571,2.122,6.131),"court")
            tube(p+UP*1.31,p+UP*8.88,.912,"henna")
            tube(p+UP*1.94,p+UP*2.633,1.17,"foundation")
            tube(p+UP*6.431,p+UP*6.686,.946,"gold")
            for j in [-1.,1.]:
                var v=p+EAST*2.491*j+UP*8.521
                box(v,Vector3(1.41,.49,6.04),"temple")
                strut(p+UP*6.84,v,.39,"lacwood")
            pitched(p+UP*8.664,6.16,7.187,Q,"pineink",.363,"temple",false)
            paper_lamp(p+UP*6.786+EAST*1.531*-side,1.571,k%3)
            if k%2==0:point(p+UP*6.02-EAST*side*1.31,"ff741d",3.213,5.114)
            if k>0:
                var a=p+UP*7.713
                silk(self,a,a+NORTH*6.04,.527,.973,.986,false,"e53913" if k%2 else "f08f4d")
    for s in [-1.,1.]:
        var p=Vector3(14.861*s,.0,-21.421)
        bell_lantern(p,5.6)
        var q=Vector3(6.177*s,.0,20.477)
        bell_lantern(q,4.3)
        var a=Vector3(-18.,13.7,s*17.461)
        var b=Vector3(18.,14.2,s*17.461)
        silk(self,a,b,.57,3.21,1.671,false,"fa3b14")
        for j in range(14):
            var t=(j+.5)/14.
            var u=a.lerp(b,t)-UP*(3.21*4.*t*(1.-t))
            tube(u,u-UP*.62,.039,"brass")
            paper_lamp(u-UP*1.101,1.17 if j%2 else 1.43,1)


func bell_lantern(p,h):
    box(p+UP*.296,Vector3(1.675,.591,1.675),"salt")
    tube(p+UP*.441,p+UP*h,.611,"bronze")
    collision(p+UP*h*.5,Vector3(.88,h,.88))
    box(p+UP*(h-.71),Vector3(1.211,.138,1.211),"citrine")
    box(p+UP*h,Vector3(1.214,1.379,1.214),"breath")
    for a in [-1.,1.]:
        for b in [-1.,1.]:
            box(p+UP*h+Vector3(.616*a,0.,.616*b),Vector3(.131,1.573,.131),"temple")
    pitched(p+UP*(h+.696),2.147,2.22,.0,"pineink",.51,"temple",false)
    point(p+UP*h,"ff8924",2.81,4.7)


func tower(p,width,n,yaw,large):
    var f=Basis(UP,yaw)
    var height=.0
    var w=width
    for j in range(n):
        var h=w*.319+1.6
        var origin=p+UP*height
        var center=origin+UP*h*.5
        box(center,Vector3(w*.888,h,w*.771),"temple",f)
        for side in range(4):
            var b=f*Basis(UP,side*Q)
            var q=center+b.z*w*(.443 if side%2 else .387)
            var cols=8 if large else 4
            for k in range(cols):
                var dx=(k+.5-cols*.5)*w*.721/cols
                var pos=q+b.x*dx
                box(pos,Vector3(w*.536/cols,h*.61,.157),"breath" if (k+j)%3 else "verdant",b,false)
                box(pos+b.z*.09,Vector3(.153,h*.669,.041),"temple",b,false)
                box(pos+b.z*.089,Vector3(w*.58/cols,.123,.046),"temple",b,false)
            for v in [-1.,1.]:
                var a=q+b.x*w*.386*v
                tube(a-UP*h*.47,a+UP*h*.554,w*.032,"lacwood")
                tube(a+UP*h*.273,a+UP*h*.326,w*.0371,"gold")
        var rim=origin+UP*h
        box(rim,Vector3(w*1.037,.43,w*.911),"lacwood",f)
        box(rim-UP*.551,Vector3(w*1.051,.17,w*.934),"citrine",f)
        var radial=w*.643
        for side in range(4):
            var b=f*Basis(UP,side*Q)
            for col in range(10):
                var dx=(col-4.5)*w*.117
                var v=absf(dx)/(.55*w)
                var rise=.17*w
                var a=rim+b.x*dx*.53+b.z*w*.234+UP*rise
                var end=rim+b.x*dx+b.z*radial+UP*(pow(v,3.)*.099*w)
                var midpoint=a.lerp(end,.48)-UP*.026*w
                var angle=atan2((end-a).x,(end-a).z)
                var tilt=asin(clampf((a.y-end.y)/a.distance_to(end),-1.,1.))
                var frame=Basis(UP,angle)*Basis(EAST,tilt)
                box(a.lerp(end,.5),Vector3(w*.168,.343,a.distance_to(end)+.321),"pineink",frame)
                line(a+UP*.199,end+UP*.211,.094,"bronze")
                box(end,Vector3(w*.171,.162,.321),"citrine",b)
                if col in [0,9]:
                    var tip=end+b.z*.881+UP*.511+b.x*signf(dx)*.619
                    tube(end,tip,.21,"gold")
                    if large:paper_lamp(tip-UP*.941,1.381,1)
        box(rim+UP*w*.151,Vector3(w*.661,.661,w*.643),"pineink",f)
        height+=h+w*.141
        w*=.807
    var crown=p+UP*height
    tube(crown,crown+UP*5.611,1.057,"brass",null,true,"taper")
    for j in range(5):
        var a=crown+UP*(1.31+.514*j)
        tube(a,a+UP*.121,1.631-j*.207,"gold")
    part("s",crown+UP*5.713,Vector3.ONE*.592,"aureate")


func shrine():
    tower(Vector3(.0,-4.,-49.),22.61,5,.0,true)
    tower(Vector3(.0,-3.1,43.),15.267,3,PI,true)
    for s in [-1.,1.]:tower(Vector3(s*33.,-1.3,-32.),10.07,3,-s*.55,false)
    var q=Vector3(.0,.0,-22.27)
    var top=portico(q,17.94,10.81,.0,1.039,"朱 弦 观")
    pitched(top+UP*2.06,25.813,6.761,.0,"pineink",.49,"temple",true)
    var n=at(self,top-UP*1.971)
    for j in range(10):
        var h=j*.377
        var r=2.02+.179*sin(j*.72)+.054*j
        tube(-UP*h,-UP*(h+.427),r,"bronze",n,true,"disc")
        if j%3==0:tube(-UP*h,-UP*(h+.117),r+.137,"gold",n,true,"disc")
    tube(-UP*3.877,-UP*4.176,3.031,"bronze",n)
    tube(-UP*4.178,-UP*4.281,3.1,"gold",n)
    tube(-UP*4.31,-UP*5.341,.11,"living",n)
    box(-UP*5.721,Vector3(.431,.721,.313),"lacquer_red",ZERO,true,n)
    bell_posts.append(n)
    bell_court()
    for k in range(6):
        var v=Vector3(-7.61+k*3.034,.0,24.7)
        bell_lantern(v,rand(4.11,7.31))
    fix_probe(UP*3.041,Vector3(45.,14.81,44.),false,.416)


func maples():
    for side in [-1.,1.]:
        for j in range(7):
            var q=Vector3((j-3)*7.71,-2.8,28.43*side)
            if j==3:continue
            tube(q,q+UP*6.41,.91,"fir",null,true,"taper")
            tube(q+UP*3.,q+UP*6.336,.417,"fir")
            prop("outcrop",q+UP*.47,Vector3(4.6,1.61,3.17),rand(-PI,PI))
            var n=at(self,q+UP*6.)
            var arms=9
            for k in arms:
                var d=Vector3(rand(-4.72,4.72),rand(.41,7.2),rand(-3.62,3.62))
                var b=UP*d.y*.47+d*.41
                tube(ZERO,b,.404,"fir",n)
                tube(b,d,.192,"fir",n)
                for l in range(4):
                    var pos=d+Vector3(rand(-1.164,1.164),rand(-.38,.38),rand(-1.153,1.153))
                    var f=Vector3(rand(-.25,.24),rand(-PI,PI),rand(-.25,.23))
                    part("maplegroup",pos,Vector3.ONE*rand(1.11,1.711),"leafA" if k%3!=2 else "leafB",f,l==0,n)


func make_maples():
    for j in 2:
        var a=ShaderMaterial.new()
        a.shader=preload("res://shore/shaders/maple.gdshader")
        a.set_shader_parameter("autumn",Color("aa1707") if j==0 else Color("de4612"))
        a.set_shader_parameter("sunlight",Color("fa530e") if j==0 else Color("ffbd16"))
        kit.palette["leafA" if j==0 else "leafB"]=a
    if kit.shapes.has("maplegroup"):return
    var patch=SurfaceTool.new()
    patch.begin(Mesh.PRIMITIVE_TRIANGLES)
    for j in 357:
        var axis=Basis(UP,rand(-PI,PI))*Basis(SOUTH,rand(-.949,.936))
        var v=Vector3(rand(-1.,1.),rand(-.444,.474),rand(-1.3,1.3)).limit_length(1.28)
        var normal=(UP*.827+v).normalized()
        var size=rand(.121,.306)
        var color0=Color(rand(.0,1.),rand(.0,1.),.0)
        for k in [0,2,1,0,3,2]:
            var h=[EAST*.81,NORTH, WEST*.73,SOUTH][k]
            patch.set_color(color0)
            patch.set_normal(normal)
            patch.add_vertex(v+axis*h*size)
    patch.index()
    kit.shapes["maplegroup"]=patch.commit()


func on_tick(dt):
    for n in bell_posts:n.rotation.z=.117*sin(elapsed*1.393)
    site_tick(dt)


func bell_court():
    # Two sides of a couplet face the avenue. The calligraphy is inlaid in
    # individually dressed beams, so every character follows the pillar.
    for s in [-1.,1.]:
        var words="一枕潮声归故里" if s>.0 else "半山秋叶寄来人"
        var p=Vector3(8.97*s,5.23,-21.38)
        box(p,Vector3(1.32,8.61,.213),"lacwood")
        box(p+SOUTH*.113,Vector3(1.112,8.356,.057),"pineink")
        for k in [-1.,1.]:
            box(p+EAST*.57*k+SOUTH*.15,Vector3(.035,8.21,.048),"gold")
            box(p+UP*4.1*k+SOUTH*.152,Vector3(1.16,.041,.041),"gold")
            for j in [-1.,1.]:
                part("r",p+UP*k*3.98+EAST*j*.431+SOUTH*.152,Vector3(.18,.18,.048),"gold",Vector3(0,0,.7854),false)
        for j in words.length():
            var ink=board(words[j],p+UP*(3.26-1.071*j)+SOUTH*.159,.76,.0,"ffdea2",true)
            letter(ink,"inked",.782,.963,"ffe2ac",1.01,false)
        imprint(p+UP*(-3.672)+SOUTH*.17,.0,.414)
        # Visitors have knotted red wishes underneath the two balconies.
        for j in range(7):
            var a=Vector3(s*20.196,3.261,-2.73+j*.926)
            var b=a-UP*(.47+.413*sin(j*3.72+s))
            tube(a,b,.023,"gold")
            var f=Basis(UP,-s*Q+sin(j)*.246)*Basis(SOUTH,.097*sin(j*5.6))
            var c=b-UP*.384
            box(c,Vector3(.313,.811,.046),"henna" if j%3 else "bronze",f)
            for side in [-1.,1.]:
                box(c+UP*.343*side+f.z*.027,Vector3(.249,.027,.015),"gold",f,false)
            for k in range(4):
                box(c+f.z*.031+f.x*.069+UP*(.194-.12*k),Vector3(.033,.083,.011),"living",f,false)
            if j in [1,4]:
                var name0=board("安" if j==4 else "归",c+f.z*.042,.139,f.get_euler(),"ffdda1",true)
                letter(name0,"village",.151,.229,"ffedaf",1.,false)
