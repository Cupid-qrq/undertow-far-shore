"""The Egret. Propulsion, hull wash and a wordless harbour response.
The choir is generated from harmonic series and vowel resonances. No recordings
or licensed sound effects are required for these sounds.
"""
from instrument import RATE, TAU, np, sine, secs, freq, at, impulse, convolve, noise, band, close, write, rms, put
from scipy import signal
rng=np.random.default_rng(170114)


def loops():
    t=secs(8.)
    def texture(a,b):
        x=noise(t,rng,a,b)
        end=x.copy()
        end[:at(.2)]=end[:at(.2)]*np.linspace(0,1,at(.2))+np.roll(x,-at(2.5))[:at(.2)]*np.linspace(1,0,at(.2))
        return close(end,.005,.011)
    rotor=sum(sine(t,35*k+.125*(k%3))*(.71 if k<3 else .26)/(1+k*.09) for k in range(1,10))
    hum=rotor*(.21+.029*sine(t,5.5))+.086*texture(36,171)
    hum+=(.051*texture(101,361)+.031*texture(1402,1903))*(1+.33*sine(t,2.75))
    hum+=.031*sine(t,532.25)+.022*sine(t,777.)
    write('engine_hull',np.column_stack([hum,hum*.94+np.roll(hum,73)*.123]),.71)
    spray=[]
    for i in range(2):
        x=texture(133,802)*.69+texture(3191,11511)*.46+texture(761,2259)*.31
        x*=1.+.163*sine(t,.625+i*.125)+.191*sine(t,1.125+i*.125)
        for j in range(68):
            t0=secs(.33)
            base=rng.uniform(321.,1760.)
            grain=np.sin(TAU*(base*t0+1030.*t0**2))*np.exp(-t0*54.)
            x+=np.roll(np.pad(grain,(0,len(x)-len(grain))),int(rng.random()*len(t)))*rng.uniform(.29,1.76)
        spray.append(x)
    write('engine_spray',np.column_stack(spray),.63)
    t=secs(3.74)
    blast=sum((.73/k**1.06)*np.sin(TAU*f*k*t+.19*np.sin(t*48.)) for k in range(1,10) for f in (111.,164.87,219.78))
    blast*=np.clip(t*6.,0,1)*np.clip((1.67-t)*7.,0,1)
    write('engine_call',np.stack([blast+.57*convolve(blast,impulse(rng,2.57,186,3612,.12),False) for _ in range(2)],axis=1),.86)


def singers():
    # Independent onsets, vibrato, breath and vowel colour for each part.
    beat=60./74
    t=secs(18.961)
    stereo=np.zeros((len(t),2))
    melody=[(0,69,1.46),(1.5,66,.48),(2,64,1.),(3,62,.71),
            (4,57,2.81),(7,64,.46),(7.5,66,.47),(8,69,1.8),(10,74,.8),
            (11,76,.74),(12,73,2.56),(14.75,69,.46),(15.42,66,.53),
            (16,67,.94),(17,69,.74),(18,64,.81),(19,62,1.42)]
    for v in range(11):
        breath=rng.uniform(.92,1.16)
        detune=rng.uniform(-.103,.093)
        tempo=rng.uniform(4.1,5.7)
        pan=rng.uniform(-.83,.83)
        for b,step,dur in melody:
            if v>7:
                step={69:66,66:62,64:61,62:57,57:62,74:69,76:73,73:69,67:64}[step]
            onset=1.08+b*beat+rng.uniform(-.041,.071)
            delta=secs((dur+.22)*beat)
            formant=rng.uniform(.95,1.067)
            f=freq(step+detune)
            voice=f*(1.+.006*sine(delta,tempo)*np.clip(delta*2.8,.0,1.)-.073*np.exp(-delta*31.)+.0019*sine(delta,1.57))
            phase=TAU*np.cumsum(voice)/RATE+rng.uniform(0,TAU)
            tone=np.zeros_like(delta)
            vowel=[(647,164,1.),(1181,179,.391),(2731,379,.236),(3962,361,.138)]
            if b in (1.5,3,7,7.5,14.75,16):vowel=[(447,147,1.),(891,231,.54),(2421,266,.191),(3683,285,.091)]
            for h in range(1,15):
                gain=sum(amp*np.exp(-.5*((f*h-c*formant)/width)**2) for c,width,amp in vowel)
                tone+=np.sin(phase*h)*(.046+gain)/h**.89
            tone=tone/max(.001,rms(tone))*.24+.026*noise(delta,rng,1326,6481)
            envelope=(1.-np.exp(-delta/.067))*np.clip((delta[-1]-delta)*4.9,0,1)*(.863+.091*sine(delta,2.16))
            put(stereo,tone*envelope,at(onset),pan,breath*(.58 if v>7 else 1.))
    for i in range(2):
        x=stereo[:,i]
        air=convolve(x,impulse(rng,2.91,223,5117,.057),False)
        wave=convolve(x,impulse(rng,1.679,293,3941,.01),False)
        stereo[:,i]=band(.611*x+.587*wave+.537*air,134,6092)
    write('seabird_choir',close(stereo,.52,2.14),.89)


if __name__=='__main__':
    loops()
    singers()
