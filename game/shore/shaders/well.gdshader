shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D cloud:repeat_enable;
uniform vec3 hue:source_color=vec3(.44,.97,1.);
uniform float power=.071;
uniform float seed=0.;
varying vec3 world_position;
void vertex(){
    world_position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec2 q=UV;
    float t=TIME*.043;
    float h=texture(cloud,vec2(q.x*2.097+seed+t,q.y*.077+t)).g;
    float w=texture(cloud,vec2(q.x*8.71-t*1.09+seed,q.y*.194+t*.137)).r;
    float pattern=smoothstep(.21,.821,h*.611+w*.541);
    float rise=smoothstep(.21,28.,world_position.y);
    ALBEDO=hue;
    ALPHA=pattern*rise*power*smoothstep(.0,.241,q.x)*smoothstep(.0,.271,1.-q.x)*smoothstep(.0,5.,-VERTEX.z);
}
