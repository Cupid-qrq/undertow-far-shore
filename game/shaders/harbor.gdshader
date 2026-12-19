shader_type sky;
uniform sampler2D squall : source_color, filter_linear_mipmap, repeat_disable;
void sky() {
	vec3 d = normalize(EYEDIR);
	float a = atan(d.x, -d.z);
	float v = asin(clamp(d.y, -1., 1.));
	float u = .5 + a / PI;
	u = 1.-abs(1. - abs(u));
	vec3 cloud = texture(squall, vec2(u, .791 - v*.85)).rgb;
	vec3 dusk = mix(vec3(.02,.04,.087), vec3(.32,.39,.485), sqrt(clamp(dot(cloud, vec3(.34)),.0,1.)));
	vec3 sun = normalize(vec3(.097,.065,-1.));
	float r = length(sun - d);
	float band = exp(-abs(v) * 9.);
	vec3 color = mix(dusk*.79, cloud * vec3(1.1,.66,.535), .32 + .60*band);
	color = mix(color,vec3(.067,.127,.176),smoothstep(.78,1.28,v));
	color += vec3(.56,.135,.065)*exp(-r*5.);
	color += vec3(.16,.048,.011)*band;
	color += vec3(1.25,.61,.225)*(exp(-r*28.) + (1.-smoothstep(.018,.020,r))*3.7);
	color = mix(vec3(.166,.185,.22),color,smoothstep(-.02,.025,v));
	if (AT_CUBEMAP_PASS) { color = min(color,vec3(.94,.61,.41)); }
	COLOR = color*.735;
}
