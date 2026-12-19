"""Petrel, an imaginary luminous swallow. Floating fins, bead and sun disc.
The glove is a separate skinned-by-joints pose, shared at all frame rates.
"""
from identity import *
from suit import finger


def bird():
    d=Forge("petrel",.001,12662)
    d.spindle([(-99,12),(-85,17),(-78,16),(-70,13),(-56,17),(-4,16),(47,14),(65,21),(83,17)],"ink",24,axis=Y)
    for start,end,rad,color in [(-91,-83,18,"brass"),(-84,-81,18,"aqua"),(-81,-74,18,"paint"),(-74,-66,15,"nick"),(-66,49,16,"weave"),(47,56,18,"brass"),(56,61,19,"aqua"),(61,67,21,"band")]:
        d.tube(Y*start,Y*end,rad,color,n=24,bev=1.56)
    for i in range(9):
        d.ring(Y*(-61+13*i),unit(Y+X*(.24 if i%2==0 else -.24)),16.,2.41,"cobalt" if i%2 else "strap",28,7)
    d.ring(Y*-113,Z,23.41,6.41,"brass",40,9)
    d.ring(Y*-113,Z,18.9,2.29,"aqua",40,7)
    d.box((0,-95,0),(21,14,16),"paint",4)
    # A lighthouse beacon enclosed by a gold astrolabe.
    center=Y*94.
    d.collar(center,Z,18.31,34.41,16.81,"band",42,2.36)
    for s in [-1.,1.]:
        d.ring(center+Z*(s*8.67),Z,30.13,2.33,"nick",40,8)
        d.ring(center+Z*(s*7.64),Z,20.66,2.31,"aqua",48,8)
        for j in range(16):
            a=j*pi/8
            v=X*cos(a)+Y*sin(a)
            d.box(center+Z*(s*9.)+v*26.,[4.7,2.14,3.4],"gold" if j%4==0 else "ash",.67,(0,0,j*22.5))
    with d.group(joint="sun",pivot=center):
        d.sphere(center,(31.,31.,27.),"plasma",n=30,m=20,power=.95)
        for s in [-1.,1.]:
            d.ring(center+Z*s*10.,Z,13.76,1.76,"brass",32,7)
            d.ring(center+Z*s*13.21,Z,8.21,1.21,"ink",32,6)
            for j in range(3):
                with d.group(center+Z*s*12.,r=(0,0,j*120.)):
                    d.prism([(10.,-2.),(23.,1.),(14.,8.),(7.,5.)],-1.,1.,"gold","z",.53)
    # A broken cerulean feather with a negative-space centre.
    for s in [-1,1]:
        with d.group(scale=np.array([s,1.,1.])):
            d.prism([(8.,119.),(20.,102.),(38.,139.),(36.,183.),(19.,234.),(12.,215.),(20.,164.)],-5.,5.,"band","z",1.88)
            d.prism([(10.,119.),(23.,121.),(29.,157.),(24.,181.),(19.,143.)],-6.,6.,"paint","z",1.61)
            d.prism([(10.,117.),(17.,125.),(24.,177.),(12.,248.),(1.,263.),(13.,179.)],-3.48,3.48,"aqua","z",1.17)
            d.prism([(13.,251.),(26.,201.),(23.,244.),(0.,310.),(4.,265.)],-3.4,3.4,"steel","z",1.29)
            d.bar((7.,219.,0),(0.,307.,0),3.37,4.11,"plasma",.81)
        with d.group(joint="port" if s<0 else "starboard",pivot=(s*22.,98.,0)):
            with d.group(scale=np.array([s,1.,1.])):
                d.prism([(12.,71.),(41.,79.),(49.,128.),(27.,180.),(24.,143.),(22.,112.)],-7.81,7.81,"steel","z",2.17)
                d.prism([(28.,97.),(43.,82.),(61.,62.),(51.,118.),(28.,159.),(36.,121.)],-8.7,8.7,"paint","z",2.41)
                d.prism([(38.,97.),(44.,92.),(55.,79.),(49.,106.),(42.,121.)],-9.36,9.36,"gold","z",1.14)
                d.prism([(34.,165.),(46.,144.),(31.,217.),(13.,269.),(19.,230.)],-3.63,3.63,"aqua","z",1.11)
                d.prism([(39.,131.),(47.,113.),(41.,166.),(24.,198.)],-5.24,5.24,"pearl","z",1.29)
                for i in range(3):
                    d.box([31.+2.*i,117.+i*7.,9.11],[6.37,3.24,2.14],"ink",.9,(0,0,28))
        with d.group(joint="north" if s<0 else "south",pivot=(s*26.,152.,0)):
            with d.group(scale=np.array([s,1.,1.])):
                d.prism([(35.,183.),(47.,151.),(32.,226.),(1.,306.),(18.,242.)],-1.84,1.84,"nick","z",.857)
                d.prism([(47.,151.),(47.,168.),(33.,224.),(2.,306.),(29.,222.)],-2.41,2.41,"plasma","z",.67)
                d.prism([(47.,118.),(53.,126.),(52.,146.),(44.,157.),(43.,141.)],-2.31,2.31,"gold","z",1.12)
    d.prism([(0.,234.),(11.,258.),(0.,314.),(-11.,258.)],-2.31,2.31,"aqua","z",1.34)
    d.prism([(0.,237.),(6.61,258.),(0.,300.),(-6.61,258.)],-3.,3.,"silver","z",.93)
    for j in range(3):
        y=140.+j*26.
        with d.group(joint="spark%d"%j,pivot=Y*y):
            d.box((0.,y,0.),(11.-j*1.39,11.-j*1.39,10.),"gold" if j!=1 else "mint",2.41,(0,40,45))
    with d.group(joint="fish",pivot=Y*-134.):
        for j in range(3):
            d.ring(Y*(-137.-j*6.1),Z if j%2 else X,3.9,1.41,"nick",14,6)
        d.sphere(Y*-164.,(13.3,26.,10.),"paint",n=19,m=8)
        d.ring(Y*-161.,Y,5.91,1.83,"gold",18,6)
        d.prism([(-9.,-183.),(0.,-177.),(9.,-183.),(0.,-169.)],-1.6,1.61,"gold","z",.74)
        d.sphere((.0,-158.,4.1),(4.,4.,4.),"plasma",n=12,m=7)
    d.save(24,.056)


