shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform vec3 imprint:source_color=vec3(.043,.147,.214);
void fragment(){
    vec2 p=UV-.5;
    p.x*=1.+.21*smoothstep(.0,.22,p.y);
    float mask=1.-smoothstep(.35,.485,length(p*vec2(1.07,.899)));
    float tread=mix(.59,1.,smoothstep(.0,.69,sin((p.y-abs(p.x*.18))*53.)));
    float notch=smoothstep(.024,.096,abs(p.y-.134));
    ALBEDO=imprint;
    ALPHA=mask*tread*notch*.74;
}
