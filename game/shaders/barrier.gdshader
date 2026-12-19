shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled;
uniform vec3 hue:source_color=vec3(.1,.85,1.);
uniform float hit=.0;
void fragment(){
	float fresnel=pow(1.-abs(dot(normalize(NORMAL),VIEW)),2.);
	vec2 st=UV*vec2(34.,19.);
	st.x+=.5*mod(floor(st.y),2.);
	vec2 q=abs(fract(st)-.5);
	float edge=smoothstep(.458,.482,max(q.x,q.y));
	float wave=smoothstep(.91,.994,sin(UV.y*73.-TIME*4.2));
	float ripple=pow(.5+.5*cos(UV.x*12.566+TIME*3.0),2.);
	ALBEDO=hue*(1.25+hit*2.);
	ALPHA=(fresnel*.65+.026+edge*.138+.13*wave)*(ripple*.57+.49+hit*.36);
}
