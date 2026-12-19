extends "res://shore/world/chart.gd"

const HEADLAND=preload("res://shore/shaders/headland.gdshader")
var terrain
var terrain_mat
var clusters=[]
var hydrography=[]

func terrain_material(maps,settings={}):
    palette(maps)
    var mat=ShaderMaterial.new()
    mat.shader=HEADLAND
    for i in maps.size():
        var k=["beach","coral","earth","path"][i]
        mat.set_shader_parameter(k,kit.atlases[maps[i]][0])
        mat.set_shader_parameter(k+"_n",kit.atlases[maps[i]][1])
        mat.set_shader_parameter(k+"_scale",Materials.SCANS[maps[i]][0])
    mat.set_shader_parameter("field",kit.noise)
    for k in settings:mat.set_shader_parameter(k,settings[k])
    terrain_mat=mat
    return mat


func height_at(_x,_z):
    return .0


func sample(x,z):
    return Vector3(x,height_at(x,z),z)


func blend_at(_p):
    return Color(.0,.0,.0,1.)


func plot(a,b,steps,collision_on=true):
    var step=(b-a)/Vector2(steps)
    var verts=PackedVector3Array()
    var weights=PackedColorArray()
    var coords=PackedVector2Array()
    var indices=PackedInt32Array()
    for j in steps.y+1:
        var z=a.y+step.y*j
        for i in steps.x+1:
            var x=a.x+step.x*i
            var p=sample(x,z)
            verts.append(p)
            weights.append(blend_at(p))
            coords.append(Vector2(x,z)*.25)
            if i>0 and j>0:
                var q=verts.size()-1
                var m=q-1-steps.x
                indices.append_array([m-1,m,q,q,q-1,m-1])
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=verts
    arrays[Mesh.ARRAY_TEX_UV]=coords
    arrays[Mesh.ARRAY_COLOR]=weights
    arrays[Mesh.ARRAY_INDEX]=indices
    var st=SurfaceTool.new()
    st.create_from_arrays(arrays)
    st.set_smooth_group(0)
    st.generate_normals()
    st.generate_tangents()
    terrain=MeshInstance3D.new()
    terrain.mesh=st.commit()
    terrain.material_override=terrain_mat
    add_child(terrain)
    if collision_on:
        contour_tile(verts,steps+Vector2i.ONE,Rect2(a,b-a))
        var c=CollisionShape3D.new()
        c.shape=terrain.mesh.create_trimesh_shape()
        if not static_body:
            static_body=StaticBody3D.new()
            add_child(static_body)
        static_body.add_child(c)
    return terrain


# Reuse the original survey samples instead of tracing the level again from above.
func contour_tile(vertices,dimensions,boundary):
    var count=dimensions.x
    var data=Image.create(count,dimensions.y,false,Image.FORMAT_RGBA8)
    var low=Color("163741") if sector==4 else Color("17393c")
    var high=Color("4b777f") if sector==4 else Color("3b6862")
    var shore=Color("67928d")
    for j in dimensions.y:
        for i in count:
            var q=j*count+i
            var h=vertices[q].y
            var slope=vertices[q-maxi(0,mini(1,i))].y-h+vertices[q-(count if j>0 else 0)].y-h
            var d=clampf(.19+h*.039+slope*.163,.0,1.)
            var color=low.lerp(high,d)
            if sector==0 and h<.1:
                if h<-.18:color.a=.0
                else:color=shore
            elif fposmod(h+.11,1.94)<.142:
                color=color.lerp(shore,.41)
            data.set_pixel(i,j,color)
    hydrography.append([boundary,ImageTexture.create_from_image(data)])


func plant_area(x,z,r,n,sz=1.,species=["fern","shrub","gold","weed","weed","daisy"],floor_height=INF):
    var factor=[.46,.75,1.][detail]
    for i in n:
        var a=Vector2.from_angle(rand(0.,TAU))*sqrt(rand())*r
        var p=sample(x+a.x,z+a.y)
        if floor_height<INF:p.y=floor_height
        var kind=choose(species)
        var sc=rand(.67,1.58)*sz
        var rot=rand(-PI,PI)
        var idx=rng.randi()%4
        if i<n*factor:
            prop(kind,p-UP*.032,sc,rot,idx,kind=="fern",null,.83)


