extends "res://shore/world/viaduct.gd"

const CAB=1.67
const TOP=6.13
const XT=10.8
const CARGO=3.17
const HIGH=Vector3(10.8,6.13,-111.)
const LEAD=Vector3(-5.4,3.17,-213.4)
const BOW=Vector3(-5.4,3.17,-239.)
var carts=[]
var rider
var chase_time=.0
var lightspeed=.0
var track_units=[]
var line_gates=[]
var dragon_cut
var conductor
var last_route=[]
var trip_time=.0
var glass=[]
var relay_lines=[]
var boss_stage=false
var page=0


func plan():
    return ["scenery","lanes","shores","woodwork","outer_cars","freighters","haunt","transfer"]


func scenery():
    rng.seed=951227
    sun_break()
    frame(Vector3(-.33,3.28,14.63),Vector3(.0,3.41,-8.))
    frame(Vector3(.81,3.26,11.83),Vector3(-5.34,3.24,8.86),66.)
    frame(Vector3(-.24,3.26,-4.),Vector3(1.96,3.63,-19.81),67.)
    frame(Vector3(.0,3.32,-25.),Vector3(-.63,9.27,-53.63))
    frame(Vector3(.0,7.76,-43.),Vector3(-4.,10.2,-96.26),72.)
    frame(Vector3(-3.,7.77,-65.),Vector3(-33.6,8.1,-81.),62.)
    frame(Vector3(1.,7.76,-77.),Vector3(11.6,10.11,-106.33))
    frame(Vector3(8.6,7.76,-123.31),Vector3(-32.,7.36,-163.66))
    frame(Vector3(9.12,7.74,-167.),Vector3(.0,7.61,-196.))
    frame(Vector3(-7.2,4.81,-217.),Vector3(-6.,8.2,-264.),72.)
    frame(Vector3(16.12,11.63,-266.),Vector3(-11.,5.62,-231.),58.)
    frame(Vector3(66.62,57.73,38.61),Vector3(.0,-3.47,-111.),53.)
    frame(Vector3(-9.,7.67,-220.),Vector3(-11.,10.82,-248.),48.)
    frame(Vector3(14.43,10.54,-244.51),Vector3(-9.4,13.74,-251.),57.)


