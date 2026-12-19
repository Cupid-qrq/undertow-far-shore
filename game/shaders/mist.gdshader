shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,depth_draw_never;
uniform sampler2D detail:repeat_enable,filter_linear_mipmap;
uniform vec3 shade:source_color=vec3(.64,.78,.84);
uniform float opacity=.49;
uniform float drift=.016;
varying float phase;
void vertex(){
	phase=fract(MODEL_MATRIX[3].x*.7131+MODEL_MATRIX[3].z*.831);
	VERTEX.y+=.023*sin(TIME*1.4+phase*9.);
}
void fragment(){
	vec2 q=UV-.5;
	float v=1.-smoothstep(.14,.498,length(q));
	float haze=texture(detail,UV*vec2(1.42,.37)+vec2(phase-TIME*drift,.001*TIME)).r;
	float edge=texture(detail,UV*vec2(1.11,.64)+vec2(phase-TIME*.72*drift,phase+.006*TIME)).g;
	ALBEDO=shade;
	ALPHA=opacity*v*pow(clamp(haze*edge*2.41,.01,1.0),1.36);
}
