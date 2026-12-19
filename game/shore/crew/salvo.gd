extends "res://src/mission.gd"

const DeviceList=preload("res://shore/crew/equipment.gd")
const Machine=preload("res://shore/crew/machine.gd")
const Form=preload("res://shore/crew/bestiary.gd")
const BASE_HIT=[.056,.047,.076,.066,.132,.24]
const REACH=[108.,29.,285.,73.,43.,82.]
const FLAT=Vector3(1.,0.,1.)
const SLOT_AUDIO=["arc","rift","vanta","arc","wave","core"]
var skin_list=[0,0,0,0,0,0]
var ground_map=preload("res://shore/crew/pathfinder.gd").new()
var focused_id=-1
var focused_streak=0
var focused_at=-.0
var bombs=[]
var pulses=[]
var trail_clock=.0
var supercharged=0
var orbital_hits=0
var rescued=0
var signals_hit=0
var surge_count=0
var copied_hits=0
var shots_per_tool=[0,0,0,0,0,0]
var finisher=[0,0,0,0,0,0]
var special=[false,false,false,false,false,false]
var bonus={}
var impact_marks=[]
var weapon_type=-1
var hazards=[]
var flotsam=preload("res://shore/crew/flotsam.gd").new()
var aim_assist=.0
var resonator=preload("res://shore/crew/resonance.gd").new()


func reset_combat():
    flotsam.reset()
    super()
    bombs.clear()
    pulses.clear()
    hazards.clear()
    impact_marks.clear()
    focused_id=-1
    focused_streak=0
    focused_at=.0
    weapon_type=-1
    ground_map.valid=false
    shade_phase(.0)


func shade_phase(_value):
    pass


func make_machine(_role):
    return Machine.new()


func spawn(role,p,strength=1.):
    serial+=1
    var d=make_machine(role)
    add_child(d)
    var grounded=Form.GROUND[role]
    var pos=p
    if grounded:
        pos=ground_map.resolve(self,p,true,Form.BODY[role])
    elif role not in [7,8,12]:
        var hit=trace(p-UP*.14,p-UP*12.)
        if hit and p.y-hit.position.y<.84:pos.y=hit.position.y+Form.HIT[role]+.63
    d.setup(self,serial,role,pos,strength)
    foes.append(d)
    if d.title==Form.TITLE[role]:app.atlas.survey.record(role)
    if d.boss:
        boss_unit=d
        boss_intro=3.1
        sfx("warning",.0,.73)
    at_sound("arrival",pos,2. if d.boss else -6.9)
    return d


func kill(d,crit):
    var p=d.position
    var kind=d.type
    var field_notes=app.atlas.survey
    if d.title==Form.TITLE[kind]:field_notes.record(kind,true,crit)
    if field_notes.grant:
        field_notes.grant=false
        hint("机体图鉴全部归档    /    霜鹤涂装已解锁",4.1)
    if weapon_type>=0:finisher[weapon_type]+=1
    flotsam.depart(self,d,crit)
    super(d,crit)
    if bonus.get("salvage",false):
        pilot.shield=minf(pilot.shield_cap,pilot.shield+5.1)
    if d.boss:boss_down=true
    if resonator:resonator.add(.674 if not d.boss else 3.4)
    if kind==2 or d.boss:
        fx.shine(p,"lamp",4.15,9.)
    if crit:
        at_sound("shard",p,-3.68)
        fx.spark(p,UP,8,"cyan")
    if kind==3:
        for enemy in foes:
            if not enemy.gone:enemy.buff=.0


func surge_start():
    copied_hits+=echo.hits
    super()
    surge_count+=1
    if bonus.get("long_tide",false):pilot.surge+=1.4


