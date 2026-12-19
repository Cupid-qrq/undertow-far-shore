"""Make the lossless edit sources for the voice department portable.

The Windows game is self-contained. The optional Studio ZIP is for editors.
Extracting into a source tree adds only production intermediates under qa.
"""
from __future__ import annotations
import argparse,json,hashlib,csv,io,collections
from pathlib import Path,PurePosixPath
from zipfile import ZipFile,ZIP_DEFLATED
from lines import ROOT,QA,HERE,WAVES,production,existing

STUDIO=ROOT/'build/UNDERTOW-FarShore-Studio.zip'
METRICS=ROOT/'qa/shore/metrics'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def digest(path):
    return sha(path.read_bytes())


def read(path):
    return json.loads(path.read_text(encoding='utf8'))


def save(path,doc):
    path.parent.mkdir(exist_ok=True,parents=True)
    path.write_text(json.dumps(doc,indent=1,ensure_ascii=False)+'\n',encoding='utf8',newline='\n')


def selection():
    script=production()
    plan=read(HERE/'approved.json')
    assert len(plan)==299 and set(plan)==set(script)
    result={}
    originals=set()
    files={}
    def add(name):
        src=(QA/name).resolve()
        assert src.is_relative_to(QA.resolve()) and src.suffix=='.wav'
        for path in (src,src.with_suffix('.json')):
            files[path.relative_to(ROOT).as_posix()]=path
        return dict(**read(src.with_suffix('.json')),sha256=digest(src))
    for key,entry in plan.items():
        spec={'raw':entry} if isinstance(entry,str) else entry
        meta=add(spec['raw'])
        assert meta['key']==key and meta['written'] and meta['text']==script[key].text
        if meta['engine'].endswith('Base'):
            ref=meta['speaker']
            originals.add(ref)
            source=add(ref)
            assert source['role']==meta['role'] and not source['engine'].endswith('Base')
            meta['reference_sha256']=source['sha256']
        released=WAVES/('vo_'+key+'.ogg')
        stream_id=int.from_bytes(released.read_bytes()[14:18],'little')
        result[key]=dict(edit=spec,performance=meta,serial=stream_id,delivery=digest(released))
    return result,files,originals


def report():
    records,files,refs=selection()
    script=production()
    final=read(QA/'game/index.json')
    mix=read(QA/'mix/mix.json')
    old=read(QA/'old/index.json')
    cuts=read(HERE/'edits.json')
    assert len(mix)==len(final)==len(records)==299
    assert len({t['delivery'] for t in records.values()})==299
    assert not {t['delivery'] for t in records.values()}&{s['sha'] for s in old.values()}
    installed={**existing()[0],**existing()[1]}
    assert all(installed[k]==(r.role,r.text) for k,r in script.items())
    candidates={}
    rowdata=[]
    verify=[]
    for folder in sorted(QA.iterdir()):
        if not folder.is_dir() or folder.name in ['old','mix','game','analysis','shortwave']:continue
        if not (folder/'index.json').exists():continue
        ids=read(folder/'index.json')
        if sorted(folder.glob('*.wav')):candidates[folder.name]=len(ids)
    for k,r in script.items():
        y=final[k]
        e=records[k]
        m=mix[k]
        assert e['delivery']==y['sha']==m['sha'],k
        assert y['channels']==2 and y['sample_rate']==24000
        assert m['peak']<=.96 and -23.<m['decoded_lufs']< -14.,(k,m)
        assert y['voiced']>4 and y['seconds']>.39 and y['seconds']<14.,k
        assert y['text']==r.text and y['role']==r.role,k
        rowdata.append(dict(id=k,scene=r.scene,speaker=r.role,channel=m['space'],text=r.text,
                      duration=m['seconds'],lufs=m['decoded_lufs'],peak4x=m['peak'],
                      observed=y['heard'],phonetic_edits=y['syllables'],sha256=y['sha']))
        if y['syllables']>0:verify.append(k)
    save(HERE/'session.json',records)
    info=dict(takes=candidates,total_candidates=sum(candidates.values()),references=len(refs),
              parts=dict(collections.Counter(v.role for v in script.values())),
              spaces=dict(collections.Counter(row['channel'] for row in rowdata)),
              engines=dict(collections.Counter(e['performance']['engine'] for e in records.values())),
              chosen_from=dict(collections.Counter(e['edit']['raw'].split('/')[0] for e in records.values())),
              caption_changes=sum(old[k]['text']!=r.text for k,r in script.items()),
              explicit_choices=len(cuts),replaced=len(records),originals_reused=0,
              lufs_range=[min(v['lufs'] for v in rowdata),max(v['lufs'] for v in rowdata)],
              peak4x=max(v['peak4x'] for v in rowdata),
              baseline=read(QA/'old/summary.json'),dialogue=read(QA/'game/summary.json'),
              notes='ASR uses tone-free Mandarin syllables. Different scripts, proper names, accents, particles and breaths can change the result. These are review markers, not acting-quality scores.',
              flagged=verify,lines=rowdata)
    save(METRICS/'dialogue.json',info)
    print('DIALOGUE',info['total_candidates'],info['chosen_from'],info['engines'])
    print('LUFS',info['lufs_range'],'peak',info['peak4x'],'selected',info['explicit_choices'],'reference',info['references'])
    print('CHECK BY EAR',len(verify),*verify)
    print('VALIDATED ALL',len(records),'captures and',len(files),'source files')
    return files


