"""The last keeper of the archives. Traditional lacquer, ivory, suspended rings
and bronze needles. New wings move independently of the rotating dial.
"""
from fauna import *


def plumage(d,idx,saddle=0):
    tint="ivory" if idx%4 else "paint"
    run=4931+1290*cos(idx*.372)
    with d.group((1201+idx*96,319+219*sin(.431*idx),1378+117*idx),r=(11.,-2.+1.63*idx,59.7-idx*8.96)):
        d.shell([(-1438,756,307,137,0),(-311,1171,229,73,.0),
            (1223,1509,276,113,19),(2127,963,143,57,166),
            (2921,89,47,14,641)],"ivory",49.)
        d.prism([(0,-137),(1388,-379),(run*.61,-417),(run-433,134),
                (run+319,673),(run*.47,338),(1774,456),(176,339)],-147,173,tint,"z",51.,2)
        d.prism([(171,-86),(run*.53,-236),(run-424,411),(run*.48,146),(713,314)],
                -221,-169,"gold" if idx%2 else "paint","z",17.,1)
        d.prism([(1379,-21),(run*.55,-111),(run-995,289),(run*.5,47)],
                -261,-207,"amber","z",11.,1)
        d.bar([run*.371,-124,-248],[run*.481,-111,-248],42,56,"lamp",5.)
        for j in range(5):
            x=1487+367*j
            d.box((x,367-j*17,-124),(137,179,93),"brass",33.,r=(0,0,-37),n=1)
        d.tube((837,0,-164),(837,0,-297),208,"night",8,17)
        d.tube((837,0,-278),(837,0,-326),114,"ember",10,6)


def arm(d,s):
    with d.group(joint="armL" if s<0 else "armR",pivot=[2211,422,271]):
        d.sphere((2279,426,43),1188,"ink",n=16,m=9)
        d.tube((2323,367,174),(3031,-1611,211),429,"brass",18,38,end=321)
        d.tube((2583,-411,177),(2871,-1176,184),509,"ivory",14,63,end=472)
        d.sphere((3021,-1587,121),1014,"night",n=14,m=9)
        d.ring((3021,-1587,121),X,562,72,"gold",23,6)
        d.tube((3021,-1587,174),(3498,-1761,-1822),491,"paint",18,64,end=388)
        for j in range(6):
            p=np.array([3021,-1587,174])+np.array([477,-174,-1996])*(j/6.)
            d.tube(p,p-Z*112,506-j*18,"brass" if j%2 else "ivory",14,24)
        d.tube((3447,-1751,-1743),(3498,-1761,-2032),611,"gold",18,67)
        d.tube((3487,-1753,-1871),(3526,-1768,-2117),649,"ink",18,44)
        d.tube((3487,-1753,-1939),(3487,-1753,-2019),671,"amber",18,31)
        # Individually articulated-looking fingers curled round the sun pearl.
        d.sphere((3566,-1648,-2591),(1094,489,1206),"ivory",r=(12,0,0),n=16,m=9)
        for j in range(4):
            x=3141+273*j
            z=-2863+(j-1)**2*31
            joint=np.array([x,-1517,z])
            for k,delta in enumerate([(28,-63,-424),(-23,151,-269),(-24,276,-147)]):
                end=joint+np.array(delta)
                d.tube(joint,end,131-18*k,"ivory",12,21,end=116-k*16)
                d.sphere(end,211-27*k,"gold",n=10,m=6)
                joint=end
        d.tube((3111,-1627,-2467),(2763,-1361,-2574),173,"ivory",12,27)
        d.tube((2763,-1361,-2574),(2681,-1173,-2916),143,"gold",12,26,end=91)
        d.sphere((3417,-878,-2721),627,"ember",n=16,m=10)
        d.ring((3417,-878,-2721),Y,636,56,"gold",26,6)
        d.ring((3417,-878,-2721),Y,796,16,"lamp",24,5)


