shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 color:source_color;
uniform float density = .5;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float outline=pow(1.-abs(dot(normalize(NORMAL),VIEW)),2.);
	float bars=smoothstep(.67,.88,fract(wp.y*36.-TIME*4.86));
	float near_view=smoothstep(1.32,3.25,length(VERTEX));
	ALBEDO=color*1.43;
	ALPHA=(.16+outline*.61+bars*.29)*near_view*density;
}
