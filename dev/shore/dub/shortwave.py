"""A stand-alone piece of radio theatre and an indexed, local dialogue library.

The four scenes use exactly the same dialogue files as the shipped game.
Mastering leaves the voice centre clear, with each location on a different
stereo bed. Music and sound effects are from the game and its soundtrack.
"""
from __future__ import annotations
from pathlib import Path
from hashlib import sha256
import sys, json, argparse, shutil, subprocess, math
from lines import production, existing, ROOT, WAVES, HERE, QA
sys.path.insert(0,str(HERE.parent))
from cut import RATE, pcm, signal, sf, np, METER, MEDIA, METRICS, ff, envelope, gain
from scipy.ndimage import maximum_filter1d, uniform_filter1d

ARCHIVE=MEDIA/'Radio'
OUTPUT=MEDIA/'Voices.mp3'
REPORT=METRICS/'radio.json'
SCRIPT=production()
SR=RATE
TITLE='那盏灯还亮着'
# Act labels and (cue, pause before, gain, stereo placement) edit sheet.
STORY=[
 ('两张票',[('o01',1.88,-.35,0),('memory_00',1.15,-.25,-.13),('o06',.36,0,-.105),
            ('o07',.083,.2,.14),('w02',.69,-2.1,-.36),('w07',.082,-2.6,.36)]),
 ('末班车',[('w17',1.05,-1.1,.13),('w11',.17,.0,.125),('w12',.072,-.44,-.147),
            ('w13',.071,-1.2,.241),('w14',1.34,.636,0)]),
 ('十七年后',[('o05',1.05,-.04,0),('b02',.91,.12,.077),('b03',.098,-.1,-.072),
             ('b06',.824,.079,.035),('b07',.172,.22,-.04)]),
 ('海峡来电',[('r01',1.18,-.05,.131),('r02',.053,-.16,-.096),('r03',.114,.14,.131),
             ('r04',.236,-.31,-.073),('r22',3.18,-.032,.123),('r23',.71,.43,0),
             ('memory_15',1.063,-.38,.054),('r24',.881,0,-.035)])
]
ORDER=('开场','燃灯屿','浮灯市','蓝线快车','苔庭','凝海天文台','天海之间','回信','遗音','白鹭号','逐浪救援','鲸眠港','巡航委托','共鸣','前传')
PLACES={'intimate':'身边','near':'近场','intercom':'船内通话','receiver':'海事电台','street':'街头','pa':'广播','vault':'回声大厅','tape':'旧磁带','letter':'留声信'}


def fingerprint(p):
    return sha256(p.read_bytes()).hexdigest()


def seconds(t):
    return round(t*SR)


def peaks(x,n):
    if x.ndim==2:x=x.mean(axis=1)
    q=np.array_split(x,n)
    level=np.array([np.sqrt(np.mean(w*w)) for w in q])
    return np.rint(100*(level/max(level.max(),.0001))**.736).astype(int).tolist()


def balance(x,position):
    # Equal-power stereo placement. The change is subtle enough to fold down.
    angle=(1.+position)*np.pi/4
    return x*np.array([np.cos(angle),np.sin(angle)],dtype='f4')*1.414214


