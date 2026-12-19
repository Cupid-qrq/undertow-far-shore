"""Package the standalone game and offline screening room. Run after publish.py."""
from __future__ import annotations

import argparse
from hashlib import sha256
from pathlib import Path, PurePosixPath
import re
from zipfile import ZipFile, ZIP_DEFLATED, ZIP_STORED

from foyer.publish import LABELS, ROOT, MEDIA, OUTPUT, CUTS, data

OUT = ROOT / 'build' / 'UNDERTOW-FarShore-Collection.zip'
WELCOME = """
逆潮 · 远岸    /    UNDERTOW    FAR SHORE
──────────────────────────────────────────

感谢你来到燃灯屿。

请先完整解压这个文件夹。它不需要联网，所有内容都在这里。

01    游戏
      双击 UNDERTOW.exe，保留同目录的 UNDERTOW.pck。
      在「启程」开始故事，或在「燕回」直接选择自由练习。
      按 X 切出或收起潮刃，按 Z 回切。左键连续挥动，右键回旋，I 检视。
      「装备工坊 → 随身配置」中可以改为双携、三携，潮刃不占位置。
      更多操作、设置与存档说明见 PLAY.txt。

02    放映室
      双击「放映室.html」，建议使用 Edge 或 Chrome。
      点击影片卡片选择，再点播放。播放器下方可跳转到具体章节。
      影片按 C 可切换大字幕。字幕文件位于 media / FarShore / Subtitles。
      打开「潮刃」，拖动日夜分界线，按左右方向键逐帧翻看八段动作。
      在「电台」收听四幕短剧《那盏灯还亮着》，也可以按角色和航程查找对白。
      可在相册里翻看四十八张实机照片，或在唱片页切换 FLAC 和 MP3。
      在放映室以外，也可以用你喜欢的播放器打开 media / FarShore 里的文件。

03    航行手记
      画册在 output / pdf 目录，建议按整页阅读。
      第 21 页起能看到潮刃分解、燕回、沿岸字样和海邮的设计。

声音和画面说明
      中文对白由 Qwen3-TTS 在本地合成。插画、天空与部分平面美术有生成式图像辅助。
      影片使用游戏引擎与编排输入离线采集，经剪辑、调色与混音。
      软件和素材署名见 licenses。SHA256SUMS.txt 可用于校验文件。

Windows x64    ·    简体中文    ·    离线单人    ·    2.0
""".strip()


def digest(stream):
    h = sha256()
    while block := stream.read(2**20):
        h.update(block)
    return h.hexdigest()


def entries():
    spec=data()
    assert not spec['radio']['proof']
    files = {}
    def add(name, file):
        key = PurePosixPath(name)
        assert not key.is_absolute() and '..' not in key.parts and key.as_posix() not in files
        if isinstance(file, Path):
            assert file.is_file() and not file.is_symlink() and file.stat().st_size, file
        files[key.as_posix()] = file

    src = ROOT / 'build/windows'
    for file in ['UNDERTOW.exe', 'UNDERTOW.pck', 'PLAY.txt']:
        add(file, src/file)
    for f in sorted((src/'licenses').rglob('*')):
        if f.is_file():
            add(f.relative_to(src), f)
    for section in ['Masters', 'OST']:
        for f in sorted((MEDIA/section).iterdir()):
            if f.suffix.lower() in ('.flac','.mp3','.m3u8','.txt','.png'):
                add(f.relative_to(ROOT),f)
    episode=MEDIA/'Voices.mp3'
    add(episode.relative_to(ROOT),episode)
    lyric=MEDIA/'Voices.lrc'
    add(lyric.relative_to(ROOT),lyric)
    for title in ['Voices']+[file[0] for file in CUTS]:
        sub=MEDIA/'Subtitles'/(title+'.zh-CN.srt')
        add(sub.relative_to(ROOT),sub)
    assert all(film['lines'] for film in spec['films'])
    for entry in spec['radio']['lines']:
        f=MEDIA/'Radio'/('vo_'+entry['id']+'.ogg')
        assert f.read_bytes()==(ROOT/'game/audio'/f.name).read_bytes()
        add(f.relative_to(ROOT),f)
    for tag in ('Wings.mp4','Plates.jpg'):
        f=MEDIA/'Motion'/tag
        add(f.relative_to(ROOT),f)
    for tag, *_ in LABELS:
        f=MEDIA/'Stills'/(tag+'.jpg')
        add(f.relative_to(ROOT),f)
    for title, *_ in CUTS:
        f=MEDIA/(title+'.mp4')
        add(f.relative_to(ROOT),f)
    book=ROOT/'output/pdf/UNDERTOW-FieldJournal.pdf'
    add(book.relative_to(ROOT),book)
    text=OUTPUT.read_text(encoding='utf8')
    for design in sorted(set(re.findall(r'game/[A-Za-z0-9_./-]+\.(?:svg|ttf|png)',text))):
        dest='media/Design/'+Path(design).name
        text=text.replace(design,dest)
        add(dest, ROOT/design)
    assert 'game/' not in text
    for link in re.findall(r'(?:src=|href=|url\()"((?:media/|output/)[^"]+)"',text):
        assert link in files,link
    add(OUTPUT.name,text.encode('utf8'))
    add('请先阅读.txt', (WELCOME+'\n').replace('\n','\r\n').encode('utf-8-sig'))
    assert len(files)==len({f.casefold() for f in files})
    return files


def signatures(wanted):
    manifest={}
    for name,source in wanted.items():
        if isinstance(source,bytes):
            manifest[name]=sha256(source).hexdigest()
        else:
            with source.open('rb') as f:
                manifest[name]=digest(f)
    return manifest


def verify(path):
    with ZipFile(path) as z:
        manifest=dict(line.split('  ',1)[::-1] for line in z.read('SHA256SUMS.txt').decode('utf8').splitlines())
        assert len(z.namelist())==len(manifest)+1
        assert set(z.namelist())==set(manifest)|{'SHA256SUMS.txt'}
        for name,expected in manifest.items():
            with z.open(name) as stream:
                if digest(stream)!=expected:
                    raise ValueError('Checksum error in '+name)
    print(f'Checked {len(manifest)} files by SHA256, {path.stat().st_size:,} bytes.')
    return manifest


def main():
    cli=argparse.ArgumentParser()
    cli.add_argument('--verify-only',action='store_true')
    args=cli.parse_args()
    if args.verify_only:
        verify(OUT)
        return
    files=entries()
    manifest=signatures(files)
    result=OUT.with_suffix('.partial.zip')
    with ZipFile(result,'w',compression=ZIP_DEFLATED,compresslevel=6,allowZip64=True) as z:
        for name,file in files.items():
            if isinstance(file,bytes):
                z.writestr(name,file)
            else:
                z.write(file,name,compress_type=ZIP_STORED if file.suffix in ('.flac','.mp3','.ogg','.mp4','.jpg','.png','.pdf') else ZIP_DEFLATED)
        lines=[v+'  '+k for k,v in sorted(manifest.items())]
        z.writestr('SHA256SUMS.txt',('\n'.join(lines)+'\n').encode('utf8'))
    checked=verify(result)
    if checked!=manifest:
        raise RuntimeError('Internal manifest does not match inputs')
    result.replace(OUT)
    print('Finished',OUT.name)


if __name__=='__main__':
    main()
