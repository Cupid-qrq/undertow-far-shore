shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D pigment : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D cutout : filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D grain : filter_linear_mipmap_anisotropic;
uniform vec4 dye : source_color = vec4(1.);
uniform float amplitude=.075;
uniform bool crown=false;
uniform bool mask=true;
varying float haze;
varying float pale;

void vertex(){
    vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float ht=clamp(VERTEX.y*(crown?.29:2.45),0.,1.);
    float speed=TIME*1.23;
    float base=dot(w.xz,vec2(.34,.25))-speed;
    float wind=sin(base)+.35*cos(base*2.75)+.14*sin(w.z*5.+speed*4.);
    VERTEX.xz+=vec2(amplitude*ht*wind,amplitude*.41*ht*sin(base*.94));
    haze=mix(.71,1.08,ht);
    pale=.5+.5*sin(dot(MODEL_MATRIX[3].xz,vec2(15.349,5.896)));
}

void fragment(){
    float f=mask?texture(cutout,UV).r:1.;
    ALPHA=f;ALPHA_SCISSOR_THRESHOLD=.388;
    vec3 col=texture(pigment,UV).rgb*dye.rgb;
    vec3 g=texture(grain,UV).rgb;
    ALBEDO=col*haze*mix(vec3(1.08,.97,.73),vec3(.82,1.,1.01),pale)*1.42;
    if(!FRONT_FACING){NORMAL=-NORMAL;}
    NORMAL_MAP=texture(relief,UV).rgb;
    NORMAL_MAP_DEPTH=.47;
    ROUGHNESS=clamp(.33+g.g*.53,.4,.89);
    BACKLIGHT=ALBEDO*.68+vec3(.048,.05,.018);
    SPECULAR=.31;
    AO=.35+.65*g.r;
}
