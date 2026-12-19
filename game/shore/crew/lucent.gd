extends "res://shore/crew/machine.gd"

# The twelve-lobed bell focuses light in planes, leaving a vertical escape.
# It shares the base machine life cycle and phase thresholds.
var curtain_cd=.0
var cadence_id=0


func make_form():
    var node=preload("res://shore/world/bloom.gd").new()
    add_child(node)
    node.build(run.kit,run.site.foundry())
    form=node


func setup(world,seq,role,p,strength=1.):
    super(world,seq,role,p,strength)
    title="冥灯"
    core_size=1.25
    rad=4.61
    veil.scale=Vector3.ONE*15.21
    reward=5810
    cooldown=1.49


func execute():
    kick=1.
    var q=eye_pos()
    run.fx.shine(q,"rose",4.1,7.)
    var k=posmod(sequence+phase*2,4)
    var direction=(lock-q).normalized()
    match k:
        0:
            for i in 13:
                var r=TAU*i/13.
                var u=basis.x*cos(r)+basis.y*sin(r)
                var origin0=q+u*5.47
                run.launch(origin0,(lock+u*2.3-origin0).normalized(),13.11+phase,11.3,"rose",.247)
                run.fx.ring(origin0,1.16,"violet",.36,face_dir)
            run.launch(q,direction,18.72,17.91,"lime",.367)
        1,3:
            run.curtains.append([q,0.,lock.y,phase])
            run.sfx("wave",.46,.713)
            fan(3+phase*2,.127,13.,12.5,"violet")
        _:
            for i in range(-3,4):
                for j in [-1.,1.]:
                    var a=q+basis.x*float(i)*1.38+basis.y*j*.881
                    var v=lock+basis.x*float(i)*2.16+basis.y*j*.676
                    run.launch(a,(v-a).normalized(),15.+phase*2.,10.6,"ice",.218)
            run.sfx("warning",.2,1.36)
