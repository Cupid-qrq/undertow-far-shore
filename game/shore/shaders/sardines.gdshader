shader_type spatial;
render_mode diffuse_burley,cull_disabled;
uniform float age=0.;
uniform vec3 dusk:source_color=vec3(.04,.24,.42);
uniform vec3 light:source_color=vec3(.89,.99,.73);
varying float caste;
void vertex(){
    float phi=INSTANCE_CUSTOM.x*8.61+age*(6.8+INSTANCE_CUSTOM.y*4.);
    float cycle=age*1.03+INSTANCE_CUSTOM.w*4.;
    VERTEX.z+=sin(phi+UV.x*6.38)*pow(UV.x,2.)*.177;
    VERTEX.y+=sin(cycle)*.39;
    VERTEX.z+=cos(cycle)*.47;
    VERTEX.x+=cos(phi*.23)*.47;
    caste=INSTANCE_CUSTOM.w;
}
void fragment(){
    float stripe=pow(1.-abs(sin(UV.y*3.141593)),2.);
    vec3 col=mix(dusk,light,.18+caste*.413+stripe*.3);
    ALBEDO=col;
    EMISSION=col*(caste*.24+.21);
    ROUGHNESS=.26;
    METALLIC=.48;
}
