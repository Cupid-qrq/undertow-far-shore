extends "res://shore/world/metropolis.gd"

const DECK=3.637
const HELM=8.024
const HEADING=Vector3(0.,0.,-1.)
const HULL_LINE=[[-32.9,.16],[-32.5,.92],[-31.,2.541],[-29.,4.29],[-26.,5.93],[-23.,7.04],[-19.,7.61],[-9.,7.65],[15.,7.65],[22.6,7.65],[24.4,7.27],[25.63,6.31],[26.03,4.6]]
const POINTS={"dawn":"日出","haze":"落日","stars":"月夜"}
var roost=[]
var sea_front=[]
var lanterns=[]
var rotor
var helm_wheel
var skipper_record
var ripples
var route_pins=[]
var lamps=[]
var flags=[]
var fittings={}
var targets=[]
var day_index=1
var cruise_speed=5.931
var sight=0.
var tide_time=0.
var play_speed=.0
var bow_light
var hull_set
var records=[]
var wheel_time=.0
var deck_lights=[]
var locker_mesh
var vista_origin=[]
var bench_slot=[]
var cabin_samples=[]


func ship_paint():
    palette(["oak","cedar","zinc","rust","plaster","mesh","hide","grate","lacquer","marble","fir","shale"])
    dye("pine","oak","ce9551",1.36)
    dye("mohair","mesh","22505c",1.17)
    dye("copperwood","oak","713825",1.65)
    dye("cutterorange","plaster","ed5025",1.51)
    dye("seaweed","plaster","124e55",1.195)
    dye("rigging","cedar","143e44",1.29)
    dye("deckmat","grate","254d52",1.46)
    dye("hullwhite","plaster","f2e5cb",1.48)
    dye("leather","hide","b24d2e",1.71)
    dye("walnut","oak","5c3021",1.31)
    kit.solid("galv","36555a",.42,.54)
    kit.solid("hand","e9e3d3",.39,.51)
    kit.solid("dais","ffc064",.31,.41)
    kit.solid("print","fff3d0",.88,.01)
    kit.solid("watch","142c33",.34,.16)
    kit.solid("stripe","ffb43c",.42,.21)
    kit.solid("rubyglass","fc4627",.14,.12,2.61)
    kit.solid("jadeglass","3eede5",.38,.28,.68)
    kit.solid("brightletter","fff3d8",.46,.1,.57)
    sun_distance=123.
    mountain_shapes("6993a2","455847")
    fall_limit=.32


func day(period):
    day_index=period
    var twilight=period==2
    if period==0:
        var d=Vector3(-.65,.518,-.87)
        atmosphere("solstice",d,"ffdea4",3.34,"91c0d5",.00247,.00129,.832,{"longitude":-.601,"stretch":1.59,"height":.58,"gain":1.04,"sun_gain":.33,"wash":Vector3.ONE,"air":.168})
        env.ambient_light_color=Color("89add4")
        env.volumetric_fog_albedo=Color("f8dfca")
    elif period==1:
        var d=Vector3(.41,.277,-.81)
        atmosphere("terminus",d,"ffcc89",3.16,"e1bdae",.00221,.00146,.873,{"longitude":.31,"stretch":1.41,"height":.57,"gain":1.16,"sun_gain":.42,"wash":Vector3.ONE,"air":.113})
        env.ambient_light_color=Color("7495bf")
        env.volumetric_fog_albedo=Color("fbbaa9")
    else:
        var d=Vector3(.48,.52,-1.)
        atmosphere("midnight",d,"8cb4fa",.921,"405273",.00302,.0023,1.08,{"longitude":-.36,"stretch":1.48,"height":.598,"gain":.63,"sun_gain":.0,"wash":Vector3(.62,.88,1.12),"air":.05})
        env.ambient_light_color=Color("617baf")
        env.volumetric_fog_albedo=Color("435a87")
    env.ambient_light_sky_contribution=.412 if not twilight else .318
    env.ambient_light_energy=1.07 if not twilight else .62
    env.fog_height=-2.27
    env.fog_height_density=.214
    env.volumetric_fog_anisotropy=.482
    sun.light_specular=.184
    sun.light_volumetric_fog_energy=.166
    env.glow_intensity=.347
    env.glow_bloom=.023
    env.ssao_radius=.924
    env.ssao_power=2.33
    key_light.light_color=Color("ffcc91") if not twilight else Color("c0e4fe")
    for item in deck_lights:
        item[0].light_energy=item[1]*(.28 if not twilight else 1.07)


