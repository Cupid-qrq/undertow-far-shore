/* Verify displayed timings against packaged data. No server required. */
const {chromium}=require('playwright');
const fs=require('node:fs');
const path=require('node:path');
const {pathToFileURL}=require('node:url');
const assert=require('node:assert/strict');
const base=path.resolve(__dirname,'../../..');
const workspace=path.join(base,'qa/shore');
const report=path.resolve(process.argv[2]||path.join(workspace,'帧时间.html'));
const dest=path.join(base,'output/playwright');
fs.mkdirSync(dest,{recursive:true});
const save=path.join(workspace,'metrics/frametimes.json');
async function main(){
    const browser=await chromium.launch({channel:process.env.LOCAL_BROWSER||'chrome',headless:true});
    const failures=[];
    try{
        const context=await browser.newContext({offline:true,viewport:{width:1440,height:934}});
        const page=await context.newPage();
        page.setDefaultTimeout(9000);
        page.on('pageerror',e=>failures.push(String(e)));
        page.on('request',r=>{if(/^https?:/.test(r.url()))failures.push(r.url())});
        page.on('console',m=>{if(m.type()==='error')failures.push(m.text())});
        await page.goto(pathToFileURL(report).href);
        await page.evaluate(()=>document.fonts.ready);
        const snap=async tag=>page.screenshot({path:path.join(dest,'timing-'+tag+'.png')});
        await page.locator('#places .place').first().waitFor();
        await snap('desktop');
        const rows=await page.evaluate(()=>{
            const $=id=>document.getElementById(id);
            const buttons=sel=>Array.from(document.querySelectorAll(sel));
            const output=[];
            for(const d of buttons('#devices button')){
                d.click();
                for(const m of buttons('[data-mode]')){
                    m.click();
                    for(const button of buttons('.place')){
                        button.click();
                        const points=$('views').hidden?[null]:buttons('#views button');
                        for(const view of points){
                            if(view)view.click();
                            $('peak').click();
                            const limits=buttons('#target button').map(t=>{t.click();return Number($('miss').textContent.replaceAll(',',''))});
                            output.push({mode:m.dataset.mode,device:d.title,region:Number(button.dataset.region),
                                path:$('raw').dataset.source,exported:JSON.parse(decodeURIComponent($('raw').href.split(',')[1])),
                                fps:$('fps').textContent,p95:$('p95').textContent,
                                p99:$('p99').textContent,peak:Number($('seek').value),length:Number($('seek').max)+1,limits});
                        }
                    }
                }
            }
            return output;
        });
        const files=new Set();
        for(const row of rows){
            const file=path.resolve(path.dirname(report),row.path);
            assert(!files.has(file));files.add(file);
            const raw=JSON.parse(fs.readFileSync(file,'utf8'));
            assert.deepEqual(row.exported,raw);
            const r=raw.summary, a=raw.intervals_ms;
            assert.equal(r.kind,row.mode);
            assert.equal(r.region,row.region);
            assert.equal(r.device,row.device);
            assert.equal(a.length,row.length);
            assert(Math.abs(Number(row.fps)-r.fps)<.056);
            assert(Math.abs(Number(row.p95)-r.p95_ms)<.0051);
            assert(Math.abs(Number(row.p99)-r.p99_ms)<.0051);
            assert.equal(row.peak,a.indexOf(Math.max(...a)));
            assert.deepEqual(row.limits,[60,90,120].map(k=>a.filter(t=>t>1000/k).length));
        }
        await page.locator('#places button').last().click();
        await page.locator('#views button').last().click();
        await page.locator('#peak').click();
        await page.keyboard.press('Home');
        assert.equal(await page.locator('#seek').inputValue(),'0');
        await page.keyboard.press('ArrowRight');
        assert.equal(await page.locator('#seek').inputValue(),'1');
        await page.keyboard.press('End');
        assert.equal(await page.locator('#seek').inputValue(),'239');
        const sizes=[[1536,864],[1280,720],[1024,768],[820,668],[390,844],[320,650]];
        for(const [w,h] of sizes){
            await page.setViewportSize({width:w,height:h});
            await page.evaluate(async()=>{
                window.scrollTo(0,0);
                await Promise.all(Array.from(document.images).map(p=>p.decode()));
                await new Promise(ok=>requestAnimationFrame(()=>requestAnimationFrame(ok)));
            });
            const outside=await page.evaluate(()=>{
                const bad=['html','header','.bar','.hero','dl','.plotTitle','.timeRow','#details','#target','#devices','#views']
                    .filter(sel=>{const node=document.querySelector(sel);
                        return node.scrollWidth>node.clientWidth+2||node.getBoundingClientRect().right>innerWidth+1;});
                if(document.querySelector('#chart').width<160)bad.push('plot');
                const rail=document.querySelector('#places').getBoundingClientRect();
                const item=document.querySelector('.place[aria-current=true]').getBoundingClientRect();
                if(item.left<rail.left-1||item.right>rail.right+1||item.top<rail.top-1||item.bottom>rail.bottom+1)
                    bad.push('selected scene outside scroll area');
                return bad;
            });
            assert.deepEqual(outside,[],'overflow at '+w+' '+outside.join(','));
            if([1280,390,320].includes(w))await snap('view-'+w);
        }
        assert.deepEqual(failures,[]);
        const result={windows:files.size,frames:rows.reduce((n,v)=>n+v.length,0),sizes,devices:[...new Set(rows.map(t=>t.device))],
            keyboard:true,limits:[60,90,120],errors:failures,offline:true};
        if(!process.argv[2]){
            assert.equal(result.windows,108);assert.equal(result.frames,35640);
            fs.writeFileSync(save,JSON.stringify(result,null,2)+'\n');
        }
        console.log('FRAME READER PASS',result);
    }finally{await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
