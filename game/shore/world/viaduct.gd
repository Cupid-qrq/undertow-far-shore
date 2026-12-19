extends "res://shore/world/metropolis.gd"

# Work in the moving reference frame of a three-lane causeway. The world is
# partitioned in wrapped sections, so the view never accumulates float drift.
const SEA_Y=-37.5
const RAIL_X=10.8
const FORM=preload("res://shore/crew/bestiary.gd")
var mileage=.0
var speed=31.6
var zones=[]
var sets=[]
var gusts=[]
var bluffs=[]
var signals=[]
var express=[]
var shore_waves
var route_clock=.0
var dragon
var approach=.0
var pass_time=.0
var offshore=[]
var whitecaps=[]
var code_lights=[]
var headlamps=[]
var borders=[]


func sun_break():
    city_palette()
    mountain_shapes("7b6780","66816c")
    atmosphere("terminus",Vector3(-.53,.247,-1.),"ffbf84",3.37,"a37e94",.00244,.00091,.966,
        {"gain":1.14,"horizon":.922,"height":.714,"stretch":1.61,"longitude":-.351,"sun_gain":.317,
         "zenith":Color("183d87"),"wash":Color("fff4f9"),"air":.048,"horizon_tint":Color("ffc790")})
    sun_distance=137.
    sun.light_angular_distance=1.24
    sun.light_specular=.26
    sun.light_volumetric_fog_energy=.19
    key_light.light_color=Color("ffd8a1")
    env.ambient_light_sky_contribution=.52
    env.ambient_light_color=Color("b1bde0")
    env.ambient_light_energy=1.25
    env.glow_intensity=.255
    env.glow_hdr_threshold=1.04
    env.glow_bloom=.04
    env.ssao_radius=1.21
    env.volumetric_fog_albedo=Color("efaf99")
    env.volumetric_fog_ambient_inject=.44
    env.volumetric_fog_anisotropy=.494
    env.volumetric_fog_length=124.
    env.fog_height=SEA_Y-1.
    env.fog_height_density=.063
    env.fog_light_energy=1.
    env.fog_sun_scatter=.006
    env.fog_light_color=Color("98728c")
    env.adjustment_saturation=1.05
    climate="wind"
    fall_limit=-4.1
    kit.solid("tide_blue","13549a",.34,.33)
    kit.solid("enamel","e3ede8",.31,.254)
    kit.solid("deckcoat","303e50",.53,.45)
    kit.solid("abacus","940e15",.21,.57)
    kit.solid("oro","ffa315",.27,.67)
    kit.solid("cerulean","17c4f7",.28,.16,1.01)
    dye("painted","zinc","198acf",1.36)
    dye("redoxide","zinc","ce5622",1.17)
    dye("oiled","oak","956a42",1.26)
    for i in 4:
        kit.palette["tenant"+str(i)].set_shader_parameter("brightness",.35+i*.17)
    shore_waves=add_water(Vector3(.0,SEA_Y,-142.),Vector2(844.,1640.),239,1.47,.92,1.07,
        {"shallow":Color("1d739a"),"deep":Color("083451"),"spume":Color("dff3fd"),"clarity":.29,"freq":.49})
    ocean(Vector3(.0,SEA_Y-2.1,-140.),Vector2(2240.,2780.),129,.76)


func moving(slot,period,rate=1.,pos=ZERO):
    var n=at(self,pos)
    zones.append([n,float(slot),float(period),float(rate),pos])
    return n


