"""White Egret. Full-size rescue cutter fittings in metres, lens faces +Z."""
from forge import *

def hull():
    a=Forge("cutter")
    # Continuous ribbon hull. Stations share a sheer line with the GDScript deck.
    spine=[(-33.1,.094),(-32.5,.92),(-31.,2.541),(-29.,4.29),(-26.,5.93),(-23.,7.04),(-19.,7.61),
           (-9.,7.65),(15.,7.65),(22.6,7.65),(24.4,7.27),(25.63,6.31),(26.03,4.6)]
    def deck(h,k,overhang):
        p=[(width*k+overhang,h,z-(1.-k)*.087*z) for z,width in spine]
        return p+[(-x,y,z) for x,y,z in reversed(p)]
    for lo,hi,k,j,edge,mat in [(-3.9,-1.13,.61,.873,0,'ink'),(-1.133,.396,.873,.94,0,'cherry'),
             (.389,1.04,.94,.961,0,'ink'),(1.018,3.143,.961,1.,0,'paint'),(3.131,3.371,1.,1.,.039,'ivory'),
             (3.36,3.594,1.,1.,.034,'ink'),(1.011,1.19,.957,.965,.088,'rubber'),(3.427,3.515,1.,1.,.136,'rubber')]:
        a.loft([deck(lo,k,edge),deck(hi,j,edge)],mat,smooth=False)
    for s in [-1,1]:
        for z in range(-18,22,3):
            p=np.array([s*7.59,2.444,z])
            a.tube(p,p+X*s*.112,.293,'ink',24,.014)
            a.ring(p+X*s*.117,X,.244,.02,'brass')
            a.tube(p+X*s*.11,p+X*s*.117,.214,'darkglass',28)
            for j in range(8):
                a.sphere(p+X*s*.12+rot(X*j*45)@Y*.273,.037,'silver',n=6,m=4)
        for k in range(4):
            a.bar((7.743*s,1.24,-13.+k*.57),(7.746*s,3.35,-14.416+k*.57),.337,.066,'salt',.019,roll=90)
    a.save(rays=5,distance=.82)


def wheel():
    a=Forge("binnacle")
    a.box([0,.121,-.111],[1.136,.242,.777],"ink",.052)
    a.box([0,.614,-.164],[.833,.962,.576],"walnut",.05)
    for s in [-1,1]:
        a.box([s*.38,.628,.097],[.04,.992,.051],"brass",.01)
        a.box([s*.232,.4,.129],[.289,.43,.011],"rubber")
        for j in range(7):a.box([s*.232,.252+.049*j,.141],[.265,.025,.02],"nick",.004)
    a.box([0,1.237,-.087],[1.1,.386,.597],"teal",.082)
    a.box([0,1.408,-.116],[1.23,.122,.662],"wood",.039)
    for i in range(3):
        p=np.array([(i-1)*.356,1.253,.212])
        a.tube(p,p+Z*.051,.131,"brass",30,.008)
        a.tube(p+Z*.05,p+Z*.059,.116,"chalk",28)
        for j in range(-8,9):
            with a.group(p+Z*.063,r=Z*j*16):
                a.box(Y*.091,[.004,.031 if j%2==0 else .016,.006],"ink")
        a.bar(p+Z*.071,p+Z*.071+rot(Z*(i-1)*48)@Y*.09,.009,.01,'scarlet')
        a.sphere(p+Z*.077,.024,"brass",n=9,m=6)
    a.spindle([(0,.275),(.073,.258),(.128,.17),(.175,.115),(.285,.103)],"brass",32,[0,.911,.108],Z)
    center=np.array([0,1.01,.431])
    with a.group(center,joint="rim",pivot=center):
        a.ring(O,Z,.522,.041,"redwood",72,10)
        a.ring(Z*.032,Z,.524,.009,"gold",56,6)
        a.collar(O,Z,.436,.497,.037,"brass",54,.005)
        for j in range(8):
            with a.group(r=Z*j*45):
                a.spindle([(.04,.037),(.147,.051),(.176,.037),(.235,.03),(.314,.023),(.363,.033),(.392,.024),
                    (.483,.036),(.515,.028),(.577,.037),(.622,.031),(.683,.041),(.72,.024),(.728,.009)],"walnut",14,O,Y)
                for h,r in [(.18,.044),(.433,.05),(.551,.049),(.614,.034)]:
                    a.tube(Y*h,Y*(h+.023),r,"gold",14,.004)
                a.tube(Y*.677,Y*.692,.045,"salt" if j==0 else "brass",14)
                a.tube(Y*.472+Z*.024,Y*.472+Z*.04,.011,"ink",8)
        a.spindle([(-.071,.14),(.002,.161),(.061,.146),(.073,.112),(.11,.094)],"brass")
        a.ring(Z*.11,Z,.076,.011,'gold')
        a.tube(Z*.107,Z*.121,.067,"teal",20)
        a.box(Z*.127,[.033,.067,.008],"salt",.002,r=Z*45)
    a.save(rays=12,distance=.24)


