shader_type spatial;
render_mode cull_disabled;
uniform vec4 fabric:source_color=vec4(1.,.22,.04,1.);
void vertex(){
	float weight=UV.y*UV.y;
	float k=TIME*3.5+MODEL_MATRIX[3].x;
	VERTEX.z+=(sin(k+UV.y*10.+UV.x*1.4)*.24+sin(2.31*k+UV.y*22.)*.07)*weight;
	VERTEX.x+=weight*(.28+.22*sin(1.6*k+UV.y*8.));
}
void fragment(){
	float stripe=step(.82,UV.y)*step(UV.y,.85)+step(.87,UV.y)*step(UV.y,.89);
	float brand=1.-smoothstep(.015,.022,abs(length((UV-vec2(.5,.24))*vec2(1.,3.))-.27));
	ALBEDO=mix(fabric.rgb,vec3(.9,.85,.68),stripe+brand)*(.83+.17*sin(UV.y*23.+TIME*3.5));
	ROUGHNESS=.85;
	BACKLIGHT=ALBEDO*.35;
}
