shader_type sky;
uniform sampler2D squall : source_color, filter_linear_mipmap, repeat_disable;
uniform float intensity = 1.0;
void sky() {
	vec3 dir = normalize(EYEDIR);
	float angle = atan(dir.x, -dir.z);
	float elevation = asin(clamp(dir.y, -1.0, 1.0));
	float u = 0.5 + angle / PI;
	if (u > 1.0) { u = 2.0 - u; }
	if (u < 0.0) { u = -u; }
	float v = 0.98 - elevation / 1.16;
	vec3 cloud = texture(squall, vec2(u,v)).rgb;
	cloud = mix(cloud,vec3(0.038,0.076,0.13),smoothstep(0.82,1.54,elevation));
	cloud = mix(cloud,vec3(0.08,0.145,0.19),smoothstep(1.45,3.12,abs(angle))*0.88);
	vec3 sun = normalize(vec3(0.306,0.299,-1.0));
	float d = max(0.,dot(dir,sun));
	cloud *= .94 + pow(d, 50.0)*.35;
	cloud += vec3(1.0,0.64,0.34)*(pow(d,270.)*.45+pow(d,4500.)*5.0);
	vec3 horizon = mix(vec3(0.235,0.34,0.418),vec3(0.82,0.62,0.47),pow(d,5.));
	cloud = mix(horizon,cloud,smoothstep(-0.025,0.065,dir.y));
	if (AT_CUBEMAP_PASS) {cloud = min(cloud,vec3(.86,.79,.73));}
	COLOR = mix(vec3(0.035,0.061,0.078),cloud,smoothstep(-0.32,-0.005,dir.y))*intensity;
}
