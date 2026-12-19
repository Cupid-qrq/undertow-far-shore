shader_type spatial;
render_mode blend_add,cull_disabled,depth_draw_never,unshaded,shadows_disabled;
uniform vec3 radiance:source_color;
uniform float intensity = .355;
void vertex(){
	vec3 up = vec3(0.,1.,0.);
	vec3 z = normalize(CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz);
	vec3 x = normalize(cross(up,z));
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(x*length(MODEL_MATRIX[0].xyz),0.),vec4(up*length(MODEL_MATRIX[1].xyz),0.),vec4(z,0.),MODEL_MATRIX[3]);
}
void fragment(){
	float e=abs(UV.x-.5);
	float shaft=1.-smoothstep(.005,.46,e);
	float rays=pow(abs(cos(UV.x*51.+TIME*1.332)),6.);
	ALBEDO=radiance;
	ALPHA=intensity * (shaft*shaft+.25*rays)*smoothstep(.0,.65,UV.y)*smoothstep(.0,.2,1.-UV.y);
}
