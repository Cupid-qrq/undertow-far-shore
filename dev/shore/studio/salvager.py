"""Lin Xiaoman, deck and salvage suit. Articulated in metres in the game.

Section tables are in millimetres at rest. The helmet has its own polarised
visor, movable beacon and rear cable sockets. Boot and glove pivots are at the
ankle and wrist rather than at the centre of their bounding boxes.
"""
from identity import *


def shell(d,points,c,folds=0.,power=.9,n=32):
    # Vary the panel radius along the seam instead of adding floating creases.
    slices=[]
    for i,(y,w,h,z,*rest) in enumerate(points):
        r=np.arange(n)*tau/n
        width=np.cos(r)
        depth=np.sin(r)
        a=folds*(np.sin(2*r+.52*i)*.41+np.cos(7*r+.77*i)*.22+np.sin(4*r-1.93*i)*.31)
        x=np.sign(width)*np.abs(width)**power*(w*.5+a)+(rest[0] if rest else 0.)
        zz=np.sign(depth)*np.abs(depth)**power*(h*.5+a)+z
        slices.append(np.column_stack([x,np.full(n,y),zz]))
    d.loft(slices,c)


def seam(d,a,b,r=3.1,c="seal"):
    d.cable([a,(np.array(a)+np.array(b))*.5,b],r,c,6)


def pipe(d,curve,r,colour="rubber",rib=False,count=19):
    d.cable(curve,r,colour,12,steps=38)
    if rib:
        from scipy.interpolate import CubicSpline
        knots=CubicSpline(np.linspace(0.,1.,len(curve)),np.array(curve,float))(np.linspace(.016,.977,count+2))
        for j in range(1,count+1):
            q=knots[j]
            v=unit(knots[j+1]-knots[j-1])
            d.tube(q-v*r*.174,q+v*r*.174,r*1.12,"band" if j%5 else "steel",n=12)


def yband(d,y,w,h,z,size,c):
    shell(d,[(y-size,w-5,h-5,z),(y-size*.72,w,h,z),(y+size*.72,w,h,z),(y+size,w-5,h-5,z)],c,0.,.82)


