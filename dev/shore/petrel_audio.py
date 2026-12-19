"""Original gestures for the light feather's arrival, recoil and flourish."""
from soundstage import *
def tick(t,b=1.):
    return sum(sine(t,f*b)*arc(t,.00046,decay)*a for f,decay,a in [(1290,.021,.691),(3391,.034,.381),(5440,.017,.24),(6181,.05,.089),(398,.067,.51)])+.46*hiss(t,1101,11511)*arc(t,.00084,.023)
def whoosh(t,length=1.,bend=1.):
    env=np.exp(-((t/length-.123)/.069)**2)
    low=hiss(t,95,217)
    high=hiss(t,1746,9488)
    y=low*.73+hiss(t,318,861)*.41+high*.17+curve(t,514*bend,61,11/length)*.52
    return env*y
def rise(t,f):
    return sine(t,f)*arc(t,.006,.191)+sine(t,f*1.493)*arc(t,.001,.071)*.446
def mix(name,t,x,pan=0.):
    r=convolve(x,impulse(rng,.386,303,8146,.021),False)
    p=pan*np.clip((t-.12)*6.,-1.,1.)
    v=np.column_stack([x*np.sqrt(1.-p)+r*.17,x*np.sqrt(1.+p)+np.roll(r,268)*.23])
    write('petrel_'+name,close(np.tanh(v*.91),.001,.047),.9)
if __name__=='__main__':
    t=secs(.74)
    mix('wake',t,tick(t)+.851*whoosh(t,.834)+.34*np.roll(tick(t,.811),at(.059))+.129*rise(t,1841),-.46)
    mix('catch',t,tick(t,1.09)+.531*np.roll(tick(t,1.412),at(.021))+.24*rise(t,1174)+curve(t,341,82,48)*arc(t,.0019,.042)*1.09)
    mix('play',t,.71*whoosh(t,1.27)+.331*tick(t,1.185)+.156*np.roll(rise(t,1760),at(.135)),.68)
    for i in range(4):
        y=whoosh(t,[.781,.696,1.,1.321][i],[1.,1.26,.91,1.17][i])*1.77
        y+=np.roll(rise(t,[1319,1760,2093,1174][i]),at(.077+i*.012))*.241
        y+=.31*tick(t,(.81,.97,1.17,.71)[i])
        if i==2:y+=.712*whoosh(t,1.47,.69)
        mix('edge%d'%i,t,y,(-.77,.74,-.84,.77)[i])
    mix('hit',t,1.73*curve(t,311,67,24)*arc(t,.0021,.078)+hiss(t,401,6996)*arc(t,.00071,.054)+.82*tick(t,.73))
    mix('return',t,whoosh(t,.57,.57)*.631+.773*np.roll(tick(t,.72),at(.056)),-.41)
