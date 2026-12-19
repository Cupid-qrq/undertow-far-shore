shader_type spatial;
render_mode cull_disabled;
uniform vec3 autumn:source_color;
uniform vec3 sunlight:source_color;
uniform float sway=1.;
varying vec3 pigment;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float wind=sin(p.x*.62+p.z*.35-TIME*2.)+sin(TIME*3.4+p.y*2.)*.5;
    VERTEX.x+=wind*.081*sway;
    VERTEX.y+=.023*sin(p.z*3.4+TIME*4.44)*sway;
    pigment=mix(autumn,sunlight,COLOR.r)*(.79+COLOR.g*.51);
}
void fragment(){
    ALBEDO=pigment;
    EMISSION=pigment*.126;
    BACKLIGHT=pigment*.964;
    if(!FRONT_FACING){NORMAL=-NORMAL;}
    ROUGHNESS=.913;
}
