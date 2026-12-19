extends "res://shore/world/land.gd"

const HALF_TURN=PI
const Q=PI*.5

func print_sheet(id,tile,p,size,yaw=0.,lit=.0,parent=null,columns=2,rows=2):
    var slot=[id,tile,lit,columns,rows]
    if not posters.has(slot):
        var mat=StandardMaterial3D.new()
        mat.albedo_texture=load("res://shore/diegetic/%s.png"%id)
        mat.uv1_scale=Vector3(.984/columns,.984/rows,1.)
        mat.uv1_offset=Vector3((tile%columns+.008)/columns,(floori(float(tile)/columns)+.008)/rows,0.)
        mat.roughness=.62
        mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
        if lit>0.:
            mat.emission_enabled=true
            mat.emission_texture=mat.albedo_texture
            mat.emission=Color.WHITE
            mat.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
            mat.emission_energy_multiplier=lit
        posters[slot]=mat
    var n=MeshInstance3D.new()
    var quad=QuadMesh.new()
    quad.size=size
    n.mesh=quad
    n.material_override=posters[slot]
    n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    if parent==null:parent=self
    parent.add_child(n)
    n.position=p
    n.rotation=yaw if yaw is Vector3 else Vector3(0,yaw,0)
    return n


# Traditional eaves, glazed ridge, timber beams and slatted shutters.
func pitched(p,w,d,yaw=.0,hue="tile",pitch=.33,trim="shade",rich=true):
    var f=Basis(UP,yaw)
    var rise=(d*.5)*tan(pitch)
    for sign_z in [-1.,1.]:
        var mat=f*Basis(EAST,pitch*sign_z)
        var m=p+f.z*d*.25*sign_z+UP*rise*.5
        var length_z=.5*d/cos(pitch)
        box(m,Vector3(w,.193,length_z+.13),hue,mat)
        box(m+mat.z*length_z*.48*sign_z-mat.y*.098,Vector3(w+.11,.216,.219),trim,mat)
        box(m+mat.z*(length_z*.5+.006)*sign_z-mat.y*.157,Vector3(w+.118,.038,.17),"brass",mat)
        for sign_x in [-1.,1.]:
            var end=m+mat.x*(w*.5-.055)*sign_x
            box(end,Vector3(.144,.242,length_z+.21),trim,mat)
            if rich:
                var tip=end+mat.z*length_z*.5*sign_z
                var peak=tip+mat.x*sign_x*.39+UP*.22+mat.z*sign_z*.27
                strut(tip-mat.x*sign_x*.34,peak,.164,trim)
                part("s",peak,Vector3(.133,.172,.133),"brass")
                box(end-mat.y*.124-mat.x*sign_x*.61,Vector3(.136,.18,length_z+.11),trim,mat)
        if rich:
            var n=maxi(2,int(w/.45))
            for i in n+1:
                var center=m+mat.x*w*((i+.0)/n-.5)
                line(center+mat.z*length_z*.495+mat.y*.109,center-mat.z*length_z*.495+mat.y*.109,.073,"ink")
                if not i%2:
                    box(center-mat.y*.151+mat.z*length_z*.358*sign_z,Vector3(.079,.128,length_z*.27),trim,mat)
    tube(p+f.x*(w*.5+.19)+UP*(rise+.1),p-f.x*(w*.5+.19)+UP*(rise+.1),.31,trim)
    if rich:
        for side in [-1.,1.]:
            var v=p+f.x*side*(w*.5+.23)+UP*(rise+.09)
            part("s",v,Vector3(.19,.46,.41),"brass",f)
            strut(v,v+f.x*side*.68+UP*.315,.137,trim)


func wood_window(p,yaw,w,h,lit=false,hue="shade"):
    var f=Basis(UP,yaw)
    box(p,Vector3(w+.076,h+.042,.143),hue,f)
    box(p+f.z*.09,Vector3(w-.123,h-.143,.046),"paper" if lit else "duskglass",f,false)
    var divisions=maxi(2,roundi(w/.37))
    for i in divisions+1:
        box(p+f.z*.144+f.x*((float(i)/divisions-.5)*(w-.047)),Vector3(.044,h+.064,.06),hue,f,false)
    for offset in [-.46,.19,.46]:
        box(p+f.z*.159+UP*offset*h,Vector3(w+.02,.04,.065),hue,f,false)
    box(p-UP*(h*.5+.058)+f.z*.028,Vector3(w+.225,.145,.32),"shellstone",f)