func lanes():
    for i in 9:
        var n=moving(i*188.+113.,1692.)
        for t in [-1.,.0,1.]:
            var q=EAST*t*RAIL_X-UP*1.24
            box(q,Vector3(6.83,1.71,188.),"cement",ZERO,false,n)
            box(q-UP*1.27,Vector3(4.23,.981,188.),"steel",ZERO,false,n)
            for s in [-1.,1.]:
                var p=q+EAST*s*2.08
                box(p+UP*.96,Vector3(.531,.347,188.),"ink",ZERO,false,n)
                box(p+UP*1.13,Vector3(.154,.076,188.),"tealmat",ZERO,false,n)
                box(p+UP*1.24+EAST*s*1.14,Vector3(.19,.137,188.),"redoxide",ZERO,false,n)
                box(p+UP*1.63+EAST*s*1.14,Vector3(.169,.683,188.),"iron",ZERO,false,n)
            for j in range(94):
                box(q+SOUTH*(-93.+j*2.)+UP*.887,Vector3(5.97,.179,.37),"iron",ZERO,false,n)
        for j in 4:
            var p=Vector3(.0,-3.43,-70.5+j*47.)
            box(p,Vector3(33.74,1.64,2.57),"cement",ZERO,true,n)
            for k in [-1.,1.]:
                var b=p+EAST*k*8.71-UP*18.
                box(b,Vector3(3.74,36.,4.02),"cement",ZERO,true,n)
                box(b-UP*11.,Vector3(5.7,8.71,6.33),"steel",ZERO,true,n)
                box(b-UP*7.75,Vector3(5.88,.75,6.38),"red",ZERO,false,n)
                strut(b+UP*7.,p+EAST*k*14.6,1.86,"cement",n)
                strut(b+UP*7.,p+EAST*k*2.1,1.91,"cement",n)
                var h=p+EAST*k*17.
                box(h+UP*4.19,Vector3(.69,10.1,.82),"red",ZERO,true,n)
                box(h+UP*6.7,Vector3(.74,3.4,.88),"enamel",ZERO,false,n)
                box(h+UP*9.18,Vector3(.831,1.656,.869),"tail",ZERO,false,n)
                box(h+UP*1.96,Vector3(1.54,2.19,2.36),"alloy",ZERO,false,n)
                box(h+UP*7.+EAST*k*.491,Vector3(.192,6.21,.163),"steel",ZERO,false,n)
                if j%2==1:
                    box(h+UP*9.27-EAST*k*1.46,Vector3(3.63,.43,.44),"titanium",ZERO,true,n)
                    box(h+UP*8.94-EAST*k*2.36,Vector3(1.57,.26,.48),"lamp",ZERO,false,n)
        for k in [-1.,1.]:
            for h in [1.41,2.26,4.6]:
                box(EAST*k*17.+UP*h,Vector3(.099,.108,188.),"ink",ZERO,false,n)
            box(EAST*k*16.73,Vector3(1.59,.49,188.),"steel",ZERO,false,n)
    for i in 5:
        var tower=moving(77.+i*414.,2070.)
        suspension(tower,i)
    # Commuter line beyond the causeway.
    for i in 7:
        var bridge=moving(37.+i*238.,1666.,1.,Vector3(68.,-11.,.0))
        box(ZERO,Vector3(7.86,1.55,238.),"cement",ZERO,false,bridge)
        for side in [-1.,1.]:
            box(EAST*3.79*side+UP*.53,Vector3(.34,.61,238.),"tide_blue",ZERO,false,bridge)
            box(EAST*3.95*side+UP*.65,Vector3(.094,.13,238.),"ice",ZERO,false,bridge)
        for j in 6:
            var p=Vector3(.0,-14.81,(j-2.5)*39.668)
            box(p,Vector3(3.87,28.,3.67),"cement",ZERO,false,bridge)
            box(p+UP*13.,Vector3(7.36,2.81,4.18),"cement",ZERO,false,bridge)
            box(p-UP*8.1,Vector3(5.83,12.5,5.71),"steel",ZERO,false,bridge)
    for j in 3:
        var car=coach_set(self,Vector3(68.,-9.21,.0),PI if j%2==1 else .0,6,1.39,["ad2a1e","3d7ba8","248966"][j],false)
        express.append([car,[-146.,-530.,293.][j],1960.,[.25,2.24,1.84][j]])


