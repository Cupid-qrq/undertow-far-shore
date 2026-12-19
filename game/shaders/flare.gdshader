shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform vec3 glow:source_color=vec3(1.,.2,.1);
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.),vec4(INV_VIEW_MATRIX[1].xyz*length(MODEL_MATRIX[1].xyz),0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment(){
	vec2 offset=UV*2.-1.;
	float r=length(offset);
	float v=exp(-r*4.7)*1.12+exp(-r*13.)*1.44+exp(-abs(offset.y)*88.)*exp(-abs(offset.x)*4.1)*.5;
	ALBEDO=glow*v;
	ALPHA=1.-smoothstep(.6,1.,r);
}
