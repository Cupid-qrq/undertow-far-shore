"""Street props built for close inspection on the lower promenade."""
from identity import *

def parasol():
    d=Forge("parasol",.001)
    d.tube([0,-30,0],[0,3190,0],39,"wood",16,6)
    d.tube((0,2970,0),(0,3290,0),75,"brass",16,16)
    d.spindle([(0,340),(140,301),(220,122),(297,82)],"ink",16,axis=Y,bevel=12.)
    for i in range(18):
        a=i*20.
        with d.group(r=(0,a,0)):
            d.bar([0,2960,0],[0,2410,1881],31,22,"wood",5)
            d.bar([0,2210,0],[0,2740,746],26,27,"brass",3.)
            d.sphere([0,2410,1871],83,"gold",n=9,m=6)
            section1=[];section2=[]
            for k in range(7):
                u=k/6.
                z=86+1787*u
                h=3087-663.*u**.71
                x=math.tan(math.radians(10))*z
                section1.append(np.array([[-x,h-11,z],[x,h-11,z],[x,h,z],[-x,h,z]]))
                section2.append(np.array([[-x,h,z],[0,h+43*u,z],[x,h,z],[0,h+42*u,z]]))
            with d.group(r=(0,10,0)):
                d.loft(section1,"paint" if i%3 else "ivory",smooth=False)
    d.save(7,.416)

def bowl():
    d=Forge("noodles",.001)
    d.spindle([(0,62),(19,69),(46,104),(101,138),(114,142),(112,132),(47,92),(23,56)],"ivory",26,axis=Y,closed=True)
    d.ring([0,92,0],Y,133,6,"blue",24,6)
    d.ring([0,108,0],Y,141,3,"paint",24,5)
    d.tube([0,84,0],[0,94,0],122,"walnut",24,4)
    for j in range(13):
        f=d.rng.uniform(0,tau)
        r=d.rng.uniform(10,91)
        p=[cos(f)*r,94,sin(f)*r]
        d.sphere(p,[27,14,51],"moss" if j%3 else "orange",r=[0.,d.rng.uniform(0,189),0.],n=10,m=6)
    d.sphere([32,101,14],[105,32,87],"salt",n=16,m=7)
    d.sphere([33,111,14],[61,25,58],"ochre",n=13,m=7)
    for i in [-1,1]:
        d.tube([79,84,32],[269+i*18,287,41+i*28],4.2,"wood",9,end=8.)
    d.save(6,.048)

def moped():
    d=Forge("moped",.001)
    for z in [592,-637]:
        d.ring((0,229,z),X,177,66,"rubber",23,9,1.12)
        d.tube([-59,229,z],[59,229,z],129,"nick",18,6.)
        d.tube([-76,229,z],[76,229,z],96,"ink",14,8.)
        for s in [-1.,1.]:
            d.tube((s*91,255,z),(s*91,719,z+100),37,"ash",12,11)
            d.fastener([s*72,229,z],X*s,28.)
        d.sphere((0,446,z),[252,106,452],"paint",n=16,m=9)
    d.box([0,197,92],[466,123,931],"band",51)
    d.box([0,244,-28],[447,114,776],"rubber",36)
    d.sphere([0,513,479],[523,579,972],"ivory",n=24,m=10,power=.7)
    d.sphere([0,786,355],[488,183,872],"leather",n=18,m=9,power=.61)
    d.sphere((0,663,817),(516,163,244),"paint",n=16,m=8)
    d.sphere((0,668,939),(414,83,74),"redhot",n=14,m=8)
    d.bar((0,316,-292),(0,961,-559),366,159,"ivory",64)
    d.shell([(-722,173,244,60,546),(-559,492,429,102,672),
        (-421,511,594,126,633),(-313,487,381,89,484)],"paint",17.)
    d.tube((0,662,-464),(0,1057,-398),79,"steel",18,11.)
    d.tube((-421,1037,-406),(421,1037,-406),26,"steel",12)
    d.sphere((0,1074,-421),(397,221,314),"paint",n=16,m=9)
    d.tube((0,1082,-511),(0,1082,-614),108,"brass",20,8)
    d.tube((0,1082,-604),(0,1082,-631),88,"lamp",24,6.)
    for s in [-1,1]:
        d.tube((s*288,1036,-408),(s*447,1036,-408),47,"rubber",12,7.)
        d.tube((s*231,1046,-416),(s*396,1331,-452),9,"steel",8)
        d.sphere((s*391,1331,-456),(179,93,61),"ink",(0,-14*s,0),n=14,m=8)
        d.sphere((s*391,1327,-427),(135,67,31),"lens",(0,-14*s,0),n=12,m=6)
        d.cable([[s*214,1029,-511],[s*211,926,-612],[s*112,841,-607]],14,"rubber")
        d.tube((s*228,616,76),(s*231,604,722),15,"brass",12)
        d.tube((s*241,623,-489),(s*241,792,-461),38,"amber",12,7)
    d.box((0,1093,773),(542,442,481),"paint",43)
    d.box((0,1293,773),(560,87,503),"ink",23)
    d.box((0,961,773),(547,48,489),"salt",13)
    mark(d,"外送",(0,1116,1014),139,"logo")
    d.save(9,.248)

def trolley():
    d=Forge("kitchenette",.001)
    for s in [-1,1]:
        d.ring((s*871,266,0),X,241,29,"soot",23,6)
        for k in range(7):
            pt=np.array([s*871,266,0])
            d.tube(pt,pt+rot((k*360/7.,0,0))@Z*227,7.,"steel",6)
        d.tube((s*926,266,0),(s*601,266,0),49,"steel",12)
    d.box([0,578,0],[1621,665,803],"paint",22)
    d.box([0,716,0],[1693,465,831],"wood",21)
    d.box([0,966,0],[1807,74,924],"nick",17)
    for s in [-1.,1.]:
        for z in [-371,371]:
            d.tube([s*787,291,z],[s*787,2367,z],28,"steel",9)
        d.box((s*403,663,418),(696,326,43),"walnut",14)
        for i in range(5):d.box((s*403,563+i*53,447),(622,26,29),"brass",6,n=1)
    d.box([0,2348,0],[2137,66,1256],"band",24,r=(6,0,0))
    for i in range(11):
        d.box([(i-5)*191,2401,0],[193,64,1266],"paint" if i%3 else "ivory",11,r=(6,0,0),n=1)
    d.box([0,2110,459],[1864,354,148],"ivory",29)
    d.box([0,2110,543],[1783,294,44],"ink",13)
    mark(d,"海 港  ·  深 夜 面 食",(0,2109,567),171,"lamp")
    d.box((357,1291,-31),(692,563,417),"band",24)
    d.box((357,1309,181),(659,445,41),"lens",11)
    for x in [44,248,464,668]:d.box((x,1309,214),(19,487,47),"brass",5)
    for y in [1179,1424]:
        d.box([357,y,216],[631,17,43],"amber",4)
    for x,z in [(-461,-17),(-178,-198)]:
        d.tube([x,1001,z],[x,1349,z],157,"nick",18,11)
        d.ring([x,1349,z],Y,156,13,"soot",18,5)
        d.sphere((x,1354,z),(338,74,338),"ash",n=17,m=8)
        d.box((x,1416,z),(108,56,49),"ink",16)
    for i in range(4):
        d.tube((448+i*72,1e3,296),(448+i*72,1146,296),29,["orange","band","gold","cherry"][i],12,6)
    d.save(7,.161)

if __name__=='__main__':
    parasol();bowl();moped();trolley()
