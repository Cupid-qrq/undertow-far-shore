shader_type spatial;
render_mode cull_disabled, diffuse_burley,specular_schlick_ggx;
uniform float age=0.;
uniform sampler2D broad:filter_linear_mipmap,repeat_enable;
uniform vec3 hem:source_color=vec3(.22,.89,.67);
uniform vec3 dye:source_color=vec3(.023,.26,.16);
uniform float lean=1.;
varying float phase;
void vertex(){
    phase=INSTANCE_CUSTOM.x;
    float t=UV.y;
    float wind=age*.856+INSTANCE_CUSTOM.x*14.27+MODEL_MATRIX[3].x*.03;
    float a=sin(wind+t*5.71)*.619+cos(t*6.11-wind)*.832;
    VERTEX.x+=t*(a+INSTANCE_CUSTOM.z-.5)*lean;
    VERTEX.z+=t*(.317+sin(t*8.12+wind*1.41)*.64)*lean;
    VERTEX.y+=cos(wind-UV.y*7.)*t*.26;
}
void fragment(){
    if(length(VERTEX)<1.74)discard;
    vec3 noise=texture(broad,vec2(UV.x*.68,UV.y*3.11+phase)).rgb;
    float edge=smoothstep(.27,.52,abs(UV.x-.5));
    float mid=1.-smoothstep(.016,.057,abs(UV.x-.5));
    float veins=pow(max(0.,sin(UV.y*159.-abs(UV.x-.5)*10.+noise.r*3.)),5.);
    vec3 color=mix(dye,hem,clamp(UV.y*.379+edge*.4+mid*.26+phase*.146+noise.b*.17,.0,1.));
    ALBEDO=color*(.68+veins*.12+noise.g*.41);
    BACKLIGHT=color*.43;
    EMISSION=color*(.144+.26*edge+.17*veins);
    ROUGHNESS=.573;
    METALLIC=.08;
}
