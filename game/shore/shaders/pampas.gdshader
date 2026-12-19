shader_type spatial;
render_mode cull_disabled,diffuse_lambert_wrap;
uniform vec4 roots:source_color=vec4(.15,.183,.06,1.);
uniform vec4 blades:source_color=vec4(.567,.62,.239,1.);
uniform vec4 heads:source_color=vec4(.944,.821,.563,1.);
uniform float breeze=1.;
uniform float sight=56.;
varying float stain;
varying float tip;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float h=UV.y*UV.y;
    float gust=sin(TIME*1.52+p.z*.482-p.x*.63)+.43*sin(TIME*4.1+p.z*1.78-p.x*.63);
    float vanish=1.-smoothstep(sight*.742,sight,length(p-CAMERA_POSITION_WORLD));
    VERTEX*=vanish;
    VERTEX.x+=h*(.08+.072*gust)*breeze;
    VERTEX.z+=h*.043*sin(TIME*2.13+p.x*2.151)*breeze;
    VERTEX.y-=h*abs(gust)*.021*breeze;
    NORMAL=normalize(NORMAL*.45+vec3(0.,1.,0.));
    tip=h;
    stain=.85+.17*sin(1.8*p.x+p.z)+.09*sin(2.2*p.z);
}
void fragment(){
    float gold=UV.x;
    ALBEDO=mix(mix(roots.rgb,blades.rgb,smoothstep(0.,.96,UV.y)),heads.rgb,gold*smoothstep(.58,.94,UV.y))*stain*COLOR.r;
    ROUGHNESS=.77;
    SPECULAR=.183;
    AO=.51+.49*UV.y;
    BACKLIGHT=ALBEDO*vec3(.91,.84,.57)*(.39+tip*.57);
}
