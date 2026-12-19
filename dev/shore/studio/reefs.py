"""The shoreline bestiary: electric jellies, split mirrors and the tidal guardian."""
from fauna import *

def medusa():
    d=Forge("medusa",.001,634)
    d.sphere((0,0,0),[1050,1022,1050],"night",n=28,m=12)
    optic(d,(0,49,-463),1.42,"scarlet","gold")
    d.tube((0,-390,0),(0,-594,0),346,"band",28,33)
    for j in range(3):
        d.ring((0,-492-j*88,0),Y,334-j*81,21,"ultra" if j!=1 else "hotpink",28,6)
    with d.group(joint="crown",pivot=(0,316,0)):
        d.spindle([(-36,820),(35,1014),(82,1029),(195,872),(345,711),(403,602),(576,90)],
                  "ivory",32,(0,206,0),Y)
        for j in range(10):
            with d.group(r=(0,36*j,0)):
                d.cable([(0,773,93),(0,667,536),(0,582,724),(0,368,989),(0,166,1141)],57,
                        "paint" if j%2 else "ivory",8,10)
                d.sphere((0,199,1111),(123,211,157),"scarlet",n=12,m=6)
        d.ring([0,247,0],Y,1002,23,"hotpink",36,7)
        d.ring([0,677,0],Y,546,17,"gold",32,6)
        d.sphere([0,769,0],239,"gold",n=16,m=9)
        d.sphere([0,866,0],121,"ultra",n=10,m=6)
    for j in range(8):
        with d.group((0,-84,0),(0,22.5+45*j,0),joint=f"frill{j}",pivot=(0,0,482)):
            # Use identity global axes for every pivot, including the radial tendrils.
            p=[(0,218,466),(0,-134,623),(73,-456,628),(0,-787,556),(-131,-929,583),
               (-286,-1056,721),(-350,-1372-j%3*140,743)]
            d.cable(p,[111,98,61,49,32,18,7],"iridium",9)
            d.cable([(a+26,b,c+43) for a,b,c in p[:-1]],11,"ultra" if j%2 else "scarlet",6)
            for k in [2,4,6]:d.sphere(p[k],(147-k*11,116,147-k*11),"gold" if k==2 else "hotpink",n=9,m=6)
    d.save(11,.349)

def prism():
    d=Forge("prism",.001,732)
    d.sphere((0,0,0),[1210,1210,1250],"night",n=10,m=6)
    optic(d,(0,0,-439),1.71,"scarlet","brass")
    for i in range(3):
        d.ring([0,0,206+i*183],Z,647-i*134,43,"brass" if i==0 else "steel",24,6)
    with d.group(joint="halo",pivot=O):
        for j in range(6):
            with d.group(r=(0,0,j*60)):
                d.prism([(-101,409),(-336,648),(-211,1189),(0,1478),(241,747),(169,524)],-252,267,
                        "ivory","z",37.,1)
                d.prism([(-41,455),(-231,693),(-130,953),(133,716),(97,579)],-303,-221,"paint","z",17.,1)
                d.bar([-131,961,-271],[-13,1316,-277],34,48,"scarlet",12)
                d.tube((0,714,-234),(0,714,-336),124,"soot",6,19)
                d.tube((0,714,-318),(0,714,-346),63,"redhot",6)
                d.prism([(-74,635),(-35,664),(34,650),(14,268)],176,476,"gold","z",12.)
    with d.group(joint="rotor",pivot=O):
        d.ring([0,0,0],Z,1086,23,"scarlet",48,5)
        d.ring([0,0,0],Z,1213,16,"gold",48,5)
        for j in range(3):
            with d.group(r=(0,0,120*j)):
                d.sphere([0,1153,0],[283,384,664],"ash",n=12,m=7)
                d.ring((0,1153,-114),Z,164,31,"amber",16,6)
    d.save(9,.355)

def spark():
    d=Forge("spark",.001,4732)
    d.sphere(O,[582,613,491],"band",n=14,m=8)
    optic(d,-Z*174,.977,"amber")
    with d.group(joint="rotor",pivot=O):
        for k in range(3):
            with d.group(r=(0,0,k*120)):
                d.prism([(-116,139),(-218,378),(-73,661),(121,287),(87,177)],-114,148,"paint","z",21.,1)
                d.bar((0,339,-112),(-68,517,-112),48,37,"redhot",6)
        d.ring(Z*63,Z,433,19,"ink",20,5)
    d.save(8,.124)