def seraph():
    d=Forge("seraph",.001,8175)
    d.sphere([0,0,166],[4312,4438,2961],"night",n=22,m=14,power=.86)
    d.spindle([(-2897,641),(-1753,1384),(-937,1517),(274,2307),
        (871,2274),(1431,1667),(1781,974)],"ivory",20,O,Y,bevel=103.)
    for h,rad in [(-2473,921),(-2279,1013),(-1996,1312),(1333,1771),(1614,1171)]:
        d.ring([0,h,0],Y,rad,91,"brass",32,6)
    # Lacquered skirt splayed into suspended paper strips.
    for j in range(12):
        with d.group(r=(0,j*30.,0)):
            with d.group((0,-1938,1179),(-7.+cos(j)*4.,9.,0.)):
                length=3167.+861*sin(4.21*j)
                d.prism([(-321,637),(-523,-412),(-701,-length*.63),(-341,-length+393),
                         (271,-length),(653,-length*.76),(471,-161),(301,521)],-164,136,
                        "ivory" if j%3==0 else "garnet","z",48.)
                d.bar((411,-416,137),(491,-length*.68,137),68,66,"gold",8.)
                d.prism([(-139,-676),(-441,-length*.614),(91,-length*.843),(184,-length*.479)],
                        141,179,"brass","z",13.)
                d.tube((0,-length*.919,0),(0,-length-446,0),42,"gold",8)
                d.sphere((0,-length-561,0),(136,371,136),"lamp",n=9,m=6)
    # The faceplate is a closed votive mask. A recorder glows in the breast.
    d.tube((0,1431,0),(0,2511,0),696,"ink",16,37)
    d.sphere((0,2652,0),(2451,2821,2231),"night",n=22,m=12)
    d.shell([(-1477,1027,914,356,2387),(-1241,1664,1587,463,2654),
             (-644,2147,2166,776,2791),(-236,2221,2427,761,2857)],
             "pearl",74,5)
    d.shell([(-1523,1467,419,103,2731),(-1090,2067,537,201,2804),
             (-531,2256,639,312,2917)],"garnet",36)
    for s in [-1.,1.]:
        with d.group(scale=(s,1,1)):
            d.cable([(43,2694,-1541),(417,2732,-1546),(711,2814,-1461),(1017,2966,-1141)],63,"amber",8,13)
            d.cable([(419,1921,-1454),(669,2067,-1354),(871,2411,-1033)],
                    [116,76,31],"gold",8)
            d.sphere([1143,2667,-119],[497,1771,1193],"paint",(0,0,9),n=16,m=10)
            d.tube((1061,2924,-149),(1471,3031,-179),687,"gold",21,41)
            d.tube((1466,3021,-158),(1534,3018,-164),463,"ink",16,21)
            d.ring((1533,3021,-136),X,403,46,"amber",21,6)
            d.cable([(1242,3021,127),(1593,4012,196),(1732,4421,537),(2174,5133,863)],
                    [278,234,142,13],"brass",12)
            for j in range(4):
                angle=j*21.
                with d.group([1133,2973,126],(0,-j*11,angle)):
                    d.tube((0,0,0),(1351,671,333),236,"paint" if j%2 else "ivory",9,18,end=47)
                    d.tube((1313,646,323),(1567,744,391),113,"gold",9,end=11)
            d.cable([(1463,2583,-188),(1609,1417,47),(2671,781,541),(3674,518,1049)],81,"gold",9,18)
            d.tube((1913,443,-91),(2623,672,79),743,"ivory",18,56)
            d.sphere((2319,644,-113),[1514,1476,1599],"paint",n=18,m=9)
            d.ring((2372,698,-671),Z,596,117,"gold",18,7)
            d.tube((2372,698,-664),(2372,698,-991),381,"night",18,41)
            d.ring((2372,698,-997),Z,316,47,"lamp",22,8)
            arm(d,s)
            for i in range(3):
                with d.group(joint=f"pinion{'R' if s>0 else 'L'}{i}",pivot=[1125,611,814]):
                    for slot in range(4):plumage(d,i*4+slot)
            # Long bowed whiskers echo the lines of the commuter bridge.
            for i in range(3):
                h=i*566
                d.cable([(1163,2112,811),(2376,2796,941),(3936,2028+h,2764),
                         (5281,-1247+2*h,3991),(6256,-2762+h,4589),(8163,-1679+h,5378)],
                         64 if i!=1 else 33,"brass" if i%2 else "amber",7,29)
    with d.group(joint="dial",pivot=(0,189,-957)):
        d.tube((0,186,-763),(0,186,-1633),1481,"night",36,99)
        d.tube((0,186,-1466),(0,186,-1841),1339,"brass",36,43)
        d.ring((0,186,-1846),Z,1246,164,"ivory",39,7)
        d.ring((0,186,-1881),Z,1001,143,"ink",31,8)
        d.ring((0,186,-1903),Z,922,63,"amber",34,7)
        d.sphere((0,186,-1735),(1791,1791,952),"ember",n=25,m=14)
        d.sphere((0,186,-2077),(846,846,516),"pearlhot",n=21,m=12)
        for i in range(12):
            with d.group((0,186,-1811),(0,0,i*30.)):
                d.box((0,1517,0),(214,433,261),"paint",69)
                d.box((0,1217,-149),(74,261,133),"gold",29)
    with d.group(joint="nimbus",pivot=(0,1653,2211)):
        q=Y*1653+Z*2211
        for r,t,mat in [(3856,134,"gold"),(4191,223,"brass"),(4413,56,"amber"),
                     (4736,73,"gold"),(5371,33,"lamp"),(5589,86,"brass")]:
            d.ring(q,Z,r,t,mat,68,6)
        for j in range(36):
            with d.group(q,(0,0,j*10.)):
                d.box([0,4141.,-233],[91,417,84],"lamp" if j%3 else "ink",18)
                d.tube((0,4343,0),(0,5631,0),43,"gold",7)
                if j%3==0:
                    d.prism([(-467,4811),(0,6087),(467,4811),(0,4567)],-187,156,"ivory","z",51)
                    d.prism([(-237,4941),(0,5711),(231,4941),(0,4756)],-245,-167,"paint","z",23)
                    d.sphere((0,5066,-211),271,"amber",n=12,m=6)
    d.save(12,1.4)


def paper():
    d=Forge('papercrane',.001)
    d.sphere(O,(963,738,1376),"garnet",n=19,m=10)
    d.prism([(-1216,438),(-764,471),(-441,301),(346,773),(346,77),(1356,611),(731,-288),(-176,-341)],
            -174,184,"pearl","x",23.)
    for s in [-1,1]:
        with d.group(scale=(s,1,1)):
            with d.group(joint="wingL" if s<0 else "wingR",pivot=(257,106,0)):
                d.prism([(86,-611),(1436,-477),(2462,-918),(1371,374),(117,819)],-61,101,
                        "ivory","y",41)
                d.prism([(217,-566),(1116,-336),(2231,-824),(734,171)],104,144,"paint","y",16.)
                d.prism([(236,-127),(1323,346),(283,721)],-123,-61,"gold","y",16.)
                d.cable([(174,-79,-516),(1413,-68,-394),(2273,-72,-736)],43,"amber",7)
                for i in range(5):
                    d.bar((451+221*i,-119,-122),(496+246*i,-119,337-53*i),31,21,"ink")
    optic(d,(0,0,-527),1.36,"redhot","gold")
    d.save(10,.47)


if __name__=="__main__":
    seraph()
    paper()
