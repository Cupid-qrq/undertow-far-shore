extends "res://shore/world/settlement.gd"

const WINDOWS=preload("res://shore/shaders/skyline.gdshader")
const WET=preload("res://shore/shaders/wet.gdshader")
const KOI=preload("res://shore/world/koi.gd")
const LITES=["neon","ruby","mintglass","lamp","ice","cobalt","match","orchid","jade"]
const COLORS=["ff268a","ff182b","29edda","ffce77","70ebff","304aff","ff5e14","b642fb","17fb86"]
const NAMES=["潮间社","阿嬷茶","北港浴室","旧梦相馆","来电","蓝线旅社","海上影院","鱼市","三号渡口","裁缝","常青里","一夜糖水","修表","海鲜面","潮汐乐队","大世界"]
var city_blocks=[]
var glowing=[]
var shoal=[]
var steam_fields=[]
var suspended=[]
var neons=[]
var city_time=.0

func city_palette():
    palette(["alley","pave","clay","zinc","rust","oak","lacquer","cedar","plaster","tile","grate","shellstone","marble"])
    dye("tar","plaster","5b6275",1.19)
    dye("linen","plaster","d0beb1",1.07)
    dye("bay","plaster","44818e",1.24)
    dye("founder","plaster","802335",1.32)
    dye("stained","oak","73514b",1.4)
    dye("bamboo","oak","c29a5c",1.34)
    dye("slate","shellstone","374052",.87)
    dye("damp","pave","534c60",1.06)
    kit.solid("mintglass","28f4c2",.24,.24,3.66)
    kit.solid("orchid","aa43fa",.151,.24,4.25)
    kit.solid("tangerine","ff905e",.183,.12,1.17)
    kit.solid("rubyglass","fe3a1b",.14,.12,2.6)
    kit.solid("nightmint","82e1c5",.39,.16,.516)
    kit.solid("warmpaper","ffd79b",.39,.16,.641)
    kit.solid("wineboard","81203b",.42,.11,.243)
    kit.solid("shoji","fadca1",.51,.17,.67)
    kit.solid("jadeglass","6cede5",.38,.28,.53)
    kit.solid("kiwi","516a29",.5,.02)
    kit.solid("loom","bab79e",.52,.01)
    kit.solid("leafblue","213a49",.34,.68)
    for i in 4:
        var mat=ShaderMaterial.new()
        mat.shader=WINDOWS
        mat.set_shader_parameter("concrete",Color(["0e1634","241d32","142135","142439"][i]))
        mat.set_shader_parameter("radiance",Color(["ffc371","ff9572","ffdfab","f28ea5"][i]))
        mat.set_shader_parameter("haze",kit.noise)
        mat.set_shader_parameter("brightness",[.78,.94,1.36,.72][i])
        mat.set_shader_parameter("panel",[.74,.965,1.18,1.376][i])
        mat.set_shader_parameter("occupied",[.357,.306,.221,.47][i])
        kit.palette["tenant"+str(i)]=mat
        var id="marquee"+str(i)
        var solid=kit.solid(id,["a91a23","175584","186465","282432"][i],.34,.28,.161)
    for item in [["wet","alley","a6b1c5",1.],["flood","pave","9492b2",.78],["wetstone","marble","737184",.65]]:
        var mat=ShaderMaterial.new()
        mat.shader=WET
        mat.set_shader_parameter("surface_color",kit.atlases[item[1]][0])
        mat.set_shader_parameter("detail",kit.atlases[item[1]][1])
        mat.set_shader_parameter("moisture",kit.noise)
        mat.set_shader_parameter("span",4.14)
        mat.set_shader_parameter("relief",item[3])
        mat.set_shader_parameter("tint",Color(item[2]))
        kit.palette[item[0]]=mat


