"""Master a 12-track listening edition from the game's sample-synchronous stems.

The game fades between the two with combat pressure. This version has a
written cue sheet with entries on the downbeat and a short reverberant coda.
The album can also be built with the game Oggs in a cache-free source tree.
"""
from __future__ import annotations
from pathlib import Path
import argparse, subprocess, json, re, shutil, hashlib, zipfile, os
import numpy as np
from scipy import signal
ROOT=Path(__file__).resolve().parents[2]
import soundfile as sf
import pyloudnorm as pyln
from mutagen.flac import FLAC,Picture
from mutagen.mp3 import MP3
from mutagen.id3 import APIC, TIT2, TALB, TPE1, TPE2, TCON, TDRC, TRCK, ID3, TCOM
from film import FF
from music import SCORES
from instrument import RATE, CACHE, OUT, BASE
from concurrent.futures import ThreadPoolExecutor

ORDER=[6,0,1,2,3,4,5,7,8,9,10,11]
ENGLISH=[
    "Addressed to the Lighthouse","Open All Night","The Last Train","The Seed Keeper",
    "A Name Left Unspoken","Seventeen Years Later","Far Shore","Waiting for the Ferry",
    "The Seventh Wave","A Blue Reply","A Letter Through the Maples","Pursuit of the Sun"
]
CHANGES={
    0:[(0,0.),(8,.0),(10,.47),(15,.2),(19,.21),(22,.9),(26,.94),(30,0.)],
    1:[(0,.0),(7,.0),(9,.71),(15,.44),(19,.02),(23,.12),(24,.92),(31,.86),(35,.36),(39,.0)],
    2:[(0,.0),(4,.0),(8,.43),(14,.76),(20,.9),(23,.1),(27,.0),(31,.26),(32,1.),(39,.96),(45,.45),(47,.12)],
    3:[(0,.0),(12,.0),(16,.32),(23,.46),(26,.02),(29,.23),(32,.72),(35,.61),(38,.0)],
    4:[(0,0.),(9,0.),(13,.61),(17,.41),(20,.0),(23,.0),(25,.81),(28,.71),(31,0.)],
    5:[(0,.0),(6,.0),(10,.56),(16,.76),(19,.21),(20,.0),(23,.07),(24,.78),(29,.91),(33,.7),(37,.0)],
    8:[(0,.24),(3,.64),(8,1.),(13,.76),(17,0.),(22,.38),(24,.86),(30,.87),(32,.16),(35,.11),(38,.91),(43,1.),(47,.43)],
    9:[(0,.0),(11,.0),(14,.26),(19,.43),(24,.07),(27,0.),(31,.0),(32,.72),(35,.72),(38,.0)],
    10:[(0,.0),(6,.0),(8,.69),(11,.77),(15,.27),(20,.0),(23,.0),(25,.86),(31,.74),(35,.42),(39,.0)],
    11:[(0,.0),(3,.0),(5,.52),(8,.62),(13,.86),(19,.4),(22,.0),(26,.19),(30,.92),(34,.71),(38,1.),(44,.89),(46,.07)]
}
ALBUM="逆潮 · 远岸   /   Original Game Soundtrack"
BAND="UNDERTOW"
MEDIA=ROOT/'media/FarShore'
MASTER=MEDIA/'Masters'
DEST=MEDIA/'OST'
ART=ROOT/'game/shore/pictures/sleeve.png'
DATA=ROOT/'qa/shore/metrics'
METER=pyln.Meter(48000)


def stem(key):
    source=CACHE/(key+'.flac')
    if not source.exists():source=OUT/(key+'.ogg')
    a,r=sf.read(source,dtype='float32',always_2d=True)
    assert a.shape[1]==2 and r==RATE
    return a


def fade(a):
    a=np.clip(a,0.,1.)
    return a*a*(3.-2.*a)


def render(i):
    score=SCORES[i]
    a=stem('coast_%d'%i)
    n=len(a)
    b=score.meter*60./score.bpm
    if i in CHANGES:
        c=stem('tide_%d'%i)
        assert a.shape==c.shape
        level=np.zeros(n,dtype='f4')
        cuts=CHANGES[i]+[(score.bars,0.)]
        for (first,prior),(last,after) in zip(cuts,cuts[1:]):
            start=max(0,round(first*b*RATE))
            end=min(n,round(last*b*RATE))
            level[start:end]=prior+(after-prior)*fade(np.linspace(0.,1.,end-start,dtype='f4'))
        a=a*(1.-level[:,None]*.226)+c*(level[:,None]*.873)
    # Gentle cross-feed and a timed, non-cyclic terminal echo.
    tail=round(2.341*RATE)
    dry=np.pad(a,((0,tail),(0,0)))
    seconds=np.arange(len(dry),dtype='f4')/RATE
    fade_in=fade(seconds/.41)
    fade_out=fade((n/RATE-seconds)/(b*1.32))
    dry*=fade_in[:,None]*fade_out[:,None]
    wet=dry.copy()
    for delay,vol in [(.5,.167),(.75,.121),(1.,.071),(1.5,.047),(2.,.039),(3.,.026)]:
        k=round(b/score.meter*delay*RATE)
        offset=fade((seconds[:-k]-n/RATE+b*1.7)/(b*1.23))
        wet[k:]+=vol*dry[:-k,::-1]*offset[:,None]
    wet*=np.minimum(1.,np.maximum(0.,seconds[-1]-seconds)*5.)[:,None]
    out=signal.resample_poly(wet,4,3,axis=0,window=('kaiser',9.)).astype('f4')
    gain=-15.86-METER.integrated_loudness(out)
    out*=10.**(gain/20.)
    out=.831*np.tanh(out/.831)
    gain=min(-16.1-METER.integrated_loudness(out),20*np.log10(.838/np.abs(out).max()))
    out*=10.**(gain/20.)
    return out


