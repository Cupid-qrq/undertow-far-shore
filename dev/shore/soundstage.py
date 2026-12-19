"""Far Shore sound stage • entirely procedural original game sounds.
Every location has its own stereo field and repeating physical rhythm.
"""
from instrument import *
import random
import sys
rng=np.random.default_rng(116863)
def hiss(t,l=20,h=15200):return noise(t,rng,l,h)
def echo(name,a,level=.92,wet=.31,duration=.79,width=.12):
    ir=impulse(rng,duration,173,7630,.027)
    sound=np.asarray(a,dtype=F32)
    room=convolve(sound,ir,False)
    side=convolve(sound,impulse(rng,duration,360,5920,.034),False)
    if width:
        z=np.column_stack([sound+wet*room+width*side,sound+wet*room-width*side])
    else:z=sound+wet*room
    write(name,close(band(z,31,14780),.00134,.039),level)

def reflection():
    for k,period in enumerate((.51,1.17,1.78,.43,.66,2.18)):
        t=secs(period)
        sub=curve(t,[275,180,332,263,188,146][k],[72,48,59,104,61,38][k],(52,37,21,61,26,16)[k])
        sub*=arc(t,.00121,(.082,.221,.176,.058,.095,.447)[k])
        transient=hiss(t,1900,9280)*arc(t,.00071,.011)
        body=hiss(t,151,1837)*arc(t,.002,(.041,.117,.058,.037,.056,.234)[k])
        if k==0:
            # Ceramic shutters with a glass after-tone.
            z=.871*sub+.347*transient+.473*body
            z+=curve(t,1621,317,49)*arc(t,.0014,.036)*.64
            z+=curve(t,4181,1576,88)*arc(t,.0017,.047)*.176
            z+=hiss(t,776,5120)*arc(t,.004,.049)*.226
            z+=sine(t,488.)*arc(t,.027,.106)*.126
        if k==1:
            # A rolling heat front and a short steam release.
            z=sub*1.1+transient*.61+body*.72
            z+=hiss(t,172,517)*arc(t,.021,.22)*.68
            z+=hiss(t,1520,8300)*arc(t,.003,.093)*.42
            z+=curve(t,1213,73,22)*arc(t,.002,.097)*.51
            z+=curve(t,90,51,7)*arc(t,.058,.22)*.45
            z+=np.roll((hiss(t,820,4110)+.81*curve(t,740,254,91))*arc(t,.003,.034),at(.247))*.42
        if k==2:
            z=.95*sub+.62*transient+body*.5
            z+=curve(t,7160,381,33)*arc(t,.0023,.049)*.529
            z+=curve(t,2609,144,11)*arc(t,.00141,.096)*.48
            z+=hiss(t,770,6690)*arc(t,.00061,.112)*.368
            z+=sine(t,1319+t*18)*arc(t,.021,.287)*.177
            z+=sine(t,659-t*9)*arc(t,.047,.326)*.13
            z+=hiss(t,93,376)*arc(t,.021,.252)*.49
        if k==3:
            z=.75*sub+.41*transient+.36*body
            z+=curve(t,723,137,44)*arc(t,.002,.057)*.71
            z+=curve(t,3073,470,61)*arc(t,.00081,.022)*.367
            z+=sine(t,743)*arc(t,.018,.062)*.115
        if k==4:
            p=t*TAU
            z=.68*sub+.16*transient+.16*body
            z+=.472*np.sin(p*147.+1.29*np.sin(p*73.5)+.39*np.sin(p*17.))*arc(t,.0038,.123)
            z+=.374*np.sin(p*442+np.sin(p*46))*arc(t,.009,.068)
            z+=.224*hiss(t,2365,7030)*arc(t,.004,.053)
            z+=sine(t,880)*arc(t,.066,.112)*.056
        if k==5:
            z=sub*.94+transient*.484+body*.39
            z+=curve(t,394,35,7.4)*arc(t,.0069,.28)*.627
            z+=curve(t,1810,116,13.)*arc(t,.0018,.127)*.347
            z+=hiss(t,77,371)*arc(t,.014,.355)*.51
            z+=sine(t,91.-19.*t)*arc(t,.113,.46)*.34
            z+=np.sin(TAU*t*217.+4.1*np.sin(TAU*t*51.))*arc(t,.28,.251)*.364
            z+=hiss(t,313,3150)*arc(t,.26,.2)*.371
        echo('far_'+str(k),np.tanh(z*1.34),.936,(.196,.31,.47,.177,.129,.427)[k],period*.81,.143)
    for name,k in [('chirp',0),('tether',1),('unhook',2),('align',3),('shard',4),('rush',5),('scan',6),('postmark',7)]:
        t=secs([1.13,1.11,.84,1.61,1.26,1.17,2.76,2.97][k])
        def ping(offset,f,fr=.142,gain=1.,fall=.94):
            s=np.maximum(t-offset,0.)
            return (curve(s,f*fall,f,26.)+.331*sine(s,f*2.003)+.117*sine(s,f*4.112))*arc(s,.013,fr)*gain
        if k==0:z=ping(.0,832,.097,.641,.53)+ping(.118,1246,.113,1.,.72)+ping(.319,1173,.134,.72,1.07)
        if k==1:
            z=(.74*hiss(t,273,6467)+curve(t,289,1374,11))*arc(t,.003,.118)
            z+=curve(t,413,115,8)*arc(t,.027,.21)+.39*hiss(t,2700,6100)*arc(t,.021,.146)
            z+=.43*ping(.071,2111,.157)
        if k==2:z=(curve(t,416,77,62)+.52*hiss(t,297,3316))*arc(t,.002,.131)+ping(.03,539,.237,.47)
        if k==3:z=ping(.0,587.3,.377)+ping(.116,880,.388,.61)+ping(.263,1318.5,.29,.49)
        if k==4:
            z=hiss(t,221,3410)*arc(t,.003,.037)*.78+curve(t,401,81,59)*arc(t,.001,.113)*.56
            for i in range(16):z+=ping(rng.uniform(.0,.267),rng.uniform(1763.,4610.),.098,rng.uniform(.061,.284))
        if k==5:z=(hiss(t,129,2223)+.45*curve(t,323,65,6))*arc(t,.131,.181)+curve(t,122,47,8)*arc(t,.046,.196)
        if k==6:
            z=curve(t,431,193,3)*arc(t,.021,.414)*.49+hiss(t,513,8266)*arc(t,.108,.246)*.25
            for j in range(3):z+=ping(.053+j*.34,880,.441,.47*(.73**j),.974)
        if k==7:
            z=sum(ping(o,f,.72,v,1.) for o,f,v in [(0.,220,1.),(.156,329.6,.861),(.371,440,.71),(.93,587.33,.643)])
            z+=.66*curve(t,179,55,27)*arc(t,.001,.331)
        echo(name,z,.791,.35 if k!=6 else .61,1.21,.163)


