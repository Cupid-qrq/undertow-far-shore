shader_type spatial;
render_mode specular_schlick_ggx;
uniform vec4 concrete:source_color=vec4(.088,.094,.16,1.);
uniform vec4 radiance:source_color=vec4(.95,.61,.31,1.);
uniform sampler2D haze : repeat_enable,filter_linear_mipmap;
uniform float scale_y=1.;
uniform float brightness=1.;
uniform float occupied=.38;
uniform float panel=1.;
varying vec3 local;
varying vec3 outward;
varying vec3 size_m;
varying float seed;
float hash(vec2 p) {
    return fract(52.98243456*fract(dot(p,vec2(.06711056,.00583715))));
}
void vertex(){
    size_m=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
    local=VERTEX*size_m;
    outward=abs(NORMAL);
    seed=hash(MODEL_MATRIX[3].xz);
}
void fragment(){
    vec2 plane=outward.z>.7?local.xy:local.zy;
    plane+=.5*vec2(outward.z>.7?size_m.x:size_m.z,size_m.y);
    vec2 q=plane/vec2(panel*(1.75+1.09*seed),3.26*scale_y);
    vec2 cell=floor(q);
    vec2 u=fract(q);
    float k=hash(cell+seed*13.34);
    float group=hash(floor(cell*vec2(.34,.27))+seed*14.3);
    vec2 gap=step(vec2(.122,.21),u)*(1.-step(vec2(.909,.866),u));
    float lit=step(1.-occupied,k+.094*group);
    float mask=gap.x*gap.y;
    float area=1.-smoothstep(.23,.73,max(length(dFdx(q)),length(dFdy(q))));
    float tint=hash(cell+vec2(17.,287.));
    float slats=.49+.51*smoothstep(.025,.13,abs(u.x-.52));
    float interior=.39+.58*step(.31,fract(u.x*2.+tint))+.23*step(u.y,.643);
    float air=.264+.51*texture(haze,q*vec2(.11,.48)).x;
    vec3 warm=mix(radiance.rgb,vec3(.56,.81,.96),step(.68,tint));
    warm=mix(warm,vec3(.85,.195,.31),step(.963,group));
    float horizontal=step(.91,u.y);
    vec3 base=mix(concrete.rgb,vec3(.019,.023,.048),mask);
    if(outward.y>.75)mask=0.;
    ALBEDO=base*(.76+air*.47)*(.67+horizontal*.33+smoothstep(.86,.935,u.x)*.31);
    EMISSION=mask*mix(vec3(.004,.014,.034),warm*brightness*(.161+.72*group),lit)*interior*slats*area;
    ROUGHNESS=mix(.658,.198,mask);
    METALLIC=.26+.41*mask;
}