func cast(start,forward,reach,width,pierce=false):
    var stop=trace(start,start+forward*reach)
    var contact=stop.get("position",start+forward*reach)
    var limit=start.distance_to(contact)
    var best=limit
    var result=[]
    for d in foes:
        if not is_instance_valid(d) or d.gone or not d.active:continue
        var p=d.position
        var center=sphere(p-start,forward,d.rad+width)
        var eye=sphere(d.eye_pos()-start,forward,d.core_size*(1.16 if d.wind>.0 else 1.)+width*.52)
        var crit=eye>.0 and eye<limit and d.face_dir.dot(-forward)>.032
        if d.type in [10,11]:
            for side in [-1.,1.]:
                var far_wing=sphere(p+d.basis.x*side*(1.81 if d.type==10 else 1.27)-start,forward,.67+width)
                if far_wing>.0 and (center<=.0 or far_wing<center):center=far_wing
        if d.type==1:
            # Each swept fin has a smaller separate hit volume.
            for side in [-1.,1.]:
                var edge=sphere(p+d.basis.x*side*.931-start,forward,.425+width)
                if edge>.0 and (center<=0. or edge<center):center=edge
        if d.type==13 or d.type==12:
            var count0=8 if d.type==12 else 2
            for j in count0:
                var a=TAU*(j+(.5 if d.type==12 else .0))/count0
                var mark=p+d.basis*Vector3(cos(a),sin(a),.0)*(4.94 if d.type==12 else 1.46)
                var shell=sphere(mark-start,forward,(1.071 if d.type==12 else .614)+width)
                if shell>.0 and (center<=.0 or shell<center):center=shell
        if d.type==8 and not crit:
            for site0 in [Vector3(0.,2.89,.0),Vector3(2.57,.6,.0),Vector3(-2.57,.6,.0),Vector3(.0,-3.11,.0)]:
                var part0=sphere(p+d.basis*site0-start,forward,1.51+width)
                if part0>.0 and (center<=.0 or part0<center):center=part0
        if d.type==7 and not crit:
            for n in d.form.spine:
                var link=sphere(n.global_position-start,forward,n.global_basis.x.length()*1.43+width)
                if link>.0 and (center<=0. or link<center):center=link
        if d.type==2:
            var boot=sphere(p-UP*.89-start,forward,.4+width)
            if boot>.0 and (center<=0. or boot<center):center=boot
        if crit and (center<=.0 or eye<center):center=eye
        if center<=0. or center>limit:continue
        if not pierce and center>best:continue
        if not pierce:result.clear()
        best=minf(best,center)
        result.append([d,center,crit,start+forward*center])
    if pierce:result.sort_custom(func(a,b):return a[1]<b[1])
    return [result,contact,stop.get("normal",Vector3.ZERO)]


func zap(d,p,amount,crit,forward,color,id):
    if d.gone or not d.active:return false
    if d.shielded:
        last_blocked=.26
        d.deflect()
        fx.ring(p,.81,"cyan",.173,forward)
        return false
    if id==0:
        if focused_id==d.id and seconds-focused_at<.74:
            focused_streak=mini(12,focused_streak+1)
        else:focused_streak=0
        focused_id=d.id
        focused_at=seconds
        amount*=1.+.034*focused_streak
    if d.exposed>.0 and d.type!=5:amount*=1.115
    if id==1 and not d.boss:
        d.knock+=forward*clampf(amount*.16,.0,21.)
        d.stagger=maxf(d.stagger,.33)
    if crit:
        resonator.add(.087)
        amount*=(1.58 if d.boss else 1.87)*(1.24 if bonus.get("precision",false) else 1.)
        if id==2:pilot.ammo[2]=mini(DeviceList.CAP[2],pilot.ammo[2]+1)
        if id==0 and special[0]:pilot.shield=minf(pilot.shield_cap,pilot.shield+2.)
    if id==3 and special[3] and pilot.dash>0.:amount*=1.89
    weapon_type=id
    var dead_now=d.hit(amount,crit,forward)
    weapon_type=-1
    hit_flash=.35 if dead_now else .185
    hit_kill=hit_kill or dead_now
    hit_crit=hit_crit or crit
    popup(p,amount,crit,d.id)
    if id not in [3,4] or crit or dead_now:fx.shine(p,color,.62 if d.boss else .91,2.21)
    fx.spark(p,-forward,6 if crit else 4,color,.92)
    pilot.energy(minf(11.,amount*.053))
    if pilot.surge>.0:chain(d,p,amount)
    if id==4 and not d.shielded:
        pilot.shield=minf(pilot.shield_cap,pilot.shield+(.84 if not special[4] else 1.71))
    return true