def make(seq):
    num,i=seq
    name=SCORES[i].title.split(' / ')[1]
    title=f'{name}  /  {ENGLISH[i]}'
    base=f'{num:02d} - {name}'
    path=MASTER/(base+'.flac')
    track=DEST/(base+'.mp3')
    audio=render(i)
    sf.write(path,audio,48000,subtype='PCM_24')
    art=ART.read_bytes()
    disk=FLAC(path)
    image=Picture()
    image.data=art
    image.type=3
    image.mime='image/png'
    image.width=int.from_bytes(art[16:20],'big')
    image.height=int.from_bytes(art[20:24],'big')
    image.depth=24
    disk.add_picture(image)
    disk.update({'title':title,'album':ALBUM,'artist':BAND,'albumartist':BAND,
               'tracknumber':str(num),'tracktotal':'12','date':'2026','genre':'Soundtrack'})
    disk.save()
    # Pass only the stereo stream through to the encoder. Store an unmodified
    # copy of the original cover once with the MP3 folder, embedded in FLACs.
    command=[str(FF),'-hide_banner','-loglevel','error','-y','-i',str(path),'-map','0:a:0',
             '-map_metadata','-1','-codec:a','libmp3lame','-b:a','320k','-ar','48000',str(track)]
    subprocess.run(command,creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0),check=True)
    tags=ID3()
    for k,v in [(TIT2,title),(TALB,ALBUM),(TPE1,BAND),(TPE2,BAND),(TCON,'Soundtrack'),(TDRC,'2026'),(TRCK,f'{num}/12')]:
        tags.add(k(encoding=3,text=v))
    tags.save(track,v2_version=3)
    decoded,r=sf.read(track,dtype='float32',always_2d=True)
    assert abs(len(decoded)-len(audio))<48 and r==48000 and decoded.shape[1]==2
    assert MP3(track).tags['TIT2'].text[0]==title and FLAC(path).pictures[0].data==art
    lufs=float(METER.integrated_loudness(decoded))
    row={'number':num,'title':title,'cue':i,'file':track.name,'seconds':round(len(decoded)/48000,4),
         'lufs':round(lufs,2),'decoded_peak':round(float(np.abs(decoded).max()),5),
         'rate':r,'bitrate':MP3(track).info.bitrate,'lossless_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
         'sha256':hashlib.sha256(track.read_bytes()).hexdigest()}
    assert np.isfinite(lufs) and -18.91<lufs<-14.5 and row['decoded_peak']<1.,row
    print(f'{num:02d}',title,row['seconds'],'s',lufs,'LUFS',flush=True)
    return row


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--archive',action='store_true',help='Also package both formats under build/')
    opts=cli.parse_args()
    for d in [MASTER,DEST,DATA]:d.mkdir(exist_ok=True,parents=True)
    with ThreadPoolExecutor(max_workers=2) as pool:
        rows=list(pool.map(make,enumerate(ORDER,1)))
    (DATA/'album.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    for folder,ending in [(MASTER,'flac'),(DEST,'mp3')]:
        playlist='#EXTM3U\n'
        listing=['逆潮 · 远岸    /    原声音乐','UNDERTOW    FAR SHORE    /    Original Game Soundtrack','']
        for row in rows:
            path=Path(row['file']).stem+'.'+ending
            playlist+=f"#EXTINF:{round(row['seconds'])},{BAND} - {row['title']}\n{path}\n"
            dur=round(row['seconds'])
            listing.append(f"{row['number']:02d}    {dur//60:02d}∶{dur%60:02d}    {row['title']}")
        listing+=['','白鹭号的两声呼叫，穿过海峡，十七年后才有了回音。','',
                  '游戏中的探索和交战声部由玩家行动驱动。这张专辑为每一首曲子另写了声部进出与收尾。',
                  '管弦乐单音素材来自 Versilian Studios Chamber Orchestra 2 Community Edition，CC0。',
                  '演奏采录 Sam Gossner 与 Simon Dalzell，采样编辑 Elan Hickler / Soundemote。',
                  'https://versilian-studios.com/vsco-community/']
        (folder/'Far Shore.m3u8').write_text(playlist,encoding='utf8')
        (folder/'曲目.txt').write_text('\n'.join(listing)+'\n',encoding='utf8')
        shutil.copy2(ART,folder/'cover.png')
    print('ALBUM',len(rows),'cues',round(sum(row['seconds'] for row in rows),3),'seconds')
    if not opts.archive:return
    (ROOT/'build').mkdir(exist_ok=True)
    for root,label in [(DEST,'Soundtrack'),(MASTER,'Lossless')]:
        target=ROOT/'build'/('UNDERTOW-FarShore-'+label+'.zip')
        with zipfile.ZipFile(target,'w',compression=zipfile.ZIP_STORED) as z:
            for file in sorted(root.iterdir()):
                if file.suffix in ('.png','.mp3','.txt','.flac','.m3u8'):z.write(file,'UNDERTOW - Far Shore/'+file.name)
        with zipfile.ZipFile(target) as z:
            assert len(z.namelist())==15 and z.testzip() is None
            print(target.name,target.stat().st_size)


if __name__=='__main__':main()