def carrier(guardian):
    # Travelling bell-house, six articulated supports, rotating head and cupola.
    key="warden" if guardian else "bastion"
    d=Forge(key,.001,19)
    k=2.12 if guardian else 1.
    with d.group(scale=k):
        d.sphere((0,0,0),[2140,1762,1926],"ink",n=22,m=12,power=.76)
        d.spindle([(-735,748),(-546,1222),(-348,1284),(-227,1316),(91,1159),
                   (262,1222),(455,1171),(729,653)],"ivory",24,O,Y)
        for j in [-1,1]:
            d.tube([0,-319+j*57,0],[0,-273+j*57,0],1318,"steel",24,6.)
        for i in range(10):
            with d.group(r=(0.,18.+i*36.,0.)):
                d.box((0,-317,1143),(593,791,312),"ink",56,r=(12,0,0))
                d.box((0,-238,1278),(473,433,123),"paint",34,r=(12,0,0))
                for j in range(3):
                    d.box([0,-176-j*78,1359-j*14],[346,33,36],"band",6,n=1)
                d.box([0,-249,1362],[203,14,29],"amber")
        for s in [-1.,1.]:
            with d.group(scale=(s,1,1)):
                d.bar([996,103,-189],[1514,421,-327],363,591,"steel",75)
                d.cable([(633,551,-351),(1121,768,-236),(1425,561,-238),(1606,255,-421)],61,"rubber",8,11)
                d.tube((1409,24,-513),(1409,768,-513),185,"ink",18,27)
                d.sphere((1409,778,-513),274,"brass",n=14,m=7)
                d.sphere((1409,835,-513),173,"redhot",n=12,m=7)
                with d.group(joint="paddleL" if s<0 else "paddleR",pivot=(1323,336,-155)):
                    d.tube((1421,204,-539),(1421,283,769),361,"ivory",18,41)
                    d.tube((1421,204,-608),(1421,211,-457),382,"brass",16,21)
                    d.tube((1421,237,-686),(1421,239,-583),302,"band",14,21)
                    d.ring((1421,238,-688),Z,226,19,"redhot",26,6)
                    d.sphere((1421,238,-709),217,"amber",n=14,m=7)
                    for z in [94,247,412]:
                        d.tube((1421,243,z),(1421,244,z+72),391,"steel",16,8)
                    d.bar([1607,403,-498],[1607,416,533],211,143,"paint",21)
        with d.group(joint="face",pivot=(0,50,-431)):
            d.box((0,104,-974),(1445,941,471),"soot",167, n=3)
            d.spindle([(-371,603),(-296,629),(-138,608),(181,482)],"paint",32,[0,103,-892],bevel=9)
            optic(d,(0,116,-1190),2.83,"redhot","brass")
            d.ring((0,117,-1499),Z,481,26,"gold",36)
            for i in range(11):
                with d.group((0,116,-1511),(0.,0.,i*360./11)):
                    d.box([0.,528,12],[71,138,137],"steel",18,n=1)
                    d.box([0.,528,-64],[27,84,27],"lamp",7,n=1)
        with d.group(joint="hat",pivot=(0.,526,.0)):
            d.tube([0,498,0],[0,774,0],982,"ash",18,29)
            d.tube([0,711,0],[0,868,0],942,"brass",22,21)
            if guardian:
                # The guardian has been carrying the village's old beacon since the surge.
                d.spindle([(810,1280),(881,1387),(1174,611),(1464,289)],"ink",9,O,Y)
                for i in range(9):
                    with d.group(r=(0,i*40.,0)):
                        d.bar([0,917,1372],[0,1453,227],72,99,"gold",17)
                        d.tube((0,879,1371),(0,995,1371),79,"brass",12)
                d.tube((0,880,0),(0,917,0),1387,"paint",9)
                d.tube((0,1360,0),(0,1801,0),334,"plum",16)
                d.tube((0,1590,0),(0,2180,0),273,"lamp",20)
                for i in range(6):
                    with d.group(r=(0,i*60.,0)):
                        d.box([0,1900,319],[41,802,51],"steel",9,n=1)
                d.spindle([(2110,497),(2140,589),(2327,133),(2524,68)],"paint",10,O,Y)
                d.tube((0,2488,0),(0,3048,0),26,"brass",9)
                d.sphere((0,3011,0),148,"redhot",n=12,m=6)
            else:
                d.sphere((0,703,0),[1827,871,1827],"ivory",n=18,m=11,power=.63)
                for i in range(6):
                    with d.group(r=(0.,60.*i,0.)):
                        d.box([0,801,884],[373,391,132],"paint",37)
                        d.box([0,831,956],[201,44,17],"amber",7)
    d.save(9,.536*k)

if __name__=="__main__":
    medusa();prism();spark();carrier(False);carrier(True)