func city_sunset(dir=Vector3(-.47,.23,-1.),luminance=.87,night=false):
    city_palette()
    atmosphere("stormcity",dir,"ff9f77" if not night else "8cbaf7",1.96 if not night else .641,
        "6f729e" if not night else "514c81",.0025 if not night else .00427,.00182 if not night else .00295,.94,
        {"gain":luminance,"height":.618,"horizon":.698,"stretch":1.32,"air":.0,"sun_gain":.12 if not night else .0,
         "zenith":Color("231941"),"wash":Color("e4e0ff") if night else Color("fff1f5")})
    env.glow_intensity=.33
    env.glow_hdr_threshold=1.26
    env.glow_bloom=.042
    env.adjustment_contrast=1.058
    env.adjustment_saturation=1.096
    env.ssao_intensity=2.53
    env.fog_light_color=Color("7264a7")
    env.fog_light_energy=.91
    env.fog_height=-5.
    env.volumetric_fog_albedo=Color("aaa9ce")
    env.volumetric_fog_ambient_inject=.264
    env.volumetric_fog_length=74.
    env.volumetric_fog_sky_affect=.051
    env.ambient_light_energy=1.01 if not night else .923
    env.ambient_light_color=Color("758bba")
    env.ambient_light_sky_contribution=.41
    env.ssr_max_steps=68
    env.ssr_depth_tolerance=.43
    sun.light_specular=.017 if night else .14
    key_light.light_color=Color("90ccff" if night else "ffd3b1")
    key_light.light_energy=1.13 if night else 1.91


func district(p,width,height,depth,key=0,trim=false,base=null):
    var w=width
    var h=height
    var ctx=base if base else self
    var id="tenant"+str(key%4)
    var roof=p+UP*h
    box(p+UP*h*.5,Vector3(w,h,depth),id,ZERO,false,ctx)
    var d=minf(depth,w)
    box(roof+UP*1.36,Vector3(w*.62,2.71,depth*.77),"tar",ZERO,false,ctx)
    box(roof,Vector3(w+.27,.61,depth+.27),"iron",ZERO,false,ctx)
    if trim:
        var neon=choose(["orchid","ruby","ice","cobalt","mintglass","lamp"])
        box(roof+UP*.39,Vector3(w+.14,.136,depth+.14),neon,ZERO,false,ctx)
        for s in [-1.,1.]:
            var q=p+EAST*s*w*.459+SOUTH*.5*depth
            box(q+UP*.64*h,Vector3(.27,h*.615,.248),neon,ZERO,false,ctx)
        var mast_h=rand(5.,13.)
        tube(roof+UP*2.,roof+UP*mast_h,.21,"ink",ctx,false,"t")
        part("s",roof+UP*mast_h,Vector3.ONE*.48,"tail",ZERO,false,ctx)
    elif key%2:
        box(roof+UP*3.43,Vector3(w*.39,3.62,depth*.43),id,ZERO,false,ctx)
    if key%4==0:
        for i in 3:
            box(p+UP*h*(.29+.27*i),Vector3(w+.04,.31,depth+.04),"steel",ZERO,false,ctx)
    return roof


func skyline(start_z,end_z,edge=42.,depth=5,ht=1.):
    for side in [-1.,1.]:
        for k in depth:
            var z=start_z+rand(-.1,13.)
            while z>end_z:
                var width=rand(11.,24.)
                var pos=Vector3((edge+rand(-4.,4.)+k*23.)*side,-8.,z)
                var h=rand(31.,78.)+k*rand(2.,15.)
                district(pos,width,h*ht,rand(13.,27.),rng.randi()%4,rand()<.28)
                z-=rand(19.,31.)


func clouds(p,extent,hue="deecf3",opacity=.141,yaw=.0,speed=.063):
    var card=MeshInstance3D.new()
    card.mesh=QuadMesh.new()
    card.scale=Vector3(extent.x,extent.y,1.)
    card.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://shaders/mist.gdshader")
    mat.set_shader_parameter("detail",kit.noise)
    mat.set_shader_parameter("shade",Color(hue))
    mat.set_shader_parameter("opacity",opacity)
    mat.set_shader_parameter("drift",speed)
    card.material_override=mat
    add_child(card)
    card.position=p
    card.rotation.y=yaw
    decor_cull.append([card,1])
    return card