def tracks():
    presets=[
        ('sand',251,84,1617,7840,.498,.126),
        ('boards',338,104,427,2864,.383,.093),
        ('rain',258,76,1370,7613,.42,.114),
        ('rail',407,94,876,4116,.31,.064),
        ('leaves',264,81,916,5770,.514,.127),
        ('ice',286,70,1762,8534,.581,.165),
        ('ivory',386,119,712,4239,.242,.052)]
    for mat,begin,end,lo,hi,cloth,decay in presets:
        for i in (1,2):
            t=secs(.69)
            heel=curve(t,begin*rng.uniform(.92,1.07),end,38.)*arc(t,.003,.061)
            heel+=.86*hiss(t,69,401)*arc(t,.007,.096)
            toe=.72*hiss(t,169,537)*arc(t,.012,.066)
            cloth0=hiss(t,lo,hi)*arc(t,.022,decay)*cloth
            z=heel+np.roll(toe,at(.084+.011*i))+cloth0
            if mat in ('boards','rail','ivory'):
                for k,f in enumerate({'boards':[283,437,581],'rail':[331,877,1616],'ivory':[407,1228,3188]}[mat]):
                    z+=.21/(1.+k*.42)*sine(t,f*(1.+.007*i))*arc(t,.001,.091+k*.021)
            if mat in ('rain','sand','leaves','ice'):
                for j in range(11):
                    a=np.maximum(t-rng.uniform(.015,.243),.0)
                    z+=hiss(t,973+rng.uniform(0,1548),9300)*arc(a,.001,.026)*rng.uniform(.051,.236)
                    if mat=='rain':z+=curve(a,rng.uniform(320.,720.),rng.uniform(900.,1772.),46.)*arc(a,.001,.037)*.262
            echo(mat+str(i),np.tanh(z),.797,.294 if mat in ('ivory','rail') else .127,.551,.076)