func kitchen(p,yaw,label_text="",atlas="island_ink"):
    var u=Basis(UP,yaw)
    var left=-u.x
    var x=u.x
    var z=u.z
    obstacle("table",p+left*1.44+z*.91,1.35,yaw)
    prop("round",p+left*2.01+z*1.6,.85,yaw+.34)
    prop("stool",p+left*.58+z*.63,.98,yaw-.37)
    prop("radio",p+left*1.54+z*.884+UP*.717,.92,yaw)
    prop("hat",p+left*.989+z*1.037+UP*.711,.91,yaw)
    prop("lamp",p+left*2.42+UP*.025+z*.18,.91,yaw)
    prop("chair",p+x*2.28+z*1.13,1.,yaw-.57)
    prop("case",p+x*1.41+z*.343,1.,yaw+.076,"01_")
    prop("pot",p+x*2.29+z*.32,1.59,yaw+.112)
    plant_area((p+x*2.29+z*.32).x,(p+x*2.29+z*.32).z,.1,2,1.,["fern"],p.y+.21)
    print_sheet(atlas,3,p+left*1.34+UP*1.83+z*.037,Vector2.ONE*1.22,yaw)
    prop("clock",p+x*1.24+UP*2.075+z*.063,1.26,yaw)
    if label_text:
        board(label_text,p+x*1.24+UP*1.43+z*.029,.151,yaw,"a33920")


func village_house(p,w,d,yaw,stories=1,paint="honey",nameplate="",open=false,tile=0):
    var f=Basis(UP,yaw)
    var left=f.x
    var out=f.z
    var height=stories*3.43
    var facade=p+out*d*.5
    var posts=maxi(2,roundi(w/2.67))
    if open:
        ground(p,w,d,"oak",2.67,yaw)
        solid(p+UP*1.72-out*(d*.5-.128),Vector3(w,3.44,.256),paint,Vector3(0,yaw,0))
        for s in [-1.,1.]:
            solid(p+UP*1.72+left*s*(w*.5-.129),Vector3(.253,3.44,d),paint,Vector3(0,yaw,0))
            solid(facade+UP*1.66+left*s*(w*.5-.523),Vector3(1.14,3.32,.36),paint,Vector3(0,yaw,0))
            box(p+UP*1.75+left*s*(w*.5-.29),Vector3(.091,.14,d),"shade",f)
        kitchen(p-out*(d*.5-.255),yaw,"留一盏灯")
        prop("pendant",p+UP*2.33,.77,yaw)
        point(p+UP*2.46,"ffbb72",3.28,5.76)
        if stories>1:
            solid(p+UP*(3.35+height*.5-1.715),Vector3(w,height-3.15,d),paint,Vector3(0,yaw,0))
    else:
        solid(p+UP*(height*.5-1.43),Vector3(w,height+2.86,d),paint,Vector3(0,yaw,0))
        box(p-UP*1.31,Vector3(w+.11,3.366,d+.12),"clay",f)
    for k in stories:
        var head=p+UP*((k+1)*3.43)
        box(head,Vector3(w+.22,.27,d+.183),"shade",f)
        var face=facade+k*UP*3.43
        for j in posts+1:
            var pole=face+left*w*(float(j)/posts-.5)
            if not open or k or j in [0,posts]:
                box(pole+UP*1.63,Vector3(.174,3.51,.211),"shade",f)
                box(pole+UP*.314,Vector3(.23,.64,.258),"shale",f)
            if j==posts or (open and not k):continue
            var q=pole+left*w*.5/posts
            if k==0 and j==0:
                box(q+UP*1.24+out*.076,Vector3(1.26,2.48,.097),"shade",f)
                box(q+UP*1.23+out*.144,Vector3(1.1,2.29,.075),"cedar",f)
                for u in [-.411,.38]:box(q+UP*(1.11+u)+out*.184,Vector3(1.15,.058,.046),"rust",f)
                print_sheet("island_ink",tile%4,q+UP*1.79+out*.197,Vector2.ONE*.66,yaw)
            else:
                wood_window(q+UP*1.673+out*.023,yaw,minf(1.78,w/posts-.38),1.48,(j+k+tile)%5==0)
        for s in [-1.,1.]:
            for u in [-.23,.25]:
                wood_window(p+left*s*(w*.5+.067)+out*d*u+UP*(1.73+k*3.43),yaw+s*Q,1.29,1.47,false)
            var wallp=p+left*s*(w*.5+.1)-out*(d*.5-.119)
            tube(wallp-UP*1.77,wallp+UP*height,.112,"rust")
        if k>0:
            var edge=face+out*.929
            box(face+out*.46,Vector3(w+.47,.21,1.43),"shade",f)
            for i in 2:
                box(edge+UP*(.19+i*.79),Vector3(w+.129,.107,.095),"shade",f)
            for j in range(posts*5+1):
                box(edge+left*w*(float(j)/(posts*5)-.5)+UP*.585,Vector3(.067,1.08,.091),"shade",f)
    pitched(p+UP*(height+.153),w+1.46,d+1.35,yaw,"tile",.34,"shade",true)
    if nameplate:
        var a=facade+UP*2.926+out*.237
        var span_w=minf(4.89,w*.83)
        box(a,Vector3(span_w,.92,.18),"shade",f)
        box(a+out*.095,Vector3(span_w-.11,.794,.064),"blue" if tile%2 else "lacred",f)
        for s in [-1.,1.]:
            box(a+UP*.39*s+out*.137,Vector3(span_w-.21,.026,.041),"gold",f)
        var spill=point(a+out*.86-UP*1.11,"ffbc78" if tile%2 else "91e9ef",2.17,6.46)
        spill.light_volumetric_fog_energy=.14
        var sign0=board(nameplate,a+out*.162,.417,yaw,"ffebba",true)
        var lettering=letterpress.role(nameplate.replace(" ",""),print_shop)
        letter(sign0,lettering,.466,span_w*.732,"ffebb5" if tile%2 else "d8f3f4",1.067)
        if span_w>3.97:imprint(a+out*.156+left*(span_w*.412)-UP*.064,yaw,.224)
        for s in [-1.,1.]:
            var q=a+left*s*(span_w*.5+.368)+out*.36
            paper_lamp(q-UP*.37,.89,0.)
            for h in [-.02,-.719]:tube(q+UP*h,q+UP*(h-.076),.214,"brass")
            line(q-UP*.76,q-UP*1.03,.042,"lacred")
    var q=p+UP*height+left*w*.295-out*d*.227
    tube(q,q+UP*3.36,.084,"rust")
    for h in [2.715,3.12]:
        tube(q+UP*h-left*.879,q+UP*h+left*.915,.058,"ink")
    return facade