def console():
    a=Forge('radar_desk')
    a.box([0,.062,0],[1.71,.124,.997],"ink",.025)
    a.box([0,.496,-.04],[1.619,.891,.868],"teal",.043)
    a.box([0,.922,.0],[1.881,.148,1.063],"leather",.051)
    a.box([0,1.154,-.234],[1.716,.473,.516],"ash",.044,r=X*-21)
    for s in (-1,1):
        a.box([.798*s,1.093,.054],[.155,.319,.791],"walnut",.047,r=X*-16)
        for j in range(8):a.box([.533*s,.289+j*.051,.398],[.36,.022,.042],"ink",.008)
    with a.group([0,1.216,.012],r=X*-21):
        for i,x in enumerate([-.48,.0,.48]):
            a.box([x,0,0],[.444,.323,.09],"rubber",.033)
            a.box([x,.012,.046],[.401,.264,.018],"lens",.023)
            for k in range(3):
                a.box([x-.157+.031*k,-.133,.056],[.017,.013,.008],"amber" if k==1 else "mint")
            if i!=1:
                for j in range(7):
                    y=(3-j)*.032
                    w=a.rng.uniform(.11,.36)
                    a.box([x-.176+.5*w,y,.058],[w,.008,.003],"lamp" if j%3==0 else "aqua")
            else:
                for r in (.04,.075,.113):a.ring([x,.01,.06],Z,r,.0027,"mint",28,5)
                a.bar([0,.01,.06],[.069,.1,.06],.006,.006,'amber')
    with a.group([0,1.014,.274],r=X*-11):
        a.box(O,[1.448,.071,.421],"nick",.021)
        for j in range(4):
            for i in range(12):
                p=np.array([-.639+i*.068,.054,(j-1.5)*.082])
                if i<3:
                    a.tube(p-Y*.035,p+Y*.031,.027,"ink",12)
                    a.box(p+Y*.036,[.004,.004,.048],"ivory",r=Y*(i-j)*27)
                else:
                    a.box(p,[.051,.036,.066],['ink','ice','orange','amber','mint','lens'][(i*j**2+17*i)%6],.005,n=1)
        for s in [-1,1]:
            p=np.array([.452+s*.084,0,.0])
            a.box(p,[.106,.087,.312],"ink",.018)
            a.bar(p,p+[0.,.209,-.09*s],.027,.025,"silver",.006)
            a.tube(p+[-.06,.217,-.09*s],p+[.06,.217,-.09*s],.037,"orange" if s==1 else "salt",18,.01)
    a.save(rays=10,distance=.254)


def phonograph():
    a=Forge('record_deck')
    for side in (-1,1):
        for s in (-1,1):
            v=np.array([side*.342,0,s*.238])
            a.tube(v,v+Y*.042,.043,"rubber")
    a.box([0,.113,0],[.84,.158,.633],"walnut",.038)
    a.box([0,.081,0],[.844,.009,.634],"brass",.004)
    a.box([0,.192,0],[.821,.019,.617],"ink",.014)
    a.box([0,.209,0],[.797,.019,.593],"teal",.012)
    p=np.array([-.069,.221,-.011])
    a.tube(p,p+Y*.037,.271,"silver",68,.006)
    a.ring(p+Y*.016,Y,.269,.004,"ink",68,5)
    a.ring(p+Y*.027,Y,.269,.004,"ink",68,5)
    with a.group(p,joint="record",pivot=p):
        a.tube(Y*.037,Y*.043,.262,"ink",68)
        for k in range(12):a.ring(Y*.043,Y,.104+k*.01281,.0016,"band" if k%4 else "soot",64,5)
        a.tube(Y*.043,Y*.044,.084,"paint",56)
        a.tube(Y*.043,Y*.045,.036,"brass",36)
        a.tube(Y*.043,Y*.067,.009,"silver",18)
        for i in range(5):a.box([.0,.046,-.042-i*.006],[.059-i*.004,.001,.003],"ivory")
    axis=np.array([.28,.233,-.19])
    a.tube(axis-Y*.024,axis+Y*.051,.062,"ink",28,.006)
    a.tube(axis+Y*.043,axis+Y*.1,.037,"brass",22,.004)
    a.cable([axis+[.031,.084,-.074],axis+[0,.084,0],axis+[-.029,.084,.164],axis+[-.1,.081,.271]],.012,"silver",10,5)
    a.box(axis+[-.104,.071,.277],[.043,.033,.077],"salt",.006,r=Y*-32)
    a.box(axis+[-.115,.05,.292],[.038,.016,.043],"cherry",.004)
    a.tube([.161,.27,.102],[.16,.289,.099],.005,"ink",9)
    for s in range(3):
        v=np.array([.23+.056*s,.212,.228])
        a.tube(v,v+Y*.027,.021,'brass' if s==0 else 'silver',18,.002)
        a.box(v+Y*.028,[.003,.002,.036],"ink",r=Y*31*s)
    for i in range(4):a.box([-.35+i*.031,.127,.316],[.017,.012,.004],'amber' if i==2 else 'mint')
    a.save(rays=14,distance=.164)


