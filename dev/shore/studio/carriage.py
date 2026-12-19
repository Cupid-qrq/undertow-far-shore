"""Blue Line hotel-class passenger cars. Model dimensions in millimeters."""
from identity import *


def compartment():
    d=Forge("sleeper",.001,441)
    # One pair of velvet seats. Piping follows the upholstery and the
    # antimacassar has a matching embroidered wing, repeated on both faces.
    d.box([0,297,41],[1517,117,713],"band",34,n=1)
    for side in [-1.,1.]:
        d.box([side*539,176,0],[158,327,394],"ash",29,n=1)
        d.box([side*539,36,24],[264,74,691],"steel",24,n=1)
        d.box([side*565,313,0],[187,92,493],"ink",24,n=1)
        with d.group([side*394,0,0]):
            d.box([0,431,-9],[741,221,797],"paint",87,n=4)
            d.bar([-282,476,-384],[282,476,-384],16,19,"ochre",6)
            d.box([0,406,-21],[709,111,779],"paint",32)
            with d.group((0,431,277),(6.,0,0)):
                d.box([0,425,39],[741,1034,198],"teal",81,n=4)
                d.box([0,409,-16],[699,853,194],"paint",83,n=3)
                for a in range(6):
                    x=(a-2.5)*98.
                    d.box([x,377,-112],[13,486,8],"blue",3.,n=1)
                d.box([0,854,8],[629,274,244],"teal",85,n=4)
                d.box([0,897,-21],[521,222,265],"ivory",64,n=3)
                d.box([0,849,65],[493,299,176],"ivory",56)
                for x in [-258,258]:
                    d.bar([x,89,142],[x,618,142],17,14,"brass",5)
                d.box([0,479,151],[493,237,102],"darkglass",38,n=2)
                d.box([0,479,202],[448,189,18],"teal",9,n=1)
                d.box([0,193,158],[461,152,44],"rubber",15)
                d.box([0,281,174],[357,57,31],"pearl",6.,r=(0,0,4),n=1)
                d.box([0,266,178],[478,38,61],"brass",9)
                d.box([0,311,169],[291,29,32],"paint",8.,r=(0,0,-6))
                for q in [-1.,1.]:
                    with d.group((0,839,0),scale=(q,1,1)):
                        d.prism([(0,-26),(61,16),(147,37),(99,14),(0,-49)],154,161,"blue","z",2.)
    for i in [-1,0,1]:
        x=i*783
        d.bar((x,341,-147),(x,691,-176),66,76,"brass",18)
        d.box([x,678,41],[96,88,602],"leather",36)
        d.box([x,663,19],[108,21,521],"gold",9,n=1)
    d.save(9,.31)


def service():
    d=Forge("tea_service",.001)
    # Ceramic flask, newspaper, thermos, two folded tickets and enamel mug.
    d.box([0,17,-7],[758,32,416],"walnut",14,n=2)
    d.box([0,34,-7],[716,9,379],"ochre",4)
    with d.group([-234,36,18]):
        d.spindle([(0,73),(28,78),(279,76),(321,56),(341,59)],"jade",24,O,Y)
        for h in [14,276,327]:
            d.tube(Y*h,Y*(h+14),81 if h<300 else 63,"nick",21,4)
        d.tube(Y*327,Y*403,66,"steel",20,9,end=69)
        d.tube(Y*329,Y*346,71,"paint",20,3.)
        d.cable([(72,65,0),(114,79,0),(137,93,0),(144,223,0),(132,243,0),(72,251,0)],13,"teal",8,12)
    for i in [-1,1]:
        with d.group((35,41,101*i),(0,i*40,0)):
            d.spindle([(0,49),(7,56),(111,67),(113,61),(16,53)],"chalk",24,O,Y,closed=True)
            d.tube(Y*42,Y*77,59,"walnut",21,2.)
            d.ring(Y*113,Y,65,4,"blue",22,6)
            d.ring(Y*76+X*69,Z,39,8,"pearl",18,6,1.1)
            d.box([0,63,61],[63,56,4],"blue",2.)
    for j in range(2):
        with d.group([229-26*j,43+j*4,54-j*65],(0,-18+j*32,0)):
            d.box(O,[171,4,92],"pearl",1.)
            for s in [-1,1]:d.box([0,2,s*34],[169,1,6],"garnet")
            mark(d,"蓝线 17",[0,3,0],23,"ink",X,-Z)
    d.save(9,.13)


def hat():
    d=Forge("whale_cap",.001)
    d.spindle([(14,116,121),(44,124,131),(92,104,109),(122,76,81),(134,38,43),(136,8,8)],
              "paint",26,O,Y)
    d.sphere((0,16,-109),(224,23,213),"blue",r=(6,0,0),n=22,m=8)
    d.ring(Y*17,Y,117,7,"blue",25,6)
    d.sphere(Y*139,23,"blue",n=11,m=6)
    for j in range(6):
        with d.group(r=(0,30+j*60,0)):
            d.cable([(0,21,123),(0,51,127),(0,98,103),(0,132,62),(0,138,8)],2.6,"cobalt",5,10)
    d.sphere((0,77,-119),(89,42,18),"chalk",r=(16,0,0),n=24,m=11)
    d.prism([(-39,71),(-51,93),(-45,103),(-33,86),(-16,101),(-23,83),(-21,77)],-125,-119,"chalk","z",1.)
    d.sphere((22,78,-129),6.7,"ink",n=9,m=6)
    d.save(10,.074)


if __name__=="__main__":
    compartment()
    service()
    hat()
