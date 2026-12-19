extends Node3D
# Mesh motion is entirely local. Grounded feet remember the world position of
# the last contact and only change support when their leg begins a new step.
const UP=Vector3.UP
const FWD=Vector3.FORWARD
const X=Vector3.RIGHT
const FLAT=Vector3(1,0,1)
const IDS=["scuttler","skate","bellman","medusa","prism","bastion","warden","courier","seraph","spark","owl","papercrane","orrery","manta","nautilus","chime"]
const TITLE=["寄居者","翼梭","潜钟","水母","折镜","驮山","镇海","游龙","录潮人","灯虫","雪鸮","纸鹤","曳日","青鳐","鹦鹉螺","巡铃"]
const TINT=["fe5932","f5a020","e9741c","fd397c","db2154","de3921","da3215","ef391c","e2b170","ff5519","f26218","c3271c","ed3405","178eae","c8964d","b53628"]
const HIDE=["ddd1ae","342938","ddd2ae","502556","393047","605352","353138","0b6c72","e8ddbb","2e3844","e9f4fd","eee3cb","ffe1af","e5fff4","f2e3ca","fff5da"]
const LENS=["ff3517","ff4024","ff4019","ff437a","ff2259","ff4b24","ff7921","ff3d1c","ffb253","ff3019","6dcfff","ffa719","ff9921","05efed","71ffe7","ff6226"]
const GROUND=[true,false,true,false,false,true,true,false,false,false,false,false,false,false,false,false]
const BODY=[.781,.0,1.51,.0,.0,1.43,2.97,.0,.0,.0,.0,.0,.0,.0,.0,.0]
const SCALE=[1.,.86,1.,1.,1.,1.,1.,1.34,1.07,1.,1.04,.82,1.08,.87,.924,1.081]
const HIT=[.778,.796,1.062,.918,.86,1.41,2.87,3.25,3.47,.47,1.23,.89,3.04,1.217,1.294,.67]
const CORE=[.302,.235,.334,.351,.38,.518,.883,1.127,1.08,.232,.47,.283,1.117,.432,.399,.298]
const EYES=[
    Vector3(0,.012,-.573),Vector3(0,-.042,-.809),Vector3(0,.556,-.543),
    Vector3(0,.0,-.618),Vector3(0,0,-.684),Vector3(0,.121,-1.621),Vector3(0,.265,-3.491),
    Vector3(0,.08,-2.5),Vector3(0,.186,-2.087),Vector3(0,0,-.282),Vector3(0,-.44,-.881),Vector3(0,0,-.741),
    Vector3(0.,0.,-3.12),Vector3(0.,.021,-1.456),Vector3(.0,-.024,-1.241),Vector3(.0,-.043,-.579)
]
var joints={}
var rests={}
var legs=[]
var cables=[]
var role=0
var mat
var model
var anchor
var step_time=0.
var clock=0.
var seed_phase=.0
var forge
var travel=.0
var base_pitch=.0
var settled=false
var source
var size_mod=1.
var veil_nodes=[]
var spine=[]
var sweep=0.
var glow_time=0.

func init(bank,maker,kind,seed_val=0,custom={}):
    role=kind
    forge=maker
    anchor=at(self)
    size_mod=SCALE[kind]*float(custom.get("scale",1.))
    anchor.scale=Vector3.ONE*size_mod
    mat=forge.material(custom.get("paint",TINT[kind]),LENS[kind],custom.get("base",HIDE[kind]),.57 if kind<6 else .192,.71,.16)
    model=forge.mount(IDS[kind],anchor,mat)
    for child in model.get_children():
        joints[str(child.name)]=child
        rests[str(child.name)]=child.transform
    seed_phase=float(seed_val)*2.358
    if GROUND[kind]:add_legs()
    if role==7:make_train()
    return self


func at(parent):
    var n=Node3D.new()
    parent.add_child(n)
    return n


