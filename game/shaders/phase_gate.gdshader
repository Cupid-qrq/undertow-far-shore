shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform vec3 tint:source_color = vec3(.16,.924,.85);
uniform float broken = .0;
void fragment(){
	float y = UV.y; float x = UV.x;
	float line = 1.-smoothstep(.014,.088,abs(fract(y*24.+TIME*.88)-.5));
	float contour=pow(1.-4.*x*(1.-x),4.) + pow(1.-4.*y*(1.-y),4.);
	float signal = 1.-smoothstep(.006,.083,abs(fract(x + y*.4 - TIME*.34)-.5));
	ALBEDO = tint;
	ALPHA = .024+line*.048+contour*.267+broken*(.028+signal*.181+line*.046);
}
