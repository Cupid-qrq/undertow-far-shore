"""Measure dynamic balance in the actual engine mix captured by listen.gd."""
from pathlib import Path
import sys,json
import numpy as np
from scipy.signal import correlate, resample_poly
from instrument import BASE,sf,OUT,RATE,rms

def measure(folder):
    x,sr=sf.read(folder/'out.wav',dtype='float32',always_2d=True)
    assert sr==RATE and x.shape[1]==2 and len(x)>32.77*RATE
    sources=[]
    for key in ('coast_2','tide_2'):
        y,rate=sf.read(OUT/(key+'.ogg'),dtype='float32',always_2d=True)
        assert rate==sr
        sources.append(y[:10*sr].mean(axis=1))
    y=x.mean(axis=1)
    out=[]
    for a,b in ((1.,2.4),(4.,5.88),(8.3,8.93)):
        lo=int(a*sr)
        hi=int(b*sr)
        v=y[lo:hi]
        points=[]
        lags=[]
        for s in sources:
            start=lo-sr//2
            result=correlate(s[start:hi+sr//2],v,'valid',method='fft')
            lag=int(np.argmax(result)+start-lo)
            lags.append(lag)
            points.append(s[lo+lag:hi+lag])
        group=np.column_stack(points)
        gains,_,_,_=np.linalg.lstsq(group,v,rcond=None)
        fit=1-rms(v-group@gains)/rms(v)
        out.append(dict(start=a,end=b,rms=rms(v),coast=float(gains[0]),tide=float(gains[1]),sync=lags,fit=fit))
    labels=['far_%d'%i for i in range(6)]
    labels+=['petrel_'+s for s in ['wake','catch','return','play','edge0','edge1','edge2','edge3','hit']]
    labels+=['engine_hull','engine_spray','seabird_choir']
    props=[rms(x[int(t*sr):int((t+.883)*sr)]) for t in np.arange(10.,32.,1.25)]
    assert len(props)==len(labels)
    result={'segments':out,'fx':dict(zip(labels,props)),'peak':float(abs(x).max()),'sample_rate':sr}
    s,hz=sf.read(OUT/'vo_b04.ogg',dtype='float32',always_2d=True)
    assert sr==36000 and hz==24000
    reference=resample_poly(s.mean(axis=1),3,2)
    presets=[]
    for n,label in enumerate(('cinema','dialogue','night')):
        lo=int((35+8*n-.46)*sr)
        section=y[lo:lo+int(sr*5.7)]
        offset=int(np.argmax(correlate(section,reference,mode='valid',method='fft')))
        part=section[offset:offset+len(reference)]
        g=float(np.dot(part,reference)/np.dot(reference,reference))
        corr=float(np.corrcoef(part,reference)[0,1])
        delta=rms(part-g*reference)
        assert .052<offset/sr<1.13 and g>.32 and corr>.56,(label,offset,g,corr)
        presets.append(dict(name=label,voice='b04',offset=(lo+offset)/sr,correlation=corr,voice_gain=g,
                            peak=float(abs(part).max()),residual_rms=delta,
                            voice_over_residual_db=round(float(20*np.log10(rms(reference)*g/max(delta,1.e-9))),3)))
    assert presets[1]['voice_gain']>presets[0]['voice_gain']
    assert presets[1]['voice_over_residual_db']>presets[0]['voice_over_residual_db']+2.
    assert presets[2]['peak']<presets[0]['peak'] and presets[2]['voice_over_residual_db']>0.
    log=(folder/'engine.log').read_text(encoding='utf8')
    assert all('preset '+str(i)+' compressor='+v in log.lower() for i,v in enumerate(('false','false','true')))
    assert log.count('ENVELOPE ')==3
    result['dialogue']=presets
    print(json.dumps(result,indent=2))
    assert out[0]['coast']>.18 and abs(out[0]['tide'])<.04
    assert out[1]['tide']>out[1]['coast'] and out[1]['tide']>.25
    assert abs(out[1]['sync'][0]-out[1]['sync'][1])<7
    assert abs(out[2]['tide'])<.11 and out[2]['coast']>out[1]['coast']
    assert min(props)>.004 and result['peak']<.996
    data=BASE/'qa/shore/metrics'
    data.mkdir(parents=True,exist_ok=True)
    (data/'audio.json').write_text(json.dumps(result,indent=2),encoding='utf8')
    print('MIX PASS')

if __name__=='__main__':measure(Path(sys.argv[1]))
