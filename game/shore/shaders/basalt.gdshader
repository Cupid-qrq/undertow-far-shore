shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone : repeat_enable, filter_linear_mipmap;
uniform sampler2D breaks : repeat_enable, filter_linear_mipmap;
uniform bool curtain=false;
uniform float gain=2.67;
varying vec2 map;
varying float phase;
void vertex() {
    vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    map=curtain?vec2(UV.x*12.,wp.y*1.51):wp.xz;
    phase=TIME;
    if(!curtain) {
        VERTEX.y+=.21*sin(map.x*.74+map.y*.31+TIME*1.13)+.153*cos(map.x*.68-map.y*.961+TIME*.771);
    }
}
void fragment() {
    vec2 dir=curtain?vec2(.0,phase*5.671):vec2(phase*.31,-phase*.31);
    vec2 uv=map+dir;
    vec3 a=texture(breaks,uv*.041+vec2(.011,-.006)*phase).rgb;
    vec3 b=texture(breaks,uv*.119+a.rg*.16-vec2(.019,.0)*phase).rgb;
    vec2 warp=uv+(a.rg-.5)*2.93+(b.gb-.5)*.531;
    vec3 lava=texture(stone,warp*.211).rgb;
    vec3 puff=texture(breaks,warp*.25).rgb;
    float k=(a.x*.61+b.y*.294+puff.z*.17);
    float fissure=smoothstep(.25,.07,abs(b.g-.526))*smoothstep(.43,.618,puff.r);
    float glow=smoothstep(.337,.694,k+fissure*.17);
    if(curtain)glow=clamp(.316+glow+.24*sin(warp.x*7.14),.0,1.);
    vec3 c=mix(vec3(.031,.001,.0003),vec3(.94,.087,.0017),smoothstep(.19,.659,glow));
    c=mix(c,vec3(1.,.59,.058),smoothstep(.584,1.,glow));
    vec3 rough=vec3(.021,.014,.018)+lava*.076;
    ALBEDO=mix(rough,c,glow);
    EMISSION=glow*(1.+.081*cos(phase*2.+k*5.))*c*gain;
    ROUGHNESS=.65-.26*glow;
    METALLIC=.1;
}
