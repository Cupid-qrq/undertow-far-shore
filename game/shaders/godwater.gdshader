shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,fog_disabled;
uniform sampler2D detail:repeat_enable,filter_linear_mipmap;
varying vec3 point;
void vertex(){
	point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p=point.xz*.019;
	vec3 noise=texture(detail,p+vec2(.006,-.003)*TIME).rgb;
	float a=texture(detail,p*1.84+noise.rg*.062-vec2(-.003,.006)*TIME).x;
	float b=texture(detail,p*1.12+noise.br*.098-vec2(.002,.001)*TIME).g;
	float crest=pow(max(0.,1.-abs(a-b)*2.43),4.);
	float glow=1.4*exp(-length((point.xz-vec2(4.,-8.))*.032));
	vec3 light=mix(vec3(.006,.04,.078),vec3(.087,.47,.59),noise.x*glow);
	ALBEDO=light*(.49+a+.38*crest)+vec3(.4,.72,.81)*pow(glow*.685,6.)*(crest+a)*1.63;
}
