shader_type spatial;
render_mode cull_disabled;
uniform sampler2D white:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D chisel:hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform vec3 cold:source_color=vec3(.16,.51,.69);
uniform vec3 rim:source_color=vec3(.64,1.,.99);
uniform float glint=.47;
varying vec3 p;
varying vec3 n;
varying vec3 local;
void vertex(){
    p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    local=VERTEX;
    n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
    vec2 uv=vec2(p.x+p.z*.53,p.y+p.x*.187)*vec2(.277,.119);
    vec3 f=texture(grain,uv*.53).rgb;
    vec3 v=texture(white,uv).rgb;
    float m=texture(grain,uv*vec2(.51,3.77)).g;
    float cap=smoothstep(.53,.93,n.y+f.x*.57+local.y*.22-.31);
    float edge=pow(1.-clamp(dot(NORMAL,VIEW),.0,1.),3.);
    float band=smoothstep(.23,.87,sin(p.y*1.74+8.*f.y+2.*m+p.z*.54))*.31;
    vec3 core=mix(cold,rim,min(.94,(band*.66+f.b*.43+edge*.42)*.66));
    ALBEDO=mix(core*(.19+v*.73),v*vec3(.77,.94,1.),cap);
    EMISSION=core*(.034+edge*.31+band*.13)*glint*(1.-cap);
    NORMAL_MAP=texture(chisel,uv).rgb;
    NORMAL_MAP_DEPTH=.75;
    ROUGHNESS=.156+.28*f.r+cap*.23;
    SPECULAR=.55;
    BACKLIGHT=cold*.233;
}
