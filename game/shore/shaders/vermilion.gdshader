shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float tide=.0;
uniform vec3 heart:source_color=vec3(.99,.183,.043);
uniform vec3 crown:source_color=vec3(.97,.045,.043);
void fragment(){
    vec2 p=UV-.5;
    float r=length(p);
    if(r>.499)discard;
    float ink=smoothstep(.0,.109,abs(sin(p.y*92.+1.11*sin(p.x*5.31))))*.13;
    vec3 s=mix(crown,heart,smoothstep(-.5,.5,p.y))*(.971+ink);
    s+=vec3(.79,.226,.054)*smoothstep(.0,.74,p.y);
    s=mix(s,vec3(.029,.071,.113),smoothstep(.02,.099,tide-r));
    ALBEDO=s;
}
