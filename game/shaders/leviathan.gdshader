shader_type spatial;
render_mode cull_disabled;
uniform sampler2D detail:repeat_enable,filter_linear_mipmap;
uniform vec4 dorsal:source_color=vec4(.069,.19,.26,1.);
uniform vec4 belly:source_color=vec4(.43,.67,.69,1.);
uniform float phase=0.;
uniform float speed=1.;
uniform float body=1.;
varying vec3 xyz;
varying vec3 world;
void vertex(){
	xyz=VERTEX;
	float t=TIME*speed+phase;
	float tail=smoothstep(1.,13.5,-VERTEX.x);
	float flap=smoothstep(2.,8.,abs(VERTEX.z));
	float sweep=sin(t*1.45+VERTEX.x*.127);
	VERTEX.y+=tail*2.47*sweep+(1.-tail)*cos(t*1.45)*.23+flap*sin(t*.84)*.85;
	VERTEX.z+=sin(t*.67+VERTEX.x*.16)*.93*tail;
	NORMAL.x-=tail*.25*cos(t*1.45+VERTEX.x*.127)*NORMAL.y;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec3 cloud=texture(detail,xyz.xz*.096+xyz.yy*.165).rgb;
	vec3 stain=texture(detail,xyz.xy*.061).rgb;
	float bright=smoothstep(.49,.77,cloud.x*.78+stain.y*.22);
	float s=xyz.y*.39+sin(xyz.x*.74)*.11+cloud.r*.12+xyz.x*.011;
	vec3 col=mix(belly.rgb,dorsal.rgb,smoothstep(-.33,-.21,s));
	float grooves=smoothstep(.58,.84,sin(xyz.z*16.+abs(xyz.y)*7.+xyz.x*.86));
	float jaw=smoothstep(.88,.98,cos((xyz.y+.47+.14*cos(xyz.x*.5))*2.71));
	col*=1.-.31*grooves*step(2.,xyz.x)*step(xyz.y,-.95);
	col*=1.-.74*jaw*step(4.3,xyz.x)*step(xyz.y,.0)*step(-1.1,xyz.y);
	col*=.7+.37*cloud.g+bright*.69;
	vec2 v=world.xz*.035;
	float ray=texture(detail,v+vec2(TIME*.022,TIME*.003)).x;
	float net=texture(detail,v*1.56+vec2(-TIME*.011,TIME*.019)).x;
	float light=pow(max(.0,1.-abs(ray-net)*3.),6.);
	float edge=pow(1.-abs(dot(normalize(NORMAL),VIEW)),2.7);
	ALBEDO=col*(.93+light*.59);
	ROUGHNESS=.36;
	EMISSION=vec3(.08,.43,.59)*(.24*light*(1.-step(xyz.y,.4))+edge*.48+bright*.091);
}
