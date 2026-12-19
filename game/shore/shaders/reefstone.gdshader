shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D stone:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D relief:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D water:filter_linear_mipmap,repeat_enable;
uniform vec3 dye:source_color;
uniform float metres=4.;
varying vec3 projection;
varying vec3 world_n;
void vertex(){
    projection=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    world_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
    vec3 n=normalize(world_n);
    vec3 v=abs(n);
    vec2 plane=v.y>.666?projection.xz:v.z>.707?projection.xy:projection.zy;
    vec3 col=texture(stone,plane/metres).rgb*dye;
    vec3 p=projection;
    vec2 coord=vec2(p.x+p.y*.31,p.z+p.y*.54)*.043;
    vec3 warp=texture(water,coord*1.71+TIME*.013).rgb;
    vec3 u=texture(water,coord*1.83+vec2(TIME*.021,TIME*.014)+warp.rg*.157).rgb;
    vec3 w=texture(water,coord*1.14-vec2(TIME*.018,-TIME*.0114)+warp.bg*.239).rgb;
    float ribbons=pow(clamp(1.-abs(u.r-w.g)*4.81,.0,1.),4.);
    float iridescence=.114+.886*smoothstep(.38,.72,warp.g);
    ALBEDO=col*1.37;
    EMISSION=vec3(.143,.71,.91)*iridescence*ribbons*(.137+col*1.131)*clamp(n.y*.84+.41,.167,1.);
    NORMAL_MAP=texture(relief,plane/metres).rgb;
    NORMAL_MAP_DEPTH=.397;
    ROUGHNESS=.416;
    SPECULAR=.47;
}
