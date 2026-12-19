shader_type spatial;
render_mode cull_disabled,unshaded,depth_draw_never;
uniform sampler2D veil:repeat_enable,filter_linear_mipmap;
uniform vec3 pink:source_color=vec3(1.,.9,.767);
uniform vec3 blue:source_color=vec3(.294,.57,.63);
uniform float weight=.83;
uniform float frequency=.0077;
varying vec3 p;
void vertex(){
    p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    VERTEX.y+=textureLod(veil,p.xz*frequency+vec2(TIME*.0021,.0),.0).g*5.1;
}
void fragment(){
    vec2 t=p.xz*frequency;
    vec2 f=vec2(TIME*.0043,TIME*.0012);
    float m=texture(veil,t+f).x;
    float n=texture(veil,t*2.8+m*.381-f*.79).y;
    float k=texture(veil,t*5.2+f*.74).b;
    float w=clamp(.947*m+.581*n+.247*k-.321,.0,1.);
    ALBEDO=mix(blue,pink,clamp(.573+w*(.33+.27*k),.0,1.));
    ALPHA=weight*smoothstep(.11,.779,w)*(1.-smoothstep(246.,569.,length(VERTEX)));
}