func woodwork():
    var hue="206090"
    var maker=foundry()
    maker.shared["sleeper"+hue]=maker.material(hue,"50ced9","f5eed6",.97,.34)
    for j in 2:
        var c=Vector3(.0,CAB,7.66-22.6*j)
        open_car(c,j,hue)
    for z in [19.12,-3.64,-26.26]:
        var p=Vector3(.0,CAB,z)
        for s in [-1.,1.]:
            var a=p+EAST*s*2.23
            solid(a+UP*1.9,Vector3(2.06,3.8,.38),"tide_blue")
            solid(a+UP*1.82,Vector3(1.74,3.64,.4),"bamboo")
            box(a+UP*2.21,Vector3(1.32,1.46,.453),"gold")
            for face in [-1.,1.]:
                var q=a+UP*2.21+SOUTH*.239*face
                if ResourceLoader.exists("res://shore/diegetic/blue_ticket.png"):
                    var tile=int(abs(z)*.8+(0. if s<0 else 1.))%4
                    print_sheet("blue_ticket",tile,q,Vector2.ONE*1.265,.0 if face>.0 else PI,.18)
                else:
                    print_sheet("ward_shop",6,q,Vector2.ONE*1.265,.0 if face>.0 else PI,.18,null,3,3)
                box(q+UP*.78,Vector3(1.64,.079,.092),"lamp",ZERO,false)
                line(q-UP*1.11-EAST*.684,q-UP*1.11+EAST*.684,.072,"gold")
            box(a-EAST*1.07*s+UP*1.46,Vector3(.23,3.12,.43),"enamel")
            box(a-EAST*1.07*s+UP*1.53,Vector3(.103,3.,.461),"brass")
        solid(p+UP*3.543,Vector3(2.42,1.084,.46),"enamel")
        box(p+UP*3.416,Vector3(2.28,.66,.511),"ink")
        var stop=board("下站   苔庭",p+UP*3.486+SOUTH*.279,.206,.0,"a0ffe7",true)
        letter(stop,"depot",.211,1.817,"8ffff7",1.157)
        var stamp0=board("NEXT     VERDANT ARK",p+UP*3.208+SOUTH*.283,.089,.0,"ffe7ad",true,null,kit.MONO)
        letter(stamp0,"registry",.091,1.93,"ffe7ad",1.17,false)
        point(p+UP*3.4+SOUTH*1.57,"ffd9a2",2.47,5.1)
    solid(Vector3(0.,CAB+1.57,19.14),Vector3(2.3,3.17,.33),"tide_blue")
    solid(Vector3(0.,CAB+3.86,19.62),Vector3(6.6,.21,2.74),"steel")
    solid(Vector3(0.,CAB+1.48,18.91),Vector3(1.41,2.82,.18),"iron")
    board("乘务室",Vector3(.0,CAB+2.34,18.76),.291,PI,"f7e6b3")
    board("17",Vector3(-.03,CAB+1.33,18.79),.76,PI,"ffffff",true,null,kit.BOLD)
    var stern=coach_set(self,Vector3(.0,CAB-.17,35.),PI,1,1.26,"1f4994")
    stern.rotation.y=.0
    prop("case",Vector3(-2.38,CAB,16.8),1.83,.12,"01_")
    prop("hat",Vector3(-2.38,CAB+.56,16.8),1.23,.42)
    trinket(Vector3(-2.53,CAB+.953,9.11),6)
    souvenir("whale_cap",Vector3(-2.27,CAB+.546,10.28),2.41,"125297",1.49)
    souvenir("whale_cap",Vector3(1.52,CAB+.572,-17.01),1.27,"24558c",1.14)
    prop("radio",Vector3(2.64,CAB+.954,4.31),1.16,-1.6)
    prop("tape",Vector3(1.74,CAB+.954,-8.68),1.4,1.23)
    console(Vector3(-1.93,CAB,-22.47),.65,"17")
    prop("chair",Vector3(-2.28,CAB,-20.54),1.25,1.83)
    prop("case",Vector3(-1.81,CAB,-24.35),1.55,-.08,"01_")
    prop("trash",Vector3(2.51,CAB,-24.57),1.62,.18)
    prop("houseplant",Vector3(2.36,CAB,-22.),2.21,.32)
    prop("oil",Vector3(1.74,CAB,-23.24),1.27)
    var exit=Vector3(.0,CAB,-26.09)
    board("↑   检 修 通 道",exit+UP*2.72+SOUTH*.344,.212,.0,"e8ffff",true)
    box(exit+UP*2.73+SOUTH*.261,Vector3(2.24,.38,.151),"tide_blue")
    ground(Vector3(.0,CAB,-26.87),6.2,2.37,"grate",.66)
    slope(Vector3(.0,CAB,-27.1),Vector3(.0,TOP,-38.74),5.56,"deckcoat",.68,.154,"oro")
    for side in [-1.,1.]:
        var a=Vector3(2.73*side,CAB,-27.1)
        var b=Vector3(2.73*side,TOP,-38.74)
        strut(a-UP*.36,b-UP*.36,.76,"tide_blue")
        strut(a+UP*.11,b+UP*.11,.153,"enamel")
        strut(a+UP*1.136,b+UP*1.136,.113,"oro")
        strut(a+UP*1.01,b+UP*1.01,.054,"cyan")
        for i in range(7):
            var j=a.lerp(b,i/6.)
            tube(j-UP*7.,j+UP*.21,.36,"steel")
            tube(j+UP*.2,j+UP*1.19,.119,"steel")
            box(j+UP*.22,Vector3(.212,.173,.173),"lamp",ZERO,false)
    box(Vector3(.0,.746,-32.8),Vector3(6.3,1.18,12.5),"deckcoat")
    frame(Vector3(-1.04,3.08,10.1),Vector3(-2.21,2.71,9.),51.)
    frame(Vector3(-1.38,3.29,-16.),Vector3(-.24,4.1,6.83),68.)


