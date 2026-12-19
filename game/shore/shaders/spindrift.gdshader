shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D haze:repeat_enable,filter_linear_mipmap;
uniform float intensity=.25;
uniform float pace=.24;
void fragment(){
    vec2 p=UV;
    float t=TIME*pace;
    float a=texture(haze,p*vec2(.97,1.14)-vec2(t,.0)).x;
    float b=texture(haze,p*vec2(.61,1.9)-vec2(t*.361,.03)).y;
    float c=texture(haze,p*vec2(1.6,4.19)-vec2(t*.82,b*.179)).b;
    float v=smoothstep(.22,.74,a*.36+b*.41+c*.31);
    float k=1.-smoothstep(.083,.556,length(UV-.5));
    ALBEDO=mix(vec3(.17,.35,.71),vec3(.9,.94,1.),c);
    ALPHA=v*k*intensity;
}