def edit(archive,final):
    lines=[]
    starts={}
    parts=[]
    t=0.
    for name,scene in STORY:
        parts.append([round(t,4),name])
        for key,before,level,pan in scene:
            x,sr=sf.read(archive/('vo_'+key+'.ogg'),dtype='float32',always_2d=True)
            assert sr==24000 and x.shape[1]==2,key
            x=signal.resample_poly(x,2,1,axis=0)
            t+=before
            starts[key]=t
            lines.append((key,t,x,level,pan))
            t+=len(x)/SR
    duration=t+4.811
    # Pad the silent tail to a full MPEG-1 Layer III frame to avoid short end padding.
    n=math.ceil(seconds(duration)/1152)*1152
    duration=n/SR
    ambience=np.zeros((n,2),dtype='f4')
    voices=np.zeros_like(ambience)
    duck=np.zeros(n,dtype='f4')

    def bed(key,at,db,span=.0,source=.0,fi=.11,fo=.31,pan=.0):
        a=seconds(at)
        x=pcm(key,source,span)
        x=x[:n-a]
        assert len(x)>32 and a>=0,key
        ambience[a:a+len(x)]+=balance(envelope(x,seconds(fi),seconds(fo)),pan)*gain(db)

    a=starts
    bed('place_0',0.,-8.3,a['w02']+.32,0,.827,1.88)
    bed('master/08',0.,-7.36,a['w02']+2.,2.31,1.62,3.)
    bed('ocean',0.,-17.9,a['memory_00']+1.,2.95,.396,1.77,.097)
    bed('postmark',a['memory_00']-.983,-15.8,pan=-.16)
    for i in range(4):bed('boards'+str(1+i%2),a['memory_00']-.76+i*.379,-14.-i,pan=-.27+i*.136)
    bed('place_1',a['o07']+.688,-7.4,a['w17']-a['o07']+1.32,1.14,1.57,2.52)
    bed('master/03',a['w02']-1.794,-6.317,a['w17']-a['w02']+3.411,21.61,1.68,2.71)
    bed('place_2',a['w17']-1.,-5.21,a['w14']-a['w17']+2.78,1.86,.79,4.16)
    bed('master/04',a['w17']-.75,-6.76,a['w14']-a['w17']+2.16,8.28,1.743,2.31)
    bed('latch',a['w12']-.56,-12.01,pan=-.276)
    for i in range(4):bed('rail'+str(1+i%2),a['w13']-.393+i*.385,-11.-i,pan=.11+i*.118)
    bed('engine_spray',a['w14']-4.32,-8.63,7.3,.24,.842,2.371,.331)
    bed('master/06',a['w14']-.923,-8.85,a['r01']-a['w14']+1.52,3.652,2.36,3.65)
    bed('place_6',a['w14']-.762,-9.75,a['r01']-a['w14']+1.662,1.82,1.02,2.46)
    bed('bloom_0',a['o05']-.581,-11.93,pan=.095)
    bed('latch',a['b06']-.472,-12.8,pan=.136)
    bed('place_11',a['r01']-1.33,-6.72,a['r22']-a['r01']+1.67,2.43,1.28,2.82)
    bed('engine_call',a['r01']-1.086,-10.06,pan=.224)
    bed('master/09',a['r01']-.725,-6.26,a['r22']-a['r01']+2.15,31.22,.712,3.076)
    bed('engine_hull',a['r04']-.543,-8.66,7.96,0,.675,1.415,-.074)
    bed('engine_spray',a['r22']-5.183,-6.06,7.91,0,.673,1.255,.276)
    bed('bloom_4',a['r22']-2.447,-9.89)
    bed('seabird_choir',a['r22']+1.048,-5.079,min(18.,a['memory_15']-a['r22']+2.11),0.,2.99,3.952)
    bed('place_0',a['r22']-.61,-7.241,0.,.2,.771,2.194)
    c=a['memory_15']-2.71
    bed('master/01',c,-6.71,duration-c,109.-(duration-c),2.716,1.624)
    bed('ocean',t-2.98,-17.417,7.685,.0,1.47,2.138,.06)
    events=[]
    for key,start,clip,db,pan in lines:
        j=seconds(start)
        z=j+len(clip)
        voices[j:z]+=balance(clip,pan)*gain(db)
        k=max(0,j-seconds(.309))
        m=min(n,z+seconds(.55))
        window=np.ones((m-k,1),dtype='f4')
        envelope(window,j-k,m-z)
        duck[k:m]=np.maximum(duck[k:m],window[:,0])
        events.append([key,round(start,4),round(z/SR,4)])
    master=voices+ambience*gain(-5.55*duck[:,None])
    envelope(master,seconds(.162),seconds(.497))
    master*=gain(-15.41-METER.integrated_loudness(master))
    peak=maximum_filter1d(np.abs(master).max(axis=1),size=2701)
    g=uniform_filter1d(np.minimum(.82/np.maximum(peak,1.e-8),1.),size=1537)
    master*=g[:,None]
    scratch=QA/'shortwave'
    scratch.mkdir(exist_ok=True,parents=True)
    path=scratch/'Voices.wav'
    sf.write(path,master,SR,subtype='PCM_24')
    target=final.with_suffix('.part.mp3')
    ff('-i',path,'-map','0:a:0','-map_metadata','-1','-c:a','libmp3lame','-b:a','320k',
       '-id3v2_version','3','-metadata','title='+TITLE,'-metadata','artist=逆潮 · 远岸',
       '-metadata','album=白鹭号海岸电台','-metadata','genre=Radio Drama',target)
    decoded=ff('-i',target,'-ar',str(SR),'-ac','2','-f','f32le','pipe:1',stdout=subprocess.PIPE)
    check=np.frombuffer(decoded.stdout,dtype='f4').reshape(-1,2)
    assert len(check)==n and np.max(abs(check))<.985 and np.isfinite(check).all()
    target.replace(final)
    return dict(title=TITLE,parts=parts,events=events,seconds=round(len(check)/SR,4),
                lufs=round(float(METER.integrated_loudness(check)),2),peak=round(float(abs(check).max()),5),
                levels=peaks(check,472),sha256=fingerprint(final),bytes=final.stat().st_size)


def library(work=False):
    source=QA/'mix' if work else WAVES
    if not work:
        game,station=existing()
        assert {**game,**station}=={k:(r.role,r.text) for k,r in SCRIPT.items()}
    ARCHIVE.mkdir(exist_ok=True,parents=True)
    entries=[]
    for k,r in SCRIPT.items():
        name='vo_'+k+'.ogg'
        src=source/name
        assert src.exists(),src
        if not (ARCHIVE/name).exists() or fingerprint(ARCHIVE/name)!=fingerprint(src):
            shutil.copyfile(src,ARCHIVE/name)
        wave,sr=sf.read(src,dtype='float32')
        entries.append(dict(id=k,role=r.role,line=r.text,scene=r.scene,room=PLACES[r.space],
                            length=round(len(wave)/sr,4),levels=peaks(wave,156),sha256=fingerprint(src)))
    entries.sort(key=lambda r:ORDER.index(r['scene']))
    assert len(entries)==299 and len({r['sha256'] for r in entries})==299
    result=edit(source,OUTPUT)
    doc=dict(short=result,lines=entries,locations=ORDER,proof=work)
    REPORT.write_text(json.dumps(doc,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
    print(len(entries),'CUES',len(result['events']),'ON AIR',TITLE,result['seconds'],result['lufs'],'LUFS',result['peak'])
    print(result['parts'])


if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--proof',action='store_true')
    library(p.parse_args().proof)