func add_legs():
    var biped=role==2
    var multiplier=[1.,1.,1.,1.,1.,1.56,3.02][role]
    for s in [-1.,1.]:
        var rows=[0.] if biped else ([-.32,.0,.32] if role in [5,6] else [-.29,.29])
        for j in rows.size():
            var rear=rows[j]
            var thigh=forge.mount("biped_thigh" if biped else "link",self,mat)
            var shank=forge.mount("biped_shin" if biped else "tibia",self,mat)
            var shoe=forge.mount("biped_sole" if biped else "boot",self,mat)
            var hip=Vector3(s*.19,-.425,.0) if biped else Vector3(s*.468,-.15,rear)
            var foot=Vector3(s*.255,-1.36,.02) if biped else Vector3(s*1.073,-.705,rear*2.6)
            if role in [5,6]:
                hip.y*=.29
                foot.y=-BODY[role]/multiplier+.079
                if rear==.0:foot.x*=1.21
            var phase=fmod(j*.5+(0. if s>.0 else .5),1.)
            legs.append({"a":thigh,"b":shank,"c":shoe,"hip":hip*multiplier,"tip":foot*multiplier,
                 "pole":FWD if biped else Vector3(s*.61,.95,rear*.56).normalized(),"scale":multiplier,
                 "shift":phase,"left":s,"from":Vector3.ZERO,"target":Vector3.ZERO,"world":Vector3.ZERO,
                 "normal":UP,"clock":1.,"ground":0.,"knee":Vector3.ZERO})


func pose(key,r=Vector3.ZERO,off=Vector3.ZERO,sc=Vector3.ONE):
    if not joints.has(key):return
    var rest=rests[key]
    joints[key].transform=Transform3D(Basis.from_euler(r)*rest.basis*Basis.from_scale(sc),rest.origin+off)


func eye_pos():
    return anchor.to_global(EYES[role])


func limb(n,a,b,pole,thickness):
    var up=(a-b).normalized()
    var side=pole.cross(up)
    if side.length_squared()<.0004:side=Vector3.RIGHT
    side=side.normalized()
    var frame=Basis(side,up,side.cross(up))
    n.transform=Transform3D(frame*Basis.from_scale(Vector3(thickness,maxf(.012,a.distance_to(b))/.5,thickness)),a)


func feet(dt,vel,world):
    var biped=role==2
    var vx=(vel*FLAT).limit_length(6.)
    var pace=clampf(vx.length(),.0,7.)
    var boost=0. if role!=6 else .47
    step_time+=dt*(.97+pace*.286)/(1.+boost)
    travel=lerpf(travel,clampf(pace*.39,.0,1.),1.-exp(-6.*dt))
    var rot=global_basis.orthonormalized()
    var inv=rot.transposed()
    var origin=global_position
    var period=.205 if biped else (.192+boost*.15)
    for leg in legs:
        var dest=origin+rot*leg.tip
        var current=leg.world
        var err=(current-dest).length()
        var step=fposmod(step_time+leg.shift,1.)
        var scale_l=leg.scale
        var lifted=leg.clock<1.
        var want_step=(err>.215*scale_l and step<.48) or err>.61*scale_l
        if not settled or (not lifted and want_step) or err>2.64*scale_l:
            var pt=dest+vx*period*.91
            var result={}
            if world:
                result=world.trace(pt+UP*(.76*scale_l),pt-UP*(1.39*scale_l))
            if result:
                pt=result.position+UP*(.153 if biped else .092*scale_l)
                leg.normal=result.normal
            leg.from=current
            leg.target=pt
            leg.clock=1. if not settled or err>2.64*scale_l else 0.
        leg.clock=minf(1.,leg.clock+dt/period)
        var f=smoothstep(.0,1.,leg.clock)
        leg.world=leg.from.lerp(leg.target,f)+UP*sin(PI*f)*(.24 if biped else .272*scale_l)
        var a=leg.hip+anchor.position
        var b=inv*(leg.world-origin)
        var along=(b-a).normalized()
        var pole=leg.pole
        var middle=pole-along*pole.dot(along)
        if middle.length_squared()<.0001:middle=FWD
        var length_l=(.536 if biped else .714)*scale_l
        var bend=sqrt(maxf(.013,length_l*length_l-(a-b).length_squared()*.25))
        var knee=(a+b)*.5+middle.normalized()*bend
        leg.knee=knee
        limb(leg.a,a,knee,pole,scale_l)
        limb(leg.b,knee,b,pole,scale_l)
        var up=inv*leg.normal
        var side=up.cross(Vector3.BACK).normalized()
        if side.length_squared()>.001:
            leg.c.transform=Transform3D(Basis(side,up,side.cross(up)).scaled(Vector3.ONE*scale_l),b)
        else:leg.c.position=b
    settled=true


