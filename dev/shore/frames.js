'use strict';
const el = id=>document.getElementById(id);
const doc = id=>JSON.parse(el(id).textContent);
const data=doc('records'), art=doc('plates');
const {devices,areas}=data;
const two=n=>String(n).padStart(2,'0');
const num=n=>n.toLocaleString('zh-CN');
const sum=a=>a.reduce((n,v)=>n+v,0);
const pressed=(b,on)=>b.setAttribute('aria-pressed',String(on));
const shortName=s=>s.includes('4060')?'RTX 4060 LAPTOP':s.includes('780M')?'RADEON 780M':s;
let dev=0,mode='action',place=0,slot=0,goal=60;
let row=null,order=[],time=[],focus=0,slow=0,paint=null;
const frame=el('seek'), chart=el('chart'), size=()=>chart.getBoundingClientRect();
const group=()=>devices[dev].rows.filter(s=>s.mode===mode);
const number=list=>(list.length*1000000/sum(list)).toFixed(1);
const views=()=>group().filter(s=>s.place===place);
const choose=(b,c)=>b.setAttribute('aria-current',String(c));
function hardware(){
    for(const [i,v] of devices.entries()){
        const b=document.createElement('button');
        b.className='hardware';
        b.title=v.device;
        b.innerHTML='<i></i><span><strong></strong><small></small></span>';
        b.querySelector('strong').textContent=shortName(v.device);
        b.querySelector('small').textContent=v.resolution+'　'+v.quality;
        pressed(b,i===dev);
        b.addEventListener('click',()=>{
            dev=i;
            Array.from(el('devices').children).forEach((button,k)=>pressed(button,k===i));
            loadPlaces();
        });
        el('devices').appendChild(b);
    }
    el('mark').textContent='PCK　/　'+devices[0].sha;
    el('how').textContent=devices.map(v=>v.device+'　'+v.resolution+' '+v.quality+'，'+num(v.count)+' 帧').join('。')+'。';
}
function rim(){
    const rail=el('places');
    rail.style.setProperty('--left',rail.scrollLeft>3?'transparent':'#000');
    rail.style.setProperty('--right',rail.scrollWidth>rail.clientWidth+rail.scrollLeft+3?'transparent':'#000');
}
el('places').addEventListener('scroll',rim,{passive:true});
function goToPlace(){
    const rail=el('places'), active=rail.querySelector('[aria-current="true"]');
    if(!active)return;
    const outer=rail.getBoundingClientRect(), selected=active.getBoundingClientRect();
    if(outer.width+4<rail.scrollWidth&&(selected.left<outer.left||selected.right>outer.right)){
        rail.scrollLeft+=selected.left-outer.left-12;
    }
    if(outer.height+4<rail.scrollHeight&&(selected.top<outer.top||selected.bottom>outer.bottom)){
        rail.scrollTop+=selected.top-outer.top-12;
    }
    rim();
}
function loadPlaces(){
    const samples=group();
    const ids=[...new Set(samples.map(d=>d.place))];
    if(!ids.includes(place)){place=ids[0];slot=0}
    document.querySelectorAll('[data-mode]').forEach(b=>pressed(b,b.dataset.mode===mode));
    const rail=el('places');
    rail.replaceChildren();
    for(const i of ids){
        const rows=samples.filter(r=>r.place===i), sequence=rows.flatMap(r=>r.times);
        const b=document.createElement('button');
        b.className='place';
        b.dataset.region=String(i);
        b.innerHTML='<img alt=""><span><b></b><small></small></span><span class="score"></span>';
        b.querySelector('img').src=art[i];
        b.querySelector('b').textContent=areas[i];
        b.querySelector('small').textContent=mode==='action'?num(sequence.length)+' 帧':rows.length+' 个机位';
        b.querySelector('.score').innerHTML=number(sequence)+'<em>FPS</em>';
        b.addEventListener('click',()=>{place=i;slot=0;loadViews()});
        rail.appendChild(b);
    }
    el('rule').textContent=mode==='action'?'每章选取一段实战，连续记录 1,050 帧。每个场景的平均帧率按这段时间内的总帧数和总时长计算。':'左列按每处地点所有机位的总帧数和总时长计算。选择图片上的机位编号，单独查看 240 帧的记录。';
    loadViews();
}
function loadViews(){
    document.querySelectorAll('.place').forEach(b=>choose(b,Number(b.dataset.region)===place));
    goToPlace();
    const records=views();
    slot=Math.min(slot,records.length-1);
    const controls=el('views');
    controls.hidden=mode==='action';
    controls.replaceChildren();
    if(!controls.hidden){
        for(const [i,r] of records.entries()){
            const b=document.createElement('button');
            b.textContent=two(r.point);
            b.setAttribute('aria-label','机位 '+two(r.point));
            b.addEventListener('click',()=>{slot=i;loadRow()});
            controls.appendChild(b);
        }
    }
    el('photo').src=art[place];
    el('region').textContent=areas[place];
    loadRow();
}
function loadRow(){
    row=views()[slot];
    Array.from(el('views').children).forEach((b,i)=>pressed(b,i===slot));
    const x=row.times;
    let t=0;
    time=x.map(dt=>(t+=dt));
    order=x.slice().sort((a,b)=>a-b);
    slow=x.indexOf(order.at(-1));focus=slow;
    el('kicker').textContent=mode==='action'?'LIVE　 /　 '+two(place+1):'VIEW　 /　 '+two(place+1)+' . '+two(row.point);
    el('length').textContent=num(x.length)+' 帧　 /　 '+(t/1e6).toFixed(2)+' 秒';
    el('fps').textContent=number(x);
    el('p95').textContent=(order[Math.floor(x.length*.95)]/1000).toFixed(2);
    el('p99').textContent=(order[Math.floor(x.length*.99)]/1000).toFixed(2);
    el('details').textContent='帧间隔中位数 '+(order[Math.floor(x.length/2)]/1000).toFixed(2)+' ms　·　GPU 中位耗时 '+row.gpu.toFixed(2)+' ms';
    const raw=el('raw');
    raw.dataset.source=row.path;
    raw.download=row.path.replaceAll('/','-');
    const values={summary:row.summary,intervals_ms:x.map(v=>v/1000)};
    raw.href='data:application/json;charset=utf-8,'+encodeURIComponent(JSON.stringify(values));
    frame.max=x.length-1;
    frame.value=focus;
    criteria();
}
function criteria(){
    const limit=1e6/goal;
    document.querySelectorAll('#target button').forEach(b=>pressed(b,Number(b.textContent)===goal));
    el('limitNote').textContent='超过 '+(limit/1000).toFixed(2)+' ms';
    el('miss').textContent=num(order.filter(v=>v>limit).length);
    paint=null;
    draw();
}
function base(){
    const {width:w,height:h}=size();
    const dpi=Math.min(2,devicePixelRatio||1);
    const backdrop=document.createElement('canvas');
    backdrop.width=chart.width=Math.round(w*dpi);
    backdrop.height=chart.height=Math.round(h*dpi);
    const c=backdrop.getContext('2d');
    c.scale(dpi,dpi);
    const limit=1e6/goal;
    const max=Math.max(Math.ceil(order.at(-1)*1.045/4000)*4000,Math.ceil(limit*1.10/4000)*4000,12000);
    const left=48,right=w-5,top=12,bottom=h-24;
    const x=i=>left+(right-left)*i/(row.times.length-1);
    const y=v=>bottom-(bottom-top)*v/max;
    c.textBaseline='middle';c.textAlign='right';c.font='13px Cond, monospace';
    for(let n=0;n<=4;n++){
        const mark=n*max/4,p=y(mark);
        c.fillStyle='#253e42';c.fillRect(left,Math.round(p),right-left,1);
        if(Math.abs(p-y(limit))>13){
            c.fillStyle='#a7bab6';
            c.fillText((mark/1000).toFixed(0)+(n===4?' ms':''),left-9,p);
        }
    }
    c.textBaseline='top';
    for(let n=0;n<=4;n++){
        const i=Math.round((row.times.length-1)*n/4);
        c.textAlign=!n?'left':n===4?'right':'center';
        c.fillStyle='#9db8b6';c.fillText(String(i+1),x(i),bottom+8);
    }
    c.beginPath();
    row.times.forEach((v,i)=>i?c.lineTo(x(i),y(v)):c.moveTo(x(i),y(v)));
    c.strokeStyle='#58dacc';c.lineWidth=1.25;c.stroke();
    c.lineTo(right,bottom);c.lineTo(left,bottom);c.closePath();
    const ramp=c.createLinearGradient(0,top,0,bottom);
    ramp.addColorStop(0,'#1a897e73');ramp.addColorStop(1,'#1a897e11');
    c.fillStyle=ramp;c.fill();
    c.setLineDash([5,4]);c.lineWidth=1;c.strokeStyle='#efc187a0';
    c.beginPath();c.moveTo(left,y(limit));c.lineTo(right,y(limit));c.stroke();c.setLineDash([]);
    c.textAlign='right';c.textBaseline='middle';c.fillStyle='#f7c984';
    c.fillText((limit/1000).toFixed(2),left-9,y(limit));
    c.fillStyle='#ff8254';
    row.times.forEach((v,i)=>{if(v>limit){c.beginPath();c.arc(x(i),y(v),1.75,0,Math.PI*2);c.fill()}});
    return {backdrop,dpi,x,y,top,bottom};
}
function draw(){
    if(!row||size().width<80)return;
    if(!paint)paint=base();
    const {backdrop,dpi,x,y,top,bottom}=paint;
    const c=chart.getContext('2d');
    c.resetTransform();
    c.clearRect(0,0,chart.width,chart.height);
    c.drawImage(backdrop,0,0);c.scale(dpi,dpi);
    const v=row.times[focus], p=x(focus);
    c.strokeStyle='#ffefcd';c.lineWidth=1;
    c.beginPath();c.moveTo(p,top);c.lineTo(p,bottom);c.stroke();
    c.fillStyle='#06171c';c.beginPath();c.arc(p,y(v),4.1,0,Math.PI*2);c.fill();c.stroke();
    const label='#'+(focus+1)+'　/　'+(time[focus]/1e6).toFixed(3)+' s　/　'+(v/1000).toFixed(3)+' ms';
    el('value').textContent=label;
    frame.setAttribute('aria-valuetext',label);
}
function cursor(i){
    focus=Math.max(0,Math.min(i,row.times.length-1));
    frame.value=focus;draw();
}
frame.addEventListener('input',()=>cursor(Number(frame.value)));
frame.addEventListener('pointermove',e=>{
    if(e.pointerType!=='mouse'||e.buttons)return;
    const r=frame.getBoundingClientRect();
    cursor(Math.round((e.clientX-r.left)/r.width*(row.times.length-1)));
});
el('peak').addEventListener('click',()=>{cursor(slow);frame.focus({preventScroll:true})});
document.querySelectorAll('#target button').forEach(b=>b.addEventListener('click',()=>{goal=Number(b.textContent);criteria()}));
document.querySelectorAll('[data-mode]').forEach(b=>b.addEventListener('click',()=>{mode=b.dataset.mode;slot=0;loadPlaces()}));
new ResizeObserver(()=>{paint=null;draw();goToPlace()}).observe(chart);
hardware();loadPlaces();
document.fonts.ready.then(()=>{paint=null;draw()});