func cliff_tree(x,z,size=1.,yaw=.0,block=false):
    var p=sample(x,z)-UP*.31
    prop("tree",p,size,yaw,-1,true,null,.72)
    if block:collision(p+UP*size,Vector3(.44,2.3,.44)*size)
    plant_area(x,z,1.72*size,13,1.26)


func lantern_tower(p,h=39.,mat="plaster",trim="red",with_beam=true):
    var yaw=0.
    var scale_factor=h/39.
    var t=at(self,p)
    t.scale=Vector3.ONE*scale_factor
    var under=p-UP*4.2
    var sections=[[.0,5.,10.3,9.47,"dark"],[5.,8.7,9.56,8.21,trim],[8.7,21.,8.03,6.,mat],[21.,25.,6.11,5.73,trim],[25.,35.3,5.75,4.85,mat],[35.3,37.8,4.9,6.37,"dark"]]
    for seg in sections:
        var g=CylinderMesh.new()
        g.height=seg[1]-seg[0]
        g.bottom_radius=seg[2]*.5
        g.top_radius=seg[3]*.5
        g.radial_segments=52
        g.rings=2
        var n=MeshInstance3D.new()
        n.mesh=g
        n.material_override=kit.palette[seg[4]]
        t.add_child(n)
        n.position=UP*(seg[1]+seg[0])*.5
        tube(UP*seg[0],UP*(seg[0]+.164),seg[2]+.183,"ink",t,true,"disc")
    for i in 14:
        var u=Basis(UP,i*TAU/14.)
        var radial=u.z
        var normal=u.x
        if i%2==0:
            tube(radial*4.64+UP*4.8,radial*2.42+UP*35.2,.106,"iron",t)
            for j in 6:
                var hgt=6.+j*5.25
                var r=4.65-(hgt-4.8)*.075
                box(radial*r+UP*hgt,Vector3(.26,.12,.22),"brass",u,true,t)
        else:
            for j in 3:
                var ht=12.+j*8.38
                var d=[3.83,3.14,2.81][j]
                var base=radial*d+UP*ht
                bevel(base,Vector3(.96,2.08,.37),"iron",u,true,t)
                box(base+radial*.21,Vector3(.69,1.74,.042),"duskglass",u,true,t)
                if (i+j)%4==1:box(base+radial*.25,Vector3(.33,1.2,.06),"match",u,false,t)
        var c=radial*3.82
        tube(c+UP*37.8,c+UP*39.2,.089,"iron",t)
        var adj=Basis(UP,(i+1)*TAU/14.).z*3.82
        for offset in [38.36,39.16]:
            line(c+UP*offset,adj+UP*offset,.083,"iron",t)
        box(radial*2.35+UP*40.25,Vector3(.118,4.7,.19),"ink",u,true,t)
        strut(radial*2.39+UP*35.3,radial*3.85+UP*37.86,.19,"iron",t)
    tube(UP*37.65,UP*37.97,8.15,"ink",t,true,"disc")
    tube(UP*37.89,UP*38.1,8.29,trim,t,true,"disc")
    tube(UP*38.12,UP*38.6,5.43,"ink",t,true,"disc")
    tube(UP*38.67,UP*41.89,3.34,"whitehot",t,false,"disc")
    for j in 9:
        tube(UP*(38.68+j*.4),UP*(38.73+j*.4),4.22,"match",t,false,"disc")
    tube(UP*42.,UP*42.34,5.84,"iron",t,true,"disc")
    part("taper",UP*43.28,Vector3(6.3,2.08,6.3),trim,ZERO,true,t)
    tube(UP*44.1,UP*44.51,2.38,"ink",t)
    tube(UP*44.41,UP*51.,.17,"iron",t)
    tube(UP*49.15,UP*49.71,.48,"tail",t)
    cable(UP*48.54,UP*37.96+EAST*3.41,.31,.039,"wire",t)
    cable(UP*48.54,UP*37.96+WEST*3.41,.31,.039,"wire",t)
    for sign_x in [-1.,1.]:
        line(UP*49.3,UP*49.3+EAST*sign_x*1.98,.148,"iron",t)
    point(UP*40.1,"ffc887",13.2,13.,t)
    if with_beam:
        var beams=at(t,UP*40.1)
        dynamics.append([beams,UP*.49])
        for i in [-1,1]:
            shaft(beams,ZERO,EAST*i*95.,6.54,1.28,Color(1.,.68,.27,.32))
    return t


