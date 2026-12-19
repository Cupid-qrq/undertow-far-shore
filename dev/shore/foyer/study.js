function motionViewer(){
    const spec=DATA.motion;
    const {cuts,frames,levels,rate}=spec;
    const film=$('sourceFrames'), wipe=$('curtain'), line=$('meridian'), dial=$('stepper');
    const canvas=$('splitFrame');
    const art=canvas.getContext('2d',{alpha:false});
    const wave=$('env').getContext('2d');
    const w=canvas.width,h=canvas.height;
    let stamp=cuts[0][1], showing=-1, segment=0, repeat=false;
    let clockID=0, speed=.5;
    const limit=f=>Math.max(0,Math.min(frames-1,Math.floor(f)));
    const edge=n=>cuts[n+1]?cuts[n+1][0]:frames;
    const options=all('.lighting button'), rates=all('.speeds button');
    const marks=cuts.map(([begin,at,label],i)=>{
        const b=document.createElement('button');
        b.className='motionShot';
        b.setAttribute('aria-label','播放'+label);
        b.innerHTML='<span class="eng">'+two(i+1)+'</span><i></i><b>'+label+'</b><time>'+((edge(i)-begin)/rate).toFixed(2)+' s</time>';
        b.querySelector('i').style.backgroundPosition=(i%4*100/3)+'% '+(Math.floor(i/4)*100)+'%';
        $('collection').appendChild(b);
        b.addEventListener('click',()=>{jump(begin);play()});
        return b;
    });
    function paint(){
        if(film.readyState<2)return;
        const x=Math.round(w*wipe.value/1000);
        if(x>0)art.drawImage(film,0,0,x,h,0,0,x,h);
        if(x<w)art.drawImage(film,w+x,0,w-x,h,x,0,w-x,h);
    }
    function register(){
        const at=Number(wipe.value)/10;
        line.style.left=at+'%';
        line.hidden=at===0||at===100;
        wipe.setAttribute('aria-valuetext','浮灯市 '+Math.round(at)+'%，燃灯屿 '+Math.round(100-at)+'%');
        options.forEach(b=>b.setAttribute('aria-pressed',String(+b.dataset.split===(at===0||at===100?at:50))));
        paint();
    }
    function timestamp(n){
        n=limit(n);
        stamp=n;
        if(showing===n)return;
        showing=n;
        let seq=0;
        while(n>=edge(seq))seq++;
        if(seq!==segment||!$('debrief').textContent){
            segment=seq;
            marks.forEach((b,i)=>b.setAttribute('aria-pressed',String(i===seq)));
            $('inkNo').textContent=two(seq+1);
            $('debrief').textContent=cuts[seq][3];
        }
        const begin=cuts[segment][0], end=edge(segment);
        const first=n-begin;
        let key='';
        for(let i=spec.events.length-1;i>=0;i--){
            const [event,at]=spec.events[i];
            if(at>n||!event.startsWith('GESTURE'))continue;
            if(n-at<(event.endsWith(' I')?200:53))key=event.split(' ')[2];
            break;
        }
        $('readKey').textContent=({hold:'按住左键',alt:'右键',tap:'左键'})[key]||key||'';
        $('readKey').hidden=!key;
        $('exposure').textContent=String(n+1).padStart(4,'0');
        dial.value=String(n);
        dial.setAttribute('aria-valuetext',cuts[segment][2]+'，第 '+(first+1)+' 帧，共 '+(end-begin)+' 帧');
        wave.clearRect(0,0,frames,68);
        wave.fillStyle='#eb84431a';
        wave.fillRect(begin,0,end-begin,68);
        for(let j=0;j<levels.length;j++){
            const y=Math.max(1.23,levels[j]*.29);
            wave.fillStyle=4*j<=n?'#ffb55f':(4*j>=begin&&4*j<end?'#ffe7c9bb':'#95b1ac91');
            wave.fillRect(4*j,34-y,2.4,2*y);
        }
        wave.fillStyle='rgba(206,237,214,.49)';
        for(const [pos] of cuts)wave.fillRect(pos,4,1.6,60);
        wave.fillStyle='#ff6731';
        wave.fillRect(Math.min(frames-4,n),0,4,68);
    }
    function jump(n){
        n=limit(n);
        timestamp(n);
        if(film.readyState>0)film.currentTime=(n+.28)/rate;
    }
    function state(){
        const going=!film.paused;
        const btn=$('motionToggle');
        btn.innerHTML=cross(going?'pause':'play');
        btn.setAttribute('aria-label',going?'暂停回放':'播放回放');
    }
    function update(){register();timestamp(stamp)}
    function play(){
        if(currentRoom!=='motion')return;
        audio.pause();
        if(stamp>=frames-1)jump(repeat?cuts[segment][0]:0);
        film.playbackRate=speed;
        film.play().catch(e=>{
            if(e.name!=='AbortError')notify('回放未能启动，请用 Edge 或 Chrome 打开完整的放映室。');
        });
    }
    function pause(){film.pause()}
    function toggle(){film.paused?play():pause()}
    function next(delta){pause();jump(stamp+delta)}
    function schedule(){
        if(!clockID&&!film.paused)clockID=requestAnimationFrame(tick);
    }
    function tick(){
        clockID=0;
        if(film.paused||currentRoom!=='motion')return;
        if(!film.seeking&&film.readyState>=2){
            const n=limit(film.currentTime*rate+.001);
            if(repeat&&n>=edge(segment))jump(cuts[segment][0]);
            else{
                if(n!==stamp)timestamp(n);
                paint();
            }
        }
        schedule();
    }
    function key(e,step){
        if(step){e.preventDefault();next(step*(e.shiftKey?12:1))}
        if(e.code==='Space'&&!e.repeat&&e.target.tagName!=='BUTTON'){e.preventDefault();toggle()}
    }
    options.forEach(b=>b.addEventListener('click',()=>{
        wipe.value=10*Number(b.dataset.split);
        register();
    }));
    rates.forEach(b=>b.addEventListener('click',()=>{
        speed=Number(b.dataset.rate);
        film.playbackRate=speed;
        rates.forEach(v=>v.setAttribute('aria-pressed',String(v===b)));
    }));
    go('motionToggle',toggle);
    go('motionNext',()=>next(1));
    go('motionPrevious',()=>next(-1));
    go('motionLoop',()=>{
        repeat=!repeat;
        $('motionLoop').setAttribute('aria-pressed',String(repeat));
    });
    go('readKey',()=>{jump(cuts[segment][0]);play()});
    wipe.addEventListener('input',register);
    dial.max=frames-1;
    dial.addEventListener('input',()=>{pause();jump(+dial.value)});
    film.addEventListener('error',()=>notify('未找到日夜回放视频，请检查 Motion 文件夹。'));
    film.addEventListener('loadedmetadata',()=>jump(stamp));
    film.addEventListener('seeked',()=>{paint();schedule()});
    film.addEventListener('loadeddata',paint);
    film.addEventListener('pause',()=>{state();cancelAnimationFrame(clockID);clockID=0});
    film.addEventListener('play',()=>{state();schedule()});
    film.addEventListener('ended',()=>{
        if(repeat&&currentRoom==='motion'){jump(cuts[segment][0]);play()}
        else timestamp(frames-1);
    });
    film.defaultPlaybackRate=speed;
    film.preservesPitch=false;
    film.src=media+'Motion/'+spec.file;
    film.preload='auto';
    film.load();
    return {key,pause,update};
}
init();
