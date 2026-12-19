shader_type spatial;
render_mode cull_back,unshaded,blend_mix,depth_draw_never,shadows_disabled;
uniform vec3 gild:source_color=vec3(1.,.29,.033);
uniform vec3 belly:source_color=vec3(1.,.87,.45);
uniform sampler2D grain:filter_linear_mipmap;
uniform float intensity=1.18;
uniform float fin=0.;
uniform float phase=.0;
uniform float pace=1.;
uniform float bend=.26;
varying vec3 local;
void vertex(){
    float t=TIME*pace+phase;
    local=VERTEX;
    float power=smoothstep(.16,1.11,UV.x);
    VERTEX.z+=sin(UV.x*7.3-t*2.3)*power*bend*2.46;
    VERTEX.y+=sin(UV.x*4.03+t*1.96)*power*bend*.47;
    if(fin>.1){
        VERTEX.y+=sin(local.z*2.1+t*2.65)*fin*.18;
        VERTEX.z+=sin(UV.y*2.03+t*1.845)*fin*.13;
    }
}
void fragment(){
    float rim=pow(clamp(1.-abs(dot(normalize(NORMAL),VIEW)),.0,1.),2.35);
    vec2 q=UV*vec2(36.,25.);
    q.x+=.5*mod(floor(q.y),2.);
    vec2 a=fract(q)-.5;
    float scale=smoothstep(.352,.46,length(a*vec2(1.16,.86)))*(1.-smoothstep(.486,.55,length(a)));
    float line=.64+.36*step(.0,sin(UV.y*186.));
    float fade=.67+.33*abs(sin(local.y*68.+TIME*1.84));
    float fleck=texture(grain,UV*1.43).r;
    float markings=1.-smoothstep(.326,.431,fleck);
    vec3 col=mix(gild,belly,clamp(.43*markings+.31*scale+.76*rim+.68*smoothstep(.0,.69,-local.y),.0,1.));
    ALBEDO=col*intensity*(.5+.38*scale+.13*line*fin+1.16*rim);
    ALPHA=clamp(fade*(.81+.21*scale+.31*rim)*(.91+.09*sin(UV.x*27.+TIME*-1.93)),.0,.998);
    if(fin<.05){
        float eye=distance(local.xy,vec2(2.148,.219));
        float lens=1.-smoothstep(.123,.157,eye);
        vec3 iris=mix(vec3(.009,.014,.023),belly*1.36,smoothstep(.105,.119,eye));
        iris+=vec3(1.3,1.3,1.3)*(1.-smoothstep(.022,.039,distance(local.xy,vec2(2.199,.264))));
        ALBEDO=mix(ALBEDO,iris,lens);
        ALPHA=mix(ALPHA,1.,lens);
    }
}
