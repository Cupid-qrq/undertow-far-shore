extends RefCounted

# A map-specific optional route for full collection QA. No position changes,
# direct objective calls or save writes. The marker must grant the real use prompt.
var helm
var route=[]
var index=0
var stage=-1
var attempted={}
var goal=-1
var timer=.0
var point_time=.0
var next_log=.0
var collected=false
var destination=Vector3.ZERO

func begin(driver,w,item):
    var key=w.current_zone*100+w.focus
    var p=w.pilot.position
    var ok=w.foes.is_empty() and w.events.is_empty()
    var task_age=w.elapsed_task
    if attempted.has(key):return
    var next_path=[]
    match key:
        2:
            goal=0
            next_path=[[-12.,-24.],"tape",[-4.,-27.]]
        4:
            goal=1
            next_path=[[-5.57,-74.96],[-9.9,-74.87],"tape",[-10.1,-74.89],[-6.81,-74.96]]
        11:
            goal=2
            next_path=[[-17.1,-171.91],[-17.1,-178.1],"tape",[-17.1,-174.61],[-13.,-171.91]]
        104:
            goal=3
            next_path=[[-.81,-46.4],"roof",[-7.31,-55.81],"tape",[-4.1,-68.8]]
        107:
            goal=4
            next_path=[[-23.7,-105.83],[-32.,-112.1],[-39.2,-110.],[-45.21,-109.4],"tape",[-41.,-110.],[-31.1,-114.7]]
        109:
            goal=5
            next_path=[[-31.6,-148.14],[-30.1,-153.1],"tape",[-30.1,-153.3],[-22.21,-151.76]]
        200:
            goal=6
            next_path=[[-.671,9.17],"tape",[.0,8.41]]
        207:
            goal=7
            next_path=[[10.7,-162.], [5.6,-162.],"tape",[4.21,-162.],[9.,-162.]]
        209:
            goal=8
            next_path=[[10.61,-186.],"tape"]
        302:
            goal=9
            next_path=[[.0,-29.41],[-14.71,-29.36],"tape",[-11.67,-29.37],[-.31,-30.61]]
        304:
            if w.action_state.hits!=1 or not ok:return
            goal=10
            next_path=["ring","tape"]
        307:
            goal=11
            next_path=[[7.22,-94.1],[15.36,-99.21],[21.16,-106.1],[22.63,-115.71],"tape",[23.,-119.67]]
        400:
            goal=12
            next_path=[[.0,.0],[12.3,-3.4],"tape",[5.26,-3.86]]
        402:
            if w.action_state.hits!=1 or not ok:return
            goal=13
            next_path=[[-12.,-49.],[3.,-67.73],[22.1,-68.67],"tape",[19.3,-71.8],[19.41,-82.]]
        407:
            goal=14
            next_path=[[-5.81,-162.],[-12.43,-164.],"tape",[-5.31,-165.11]]
        502:
            goal=15
            next_path=[[-5.96,-28.2],"tape",[-4.62,-30.6]]
        507:
            goal=16
            next_path=[[15.73,-138.61],[20.11,-144.73],"tape",[11.,-145.61]]
        513:
            goal=17
            next_path=[[.05,-282.91],"tape"]
        _:return
    attempted[key]=true
    if driver.app.atlas.has_memory(goal):return
    stage=key
    route=next_path
    index=0
    point_time=.0
    timer=.0
    next_log=.0
    collected=false
    print("SEARCH ",goal," start=",p," at=",task_age)
    if goal==3 and p.y>7.81:index=2


func step(w,cmd,dt):
    if route.is_empty():begin(helm,w,w.task)
    if route.is_empty():return false
    var p=w.pilot
    if w.current_zone*100+w.focus!=stage:
        if not collected:helm.fail("lost objective before pickup "+str(goal))
        route=[]
        return false
    timer+=dt
    point_time+=dt
    if point_time>14.6:
        print("DIVERSION ",goal," phase=",route[index]," waypoint=",destination," found=",w.found_near)
        helm.fail("diversion failed")
        return true
    if index==0 and timer<.061:cmd.scout=true
    var v=route[index]
    var advance=false
    if v is Array:
        destination=Vector3(v[0],p.position.y,v[1])
        advance=destination.distance_to(p.position)<1.34
        if not advance:helm.steer(w,cmd,destination,.97)
    elif v=="roof":
        if p.position.y>8.55 and p.cord.is_empty() and absf(p.position.z+53.)<5.1:advance=true
        elif p.cord.is_empty():
            var h=w.site.anchors[0]
            p.aim_at(h.p)
            destination=h.p
            if p.hook_target.get("p",Vector3.INF)==h.p:cmd.grapple=posmod(helm.tick,4)==0
            elif point_time>1.6:helm.steer(w,cmd,p.position+Vector3.BACK*3.,.58,false)
    elif v=="ring":
        var target=Vector3(3.48,4.32,-150.17)
        destination=w.site.ring_direction(p.position,target,w.site.OUTER)
        if p.position.distance_to(target)<4.12:advance=true
        else:helm.steer(w,cmd,destination)
    elif v=="tape":
        var item=w.site.trinkets[goal%3]
        for entry in w.site.trinkets:
            if entry[1]==goal:item=entry
        destination=item[0]
        p.aim_at(destination)
        if helm.app.atlas.has_memory(goal):
            collected=true
            advance=true
            print("FOUND ",goal," at=",p.position," d=",p.position.distance_to(destination))
        elif w.found_near==goal:
            cmd.use=true
        else:
            if point_time>4.1 and absf(p.position.y-destination.y)>1.16:cmd.jump=posmod(helm.tick,36)==1
            helm.steer(w,cmd,destination,.71,false)
    if timer>next_log:
        print("SEARCHING ",goal," phase=",v," at=",p.position," toward=",destination)
        next_log+=2.1
    if advance:
        point_time=.0
        index+=1
        if index>=route.size():route=[]
    return true
