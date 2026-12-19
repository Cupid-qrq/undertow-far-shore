shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,shadows_disabled,depth_draw_never,fog_disabled;
uniform sampler2D detail : filter_linear_mipmap,repeat_enable;
uniform vec3 tint:source_color=vec3(.31,.81,1.);
uniform float opacity=.112;
varying float phase;
void vertex(){
	phase=MODEL_MATRIX[3].x*.094;
}
void fragment(){
	vec2 uv=UV;
	float a=texture(detail,vec2(uv.x*.35+phase+TIME*.004,uv.y*.046+TIME*.009)).r;
	float b=texture(detail,vec2(uv.x*.74+phase-TIME*.003,uv.y*.052)).g;
	float beam=pow(max(0.,sin(uv.x*3.14159)),1.33);
	ALBEDO=tint;
	ALPHA=beam*pow(a*b*2.42,1.6)*(1.-smoothstep(.15,1.,uv.y))*smoothstep(0.,.063,uv.y)*opacity;
}
