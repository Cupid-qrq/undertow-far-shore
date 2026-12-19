extends SceneTree

func _initialize():
    var c=preload("res://shore/world/collection.gd").new()
    for key in c.NAMES:
        if OS.get_cmdline_user_args().size() and key not in OS.get_cmdline_user_args():continue
        var parts=c.fetch(key)
        print(">>> ",key, "  ", c.bounds(parts).size.snappedf(.01))
        var i=0
        for p in parts:
            var mat=[]
            for j in p[0].get_surface_count():
                var mat_s=p[0].surface_get_material(j)
                mat.append(mat_s.resource_name if mat_s is StandardMaterial3D else "LEAF")
            print(i," ",p[2]," ",p[3].size.snappedf(.01)," ",mat)
            i+=1
    quit()