func suspension(n,index):
    var metal="redoxide" if index%2 else "tide_blue"
    for s in [-1.,1.]:
        var top=Vector3(s*23.,61.,.0)
        var foot=Vector3(s*27.,-21.,.0)
        var lower=Vector3(s*27.,-29.,.0)
        strut(foot,top,4.86,"cement",n,true)
        for z in [-1.,1.]:
            var t=top+SOUTH*z*2.5
            strut(foot+SOUTH*z*2.5,t,1.12,metal,n)
            strut(foot+SOUTH*z*3.1,t+SOUTH*z*.71,.231,"enamel",n,false)
            box(t-UP*2.1,Vector3(4.94,3.12,1.07),"ink",ZERO,true,n)
            for i in range(3):
                box(t-UP*2.1+EAST*(i-1)*1.34+SOUTH*z*.61,Vector3(.561,1.32,.26),"match",ZERO,false,n)
        box(lower,Vector3(11.,23.,12.3),"cement",ZERO,true,n)
        box(lower+UP*5.,Vector3(11.16,2.2,12.4),metal,ZERO,false,n)
        box(top,Vector3(6.09,1.52,7.11),"enamel",ZERO,true,n)
        tube(top,top+UP*12.,.33,"iron",n,false)
        part("s",top+UP*12.,Vector3.ONE*1.13,"tail",ZERO,false,n)
        # Two inclined fans of stay cables tied to the deck edge.
        for side in [-1.,1.]:
            for k in 13:
                var a=top-UP*(4.7+k*1.241)+SOUTH*3.23*side
                var b=Vector3(17.*s,-1.,side*(166.-k*11.9))
                strut(a,b,.273 if k%3 else .411,metal,n,false)
                strut(a,a.lerp(b,.046),.824,"iron",n,false)
                strut(b,b.lerp(a,.06),.675,"steel",n,false)
                box(b,Vector3(2.51,1.87,2.64),"iron",ZERO,false,n)
        strut(top-UP*13.62,Vector3(s*10.34,36.,.0),2.41,metal,n)
        strut(lower+UP*10.21,Vector3(s*13.,-4.,.0),3.64,"cement",n)
    for y in [35.,58.3]:
        box(UP*y,Vector3(45.,3.35,4.41),"cement",ZERO,true,n)
        box(UP*(y-1.79),Vector3(46.,.72,4.67),metal,ZERO,true,n)
        box(UP*(y-1.83),Vector3(42.,.134,4.83),"match",ZERO,false,n)
        box(UP*(y+1.73),Vector3(44.,.43,4.67),metal,ZERO,true,n)
    box(UP*35.,Vector3(5.97,5.97,4.83),metal,Vector3(.0,.0,.785),true,n)
    part("o",UP*35.+SOUTH*2.51,Vector3.ONE*6.83,"hotgold",Vector3(Q,.0,.0),false,n)
    board("%02d"%(index+11),UP*35.+SOUTH*2.54,2.26,.0,"fffbc6",true,n,kit.BOLD)


