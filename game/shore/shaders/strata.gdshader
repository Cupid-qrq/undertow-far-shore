shader_type spatial;
render_mode cull_disabled;
uniform sampler2D bedrock:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D normal_tex:hint_normal,filter_linear_mipmap,repeat_enable;
uniform sampler2D noise:filter_linear_mipmap,repeat_enable;
uniform vec4 tone:source_color=vec4(.45,.49,.52,1.);
uniform vec4 crown:source_color=vec4(.321,.453,.28,1.);
uniform float cap=.65;
uniform float snowline=2400.;
varying vec3 pos;
varying vec3 face;
void vertex(){
    pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
    vec3 n=normalize(face);
    vec3 weight=pow(abs(n),vec3(4.));
    weight/=weight.x+weight.y+weight.z;
    vec3 t=pos*.115;
    vec3 detail=texture(noise,(t.xy+t.zy*.54)*.192).rgb;
    vec3 rgb=texture(bedrock,t.zy).rgb*weight.x+texture(bedrock,t.xz).rgb*weight.y+texture(bedrock,t.xy).rgb*weight.z;
    vec3 rel=texture(normal_tex,t.zy).rgb*weight.x+texture(normal_tex,t.xz).rgb*weight.y+texture(normal_tex,t.xy).rgb*weight.z;
    float moss=smoothstep(.353,.88,n.y+detail.x*.62+detail.z*.41-.53)*cap;
    float lower=.68+.32*smoothstep(-3.,1.,pos.y+detail.y*4.);
    float snow=smoothstep(snowline-3.,snowline+6.,pos.y+12.*n.y-detail.x*18.);
    vec3 color=mix(tone.rgb*(rgb*1.59+.066),crown.rgb*(.47+.54*detail.g),moss);
    ALBEDO=mix(color,vec3(.65,.75,.83)*(.62+.63*rgb),snow)*lower;
    ROUGHNESS=.34+detail.y*.16+lower*.23;
    NORMAL=normalize(NORMAL+TANGENT*(rel.x-.5)*.94+BINORMAL*(rel.y-.5)*.94);
    SPECULAR=.25;
}