func animate(dt,vel,wind,impact,kick,world=null,mode=0):
    clock+=dt
    var t=clock+seed_phase
    var z=sin(t*2.31)
    var press=clampf(wind,.0,1.)
    var flap=sin(t*5.81)
    var bank=clampf(vel.dot(global_basis.x)*.026,-.47,.47)
    mat.set_shader_parameter("impact",impact*(.216 if role in [6,7,8,12] else .718))
    mat.set_shader_parameter("luminosity",.467+press*.833+kick*.181)
    if GROUND[role]:
        anchor.position.y=.015*z+sin(step_time*TAU*2.)*.038*travel+.027*kick
        anchor.rotation=Vector3(.086*kick-.042*press,sin(step_time*TAU)*.08*travel,-bank*.4)
        feet(dt,vel,world)
    else:
        anchor.rotation=Vector3(.049*z+.125*kick,.0,-bank+.065*flap)
    match role:
        0:
            for s in [-1.,1.]:
                var lift=.111*sin(t*3.19+s)+.53*press-.178*kick
                pose("clawL" if s<0 else "clawR",Vector3(lift,-s*(.064+.26*press),s*.143),FWD*kick*.23)
        1:
            var sweep_w=flap*.313-.24*press+.094*kick
            pose("wingL",Vector3(.0,.0,-sweep_w))
            pose("wingR",Vector3(.0,.0,sweep_w))
        2:
            pose("bell",Vector3(.04*z,.086*cos(t),bank))
            for s in [-1.,1.]:
                var walk=sin(step_time*TAU)*s*.52*travel
                var aim=lerpf(walk-.437,.331,press)-kick*.43
                pose("armL" if s<.0 else "armR",Vector3(aim,-s*.11,s*(.023+press*.32)))
        _:special_motion(dt,t,press,kick,mode)