func light_sign(p,yaw,title,height=5.,variant=0,background=false):
    var m=Basis(UP,yaw)
    var w=minf(height*.46,height/maxi(2,title.length())*1.27)
    var t=title.length()
    var id=LITES[variant%LITES.size()]
    var offset=m.z*.271
    var hue=COLORS[variant%COLORS.size()]
    box(p,Vector3(w,height,.446),"ink",m)
    for side in [-1.,1.]:
        var q=p+offset*side
        box(q,Vector3(w-.091,height-.133,.141),("marquee"+str(variant%4)) if not background else ["nightmint","warmpaper"][variant%2],m,false)
        for s in [-1.,1.]:
            box(q+m.x*s*(w-.079)*.5+m.z*.086*side,Vector3(.047,height-.163,.058),id,m,false)
            box(q+UP*s*(height-.18)*.5+m.z*.086*side,Vector3(w-.137,.037,.041),id,m,false)
        var start_y=.5*height-.672*height/t
        var step=height/(t+.37)
        for j in t:
            var pos=q+UP*(start_y-j*step)+m.z*.086*side
            var c="0b121b" if background else hue
            var size0=minf(.653*w,step*.614)
            var theme=letterpress.TITLES.get(title,["projector","boardwalk","imprint","summer"][variant%4]) if letterpress else "marquee"
            var l=board(title[j],pos,size0,yaw if side>0. else yaw+PI,c,true)
            if not background and title in ["旧影院","旧梦相馆","海上影院"]:
                c="ffd8a9" if j==0 else "ff7f9d" if title=="旧影院" else "ffaeac"
            if not background and title in ["阿嬷茶","鱼市","一夜糖水","常青里"]:
                c=["ffcf86","ffdeb1","fad496"][j%3]
            var fit0=.866 if theme in ["projector","depot","lift"] else .998
            if title=="旧影院":fit0=1.097
            letter(l,theme,size0*fit0,w*.73,c,1. if background else 1.416,not background)
            if not background and theme in ["marquee","summer","projector"]:
                l.outline_size=5
                l.outline_modulate=Color(hue).darkened(.423)
        if not background and title in ["旧影院","大世界","海上影院"]:
            for k in 2:
                var row=1. if k else -1.
                for j in 4:
                    var at0=q+m.x*w*(j-1.5)*.21+UP*row*(height*.5-.267)+m.z*side*.09
                    part("s",at0,Vector3.ONE*.079,"lamp",ZERO,false)
    box(p+UP*(height*.52),Vector3(w+.093,.121,.479),"steel",m)
    var light=point(p-UP*height*.31+offset*2.,hue,2.61,5.1)
    light.light_volumetric_fog_energy=.49
    if variant%4==1:neons.append([light,rand(.0,TAU)])
    return light


func mural(p,yaw,n,size,tint=1.8):
    var id=n%9
    var m=Basis(UP,yaw)
    box(p-m.z*.14,Vector3(size+.235,size+.231,.321),"ink",m)
    var edge=choose(["brass","ink","steel"])
    for s in [-1.,1.]:
        box(p+m.x*s*size*.507,Vector3(size*.019,size+.174,.161),edge,m)
        box(p+UP*s*size*.507,Vector3(size+.113,size*.019,.163),edge,m)
    return print_sheet("ward_shop",id,p+m.z*.042,Vector2.ONE*size,yaw,tint,null,3,3)


func vent_case(p,yaw,scale0=1.):
    var f=Basis(UP,yaw)
    var ctx=f.scaled(Vector3.ONE*scale0)
    box(p,Vector3(1.23,.74,.56),"cement",ctx)
    box(p+ctx.z*.264,Vector3(1.16,.628,.12),"alloy",ctx)
    var mid=p+ctx.x*.198+ctx.z*.32
    tube(mid,mid+ctx.z*.058,.531,"iron")
    for j in 6:
        var r=j*.063+.182
        part("o",mid+ctx.z*.0591,Vector3(r,.148,r),"steel",f*Basis(EAST,Q),false)
    for j in 5:
        box(p+ctx.z*.331-ctx.x*.372+ctx.y*(j-2.)*.102,Vector3(.284,.048,.052),"steel",f,false)
    for s in [-1.,1.]:
        box(p+ctx.x*s*.48-ctx.y*.415,Vector3(.077,.107,.72),"rust",f)


