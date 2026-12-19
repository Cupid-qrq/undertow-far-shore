"""Show where each recording crosses an edit and check the audible portion."""
from pathlib import Path
from hashlib import sha256
import sys, json, collections, re
from lines import ROOT,WAVES
from timedtext import METRICS,original,register_moves,MEDIA,FILM,voice
sys.path.insert(0,str(Path(__file__).resolve().parent.parent))
from trailers import EDITS


def main():
    mix=json.loads((METRICS/'dialogue-films.json').read_text(encoding='utf8'))
    matches={}
    for name,item in mix.items():
        target=MEDIA/(name+('.mp3' if name=='Voices' else '.mp4'))
        assert sha256(target.read_bytes()).hexdigest()==item['source']
        assert item['count']==len(item['captions'])
        assert item['largest_offset_ms']<42.,(name,item['largest_offset_ms'])
        assert item['lowest_fit']>.21,(name,item['lowest_fit'])
        end=0.
        for r in item['captions']:
            assert r['show']>=end and r['hide']>r['show'] and r['hide']<=item['seconds'],r
            end=r['hide']
            _,a,b=voice(r['key'])
            assert r['at']+a>=-.03 and r['at']+b<=item['seconds']+.008
        probe=ROOT/'qa/shore/slates'/(name+'.json')
        if probe.exists():
            bits=json.loads(probe.read_text(encoding='utf8'))
            assert bits['sha']==item['source']
            expected={(r['key'],r['at']) for r in item['captions']}
            before=[r for r in bits['matched'] if r['key'].startswith('old/')]
            found=[r for r in bits['matched'] if r['key'].startswith('game/')]
            extra=[r for r in found if not any(r['key']=='game/'+key and abs(r['start']-t)<.045 for key,t in expected)]
            missed=[k for k,t in expected if not any(r['key']=='game/'+k and abs(r['start']-t)<.045 for r in found)]
            matches[name]=dict(source=bits['sha'],banks=bits.get('banks',{}),windows=bits.get('windows',0),
                               min_whole_fit=min((r['whole_fit'] for r in found),default=0.),
                               rejected_peaks=bits['rejected'],
                               count=item['count'],detected=len(found),other=extra,check_old=before,not_detected=sorted(missed))
            print('CORRELATION',name,matches[name])
        print('ALIGNED',name,item['count'],item['lowest_fit'],item['largest_offset_ms'])
    for name,constructor in EDITS.items():
        tl=constructor()
        notes=register_moves(tl)
        record=mix[tl.name]
        assert len(notes)==len(record['captions'])
        assert abs(record['seconds']-tl.n/60)<.006
        for part in tl.parts:
            if part.gain<=-75 or part.key in ('solstice','salute','show'):continue
            for cue in original(part.key)['cues']:
                if part.start>=cue['last'] or part.start+part.dur<=cue['first']:continue
                assert part.start<=cue['first']+.020 and part.start+part.dur>=cue['last']-.020,(name,part.key,cue)
        print('PICTURE',name,len(notes),'all spoken phrases inside each edit')
    print('SOUNDTRACKS',sum(r['count'] for r in mix.values()),'lines')
    if len(matches)==4:
        motion=ROOT/'qa/shore/slates/Wings.json'
        if motion.is_file():
            scan=json.loads(motion.read_text(encoding='utf8'))
            assert scan['sha']==sha256((MEDIA/'Motion/Wings.mp4').read_bytes()).hexdigest()
            assert not scan['matched'],'Unexpected voice in the motion study'
            matches['Wings']=dict(source=scan['sha'],banks=scan['banks'],windows=scan['windows'],
                                  rejected_peaks=scan['rejected'],
                                  count=0,detected=0,other=[],check_old=[],not_detected=[])
        (METRICS/'film-matches.json').write_text(json.dumps(matches,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
        for name,r in matches.items():
            assert r['banks']=={'game':299,'old':299},(name,r['banks'])
            assert not r['check_old'] and not r['other'],(name,r['check_old'],r['other'])
            assert not r['not_detected'] and r['count']==r['detected'],(name,r['not_detected'])
            assert not any(p['key'].startswith('old/') for p in r['rejected_peaks']),name


if __name__=='__main__':main()
