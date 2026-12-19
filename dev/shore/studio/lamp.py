"""Companion 'Dengzai'. A little bathysphere drawn as a deep-sea finch."""
from identity import *

def lantern():
    d=Forge("firefly",.001,873)
    d.sphere((0,0,19),(527,411,486),"ivory",power=.85,n=32,m=16)
    d.sphere((0,9,144),(505,365,311),"paint",power=.88,n=28,m=13)
    for z in [179,217,254]:
        d.tube((0,0,z),(0,0,z+17),128,"brass",20,4)
    d.tube((0,0,221),(0,0,265),85,"ink",24,7)
    d.ring((0,0,277),Z,68.,7.,"aqua",28)
    d.sphere((0,-3,-97),(505,365,334),"band",power=.66,n=32,m=16)
    d.sphere((0,-3,-123),(485,348,327),"gold",power=.63,n=32,m=16)
    d.sphere((0,-3,-154),(463,321,294),"darkglass",power=.64,n=32,m=16)
    for side in [-1.,1.]:
        with d.group(scale=(side,1.,1.)):
            d.tube((201,0,-15),(278,0,-15),132,"ink",20,13)
            d.tube((255,0,-15),(294,0,-15),116,"gold",24,9)
            d.tube((271,0,-15),(299,0,-15),93,"soot",24,9)
            d.ring((298,0,-15),X,72,7,"aqua")
            for j in range(6):
                with d.group((296,0,-15),r=(60*j,0,0)):
                    d.fastener((1,101,0),X,8.)
            d.sphere((147,-42,-273),(57,13,11),"paint",r=(0,15,0),n=15,m=6)
            with d.group(joint="flapL" if side<0 else "flapR",pivot=(285,1,-7)):
                for j in range(3):
                    d.sphere((369-j*18,9-28*j,41+j*37),(226-23*j,41,67),"ivory" if j!=1 else "gold",(11,-27-j*11,19+7*j),n=18,m=8)
                d.cable([(294,41,6),(371,51,34),(432,73,96),(458,117,129)],7.1,"aqua",8,14)
            with d.group(joint="eyeL" if side<0 else "eyeR",pivot=(87,13,-294)):
                d.sphere((87,13,-294),(42,82,17),"aqua",r=(0,7,1),n=20,m=11,power=.74)
                d.sphere((86,37,-302),(25,21,7),"ice",n=12,m=7)
            d.tube((106,-121,-42),(156,-243,-29),27,"steel",12,6)
            d.sphere((152,-224,-53),(83,78,163),"paint",n=14,m=8)
            d.box((154,-223,-139),(39,18,9),"amber",3.)
            d.cable([(205,113,81),(187,148,159),(128,109,248),(37,79,281)],7,"strap",8,15)
    d.cable([(-31,-58,-302),(-15,-65,-303),(0,-68,-303),(18,-65,-303),(31,-58,-302)],4.34,"mint",7,11)
    d.tube((0,196,-26),(0,234,-26),61,"brass",16,5)
    d.tube((0,217,-26),(0,256,-26),44,"ink",16,5)
    with d.group(joint="lure",pivot=(0,231,-26)):
        d.cable([(0,219,-26),(0,312,-46),(0,405,-111),(0,439,-221),(0,419,-318),(0,341,-365)],9.61,"band",9,25)
        d.ring((0,347,-365),Y,33,15,"gold",17,7)
        d.sphere((0,293,-365),86,"lamp",n=16,m=10)
    for s in [-1,1]:
        with d.group(scale=(s,1,1),joint="tailL" if s<0 else "tailR",pivot=(0,0,241)):
            d.sphere((47,17,331),(95,30,206),"ivory",r=(12,31,12),n=17,m=9)
            d.bar((16,12,258),(83,2,396),23,24,"gold",4)
    mark(d,"37",(0,79,274),67,"ink")
    d.save(12,.143)
if __name__=="__main__":lantern()
