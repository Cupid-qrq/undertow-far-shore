shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D interior:source_color,filter_linear,repeat_disable;
uniform sampler2D noise_tex:filter_linear_mipmap,repeat_enable;
uniform float tide = .0;
varying vec2 surface;
varying float breaking;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	surface=p.xy;
	float swell = sin(.43*p.x+p.y*.67-TIME*3.8)*.194 + sin(.79*p.x-p.y*.35+TIME*1.951)*.295;
	float chop = sin(1.89*p.x+p.y*1.81-TIME*4.11)*.047;
	VERTEX.z+=swell+chop;
	breaking=swell+chop;
}
void fragment(){
	vec2 q=surface*vec2(.069,.036);
	vec3 movement=texture(noise_tex, q*.64-vec2(TIME*.014,TIME*.111)).rgb;
	vec3 second=texture(noise_tex, q*vec2(2.41,.68)-vec2(.0,TIME*.189)+movement.xy*.099).rgb;
	vec3 capillary=texture(noise_tex,q*vec2(4.83,1.93)+movement.xz*.067-vec2(-.037,TIME*.373)).rgb;
	float crest = 1.-smoothstep(.0,.136,abs(breaking-.382));
	vec2 normal=(second.xy-.5)*(.013+.012*crest)+(capillary.xy-.5)*.005+vec2(.001,breaking*.013);
	vec3 picture=texture(interior,clamp(SCREEN_UV+normal,.002,.998)).rgb;
	float foam=smoothstep(.81,1.09,movement.y*.37+second.g*.54+capillary.b*.31+.066*breaking);
	float caustic=pow(max(0.,1.-abs(movement.r-second.r)*3.84),5.46);
	float dry=pow(max(.0,1.-abs(dot(VIEW,NORMAL))),1.36);
	float seam=1.-smoothstep(.0,.26,abs(breaking-.316));
	float depth=clamp(.26+surface.y*.052,.0,1.);
	vec3 color=pow(picture,vec3(1.39,1.63,1.18))*vec3(.126,.535,.824)*depth+vec3(.003,.019,.031);
	color+=vec3(.013,.086,.109)*caustic*(1.+dry);
	color+=vec3(.34,.89,.91)*foam*.49+vec3(.002,.032,.045)*seam;
	float boundary=tide-(surface.y-.9+movement.r*3.81+breaking*1.21);
	if(boundary<.0) {discard;}
	color+=vec3(.21,.69,.84)*(1.-smoothstep(-.0,2.1,boundary));
	ALBEDO = color+vec3(.04,.139,.165)*dry;
}
