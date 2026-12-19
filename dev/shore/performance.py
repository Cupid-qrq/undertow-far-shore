"""Repeatable uncapped benchmarks using the actual Forward+ renderer.
Run serially on an idle laptop with stable clocks. No movie writer, no fixed
FPS, no screenshots. Only the active part of each test enters timing.
"""
from __future__ import annotations
from pathlib import Path
import argparse, os, re, json, time, subprocess
from statistics import median
from hashlib import sha256
ROOT=Path(__file__).resolve().parents[2]
ENGINE=ROOT/'.tools/engine/Godot_v4.5.1-stable_win64.exe'
SCENES=['燃灯屿','浮灯市','蓝线快车','苔庭','凝海天文台','天海之间','朱弦观','沉钟海沟','天街渡口','残阳熔炉','白鹭号','鲸眠港','逐浪救援']
VIEWS=[[0,2,8,14],[1,3,6,13],[1,4,7,9],[1,4,8,11],[1,2,4,12],[0,4,7,11],
       [0,1,5],[0,1,4],[0,1,2],[0,1,5],[0,3,6,19],[0,2,3,11],[20,21,22,23]]
LIVE=[(0,1,0),(1,3,3),(2,4,4),(3,1,1),(4,1,2),(5,2,5)]
QUALITY=['流畅','精细','极致']


def bench(output,tag,opt,level,args):
    dest=output/tag
    dest.mkdir(parents=True,exist_ok=True)
    exe=opt.app.resolve(strict=True) if opt.app else ENGINE
    log=dest/'engine.log'
    cmd=[exe]
    if not opt.app:cmd+=['--path',ROOT/'game']
    if opt.device is not None:cmd+=['--gpu-index',str(opt.device)]
    cmd+=['--log-file',log,'--audio-driver','Dummy','--resolution',opt.size,'--position','-5210,12',
          '--disable-vsync','--quit-after','30000','--','farcheck','audio','dir='+str(dest),'chapter='+str(level)]
    if opt.quality!=2:cmd+=['low' if not opt.quality else 'high']
    hidden=None
    if os.name=='nt':
        hidden=subprocess.STARTUPINFO()
        hidden.dwFlags|=subprocess.STARTF_USESHOWWINDOW
        hidden.wShowWindow=subprocess.SW_HIDE
    started=time.monotonic()
    print('RENDER',tag,*args,flush=True)
    result=subprocess.run([str(x) for x in cmd+args],cwd=ROOT,timeout=210,startupinfo=hidden,creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0))
    text=log.read_text(encoding='utf8',errors='replace')
    bad=[s for s in text.splitlines() if re.search('ERROR:|^FAIL|WARNING:|CRASH|SHADER ERROR',s)]
    adapter=re.search(r'Using Device #(\d+): ([^\n]+)',text)
    if opt.device is not None and (not adapter or int(adapter[1])!=opt.device):
        bad.append('Requested graphics device was not selected')
    if bad or result.returncode or 'BENCHMARK DONE' not in text:
        raise RuntimeError(f'{tag} {bad[:2]} {text[-300:]}')
    rows=[json.loads(s[5:]) for s in text.splitlines() if s.startswith('PERF ')]
    assert rows
    for row in rows:
        assert row['frames'] in (opt.samples,opt.frames)
        assert row['quality']==opt.quality and row['limit']==0
        assert abs(row['scale']-1)<.0001 and row['vsync']==0
        assert opt.size=='%dx%d'%(row['width'],row['height'])
        raw=json.loads((dest/('%s%02d.json'%(row['kind'],row['id']))).read_text(encoding='utf8'))
        spans=raw['intervals_ms']
        assert len(spans)==row['frames'] and min(spans)>0
        assert raw['summary']==row
        assert abs(len(spans)*1000/sum(spans)-row['fps'])<=.006
        times=sorted(spans)
        for pct in (95,99):
            assert abs(times[int(len(times)*pct/100)]-row['p%d_ms'%pct])<=.001
        if row['kind']=='action':
            assert row['fighting_frames']>3 and row['shots']>0
        print('  %s view %d %.1f FPS interval p95 %.2f ms GPU %.2f ms'%(row['kind'],row['id'],row['fps'],row['p95_ms'],row['gpu_median_ms']),flush=True)
    print('DONE',tag,round(time.monotonic()-started,1),'s',flush=True)
    return rows