func fire(start,forward,id,spread,muzzle):
    shots+=1
    shots_per_tool[id]+=1
    echo.log_pulse(seconds,id)
    var color="ice" if pilot.surge>.0 else DeviceList.PULSE[id]
    var star_active=id==2 and resonator.mode==2 and resonator.star_count>0
    if star_active:
        forward=resonator.starshot(start,forward)
        spread=.0
    var moving=pilot.moving
    var precise=pilot.rig.aim
    var pitch=[.98,.78,1.02,1.36,1.63,.78][id]
    var sound_id=SLOT_AUDIO[id]
    var rich=ResourceLoader.exists("res://audio/far_%d.ogg"%id)
    if rich:
        sound_id="far_%d"%id
        pitch=1.
    sfx(sound_id,-2.3 if id==3 else (-7.3 if id==4 else .0),pitch*randf_range(.963,1.031))
    var strong=id in [1,2,5]
    app.pad.rumble(.267 if strong else .14,.66 if strong else .16,.124 if strong else .047)
    if id==5:
        var to=cast(start,forward,REACH[id],.289)
        var dest=to[1]
        if not to[0].is_empty():dest=to[0][0][3]
        signal_ray(start,forward,dest.distance_to(start))
        bombs.append({"start":muzzle,"p":muzzle,"goal":dest,"age":.0,"tick":.0,
            "fly":clampf(dest.distance_to(muzzle)/38.,.085,1.76),"power":pilot.power,"recorded":false})
        fx.ring(muzzle+forward*.42,.475,"violet",.19,forward)
        return
    var hits={}
    var scatter=11 if id==1 else 1
    var cam=pilot.camera.global_basis
    var roll=randf()*TAU
    var offset=Vector2.from_angle(roll)*spread*randf()*pilot.stability
    hit_crit=false
    hit_kill=false
    var did_hit=false
    for i in scatter:
        var s=offset
        if id==1 and i>0:s+=Vector2.from_angle(roll+2.39996*i)*sqrt(float(i)*.094)*(.118-.049*precise)
        if id==2 and precise>.67:s=Vector2.ZERO
        var vector=(forward+cam.x*s.x+cam.y*s.y).normalized()
        var test=cast(start,vector,REACH[id],BASE_HIT[id]+aim_assist,id==2)
        var end=test[1]
        if test[0].is_empty():
            if test[2]!=Vector3.ZERO:
                if i==0:impact_wall(end,test[2],id,color)
                if i<3:fx.spark(end,test[2],3,color,.59)
        else:
            for j in test[0].size():
                var target=test[0][j][0]
                var dist=test[0][j][1]
                var critical=test[0][j][2]
                var pos=test[0][j][3]
                var amt=DeviceList.DMG[id]*pilot.power*(1.36 if star_active else 1.)
                if id==1:
                    amt*=clampf(1.38-dist*.045,.39,1.)
                    if special[1]:amt*=1.18
                elif id==2:
                    amt*=pow(.852,j)*(1.22 if special[2] and precise>.86 else 1.)
                elif id==4:amt*=1.09 if precise>.8 else 1.
                if not hits.has(target):
                    hits[target]=[pos,amt,critical,vector]
                else:
                    hits[target][1]+=amt
                    hits[target][2]=hits[target][2] or critical
                if id!=2 or target.shielded:
                    end=pos
                    break
        if i==0:signal_ray(start,vector,start.distance_to(end))
        if id==4:
            fx.arc(muzzle,end,color,.019)
            fx.ray(muzzle,end,.012,"whitehot",.094)
            fx.ring(muzzle+forward*.83,.12,"lime",.136,forward)
        elif id==2:
            fx.arc(muzzle,end,"violet",.031)
            fx.ray(muzzle,end,.045,"ice",.27)
            for a in range(1,5):
                if muzzle.distance_to(end)>float(a)*5.:
                    fx.ring(muzzle+vector*float(a)*5.,.462,"violet",.253+float(a)*.03,vector)
        else:
            fx.ray(muzzle,end,.024 if id==0 else .017,color,.093 if id==0 else .072)
            if id==1 and i<4:fx.ring(muzzle+vector*1.351,.238,"ember",.176,vector)
    for d in hits:
        if not is_instance_valid(d) or d.gone:continue
        var h=hits[d]
        var landed=zap(d,h[0],h[1],h[2],h[3],color,id)
        if landed:
            did_hit=true
            if id==4:resonance(d,h[0],h[1])
    if did_hit:
        connects+=1
        sfx("break" if hit_kill else ("critical" if hit_crit else "hit"),-3.56,randf_range(.96,1.056))
    elif last_blocked>.217:sfx("hit",-5.,.58)


func resonance(first,p,damage):
    var ignore=[first]
    for j in 3:
        var best=null
        var distance=10.22
        for d in foes:
            if d in ignore or d.gone or not d.active or d.shielded:continue
            var dist=p.distance_to(d.position)
            if dist>=distance or not trace(p,d.position).is_empty():continue
            distance=dist
            best=d
        if not best:return
        ignore.append(best)
        var q=best.eye_pos()
        var dir=(q-p).normalized()
        fx.arc(p,q,"lime",.063)
        fx.ray(p,q,.028,"cyan",.13)
        zap(best,q,damage*pow(.73,j+1),false,dir,"lime",4)
        p=q


func impact_wall(p,n,id,color):
    var size=[.084,.283,.197,.069,.104,.41][id]
    decals.append([p+n*.012,n,5.61,size])
    if decals.size()>48:decals.pop_front()
    fx.ring(p+n*.057,size*1.54,color,.183,n)
    fx.shine(p+n*.21,color,.956,2.37)
    impact_marks.append([p+n*.024,n,size,.61,color])
    if impact_marks.size()>18:impact_marks.pop_front()


func signal_ray(_a,_v,_length):
    pass


