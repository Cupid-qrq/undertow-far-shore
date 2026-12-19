"""UNDERTOW audio suite. No sampled instruments. Two synced 32-bar stems, title theme, sea and effects."""
from pathlib import Path
import sys
import numpy as np
from scipy import signal as s
root=Path(__file__).resolve().parents[1]
import soundfile as sf
out=root/'game/audio'
sr=32000
tau=2*np.pi
rng=np.random.default_rng(812)
def tsec(d):return np.arange(round(sr*d))/sr
def filt(x,lo=0,hi=14000,n=2):
    return s.sosfilt(s.butter(n,[lo,hi] if lo else hi,btype='bandpass' if lo else 'lowpass',fs=sr,output='sos'),x,axis=0)
def dust(t,lo=0,hi=14000):
    a=filt(rng.normal(size=len(t)),lo,hi)
    return a/max(.001,np.std(a))
def pitch(n):return 440*2**((n-69)/12)
def hz(t,f):return np.sin(t*tau*f)
def swoop(t,a,b,k):
    return np.sin(tau*(t*b+(a-b)/k*(1-np.exp(-k*t))))
def env(t,decay,attack=.001):return np.exp(-t/decay)*(1-np.exp(-t/attack))
def sat(a,drive=1.):return np.tanh(a*drive)
def delay(a,t):
    n=round(t*sr)
    return np.pad(a,(n,0))[:len(a)]
def save(name,a,g=.92,edge=.006,loop=False):
    if not loop:
        n=int(edge*sr)
        a[:n]*=np.linspace(0,1,n)
        a[-n:]*=np.linspace(1,0,n)
    a=a*g/max(.0001,np.max(np.abs(a)))
    with sf.SoundFile(out/(name+'.ogg'),'w',sr,1 if a.ndim==1 else 2,format='OGG',subtype='VORBIS') as stream:
        for j in range(0,len(a),8192):stream.write(a[j:j+8192])
    print(name,round(len(a)/sr,2),round(np.std(a),3),flush=True)
def echo(a,wet=.25,span=.63):
    t=tsec(span)
    ir=dust(t,150,7200)*env(t,.21,.049)
    ir/=np.sqrt(np.sum(ir**2))
    ir[:round(.026*sr)]=0
    return a+wet*s.fftconvolve(a,ir)[:len(a)]+wet*delay(a,.082)*.39+wet*delay(a,.173)*.25