def build(files):
    STUDIO.parent.mkdir(parents=True,exist_ok=True)
    result=STUDIO.with_suffix('.partial.zip')
    table=io.StringIO(newline='')
    t=csv.writer(table)
    t.writerow(['编号','角色','航程','台词','表演指示','原始录音','空间','时长（秒）','响度（LUFS）','合成模型'])
    manifest=read(HERE/'session.json')
    stats=read(QA/'mix/mix.json')
    for k,line in production().items():
        perf=manifest[k];v=stats[k]
        t.writerow([k,line.role,line.scene,line.text,line.note,'qa/shore/adr/'+perf['edit']['raw'],v['space'],
                    v['seconds'],v['decoded_lufs'],perf['performance']['engine']])
    details="""逆潮 · 远岸    /    声音工作室

本包是 299 句普通话对白的制作素材。运行游戏只需 Windows 游戏包。
想直接试听，请打开典藏包的「放映室.html」，选择「电台」。

从「录音表.csv」可以查找角色、台词、表演要求和原始 WAV 路径。
目录里也保留了用于维持角色特征的本项目合成参考段，录音数因此可能超过 299。
所有干声均为本机 Qwen3-TTS 生成，24 kHz 单声道浮点 PCM。模型、推理程序与演员录音未包含。
成品母带位于源码的 game/audio，使用游戏内的九种空间进行立体声混音。

要重新混音，将本包和源码包解压到同一个空目录。两个包之间没有同名文件。
安装源码 dev/shore/dub/README.md 中的音频依赖，在项目根目录运行
python -X utf8 dev/voices.py --render
默认输出写往 qa/shore/adr/mix，不会修改游戏。确认后再加 --apply。
"""
    extra={'录音表.csv':table.getvalue().encode('utf-8-sig'),'声音工作室.txt':details.replace('\n','\r\n').encode('utf-8-sig')}
    feed={**files,**extra}
    signatures={}
    with ZipFile(result,'w',ZIP_DEFLATED,compresslevel=4) as z:
        for name,file in sorted(feed.items()):
            p=PurePosixPath(name)
            assert not p.is_absolute() and '..' not in p.parts
            raw=file if isinstance(file,bytes) else file.read_bytes()
            signatures[name]=sha(raw)
            z.writestr(name,raw)
        z.writestr('Studio-SHA256SUMS.txt',''.join(x+'  '+k+'\n' for k,x in signatures.items()))
    with ZipFile(result) as z:
        assert len(z.namelist())==len(signatures)+1
        for name,s in signatures.items():assert sha(z.read(name))==s,name
    result.replace(STUDIO)
    print('STUDIO PASS',len(signatures),'verified entries',STUDIO.stat().st_size)


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--pack',action='store_true')
    args=parser.parse_args()
    files=report()
    if args.pack:build(files)
