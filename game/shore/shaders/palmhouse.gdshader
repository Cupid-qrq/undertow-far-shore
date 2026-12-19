shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never;
uniform sampler2D grime:repeat_enable,filter_linear_mipmap;
uniform vec3 glass:source_color=vec3(.22,.55,.55);
uniform float density=.22;
varying vec3 pt;

void vertex(){pt=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    if(!FRONT_FACING) NORMAL=-NORMAL;
    vec2 coord=pt.xz+pt.y*vec2(.18,.733);
    vec3 worn=texture(grime,coord*.165).rgb;
    vec3 grime2=texture(grime,coord*1.17).rgb;
    float edge=1.-abs(dot(VIEW,NORMAL));
    float rim=pow(edge,4.);
    float age=.43*worn.r+.25*worn.b+.328*grime2.g;
    ALBEDO=glass*(.71+age*.56);
    ALPHA=clamp(density*(.61+age)+rim*.35+smoothstep(.537,.85,age)*.176,.0,.53);
    METALLIC=.35;
    ROUGHNESS=.147+age*age*.316;
    SPECULAR=.57;
}