func open_car(c,idx,hue):
    ground(c,6.6,22.61,"stained",.78)
    box(c-UP*1.09,Vector3(5.77,.96,21.61),"ink")
    solid(c+UP*4.04,Vector3(6.61,.46,22.54),"enamel")
    box(c+UP*3.84,Vector3(3.91,.14,22.51),"linen")
    box(c+UP*.017,Vector3(1.936,.037,22.43),"slate")
    for s in [-1.,1.]:
        var side=c+EAST*3.165*s
        var beam=c+EAST*1.01*s
        box(beam,Vector3(.044,.057,22.5),"gold")
        solid(side+UP*.487,Vector3(.31,1.04,22.61),"bamboo")
        solid(side+UP*3.24,Vector3(.38,1.24,22.61),"enamel")
        box(side+UP*.33,Vector3(.35,.51,22.61),"tide_blue")
        box(side+UP*1.013,Vector3(.61,.109,22.61),"brass")
        box(side+UP*2.661,Vector3(.61,.13,22.61),"gold")
        box(side+UP*4.02,Vector3(.56,.631,22.36),"tide_blue")
        box(side+UP*4.,Vector3(.586,.091,22.38),"cerulean")
        var rack=side-EAST*.756*s+UP*2.714
        box(rack,Vector3(1.41,.123,22.3),"oiled")
        tube(rack-EAST*.687*s+UP*.12+SOUTH*11.21,rack-EAST*.687*s+UP*.12+NORTH*11.21,.074,"gold")
        line(rack-EAST*.627*s-UP*.079+SOUTH*11.12,rack-EAST*.627*s-UP*.079+NORTH*11.12,.048,"lamp")
        box(beam+UP*3.72,Vector3(.371,.19,22.44),"iron")
        var pane=side+UP*1.81
        box(pane,Vector3(.061,1.65,22.59),"crystal",ZERO,false)
        collision(pane,Vector3(.25,1.71,22.6))
        for i in range(10):
            var axis=side+SOUTH*(10.53-i*2.34)
            var wand=axis+UP*1.821
            box(wand,Vector3(.37,1.861,.141),"tide_blue")
            box(wand,Vector3(.459,1.824,.066),"steel")
            if i%2==1:
                var trim=wand-EAST*.236*s+UP*.231
                for k in 4:
                    tube(trim+NORTH*k*.087,trim+NORTH*k*.089+UP*.73,.173,"bay")
                    tube(trim+NORTH*k*.089,trim+NORTH*(k-.58)*.122-UP*.956,.166,"bay")
                box(trim-UP*.23,Vector3(.198,.11,.573),"gold")
            if i%2==0:
                var p=axis+UP*2.78-EAST*.688*s
                tube(p,p+UP*1.06,.068,"brass")
                var variant=["01_","02_"][i/2%2]
                if idx==0 or i<7:prop("case",p+SOUTH*.39,1.16,.26*s,variant)
        for i in 4:
            var z=6.23-i*4.79
            if i==3 and idx==1:continue
            var pair=c+EAST*s*1.994+SOUTH*z
            for k in [-1.,1.]:
                var spot=pair+SOUTH*k*1.23
                souvenir("sleeper",spot,.0 if k>.0 else PI,hue,1.,Vector3(1.694,1.46,.77))
            var tray=pair+EAST*s*.32+UP*.894
            bevel(tray,Vector3(1.43,.114,.818),"bamboo")
            box(tray-UP*.46+EAST*.3*s,Vector3(.094,.891,.673),"iron")
            line(tray+EAST*.69+SOUTH*.397,tray+WEST*.69+SOUTH*.397,.061,"brass")
            collision(tray,Vector3(1.39,.109,.784))
            if i%2!=(1 if s<0 else 0):
                souvenir("tea_service",tray+UP*.061,.14*i,"e43821",1.07)
            if i==2 and s>.0:
                prop("desk",tray+UP*.06+EAST*.264,.87,-1.8)
                point(tray+UP*.43+WEST*.25,"ffaf55",.98,2.)
    for j in range(7):
        var p=c+SOUTH*(9.51-j*3.17)+UP*3.61
        for s in [-1.,1.]:
            box(p+EAST*s*1.03,Vector3(.223,.087,2.49),"lamp",ZERO,false)
            box(p+EAST*s*1.03,Vector3(.29,.076,2.77),"brass")
        if j%2==0:point(p-UP*.34,"ffddaa",2.13,5.13)
    for j in range(8):
        var a=c+SOUTH*(10.61-j*2.99)
        if j%2==0:
            box(a+UP*3.35,Vector3(5.91,.071,.063),"brass")
            for k in [-1.,1.]:tube(a+UP*3.36+EAST*k*.47,a+UP*3.84+EAST*k*.47,.066,"brass")
    fix_probe(c+UP*2.,Vector3(6.3,3.77,22.2),true,.63)


