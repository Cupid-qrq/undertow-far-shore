shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_add,shadows_disabled;
uniform sampler2D noise_tex: repeat_enable,filter_linear_mipmap;
uniform float force=1.;
uniform vec3 hue:source_color=vec3(1.,0.65,0.32);
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float a=atan(p.y,p.x);
	vec2 q=vec2(a*0.95493,r*1.9);
	float n=texture(noise_tex,q*vec2(1.,0.7)+vec2(TIME*.018,-TIME*.23)).r;
	float f=texture(noise_tex,q*vec2(4.,0.21)-vec2(TIME*.082,TIME*.36)).g;
	float g=abs(r-.298-(n-.5)*.043);
	float corona=exp(-g*47.)*5.8+exp(-g*13.)*0.91+exp(-g*4.)*0.28;
	float rays=pow(n*f*1.79,3.)*exp(-g*4.8)*3.;
	ALBEDO=hue*(corona+rays)*force;
	ALPHA=smoothstep(.244,.293,r)*(1.-smoothstep(.78,1.,r));
}