def effects():
    for j,(key,a,b) in enumerate([('arc',1520,203),('rift',826,105),('vanta',2330,157)]):
        t=tsec([.52,.96,1.44][j])
        sub=swoop(t,[255,210,343][j],[72,48,47][j],45)*env(t,[.061,.162,.221][j])
        zap=swoop(t,a,b,[44,37,23][j])*env(t,[.041,.08,.107][j])
        tick=dust(t,1600,9600)*env(t,.008)
        crack=dust(t,200,4720)*env(t,[.032,.086,.115][j])
        slap=delay((dust(t,680,7400)+hz(t,711)*.45)*env(t,.024),[.048,.107,.13][j])
        pad=swoop(t,a*1.34,b*1.61,9)*env(t,.136)
        y=sat(1.4*sub+.64*zap+.75*tick+.41*crack+.221*slap+.118*pad,1.41)
        y+=dust(t,62,650)*env(t,[.112,.227,.35][j],.03)*.25
        if j==2:y+=.19*delay(swoop(t,2700,80,11)*env(t,.215),.17)
        save(key,echo(y,.31),.949,.001)
    t=tsec(.75)
    for key,a,b,d in [('pulse',520,90,.107),('aim',383,1585,.38),('prime',172,861,.251),('swoop',970,83,.13),('lance',2748,228,.092),('arrival',90,465,.218)]:
        z=swoop(t,a,b,7.6)*.56+swoop(t,a*1.51,b*1.478,7.)*.33+swoop(t,a*.49,b*.47,7.2)
        z+=.27*dust(t,340,3100)
        save(key,echo(sat(z*env(t,d,.023 if b>a else .002)),.21),.88)
    for key,a,b,d in [('step1',239,73,.055),('step2',279,85,.064),('land',365,55,.11),('jump',144,82,.092),('jump2',146,390,.107),('slide',243,135,.193),('dash',553,89,.144),('vent',223,522,.233),('switch',451,253,.075),('latch',1046,315,.045)]:
        t=tsec(1.06)
        base=swoop(t,a,b,29)*env(t,d)*.87
        bruiser=dust(t,71,496)*env(t,d*1.35)*.79
        sand=dust(t,1700,7300)*env(t,d*.84)*.21
        cloth=dust(t,450,2100)*env(t,d*1.11,.047)*.42
        if key in ['dash','jump2','slide']:
            base+=.37*swoop(t,910,150,9.3)*env(t,.153,.06)
            cloth*=2.2
        if key in ['switch','latch','vent']:
            metal=echo((dust(t,3207,10800)*.39+swoop(t,1217,947,166)*.3)*env(t,.031),.41)
            base*=.5
            bruiser*=.5
            cloth*=.71
            sand+=metal+delay(metal,.082 if key!='vent' else .264)*.93
        save(key,echo(sat(base+bruiser+cloth+sand),.146),.86)
    for key,scale in [('shatter',.49),('core',1.07),('wave',.78),('offline',.76),('gate',.87),('surge',.88),('finale',1.76)]:
        t=tsec(4.*scale)
        y=dust(t,30,273)*env(t,.51*scale,.008)*.82+dust(t,850,5800)*env(t,.117*scale)*.369
        y+=swoop(t,184,33,15/scale)*env(t,.37*scale)*1.1
        for j in range(12):
            f=rng.uniform(278,3100)
            ping=(dust(t,1220,7800)+swoop(t,f,f*.69,9.))*env(t,rng.uniform(.031,.122))*.125
            y+=delay(ping,scale*rng.uniform(0,.71))
        if key=='gate':
            y+=s.sawtooth(tau*t*47)*env(t,1.,.086)*.36
            y+=delay(y*.87,1.62)
        if key in ['surge','wave','finale','offline','core']:
            y+=swoop(t,44,90 if key in ['surge','finale'] else 24,4.)*env(t,.883*scale,.04)
            y+=swoop(t,114,882 if key=='surge' else 66,4.)*env(t,.427*scale,.026)*.58
            y+=hz(t,146.83)*env(t,scale*1.1,.21)*.23
        save(key,echo(sat(y,1.23),.348,1.1),.97)
    for key,notes,d in [('hover',[82],.034),('click',[62,74],.072),('hit',[82,70],.041),('critical',[94,89],.066),('break',[69,88,93],.109),('online',[62,74,81],.197),('clear',[62,69,74,77],.305),('warning',[69,68,69,68],.176),('ready',[74,81,86],.28),('pickup',[86,93],.157),('chapter',[38,50,57,65],.45)]:
        t=tsec(d*4.7)
        y=np.zeros(len(t))
        for j,n in enumerate(notes):
            f=pitch(n)
            z=(hz(t,f)+.42*hz(t,f*2.006)+.17*hz(t,f*3.017)+.2*dust(t,2800,7400))*env(t,d*.71,.002)
            y+=delay(z,j*d*.58)
        if key in ['hit','critical','break']: y+=.57*dust(t,3560,11336)*env(t,.027)+swoop(t,852,205,61)*env(t,.038)
        if key=='warning':y+=.26*s.sawtooth(tau*220*t)*env(t,.43)
        save(key,echo(sat(y),.21),.875,.001)
    for key in ['hurt','crack']:
        t=tsec(.624)
        y=(swoop(t,324,48,63)*1.45+dust(t,50,915))*env(t,.128)
        if key=='crack':
            y+=.54*dust(t,1333,11988)*env(t,.141)+swoop(t,2734,550,13)*env(t,.118)
        save(key,sat(y),.95)
