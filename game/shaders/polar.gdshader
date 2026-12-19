shader_type sky;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
float stars(vec2 p){
	vec2 i = floor(p);
	float h = fract(sin(dot(i,vec2(31.527,51.61))) * 13817.322);
	float d = length(fract(p)-vec2(.5));
	return smoothstep(.97,.999,h) * (1.-smoothstep(.026,.173,d));
}
void sky() {
	vec3 d=normalize(EYEDIR);
	vec3 night=vec3(.0021,.0067,.022);
	vec3 haze=mix(vec3(.113,.125,.279),vec3(.025,.177,.21),.5+.5*d.x);
	float y=max(0.,d.y);
	float arc=atan(d.x, -d.z);
	vec3 col=mix(night,haze,exp(-y*5.46));
	vec3 high=texture(detail,d.xz/(y+.19)*.25).rgb;
	float star = stars(d.xz / (y+.43) * 125.)*.9 + stars(d.xz / (y+.38) * 73.)*1.2;
	col+=star*vec3(.81,.88,1.)*smoothstep(.09,.46,y);
	float v=y-.075-.103*sin(arc*3.0-.23)+.077*sin(arc*7.)-.086*cos(arc+2.);
	vec2 uv=vec2(arc / 6.28318 + .5, y);
	float ripples=texture(detail,uv*vec2(3.,.127)).g;
	v+=.14*(ripples-.5);
	float fringes=texture(detail,uv*vec2(6.,.23)).b*.4+ripples*.6;
	float curtain=smoothstep(.01,.156,v)*exp(-max(.0,v-.168)*6.9);
	float band=smoothstep(.1,.53,high.r)*curtain*(fringes*fringes+.11);
	col+=mix(vec3(.009,.841,.518),vec3(.23,.093,.574),smoothstep(.11,.38,v))*band;
	col+=vec3(.04,.39,.62)*smoothstep(.01,.16,y)*exp(-abs(v-.112)*14.)*fringes;
	vec3 lunar=normalize(vec3(.265,.383,-1.));
	float r=length(lunar-d);
	float mottled=texture(detail,d.xy*5.24).r;
	vec3 moon=vec3(.48,.627,.821)*(.783+.29*high.y-1.08*mottled+.153*texture(detail,d.xy*16.).g);
	moon*=1.+smoothstep(.047,.071,r)*.51;
	col = mix(col,moon,1.-smoothstep(.071,.0727,r));
	col+=vec3(.17,.256,.51)*exp(-r*8.62);
	float cirrus = texture(detail,vec2(uv.x*4.,y*4.)).r;
	col=mix(col,vec3(.11,.149,.242), smoothstep(.46,.73,cirrus)*exp(-y*5.6)*.63);
	if (AT_CUBEMAP_PASS) {col = min(col,vec3(.25,.31,.42));}
	COLOR=mix(vec3(.01,.017,.037),col,smoothstep(-.19,.025,d.y));
}
