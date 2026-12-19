extends Node
var index=0

func setup(h):
    index=int(h.extra)

func cut(h,n):
    var s=h.scene
    s.station(index)
    if n>=22:s.moor(index)
    else:
        var d=s.LENGTHS[index]*.34
        s.move_chart(index,s.center_at(index,d),d,.0,34.,.1)

func step(_h,_n,_t):
    pass