def sea():
    t=tsec(9.7)
    f=56+12*np.sin(t*1.3)+10*np.cos(t*.496)+23*np.tanh((t-2.)*2.)-28*np.tanh(t-4.)+np.sin(t*29.)*.82
    ph=np.cumsum(f)*tau/sr
    envelope=np.minimum(1.,t/.92)*np.maximum(0.,np.minimum(1.,(6.7-t)/3.5))
    body=(np.sin(ph)+.56*np.sin(ph*1.99)+.28*np.sin(ph*3.)+.19*np.sin(ph*3.97))*envelope
    long=delay(body*.53,1.37)+delay(body*.26,2.45)
    save('song',echo(sat(body+long),.74,2.8),.88)
    t=tsec(32.)
    waves=np.empty((len(t),2))
    for j in range(2):
        sea=dust(t,52,1280)*.48+dust(t,830,6900)*.106
        sea*=.748+.23*hz(t,.125)+.17*np.sin(tau*t*.21875+j*.6)
        air=dust(t,37,175)*.61+dust(t,223,355)*.135
        air*=.65+.2*hz(t,.09375)
        for sec in [2.6,8.4,15.,21.2,27.7]:
            f=np.maximum(t-sec,.0)
            sea+=dust(t,175,3600)*env(f,1.55,.42)*.77
        waves[:,j]=sat(air+sea,.56)
    save("ocean",waves,.84,loop=True)
    t=tsec(12.)
    hum=(hz(t,48)*.45+.14*hz(t,96)+hz(t,72.25)*.33+dust(t,77,288)*.56+.18*dust(t,1280,5100))*(.83+hz(t,.5)*.13)
    save('room',sat(hum),.72,loop=True)