func special_motion(dt,t,wind,kick,phase):
    sweep+=dt*(1.+wind*3.+phase*.31)
    match role:
        12:
            for j in 4:
                pose("orbit"+str(j),Vector3(.087*sin(t+j*2.11),.216*cos(t*.896+j*2.13),sweep*(.18+.094*j)*(1. if j%2==0 else -1.)),FWD*(wind*.32-kick*.27))
            for j in 8:
                var a=(j+.5)*PI*.25
                var tilt=.189+.271*cos(t*1.73+a)-wind*.561+kick*.26
                var axis=Vector3(cos(a),sin(a),0.)
                pose("ray"+str(j),axis*tilt+Vector3(.0,.0,.13*sin(t*1.641)+.27*wind),FWD*(wind*.414-kick*.219),Vector3.ONE*(1.+.077*phase))
            for j in 5:pose("mail"+str(j),Vector3(.131*sin(t*1.83+j*.47),.0,.196*cos(t*1.16-.49*j)))
        13:
            var lift=.31*sin(t*3.316)-.31*wind+.18*kick
            pose("finL",Vector3(.097,.096*wind,-lift))
            pose("finR",Vector3(.097,-.096*wind,lift))
            for j in 6:
                var off=sin(t*4.1-j*.42)*(.01+.033*j)
                pose("spine"+str(j),Vector3(.0,.153*cos(t*4.1-j*.42),.0),X*off)
        14:
            pose("spiral",Vector3(.0,.0,-sweep*1.034))
            for j in 8:
                var a=TAU*(j+.5)/8.
                var tilt=sin(t*2.04+j*.77)*.36+.41*wind
                pose("leaf"+str(j),Vector3(cos(a)*tilt,sin(a)*tilt,.27*sin(t+j)))
        15:
            pose("rotor",Vector3(.0,sweep*3.8,.0))
            pose("tagL",Vector3(.153+.174*sin(t*4.3),.0,-.19*cos(t*5.33)))
            pose("tagR",Vector3(-.153+.21*cos(t*3.73),.0,.21*sin(t*3.03)))
        3:
            var pulse=sin(t*3.161)
            pose("crown",Vector3(.0,sweep*.36,.0),UP*(.081*pulse),Vector3(1.-pulse*.07,1.+pulse*.17,1.-pulse*.07))
            for i in 8:
                var a=TAU*(i+.5)/8.
                var u=cos(t*1.65+i*.94)*.36
                pose("frill"+str(i),Vector3(u*cos(a),.11*sin(t*2.46),-u*sin(a)))
        4:
            pose("halo",Vector3(.0,.0,sweep*.65+kick*.4))
            pose("rotor",Vector3(.0,.0,-sweep*.814))
        5,6:
            pose("hat",Vector3(.0,sweep*.38,.0))
            pose("face",Vector3(.0,.0,-.12*wind+.036*sin(t)),Vector3.FORWARD*(wind*.115-.167*kick))
            for i in [-1.,1.]:
                pose("paddleL" if i<.0 else "paddleR",Vector3(.076*sin(t*1.57+i)+.31*wind-.317*kick,-.076*i,i*.215*wind),UP*wind*.26)
        7:
            pose("jaw",Vector3(-.163-.44*wind-.133*sin(2.11*t)+.18*kick,.0,.0))
            pose("pearl",Vector3(.0,.0,sweep*1.8),FWD*wind*.456,Vector3.ONE*(.97+.144*wind))
            for s in [-1.,1.]:
                var breeze=.218*sin(2.46*t+s*.254)
                pose("whiskerR" if s>.0 else "whiskerL",Vector3(breeze,.139*sin(t*2.1),s*(.19*sin(t*1.31)+wind*.247)))
                pose("maneR" if s>.0 else "maneL",Vector3(-.074+sin(t*3.11)*.14,s*(.136+wind*.68-kick*.18),s*breeze*.39))
            undulate(t,wind,phase)
        8:
            pose("dial",Vector3(.0,.0,sweep*.61+kick*.18),FWD*wind*.26)
            pose("nimbus",Vector3(.0,.138*sin(t*.61),-sweep*.22),UP*sin(t*.84)*.34)
            for s in [-1.,1.]:
                var suffix="R" if s>0. else "L"
                pose("arm"+suffix,Vector3(.17+sin(1.38*t+s*.91)*.17+.76*wind-.37*kick,.11*s,s*(.43*wind+.06*cos(t*.89))))
                for j in range(3):
                    var wing=sin(t*1.93-j*.611)*.195+.36*wind-.133*kick
                    pose("pinion"+suffix+str(j),Vector3(.07*sin(t),-s*(.079*j+wing*.94),s*(wing*.68+.134*phase)))
        9:
            pose("rotor",Vector3(.0,.0,sweep*3.15))
        11:
            var flutter=sin(t*5.14)*.71+.147*wind
            pose("wingL",Vector3(.0,-.23*wind,-flutter))
            pose("wingR",Vector3(.0,.23*wind,flutter))
        10:
            var flap=sin(t*4.14)*.47+wind*.38-.27*kick
            for s in [-1.,1.]:
                pose("wingR" if s>0. else "wingL",Vector3(.16*flap,.22*s*wind,s*flap))
                pose("talonR" if s>.0 else "talonL",Vector3(.56*wind+sin(t*2.34)*.16,.22*s,.0))


func make_train():
    for j in 22:
        spine.append(forge.mount("courier_tail" if j==21 else "courier_link",anchor,mat,1,j<13))
    undulate(.0,.0,0)


func undulate(t,wind,phase):
    var center=Vector3(.0,.0,.866)
    var back=Vector3.BACK
    var side=X
    var tall=UP
    var taper=1.
    for j in spine.size():
        var u=j/float(spine.size()-1)
        var amplitude=smoothstep(.0,.27,u)
        var twist=u*8.45-t*(1.93+.13*phase)
        var horizontal=sin(twist)*amplitude*1.42
        var tilt=(cos(twist-.72)*.673+.138+.23*sin(t*.773))*amplitude
        var direction=Basis(UP,horizontal)*Basis(X,-tilt)*Vector3.BACK
        var forward=(back+direction).normalized()
        side=(side-forward*forward.dot(side)).normalized()
        tall=forward.cross(side).normalized()
        var factor=(1.-smoothstep(.24,1.,u)*.68)*(.97+.046*cos(twist*1.76)+wind*.053)
        var at_center=center+back*taper*.823+forward*factor*.86
        var twist_body=Basis(Vector3.BACK,.164*cos(twist*.7))
        spine[j].transform=Transform3D(Basis(side,tall,forward)*twist_body*Basis.from_scale(Vector3(factor,factor,factor*1.179)),at_center)
        taper=factor
        center=at_center
        back=direction
