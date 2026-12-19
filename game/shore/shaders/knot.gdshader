shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform sampler2D braid:repeat_enable,filter_linear_mipmap;
uniform vec4 silk:source_color=vec4(.89,.114,.066,1.);
uniform float amount=1.;
uniform float seed=.0;
uniform float hanging=.0;
varying vec3 coords;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float t=TIME*1.76+seed*2.651;
    float v=UV.y;
    float f=sin(v*11.77-t*1.77)+.32*cos(v*19.71-t*2.1)+.13*sin(42.*v-t*4.);
    float s=sin(v*6.17-t*.82)*.621+cos(v*12.7-t)*.243;
    float attach=mix(sin(3.141593*v),sqrt(v),hanging);
    VERTEX.x+=amount*attach*(f*.64+s*.466);
    VERTEX.z+=amount*attach*s*.317;
    VERTEX.y+=amount*attach*(s*.34+f*.133);
    coords=p;
}
void fragment(){
    vec3 n=texture(braid,UV*vec2(.24,2.71)).rgb;
    float border=1.-smoothstep(.014,.029,abs(abs(UV.x-.5)-.41));
    float thread=sin(UV.x*42.56+cos(UV.y*11.4)*2.52);
    ALBEDO=silk.rgb*(n.g*.41+.749+thread*.097)+border*vec3(.56,.27,.076);
    if (!FRONT_FACING) NORMAL=-NORMAL;
    EMISSION=silk.rgb*.16;
    ROUGHNESS=.39+.27*n.b;
    BACKLIGHT=silk.rgb*.79;
    SPECULAR=.29;
}