def hand():
    d=Forge("petrel_hand",.001,48191)
    d.sphere((37.,-4.,21.),(64.,99.,68.),"rubber",(0.,13.,-6.),power=.72)
    d.sphere((28.,-7.,49.),(79.,88.,64.),"leather",(6.,13.,0.),power=.75)
    d.sphere((48.,-11.,27.),(48.,92.,66.),"weave",(17.,0.,-8.),power=.73)
    d.sphere((35.,-18.,76.),(76.,79.,72.),"seal",power=.774)
    d.sphere((36.,-19.,91.),(83.,78.,37.),"leather",power=.78)
    d.box([63.,-3.,36.],[27.,67.,51.],"soot",7.,(-16.,14.,-6.))
    d.box([71.,-.5,31.],[15.,61.,41.],"paint",6.,(-13.,16.,-6.))
    for j in range(3):d.box((78.,13.-j*12.,32.),(3.,4.4,27.),"brass",1.6,(-13.,16.,-5.))
    for j in range(4):
        y=34.-22.*j
        pos=[38.,y,-1.]
        with d.group(joint="digit%d"%j,pivot=pos):
            finger(d,[pos,[20.,y+1.,-22.],[-5.,y,-24.],[-21.,y-1.,-14.]],12.64-.62*j,[.18,.0,-1.])
            d.sphere([37.,y,1.],[30.,26.,27.],"leather",power=.68,n=16,m=9)
            d.box([45.,y,2.],[23.,18.,29.],"ash",4.6,(1.,14.,0.))
            d.box([53.,y,1.],[11.,13.,17.],"band",3.,(1.,14.,0.))
    d.sphere((4.,10.,37.),(45.,56.,58.),"weave",(-24.,-24.,0.),power=.64)
    with d.group(joint="thumb",pivot=(18.,13.,44.)):
        finger(d,[(18.,13.,44.),(-11.,23.,36.),(-29.,34.,19.),(-28.,38.,-2.)],15.13,[-1.,.71,.42])
        d.sphere((-13.,23.,36.),(32.,32.,30.),"rubber",n=15,m=8)
        d.box([-25.,35.,29.],[23.,19.,19.],"ash",4.1,(-14.,-14.,31.))
        d.box([-31.,42.,30.],[21.,10.,11.],"paint",3.,(.0,-23.,31.))
    d.save(24,.042)


if __name__=="__main__":
    bird()
    hand()
