'use strict';
const $ = id => document.getElementById(id);
const all = selector => Array.from(document.querySelectorAll(selector));
const two = n => String(n).padStart(2,'0');
const clock = sec => two(Math.floor((sec||0)/60))+':'+two(Math.floor((sec||0)%60));
const media = 'media/FarShore/';
const picture = name => media+'Stills/'+name+'.jpg';
let study=null, tuner=null;
let currentRoom='cinema', film=0, img=0, area=0, photoList=[], track=0, flac=true, warnKey;
const reduced=matchMedia('(prefers-reduced-motion: reduce)');
const movie=$('movie'), audio=$('audio'), theater=$('theater'), loupe=$('loupe');
const cross = title => '<svg aria-hidden="true"><use href="#'+title+'"></use></svg>';
const go = (el,fn) => $(el).addEventListener('click',fn);
const notify = (text,parent=document.body) => {
    const w=$('warn');
    parent.appendChild(w);
    w.textContent=text;
    w.hidden=false;
    clearTimeout(warnKey);
    warnKey=setTimeout(()=>w.hidden=true,4300);
};
function room(id){
    if(!['cinema','music','archive','motion','radio'].includes(id))id='cinema';
    if(theater.open)theater.close();
    if(loupe.open)loupe.close();
    if(study)study.pause();
    if(tuner)tuner.pause();
    currentRoom=id;
    all('main>section').forEach(e=>e.hidden=e.id!==id);
    all('nav [data-tab]').forEach(b=>b.dataset.tab===id ? b.setAttribute('aria-current','page'):b.removeAttribute('aria-current'));
    window.scrollTo(0,0);
    if(id==='archive'&&!photoList.length)populate(0);
    if(id==='motion'){
        if(!study)study=motionViewer();
        study.update();
    }
    if(id==='radio'){
        audio.pause();
        if(!tuner)tuner=radioRoom();
        tuner.draw();
    }
    if(id==='cinema')startAir(); else stopAir();
}
all('[data-tab]').forEach(b=>b.addEventListener('click',()=>{
    if(currentRoom!==b.dataset.tab)location.hash=b.dataset.tab;
    else window.scrollTo({top:0,behavior:reduced.matches?'instant':'smooth'});
}));
addEventListener('hashchange',()=>room(location.hash.slice(1)));
go('fullscreen', async()=>{
    try{
        if(document.fullscreenElement)await document.exitFullscreen();
        else await document.documentElement.requestFullscreen();
    }catch{notify('此窗口无法进入全屏，可在浏览器里按 F11。')}
});
function choose(index){
    film=(index+DATA.films.length)%DATA.films.length;
    const info=DATA.films[film];
    all('.choice').forEach((c,i)=>c.setAttribute('aria-pressed',String(i===film)));
    const current=$('poster');
    if(current.getAttribute('src')!==info.art){
        const replacement=current.cloneNode(false);
        replacement.src=info.art;
        current.replaceWith(replacement);
    }
    $('cinema').dataset.selection=String(film+1);
    $('pitch').textContent=info.blurb;
    $('watchTitle').textContent=info.cta;
    $('watchTime').textContent=clock(Math.round(info.length));
    $('filmLabel').textContent=info.label;
    document.querySelector('.counter').textContent=two(film+1)+' / 03';
}
for(const [i,v] of DATA.films.entries()){
    const button=document.createElement('button');
    button.type='button';
    button.className='choice';
    button.innerHTML='<span class="mini"><img alt="" src="'+picture(v.poster)+'">'+cross('play')+'</span>'+
        '<span class="choiceText"><span class="eng">'+two(i+1)+'   /   '+v.short+'</span><b>'+v.title+'</b><small>'+clock(Math.round(v.length))+'</small></span>';
    button.addEventListener('click',()=>i===film?watch():choose(i));
    $('films').appendChild(button);
}
function clearDialog(){
    document.body.appendChild($('warn'));
    $('warn').hidden=true;
    if(currentRoom==='cinema')startAir();
}
all('[data-close]').forEach(b=>b.addEventListener('click',()=>$(b.dataset.close).close()));
let activeChapter=-1, cinemaCaptions=null, largeCaptions=false;
function showCaptions(on){
    largeCaptions=on;
    $('cc').setAttribute('aria-pressed',String(on));
    if(cinemaCaptions)cinemaCaptions.mode=on?'showing':'disabled';
}
go('cc',()=>showCaptions(!largeCaptions));
function splitText(speaker,line){
    const small=innerWidth<660;
    const limit=small?15:Math.max(19,Math.min(40,Math.floor(innerWidth*.714/(innerHeight*.043))));
    const raw=small?line:speaker+'　'+line;
    const block=small?[speaker]:[];
    let rest=raw;
    while(rest.length>limit){
        const desired=Math.min(limit,Math.ceil(rest.length/Math.ceil(rest.length/limit)));
        const marks=Array.from(rest.matchAll(/[。！？，、…]/g)).map(m=>m.index+1)
            .filter(pos=>pos<=limit&&pos>Math.floor(limit*.4))
            .sort((a,b)=>Math.abs(a-desired)-Math.abs(b-desired));
        let cut=marks.length?marks[0]:desired;
        while(cut<rest.length&&/[。！？，、…]/.test(rest[cut]))cut++;
        block.push(rest.slice(0,cut));rest=rest.slice(cut);
    }
    block.push(rest);
    return block.join('\n');
}
function loadText(info){
    const text=info.lines||[];
    $('srt').hidden=!text.length;
    $('cc').hidden=!text.length||!window.VTTCue;
    if(cinemaCaptions){
        cinemaCaptions.mode='hidden';
        for(const c of Array.from(cinemaCaptions.cues||[]))cinemaCaptions.removeCue(c);
        cinemaCaptions.mode='disabled';
    }
    if(!text.length)return;
    $('srt').href=media+'Subtitles/'+info.src.replace(/\.mp4$/,'.zh-CN.srt');
    if(!window.VTTCue)return;
    if(!cinemaCaptions)cinemaCaptions=movie.addTextTrack('captions','简体中文 · 大字幕','zh-Hans');
    cinemaCaptions.mode='hidden';
    for(const [start,end,name,line] of text){
        const cue=new VTTCue(start,end,splitText(name,line));
        // Raw Petrel footage uses an upper-left location card. The two
        // cinematic cuts already have a native subtitle strip near the foot.
        cue.snapToLines=false;
        cue.line=innerWidth<660&&innerWidth<innerHeight?74:(info.src==='Petrel.mp4'?72:12);
        cue.lineAlign='center';cue.position=50;cue.align='center';cue.size=90;
        cinemaCaptions.addCue(cue);
    }
    showCaptions(largeCaptions);
}
addEventListener('resize',()=>{
    if(theater.open&&cinemaCaptions)loadText(DATA.films[film]);
});
movie.textTracks.addEventListener('change',()=>{
    if(!cinemaCaptions||!theater.open||$('cc').hidden)return;
    largeCaptions=cinemaCaptions.mode==='showing';
    $('cc').setAttribute('aria-pressed',String(largeCaptions));
});
function updateChapter(){
    const cue=DATA.films[film].chapters;
    const id=cue.reduce((n,v,j)=>movie.currentTime+.03>=v[0] ? j:n,0);
    if(id===activeChapter)return;
    activeChapter=id;
    const chapters=all('#chapters>button');
    if(!chapters.length)return;
    chapters.forEach((c,i)=>i===id?c.setAttribute('aria-current','true'):c.removeAttribute('aria-current'));
    chapters[id].scrollIntoView({block:'nearest',inline:'nearest',behavior:'instant'});
}
function watch(){
    stopAir();
    audio.pause();
    const info=DATA.films[film];
    $('movieName').textContent=info.title;
    $('chapters').replaceChildren();
    activeChapter=-1;
    info.chapters.forEach(([sec,title])=>{
        const b=document.createElement('button');
        b.innerHTML='<time>'+clock(sec)+'</time>'+title;
        b.addEventListener('click',()=>{
            movie.currentTime=sec;
            movie.play().catch(()=>{});
            updateChapter();
        });
        $('chapters').appendChild(b);
    });
    movie.poster=picture(info.poster);
    movie.src=media+info.src;
    loadText(info);
    theater.showModal();
    updateChapter();
    movie.play().catch(e=>{
        if(theater.open&&e.name!=='AbortError')notify('请在播放器内按播放，或直接打开 '+info.src,theater);
    });
}
go('watch',watch);
movie.addEventListener('timeupdate',updateChapter);
movie.addEventListener('error',()=>{
    if(theater.open)notify('影片载入失败，请先完整解压收藏包。',theater);
});
theater.addEventListener('close',()=>{
    movie.pause();
    movie.removeAttribute('src');
    movie.load();
    clearDialog();
});
function populate(n){
    area=n;
    photoList=DATA.stills.filter(item=>!n||item[2]===n);
    all('#filters button').forEach((b,i)=>b.setAttribute('aria-pressed',String(i===n)));
    $('total').textContent=two(photoList.length)+'  FRAMES';
    $('contact').replaceChildren();
    photoList.forEach(([name,title],i)=>{
        const b=document.createElement('button');
        b.type='button';b.className='photo';
        b.innerHTML='<span><img loading="lazy" alt="" width="640" height="360" src="'+picture(name)+'"></span>'+
            '<span class="notes">'+title+'<small>'+two(i+1)+' &nbsp;/ &nbsp; '+name.toUpperCase()+'</small></span>';
        b.style.animationDelay=Math.min(i,6)*.036+'s';
        b.addEventListener('click',()=>{openPhoto(i);loupe.showModal()});
        $('contact').appendChild(b);
    });
}
DATA.groups.forEach((title,i)=>{
    const b=document.createElement('button');
    b.textContent=title;
    b.addEventListener('click',()=>populate(i));
    $('filters').appendChild(b);
});
function openPhoto(n){
    img=(n+photoList.length)%photoList.length;
    const [file,label]=photoList[img];
    $('take').href=picture(file);
    $('take').download=two(img+1)+'-'+label+'.jpg';
    $('large').alt=label;
    $('large').src=picture(file);
    $('caption').textContent=label;
    $('index').textContent=two(img+1)+'  /  '+two(photoList.length);
}
go('leftPic',()=>openPhoto(img-1));
go('rightPic',()=>openPhoto(img+1));
loupe.addEventListener('close',clearDialog);
let touchX;
loupe.addEventListener('touchstart',e=>touchX=e.touches[0].clientX,{passive:true});
loupe.addEventListener('touchend',e=>{
    const dx=e.changedTouches[0].clientX-touchX;
    if(Math.abs(dx)>57)openPhoto(img-Math.sign(dx));
});
const list=DATA.tracks;
function select(n,play=false,offset=0){
    track=(n+list.length)%list.length;
    const t=list[track];
    $('number').textContent='SIDE '+(track<6?'A':'B')+'     /     '+two(track+1);
    $('now').textContent=t.title;
    $('duration').textContent=clock(t.length);
    $('elapsed').textContent=clock(offset);
    $('seek').value=0;
    $('fidelity').textContent=flac?'FLAC':'MP3';
    $('fidelity').setAttribute('aria-label',flac?'无损 FLAC，切换到 MP3':'MP3，切换到无损 FLAC');
    const file=flac?t.file.replace(/mp3$/,'flac'):t.file;
    $('audiofile').href=media+(flac?'Masters/':'OST/')+file;
    $('audiofile').download=file;
    $('statusTitle').textContent=t.title;
    all('.track').forEach((node,i)=>node.setAttribute('aria-current',String(i===track)));
    audio.src=$('audiofile').href;
    if(offset)audio.currentTime=offset;
    if(play)startTrack();
}
function startTrack(){
    audio.play().catch(e=>{
        if(e.name!=='AbortError')notify('当前音轨未能播放，请切换音质或检查原声文件。');
    });
}
function playState(){
    $('spin').innerHTML=cross(audio.paused?'play':'pause');
    $('spin').setAttribute('aria-label',audio.paused?'播放':'暂停');
    document.querySelector('.vinyl').classList.toggle('moving',!audio.paused);
    $('audioTag').hidden=audio.paused;
    $('offline').hidden=!audio.paused;
}
function toggle(){if(audio.paused)startTrack();else audio.pause()}
for(const [n,t] of list.entries()){
    const b=document.createElement('button');
    b.className='track';
    b.innerHTML='<span>'+two(n+1)+'</span><b>'+t.title+'</b><time>'+clock(t.length)+'</time>';
    b.addEventListener('click',()=>n===track?toggle():select(n,true));
    $('tracks').appendChild(b);
}
$('LPinfo').textContent='12 TRACKS     /     '+clock(list.reduce((total,t)=>total+t.length,0));
go('prev',()=>select(track-1,true));
go('nextBtn',()=>select(track+1,true));
go('spin',toggle);
go('loopBtn',()=>{
    audio.loop=!audio.loop;
    $('loopBtn').setAttribute('aria-pressed',String(audio.loop));
});
go('fidelity',()=>{flac=!flac;select(track,!audio.paused,audio.currentTime)});
audio.addEventListener('play',playState);
audio.addEventListener('pause',playState);
audio.addEventListener('ended',()=>select(track+1,true));
audio.addEventListener('timeupdate',()=>{
    $('elapsed').textContent=clock(audio.currentTime);
    if(audio.duration)$('seek').value=1000*audio.currentTime/audio.duration;
});
$('seek').addEventListener('input',()=>{audio.currentTime=($('seek').value/1000)*(audio.duration||list[track].length)});
addEventListener('keydown',e=>{
    if(theater.open){
        if(e.code==='KeyC'&&!e.ctrlKey&&!e.metaKey&&!e.repeat&&!$('cc').hidden){
            e.preventDefault();showCaptions(!largeCaptions);return;
        }
        if(e.target!==movie&&e.code==='Space'&&e.target.tagName!=='BUTTON'){
            e.preventDefault();movie.paused?movie.play():movie.pause();
        }
        return;
    }
    const step=e.key==='ArrowRight'?1:e.key==='ArrowLeft'?-1:0;
    if(loupe.open){
        if(step)openPhoto(img+step);
        return;
    }
    if(e.ctrlKey||e.altKey||e.metaKey)return;
    if(currentRoom==='radio'){
        if(tuner)tuner.key(e,step);
        return;
    }
    if(currentRoom==='motion'){
        if(study)study.key(e,step);
        return;
    }
    if(e.target.tagName==='INPUT')return;
    if(currentRoom==='cinema'&&step)choose(film+step);
    if(currentRoom==='music'&&step)select(track+step,true);
    if(!e.repeat&&e.code==='Space'&&e.target.tagName!=='BUTTON'&&currentRoom!=='archive'){
        e.preventDefault();
        if(currentRoom==='cinema')watch();else toggle();
    }
});
let anim=0, prior=0, drops=[], ctx;
function stopAir(){cancelAnimationFrame(anim);anim=0}
function resize(){
    const c=$('salt');
    ctx=c.getContext('2d');
    c.width=Math.floor(innerWidth);c.height=Math.floor(innerHeight);
    drops=Array.from({length:Math.min(120,Math.ceil(innerWidth*.077))},()=>({
        x:Math.random(),y:Math.random(),s:.15+.85*Math.random()
    }));
}
function drawAir(ms){
    anim=requestAnimationFrame(drawAir);
    if(ms-prior<33)return;
    const dt=Math.min(.077,(ms-prior)*.001);prior=ms;
    const w=ctx.canvas.width,h=ctx.canvas.height;
    ctx.clearRect(0,0,w,h);
    for(const d of drops){
        const drift=d.s*dt;
        if(film===0){
            d.y=(d.y+.4*drift)%1;d.x=(1+d.x-.067*drift)%1;
            ctx.strokeStyle='rgba(184,215,212,'+(.07*d.s+.032)+')';
            ctx.beginPath();ctx.moveTo(w*d.x,h*d.y);ctx.lineTo(w*d.x-1.74*d.s,h*d.y+9*d.s);ctx.stroke();
        }else{
            d.y=(d.y+1-.038*drift)%1;d.x=(d.x+.016*drift)%1;
            ctx.fillStyle=film===1?'#ffd18e73':'#b9fff690';
            ctx.beginPath();ctx.arc(w*d.x,h*d.y,.26+d.s*1.35,0,Math.PI*2);ctx.fill();
        }
    }
}
function startAir(){
    stopAir();
    if(!reduced.matches&&!document.hidden&&currentRoom==='cinema'&&!theater.open){
        resize();anim=requestAnimationFrame(drawAir);
    }
}
addEventListener('resize',()=>{if(anim)resize()});
document.addEventListener('visibilitychange',startAir);
reduced.addEventListener('change',startAir);
function init(){
    select(0);
    choose(0);
    room(location.hash.slice(1));
}
