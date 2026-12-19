"""Validate the complete speech bank or remaster it using the optional Studio files."""
from pathlib import Path
import argparse, hashlib, json, subprocess, sys

HERE=Path(__file__).resolve().parent
DUB=HERE/'shore/dub'
sys.path.insert(0,str(DUB))
from lines import ROOT, WAVES, QA, production, existing


def validate():
    script=production()
    now,classic=existing()
    records=json.loads((DUB/'session.json').read_text(encoding='utf8'))
    assert {**now,**classic}=={k:(line.role,line.text) for k,line in script.items()}
    assert set(script)==set(records) and len(script)==299
    for key,e in records.items():
        source=WAVES/('vo_'+key+'.ogg')
        assert hashlib.sha256(source.read_bytes()).hexdigest()==e['delivery'],source
    print('PASS',len(records),'voice checksums and captions')


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--render',action='store_true',help='Render all 299 selected dry WAVs from Studio')
    p.add_argument('--apply',action='store_true',help='Install the new masters and regenerate the game envelopes')
    a=p.parse_args()
    if not a.render:
        if a.apply:p.error('--apply requires --render')
        validate()
        return
    plan=json.loads((DUB/'approved.json').read_text(encoding='utf8'))
    for k,v in plan.items():
        src=QA/(v if isinstance(v,str) else v['raw'])
        if not src.is_file():raise SystemExit('Missing '+str(src)+'. Extract the Studio ZIP beside the source first.')
    from master import run,REFERENCE,DEMO
    run(REFERENCE,DEMO,a.apply)
    if a.apply:
        for script in (DUB/'waveguide.py',DUB.parent/'waveform.py'):
            subprocess.run([sys.executable,'-X','utf8',str(script)],check=True,cwd=ROOT)
    stock=json.loads((DUB/'session.json').read_text(encoding='utf8')) if (DUB/'session.json').is_file() else {}
    match=sum(hashlib.sha256((DEMO/('vo_'+key+'.ogg')).read_bytes()).hexdigest()==row['delivery'] for key,row in stock.items())
    print('Matches to the original release',match,'of',len(stock))


if __name__=='__main__':main()
