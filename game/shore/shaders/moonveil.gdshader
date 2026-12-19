shader_type spatial;
render_mode blend_add,unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D lace:filter_linear_mipmap,repeat_enable;
uniform float age=0.;
uniform float flare=0.;
uniform vec3 glass:source_color=vec3(.18,.91,1.);
uniform vec3 tint:source_color=vec3(.99,.23,.61);
uniform bool bell=false;
varying float seed;
void vertex(){
    seed=INSTANCE_CUSTOM.x*6.2831853;
    if(bell){
        float a=atan(VERTEX.x,VERTEX.z);
        float wave=sin(age*2.69+a*12.+UV.y*4.16);
        VERTEX.xz*=1.+wave*.038+sin(age*1.67+UV.y*2.)*.061+flare*.121;
        VERTEX.y+=wave*.621*UV.y;
    } else {
        float t=UV.y;
        float wave=age*2.1+seed;
        VERTEX.x+=t*(sin(wave+t*6.51)*1.01+cos(wave+t*7.17)*1.11);
        VERTEX.z+=t*(sin(wave+t*7.72)*2.32-.66);
    }
}
void fragment(){
    float t=UV.y;
    float noise=texture(lace,vec2(UV.x*3.,UV.y*2.+age*.17)).r;
    float vein=pow(abs(sin(UV.x*3.141592*36.-t*3.+noise*4.)),7.);
    float flow=pow(abs(sin(t*5.7+age*2.7+seed*.661+noise)),7.);
    float edge=pow(1.-abs(dot(VIEW,NORMAL)),2.1);
    float rim=bell?smoothstep(.89,.996,t):(.81*abs(UV.x*2.-1.));
    ALBEDO=mix(glass,tint,smoothstep(.02,1.,t+noise*.17)+flare*.11)*(1.53+flare*.71);
    ALPHA=(.041+rim*.51+vein*.13+flow*.38+edge*.216)*(1.-smoothstep(.873,1.,t)*(bell?.27:1.))*smoothstep(.46,6.,-VERTEX.z);
}
