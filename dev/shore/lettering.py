"""Build a deterministic set of OFL subsets for hand-painted signs and titles.
No font data needs to be downloaded to build or play the game.
"""
from pathlib import Path
from urllib.request import urlopen
from urllib.parse import quote
from hashlib import sha256
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools import subset
import re,json,shutil,sys
BASE=Path(__file__).resolve().parents[2]
FONT=BASE/'game/fonts'
SRC=BASE/'.tools/typefiles'
LIST=BASE/'licenses/signage'
TYPE=[
('Ma Shan Zheng','Brush','MaShanZheng-Regular.ttf'),
('ZCOOL QingKe HuangYou','Neon','ZCOOLQingKeHuangYou-Regular.ttf'),
('ZCOOL XiaoWei','Song','ZCOOLXiaoWei-Regular.ttf'),
('Noto Serif SC','Book','NotoSerifSC[wght].ttf'),
('ZCOOL KuaiLe','Festival','ZCOOLKuaiLe-Regular.ttf'),
('Long Cang','Chalk','LongCang-Regular.ttf'),
('Zhi Mang Xing','Ink','ZhiMangXing-Regular.ttf')]
SRC.mkdir(parents=True,exist_ok=True)
LIST.mkdir(parents=True,exist_ok=True)


def build(family,key,file):
    tag=family.replace(' ','').lower()
    raw=SRC/(tag+'.ttf')
    ofl=SRC/(tag+'-OFL.txt')
    url='https://raw.githubusercontent.com/google/fonts/main/ofl/'+tag+'/'
    if not raw.exists():raw.write_bytes(urlopen(url+quote(file),timeout=120).read())
    if not ofl.exists():ofl.write_bytes(urlopen(url+'OFL.txt',timeout=50).read())
    assert 'SIL OPEN FONT LICENSE' in ofl.read_text(encoding='utf-8-sig')
    shutil.copyfile(ofl,LIST/(key+'-OFL.txt'))
    t=TTFont(raw,recalcTimestamp=False)
    full=set(t.getBestCmap())
    if 'fvar' in t:
        instantiateVariableFont(t,{'wght':740},inplace=True)
    opt=subset.Options()
    opt.name_IDs=[0,1,2,3,4,5,6,7,8,9,11,13,14,16,17]
    opt.name_languages=['*']
    opt.layout_features=['kern','mark','mkmk','liga','ccmp']
    opt.hinting=True
    font=subset.Subsetter(options=opt)
    font.populate(text=''.join(sorted(chars)))
    font.subset(t)
    new='Far Shore '+key
    for record in t['name'].names:
        if record.nameID in (1,2,3,4,6,16,17):
            value={1:new,2:'Regular',3:'UNDERTOW2-'+key,4:new,6:new.replace(' ',''),16:new,17:'Regular'}[record.nameID]
            record.string=value.encode(record.getEncoding())
    t.save(FONT/(key+'.ttf'))
    miss=''.join(c for c in sorted(chars) if ord(c) not in full and '\u4e00'<=c<='\u9fff')
    print(key,family,len(full),len(chars),len(miss),flush=True)
    return {'name':family,'use':key,'source':url+quote(file),'original_sha256':sha256(raw.read_bytes()).hexdigest(),'missing':miss}


if __name__=='__main__':
    chars=set(''.join(chr(v) for v in range(32,127))+'。，“”‘’、；：《》？！—【】·～「」°′→↑←↓/（）')
    for f in (BASE/'game').rglob('*.gd'):
        chars.update(re.findall('[\u4e00-\u9fff]',f.read_text(encoding='utf8')))
    chars.update('售票处逢源福气满堂客栈渡口防汛报亭凉茶旧物海味掌灯隅叁捌号放映厅霓裳灯塔末班列车旅客休息室电讯制冰公司通航船材水产渔人晾晒临时停靠植物档案温室钟楼青瓦黎明迎风观测室夜海演奏剧场熔炉处暑旧港螺旋机库上层控制台江南气象星图月湾青苔南岸潜水采样舱潮刃折翼归鞘流云飞燕')
    manifest=[build(*t) for t in TYPE]
    (LIST/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    notes=['# 航线招牌字体','',
           '以下字体来自 Google Fonts，均随附原始版权声明及 SIL Open Font License 1.1 文本。游戏使用重命名的字符子集，Noto Serif SC 固定为 740 字重。制作脚本为 `dev/shore/lettering.py`。','']
    for item in manifest:
        k=item['use']
        notes+=['- ['+item['name']+']('+item['source']+')　Far Shore '+k+'　[许可]('+k+'-OFL.txt)']
    (LIST/'README.md').write_text('\n'.join(notes)+'\n',encoding='utf8')
