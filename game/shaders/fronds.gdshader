shader_type spatial;
render_mode cull_disabled;
varying float strength;
void vertex(){
	float t=TIME*.736+MODEL_MATRIX[3].x;
	float a=1.-UV.y;
	strength=a;
	VERTEX.x*=.18+.82*sin(3.14159*pow(a,1.42));
	VERTEX.x+=a*(sin(t+a*4.87)*.55+.162*sin(t*3.+a*7.37));
	VERTEX.z+=a*.73*cos(t*1.3+a*3.244);
}
void fragment(){
	float vein=abs(.5-UV.x);
	ALBEDO=mix(vec3(.001,.009,.017),vec3(.007,.084,.056),strength)*(.47+vein+exp(-70.*vein));
	ROUGHNESS=.52;
	EMISSION=vec3(.0,.028,.021)*strength;
}
