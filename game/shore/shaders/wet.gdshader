shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D surface_color:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D detail:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D moisture:repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec4 tint:source_color=vec4(1.);
uniform float relief=.62;
uniform float gloss=.129;
uniform float span=3.9;
uniform float rain=.139;
varying vec3 wp;
varying vec3 ns;
vec2 random2(vec2 n){
    vec2 h=fract(vec2(dot(n,vec2(.1031,.01327)),dot(n,vec2(.11469,.01099))));
    return fract((h+vec2(.21,.33))*(h.yx+vec2(113.69,35.743)));
}
vec2 ripples(vec2 u,float t) {
    vec2 f=fract(u)-.5;
    vec2 rng=random2(floor(u));
    vec2 dis=f-(rng-.5)*.5;
    float d=length(dis);
    float phase=fract(rng.y*17.31+t*1.515);
    float a=clamp(.27-abs(d-.36*phase),0.,.27)/.27;
    float waves=sin(137.*d-phase*47.);
    return dis/max(d,.018)*waves*a*a*(1.-phase)*(1.-smoothstep(.234,.435,d));
}
void vertex(){
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    ns=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
    vec2 p=ns.y>.6?wp.xz:abs(ns.x)>.5?wp.zy:wp.xy;
    vec2 q=p/span;
    vec3 body=texture(surface_color,q).rgb;
    vec2 embossed=texture(detail,q).xy*2.-1.;
    vec3 n=texture(moisture,p*.055).rgb;
    float pools=smoothstep(.297,.527,n.x*.61+n.y*.33+n.z*.13);
    pools*=max(ns.y,.0);
    float distance_m=length(VERTEX);
    vec2 ripple=vec2(.0);
    if(rain>.001&&distance_m<35.){
        ripple=(ripples(p*1.31,TIME)+ripples(p*1.94+.381,TIME*.76))*rain*(1.-smoothstep(17.,35.,distance_m));
    }
    vec2 reflect_warp=(texture(moisture,p*vec2(.095,.083)).rg-.5)*.107;
    vec2 surf=mix(embossed*relief,embossed*.041+reflect_warp,pools*.89)+ripple;
    NORMAL_MAP=normalize(vec3(surf,1.))*.5+.5;
    ALBEDO=body*tint.rgb*(1.-.48*pools)*(.71+.56*n.x);
    SPECULAR=.69;
    ROUGHNESS=mix(.354+.086*n.g,gloss+.038*n.b,pools);
    METALLIC=.14+.27*pools;
    // Diffuse bounce from the nearest market walls survives at grazing
    // angles even when screen-space reflections lose their source texels.
    vec2 alley=vec2(wp.x,wp.z*.17);
    float red=sin(alley.y*1.47+alley.x*.27+n.x*.33);
    vec3 sky=mix(vec3(.026,.059,.134),vec3(.163,.038,.064),.5+.5*red);
    EMISSION=(.043+.096*n.y)*sky*(.36+pools)*max(ns.y,.0);
}