func gravity_step(dt):
    for i in range(impact_marks.size()-1,-1,-1):
        var mark=impact_marks[i]
        mark[3]-=dt
        if mark[3]<=0.:impact_marks.remove_at(i)
        else:fx.stamp("o",mark[4],mark[0],Vector3(mark[2],.045,mark[2])*minf(1.,mark[3]*3.),fx.oriented(mark[1]))
    for i in range(bombs.size()-1,-1,-1):
        var b=bombs[i]
        b.age+=dt
        var delta=b.age-b.fly
        var f=minf(1.,b.age/b.fly)
        var q=b.start.lerp(b.goal,f)
        if delta<0.:
            fx.ray(b.p,q,.206,"violet",.213)
            for d in foes:
                if not d.active or d.gone:continue
                var along=Geometry3D.get_closest_point_to_segment(d.position,b.p,q)
                if along.distance_to(d.position)<d.rad+.316:
                    b.fly=b.age
                    b.goal=q
                    break
        b.p=q
        var full=delta>=.0
        var r=.34+smoothstep(.0,.43,delta)*.62
        fx.stamp("s","eclipse",q,Vector3.ONE*r*1.48)
        fx.glint(q,r*2.29,"violet")
        for j in 3:
            var basis=Basis.from_euler(Vector3(b.age*3.4+2.1*j,b.age*4.7+j,b.age*1.9+j))
            fx.stamp("o","ice" if j==1 else "violet",q,Vector3(2.1,.38,2.1)*r,basis)
        if not full:continue
        b.tick-=dt
        if b.tick<=.0:
            b.tick=.126
            fx.ring(q,r*1.95,"violet",.286,Vector3(randf(),randf(),randf()).normalized())
        var explode=delta>.684
        var range_f=9.72 if special[5] else 7.31
        for d in foes:
            if not d.active or d.gone:continue
            var away=d.position-q
            var dist=maxf(.0,away.length()-d.rad)
            if dist>=range_f:continue
            if not trace(q-away.normalized()*.027,d.position).is_empty() and not trace(q+away.normalized()*.077,d.position).is_empty():continue
            var factor=1.-dist/range_f
            if not d.boss:
                d.knock-=away.normalized()*dt*97.*factor
                d.stagger=maxf(.074,d.stagger)
            if explode:
                hit_crit=false
                hit_kill=false
                var ok=zap(d,d.position,DeviceList.DMG[5]*b.power*(.43+.74*factor),false,away.normalized(),"violet",5)
                if ok:
                    orbital_hits+=1
                    if not b.recorded:
                        b.recorded=true
                        connects+=1
        if explode:
            fx.burst(q,2.42,"violet",true)
            fx.ring(q,range_f,"ice",.61)
            at_sound("core",q,1.81)
            pilot.shake=maxf(pilot.shake,clampf(.68-q.distance_to(pilot.position)*.022,.0,.68))
            bombs.remove_at(i)
    hazard_step(dt)


func breath(p,level):
    var from=trace(p,p-UP*28.).get("position",p-UP)
    waves.append([from+UP*.23,.42,false])
    sfx("wave",.0)
    if level>0:hazards.append([from,.813,level])


func barrage(center,level):
    for j in 4+level*2:
        var a=TAU*float(j)/float(3+level*2)+seconds
        var q=center+Vector3(cos(a),0.,sin(a))*(.0 if j==0 else 4.94+level*.42)
        var h=trace(q+UP*2.,q-UP*16.)
        if h and not site.lost(h.position):
            var delay=1.33+j*.142
            storms.append([h.position+UP*.132,delay,delay])
    sfx("warning",-3.,1.07)


func hazard_step(dt):
    for i in range(hazards.size()-1,-1,-1):
        hazards[i][1]-=dt
        if hazards[i][1]<=.0:
            waves.append([hazards[i][0]+UP*.23,.42,false])
            sfx("wave",-.32,.94)
            hazards.remove_at(i)


func storms_tick(dt):
    flotsam.advance(self,dt)
    for i in range(storms.size()-1,-1,-1):
        var event=storms[i]
        event[1]-=dt
        var p=event[0]
        if event[1]<=.0:
            fx.arc(p+UP*33.,p,"rose",.244)
            fx.ray(p+UP*24.,p,.151,"ice",.36)
            fx.burst(p,2.11,"tail")
            at_sound("shatter",p)
            if ((pilot.position-p)*FLAT).length()<2.47 and absf(pilot.position.y-p.y)<3.2:
                pilot.harm(25.,p)
            storms.remove_at(i)
        else:
            var f=event[1]/event[2]
            fx.stamp("o","tail",p,Vector3(5.12,.79,5.12))
            fx.stamp("o","ember",p,Vector3(f*5.05,.94,f*5.05))
            fx.segment(p,p+UP*9.,.028,"rose")
            fx.glint(p,.83,"tail")
