shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform vec3 hue:source_color=vec3(.16,.92,1.);
uniform float phase=0.;
uniform float amount=1.;
uniform float direction=1.;
varying vec3 p;
void vertex(){
    p=VERTEX;
}
void fragment(){
    float f=clamp(abs(dot(NORMAL,VIEW)),.0,1.);
    float rim=pow(1.-f,2.48);
    vec3 cell=normalize(p);
    float t=phase*direction;
    float y=cell.y;
    float angle=atan(cell.x+.0001,cell.z);
    float pole=1.-smoothstep(.61,.973,abs(y));
    float crest=.097*sin(6.*angle+t*3.1)*pole;
    float wave=(y-crest)*17.+t*6.2;
    float strand=pow(clamp(1.-abs(sin(wave)),.0,1.),7.);
    float lines=pow(max(.0,cos(12.*angle+phase*3.7+.58*sin(wave*.71))),54.)*pole;
    float pulse=smoothstep(.47,.89,sin(phase*3.1-7.*y));
    float foot=1.-smoothstep(.0,.083,abs(y));
    float wire=.7*strand+.13*lines;
    ALBEDO=hue*1.16;
    ALPHA=amount*(.009+.33*rim+.81*foot+wire*(.117+.56*rim+.104*pulse));
}
