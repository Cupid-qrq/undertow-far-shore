shader_type spatial;
render_mode blend_mix,cull_disabled,depth_draw_never,unshaded;
uniform sampler2D spray:repeat_enable,filter_linear_mipmap;
uniform vec3 foam:source_color=vec3(.68,.93,.98);
uniform float speed=1.;
uniform float haze=.838;
uniform float turbulence=.37;
uniform float height=9.;
uniform float mouth=4.;
uniform float foot=.0;
varying float flow;
varying vec3 world;
void vertex(){
    vec2 q=UV;
    float t=q.y;
    vec3 p=VERTEX;
    vec3 pos=(MODEL_MATRIX*vec4(p,1.)).xyz;
    float seed=pos.x*.53+pos.z*.24;
    p.x+=sin(t*12.+TIME+seed)*.128*turbulence;
    p.x*=1.+t*t*foot;
    p.z+=turbulence*(.177*t*t+(.43+.46*t)*.29*sin(seed*8.+TIME*2.1+t*7.));
    p.z+=t*t*.47;
    flow=seed;
    VERTEX=p;
    world=pos;
}
void fragment(){
    float t=TIME*speed;
    float x=UV.x;
    float h=UV.y;
    float z=sqrt(max(h+.075,.001))*height;
    float band=mouth*x*.34;
    vec2 a=vec2(band,z*.117-t*.61);
    vec3 n=texture(spray,a).rgb;
    vec3 n1=texture(spray,a*vec2(.45,1.94)+vec2(.01,-t*.52)).rgb;
    vec3 n2=texture(spray,vec2(band*2.1,z*.1-t*.81+n.x*.11)).rgb;
    float plumes=smoothstep(.37,.84,n2.g*.46+n1.b*.39+n.r*.274);
    float air=clamp(.32+n.z*.58+n2.x*.12+smoothstep(.5,1.,h)*.16,.0,1.);
    float lip=smoothstep(.0,.054,h);
    float side=smoothstep(.0,.19,min(x,1.-x)+.084*(n2.x-.34));
    float mist=smoothstep(.82,1.,h);
    ALBEDO=mix(foam*.53,vec3(.867,1.,1.),clamp(air*plumes+.36*mist,.0,1.));
    ALPHA=haze*min(1.,.106+plumes*.77+mist*.26)*side*lip;
}