func shores():
    for i in 9:
        var n=moving(i*227.+43.,2043.,1.)
        var side=1. if i%3 else -1.
        var p=Vector3(side*rand(141.,199.),SEA_Y-2.,rand(-46.,51.))
        for j in 15:
            var q=p+Vector3(rand(-51.,57.),-5.,rand(-76.,66.))
            district(q,rand(9.,26.),rand(14.,97.),rand(9.,27.),j,j%4==2,n)
        box(p,Vector3(117.,7.91,153.),"cement",ZERO,false,n)
        box(p+WEST*side*56.,Vector3(11.3,9.3,149.),"tar",ZERO,false,n)
        for j in range(6):
            var q=p+WEST*side*54.33+SOUTH*(24.*j-60.)+UP*2.3
            box(q,Vector3(13.7,4.46,7.8),"slate",ZERO,false,n)
            box(q+UP*2.3,Vector3(13.93,.72,7.9),"ochre",ZERO,false,n)
        # On the other side, steep stacks of rock line the shipping channel.
        var island=Vector3(-side*rand(130.,270.),SEA_Y-7.,rand(-41.,47.))
        for j in 9:
            var x=j%3
            var v=island+Vector3(side*rand(-26.,19.),.0,rand(-63.,69.))
            var dim=Vector3(rand(31.,56.),rand(31.,163.)*(.85 if side>0. else 1.),rand(53.,84.))
            part("butte"+str((j+i)%5),v,dim,"rocky"+str(sector),Vector3(.0,rand(-2.,2.),.0),false,n)
        if i%2==0:
            var q=Vector3(-57.,SEA_Y+.5,-64.)
            for k in 3:
                wind_plant(n,q+Vector3(-rand(-6.,31.),.0,64.*k),rand(.75,1.22))
        if i%2==1 or i==4:
            for j in 2:
                var q=Vector3(-rand(47.,91.),SEA_Y-.36,rand(-67.,64.))
                var launch=foundry()
                if not launch.shared.has("marine"):launch.shared.marine=launch.material("ec481d","bafff1","e0ddd9",.26,.63)
                var skiff=launch.mount("egret" if j else "skiff",n,launch.shared.marine,1,false)
                skiff.position=q
                skiff.scale=Vector3.ONE*rand(1.72,2.7)
                skiff.rotation.y=rand(-PI,PI)
        var deep=moving(i*193.+87.,1737.,.77)
        for s in [-1.,1.]:
            for j in 6:
                var peak_point=Vector3(s*rand(326.,528.),SEA_Y-31.,rand(-108.,91.))
                var dim=Vector3(rand(72.,121.),rand(83.,236.),rand(87.,137.))
                part("butte"+str((j+i)%5),peak_point,dim,"rocky"+str(sector),Vector3(.0,rand(-2.,2.),.0),false,deep)


func wind_plant(root,p,sc):
    var n=at(root,p)
    n.scale=Vector3.ONE*sc
    n.rotation.y=rand(.41,1.35)
    var apex=UP*68.
    tube(-UP*3.,UP*21.,3.6,"enamel",n,false)
    tube(UP*21.,apex,2.383,"enamel",n,false)
    tube(-UP*3.,UP*6.,5.66,"ochre",n,false)
    tube(UP*6.,UP*7.,5.7,"enamel",n,false)
    bevel(apex,Vector3(4.2,4.1,8.16),"bone",ZERO,false,n)
    var fan=at(n,apex+SOUTH*4.7)
    dynamics.append([fan,Vector3(.0,.0,rand(.71,1.26))])
    part("s",ZERO,Vector3.ONE*4.53,"tide_blue",ZERO,false,fan)
    for j in range(3):
        var b=Basis(SOUTH,j*TAU/3.)
        strut(b.y*1.38,b.y*8.71,1.26,"enamel",fan,false)
        var a=b.y*8.22
        var x=b.y*22.81+b.x*1.56
        var y=b.y*32.+b.x*2.61
        box((a+x)*.5,Vector3(2.41,(x-a).length()+.38,.56),"enamel",b*Basis(SOUTH,-.104),false,fan)
        box((x+y)*.5,Vector3(1.48,(y-x).length()+.21,.52),"bone",b*Basis(SOUTH,-.11),false,fan)
        box(y,Vector3(1.39,2.93,.54),"red",b*Basis(SOUTH,-.11),false,fan)


func sweep_line(dt):
    route_clock+=dt
    mileage+=dt*speed
    for z in zones:z[0].position.z=z[4].z+fposmod(z[1]+mileage*z[3]+z[2]*.5,z[2])-z[2]*.5-134.
    for z in express:z[0].position.z=fposmod(z[1]+mileage*z[3]+z[2]*.5,z[2])-z[2]*.5-134.
    shore_waves.material_override.set_shader_parameter("offset_z",-fmod(mileage,8192.))
