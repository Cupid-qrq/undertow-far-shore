from forge import *

def hull(d, small=False):
    # Stations along the keel. Paired chines, spray strakes and cedar gunwales.
    if small:
        stations=[(-3.4,.046,.6,.59),(-2.83,.53,.514,.48),(-2.1,.79,.354,.21),(-1.06,.92,.31,.087),
                  (0,.94,.28,.06),(1.26,.92,.31,.062),(2.44,.79,.39,.12),(2.76,.68,.4,.18)]
        scale=.42
    else:
        stations=[(-9.3,.12,2.16,.95),(-8.77,.917,2.06,.71),(-7.31,1.96,1.85,.42),
                  (-5.37,2.63,1.68,.22),(-3.46,2.8,1.5,.085),(-1.4,2.86,1.46,.0),
                  (1.7,2.86,1.44,.0),(4.9,2.836,1.43,.05),(7.08,2.6,1.42,.127),(7.6,2.12,1.4,.22)]
        scale=1.
    rows=[]
    for z,w,h,b in stations:
        coords=[(.0,-1.4*scale),(.39,-1.26*scale),(.8,-.87*scale),(.983,h*.43),(.999,h),
                (.946,h),(.946,h-.28*scale),(0.,h-.28*scale)]
        if small:
            coords=[(.0,-.427),(.48,-.355),(.82,-.178),(.934,.057),(.99,h),(.91,h),(.64,-.091),(0.,-.1)]
        pts=coords+ [(-x,y) for x,y in reversed(coords[1:-1])]
        rows.append(np.array([[x*w,y+b*.25,z] for x,y in pts]))
    d.loft(rows,"paint" if not small else "teal",bevel=.009)
    for side in [-1,1]:
        def trace(y,x=1.,k=1.):return [np.array((side*w*x,h*k+y+b*.25,z)) for z,w,h,b in stations]
        for y,r,hue in [(0.,.09,"wood"),(-.174,.038,"salt"),(-.73,.109,"rubber")]:
            d.cable(trace(y*scale),r*scale,hue)
        if small:
            for i in range(3):
                d.cable(trace(-.134*i,1.,.28),.013,"wood",n=6)
            continue
        foot=trace(.0,.93)
        for i,q in enumerate(foot):
            d.tube(q,q+.79*Y,.038,"steel",10)
            d.tube(q+Y*.007,q+.144*Y,.078,"nick",12,.014)
            if i:
                prev=foot[i-1]
                count=max(1,round(np.linalg.norm(q-prev)/1.37))
                for j in range(1,count):
                    mid=q+(prev-q)*j/count
                    d.tube(mid,mid+.79*Y,.034,"ash",9)
        for dy in [.33,.78]:d.cable(trace(dy,.93),.028,"silver",7)
        for i in [3,4,6,7,8]:
            x,y,z=foot[i]
            d.ring((x+side*.369,.77,z),X,.411,.142,"rubber",28,9,1.12)
            d.ring((x+side*.55,.77,z),X,.389,.013,"ash",23,5)
            d.cable([(x,1.61,z-.32),(x+side*.257,1.35,z-.16),(x+side*.413,1.06,z)],.037,"wood")
    if small:
        for z in [-1.68,.13,1.67]:
            d.box([0.,.23,z],[1.57,.081,.31],"walnut",.018)
        for x in [-.41,-.21,0,.21,.41]:
            d.box([x,-.06,.21],[.196,.067,3.83],"wood",.012)
        d.tube((-.64,.31,1.8),(.18,.55,-1.73),.032,"walnut",8)
        d.box([.27,.57,-2.01],[.19,.051,.623],"ochre",.019,r=[3,-13,0])
        for i in range(4):
            d.ring((.21,.015+.055*i,.83),Y,.412+.023*sin(i),.044,"sandstone",22,6)
        return

def lifering(d,p,axis):
    with d.group(p,axis):
        d.ring(O,Z,.317,.091,"orange",32,12)
        d.ring(O,Z,.447,.013,"salt",32,5)
        for j in range(4):
            with d.group(O,(0.,0.,j*90.+45.)):
                d.tube([.32,-.079,.0],[.32,.079,.0],.096,"ivory",12)
                d.box([.428,0,0],[.054,.084,.036],"wood",.011)