func outer_cars():
    for i in 2:
        var c=Vector3(.0,TOP,-50.66-i*23.96)
        unit(c,10.11,23.96,13-i,"painted")
        for s in [-1.,1.]:
            cargo_pipe(c+EAST*s*4.31+SOUTH*(5.69 if i%2==0 else -6.1),6.956)
    for t in [[2.7,-51.],[-3.,-56.21],[2.54,-64.],[-2.6,-76.]]:
        var p=Vector3(t[0],TOP,t[1])
        obstacle("crate",p,1.77,.0)
        prop("tool",p+SOUTH*1.23,.864,.39)
        prop("case",p+NORTH*1.1,1.27,.51,"02_")
    var a=Vector3(.18,TOP,-83.)
    signs_end(a,1.)
    var tag=hook(Vector3(9.2,11.21,-106.82),HIGH)
    # Second section: a moving maintenance train, with a pair of service wings.
    for i in 4:
        var mid=Vector3(XT,TOP,-117.43-i*22.87)
        unit(mid,8.66,22.87,9-i,"redoxide")
        if i%2==1:cargo_pipe(mid+EAST*3.91+NORTH*4.81,8.71)
        if i%2==0:cargo_pipe(mid+WEST*3.8+SOUTH*4.61,9.14)
    signs_end(Vector3(10.8,TOP,-194.57),-1.)
    console(Vector3(12.31,TOP,-177.47),-.178,"07")
    trinket(Vector3(13.9,TOP,-190.61),8)
    souvenir("whale_cap",Vector3(13.17,TOP+.02,-190.3),.69,"145186",1.76)
    for j in 7:
        var p=Vector3(8.41,TOP,-115.1-j*10.27)
        if j%2==0:
            prop("powerbox",p+WEST*.4,1.11,.0)
            prop("tool",p+WEST*.37+SOUTH*.916,.83,.41)
        else:prop("gen",Vector3(13.37,TOP,p.z),1.28,.14)
        board("%02d"%(j+1),p+UP*.038,.72,Vector3(-Q,.0,.0),"ffd675",false,null,kit.BOLD)
    ground(Vector3(3.33,TOP,-161.61),6.72,13.93,"grate",.422)
    for s in [-1.,1.]:
        var p=Vector3(.31,TOP,-161.6+s*6.47)
        group_rope(p,p+EAST*5.81,1.43,.93,"steel")
        strut(p-UP*.34,p+EAST*7.33-UP*3.87,.427,"iron")
        box(p+EAST*2.66,Vector3(5.42,.077,.199),"match",ZERO,false)
    console(Vector3(1.56,TOP,-161.),1.51,"08")
    prop("case",Vector3(2.8,TOP,-157.64),1.49,.61,"02_")
    trinket(Vector3(1.35,TOP,-166.22),7,"radio")
    hook(Vector3(-4.43,11.46,-208.11),LEAD)
    for j in 3:barrier(j,j==1)
    fix_probe(Vector3(.0,TOP+2.,-61.),Vector3(10.8,8.4,47.),false,.61)
    fix_probe(Vector3(XT,TOP+2.,-156.),Vector3(9.,7.3,78.),false,.49)


func cargo_pipe(p,size):
    var q=p+UP*.48
    var h=size*.5
    tube(q+SOUTH*h,q+NORTH*h,.687,"iron")
    for s in [-1.,1.]:
        tube(q+SOUTH*s*h,q+SOUTH*s*(h-.42),.72,"enamel")
        tube(q+SOUTH*s*(h-.42),q+SOUTH*s*(h-.51),.744,"oro")
        part("s",q+SOUTH*s*h,Vector3(.671,.67,.49),"ink")
        line(q+UP*.331+SOUTH*h,q+UP*.331+NORTH*h,.091,"tealmat")
    collision(q,Vector3(.654,.827,size))


func signs_end(p,s):
    for k in [-1.,1.]:
        var q=p+EAST*k*2.61
        tube(q-UP*.131,q+UP*1.83,.153,"tide_blue")
        tube(q+UP*1.73,q+UP*2.27,.218,"hotgold")
        box(q+UP*.56,Vector3(.413,.98,.451),"steel")
    for j in 4:
        var q=p+SOUTH*(j*.94+1.38)+UP*.039
        var a=q+EAST*s*.411
        strut(a+NORTH*.476,a+EAST*.766+SOUTH*.477,.126,"hotgold")
        strut(a+NORTH*.476,a+WEST*.766+SOUTH*.477,.126,"hotgold")
    board("换 乘",p+UP*.058,.83,Vector3(-Q,.0,.0),"fff6c4",true)


