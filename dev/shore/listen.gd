extends SceneTree
# Record a fixed control signal through the engine's real mixer. This is not a
# replacement soundtrack. The frame-domain ramps are used by the verification.
const Stage=preload("res://shore/audio/seasound.gd")
var stage
const DETAILS=["petrel_wake","petrel_catch","petrel_return","petrel_play","petrel_edge0","petrel_edge1","petrel_edge2","petrel_edge3","petrel_hit","engine_hull","engine_spray","seabird_choir"]
var tick=0

func _initialize():
    stage=Stage.new()
    root.add_child(stage)


func _process(dt):
    if tick==0:stage.init({"music":.91,"voices":1.,"fx":.0,"master":1.})
    tick+=1
    if tick<=540:
        stage.audio_test=1. if tick>156 and tick<=360 else .0
        stage.update(dt,"play",null)
    elif tick<1980:
        stage.config.music=.0
        stage.config.fx=.91
        stage.update(dt,"play",null)
        if tick%75==0 and tick>=600:
            var i=int((tick-600)/75)
            if i<6:stage.one("far_%d"%i)
            elif i<6+DETAILS.size():stage.one(DETAILS[i-6])
            if i<6+DETAILS.size():print("MIX CUE ",i," frame=",tick)
    elif tick<3420:
        var span=tick-1980
        var ix=floori(span/480.)
        if span%480==0:
            stage.config.music=.85
            stage.config.fx=.65
            stage.config.mix=ix
            stage.audio_test=.64
            stage.apply()
            print("PRESET ",ix," compressor=",AudioServer.is_bus_effect_enabled(0,stage.night_index))
        if span%480==120:
            stage.voice("b04")
            print("VOICE ",ix," frame=",tick)
        stage.update(dt,"play",null)
        if span%480==185:
            print("ENVELOPE ",ix," p=",stage.duck," gain=",stage.decks[stage.live][0].volume_db)
    if tick%60==0:
        print("MEASURE frame=",tick," response=",stage.drum_gain," volume=",stage.decks[stage.live][0].volume_db)
    if tick==3426:stage.release()
    if tick==3446:
        print("LISTEN DONE")
        return true
    return false