def music(theme):
    # D minor, 32 bars. Score layers keep an identical pulse and duration.
    bpm=80 if theme=='theme' else 126
    beat=60/bpm
    bars=24 if theme=='theme' else 32
    length=int(sr*bars*beat*4)
    data=np.zeros((length,2))
    t=np.arange(length)/sr
    roots=[38,34,29,36,38,34,41,33]
    chords=[[50,57,65,76],[46,53,62,69],[41,48,57,64],[48,55,64,74],[50,57,65,72],[46,53,62,69],[53,60,69,76],[45,52,60,67]]
    melody=[74,None,77,81,76,None,72,None,74,None,69,72,65,None,69,None,69,72,76,None,81,None,84,None,79,None,76,None,74,None,None,None]
    def put(pos,x,vol=1.,pan=0.):
        i=int(sr*pos*beat)%length
        q=x[:,None]*np.array([[1.-pan,1.+pan]])*vol
        n=min(length-i,len(x))
        data[i:i+n]+=q[:n]
        if n<len(x):data[:len(x)-n]+=q[n:]
    def pad(n,d):
        f=pitch(n)
        x=tsec(d)
        a=x/d
        return sum(np.sin(tau*f*x*v+rng.uniform(0,tau)) for v in [.994,1.,1.003,2.001])*.21*(np.sin(a*np.pi)**1.13)
    def bell(n,d=2.8):
        f=pitch(n)
        x=tsec(d)
        y=hz(x,f)*env(x,d*.252,.012)
        y+=hz(x,f*1.0023)*env(x,d*.31,.021)*.62
        y+=hz(x,f*2.012)*env(x,d*.162)*.274
        y+=hz(x,f*3.036)*env(x,d*.121)*.163
        y+=dust(x,600,6900)*env(x,.018)*.028
        return y*(1.-x/d)
    drums=theme=='drive'
    if drums:
        k=tsec(.52)
        kick=sat((swoop(k,227,42,38)+.283*dust(k,117,3691)*env(k,.017))*env(k,.135),2.4)
        snare=sat((swoop(k,378,166,80)*env(k,.051)+dust(k,1230,8132)*env(k,.087)*.81),1.48)
        hat=dust(k,6742,13934)*env(k,.031)
        tom=sat(swoop(k,223,75,45)*env(k,.107)+.5*dust(k,467,2900)*env(k,.044))
    for i in range(bars):
        c=(i//2)%8
        m=chords[c]
        b=4*i
        root=roots[c]
        if not drums:
            if i%2==0:
                for j,n in enumerate(m):
                    put(b-1.8,pad(n,beat*12.2),.26-.026*j,[-.2,.5,-.45,.29][j])
                put(b-1.3,pad(root-12,beat*11.2),.365)
                put(b-.88,pad(root,beat*10.),.293)
            for j in range(4):
                n=melody[(i*4+j)%32]
                if n and (theme=='theme' or (i%16>=8 and j%2==0)):
                    put(b+j,bell(n+(0 if i<16 else -12),3.6),.089 if theme=='theme' else .051,.25)
                if j%2==0 and (i>=4 or theme!='theme'):
                    put(b+j+.5,bell(m[(i+j)%4],2.47),.062,-.37)
            if theme=='theme' and i%4==0:
                low=tsec(5.61)
                put(b,swoop(low,114,pitch(root-12),5)*env(low,1.56,.068),.265)
                put(b,dust(low,31,157)*env(low,1.43,.1),.119)
        else:
            for j in [0,1.5,2.75,3.5] if i%2 else [0,.75,2.5]:
                put(b+j,kick,.69)
            for j in [1,3]:
                put(b+j,snare,.224,.093)
                put(b+j+.026,snare,.116,-.23)
            for j in range(8):
                put(b+j*.5,hat,.057 if j%2 else .024,.25*(-1)**j)
                f=pitch(root-(12 if root>=34 else 0))
                x=tsec(beat*.475)
                loop=sat(hz(x,f)+.62*s.sawtooth(tau*x*f*2)+.12*s.sawtooth(tau*x*f*3.),1.9)
                bass=filt(loop,0,535 if j in [0,3,6] else 252)
                put(b+j*.5,bass*env(x,.166,.006)*(1.-x/x[-1])**.32,.413 if j in [0,3,6] else .19)
                f=pitch(m[[0,2,1,3,2,1,3,1][j]]+12)
                synth=sat(s.sawtooth(tau*x*f)+.52*s.sawtooth(tau*x*f*1.013))
                put(b+j*.5,filt(synth,0,2450)*env(x,.088,.006),.076 if i%8>=4 else .043,.42*(-1)**j)
            if i%4==3:
                for j in [2.5,3.25,3.5,3.75]:put(b+j,tom,.287,rng.uniform(-.42,.42))
            if i%8==0:
                x=tsec(2.9)
                put(b,dust(x,3300,10700)*env(x,.42),.083)
                f=pitch(m[0]-12)
                put(b,filt(s.sawtooth(tau*x*f)+s.sawtooth(tau*x*f*1.014),0,605)*env(x,1.04,.13),.21)
    # Circular delay and stereo reverberation leave no decay discontinuity at the loop point.
    for channel in range(2):
        ir_t=tsec(2.87 if not drums else .83)
        impulse=dust(ir_t,127,6170)*env(ir_t,.62 if not drums else .16,.052)
        impulse/=np.linalg.norm(impulse)
        z=s.fftconvolve(data[:,channel],impulse)
        tail=z[length:]
        z[:len(tail)]+=tail
        data[:,channel]+=z[:length]*(.63 if not drums else .19)
        data[:,channel]+=.171*np.roll(data[:,1-channel],round(sr*beat*(.75+channel*.5)))
    data=filt(data,24,12500)
    save(theme,sat(data,1.74 if not drums else 1.1),.927,loop=True)
def polar():
    """160 BPM breakbeat in D minor. The two-bar bassline drives the night trial."""
    rng.bit_generator.state=np.random.default_rng(7107).bit_generator.state
    beat=60./160
    length=round(128*beat*sr)
    mix=np.zeros((length,2))
    def play(at,x,gain,pan=0.):
        i=round(at*beat*sr)%length
        zz=gain*x[:,None]*np.array([[1.-pan,1.+pan]])
        span=min(length-i,len(x))
        mix[i:i+span]+=zz[:span]
        if span<len(x):
            mix[:len(x)-span]+=zz[span:]
    d=tsec(.48)
    kick=sat(swoop(d,196,46,39)*env(d,.114,.001)+.371*dust(d,683,4990)*env(d,.013),2.63)
    snap=sat((hz(d,212)*env(d,.066)+dust(d,1410,8765)*env(d,.103)*.73),1.38)
    clap=echo(snap,.39,.321)
    hat=dust(d,6440,13950)*env(d,.027)
    openhat=dust(d,4499,13176)*env(d,.082)
    for i in range(32):
        b=i*4.
        part=(i//2)%4
        root=[38,34,41,36][part]
        motif=[[62,69,74,77],[58,65,69,74],[65,72,77,81],[60,67,72,76]][part]
        if i%8!=7:
            for j in ([0.,2.5] if i%2==0 else [.0,1.75,2.5]):
                play(b+j,kick,.79)
            for j in [1.,3.]:
                play(b+j,clap,.42)
                play(b+j+.055,snap,.106,.43)
        else:
            for j in [.0,1.5,2.75,3.5]:
                play(b+j,kick,.66)
            for j in [1.,2.25,3.,3.75]:
                play(b+j,clap,.299)
        for j in range(16):
            play(b+.25*j,hat,.054 if j%2 else .021,.39*np.sin(2.*j))
        for j in [.5,2.5]:
            play(b+j,openhat,.063,-.24)
        for j in [.0,.75,1.5,2.5,3.25]:
            t=tsec(.401)
            f=pitch(root-(12 if root>37 else 0)+(7 if j==3.25 and i%2 else 0))
            bass=hz(t,f)+.26*hz(t,f*2.)+.157*s.sawtooth(tau*f*t)
            diff=filt(s.sawtooth(tau*f*2.016*t)+s.sawtooth(tau*f*2.002*t),0,592)
            play(b+j,sat(bass+.25*diff,1.35)*env(t,.116,.014),.47)
        for j in range(8):
            k=(j+int(i%2))%4
            t=tsec(.61)
            f=pitch(motif[k]+(12 if i>=16 and k==0 else 0))
            tone=(hz(t,f)+.51*hz(t,f*1.005)+.166*hz(t,f*2.007))*env(t,.102,.007)
            play(b+.5*j,tone,.122 if j%3==0 else .058,.49*(-1.)**j)
            play(b+.5*j+.75,tone,.023,-.57*(-1.)**j)
        if i%2==0:
            t=tsec(beat*9.)
            window=np.sin(t*np.pi/t[-1])**1.24
            for k,n in enumerate(motif):
                f=pitch(n-12)
                pad=hz(t,f)+hz(t,f*.995)+.61*hz(t,f*2.006)
                play(b-.66,pad*window,.047,[-.51,.41,.23,-.37][k])
        if i%8==0:
            t=tsec(2.35)
            play(b,dust(t,1600,10233)*env(t,.58,.027),.069)
            play(b,swoop(t,175,37,5.)*env(t,.58,.032),.16)
        if i%8==7:
            t=tsec(beat*3.99)
            play(b,dust(t,423,7919)*(t/t[-1])**2.9,.091)
    for k in range(2):
        t=tsec(1.71)
        echo_ir=dust(t,317,6841)*env(t,.33,.047)
        echo_ir/=np.linalg.norm(echo_ir)
        z=s.fftconvolve(mix[:,k],echo_ir)
        z[:len(z)-length]+=z[length:]
        mix[:,k]+=z[:length]*.139
    save('polar',sat(filt(mix,24,12319),1.36),.925,loop=True)

def coda():
    """The theme's opening notes return as struck glass when the lamp catches."""
    rng.bit_generator.state=np.random.default_rng(270).bit_generator.state
    t=tsec(10.25)
    stereo=np.zeros((len(t),2))
    for n,start,level,pan in [(38,.0,.37,0.),(50,.0,.2,.34),(57,.3,.24,-.4),(65,.91,.19,.13),
                              (46,2.52,.44,-.22),(53,2.75,.36,.334),(62,3.32,.12,.2),
                              (41,4.55,.32,.24),(53,4.65,.29,-.24),(60,4.72,.17,-.41),(69,4.75,.18,.42)]:
        f=pitch(n)
        note=sum(hz(t,f*k) for k in (.995,1.,1.003,2.002))*.23*env(t,2.98,.754)
        stereo+=delay(note,start)[:,None]*np.array([1.-pan,1.+pan])*level
    for n,start,level in [(74,4.62,.18),(77,5.54,.152),(81,6.01,.13),(76,6.67,.09),(72,7.46,.108),(77,7.9,.066)]:
        f=pitch(n)
        bell=(hz(t,f)+.49*hz(t,f*1.003))*env(t,.95,.026)
        bell+=.29*hz(t,f*2.013)*env(t,.46,.011)+.067*hz(t,f*4.09)*env(t,.268)
        for c in range(2):
            stereo[:,c]+=level*delay(bell,start+c*.014)
            stereo[:,c]+=.26*level*delay(bell,start+.37+c*.194)
    for c in range(2):
        stereo[:,c]=echo(stereo[:,c],.51,2.69)
    stereo*=np.minimum(1.,np.maximum(.0,(10.25-t)/1.87))[:,None]
    save('coda',sat(stereo),.91,loop=True)

if __name__=='__main__':
    opts=sys.argv[1:] or ['fx','sea','theme','drift','drive','coda','polar']
    for key in opts:
        if key=='fx':effects()
        elif key=='sea':sea()
        elif key=='coda':coda()
        elif key=='polar':polar()
        else:music(key)
