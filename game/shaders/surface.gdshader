shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D base_map : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D rough_map : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D bump_map : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D breakup : filter_linear_mipmap,repeat_enable;
uniform vec4 tint : source_color;
uniform float period = 3.0;
uniform float contrast = 0.5;
uniform float gloss = 0.4;
uniform float metal = 0.0;
uniform float wet = 0.0;
uniform float grit = 0.4;
uniform float painted = 0.0;
uniform float gain = 2.0;
uniform float bump = 0.7;
uniform bool local_mapping = false;
varying vec3 wp;
varying vec3 face;
varying vec2 tex;
void vertex() {
	wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec3 n = normalize(MODEL_NORMAL_MATRIX*NORMAL);
	face = n;
	vec3 a = abs(n);
	if (a.y > max(a.z,a.x)) {
		tex = wp.xz;
	} else if (a.z > a.x) {
		tex = wp.xy*vec2(1.,-1.);
	} else {
		tex = wp.zy*vec2(-1.,-1.);
	}
	if(local_mapping){tex=UV*period;}
}
void fragment() {
	vec2 t = tex / period;
	vec3 col = texture(base_map,t).rgb;
	float r = texture(rough_map,t).r;
	vec3 perturb = texture(bump_map,t).rgb;
	vec3 splat = texture(breakup,tex*0.095).rgb;
	float field = splat.x*0.68 + splat.y*0.23 + r*0.09;
	float stain = smoothstep(0.32,0.68,field);
	float flake = smoothstep(0.64,0.78,splat.z*0.48+r*0.25+splat.x*0.27)*painted;
	float liquid = smoothstep(0.485,0.545,field)*max(face.y,0.)*wet;
	vec3 material = mix(vec3(1.0),col*gain,contrast)*tint.rgb;
	material = mix(material,vec3(0.104,0.088,0.071),flake);
	material *= (1.0-grit*stain*0.52)*(1.0-liquid*0.27);
	ALBEDO = material;
	ROUGHNESS = clamp(mix(gloss + (r-0.52)*0.46 - wet*0.031,0.155 + splat.z*0.041,liquid),0.131,1.0);
	METALLIC = clamp(metal+flake*0.46+liquid*0.12,0.0,1.0);
	NORMAL_MAP = perturb;
	NORMAL_MAP_DEPTH = bump*(1.0-liquid*0.94);
	SPECULAR = 0.51;
}