def bed(i):
    name='place_'+str(i)
    length=32. if i!=2 else 28.
    t=secs(length)
    N=len(t)
    y=np.zeros((N,2),F32)
    def cycle(n,phase=0.):return sine(t+phase,n/length)
    def wind(lo,hi,gain,depth=3,rise=1.):
        for k in range(2):
            a=.67+.27*cycle(depth,k*.417)+.173*cycle(depth+1,1.17+k*.113)
            b=close(hiss(t,lo,hi),.5,.5)
            b+=np.roll(close(hiss(t,lo,hi),.5,.5),N//2)*.61
            y[:,k]+=b*gain*a**rise
    def scatter(count,duration,render):
        t0=secs(duration)
        for k in range(count):
            a=close(np.asarray(render(t0,k),dtype=F32),.007,.081)
            put(y,a,rng.integers(0,N),rng.uniform(-.87,.87),rng.uniform(.71,1.12))
    def rain(s,k):
        return (curve(s,rng.uniform(261.,921.),rng.uniform(912.,1901.),67.)*.66+.74*hiss(s,1293,7124))*arc(s,.0014,.034)*.462
    def bird(s,k):
        n=[727.,981.,1080.,1352.][k%4]
        start=rng.uniform(1.036,1.247)
        return .271*(curve(s,n*.6,n,18)+.37*curve(s,1.84*n,2.01*n,18))*arc(s,.047,.156)+.227*curve(np.maximum(s-.294,.0),n*start,n*.941,12.)*arc(np.maximum(s-.294,.0),.009,.152)
    def swell(s,k):
        return (.42*hiss(s,144,1246)+hiss(s,1360,5817)*.221)*arc(s,.346,1.661)
    if i in (0,6,7,8):
        wind(43,414,.521,5)
        wind(870,6873,.26,8,2.19)
        scatter(13,5.4,swell)
        if i not in (7,8):
            scatter(9,1.28,bird)
            scatter(19,.32,rain)
        if i in (6,7):
            y[:,0]+=(.167*cycle(1760)+.097*cycle(3532))*(.87+.23*cycle(3))
            y[:,1]+=(.167*cycle(1760)+.097*cycle(3535))*(.87+.23*cycle(3))
            scatter(7,2.3,lambda s,k:(.284*hiss(s,119,385)+.24*curve(s,178,119,5.))*arc(s,.038,.183))
    if i==1:
        wind(839,12923,.281,2)
        wind(47,941,.413,4)
        scatter(279,.34,rain)
        scatter(88,.31,lambda s,k:rain(s,k)*1.91)
        scatter(3,5.1,lambda s,k:1.36*hiss(s,41,111)*arc(s,.187,1.37))
        y+=((cycle(3200)*.071+cycle(6400)*.038)*(.62+.25*cycle(6)))[:,None]
    if i==2:
        wind(53,611,.671,7)
        wind(431,4306,.297,11,1.84)
        y[:,0]+=cycle(1890)*.291+cycle(3628)*.117
        y[:,1]+=cycle(1890)*.291+cycle(3627)*.117
        for k in range(112):
            s=secs(.44)
            wheel=curve(s,321,65,36.)*arc(s,.004,.073)+.72*hiss(s,126,456)*arc(s,.004,.063)
            put(y,close(wheel),at(k*.25+.034*(k%2)),.29*(-1)**k,.321 if k%4 in (0,1) else .145)
        scatter(6,4.2,lambda s,k:curve(s,491.,242.,.51)*arc(s,.313,.694)*.18+.47*hiss(s,381,1719)*arc(s,.337,.61))
    if i==3:
        wind(99,862,.273,4)
        wind(1226,7600,.17,7)
        scatter(72,.67,lambda s,k:rain(s,k)*1.42)
        scatter(22,1.13,bird)
        scatter(12,3.7,lambda s,k:hiss(s,671,3207)*arc(s,.234,1.31)*.133)
    if i==4:
        wind(37,366,.684,4,2.)
        wind(815,4129,.252,5,1.86)
        wind(141.,201.,.144,3)
        scatter(8,4.2,lambda s,k:curve(s,317.,rng.uniform(390.,720.),.72)*arc(s,.474,.979)*.209)
        scatter(5,2.2,lambda s,k:(hiss(s,101,1099)+.464*curve(s,125.,57.,31))*arc(s,.004,.146)*.312)
    if i==5:
        wind(40,282,.439,4)
        wind(680,3107,.172,6,1.5)
        scatter(6,6.4,lambda s,k:curve(s,54.+k,103.+k,.76)*arc(s,.671,2.1)*.36+hiss(s,171,411)*arc(s,.741,.88)*.119)
        scatter(16,3.1,lambda s,k:np.sin(TAU*s*freq([74,81,86,90,93][k%5]))*arc(s,.006,.723)*.082)
    if i==9:
        # Air valves, a companion sonar call, the gap before a distant reply.
        wind(38,214,.46,3)
        wind(330,1243,.133,4)
        wind(96,314,.1,7)
        scatter(97,.48,lambda s,k:curve(s,196.+k*4.3,685.+k*6.1,3.1)*arc(s,.006,.065)*.117)
        for j,(start,freq0,pan) in enumerate([(1.,119.,-.53),(5.2,71.,.31),(14.8,144.,.62),(23.3,97.,-.23),(27.6,121.,.41)]):
            u=secs(4.77)
            bend=1.-np.exp(-u*1.93)
            f=freq0*(.81+.687*bend+.132*np.sin(u*2.74+j*1.31)-.49*(u/4.77)**2)
            phase=TAU*np.cumsum(f)/RATE
            song=(.46*np.sin(phase)+.26*np.sin(phase*2.016)+.164*np.sin(phase*3.01+.27*np.sin(u*7.1)))*arc(u,.56,1.87)
            put(y,close(song,.43,1.18),at(start),pan,.711)
        for j in range(5):
            u=secs(.931)
            tone=sine(u,523.25 if j%2 else 783.99)*arc(u,.014,.371)
            put(y,close(tone),at(2.76+j*6.0),.37*(-1)**j,.054)
    if i==10:
        wind(117,716,.27,4,1.61)
        wind(1054,7881,.219,7,2.31)
        scatter(11,1.41,bird)
        scatter(56,.29,lambda s,k:noise(s,rng,1860,6734)*arc(s,.014,.072)*.11)
        scatter(27,2.37,lambda s,k:(sine(s,freq([76,79,81,86,88][k%5]))+.54*sine(s,freq([76,79,81,86,88][k%5])*1.994))*arc(s,.004,.46)*.117)
    if i==11:
        wind(32,192,.614,2,1.46)
        wind(693,2776,.148,9,2.77)
        scatter(236,.37,lambda s,k:(.641*hiss(s,1261,6881)+curve(s,468.,74.,36.))*arc(s,.0008,.041)*.177)
        scatter(21,1.36,lambda s,k:noise(s,rng,50,733)*arc(s,.003,.314)*.834)
        for j in range(16):
            u=secs(1.91)
            slam=curve(u,92.,66.,8.)*arc(u,.013,.476)+noise(u,rng,218,1190)*arc(u,.043,.19)
            put(y,close(slam),at(j*2.+.17),.46*(-1)**j,.41)
    y=band(np.r_[y[-RATE:],y],36.,14490)[RATE:]
    y=np.tanh(y*.54)
    y*=min(.103/rms(y),.92/abs(y).max())
    write(name,y,None)


def chords():
    global rng
    rng=np.random.default_rng(22191)
    # Short harmonic identifiers. First two notes double as a call-and-answer
    # with the player's field sound. Most energy stays out of the voice band.
    for i in range(6):
        t=secs((1.16,1.48,1.72,1.346,2.63,2.817)[i])
        contour=[(293.,880.),(178.,91.),(659.,1318.),(440.,983.),(146.,587.),(147.,37.)][i]
        a,b=contour
        z=curve(t,a,b,10.7)*arc(t,.029,.27)
        z+=.39*curve(t,a*1.5,b*1.5,16.)*arc(t,.019,.271)
        z+=.41*curve(t,516,68,23.)*arc(t,.004,.184)
        z+=.38*hiss(t,716,5523)*arc(t,.011,.179)
        notes=[[62,69,73,76],[36,43,48],[69,76,81],[65,72,76,79,77],[50,57,62,64,69,72],[34,41,46,55]]
        for j,n in enumerate(notes[i]):
            q=np.maximum(0.,t-.081-j*(.061 if i<4 else .111))
            ph=TAU*q*freq(n)
            z+=(np.sin(ph+.417*np.sin(ph*.5))+.17*np.sin(ph*2.001))*arc(q,.014 if i!=4 else .043,.192 if i<4 else .538)*.521
        if i==1:z+=hiss(t,77,476)*arc(t,.084,.41)*.74
        if i==5:z+=curve(t,53,137,2.)*arc(t,.323,.581)*.72
        echo("bloom_%d"%i,np.tanh(z),.813,.48,1.311,.207)


def additional():
    global rng
    rng=np.random.default_rng(312478)
    for i in [9,10,11]:bed(i)

if __name__=='__main__':
    if "additional" in sys.argv:
        additional()
        sys.exit(0)
    if "chords" in sys.argv:
        chords()
        sys.exit(0)
    reflection()
    tracks()
    for k in range(9):bed(k)
    additional()
    chords()
