"""Curate high-resolution native stills for the booklet and viewing room."""
from pathlib import Path
import argparse, json, shutil, subprocess
from film import ROOT, MEDIA, QA, ff

SHELF=MEDIA/'Stills'
WALL=ROOT/'qa/shore/postcards'
NOTES=ROOT/'tmp/pdfs/frames'
FRAMES={
    'Petrel':('glide',.881),'Petrelreturn':('glide',1.966),'Wing':('petrel',7.329),
    'Three':('glide',4.477),'Gold':('lapis',6.635),'Cabin':('station',4.82),
    'Messenger':('map1',14.418),'Salvager':('map0',9.193),'Signal':('suit',22.98),
    'Last':('map5',8.319),'Rise':('map10',19.68),'Skipper':('fleet',20.34),
    'Voyage':('evening',10.481),'Rain':('fleet',10.683),'Tide':('shore',8.36),
    'Inland':('map3',13.82),'Dive':('moon',12.42),'Ice':('map4',13.167),
    'Glass':('map3',6.651),'Concert':('show',9.51),'Autumn':('solstice',7.927),
    'Solar':('salute',11.251),'Cut':('koi',1.321),'Door':('koi',24.375),
    'Dragon':('map2',19.37),'Line':('railcar',3.265),'Lens':('serpent',5.903),
    'Spark':('skyway',10.27),'Ferry':('map10',2.242),'Poster':('map1',19.14),
    'House':('map0',13.617),'Dawn':('map0',3.86),'Crown':('map5',19.724),
    'Clouds':('map5',13.315),'Belfry':('map7',14.041),'Fair':('map8',6.511),
    'Battle':('fisher',6.45),'Survey':('map11',2.911),'Treader':('echo',10.864),
    'Arcade':('show',17.723),'Laboratory':('map4',19.347),'Cinema':('koi',29.944),
    'Street':('fisher',13.31),'Inside':('map2',1.87),'Moss':('lift',13.11),
    'Post':('map11',9.194),'Swarm':('map11',20.117),
}
for i,t in enumerate([.714,.791,.860,.912,.984,1.093,1.326]):
    FRAMES['Spin%02d'%i]=('glide',t)
PICKS={'Firefly':0,'Gate':2,'Lanterns':26,'Cinema':33,'Weather':82,'Throat':53,'House':64,'Sun':111,
       'Shallows':144,'Shrine':460,'Under':220,'Summer':160,'Solar':181,'Kite':121,'Harbour':232,
       'Boat':219,'Cabin':203,'Temple':580,'Cyclone':581,'Dock':262,'Sea':260,'Orchid':400}
DISPLAY=['Petrel','Arcade','Rise','Skipper','Rain','Voyage','Signal','Line','Messenger','Dive','Crown','Street','Cut','Glass','Survey','Lens','Ferry','Battle','Tide','Autumn','Spark','Treader','Salvager']


def still(tag,source,seek):
    file=NOTES/(tag+'.jpg')
    video=QA/(source+'.mkv')
    if not video.exists():raise FileNotFoundError(video)
    if not file.exists() or file.stat().st_mtime_ns<video.stat().st_mtime_ns:
        ff('-ss',str(seek),'-threads',3,'-i',video,'-an','-frames:v','1','-q:v','1','-threads',3,file)
    if not file.exists() or file.stat().st_size<26800:raise ValueError(tag)
    return file


def main():
    cfg=argparse.ArgumentParser()
    cfg.add_argument('--only',nargs='+')
    opts=cfg.parse_args()
    NOTES.mkdir(exist_ok=True,parents=True)
    SHELF.mkdir(exist_ok=True,parents=True)
    for tag,(mkv,at) in FRAMES.items():
        if opts.only and tag not in opts.only:continue
        source=still(tag,mkv,at)
        if tag in DISPLAY:shutil.copyfile(source,SHELF/source.name)
    for tag,i in PICKS.items():
        source=WALL/('%02d.jpg'%i)
        if source.exists():shutil.copyfile(source,SHELF/(tag+'.jpg'))
    for name,target in [('Firefly','Island'),('Lanterns','Koi'),('Throat','Daybreak'),('Petrel','Petrel'),('Rain','Storm'),('Harbour','Whalefall')]:
        if (SHELF/(name+'.jpg')).exists():shutil.copyfile(SHELF/(name+'.jpg'),MEDIA/(target+'.jpg'))
    print('NATIVE FRAMES',len(list(NOTES.glob('*.jpg'))),'BOOK',len(list(SHELF.glob('*.jpg'))),'GALLERY')
if __name__=='__main__':main()