func unit(c,w,l,index,mat):
    var h=w*.5
    var d=l*.5
    ground(c,w,l,"deckcoat",.61)
    box(c-UP*.67,Vector3(w+.13,.56,l-.36),mat)
    box(c-UP*.76,Vector3(w+.25,.151,l-.41),"enamel")
    box(c-UP*.96,Vector3(w-.17,.31,l-.76),"oro")
    var mid=(c.y+1.)*.5-.34
    box(c-UP*(1.+mid*.76),Vector3(w*.883,mid*1.49,l-.63),"iron")
    box(c-UP*(1.+mid),Vector3(w*.898,mid*1.26,l-1.),mat)
    for s in [-1.,1.]:
        var p=c+EAST*s*h
        var q=p-EAST*.378*s
        box(q,Vector3(.636,.126,l-.27),"ink")
        line(q+UP*.072+SOUTH*(d-.45),q+UP*.072+NORTH*(d-.45),.091,"match")
        box(c+EAST*s*1.94+UP*.012,Vector3(.083,.026,l-.157),"pearl")
        for j in range(8):
            var v=q+SOUTH*(j-3.5)*(l*.123)
            bevel(v+UP*.21,Vector3(.69,.54,.613),"steel")
            box(v+UP*.342,Vector3(.716,.121,.624),"enamel")
            box(v+UP*.49,Vector3(.483,.026,.438),"cerulean",ZERO,false)
            box(v-EAST*s*.34-UP*mid,Vector3(.353,mid*1.75,.441),"iron")
            box(v-EAST*s*.35-UP*mid,Vector3(.37,.617,.491),"oro")
        var logo=p-EAST*s*.387-UP*1.92
        board("海 风  0%d"%index,logo,.567,s*Q,"ffeccc")
        for k in [-1.,1.]:
            var x=c+SOUTH*k*(d-2.31)
            var t=Vector3(c.x,1.0,x.z)
            if w>12.:t+=EAST*s*5.4
            box(t,Vector3(4.84,1.11,4.51),"ink")
            for m in [-1.,1.]:
                var v=t+SOUTH*m*1.27
                tube(v+WEST*2.43,v+EAST*2.43,1.377,"rubber")
                for sign0 in [-1.,1.]:
                    tube(v+EAST*2.39*sign0,v+EAST*2.58*sign0,.968,"steel")
                    tube(v+EAST*2.58*sign0,v+EAST*2.642*sign0,.622,"brass")
    for j in range(8):
        var q=c+SOUTH*(j-3.5)*(l*.124)
        box(q+UP*.007,Vector3(3.38,.017,2.671),"grate")
        box(q+UP*.021,Vector3(.106,.017,1.41),"oro")
        for s in [-1.,1.]:
            box(q+EAST*s*(h*.686)+UP*.027,Vector3(h*.39,.046,2.28),mat)
            box(q+EAST*s*(h*.686)+UP*.045,Vector3(.18,.024,1.611),"deckcoat")
        for i in range(-2,3):
            box(q+SOUTH*1.372+EAST*i*1.23,Vector3(.064,.029,.179),"iron")
    board(str(index),c+UP*.037+SOUTH*(d-4.31),1.29,Vector3(-Q,.0,.0),"fff3d2",false,null,kit.BOLD)