def helmet(d):
    with d.group((0,1634,-25),joint="helm"):
        d.sphere((0,5,13),(296,296,311),"ink",(-4,0,0),n=44,m=30,power=.87)
        d.sphere((0,13,18),(299,306,316),"ivory",(-6,0,0),n=48,m=28,power=.84)
        # Double pressure seal and rounded visor.
        for offset,w,h,r,mat in [(9,294,257,216,"paint"),(3,290,247,218,"band"),(-7,282,236,212,"ash"),
                (-14,274,228,211,"brass"),(-20,268,218,210,"rubber"),(-28,260,204,201,"darkglass")]:
            d.sphere((0,offset*.196,-53+offset),(w,h,r),mat,(-4,0,0),n=44,m=25,power=.806)
        # Crown stripe and housing.
        d.cable([(0,126,-95),(0,154,-52),(0,165,4),(0,151,91),(0,124,123)],12.,"orange",10,23)
        for s in [-1,1]:
            d.cable([(s*43,131,-91),(s*44,151,-46),(s*43,161,4),(s*42,143,93),(s*40,114,125)],2.9,"steel",7,23)
            with d.group([s*103,114,-54],r=(0,s*-17,s*-31)):
                d.box([0,0,0],[52,36,109],"soot",12,n=3)
                d.box([0,6,-9],[45,29,96],"paint",8)
                d.tube([0,-1,-39],[0,-1,-62],16,"brass",20,3.)
                d.tube([0,-1,-61],[0,-1,-65],13,"darkglass",20,1.)
                d.tube([0,-1,-63],[0,-1,-66],9,"lamp",28)
            # Comms pods and ribbed cheek plates.
            p=np.array([s*126.,.0,9.])
            for shift,w,c in [(20,87,"ink"),(32,78,"nick"),(38,72,"paint"),(43,57,"ivory"),(48,48,"band"),(51,34,"steel"),(53,27,"darkglass")]:
                d.tube(p+s*X*(shift-16),p+s*X*shift,w,c,28,2.6)
            d.ring(p+s*X*53,X,21,2.1,"aqua",32,6)
            bolt_ring(d,p,64.,38.5,s*X,6,3.)
            emblem(d,p+s*X*55,12.,s*X,"logo")
            d.bar([s*150,-39,-7],[s*114,-109,-99],26,21,"band",6)
            d.tube([s*121,-60,-34],[s*148,-60,-34],16,"brass",16,1.8)
            d.box([s*119,-76,54],[53,63,66],"ivory",17,(12,0,s*13))
            d.tube([s*115,-93,47],[s*113,-118,61],20,"band",20,3.)
            d.tube([s*116,-104,55],[s*115,-117,60],16,"ochre",20,2.)
            with d.group([s*85.,-97.,-111.],r=(12,25*s,0)):
                d.box([0,0,0],[59,55,41],"paint",11)
                d.box([0,-2,-12],[42,43,29],"ink",7)
                for y in range(-13,14,9):d.box([0,y,-27],[34,3,3],"ash",1.)
        # Chin regulator gasket.
        d.prism([(-59,-98),(-46,-119),(-24,-137),(26,-137),(59,-103),(43,-85),(-44,-85)],-149,-92,"ivory","z",7)
        d.box((0,-102,-146),(81,37,22),"band",9,(7,0,0))
        d.box((0,-101,-155),(64,22,9),"ink",3.)
        for k in range(-3,4):d.box((k*8,-101,-161),(3.5,16,7),"ash",.8)
        d.bar([-45,-83,-148],[45,-83,-148],5.,4.,"aqua",1.)
        d.box((0,127,-94),(95,26,42),"ink",7.)
        d.box((0,132,-98),(89,23,42),"salt",6.)
        mark(d,"E G R E T",(0,131,-119.6),12.4,"ink",-X,Y)
        d.box((0,-22,160),(133,71,34),"band",12.)
        d.box((0,-24,176),(101,42,13),"orange",5.)
        mark(d,"07",(0,-23,183),35.,"logo",X,Y)
        for i in [-1.,1.]:d.box([i*55.,-24.,181.],[8.,36.,7.],"redhot",2.)
        d.tube([155,43,37],[168,184,52],3.7,"soot",10)
        d.tube([155,38,37],[160,102,44],7.7,"steel",14,1.)
        d.tube([166,176,50],[168,192,52],5.3,"paint",14,1.4)
        d.sphere([168,191,52],9.4,"amber",n=12,m=6)


