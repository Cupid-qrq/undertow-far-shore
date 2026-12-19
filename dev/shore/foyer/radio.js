function radioRoom(){
    const {short,lines,locations}=DATA.radio;
    const player=$('receiver'), waveform=$('carrier');
    const voiceMap=new Map(lines.map(item=>[item.id,item]));
    const role=$('role'), region=$('location'), query=$('lookUp');
    const program=$('dramaInfo'), catalogue=$('archiveInfo');
    const playlist=$('airList');
    const faces=['Lanterns','Line','Signal','Ferry'];
    let inside=false, library=false, filter=[], cursor=0, scene=-1, shown='', raf=0, lastTick=0;
    let lastProgramTime=0, lastId='', queue=0;
    const write=(el,value)=>{if($(el).textContent!==value)$(el).textContent=value};
    const toggle=(el,on)=>$(el).setAttribute('aria-pressed',String(on));
    const focus=(list,index)=>list.forEach((b,i)=>i===index?b.setAttribute('aria-current','true'):b.removeAttribute('aria-current'));
    const item=()=>library?filter[cursor]:short;
    const seconds=()=>library?(item()?.length||0):short.seconds;
    const elapsed=t=>library?Math.max(0,t).toFixed(1)+' s':clock(t);
    const indexAt=(t,parts)=>parts.reduce((n,[at],i)=>t+.018>=at?i:n,0);
    const pause=()=>{queue++;player.pause();cancelAnimationFrame(raf);raf=0};
    function draw(){
        const t=player.currentTime||0;
        const progress=Math.min(1,t/(seconds()||1));
        $('signalSeek').value=progress*10000;
        $('signalSeek').setAttribute('aria-valuetext',elapsed(t)+' / '+elapsed(seconds()));
        write('voiceTime',elapsed(t));
        const ctx=waveform.getContext('2d');
        const w=waveform.width,h=waveform.height;
        ctx.clearRect(0,0,w,h);
        const values=item()?.levels||[];
        const count=Math.min(Math.max(53,Math.floor(waveform.clientWidth/4.48)),values.length);
        const step=w/count;
        for(let i=0;i<count;i++){
            const left=Math.floor(i*values.length/count);
            const right=Math.floor((i+1)*values.length/count);
            const level=Math.max(...values.slice(left,right));
            const b=4+level*.925;
            ctx.fillStyle=i/count<progress?'#ffce82':'#efe7cf9e';
            ctx.fillRect(i*step,(h-b)*.5,step*.52,b);
        }
        if(count){
            ctx.fillStyle='#ff6536';ctx.fillRect(Math.max(0,progress*(w-4)),0,4,h);
        }
        if(!library){
            const n=indexAt(t,short.parts);
            if(n!==scene){
                scene=n;
                focus(all('#scenes button'),scene);
            }
            const phrase=short.events.find(([,a,b])=>a>=short.parts[n][0]&&t>=a-.054&&t<=b+.048);
            const id=phrase?phrase[0]:'break-'+n+'-'+(t<1||player.ended);
            if(shown!==id){
                shown=id;
                const row=voiceMap.get(id);
                write('speaker',row?row.role:'白鹭号　·　'+short.parts[scene][1]);
                write('phrase',row?row.line:((t<1||player.ended)?'戴上耳机，听一封从海上寄来的信。':''));
            }
        }
    }
    function update(ms){
        raf=0;
        if(currentRoom!=='radio'||player.paused)return;
        if(ms-lastTick>(reduced.matches?83:33)){draw();lastTick=ms}
        raf=requestAnimationFrame(update);
    }
    function state(){
        const paused=player.paused;
        $('voicePlay').innerHTML=cross(paused?'play':'pause');
        $('voicePlay').setAttribute('aria-label',paused?'播放电台':'暂停电台');
        $('voicePlay').title=paused?'播放电台':'暂停电台';
        $('radio').classList.toggle('transmitting',!paused);
        cancelAnimationFrame(raf);raf=0;
        if(!paused)raf=requestAnimationFrame(update);
        draw();
    }
    async function play(){
        if(!item()||currentRoom!=='radio')return;
        const mark=++queue;
        audio.pause();
        try{
            await player.play();
            if(currentRoom!=='radio')pause();
        }catch(e){
            if(mark===queue&&e.name!=='AbortError')notify('未能打开本地录音。请先完整解压收藏包。');
        }
    }
    function flip(){
        if(!item())return;
        if(player.paused)play();else pause();
    }
    function selectTrack(index,auto=false,offset=0){
        pause();
        scene=-1;shown='~';
        const count=filter.length;
        cursor=library&&count?(index+count)%count:0;
        const current=item();
        for(const id of ['voicePlay','voicePrev','voiceNext','signalSeek','voiceRepeat'])$(id).disabled=!current;
        $('voiceDownload').hidden=!current;
        if(!current){
            player.removeAttribute('src');
            player.load();
            write('voiceTitle','海岸电台');
            write('station','VOICE ARCHIVE　 /　 00');
            write('speaker','没有找到这句对白');
            write('phrase','换个关键词，或重置筛选再听。');
            write('voiceDuration',elapsed(0));
            state();return;
        }
        const source=library?'Radio/vo_'+current.id+'.ogg':'Voices.mp3';
        const a=$('voiceDownload');
        a.href=media+source;
        a.download=library?current.scene+' - '+current.role+' - '+current.id+'.ogg':short.title+'.mp3';
        if(library){
            lastId=current.id;
            write('station','VOICE　/　'+current.id.toUpperCase()+'　·　'+current.room);
            write('voiceTitle',current.scene);
            write('speaker',current.role);
            write('phrase',current.line);
            const rows=Array.from(playlist.children);
            focus(rows,cursor);
            const active=rows[cursor];
            const offset=active.offsetTop-playlist.scrollTop;
            if(offset<0||offset+active.offsetHeight>playlist.clientHeight)playlist.scrollTop=active.offsetTop-playlist.clientHeight*.36;
        }else{
            write('station','COASTAL RADIO　/　声音短剧');
            write('voiceTitle',short.title);
        }
        write('voiceDuration',elapsed(seconds()));
        player.src=a.href;
        if(offset)player.currentTime=offset;
        // Replacing src can cancel the old element's queued pause event.
        // Update the transport immediately even with preload="none".
        state();
        if(auto)play();
    }
    function change(step){
        if(!item())return;
        if(library)selectTrack(cursor+step,true);
        else jump((indexAt(player.currentTime,short.parts)+step+short.parts.length)%short.parts.length);
    }
    function jump(i){
        player.currentTime=short.parts[i][0];
        play();draw();
    }
    function refresh(){
        const q=query.value.trim().toLowerCase();
        filter=lines.filter(v=>(!region.value||v.scene===region.value)&&(!role.value||v.role===role.value)&&
            (!q||[v.line,v.role,v.scene,v.id].some(x=>x.toLowerCase().includes(q))));
        write('matchTotal',filter.length+' 句');
        const group=document.createDocumentFragment();
        for(const [i,v] of filter.entries()){
            const b=document.createElement('button');
            b.className='cueLine';
            b.title=v.id.toUpperCase()+'　'+v.line;
            b.innerHTML='<span>'+v.role+'</span><span>'+v.scene+'</span><span>'+v.length.toFixed(1)+' s</span><b></b>';
            b.querySelector('b').textContent=v.line;
            b.addEventListener('click',()=>cursor===i?flip():selectTrack(i,true));
            group.appendChild(b);
        }
        playlist.replaceChildren(group);
        selectTrack(Math.max(0,filter.findIndex(r=>r.id===lastId)));
    }
    function screen(look){
        const prior=library;
        toggle('drama',!look);toggle('allLines',look);
        program.hidden=look;catalogue.hidden=!look;
        $('safety').hidden=inside;
        $('directory').hidden=!inside;
        library=look&&inside;
        if(prior===library)return;
        if(library){
            lastProgramTime=player.ended?0:player.currentTime;
            refresh();
        }else selectTrack(0,false,lastProgramTime);
    }
    for(const [i,[t,name]] of short.parts.entries()){
        const b=document.createElement('button');
        b.className='airScene';
        b.innerHTML='<img src="'+picture(faces[i])+'" alt=""><small>'+two(i+1)+'</small><b>'+name+'</b><time>'+clock(t)+'</time>';
        b.addEventListener('click',()=>jump(i));
        $('scenes').appendChild(b);
    }
    role.add(new Option('全部角色',''));
    const rank=[...new Set(lines.map(q=>q.role))].sort((a,b)=>lines.filter(q=>q.role===b).length-lines.filter(q=>q.role===a).length);
    for(const r of rank)role.add(new Option(r,r));
    region.add(new Option('全部航程',''));
    for(const s of locations)region.add(new Option(s,s));
    for(const el of [role,region])el.addEventListener('change',refresh);
    query.addEventListener('input',refresh);
    go('resetRadio',()=>{query.value=role.value=region.value='';lastId='';refresh()});
    go('drama',()=>screen(false));
    go('allLines',()=>screen(true));
    go('unlock',()=>{inside=true;screen(true)});
    go('voicePlay',flip);
    go('voicePrev',()=>change(-1));
    go('voiceNext',()=>change(1));
    go('voiceRepeat',()=>{player.loop=!player.loop;toggle('voiceRepeat',player.loop)});
    $('signalSeek').addEventListener('input',e=>{
        if(!item())return;
        player.currentTime=seconds()*Number(e.target.value)/10000;
        shown='~';draw();
    });
    player.addEventListener('play',state);
    player.addEventListener('pause',state);
    player.addEventListener('loadedmetadata',draw);
    player.addEventListener('seeked',draw);
    player.addEventListener('ended',()=>{
        if(currentRoom==='radio'&&library&&cursor+1<filter.length)selectTrack(cursor+1,true);
        else{shown='~';state()}
    });
    addEventListener('resize',()=>{if(currentRoom==='radio')draw()});
    function key(e,step){
        if(e.target.matches('input,select,textarea'))return;
        if(step){e.preventDefault();change(step)}
        if(e.code==='Space'&&!e.repeat&&e.target.tagName!=='BUTTON'){
            e.preventDefault();flip();
        }
    }
    selectTrack(0);
    return {draw,pause,key};
}