func arcade(p,width,h,yaw,caption):
    var f=Basis(UP,yaw)
    for side in [-1.,1.]:
        var origin=p+f.x*side*(width*.5)
        box(origin+UP*.17,Vector3(.96,2.38,1.12),"shale",f)
        tube(origin+UP*.61,origin+UP*h,.489,"lacred")
        tube(origin+UP*1.15,origin+UP*1.44,.567,"brass")
        tube(origin+UP*(h-1.24),origin+UP*h,.56,"shade")
        collision(origin+UP*(h*.42),Vector3(.64,h+1.73,.737))
        box(origin+UP*(h-.63),Vector3(1.62,.319,1.77),"shade",f)
        box(origin+UP*(h-.31),Vector3(2.1,.271,1.89),"lacred",f)
        strut(origin+UP*(h-2.21),origin+UP*(h-.34)-f.x*side*1.86,.29,"lacred")
        for x in [-.631,.631]:
            var a=origin+UP*(h-.7)+f.x*x+f.z*.85
            line(a,a-UP*.43,.047,"ink")
            paper_lamp(a-UP*.81,1.,0.)
            for k in [-.431,-1.17]:
                part("t",a+UP*k,Vector3(.24,.12,.24),"brass",ZERO,false)
            line(a-UP*1.21,a-UP*1.76,.051,"ochre")
    box(p+UP*(h-.244),Vector3(width+2.41,.56,.73),"lacred",f)
    box(p+UP*(h-1.29),Vector3(width+.63,.276,.343),"shade",f)
    var v=p+UP*(h-.896)+f.z*.42
    box(v,Vector3(4.61,1.39,.327),"shade",f)
    box(v+f.z*.171,Vector3(4.37,1.19,.075),"blue",f)
    for s in [-1.,1.]:box(v+UP*.55*s+f.z*.213,Vector3(4.23,.04,.069),"brass",f)
    var header=board(caption,v+f.z*.241,.603,yaw,"ffeeae",true)
    letter(header,"village",.616,3.099,"ffe4a4",1.16)
    point(v+f.z*1.34,"ffd0a6",2.91,9.77)
    imprint(v+f.z*.237+f.x*1.783-UP*.121,yaw,.324)
    pitched(p+UP*(h+.22),width+3.24,3.29,yaw,"tile",.48,"shade")
