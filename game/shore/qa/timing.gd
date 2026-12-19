extends RefCounted

# Frame intervals use the monotonic clock throughout, never the simulation's
# fixed physics delta. RenderServer GPU times lag a few frames, so percentiles
# are reported separately rather than subtracting one from the other.
var rid
var host
var last=0
var frame_ms=[]
var graphics=[]
var quality=0
var landmark=""
var frame_id=-1
var fighting=0
var vram=0
var min_hp=100.
var enemy_count=0
var target=0
var enabled=false
var warmup=0
var presented=0


func setup(helm):
    host=helm
    quality=host.app.config.quality
    rid=host.get_viewport().get_viewport_rid()
    RenderingServer.viewport_set_measure_render_time(rid,true)
    if host.flags_value.has("measure"):target=int(host.flags_value.measure)


func begin(tag,id):
    landmark=tag
    frame_id=id
    frame_ms=[]
    graphics=[]
    fighting=0
    vram=0
    min_hp=100.
    enemy_count=0
    presented=host.manual_draws
    last=Time.get_ticks_usec()
    enabled=true


func sample():
    var now=Time.get_ticks_usec()
    frame_ms.append((now-last)*.001)
    last=now
    graphics.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
    if frame_ms.size()%31==1:vram=maxi(vram,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))
    var w=host.app.world
    if w.foes.size()>0:fighting+=1
    enemy_count=maxi(enemy_count,w.foes.size())
    min_hp=minf(min_hp,w.pilot.health)


func finish():
    enabled=false
    var n=frame_ms.size()
    var w=host.app.world
    var vp=host.get_viewport()
    var r=frame_ms.duplicate()
    r.sort()
    graphics.sort()
    var facts={"region":int(host.flags_value.get("region",host.level)),"unswapped_frames":host.manual_draws-presented,"kind":landmark,"id":frame_id,"frames":n,"width":vp.size.x,"height":vp.size.y,
        "scale":vp.scaling_3d_scale,"quality":quality,"vsync":DisplayServer.window_get_vsync_mode(),"limit":Engine.max_fps,
        "fps":snappedf(n*1000./float(frame_ms.reduce(func(total,x):return total+x,.0)),.01),
        "median_ms":r[n/2],"p95_ms":r[floori(n*.95)],"p99_ms":r[floori(n*.99)],"max_ms":r.back(),
        "gpu_median_ms":snappedf(graphics[n/2],.001),"device":RenderingServer.get_video_adapter_name(),
        "vram_mb":snappedf(float(vram)/1048576.,.1),"draw_calls":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
        "primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
        "fighting_frames":fighting,"encounters_max":enemy_count,"shots":w.shots,"killed":w.kills,
        "bounces":w.flotsam.touched,"debris":w.flotsam.total,"peak":w.flotsam.peak,"low_health":min_hp}
    print("PERF ",JSON.stringify(facts))
    var file=FileAccess.open(host.result_dir.path_join("%s%02d.json"%[landmark,frame_id]),FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify({"summary":facts,"intervals_ms":frame_ms}))
        file.close()


func live():
    if host.app.exiting or host.app.state!="play":return
    var w=host.app.world
    if not w.pilot or w.overture:return
    if not enabled:
        if w.foes.size()>0:
            warmup+=1
            if warmup>=43 and w.shots>0:begin("action",w.camp)
        return
    sample()
    if frame_ms.size()>=target:
        finish()
        print("BENCHMARK DONE")
        host.app.quit_clean()
