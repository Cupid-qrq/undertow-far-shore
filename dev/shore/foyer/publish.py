"""Build the local, file://-safe screening room and verify every linked file."""
from pathlib import Path
import json, re, hashlib
here=Path(__file__).resolve().parent
ROOT=here.parents[2]
METRICS=ROOT/'qa/shore/metrics'
MEDIA=ROOT/'media/FarShore'
OUTPUT=ROOT/'放映室.html'
DRAWERS=['全部','沿岸','海峡','潮刃','实战','异境']
LABELS=[
    ('Lanterns','浮灯市的锦鲤',1),('Firefly','燃灯屿 · 日出',1),('Throat','铁道上的游龙',1),
    ('Petrel','潮刃 · 飞燕',3),('Rain','风暴外港',2),('Harbour','鲸眠港邮局',5),
    ('Gate','榕树下的旧街',1),('House','苔庭 · 榕树',1),('Weather','凝海天文台',1),
    ('Salvager','救助员林小满',1),('Messenger','灯仔',1),('Glass','古树与玻璃穹顶',1),
    ('Boat','离港的白鹭号',2),('Cabin','船内航海室',2),('Rise','鲸群',2),
    ('Sea','浮标航道',2),('Skipper','驾驶台',2),('Voyage','薄暮岬',2),
    ('Dock','红沙船厂',2),('Temple','听风台',2),('Cyclone','长明角',2),
    ('Battle','晒网滩 · 折光',4),('Street','电台街',4),('Cut','浮灯市 · 双鲤',4),
    ('Spark','云端交会',4),('Line','检修通道',4),('Lens','牵引平台',4),
    ('Arcade','燕回 · 今夜不打烊',3),('Autumn','燕回 · 林中信使',3),('GalleryBlade','随身配置',3),
    ('GalleryWheel','装备轮盘',3),('Signal','海岸来电',1),('Cinema','海上影院',1),
    ('Kite','红枫与铜炉',5),('Shallows','沉钟海沟',5),('Summer','天街渡口',5),
    ('Solar','残阳熔炉',5),('Shrine','朱弦观',5),('Under','海底旧城',5),
    ('Tide','靠岸后的灯塔',4),('Treader','昨日与今天',4),('Dive','冥灯',4),
    ('Ferry','金色海峡',2),('Survey','深潜航迹',5),('Sun','天海之间',5),('Crown','录潮人',5),
    ('Verdant','标本牌',1),('Detail','熔池刻度',5)]
CUTS=[
    ('UNDERTOW-FarShore','海在的地方','TRAILER','01    /    OFFICIAL TRAILER','播放预告','game/shore/pictures/morrow.png','Rise',
        '十七年前，爸爸把我抱上船。\n现在，换我去接他了。'),
    ('Gameplay','远岸实录','GAMEPLAY','02    /    GAMEPLAY','观看实录','media/FarShore/Stills/Throat.jpg','Line',
        '从晒网滩跑上车顶，穿过黄昏与暴雨。\n六段旅程，还有一片海在等你。'),
    ('Petrel','潮刃与燕回','PETREL','03    /    PETREL IN MOTION','观看潮刃','media/FarShore/Stills/Petrel.jpg','Arcade',
        '松手、翻转、接住。\n从旧影院到朱弦观，跟着音乐试一次。')]