def torso(d):
    with d.group((0,1027,0),joint="upper"):
        curves=[(-92,305,222,11),(-41,291,212,7),(2,283,205,6),(29,279,199,3),
                (42,294,203,5),(57,274,197,4),(81,271,193,1),(99,279,203,-1),
                (128,276,204,-8),(172,295,214,-2),(202,307,222,-4),(262,361,255,-17),
                (307,362,254,-17),(375,352,231,-7),(404,354,209,-3),(436,309,210,4),(461,234,181,3)]
        shell(d,curves,"cloths",7.)
        shell(d,[(83,289,213,4),(99,311,233,-4),(130,310,239,-5),(256,370,276,-9),
                 (367,377,255,-1),(405,369,233,0),(443,327,216,2),(468,254,191,3)],"weave",3.,.73)
        for j in range(5):
            y=119.+36.*j
            d.box([0,y,-121.-.22*(y-118.)],[177+j*12,31,23],"strap",7.,(7.,0,0))
            for k in range(-2,3):
                d.box([k*38.,y,-133.-.22*(y-118.)],[27.,19.,8.],"rubber",2.6,(7.,0,0))
        # Human-readable transponder and compass.
        with d.group((0,321,-147),(-12,0,0)):
            d.box(O,[149,107,34],"band",16.)
            d.box([0,1,-15],[142,96,18],"salt",9.)
            d.box([0,2,-25],[127,78,9],"ink",5.)
            d.box([-23,4,-29],[64,48,6],"darkglass",4.)
            d.box([34,18,-29],[32,16,8],"paint",2.)
            for i in range(3):d.box([23+i*10,-11,-29],[7,22,6],"mint" if i==0 else "nick",1.6)
            mark(d,"07",(-23,1,-33.1),35.,"aqua",-X,Y)
            mark(d,"LIN",(33,18,-34.),11.,"logo",-X,Y)
            for x in [-59,59]:
                for y in [-31,31]:d.fastener((x,y,-31),-Z,3.8)
        for side in [-1.,1.]:
            s=side
            # Inflatable shoulder yoke wraps under the life support pack.
            path=[(s*77,85,-89),(s*104,166,-123),(s*126,294,-106),(s*138,398,-86),
                  (s*131,445,-53),(s*118,463,11),(s*119,422,95),(s*107,363,116)]
            pipe(d,path,43.,"paint")
            pipe(d,[(s*62,92,-119),(s*79,179,-143),(s*96,301,-148),(s*106,413,-111),(s*101,469,-77),(s*95,493,-13)],4.3,"band")
            y=233.
            with d.group([s*119,y,-158],(0,7*s,s*-9)):
                d.box([0,2,4],[85,65,32],"strap",6.)
                d.box([0,3,-12],[61,57,9],"ink",4.)
                d.box([0,13,-16],[47,23,8],"warning",2.)
                d.box([0,-6,-16],[42,8,8],"nick",2.)
            d.bar([s*127,340,-154],[s*142,410,-122],45,12,"pearl",3.,up=-Z)
            d.bar([s*129,368,-143],[s*131,391,-131],33,14,"lamp",2.,up=-Z)
            d.tube([s*99,157,-124],[s*99,157,-173],21,"band",17,2.)
            d.tube([s*99,157,-155],[s*99,157,-178],16,"nick",17,2.)
            d.ring([s*99,157,-178],Z,11,2,"aqua",20,5)
            for j in range(2):
                d.bar((s*124,242+j*58,-94),(s*132,244+j*62,99),28,33,"rubber",6)
            # Supply hoses end at the quick coupling beneath the ear pods.
            pipe(d,[(s*115,490,34),(s*174,455,97),(s*194,393,137),(s*165,348,182),
                    (s*134,326,219)],15.6,"rubber",True,21)
            pipe(d,[(s*126,463,66),(s*161,461,98),(s*181,396,142),(s*157,346,182)],5.8,"brass")
        shell(d,[(435,208,192,4),(449,231,219,3),(467,221,219,-4),(511,177,178,-12),(545,169,154,-19)],"rubber")
        for h,r,c in [(466,139,"ink"),(482,148,"ash"),(491,147,"brass"),(499,137,"band"),(511,131,"nick")]:
            d.tube(Y*(h-9.)-Z*8.,Y*(h+7)-Z*8.,r,c,40,4.)
        for i in range(19):
            with d.group((0,493,-8),r=(0,i*360./19,0)):
                d.box([0,0,-144],[26,18,10],"ivory" if i%3 else "orange",2.4)
        # Backpack: frame, dual curved bottles, quick clips.
        d.box([0,274,157],[297,371,142],"night",32,n=3)
        d.box([0,296,211],[249,326,81],"steel",22)
        d.box([0,291,247],[194,339,59],"ivory",17.)
        d.box([0,288,262],[146,302,43],"band",11.)
        d.box([0,311,281],[116,214,33],"paint",9.)
        d.box([0,265,296],[112,41,10],"soot",4.)
        mark(d,"EGRET",(0,266,302.),23.1,"logo",X,Y)
        mark(d,"07",(0,339,298.5),91.,"logo",X,Y)
        for i in range(3):d.box((0,173.+i*13.,286.),(73.,7.,9.),"aqua" if i else "warning",2.)
        for s in [-1.,1.]:
            a=np.array([s*126,118,213])
            d.spindle([(8,19),(15,36),(42,45),(268,45),(283,39),(289,26),(294,18)],"ivory",24,a,Y)
            for offset,m,h in [(33,"paint",38.),(101,"band",34.),(199,"band",34.),(249,"paint",35.)]:
                d.tube(a+Y*offset,a+Y*(offset+h),49,m,20,2.)
            d.tube(a+Y*287,a+Y*319,21,"ink",16,1.5)
            d.box(a+[0.,318.,2.],[54,17,31],"cherry",3.)
            for h in [117,214]:d.box(a+[0,h,49.],[36,40,13],"nick",4.)
            d.ring(a+Y*53.,Y,47.,2.1,"brass",24,6)
            d.box([s*86.,290,269.],[21,193,19],"band",7.)
            for h in [221,368]:d.box([s*86.,h,281.],[9,32,8],"lamp",2.7)