def report(rows,path,pack):
    if not rows:return
    sample=rows[0]
    summary={'pack':pack,'device':sample['device'],'size':[sample['width'],sample['height']],'quality':QUALITY[sample['quality']],
             'frames':sum(s['frames'] for s in rows),'unswapped_frames':sum(s.get('unswapped_frames',0) for s in rows),'rows':rows}
    md=['# 远岸实机帧时间','',
        '%s  ·  %d × %d  ·  %s  ·  原生 100%%  ·  Vulkan Forward+'%(summary['device'],*summary['size'],summary['quality']),'',
        '关闭垂直同步与帧率上限。渲染在屏幕外进行，声音送到虚拟输出。结果不含载入和首轮预热，未使用电影录制或固定帧率。','',
        '固定视点保留天气、场景动画和手持装备，暂停任务和机体模拟。每个视点预热 64 帧。实战由自动输入驱动，保留 HUD、AI、战斗特效与声音，敌方出现后至少预热 43 帧并等到首次射击才连续计时。窗口中也可能包含转场或移动。','',
        '帧时间取单调时钟相邻帧的间隔，FPS 按总帧数除以时长计算。GPU 数值为引擎异步计时的中位数。场景切换、后台负载和不同显卡的表现可能不同。','']
    md+=['计时窗口内共采样 %d 帧，其中 %d 帧在显示器没有刷新时由引擎显式触发离屏绘制。'%(summary['frames'],summary['unswapped_frames']),'']
    for kind,header in [('action','实战连续片段'),('view','单视点')]:
        items=[v for v in rows if v['kind']==kind]
        if not items:continue
        md+=['## '+header,'',
            '|场景|%s|帧数|平均 FPS|中位 ms|P95 ms|P99 ms|GPU ms|显存 MiB|' % ('检查点' if kind=='action' else '机位'),
            '|---|---:|---:|---:|---:|---:|---:|---:|---:|']
        for it in items:
            md+=['|%s|%02d|%d|%.1f|%.2f|%.2f|%.2f|%.2f|%.0f|'%(SCENES[it['region']],it['id'],it['frames'],it['fps'],it['median_ms'],it['p95_ms'],it['p99_ms'],it['gpu_median_ms'],it['vram_mb'])]
        md+=['']
        summary[kind]={'shots':len(items),'median_fps':round(median(v['fps'] for v in items),2),'min_fps':min(v['fps'] for v in items),
                       'max_fps':max(v['fps'] for v in items),'max_p95_ms':max(v['p95_ms'] for v in items)}
    (path/'summary.json').write_text(json.dumps(summary,indent=2,ensure_ascii=False),encoding='utf8')
    (path/'BENCHMARK.md').write_text('\n'.join(md),encoding='utf8')


if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--app',type=Path)
    p.add_argument('--device',type=int,help='Vulkan device index as reported by the engine')
    p.add_argument('--out',default='performance')
    p.add_argument('--size',default='1920x1080')
    p.add_argument('--quality',type=int,choices=range(3),default=2)
    p.add_argument('--samples',type=int,default=240)
    p.add_argument('--frames',type=int,default=1050)
    p.add_argument('--where',type=int,nargs='+',default=range(len(VIEWS)))
    p.add_argument('--live',type=int,nargs='+',default=range(len(LIVE)))
    p.add_argument('--only',choices=['view','action'])
    opt=p.parse_args()
    dest=ROOT/'qa/shore'/opt.out
    pack=None
    if opt.app:
        checksum=sha256()
        with opt.app.with_suffix('.pck').open('rb') as raw:
            while chunk:=raw.read(1024*1024):checksum.update(chunk)
        pack=checksum.hexdigest()
    rows=[]
    if opt.only!='action':
        for k in opt.where:
            got=bench(dest,'place%02d'%k,opt,k,['mode=bench','gear=%d'%(k%6),'where='+','.join(str(j) for j in VIEWS[k]),'frames='+str(opt.samples)])
            assert len(got)==len(VIEWS[k])
            rows+=got
            report(rows,dest,pack)
    if opt.only!='view':
        for k in opt.live:
            level,camp,gear=LIVE[k]
            rows+=bench(dest,'run%02d'%k,opt,level,['human','resonate','smooth','camp='+str(camp),'gear='+str(gear),'measure='+str(opt.frames)])
            report(rows,dest,pack)
