shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_test_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform sampler2D depth:hint_depth_texture,filter_nearest,repeat_disable;
uniform sampler2D detail:filter_linear_mipmap,repeat_enable;
uniform vec2 source=vec2(.6,.21);
uniform float energy=.14;
void vertex(){
	POSITION=vec4(VERTEX.xy,1.,1.);
}
void fragment(){
	vec2 dir=source-SCREEN_UV;
	float d=length(dir*vec2(1.65,1.));
	float edge=1.-smoothstep(.23,.81,d);
	float seed=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00584))));
	float transmittance=0.;
	float decay=1.;
	vec2 offset=dir*.049;
	vec2 u=SCREEN_UV+offset*seed;
	for(int i=0;i<16;i++){
		u+=offset;
		float sample_depth=textureLod(depth,u,0.).x;
		transmittance+=(1.-smoothstep(.000016,.000057,sample_depth))*decay;
		decay*=.953;
	}
	float ray=transmittance*.089;
	float direct=1.-smoothstep(.000009,.00004,textureLod(depth,source,0.).x);
	float glint=exp(-abs(dir.y)*237.)*exp(-abs(dir.x)*5.)*.517;
	float grime=texture(detail,SCREEN_UV*vec2(1.72,1.)).g;
	float ghost=1.-smoothstep(.0,.064,length((SCREEN_UV-(vec2(.5)-.7*(source-vec2(.5))))*vec2(1.65,1.)));
	float halo=exp(-d*7.6)*(.72+grime*.51);
	vec3 light=vec3(1.,.64,.308)*(edge*ray*.815+direct*(glint+halo));
	ALBEDO=(light+vec3(.21,.59,.64)*ghost*direct*.21)*energy;
	ALPHA=1.;
}
