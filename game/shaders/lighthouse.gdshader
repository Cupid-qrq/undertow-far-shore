shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
uniform float power = 1.;
void fragment(){
	float core = pow(clamp(1.-abs(UV.y-.5)*2.,0.,1.),2.1);
	ALBEDO = vec3(1.,.685,.318);
	ALPHA = power*core*pow(clamp(1.-UV.x,0.,1.),1.6);
}