def rescue():
    a=Forge("float")
    a.ring(O,Z,.39,.088,"paint",52,12)
    a.ring(O,Z,.482,.011,"ivory",52,7)
    for j in range(4):
        with a.group(r=Z*(45.+j*90.)):
            sections=[]
            for k in range(7):
                circle=oval(.187,.184,16)
                v=np.column_stack((np.zeros(len(circle)),circle[:,0]+.39,circle[:,1]))
                sections.append(v@rot(Z*(k-3)*4.).T)
            a.loft(sections,"ivory")
            for s in [-1,1]:
                with a.group(r=Z*s*12.4):
                    a.tube([0,.441,0],[0,.503,0],.014,"rubber",10)
                    a.ring(Y*.39,X,.092,.005,"walnut",20,6)
    a.save(rays=7,distance=.16)
    a=Forge("windlass")
    a.box([0,.071,0],[1.46,.142,1.121],"ink",.04)
    for k in [-1,1]:
        v=np.array([k*.429,0,0])
        a.box(v+[0,.378,0],[.113,.686,.87],"paint",.053)
        a.tube(v+[k*.044,.712,0],v+[k*.198,.712,0],.183,"teal",24,.017)
        a.tube(v+[k*.179,.712,0],v+[k*.247,.712,0],.087,"silver",20,.01)
    a.tube([-.39,.712,0],[.39,.712,0],.279,"nick",32)
    for j in range(14):
        a.ring([-.343+j*.053,.712,0],X,.309,.029,"sandstone",28,7)
        a.ring([-.343+j*.053,.712,0],X,.359,.029,"strap",28,7)
        if j<8:a.ring([-.313+j*.053,.712,0],X,.411,.029,"seal",28,7)
    a.save(rays=7,distance=.37)
    a=Forge('skiff_case')
    a.spindle([(-1.35,.19),(-1.32,.321),(-1.244,.401),(-1.12,.448),(1.12,.448),(1.244,.401),(1.32,.321),(1.35,.19)],'ivory',32,[0,.57,0],Z)
    for z in (-.961,.961):
        a.box([0,.124,z],[.85,.247,.119],'nick',.028)
        a.tube([0,.57,z-.047],[0,.57,z+.047],.461,'paint',32)
    a.box([-.456,.56,0],[.018,.23,.741],"teal",.006)
    for j in range(3):a.box([-.468,.611-.056*j,.081],[.012,.031,.41-j*.037],"salt")
    for z in (-.72,.72):a.ring([0,.57,z],Z,.451,.009,"gold")
    a.save(rays=6,distance=.34)


def target():
    a=Forge("gull")
    a.sphere(O,[.196,.217,.631],"salt",power=1.04,n=16,m=8)
    a.sphere([0,.072,-.277],[.176,.173,.213],"pearl",n=16,m=8)
    a.tube([0,.061,-.35],[0,.049,-.521],.039,'ochre',9,end=.008)
    for s in (-1,1):
        a.sphere([s*.073,.098,-.314],.024,'ink',n=8,m=6)
        pivot=np.array([s*.066,.047,-.05])
        with a.group(pivot,joint='wingL' if s<0 else 'wingR',pivot=pivot):
            a.prism([(0,-.087),(.293,-.124),(.477,-.214),(.847,.009),(.526,.152),(.103,.196)],-.011,.011,"salt","y",r=Y*(180 if s<0 else 0))
            for k in range(6):a.sphere([(k*.039+.664)*s,-.024,k*.046-.083],[.461-k*.026,.039,.097],'band' if k<3 else 'ash',r=Y*s*-21,n=10,m=5)
        a.sphere([s*.052,-.017,.292],[.147,.039,.311],"ivory",r=Y*s*15,n=12,m=5)
    a.save(rays=5,distance=.16)

if __name__=="__main__":
    hull()
    wheel()
    console()
    phonograph()
    rescue()
    target()