def ship():
    d=Forge('egret')
    hull(d)
    d.box([0.,1.21,1.54],[5.11,.21,11.6],"moss",.061)
    for i in [-1.,1.]:
        d.box((i*2.287,1.296,1.33),(.227,.041,11.8),"salt",.009)
    d.shell([(-3.67,3.2,2.64,.18,2.5),(-3.11,3.95,2.81,.21,2.57),
             (.68,4.07,2.81,.21,2.57),(1.36,3.67,2.53,.21,2.55)],"ivory",.052)
    d.box([0.,1.48,-1.1],[4.11,.364,4.68],"teal",.077)
    for side in [-1,1]:
        for j in range(3):
            z=-2.58+1.04*j
            d.tube((1.93*side,2.97,z),(2.074*side,2.97,z),.332,"band",24,.035)
            d.tube((2.063*side,2.97,z),(2.084*side,2.97,z),.275,"lens",24)
            d.bar((side*2.08,3.352,z-.394),(side*2.08,3.352,z+.394),.18,.061,"paint",.017)
        d.box([side*2.013,2.343,.37],[.117,1.928,.84],"nick",.061)
        d.box([side*2.092,2.343,.37],[.051,1.837,.755],"band",.031)
        d.box([side*2.14,2.343,.37],[.035,1.745,.695],"salt",.013)
        d.box([side*2.17,2.826,.37],[.045,.43,.43],"darkglass",.019)
        lifering(d,[side*2.179,2.08,-1.49],[0,90*side,0])
        d.tube([side*1.97,1.44,1.723],[side*1.97,5.77,1.723],.163,"ash",21,.061)
        for k in range(6):
            d.tube([side*1.97,4.28+.17*k,1.728],[side*1.97,4.335+.17*k,1.728],.205,"ink",18)
        d.tube([side*1.97,5.47,1.723],[side*1.97,5.852,2.361],.183,"soot",21)
    d.box([0.,3.92,-1.2],[4.637,.23,5.88],"ink",.092)
    d.box([0.,4.072,-1.2],[4.686,.127,5.928],"orange",.044)
    d.box([0.,4.286,-1.5],[3.692,.52,3.77],"salt",.081)
    d.prism([(-3.21,4.31),(-3.51,5.764),(.436,5.764),(.28,4.31)],-1.766,1.766,"lens","x",.072)
    for x in [-1.73,-.86,0.,.86,1.73]:
        for s in [-1,1]:
            z=-3.23 if s<0 else .297
            d.bar((x,4.39,z),(x,5.79,z+s*.31),.08,.118,"ivory",.021)
    for side in [-1,1]:
        for z in [-3.21,-2.14,-1.,.312]:
            d.box((side*1.76,5.05,z),(.11,1.319,.091),"ivory",.019)
        d.tube((side*1.142,4.411,-3.28),(side*1.142,5.751,-3.51),.022,"ink",6)
        d.tube((side*1.532,5.861,-3.49),(side*2.58,5.86,-3.49),.038,"ink",7)
        d.sphere((side*2.54,5.87,-3.46),(.231,.188,.24),"redhot" if side>0 else "mint")
    d.box((0,5.83,-1.58),(4.23,.192,4.882),"salt",.081)
    d.box((0,5.958,-1.58),(4.114,.144,4.784),"paint",.054)
    for x in [-1.407,-.85,.85,1.407]:
        d.tube([x,6.142,-3.29],[x,6.142,-3.62],.173,"soot",12,.042)
        d.tube([x,6.142,-3.619],[x,6.142,-3.638],.139,"lamp",14)
    # Mast, weather instruments, bell and folding salvager.
    d.sphere([-.96,6.36,-1.7],[1.14,1.13,1.14],"ivory",n=32,m=16)
    d.ring([-.96,6.34,-1.7],Y,.568,.031,"steel")
    d.tube([0,5.84,-.69],[0,11.74,.1],.149,"salt",18,end=.06)
    for j in range(3):
        w=1.96-j*.397
        h=7.7+j*1.28
        d.bar([-w,h,-.45+.19*j],[w,h,-.45+.19*j],.096,.103,"salt",.021)
        for side in [-1,1]:
            d.tube([w*side,h,-.45+.19*j],[w*side,h+1.07,-.45+.19*j],.019,"steel",8)
            d.tube([w*side,h,-.45+.19*j],[0,h-.86,-.581+.19*j],.032,"ash",7)
    d.cable([(0,11.18,.0),(.029,8.71,2.91),(.08,7.03,5.88)],.027,"soot",steps=14)
    d.tube([0,11.73,.1],[0,12.,.1],.143,"redhot",14)
    d.tube([0.,1.31,5.88],[0.,8.21,5.88],.121,"ochre",10,end=.064)
    for s in [-1.,1.]:
        d.cable([(s*2.42,1.52,6.26),(s*1.15,4.56,6.),(0.,8.08,5.88)],.031,"ash",steps=11)
        d.box((s*1.28,1.77,3.27),(1.59,.85,1.22),"teal",.068)
        for i in range(4):
            d.box((s*1.28,1.433+i*.231,3.27),(1.69,.054,1.333),"moss",.021)
        for i in range(5):
            d.ring((s*1.22,2.243+i*.056,3.29),Y,.469-.014*i,.042,"sandstone",22,5)
        d.bar((s*1.83,1.34,6.23),(s*1.83,4.28,6.27),.234,.234,"ochre",.031)
        d.bar((s*1.83,3.87,6.27),(s*1.83,4.03,8.183),.155,.178,"ochre",.029)
        d.cable([(s*1.83,3.87,6.268),(s*1.83,3.604,7.319),(s*1.83,3.974,8.21)],.022,"soot")
    d.bar((-1.93,4.29,6.286),(1.93,4.29,6.286),.26,.21,"ochre",.031)
    d.tube([0,1.66,-4.91],[0,2.66,-4.91],.211,"steel",24,.057)
    d.tube([-.76,2.22,-4.91],[.76,2.22,-4.91],.372,"wood",24,.047)
    for x in [-.77,.77]:
        d.tube((x-.07,2.22,-4.91),(x+.07,2.22,-4.91),.42,"teal",22,.031)
    for j in range(8):
        d.ring([-.5+.132*j,2.22,-4.91],X,.353,.062,"sandstone",20,6)
    d.save(14,1.1)

if __name__=="__main__":
    ship()
    d=Forge("skiff")
    hull(d,True)
    d.save(14,.44)