func hotel(p,yaw,n,levels,key):
    var w=n*3.
    var h=levels*3.21
    var f=Basis(UP,yaw)
    var x=f.x
    var z=f.z
    var id=["bay","tar","founder","linen","clay"][key%5]
    var roof=p+UP*h
    var size=Vector3(w,h,6.)
    box(p+UP*h*.5-z*3.1,size,id,f)
    box(p+UP*h*.5-z*5.98,Vector3(w-.05,h-.27,1.2),"tenant"+str(key%4),f,false)
    for j in levels:
        var a=p+UP*j*3.21
        var height=1.46
        var block=choose(["shoji","duskglass","duskglass","jadeglass","ink","leafblue"])
        if j%3!=2:
            box(a+UP*height-z*.031,Vector3(w-.25,1.79,.21),block,f,false)
            for i in n:
                var q=a+x*3.*(i-.5*(n-1))
                box(q+UP*height+x*1.31,Vector3(.43,2.16,.54),id,f)
                if i%2==0:prop("block",q+UP*.681+z*.116,Vector3(1.,.813,1.),yaw,135,false,null,.62)
                else:
                    for k in range(-1,2):box(q+UP*height+x*k*.76+z*.072,Vector3(.052,1.79,.099),"ink",f,false)
        else:
            box(a+UP*1.59,Vector3(w,3.22,.29),"tenant"+str(j%4),f,false)
        box(a+z*.064,Vector3(w+.19,.231,.652),"dark",f)
        if j%2==0:
            var deck_size=minf(w*.62,6.9)
            box(a+z*.544,Vector3(deck_size,.157,1.46),"wall",f)
            for side in [-1.,1.]:
                box(a+x*side*deck_size*.5+z*.54+UP*.47,Vector3(.176,1.,1.32),"wall",f)
            for k in range(int(deck_size/.31)+1):
                box(a+UP*.6+z*1.23+x*(k*.31-deck_size*.5),Vector3(.049,1.11,.049),"ink",f,false)
            box(a+UP*1.1+z*1.23,Vector3(deck_size,.065,.071),"rust",f,false)
        if j<3 and key%2==1:vent_case(a+UP*.714+z*.431+x*(w*.5-1.41),yaw)
    var q=p+x*(.5*w-.21)+z*.346
    tube(q,q+UP*(h+1.),.143,"rust")
    for k in levels:tube(q+UP*3.21*k,q+UP*(3.21*k+.172),.189,"ink")
    box(roof+z*.16,Vector3(w+.36,.51,1.24),"steel",f)
    box(roof-UP*.18+z*.761,Vector3(w+.21,.116,.14),LITES[key%9],f,false)
    tube(roof,roof+UP*5.71,.112,"steel")
    tube(roof+UP*4.11+x*1.63,roof+UP*4.11-x*1.63,.077,"ink")
    part("s",roof+UP*5.71,Vector3.ONE*.21,"tail",ZERO,false)
    if key%3==0:
        var center=p-x*w*.21
        for j in range(levels-1):
            var at0=center+UP*3.21*j+z*.76
            prop("fire",at0-UP*.38,1.,yaw,2,false,null,.63)
            prop("fire",at0+UP*.093,1.,yaw,0,false,null,.63)
            prop("fire",at0+UP*.103,Vector3(.983,.79,.91),yaw,3,false,null,.63)


func fish_group(p,sz,hue,trim,radius,pace,angle=.0):
    var n=KOI.new()
    add_child(n)
    n.position=p
    n.place(kit,sz,hue,trim,angle,pace)
    shoal.append([n,p,radius,pace,angle])
    return n


func city_tick(dt):
    city_time+=dt
    var t=city_time
    for item in shoal:
        var a=t*.217*item[3]+item[4]
        var offset=Vector3(sin(a),.136*sin(1.8*a),cos(a))*item[2]
        item[0].position=item[1]+offset
        item[0].rotation=Vector3(.15*sin(a*.93),a,.12*cos(a*2.9))
    for item in neons:
        item[0].light_energy=2.61+sin(t*2.41+item[1])*.22