def harness(d):
    with d.group([0,933,0],joint="pelvis"):
        d.sphere([0,32,22],[351,241,264],"weave",n=31,m=17,power=.72)
        yband(d,83,366,259,0,41,"rubber")
        yband(d,86,380,269,1,21,"strap")
        for side in [-1.,1.]:
            s=side
            d.bar([s*36,93,-125],[s*46,-68,-68],44,22,"band",7,up=-Z)
            with d.group((s*154,54,-101),r=(6,s*-34,2)):
                d.box(O,[103.,146.,51.],"strap",13.)
                d.box([0,32,-26],[107.,71.,17.],"weave",7.)
                d.box([0,8,-34],[29.,114.,11.],"seal",2.7)
                d.box([0,3,-43],[38.,41.,12.],"ash",4.)
                d.box([0,4,-51],[28.,19.,6.],"paint",1.8)
            with d.group((s*149,59,98),r=(6,s*42,-4)):
                d.box(O,[108.,123.,66.],"rubber",13.)
                d.box([0,-6,36],[88.,91.,22.],"band",8.)
                d.box([0,31,52],[69.,14.,7.],"warning",2.)
            d.ring((s*74,46,-135),Z,23.,4.,"brass",18,6,1.3)
        d.box([0,72,-121],[122,95,37],"band",11.)
        d.box([0,77,-139],[102,63,19],"nick",7.)
        d.box([0,77,-146],[83,45,14],"ink",4.)
        d.box([0,77,-153],[64,19,6],"paint",1.)
        mark(d,"LIFT",(0,77,-157.),14.1,"logo",-X,Y)


