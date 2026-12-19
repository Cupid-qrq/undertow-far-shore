extends Node3D

# All three studies share the same rig. The folded paper, radially cut
# pockets, and split tails are modelled in local space, animated at the joints.
const DYES=["61fbfc","ffbf50","ff548e"]
const WASH=["127c92","b03908","9c194f"]
const D=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const LANES=[-1,1,0]
var row=[]
var at0
var center
var s
var markers=[]
var petals=[]
var rings=[]
var bank
var end_burst=.0
var split=[]
var t0=0.


func plan(site,home):
    s=site
    at0=home
    bank=s.kit
    center=at0+Vector3(.0,2.041,-3.49)
    for i in range(3):
        bank.solid("song%d"%i,DYES[i],.24,.46,1.15)
        bank.solid("paper%d"%i,WASH[i],.41,.29,.176)
    bank.solid("vellum","fff1ca",.63,.14,.336)
    bank.solid("inkstone","102030",.343,.636,.076)
    bank.solid("thread","d08b39",.31,.793,.316)
    for i in range(3):
        for j in range(3):make_bird(i)
        var pos=perch(i)
        var marker=s.at(self,pos)
        markers.append(marker)
        var dye="song%d"%i
        for side in [-1.,1.]:
            s.part("filament",U*side*.013,Vector3.ONE*(.939+side*.032),"thread",Vector3(PI*.5,.0,.0),false,marker)
        for j in 12:
            var d=Basis(Z,j*TAU/12.)
            var pt=d.y*.496
            s.box(pt,Vector3(.031,.053,.025),dye if j%3==0 else "thread",d,false,marker)
        var halo=s.at(marker)
        s.part("filament",Z*.017,Vector3.ONE*.89,dye,Vector3(PI*.5,.0,.0),false,halo)
        rings.append(halo)
        var n=s.at(self,pos-U*(pos.y-home.y-.1))
        s.part("filament",Vector3.ZERO,Vector3.ONE*.833,dye,Vector3.ZERO,false,n)
        for j in range(7):
            var d=U*(.21*j+.08)
            s.box(d,Vector3(.011,.097,.017),"thread",Vector3.ZERO,false,n)
    for k in 64:
        var node=s.at(self)
        var dye="song%d"%(k%3)
        s.part("e",Vector3.ZERO,Vector3(.072,.166,.021),dye,Vector3(0.,.17,.381),false,node)
        s.part("e",D*.07,Vector3(.058,.157,.019),"vellum",Vector3(0.,.271,-.395),false,node)
        petals.append(node)
        node.visible=false
    for k in 54:
        var node=s.at(self)
        var h=float(k%5)*.027+.061
        s.box(Vector3.ZERO,Vector3(.014,h,.031),"song%d"%(k%3),Vector3.ZERO,false,node)
        s.box(U*h*.59,Vector3(.009,h*.17,.017),"vellum",Vector3.ZERO,false,node)
        split.append([node,Vector3.ZERO,.0,Vector3.ZERO,.83])
        node.visible=false


func make_bird(i):
    var n=s.at(self)
    var ink="paper%d"%i
    var glow="song%d"%i
    var body=s.at(n)
    var edges=[]
    var lens=s.at(n)
    var fence=s.at(n)
    var root=s.at(n)
    var crown=s.at(n)
    s.part("e",Z*.041,Vector3(.419,.61,.306),ink,Vector3(.371,0.,.0),false,body)
    var disc=Vector3(PI*.5,.0,.0)
    s.part("disc",Z*.16,Vector3(.471,.061,.471),"inkstone",disc,false,body)
    s.part("o",Z*.192,Vector3.ONE*.522,"thread",disc,false,body)
    s.part("filament",Z*.212,Vector3.ONE*.447,glow,disc,false,body)
    s.part("e",Z*.005+U*.331,Vector3(.094,.217,.171),"vellum",Vector3(.0,.0,.08),false,body)
    if i==0:
        s.box(Z*.229,Vector3(.064,.271,.038),glow,Vector3(.0,.0,-.741),false,body)
        s.box(Z*.239+U*.014+D*.079,Vector3(.024,.128,.042),"vellum",Vector3(.0,.0,-.741),false,body)
    elif i==1:s.part("o",Z*.237,Vector3.ONE*.239,glow,disc,false,body)
    else:
        for j in [-1.,1.]:s.box(Z*.246,Vector3(.051,.286,.04),glow,Vector3(.0,.0,j*.739),false,body)
    for k in [-1.,1.]:
        var a=s.at(body,D*.183*k)
        var fold=s.at(a,D*.18*k+U*.124)
        edges.append([a,fold,k])
        s.part("e",D*.106*k+U*.042,Vector3(.213,.384,.121),ink,Vector3(0.,0.,-.857*k),false,a)
        var q=D*.191*k+U*.129
        s.part("e",q,Vector3(.109,.487,.113),"vellum",Vector3(0.,0.,-.816*k),false,a)
        s.part("e",D*.031*k+U*.101,Vector3(.136,.508,.091),glow,Vector3(0.,.0,-.297*k),false,fold)
        s.part("e",D*.134*k+U*.052,Vector3(.137,.417,.083),ink,Vector3(.0,.0,-.837*k),false,fold)
        s.box(D*.179*k+U*.096,Vector3(.017,.361,.027),"thread",Vector3(.0,.0,-.819*k),false,fold)
        s.part("e",D*.131*k-U*.284,Vector3(.13,.289,.076),glow,Vector3(.0,.0,.416*k),false,root)
        s.part("e",D*.206*k-U*.392,Vector3(.061,.238,.057),"vellum",Vector3(.0,.0,.664*k),false,root)
    for l in 6:
        var d=Basis(Z,l*TAU/6.)
        s.part("e",d.y*.293,Vector3(.037,.066,.04),"thread",d,false,lens)
    s.part("filament",Vector3.ZERO,Vector3.ONE*.74,glow,disc,false,fence)
    s.part("filament",Vector3.ZERO,Vector3.ONE*.86,"thread",disc,false,crown)
    row.append({"node":n,"body":body,"key":i,"wings":edges,"root":root,"iris":lens,"mark":fence,"crown":crown,"event":-1})
    n.visible=false


