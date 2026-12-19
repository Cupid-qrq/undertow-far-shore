shader_type spatial;
render_mode cull_disabled;
uniform sampler2D base:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D normal_tex:hint_normal,filter_linear_mipmap,repeat_enable;
uniform sampler2D weathering:filter_linear_mipmap,repeat_enable;
varying vec3 position_ws;
varying vec3 normal_ws;
void vertex(){
	position_ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	normal_ws=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec3 n=normalize(normal_ws);
	vec3 w=pow(abs(n),vec3(3.));
	w/=w.x+w.y+w.z;
	vec3 p=position_ws*.087;
	p.y-=p.x*.12;
	vec3 color=texture(base,p.zy).rgb*w.x+texture(base,p.xz).rgb*w.y+texture(base,p.xy).rgb*w.z;
	vec2 weather=texture(weathering,(p.xy+p.zy*.44)*.42).rg;
	vec3 grad=texture(normal_tex,p.zy).rgb*w.x+texture(normal_tex,p.xz).rgb*w.y+texture(normal_tex,p.xy).rgb*w.z;
	float cliff=smoothstep(-2.,11.,position_ws.y+weather.y*5.2);
	float striation=sin(p.y*39.+p.x*4.+weather.y*2.)*.051;
	ALBEDO=mix(vec3(.056,.078,.096),color*vec3(.31,.53,.76),.77)*(.47+weather.x*.56+striation)*(.67+.33*cliff);
	ROUGHNESS=.38+.25*cliff+weather.y*.13;
	SPECULAR=.32;
	NORMAL=normalize(NORMAL+TANGENT*(grad.x-.5)*.9+BINORMAL*(grad.y-.5)*.91);
}