def arm(d,s,key):
    x=231.*s
    with d.group([x,1400,2],joint="arm"+key):
        shell(d,[(53,43,44,0),(42,83,92,0),(19,126,143,0),(-25,145,153,0),(-43,158,154,7),(-77,148,154,-4),
                 (-99,153,148,-4),(-141,144,133,3),(-163,150,142,-4),(-190,141,142,4),(-206,134,126,-4),
                 (-222,126,136,2),(-247,125,114,-2),(-275,123,126,-4),(-307,118,119,4),(-329,107,104,5)],"cloths",7.4)
        d.sphere([s*16.,-16.,0.],[151.,176.,169.],"paint",n=23,m=14,power=.79)
        d.sphere([s*41.,-27.,0.],[123.,146.,176.],"ivory",n=24,m=13,power=.714)
        d.tube([s*73.,-29.,-.0],[s*106.,-29.,.0],53.,"ink",24,4.)
        d.tube([s*101.,-29.,.0],[s*109.,-29.,.0],48.,"night",24,2.)
        d.ring([s*109,-29.,.0],X,42,2.3,"steel",24,6)
        if s>0:emblem(d,[s*109.5,-29.,.0],28.,s*X,"paint")
        else:mark(d,"07",[s*110.,-29.,0.],52.,"ivory",Z,Y)
        yband(d,-138,160,156,-4,12,"pearl")
        yband(d,-188,148,146,1,18,"strap")
        d.bar([s*56.,-107.,.0],[s*72.,-247.,25.],18.,17.,"seal",3.,up=X)
        d.sphere([s*8.,-304.,18.],[123.,133.,118.],"rubber",n=22,m=13)
        d.sphere([s*18.,-307.,49.],[119.,130.,98.],"band",n=16,m=9,power=.8)
        d.tube([s*39.,-309.,26.],[s*81.,-309.,26.],33,"steel",16,2.)
        d.tube([s*72.,-309.,26.],[s*86.,-309.,26.],24,"paint",16,2.)
    with d.group([x,1092,2],joint="fore"+key):
        shell(d,[(31,88,101,4),(4,114,108,4),(-23,129,130,8),(-61,144,137,9),(-78,143,141,12),
                 (-111,126,132,6),(-123,140,142,4),(-165,132,135,5),(-206,116,126,1),(-273,97,96,1)],"cloths",5.)
        yband(d,-145,144,143,2,81,"band")
        yband(d,-162,147,146,2,12,"steel")
        yband(d,-95,153,160,2,12,"strap")
        # Controller plate on outside.
        d.box([s*62,-138,4],[36,164,96],"ivory",14.)
        d.tube([s*70,-148,3],[s*84,-148,3],46,"band",26,3.)
        d.tube([s*81,-148,3],[s*86,-148,3],38,"darkglass",26)
        d.ring([s*86,-148,3],X,31.,1.5,"aqua",24,5)
        emblem(d,[s*87,-148,3],18.,s*X,"mint")
        d.box([s*72,-88,3],[19,14,73],"orange",4.)
        for a in [-223,-241,-256,-267]:
            yband(d,a,116-(abs(a)-223)*.49,115-(abs(a)-223)*.49,2,5,"nick" if a==-241 else "seal")
        d.tube((0,-261,0),(0,-299,0),45,"rubber",14,4.)
    with d.group([x,818,2],joint="hand"+key):
        d.sphere((0,-42.,-3.),[63.,102.,94.],"weave",n=15,m=8,power=.76)
        d.box([s*21.,-52.,.0],[32.,66.,82.],"rubber",8)
        d.box([s*35.,-52.,.0],[9.,54.,72.],"steel",4.)
        for j in range(4):
            z=-32.+21.*j
            a=[s*8.,-72.,z]
            b=[s*10.,-105.+j*1.,z-4.]
            c=[s*-8.,-123.+j*3.,z-3.]
            e=[s*-30.,-126.+j*5.,z-2.]
            for p,q in [(a,b),(b,c),(c,e)]:d.tube(p,q,12.,"rubber",10,3.)
            d.box((s*21.,-86.,z),(12.,28.,16.),"band",3.)
        d.tube((0,-23.,-39.),(-s*29.,-55.,-41.),16.,"rubber",10,4.)
        d.tube((-s*27.,-53.,-41.),(-s*40.,-75.,-24.),15.,"rubber",10,4.)


