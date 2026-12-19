shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,fog_disabled;
uniform sampler2D detail:repeat_enable,filter_linear_mipmap;
varying vec3 point;
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 p=point.xz*.026;
    vec3 noise=texture(detail,p+vec2(.006,-.003)*TIME).rgb;
    float a=texture(detail,p*1.84+noise.rg*.091-vec2(-.003,.006)*TIME).x;
    float b=texture(detail,p*1.12+noise.br*.163-vec2(.002,.001)*TIME).g;
    float beam=max(.0,dot(-normalize((INV_VIEW_MATRIX*vec4(VIEW,.0)).xyz),normalize(vec3(.37,1.,.38))));
    float crest=pow(max(.0,1.-abs(a-b)*2.7),4.);
    float shine=pow(beam,16.);
    vec3 sky=mix(vec3(.003,.089,.139),vec3(.087,.61,.74),.26*noise.r+.43*beam+.277*shine);
    vec3 light=sky*(.44+.71*a+.23*crest)+vec3(.4,.77,.861)*shine*(crest+a)*2.76;
    float faraway=smoothstep(53.,207.,length(VERTEX));
    ALBEDO=mix(light,vec3(.006,.174,.243),faraway);
}