func souvenir(key,p,yaw=.0,hue="da4321",size=1.,blocked=Vector3.ZERO):
    var renderer=foundry()
    var mat_key=key+hue
    if not renderer.shared.has(mat_key):
        renderer.shared[mat_key]=renderer.material(hue,"39dfc5","e7dfc4",.77,.88)
    var item=renderer.mount(key,self,renderer.shared[mat_key])
    item.position=p
    item.rotation.y=yaw
    item.scale=Vector3.ONE*size
    if blocked!=ZERO:collision(p+UP*blocked.y*size*.5,blocked*size,Vector3(.0,yaw,.0))
    return item


func supper(p,yaw,bar=true):
    var f=Basis(UP,yaw)
    var x=f.x
    var z=f.z
    var col=choose(["cb4127","0c8d8e","dba646","883551"])
    if bar:
        souvenir("kitchenette",p,yaw,col,1.,Vector3(1.71,1.,.92))
        point(p+UP*1.89+z*.88,"ff9449",2.77,4.66)
        for i in [-1.,1.]:
            prop("stool",p+z*1.08+x*.58*i,1.26,yaw+rand(-.19,.32))
            souvenir("noodles",p+z*.31+x*.285*i+UP*1.02,yaw,"ff7a1e",.89)
        prop("trash",p+x*1.226,1.57,.81)
        prop("card",p+x*1.294-z*.547,1.6,-yaw)
        clouds(p+UP*1.57-x*.33,Vector2(1.53,1.71),"ffedc9",.33,yaw,.097)
    else:
        souvenir("parasol",p,yaw,col,.94)
        for s in [-1.,1.]:
            var center=p+x*s*.92
            prop("tea",center,1.16,yaw)
            collision(center+UP*.26,Vector3(.88,.53,.88))
            for k in [-1.,1.]:
                prop("round",center+z*k*.85,.77,yaw)
                souvenir("noodles",center+z*k*.19+UP*.582,yaw+3.*k,"ef542a",.86)
        point(p+UP*2.34,"ffbf85",1.43,4.41)