def legs(d,s,key):
    x=99*s
    with d.group([x,933.,0],joint="thigh"+key):
        profile=[(42.,125.,155.,17.),(18,166,213,14),(-41,185,226,4),(-67,188,226,8),(-112,193,222,-6),(-150,189,221,-8),(-184,176,211,-4),
            (-210,177,211,4),(-256,168,194,2),(-291,158,191,-4),(-321,161,178,3),(-342,149,176,-8),(-362,155,176,8),(-387,146,161,5),(-431,135,146,3)]
        shell(d,profile,"leather",8.)
        d.bar([s*42.,-59.,-92.],[s*45.,-344.,-67.],46.,16.,"strap",5.,up=-Z)
        yband(d,-106,204,236,-2,24,"band")
        yband(d,-249,181,213,-1,19,"strap")
        d.box((s*95.,-183.,-8.),(59.,192.,142.),"weave",16.,(-11,0,0))
        d.box((s*125.,-141.,-1.),(24.,99.,129.),"strap",9.,(-11,0,0))
        d.box((s*141.,-191.,4.),(16.,137.,37.),"rubber",4.)
        d.box((s*146.,-181.,1.),(21.,49.,53.),"nick",5.)
        d.box((s*154.,-185.,1.),(16.,26.,43.),"band",6.)
        d.box((s*129.,-238.,-38.),(18.,63.,24.),"paint",6.)
        d.sphere((0,-417.,2.),[148.,141.,161.],"seal",n=20,m=13)
        for u in [-1.,1.]:
            d.tube((s*u*41.,-417.,4.),(s*u*83.,-417.,4.),45.,"band",16,5.)
            d.tube((s*u*76.,-417.,4.),(s*u*87.,-417.,4.),27.,"ash",15,3.)
    with d.group([x,516.,0],joint="shin"+key):
        shell(d,[(32,139,148,4),(-22,137,154,8),(-69,146,174,19),(-98,159,176,23),(-161,144,167,26),
                (-189,146,153,22),(-231,132,141,8),(-273,118,130,5),(-310,128,136,2),(-356,128,130,4),(-405,112,123,3)],"weave",6.3)
        yband(d,-93.,163.,194.,16.,19.,"strap")
        yband(d,-182.,158.,178.,19.,22.,"rubber")
        yband(d,-231.,147.,157.,6.,14.,"nick")
        d.sphere((0,3.,-58.),(163.,199.,111.),"band",n=23,m=16,power=.805)
        d.sphere((0,4.,-85.),(141.,168.,74.),"ivory",n=24,m=14,power=.696)
        d.prism([(-43.,-42.),(-31.,52.),(-3.,69.),(42.,36.),(40.,-49.),(0.,-67.)],-126.,-108.,"paint","z",4.)
        for i in [-21.,-6.,9.]:d.box([0,i,-126.],[57.,6.,5.],"soot",1.)
        d.prism([(-44.,-162.),(-35.,-100.),(34.,-100.),(46.,-149.),(34.,-265.),(-27.,-254.)],-80.,-44.,"ash","z",8.)
        for i in range(3):
            d.box([0,-143.-26*i,-81],[53.-4*i,11.,8.],"band",2.2)
        yband(d,-284.,139.,145.,3.,11.,"paint")
        for yy in [-310.,-327.,-344.,-361.]:yband(d,yy,137.,146.,3.,7.,"band")
    with d.group([x,114.,0.],joint="boot"+key):
        d.sphere([0.,-1.,12.],[145.,183.,164.],"rubber",n=22,m=12,power=.67)
        d.sphere([0.,-46.,-63.],[155.,118.,301.],"band",n=25,m=15,power=.62)
        d.sphere([0.,-39.,-159.],[158.,83.,131.],"steel",n=20,m=12,power=.63)
        d.box([0.,-74.,-66.],[158.,41.,305.],"rubber",16.,n=4)
        d.box([0.,-93.,-63.],[151.,22.,304.],"soot",8.)
        for j in range(8):
            d.box([0.,-105.,-186.+j*36.],[148.,18.,21.],"rubber",4.)
        for j in range(4):
            d.box([0.,16.-j*7.,-62.-j*23.],[114.-j*8.,11.,16.],"strap",3.,(11,0,0))
        d.box([0,37,27],[137,38,118],"strap",11.)
        d.box([s*62.,29.,13.],[29.,36.,71.],"orange",4.)
        d.box([0,-23,90],[111.,17.,8.],"warning",3.)


def make():
    d=Forge("salvager",.001)
    helmet(d); torso(d); harness(d)
    for side,key in [(-1,"L"),(1,"R")]:
        arm(d,side,key); legs(d,side,key)
    d.save(20,.155)

if __name__=="__main__":make()
