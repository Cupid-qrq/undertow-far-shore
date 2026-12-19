shader_type spatial;
render_mode cull_disabled,specular_schlick_ggx;
uniform sampler2D breakup : filter_linear_mipmap, repeat_enable;
uniform float height = 1.;
uniform float breadth = 1.;
uniform vec3 abyss : source_color = vec3(0.02,0.17,0.205);
varying vec3 wp;
varying float swell;
float wave(vec2 p, float t){
	return sin(p.x*0.45 + p.y*0.6 + t*1.23)*0.32
	+ sin(p.y*0.75- p.x*0.154+ t*1.64)*0.24
	+ sin(p.y*1.6+p.x*0.9+t*2.6)*0.092
	+ sin(p.x*0.15-p.y*0.22-t*1.15)*0.55
	+ sin(p.x*0.24+ p.y*0.114-t*0.92)*0.35;
}
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec2 p=wp.xz*breadth;
	float a=wave(p,TIME);
	vec2 e=vec2(.19,0.);
	vec2 grad=vec2(wave(p+e,TIME)-a,wave(p+e.yx,TIME)-a)/e.x;
	VERTEX.y+= a*height;
	swell=a;
	NORMAL=normalize(vec3(-grad.x*height,1.,-grad.y*height));
}
void fragment(){
	vec2 p=wp.xz * breadth;
	vec3 s=texture(breakup,p*vec2(.085,.13)+vec2(.007,TIME*.045)).rgb;
	vec3 s2=texture(breakup,p*vec2(.032,.055)-vec2(.021*TIME,.011*TIME)).rgb;
	vec3 ripple=vec3((s.yx+s2.zy-1.)*0.46,1.);
	NORMAL_MAP=normalize(ripple)*.5+.5;
	NORMAL_MAP_DEPTH=1.4;
	float fresnel=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
	float foam=smoothstep(0.78,0.95,swell*0.37+s.r*.47+s2.g*.36);
	vec3 water=mix(abyss,vec3(.029,.162,.177),0.45+0.35*swell);
	ALBEDO=mix(water,vec3(.67,.78,.79),foam);
	ROUGHNESS=.142+foam*.45+s.b*.108;
	METALLIC=.23;
	SPECULAR=.72;
	EMISSION=vec3(.009,.041,.053)*fresnel;
}