func sea(cruising=true):
    climate="gold"
    if not cruising:cruise_speed=.0
    day(day_index)
    env.volumetric_fog_length=136.
    ripples=add_water(Vector3(.0,.0,27.),Vector2(307.,376.),291,.781,1.08,1.13,{"wake_speed":cruise_speed})
    ocean(Vector3(.0,-1.21,-89.),Vector2(3400.,3400.),212,1.01)
    for j in 34:
        var u=rand(-PI,PI)
        var p=Vector3(sin(u),.0,cos(u))*rand(349.,612.)-UP*11.4
        var h=rand(29.,134.)
        peak(p,h,h*rand(.271,.57),j)
    for j in 16:
        var dir=-1. if j%2==0 else 1.
        var i=int(j*.5)
        var z=-432.+i*102.+rand(-37.,37.)
        var pos=Vector3(dir*rand(91.,182.),-2.21,z)
        var node=at(self,pos)
        var h=rand(24.,79.)
        for k in range(4):
            var v=Vector3(rand(-12.,12.),-1.31,rand(-24.,24.))
            part("butte"+str((j+k)%5),v,Vector3(rand(7.,18.),h*rand(.41,1.11),rand(8.,21.)),"rocky"+str(sector),Vector3(.0,rand(-PI,PI),.0),false,node)
        for k in 3:
            var q=Vector3(-dir*14.,-2.49,rand(-19.,19.))
            prop("outcrop",q,Vector3(11.,7.,13.),rand(-PI,PI),-1,false,node,.46)
        if i%3==1:
            var tower=Vector3(-dir*26.,1.28,15.31)
            tube(tower-UP*3.,tower+UP*5.,15.67,"galv",node,false,"taper")
            tube(tower+UP*4.,tower+UP*16.,4.47,"hullwhite",node,false)
            tube(tower+UP*10.,tower+UP*12.3,4.57,"orange",node,false)
            tube(tower+UP*15.91,tower+UP*16.71,6.1,"ink",node,false)
            tube(tower+UP*16.71,tower+UP*19.68,3.6,"lamp",node,false)
            tube(tower+UP*19.68,tower+UP*22.8,5.43,"orange",node,false,"taper")
        sea_front.append([node,z,1.,-2.31])
    for j in 7:
        var side=-1. if j%2 else 1.
        var n=at(self,Vector3(rand(45.,96.)*side,.0,-323.+j*126.))
        var m=foundry().material("d56129","36d9ca","cce4e3",.623,.81)
        var vessel=foundry().mount("egret",n,m)
        vessel.rotation.y=PI*.71+rand(-.061,.41)
        vessel.scale=Vector3.ONE*rand(.57,1.254)
        floaters.append([vessel,.0,j])
        sea_front.append([n,n.position.z,rand(.49,1.54),.0])
    for j in 18:
        var mesh=foundry().mount("gull",self,foundry().material("a04d20","27ffcc","f8f9f1",.76,.19))
        roost.append([mesh,mesh.find_child("wingL",true,false),mesh.find_child("wingR",true,false),rand(-PI,PI),rand(12.,41.),rand(7.,24.),rand(.144,.247)])
    for i in 11:
        var n=at(self,Vector3((-1. if i%2 else 1.)*rand(20.,37.),.0,i*71.-335.))
        var ball=at(n)
        tube(-UP*.87,UP*.777,1.76,"orange",ball,true,"disc")
        tube(UP*.19,UP*.36,1.79,"hand",ball)
        tube(UP*.73,UP*3.41,.31,"ink",ball)
        tube(UP*3.3,UP*3.61,.551,"ruby" if n.position.x<0. else "jade",ball,false)
        floaters.append([ball,.0,i*.381])
        sea_front.append([n,n.position.z,1.,.0])


func ship_light(p,hue,power,dist,parent=null):
    var l=point(p,hue,power,dist,parent)
    deck_lights.append([l,power])
    l.light_energy=power*(.28 if day_index!=2 else 1.07)
    return l


func tick_ocean(dt):
    var t=elapsed
    for item in sea_front:
        var n=item[0]
        var z=fposmod(item[1]+t*cruise_speed*item[2]+456.,902.)-456.
        n.position.z=z
        n.position.y=item[3]-smoothstep(344.,455.,absf(z))*132.
    for j in roost.size():
        var o=roost[j]
        var n=o[0]
        var a=t*o[6]+o[3]
        var v=sin(t*(6.47+.061*j)+j*.666)
        var beat=sin(t*.733+o[4])*.5+.5
        n.position=Vector3(sin(a)*o[4],o[5]+sin(a*1.37)*3.+.231*v,cos(a)*o[4]*1.47-8.)
        n.rotation=Vector3(.111*sin(1.37*a),a-PI*.5,.111+.153*beat)
        if o[1] and o[2]:
            o[1].rotation.z=-.166-v*.59*beat
            o[2].rotation.z=.166+v*.59*beat