func shaft(parent,a,b,r,small,color):
    var beam=MeshInstance3D.new()
    parent.add_child(beam)
    var up=(a-b).normalized()
    var side=up.cross(EAST if abs(up.x)<.91 else NORTH).normalized()
    var cyl=CylinderMesh.new()
    cyl.top_radius=small
    cyl.bottom_radius=r
    cyl.height=a.distance_to(b)
    cyl.cap_top=false
    cyl.cap_bottom=false
    cyl.radial_segments=32
    beam.mesh=cyl
    beam.position=a.lerp(b,.5)
    beam.basis=Basis(side,up,side.cross(up))
    beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var m=ShaderMaterial.new()
    m.shader=preload("res://shore/shaders/beacon.gdshader")
    for k in ["reach","radius","source_radius","tint"]:
        m.set_shader_parameter(k,{"reach":cyl.height,"radius":r,"source_radius":small,"tint":color}[k])
    beam.material_override=m
    return beam


const Bio=preload("res://shore/world/scree.gd")

func mountain_shapes(rock_tint="80939c",green="697342",freeze=1200.):
    for i in 5:
        var key="butte"+str(i)
        if not kit.shapes.has(key):kit.shapes[key]=Bio.column(129814+i*439)
    Bio.ridge_mat(kit,"rocky"+str(sector),rock_tint,green,freeze)


func peak(p,h,r,variant=0,cast=false):
    var id="rocky"+str(sector)
    var n=variant%5
    var yaw=rand(-PI,PI)
    part("butte"+str(n),p,Vector3(r,h,r*rand(.7,1.23)),id,Vector3(.0,yaw,.0),cast)
    for i in 3:
        var q=Vector3(rand(-r,r),0.,rand(-r,r))
        var z=rand(.32,.86)
        part("butte"+str((n+i+1)%5),p+q,Vector3(r*.7,h*z,r*.61),id,Vector3(.0,rand(-PI,PI),.0),cast)


func meadow(x,z,r,density=3.,sc=1.,mat="reed",floor_height=INF):
    var n=int(PI*r*r*density)
    for i in n:
        var a=Vector2.from_angle(rand(0.,TAU))*sqrt(rand())*r
        var p=sample(x+a.x,z+a.y)
        if floor_height<INF:p.y=floor_height
        var w=rand(.62,1.23)*sc
        var h=w*rand(.71,1.51)
        var rot=rand(.0,TAU)
        if p.y<.23 or i>=n*[.31,.79,1.][detail]:continue
        part("tuft",p-UP*.015,Vector3(w,h,w),mat,Vector3(0.,rot,.0),false)


func festival(a,b,num,sag=1.,size=1.,lanterns=false):
    cable(a,b,sag,.032,"wire")
    var cross=(a-b).normalized()
    var front=cross.cross(UP).normalized()
    var basis=Basis(cross,front.cross(cross),front)
    for i in num:
        var t=(i+.5)/num
        var p=a.lerp(b,t)-UP*sag*(4.*t*(1.-t))
        if lanterns:
            paper_lamp(p-UP*.312*size,.78*size,1 if i%3 else 0)
        else:
            var phase=rand(-.52,-.16)
            var tilt=basis*Basis(EAST,phase)
            var shade=choose(["red","stripe","paint","cedar","red","sun"])
            var d=rand(.36,.76)*size
            part("b",p-tilt.y*d*.49,Vector3(.289*size,d,.011),shade,tilt,false)