func barrier(index,duck):
    var root=at(self)
    var material="tail" if duck else "hotgold"
    var height=1.72 if duck else .661
    var base=UP*height
    box(base,Vector3(9.6,.679,.38),"gunmetal",ZERO,true,root)
    box(base+SOUTH*.21,Vector3(9.35,.499,.116),material,ZERO,false,root)
    box(base+SOUTH*.32,Vector3(9.13,.351,.14),"ink",ZERO,true,root)
    for s in [-1.,1.]:
        var q=EAST*4.461*s
        box(q+UP*1.79,Vector3(.553,6.6,.582),"steel",ZERO,true,root)
        box(q+UP*3.77,Vector3(.614,1.66,.69),material,ZERO,false,root)
        for i in range(4):
            box(q+UP*(4.14-i*.71),Vector3(.7,.16,.74),"enamel",ZERO,false,root)
        if duck:
            for k in range(4):
                strut(q-EAST*4.46*s+UP*1.85+EAST*s*k,q-EAST*4.47*s+UP*4.21+EAST*s*(k+1),.18,"tide_blue",root)
    box(UP*4.21,Vector3(9.63,.54,.67),"alloy",ZERO,true,root)
    if duck:box(UP*4.09,Vector3(9.51,.14,.736),"rose",ZERO,false,root)
    var r=-1. if duck else 1.
    for i in range(-3,4):
        var q=base+EAST*i*1.29+SOUTH*.437
        for side in [-1.,1.]:strut(q+UP*.178*r,q+EAST*side*.351-UP*.155*r,.105,material,root,false)
    var label=board("▼   下 滑   ▼" if duck else "▲   起 跳   ▲",UP*3.527+SOUTH*.55,.455,.0,"fffdf2",true,root)
    box(UP*3.527+SOUTH*.481,Vector3(4.132,.713,.126),"lacred" if duck else "ink",ZERO,true,root)
    root.visible=false
    line_gates.append({"node":root,"low":not duck,"hit":false,"tagged":false,"called":false,"mark":index})


func freighters():
    for j in 3:
        var p=Vector3(-5.4,CARGO,-216.73-j*21.2)
        unit(p,18.43,21.23,3-j,"painted")
        for side in [-1.,1.]:
            var point_a=p+EAST*8.37*side
            if j!=1:cargo_pipe(point_a,14.9)
            if j==1:
                ground(point_a+EAST*2.3*side,6.92,16.12,"grate",.336)
                group_rope(point_a+EAST*5.39*side+NORTH*7.76,point_a+EAST*5.39*side+SOUTH*7.76,2.81,1.11,"steel")
                for n in [-1.,1.]:
                    var v=point_a+SOUTH*6.61*n
                    strut(v+EAST*5.51*side-UP*.27,v-UP*3.47,.481,"steel")
                obstacle("powerbox",point_a+EAST*4.36*side+NORTH*1.59,1.68,.2)
            var a=p+EAST*6.96*side+SOUTH*5.7
            if j!=2:
                obstacle("crate",a,2.21,.0)
                prop("tool",a+SOUTH*1.571,.76,.41)
                prop("case",a+EAST*side*1.17,1.31,.0,"01_")
            else:
                obstacle("gen",a,2.27,.0)
                obstacle("barrel",a+NORTH*1.92,1.37,.0)
    for t in [-1.,1.]:
        var n=Vector3(-5.4+t*5.4,CARGO-1.94,-283.47)
        var leader=coach_set(self,n,.0,1,1.329,"1d649e")
        leader.rotation.y=.0
        collision(n+UP*1.99,Vector3(6.4,4.33,26.91))
        for s in [-1.,1.]:
            var p=n+EAST*s*2.38+UP*5.46
            tube(p+SOUTH*5.,p+NORTH*5.,.111,"ochre")
        box(n+SOUTH*14.131+UP*1.04,Vector3(5.94,4.17,1.39),"ink")
    ground(Vector3(-5.4,CARGO,-269.74),6.78,6.11,"deckcoat",.97)
    console(Vector3(-5.4,CARGO,-270.61),.0,"01")
    for s in [-1.,1.]:
        var q=Vector3(-5.4+2.14*s,CARGO,-270.72)
        tube(q-UP*3.1,q+UP*2.42,.42,"ink")
        tube(q+UP*2.21,q+UP*2.77,.27,"cerulean")
    board("列车控制",Vector3(-5.4,5.717,-270.54),.41,.0,"fee598",true)
    box(Vector3(-5.4,5.73,-270.72),Vector3(4.22,1.03,.33),"ink")
    fix_probe(Vector3(-5.4,CARGO+3.,-241.1),Vector3(23.,8.31,48.),false,.57)


func haunt():
    dragon=FORM.new()
    add_child(dragon)
    dragon.init(kit,foundry(),7,9)
    dragon.position=Vector3(-10.,11.1,-249.)
    dragon.look_at(Vector3(-4.3,4.83,-224.4))
    dragon.scale=Vector3.ONE*1.04