func bazaar(p,yaw,num,key,levels=3):
    var f=Basis(UP,yaw)
    var x=f.x
    var z=f.z
    var width=num*3.
    var id=key%NAMES.size()
    var c=[0,2,6,4,1,8,5,3,7][key%9]
    var hue=LITES[c]
    var tile=[0,4,5,1,3,6,7,8,2][key%9]
    var sign=COLORS[c]
    var stem=[1,2,3,0,3][key%5]
    var center=p-z*3.01+UP*1.887
    box(center,Vector3(width,4.762,5.836),"tar",f)
    collision(center+UP*(levels*1.65),Vector3(width,4.87+levels*3.3,5.836),Vector3(0.,yaw,0.))
    box(p+UP*3.53+z*.22,Vector3(width+.07,1.067,.59),"marquee"+str(stem),f)
    var banner_name=NAMES[id]
    var title0=(" ".join(Array(banner_name.split(""))) if key%3==1 else banner_name)
    var plated=board(title0,p+UP*3.512+z*.529,.546,yaw,"fff2b8" if key%2 else sign,true)
    var identity0=letterpress.TITLES.get(banner_name,"marquee")
    var color0=["ffe4af","9df9fd","fff1db","ffab8c","f5e9ca","ffe5a9","baf8ed"][key%7]
    if key%3==2:color0=sign
    var size0=[.581,.51,.563,.473,.547][key%5]
    letter(plated,identity0,size0,width*.714,color0,1.39)
    if width>7.3 and key%2:
        for edge in [-1.,1.]:
            var margin=p+UP*3.511+x*edge*(width*.5-.681)+z*.533
            for tick in [-1.,.0,1.]:
                box(margin+UP*.139*tick,Vector3(.784-.181*absf(tick),.029,.046),hue,f,false)
    for j in [-1.,1.]:
        box(p+UP*(3.54+j*.506)+z*.53,Vector3(width-.093,.056,.062),hue,f,false)
        box(p+UP*1.67+x*j*(width*.5-.143)+z*.053,Vector3(.252,3.274,.321),"steel",f)
        box(p+UP*1.48+x*j*(width*.5-.171)+z*.22,Vector3(.093,2.746,.063),hue,f,false)
        if j<.0:
            vent_case(p+UP*4.75+x*(-width*.5+1.067)+z*.397,yaw)
    var panel_w=width/num
    for j in num:
        var q=p+x*((j+.5)*panel_w-.5*width)
        var glass="shoji" if (j+key)%3==1 else ("jadeglass" if (j+key)%3==0 else "duskglass")
        box(q+UP*1.51,Vector3(2.77,2.77,.121),"ink",f)
        box(q+UP*1.68+z*.073,Vector3(2.56,2.306,.069),glass,f,false)
        if j==0:
            print_sheet("ward_shop",tile,q+x*.46+UP*1.57+z*.119,Vector2.ONE*1.36,yaw,.67,null,3,3)
            for m in 2:box(q-x*(.681+m*.173)+UP*1.46+z*.168,Vector3(.066,.97,.18),"brass",f)
        else:
            for k in range(-2,3):
                box(q+UP*1.39+x*.45*k+z*.13,Vector3(.064,2.72,.081),"stained",f,false)
            for k in range(3):
                box(q+UP*(1.13+k*.58)+z*.121,Vector3(2.61,.051,.121),"stained",f,false)
            box(q+UP*.406+z*.18,Vector3(2.68,.786,.316),"clay",f)
            box(q+UP*.83+z*.22,Vector3(2.76,.084,.56),"slate",f)
    if key%2==0:
        for j in range(num*6):
            var q=p+x*((j+.5)*.5-width*.5)
            var tone=["blue","lacred","red","zinc"][key%4] if j%4!=1 else "pearl"
            box(q+UP*2.94+z*.828,Vector3(.501,.095,1.947),tone,f*Basis(EAST,.211))
            box(q+UP*2.523+z*1.764,Vector3(.499,.416,.064),tone,f)
        for n in num:
            var q=p+x*((n+.5)*panel_w-width*.5)+UP*2.08+z*1.603
            paper_lamp(q,.67,0 if key%3 else 1)
    else:
        box(p+UP*2.95+z*.377,Vector3(width,.181,1.428),"steel",f)
        box(p+UP*2.83+z*.929,Vector3(width-.17,.124,.086),"match",f,false)
    point(p+UP*2.71+z*1.97,sign,3.72,6.82)
    for side in [-1.,1.]:
        var q=p+x*side*(width*.5-.53)+z*.663
        prop("pot",q,2.07,yaw)
        prop("fern",q+UP*.347,1.1,yaw,rng.randi()%4)
    if key%3==0:prop("meter",p+z*.52+x*width*.27,1.06,yaw)
    hotel(p+UP*4.17,yaw,num,levels,key)
    var hang=p+UP*(7.86+key%2)+z*2.27+x*(width*.5-.85)
    if key%3!=1:
        var h=5.77+.76*(key%3)
        if key%4==0:h+=1.39
        for y in [-1.,1.]:
            var a=hang+UP*y*h*.39
            strut(a,a-z*2.91,.147,"ink")
        light_sign(hang,yaw-Q,NAMES[(key+4)%NAMES.size()],h,(c+1)%9,key%4==2)
    if key%2:
        var panel=p+UP*(7.4+key%3)+z*1.682-x*width*.094
        mural(panel,yaw,tile,5.31,1.69)
    if key%5==2:
        prop("fire",p+UP*4.12+x*width*.27+z*.717,1.1,yaw,4)
    return p


func coach_set(root,p,yaw,cars=4,sc=1.,colors="125aa3",loaded=true):
    var n=at(root,p,Vector3(0.,yaw,0.))
    n.scale=Vector3.ONE*sc
    var f=foundry()
    var id="tram"+colors
    if not f.shared.has(id):f.shared[id]=f.material(colors,"79efff","d4e1dc",.29,.73,.16)
    var mat=f.shared[id]
    for i in cars:
        var name0="locomotive" if i==0 or i==cars-1 else "tram"
        var item=f.mount(name0,n,mat,1,loaded)
        item.position.z=i*22.36
        if i==cars-1:item.rotation.y=PI
        if i:
            box(Vector3(0.,1.66,i*22.36-11.18),Vector3(3.57,3.31,1.44),"rubber",ZERO,true,n)
    for s in [-1.,1.]:
        box(Vector3(s*1.82,-.617,(cars-1)*11.18),Vector3(.186,.143,cars*22.36-.832),"cobalt",ZERO,false,n)
    return n