func perch(i):
    return center+D*LANES[i]*1.325+U*(.426 if i==2 else .0)


func refresh():
    for b in row:
        b.node.visible=false
        b.event=-1
    for v in split:
        v[0].visible=false
        v[2]=.0
    end_burst=.0


func bound(w,dt):
    var beat=w.song_time/w.period
    var notes=w.script0
    var light=pow(maxf(.0,.5+.5*cos(TAU*beat)),4.)
    t0+=dt
    for b in row:b.node.visible=false
    var used=[0,0,0]
    for j in range(w.cursor,mini(notes.size(),w.cursor+12)):
        var item=notes[j]
        var left=item.at-w.song_time
        if left>2.:break
        var k=item.key
        if used[k]>=3:continue
        var b=row[k*3+used[k]]
        used[k]+=1
        var n=b.node
        n.visible=true
        b.event=j
        var f=clampf(left/2.,0.,1.)
        var q=perch(k)
        var turn=LANES[k] if k!=2 else (1. if j%2 else -1.)
        var fold=clampf(left,.0,1.)
        var z0=left*5.31+f*f*8.
        var par=.0 if left<.0 else sin(PI*f)
        n.position=q+D*turn*(par*1.067+2.51*f)+U*(f*(8.43 if k==2 else 4.21)+par*sin(f*8.+j)*.63)-Z*z0
        var sz=(.916+.729*f)*(.474+.526*smoothstep(.0,.33,2.-left))
        n.scale=Vector3.ONE*sz
        var flap=sin(beat*TAU*1.31+f*1.763)
        b.body.rotation.z=turn*fold*(.69*flap-.327)
        b.body.rotation.y=.439*fold*sin(beat*3.1416)
        b.iris.rotation.z=beat*.736
        b.root.rotation.z=.16*flap
        b.mark.rotation.y=fold*.623
        b.crown.rotation.y=-fold*.477
        for wing in b.wings:
            wing[0].rotation.x=(.17+flap*.594)*(.5+.5*fold)
            wing[0].rotation.z=wing[2]*(-.393+.36*absf(flap))
            wing[1].rotation.z=wing[2]*(-.41+.67*flap)
    for k in 3:
        markers[k].rotation.z=-beat*.077+TAU*k/3.
        rings[k].scale=Vector3.ONE*(1.+.147*light)
    end_burst=maxf(.0,end_burst-dt)
    for j in petals.size():
        var n=petals[j]
        var u=j*11.317+t0*(.23+fmod(j*.171,.361))
        var r=4.38+fmod(j*1.81,9.)
        var theta=fmod(3.11*j+t0*.199,TAU)
        n.visible=true
        var h0=2.61+sin(theta)*2.331+.43*sin(u)
        n.position=center+Vector3(r*cos(u),h0,-6.481+r*.52*sin(u))
        n.rotation=Vector3(u*.82,theta,u)
        n.scale=Vector3.ONE*(.671+.141*light+.341*end_burst)
    for j in split.size():
        var part=split[j]
        if part[2]<=.0:continue
        part[2]-=dt
        part[0].visible=part[2]>.0
        if not part[0].visible:continue
        var age=part[4]-part[2]
        part[0].position=part[1]+age*part[3]-U*age*age*4.13
        part[0].rotation.z=age*(10.+j*.63)
        part[0].scale=Vector3.ONE*minf(1.,part[2]*5.4)


func sweep(k,serial,perfect):
    var src=perch(k)
    for i in 18:
        var part=split[i+(serial%3)*18]
        var a=TAU*i/18.+serial*3.717
        var life=.377+.137*fposmod(i*7.1341,2.)
        part[0].visible=true
        part[0].position=src
        part[1]=src
        part[2]=life
        part[3]=Vector3(cos(a),sin(a)+.343,.62+sin(i*.763)*.731)*(1.946+.817*fposmod(i*3.79,2.))*(1.28 if perfect else 1.)
        part[4]=life
    end_burst=1. if perfect else .36