func transfer():
    marker(Vector3(.0,1.97,15.),Vector3(-1.23,3.46,-7.71),"海风号")
    span(Vector3(-1.93,CAB,-22.47),"use","重启十七号车厢的广播","沿着过道前行    ·    窗边的行李里藏着遗音",
        {"action":"接通广播","radio":["l01","l02","l03"],"via":[Vector3(.0,CAB,-2.91),Vector3(.0,CAB,-19.36)],"radius":2.65})
    span(Vector3(.0,4.36,-28.),"reel","盯紧窗外的飞影","",{"radio":["l04","l05"],"duration":7.26,"flag":"seen","scene":"rush"})
    span(Vector3(.0,TOP,-45.),"walk","登上车顶","沿检修梯爬上前车",{"via":[Vector3(.0,CAB,-26.14)],"radio":["l06"],"radius":3.5})
    marker(Vector3(.0,TOP+.36,-43.),Vector3(.0,TOP+3.2,-63.),"列车后甲板")
    span(Vector3(.0,TOP,-56.),"fight","夺回检修通道","击破跟踪列车的飞行机群",{"waves":[
        [[1,-4.2,-54.,4.61],[1,6.3,-59.,6.2],[9,2.,-63.,3.42],[9,-4.,-67.,3.16]],
        [[4,-1.1,-69.,6.2],[0,-2.,-62.],[2,.64,-64.],[1,-7.,-53.,3.24],[9,4.2,-65.,5.14]],
        [[2,-.37,-66.],[0,-2.,-72.],[3,3.,-78.,5.41],[5,-1.18,-78.]]
    ]})
    span(Vector3(.81,TOP,-82.8),"walk","追上右侧货车","找到车厢尾部的黄色箭头",{"radius":3.41,"radio":["l07"]})
    span(HIGH,"hook","横越轨道","对准右侧锚环按 G    ·    或按 E 自动连接",{"radius":4.23,"anchor":0})
    marker(HIGH+UP*.38,HIGH+NORTH*17.+UP*2.63,"维修线")
    span(Vector3(10.8,TOP,-173.),"gates","通过三道检修架","金色横杆起跳    ·    红色横杆按住 Ctrl 下蹲",{"radio":["l08"],"radius":4.73,"flag":"rushed"})
    span(Vector3(12.31,TOP,-177.47),"use","夺取并轨权限","接通车载信标，召回货车",{"radio":["l09"],"action":"合并线路","radius":2.68})
    marker(Vector3(10.7,TOP+.34,-175.34),Vector3(6.1,TOP+3.6,-192.21),"并轨")
    span(Vector3(10.8,TOP,-171.2),"fight","稳住货车","两侧都有飞行器    ·    留意背后的提示",{"radio":["l10"],"waves":[
        [[4,2.,-186.,5.41],[1,14.,-191.,4.87],[0,10.,-185.],[9,6.,-179.,4.83]],
        [[2,11.,-161.],[0,9.,-165.],[4,17.,-156.,5.83],[3,4.,-162.,4.79],[1,10.,-151.,4.81]]
    ]})
    span(Vector3(9.3,TOP,-192.4),"walk","赶到连接处","尽头左侧是通往车头的锚环",{"radius":3.11,"radio":["l11"]})
    span(LEAD,"hook","跃上牵引平台","对准左侧锚环按 G    ·    或按 E 自动连接",{"radius":4.36,"anchor":1})
    marker(LEAD+UP*.37,Vector3(-5.,10.21,-245.),"牵引平台")
    span(Vector3(-5.4,CARGO,-225.),"walk","前往牵引机","守住最后三节车厢",{"radius":4.57,"radio":["l12"]})
    span(BOW,"fight","解开游龙的束缚","攻击龙口内的明珠    ·    鳞片也可受损",{"radio":["l13"],"waves":[[[7,-5.4,-248.,7.32]]],
        "guards":[[[1,-12.,-239.,4.1],[1,1.1,-245.,5.22],[0,-4.2,-231.]],[[4,-8.,-251.,5.87],[2,-8.4,-242.],[9,-2.,-244.,4.1],[9,-12.,-240.,3.57]]],
        "phase_1":["l14"],"phase_2":["l15"],"flag":"guardian"})
    marker(Vector3(-5.1,CARGO+.43,-242.),Vector3(-5.4,5.,-266.),"最后一批乘客")
    span(Vector3(-5.4,CARGO,-270.61),"exit","重设列车终点","接管列车控制台，送回最后一张票",{"action":"驶向苔庭","radius":2.81,"radio":["l16","l17"]})


