shader_type spatial;
render_mode cull_disabled;
uniform sampler2D breakup : filter_linear_mipmap, repeat_enable;
uniform vec2 stern;
uniform vec2 heading;
varying vec3 wp;

float wave(vec2 p){
	return sin(dot(p,vec2(.84,1.4))-TIME*1.69)*.044
		+ sin(dot(p,vec2(1.78,-2.3))+TIME*1.74)*.026
		+ sin(dot(p,vec2(3.04,5.34))-TIME*3.42)*.009;
}

void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	float h = wave(wp.xz);
	vec2 e = vec2(.037,0.);
	VERTEX.y += h;
	NORMAL = normalize(vec3(h-wave(wp.xz+e), e.x, h-wave(wp.xz+e.yx)));
}

void fragment(){
	vec2 p = wp.xz;
	vec3 foam = texture(breakup, p*vec2(.064,.125) + vec2(.01, .036*TIME)).rgb;
	vec3 fine = texture(breakup,p*vec2(.115,.215) - vec2(.023*TIME, .021*TIME)).rgb;
	vec2 n = (foam.gb + fine.zy - 1.)*.245;
	NORMAL_MAP = .5 + .5*normalize(vec3(n,1.));
	vec2 q = p-stern;
	float back = -dot(q,heading);
	float side = abs(dot(q,vec2(heading.y,-heading.x))) + (foam.g-.5)*.69;
	float wake = abs(side-(1.21 + back*.335));
	float trail = (1.-smoothstep(.06,.42+.041*max(.0,back),wake))*(1.-smoothstep(3.,14.,back))*smoothstep(-4.2,-.82,back);
	float prop = (1.-smoothstep(.12,1.17+.098*max(.0,back),side))*(1.-smoothstep(.3,8.,back))*smoothstep(-.62,.04,back);
	float white = clamp(trail + prop,0.,1.)*smoothstep(.36,.7,foam.y*.61+fine.z*.5);
	ALBEDO = mix(vec3(.012,.081,.103),vec3(.71,.85,.86),white);
	METALLIC = .31;
	ROUGHNESS = .137 + fine.g*.092 + white*.45;
	SPECULAR = .67;
	vec3 view = normalize(CAMERA_POSITION_WORLD-wp);
	float stretch = abs(-view.x-.096+n.x*.66+(NORMAL.x*.67));
	float path = exp(-stretch*23.) * smoothstep(.02,.26,n.y*1.62+.063);
	EMISSION = vec3(1.,.463,.18)*path*.947 + vec3(.005,.011,.016);
}
