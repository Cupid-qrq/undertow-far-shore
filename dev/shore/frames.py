"""Build the self-contained frame-time reader from exported game timings.

Only the representative photos are downsampled. No intervals are binned,
smoothed or discarded. All summary figures are checked against the raw frames.
"""
from __future__ import annotations

from base64 import b64encode
from pathlib import Path
import json
import subprocess
import argparse
from performance import ROOT, SCENES, QUALITY
from film import ff


QA = ROOT / 'qa/shore'
DEST = QA / '帧时间.html'
TEMPLATE = Path(__file__).with_suffix('.html')
PLATES = 'Firefly Lanterns Throat House Weather Sun Kite Shallows Summer Solar Cabin Harbour Voyage'.split()


def encoded(binary):
    return b64encode(binary).decode('ascii')


def thumbnails():
    """Use the gallery where present and fall back to the game's scene artwork."""
    photos = [ROOT / folder / 'media/FarShore/Stills' for folder in ('', 'release')]
    artwork = ROOT / 'game/shore/pictures'
    art = []
    for index, name in enumerate(PLATES):
        fallback = artwork / (f'coast_{index}.jpg' if index < 12 else 'mayday.png')
        path = next((folder / (name+'.jpg') for folder in photos if (folder / (name+'.jpg')).is_file()), fallback)
        shot = ff('-threads','2','-i',path,'-frames:v','1','-vf','scale=832:-2:flags=lanczos',
                  '-threads','2','-q:v','4','-f','image2pipe','-vcodec','mjpeg','pipe:1',stdout=subprocess.PIPE)
        assert shot.stdout.startswith(b'\xff\xd8')
        art.append('data:image/jpeg;base64,' + encoded(shot.stdout))
    return art


def read(folder):
    path = QA / folder
    summary = json.loads((path/'summary.json').read_text(encoding='utf8'))
    windows = []
    for sample in summary['rows']:
        kind, area, marker = sample['kind'], sample['region'], sample['id']
        sub = 'run' if kind == 'action' else 'place'
        file = path/(sub+'%02d'%area)/(kind+'%02d.json'%marker)
        raw = json.loads(file.read_text(encoding='utf8'))
        assert raw['summary'] == sample, file
        values = [round(ms*1000) for ms in raw['intervals_ms']]
        n = len(values)
        assert n == sample['frames'] and min(values) > 0
        assert abs(n*1e6/sum(values)-sample['fps']) < .006
        order = sorted(values)
        assert all(abs(order[n*p//100]/1000.-sample['p%d_ms'%p]) < .001 for p in (95,99))
        windows.append(dict(place=area, point=marker, mode=kind, times=values, gpu=sample['gpu_median_ms'],
                            path=file.relative_to(QA).as_posix(), summary=sample))
    assert len(windows) == 54 and summary['frames'] == sum(len(row['times']) for row in windows)
    assert all(sample['device']==summary['device'] and QUALITY[sample['quality']]==summary['quality']
               and sample['scale']==1 and sample['vsync']==sample['limit']==0 for sample in summary['rows'])
    return dict(device=summary['device'], quality=summary['quality'], resolution=' × '.join(map(str, summary['size'])),
                count=summary['frames'], sha=summary['pack'], rows=windows)


def build(folders, target):
    devices = [read(folder) for folder in folders]
    assert len({d['sha'] for d in devices}) == 1
    # The action ID records the checkpoint reached at the end of the sample.
    # Match action by scene. A slower device can play further in 1050 frames.
    def locations(device):
        return [(j['place'],j['point'] if j['mode']=='view' else None,j['mode']) for j in device['rows']]
    for b in devices[1:]:
        assert locations(devices[0])==locations(b)
    font = encoded((ROOT/'game/fonts/BarlowCondensed-SemiBold.ttf').read_bytes())
    logo = encoded((ROOT/'game/art/crest.svg').read_bytes())
    data = json.dumps(dict(areas=SCENES, devices=devices),ensure_ascii=False,separators=(',',':'))
    text = TEMPLATE.read_text(encoding='utf8').replace('__FONT__',font).replace('__CREST__',logo)
    text = text.replace('__PLATES__',json.dumps(thumbnails(),separators=(',',':')))
    text = text.replace('__DATA__',data).replace('/*__READER__*/',TEMPLATE.with_suffix('.js').read_text(encoding='utf8'))
    assert 'http://' not in text and 'https://' not in text
    target.parent.mkdir(parents=True,exist_ok=True)
    temp = target.with_suffix('.part')
    temp.write_text(text,encoding='utf8')
    temp.replace(target)
    print('FRAME REPORT',target,len(devices),'devices',sum(d['count'] for d in devices),'frames',target.stat().st_size,'bytes')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--inputs',nargs='+',default=['performance','integrated'])
    parser.add_argument('--out',type=Path,default=DEST)
    opt=parser.parse_args()
    build(opt.inputs,opt.out)