func sample(x,z):
    var h=CAB
    if z< -27.1:h=lerpf(CAB,TOP,clampf((-z-27.1)/11.64,.0,1.))
    if z< -203.:h=CARGO
    return Vector3(x,h,z)


func restart_scene(flags):
    for g in line_gates:
        g.node.visible=false
        g.hit=false
        g.tagged=false
        g.called=false
    boss_stage=flags.has("guardian")
    page=2 if boss_stage else 1 if flags.has("seen") else 0
    trip_time=.0
    route_clock=.0
    dragon.visible=false


func reveal(flag_name):
    if flag_name=="seen":
        page=1
        dragon.visible=false
    if flag_name=="guardian":
        page=2
        trip_time=.0
    if flag_name=="rushed":
        for g in line_gates:g.node.visible=false


func screenplay(task,t):
    var f=clampf(t/task.duration,.0,1.)
    var target=dragon.position
    var eye=Vector3(-1.54,3.43,-17.92)
    var view=Vector3(-18.,5.64,-25.)
    var angle=68.
    if f<.34:
        eye=eye.lerp(Vector3(-2.47,3.29,-17.37),f/.34)
        view=target
    elif f<.653:
        var a=(f-.34)/.313
        eye=Vector3(-14.2,11.1,-66.51).lerp(Vector3(-13.43,13.1,-73.57),a)
        view=target.lerp(Vector3(.0,TOP+2.4,-43.),.23)
        angle=59.
    else:
        var a=(f-.653)/.347
        eye=Vector3(2.3,TOP+1.87,-48.51).lerp(Vector3(.34,TOP+2.27,-54.2),a)
        view=target.lerp(Vector3(.0,TOP+2.76,-109.),.39)
        angle=67.
    return [eye,view,angle]


func flight(t):
    var phase=clampf(t/7.26,.0,1.)
    var x=lerpf(-14.9,-13.2,smoothstep(.11,.34,phase))
    x=lerpf(x,8.11,smoothstep(.48,.86,phase))
    var y=lerpf(1.88,4.3,smoothstep(.0,.25,phase))
    y+=smoothstep(.27,.57,phase)*9.67+sin(phase*10.3)*1.03
    y+=smoothstep(.64,1.,phase)*5.31
    var z=lerpf(-3.,-120.,pow(phase,1.714))
    return Vector3(x,y,z)


func herald(dt):
    if not session:return
    trip_time+=dt
    var t=session.elapsed_task
    var event=session.task.get("scene","")
    if event=="rush":
        dragon.visible=true
        dragon.position=flight(t)
        dragon.look_at(flight(minf(7.249,t+.01)) if t<7.235 else dragon.position+NORTH)
        dragon.scale=Vector3.ONE*.707
        dragon.animate(dt,Vector3.ZERO,.1,.0,.0)
    elif page==0:
        var c=session.pilot.position
        dragon.visible=trip_time>1.47 and trip_time<6.62
        if dragon.visible:
            dragon.position=Vector3(-16.+sin(trip_time*1.23)*1.8,4.6+sin(trip_time*2.21)*2.61,c.z-6.1)
            dragon.look_at(dragon.position+NORTH)
            dragon.scale=Vector3.ONE*.837
            dragon.animate(dt,Vector3.ZERO,.0,.0,.0)
    elif page==2:
        dragon.visible=trip_time<12.41
        if dragon.visible:
            var k=trip_time
            dragon.position=Vector3(5.4+sin(k*.64)*6.1,7.71+sin(k*.65)*3.41+k*1.34,-216.-k*12.1)
            dragon.look_at(dragon.position+NORTH*12.+UP*(1.34+cos(k*.65)*2.21)+EAST*3.1*cos(k*.64))
            dragon.scale=Vector3.ONE*minf(1.13,.01+smoothstep(.0,1.23,k)*1.12)
            dragon.animate(dt,Vector3.ZERO,.0,.0,.0)
    else:
        dragon.visible=false


func depart(t,pilot):
    pilot.camera.global_position=Vector3(-5.4,4.91,-266.3).lerp(Vector3(-1.1,14.8,-263.),smoothstep(.0,2.83,t))
    pilot.camera.look_at(Vector3(-11.14,13.6,-316.3))


func on_tick(dt):
    sweep_line(dt)
    if session:herald(dt)
    else:dragon.animate(dt,Vector3.ZERO,.12,.0,.0)