func card_tex(tex,p,size,rotation,lit=.0,root=null,cell=0,cols=1,rows=1):
    var key0=[tex,lit,cell,cols,rows]
    if not posters.has(key0):
        var m=StandardMaterial3D.new()
        m.albedo_texture=load("res://shore/pictures/"+tex)
        m.roughness=.63
        m.uv1_scale=Vector3(.97/cols,.97/rows,1.)
        m.uv1_offset=Vector3((cell%cols+.015)/cols,(floori(float(cell)/cols)+.015)/rows,.0)
        m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
        if lit>.0:
            m.emission_enabled=true
            m.emission_texture=m.albedo_texture
            m.emission=Color.WHITE
            m.emission_energy_multiplier=lit
        posters[key0]=m
    var card=MeshInstance3D.new()
    card.mesh=QuadMesh.new()
    card.mesh.size=size
    card.material_override=posters[key0]
    card.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if root==null:root=self
    root.add_child(card)
    card.position=p
    card.rotation=rotation
    return card


func guard(a,b,span=1.79,hit=true,height=1.083,color="hand"):
    var n=maxi(1,ceili(a.distance_to(b)/span))
    for j in n+1:
        var foot=a.lerp(b,float(j)/n)
        tube(foot,foot+UP*height,.072,color)
        tube(foot,foot+UP*.084,.125,"galv")
    for j in [1.,.52,.198]:
        tube(a+UP*height*j,b+UP*height*j,.079 if j==1. else .048,color if j!=.198 else "galv")
    if hit:wall_proxy(a,b,height+.027)


func wall_proxy(a,b,h,width=.128):
    var d=b-a
    var axis=d.cross(UP).normalized()
    var uv=Basis(axis,axis.cross(d.normalized()),-d.normalized())
    collision((a+b)*.5+UP*h*.5,Vector3(width,h,d.length()+.096),uv.get_euler())


func stanchion(p,dir,hue,span):
    for j in [-1.,1.]:
        var q=p+dir*j*span*.35
        box(q+UP*.091,Vector3(.422,.183,.413),"galv")
        tube(q+UP*.12,q+UP*.621,.229,"rubber")
        tube(q+UP*.543,q+UP*.664,.346,hue)
        for s in 4:part("o",q+UP*(.21+.067*s),Vector3.ONE*.281,"brass")
    collision(p+UP*.312,Vector3(1.453,.645,.442))


func pennant(a,b,rise,shade="cutterorange",total=5):
    var low=a.lerp(b,.5)-UP*rise
    var q=a
    for j in 18:
        var f=(j+1.)/18.
        var p=a.lerp(b,f)-UP*(4.*rise*f*(1.-f))
        line(q,p,.026,"rubber")
        q=p
    for i in total:
        var f=(i+1.)/(total+1.)
        var p=a.lerp(b,f)-UP*(4.*rise*f*(1.-f))
        var hang=at(self,p)
        var h=[shade,"ivory","maroon","seaweed","stripe"][i%5]
        if h=="ivory":h="hand"
        box(-UP*.256,Vector3(.031,.506,.368),h,ZERO,true,hang)
        box(-UP*.263,Vector3(.036,.079,.371),"print",ZERO,false,hang)
        flags.append([hang,i*.72+rand(.0,.24)])


func cabinet(p,width,height,depth,yaw=.0,paint="seaweed"):
    var f=Basis(UP,yaw)
    box(p+UP*height*.5,Vector3(width,height,depth),paint,f)
    box(p+UP*.052,Vector3(width+.07,.112,depth+.049),"ink",f)
    box(p+UP*height,Vector3(width+.087,.097,depth+.13),"lacquer",f)
    var n=ceilf(width/.82)
    for j in int(n):
        var q=p+f.x*(j+.5-n*.5)*width/n+f.z*depth*.506
        box(q+UP*height*.51,Vector3(width/n-.063,height-.213,.041),"rigging" if paint=="seaweed" else "pine",f)
        box(q+UP*height*.743+f.z*.064,Vector3(.216,.043,.074),"brass",f)
    collision(p+UP*(height+.064)*.5,Vector3(width,height+.064,depth),f.get_euler())


func hatch(p,yaw,title,wide=2.48):
    var f=Basis(UP,yaw)
    for s in [-1.,1.]:
        var edge=p+f.x*(wide*.5+.063)*s
        box(edge+UP*1.517,Vector3(.189,3.16,.49),"galv",f)
        box(edge+UP*1.467+f.z*.26,Vector3(.052,2.97,.105),"stripe",f)
        box(edge+UP*1.416+f.z*.361,Vector3(.09,.261,.117),"ink",f)
        box(edge+UP*1.411+f.z*.419,Vector3(.061,.18,.041),"jade",f)
        for j in 5:
            part("c",edge+UP*(.18+j*.531)+f.x*.093*s+f.z*.26,Vector3.ONE*.073,"titanium",Vector3(Q,0.,0.))
    box(p+UP*3.09,Vector3(wide+.347,.273,.496),"galv",f)
    box(p+UP*3.522+f.z*.164,Vector3(wide+.146,.59,.18),"ink",f)
    board(title,p+UP*3.52+f.z*.267,.268,yaw,"fff3c4",true)
    box(p+UP*2.977,Vector3(wide*.66,.046,.293),"lamp",f)
    point(p+UP*2.863,"ffd390",1.24,3.14)
