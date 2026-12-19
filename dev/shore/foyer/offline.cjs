/* Release smoke check in a clean local browser with networking disabled.
   Run with node after unpacking the Collection. Runtime has no Node dependency. */
const {chromium}=require('playwright');
const {pathToFileURL}=require('node:url');
const path=require('node:path');
const fs=require('node:fs');
const assert=require('node:assert/strict');
const base=path.resolve(__dirname,'../../..');
const entry=path.resolve(process.argv[2]||path.join(base,'放映室.html'));
const dest=path.join(base,'output/playwright');
const results=path.join(base,'qa/shore/metrics');
const metrics={protocol:'file',network:false,films:[],photos:0,albums:[],motion:{},viewports:[],errors:[]};
fs.mkdirSync(dest,{recursive:true});
fs.mkdirSync(results,{recursive:true});
async function check(){
    const browser=await chromium.launch({channel:process.env.LOCAL_BROWSER||'chrome',headless:true});
    try{
        const context=await browser.newContext({offline:true,viewport:{width:1536,height:864},reducedMotion:'reduce'});
        const page=await context.newPage();
        page.setDefaultTimeout(16500);
        page.on('pageerror',e=>metrics.errors.push(String(e)));
        page.on('request',r=>{if(/^https?:/.test(r.url()))metrics.errors.push(r.url())});
        page.on('console',m=>{if(m.type()==='error')metrics.errors.push(m.text())});
        const snap=n=>page.screenshot({path:path.join(dest,'offline-'+n+'.png')});
        const tab=name=>page.locator('nav [data-tab="'+name+'"]').click();
        await page.goto(pathToFileURL(entry).href);
        await page.evaluate(()=>document.fonts.ready);
        await snap('home');
        console.log('Local file opened. No server, clean offline profile.');
        await tab('motion');
        await page.waitForFunction(()=>!document.getElementById('sourceFrames').seeking&&document.getElementById('sourceFrames').readyState>=2);
        await snap('compare');
        await page.locator('#motionNext').click();
        await page.keyboard.press('ArrowRight');
        await page.waitForFunction(()=>!document.getElementById('sourceFrames').seeking);
        assert.equal(await page.locator('#stepper').inputValue(),'48');
        await page.locator('[data-split="0"]').click();
        await snap('day');
        await page.locator('[data-split="100"]').click();
        await snap('night');
        await page.locator('[data-split="50"]').click();
        await page.locator('#motionLoop').click();
        await page.locator('[data-rate="1"]').click();
        await page.locator('.motionShot').nth(3).click();
        await page.waitForFunction(()=>Number(document.getElementById('stepper').value)>477);
        await page.waitForFunction(()=>Number(document.getElementById('stepper').value)<470);
        await page.locator('#motionToggle').click();
        metrics.motion=await page.locator('#sourceFrames').evaluate(v=>({duration:v.duration,width:v.videoWidth,height:v.videoHeight,loop:true,steps:true}));
        assert.equal(metrics.motion.width,2560);
        assert.equal(metrics.motion.height,720);
        assert.equal(await page.locator('.motionShot').count(),8);
        console.log('Motion',metrics.motion);
        for(const [w,h] of [[1536,864],[1280,720],[1024,768],[820,656],[390,844],[320,640]]){
            await page.setViewportSize({width:w,height:h});
            const overflow=await page.evaluate(()=>document.documentElement.scrollWidth-innerWidth);
            assert.equal(overflow,0);
            metrics.viewports.push(w+'x'+h);
            if(w===390||w===820||w===320)await snap('motion-'+w);
        }
        await page.setViewportSize({width:1440,height:900});
        await tab('archive');
        const photos=await page.locator('.photo img').evaluateAll(async pics=>{
            for(const p of pics){p.loading='eager';await p.decode()}
            return pics.map(p=>[p.naturalWidth,p.naturalHeight]);
        });
        metrics.photos=photos.length;
        assert.equal(photos.length,48);
        assert(photos.every(([w,h])=>w>=1600&&h>=900));
        await page.locator('#filters button').nth(3).click();
        await page.locator('.photo').last().click();
        await page.keyboard.press('ArrowRight');
        assert.match(await page.locator('#index').textContent(),/^01/);
        await page.keyboard.press('Escape');
        await snap('archive');
        console.log('Stills',photos.length);
        await tab('music');
        for(let group=0;group<2;group++){
            if(group===1)await page.locator('#fidelity').click();
            for(let i=0;i<12;i++){
                if(i>0)await page.locator('#nextBtn').click();
                else if(!group)await page.locator('#spin').click();
                else await page.locator('.track').first().click();
                await page.waitForFunction(()=>{const a=document.getElementById('audio');return a.currentTime>.07&&a.readyState>=2&&!a.paused&&!a.error});
                const t=await page.locator('#audio').evaluate(a=>({file:decodeURIComponent(a.currentSrc.split('/').pop()),seconds:a.duration}));
                assert(t.seconds>60&&t.file.endsWith(group?'.mp3':'.flac'));
                metrics.albums.push(t);
            }
        }
        assert.equal(new Set(metrics.albums.map(t=>t.file)).size,24);
        await snap('music');
        console.log('Tracks',metrics.albums.length);
        await tab('radio');
        assert.equal(await page.locator('#audio').evaluate(v=>v.paused),true);
        await page.locator('#voicePlay').click();
        const hearing=async()=>page.waitForFunction(()=>{const a=document.getElementById('receiver');return a.readyState>=2&&!a.paused&&!a.error&&!a.seeking&&a.currentTime>.063});
        await hearing();
        await page.waitForFunction(()=>document.getElementById('speaker').textContent==='林小满');
        await snap('radio');
        const short=await page.locator('#receiver').evaluate(x=>x.duration);
        assert(short>65);
        await page.locator('.airScene').last().click();
        await page.waitForFunction(()=>document.getElementById('receiver').currentTime>44&&!document.getElementById('receiver').seeking);
        await page.locator('#voicePrev').click();
        await page.waitForFunction(()=>document.querySelector('.airScene[aria-current] small').textContent==='03');
        await page.locator('#allLines').click();
        assert.equal(await page.locator('#unlock').isVisible(),true);
        await page.locator('#unlock').click();
        const size=await page.locator('.cueLine').count();
        assert.equal(size,299);
        await page.locator('#role').selectOption({label:'林小满'});
        assert.equal(await page.locator('.cueLine').count(),94);
        await page.locator('#location').selectOption({label:'开场'});
        const filtered=await page.locator('.cueLine').count();
        assert(filtered>2&&filtered<16);
        await page.locator('.cueLine').first().click();await hearing();
        await page.locator('#voiceNext').click();await hearing();
        await snap('archive-voice');
        await page.locator('#lookUp').fill('不存在的对白');
        assert.equal(await page.locator('#voicePlay').isDisabled(),true);
        const idleReceiver=async()=>{
            const state=await page.evaluate(()=>[document.querySelector('#receiver').paused,
                document.querySelector('#voicePlay').getAttribute('aria-label'),
                document.querySelector('#radio').classList.contains('transmitting')]);
            assert.deepEqual(state,[true,'播放电台',false]);
        };
        await idleReceiver();
        await page.locator('#resetRadio').click();
        await page.locator('#lookUp').fill('航标全灭');
        assert.equal(await page.locator('.cueLine').count(),1);
        await page.locator('.cueLine').first().click();await hearing();
        assert.match(await page.locator('#receiver').evaluate(x=>x.currentSrc),/vo_r01\.ogg/);
        assert.match(await page.locator('#station').textContent(),/R01/);
        assert.equal(await page.locator('#voiceDuration').textContent(),await page.locator('.cueLine span').nth(2).textContent());
        await page.locator('#voiceRepeat').click();
        assert.equal(await page.locator('#receiver').evaluate(x=>x.loop),true);
        await page.locator('#voiceRepeat').click();
        await page.locator('#resetRadio').click();
        // A short decimal duration and an unusually long child's caption
        // exercise the small-screen player independently of the drama UI.
        await page.locator('#lookUp').fill('S17');
        assert.equal(await page.locator('.cueLine').count(),1);
        assert.match(await page.locator('#station').textContent(),/S17/);
        await idleReceiver();
        for(const width of [390,320]){
            await page.setViewportSize({width,height:844});
            await page.evaluate(()=>window.scrollTo(0,0));
            const cuts=await page.evaluate(()=>['#station','#phrase','#voiceDuration','.tune','#directory','.searchVoices'].filter(s=>{
                const el=document.querySelector(s),r=el.getBoundingClientRect();
                return r.left<-.5||r.right>innerWidth+.5||el.scrollWidth>el.clientWidth+2;
            }));
            assert.deepEqual(cuts,[],'archive overflow '+width+' '+cuts.join(','));
            await snap('voice-'+width);
        }
        await page.setViewportSize({width:1440,height:900});
        await page.locator('#resetRadio').click();
        const checked=await page.evaluate(async()=>{
            let read=0,addr=0;
            const worker=async()=>{
              const a=new Audio();a.preload='auto';
              while(addr<DATA.radio.lines.length){
                const d=DATA.radio.lines[addr++];
                await new Promise((pass,fail)=>{
                    a.onerror=()=>fail(new Error(d.id));
                    a.onloadeddata=()=>{
                      if(Math.abs(a.duration-d.length)>.067)return fail(new Error('duration '+d.id));
                      read++;pass();
                    };
                    a.src=media+'Radio/vo_'+d.id+'.ogg';
                });
              }
              a.removeAttribute('src');a.load();
            };
            await Promise.all(Array.from({length:4},worker));return read;
        });
        assert.equal(checked,299);
        metrics.radio={seconds:short,checked,filtered,search:true,spoilers:true,seek:true,codeLookup:true,narrowCaption:[390,320]};
        await page.locator('#drama').click();
        await page.locator('#voicePlay').click();await hearing();
        await page.locator('#voicePlay').click();
        for(const [w,h] of [[1440,900],[1280,720],[1024,768],[820,656],[390,844],[320,640]]){
            await page.setViewportSize({width:w,height:h});
            const over=await page.evaluate(()=>{
                const check=['nav','.tune','#mast','.program','.archiveMode'];
                return check.filter(s=>{
                    const v=document.querySelector(s),r=v.getBoundingClientRect();
                    return r.left<-.5||r.right>innerWidth+.5||v.scrollWidth>v.clientWidth+2;
                });
            });
            assert.deepEqual(over,[],'overflow '+w+' '+over.join(','));
            if([1280,390,820,320].includes(w))await snap('radio-'+w);
        }
        await page.setViewportSize({width:1440,height:900});
        console.log('Radio',metrics.radio);
        await tab('cinema');
        for(let i=0;i<3;i++){
            if(i)await page.locator('.choice').nth(i).click();
            await page.locator('#watch').click();
            await page.waitForFunction(()=>{const m=document.getElementById('movie');return m.currentTime>.15&&m.readyState>=2&&!m.paused});
            assert.equal(await page.locator('#cc').isVisible(),true);
            if(i===0)await page.locator('#cc').click();
            else if((await page.locator('#cc').getAttribute('aria-pressed'))!=='true')await page.locator('#cc').click();
            const captions=await page.locator('#movie').evaluate(v=>{
                const t=v.textTracks[0];
                return {count:t.cues?.length||0,mode:t.mode,name:t.label};
            });
            assert.equal(captions.mode,'showing');
            assert(captions.count>=2);
            assert.equal(await page.locator('#srt').evaluate(a=>a.href.endsWith('.zh-CN.srt')),true);
            if(i===0){
                await page.waitForFunction(()=>document.getElementById('movie').textTracks[0].activeCues.length>0);
                await snap('cinema-cc');
            }
            await page.keyboard.press('c');
            await page.waitForFunction(()=>document.getElementById('movie').textTracks[0].mode==='disabled');
            const count=await page.locator('#chapters button').count();
            await page.locator('#chapters button').nth(count-2).click();
            await page.waitForFunction(()=>{const m=document.getElementById('movie');return m.currentTime>34&&!m.seeking&&m.readyState>=2});
            const count0=await page.locator('#movie').evaluate(v=>v.getVideoPlaybackQuality().totalVideoFrames);
            await page.waitForFunction(n=>document.getElementById('movie').getVideoPlaybackQuality().totalVideoFrames>=n+68,count0);
            await snap('film-'+i);
            const meta=await page.locator('#movie').evaluate(v=>({file:v.src.split('/').pop(),duration:v.duration,width:v.videoWidth,height:v.videoHeight}));
            assert.equal(meta.width,1920);
            assert.equal(meta.height,1080);
            assert.equal(await page.locator('#audio').evaluate(v=>v.paused),true);
            metrics.films.push({...meta,chapters:count,captions:captions.count});
            await page.locator('[data-close="theater"]').click();
            console.log('Movie',meta);
        }
        assert.deepEqual(metrics.films.map(m=>m.chapters),[4,12,5]);
        assert.deepEqual(metrics.errors,[]);
        metrics.browser=browser.version();
        metrics.passed=true;
    }finally{
        await browser.close();
        if(metrics.errors.length)console.log(metrics.errors);
        fs.writeFileSync(path.join(results,'offline.json'),JSON.stringify(metrics,null,2)+'\n');
    }
}
check().then(()=>console.log('OFFLINE PASS')).catch(e=>{console.error(e);process.exitCode=1});
