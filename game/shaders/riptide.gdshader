shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled;
uniform sampler2D detail:filter_linear_mipmap,repeat_enable;
void fragment(){
	vec3 dir=normalize((INV_VIEW_MATRIX*vec4(-VIEW,0.)).xyz);
	vec2 p=vec2(dir.x-.22*dir.y,dir.y)*.68;
	float warp=texture(detail,p*.86+vec2(TIME*.016,.0)).r;
	float ray0=texture(detail,vec2(p.x*1.42+TIME*.016,p.y*.046)).r;
	float ray1=texture(detail,vec2(2.*p.x-TIME*.018,p.y*.119)).g;
	float intensity=smoothstep(-.64,.66,dir.y);
	float sun=pow(max(.0,dot(dir,normalize(vec3(.23,.48,-1.)))),21.);
	vec3 color=mix(vec3(.002,.033,.089),vec3(.012,.287,.476),intensity);
	color+=vec3(.28,.67,.59)*(ray0*ray1)*intensity;
	color+=vec3(.19,.46,.53)*pow(max(.0,ray0*ray1*2.1),3.)*intensity;
	color+=vec3(.63,.96,1.)*sun*warp*1.5;
	ALBEDO=color;
}