def data():
    cuts=[]
    for name,title,short,label,cta,art,poster,pitch in CUTS:
        info=json.loads((METRICS/(name+'.json')).read_text(encoding='utf8'))
        assert (MEDIA/info['name']).stat().st_size==info['bytes']
        assert (ROOT/art).is_file() and (MEDIA/'Stills'/(poster+'.jpg')).is_file()
        cuts.append(dict(title=title,short=short,label=label,cta=cta,art=art,poster=poster,blurb=pitch,
                         src=info['name'],length=info['duration'],chapters=[[round(k/info['rate'],4),v] for k,v in info['chapters']]))
    album=json.loads((METRICS/'album.json').read_text(encoding='utf8'))
    tracks=[]
    for row in album:
        assert (MEDIA/'OST'/row['file']).is_file()
        assert (MEDIA/'Masters'/row['file'].replace('.mp3','.flac')).is_file()
        tracks.append(dict(title=row['title'].split('/')[0].strip(),length=row['seconds'],file=row['file']))
    for f,title,section in LABELS:
        assert (MEDIA/'Stills'/(f+'.jpg')).exists(),f
    assert len({entry[0] for entry in LABELS})==len(LABELS)
    motion=json.loads((METRICS/'motion.json').read_text(encoding='utf8'))
    assert (MEDIA/'Motion'/motion['file']).stat().st_size==motion['bytes']
    assert (MEDIA/'Motion'/'Plates.jpg').exists()
    radio=json.loads((METRICS/'radio.json').read_text(encoding='utf8'))
    assert len(radio['lines'])==299 and len(radio['short']['parts'])==4
    assert hashlib.sha256((MEDIA/'Voices.mp3').read_bytes()).hexdigest()==radio['short']['sha256']
    for entry in radio['lines']:
        source=MEDIA/'Radio'/('vo_'+entry['id']+'.ogg')
        assert hashlib.sha256(source.read_bytes()).hexdigest()==entry.pop('sha256')
    index=METRICS/'dialogue-films.json'
    if index.is_file():
        matched=json.loads(index.read_text(encoding='utf8'))
        for film in cuts:
            ref=matched[Path(film['src']).stem]
            sidecar=MEDIA/'Subtitles'/film['src'].replace('.mp4','.zh-CN.srt')
            assert hashlib.sha256(sidecar.read_bytes()).hexdigest()==ref['digest']
            assert abs(film['length']-ref['seconds'])<.04 and ref['count']>0
            film['lines']=[[r['show'],r['hide'],r['actor'],r['text']] for r in ref['captions']]
    return {'radio':radio,'stills':LABELS,'groups':DRAWERS,'films':cuts,'tracks':tracks,'motion':motion}


def main():
    from sys import path
    path.insert(0,str(here.parent))
    from film import ff
    target=MEDIA/'Stills'
    source=ROOT/'qa/shore/acceptance/visual/blade'
    for stem,dest in [('kit','GalleryBlade'),('wheel_full','GalleryWheel')]:
        ss=source/(stem+'.png')
        if ss.exists():ff('-i',ss,'-frames:v',1,'-q:v',1,target/(dest+'.jpg'))
    from shutil import copyfile
    if (ROOT/'tmp/pdfs/frames/Signal.jpg').exists():copyfile(ROOT/'tmp/pdfs/frames/Signal.jpg',target/'Signal.jpg')
    for src,dst in [(520,'Detail'),(400,'Verdant')]:
        p=ROOT/'qa/shore/postcards'/('%d.jpg'%src)
        if p.exists():copyfile(p,target/(dst+'.jpg'))
    payload=data()
    result=(here/'room.html').read_text(encoding='utf8')
    result=result.replace('/*__CSS__*/',(here/'room.css').read_text(encoding='utf8'))
    result=result.replace('/*__JS__*/',(here/'room.js').read_text(encoding='utf8'))
    for suffix in ['css','js']:
        result=result.replace('/*__RADIO_'+suffix.upper()+'__*/',(here/('radio.'+suffix)).read_text(encoding='utf8'))
        result=result.replace('/*__MOTION_'+suffix.upper()+'__*/',(here/('study.'+suffix)).read_text(encoding='utf8'))
    result=result.replace('/*__DATA__*/ {}',json.dumps(payload,separators=(',',':'),ensure_ascii=False))
    local=sorted(set(re.findall(r'(?:src=|href=|url\()"((?:game|media|output)/[^"]+)"',result)))
    assert all((ROOT/item).is_file() for item in local),local
    assert 'http://' not in result and 'https://' not in result and '/*__' not in result
    OUTPUT.write_text(result,encoding='utf8',newline='\n')
    print(OUTPUT.name,OUTPUT.stat().st_size,'bytes',len(payload['films']),'films',len(LABELS),'stills',len(payload['tracks']),'songs')
    print('STATIC',local)


if __name__=='__main__':main()
