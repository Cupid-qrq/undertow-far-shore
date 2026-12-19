shader_type sky;
uniform sampler2D backdrop: source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D sea:filter_linear_mipmap,repeat_enable;
uniform float longitude=-.12;
uniform vec3 sun_dir=vec3(-.48,.48,-.49);
uniform float gain=1.1;
uniform float breaking=.0;
uniform vec3 seabed:source_color=vec3(.028,.201,.236);
uniform vec3 lightwater:source_color=vec3(.22,.83,.81);
uniform vec3 noon:source_color=vec3(.977,.97,.83);

void sky(){
    vec3 d=normalize(EYEDIR);
    float h=asin(clamp(d.y,-1.,1.));
    float a=atan(d.x,-d.z)-longitude;
    float u=fract(a/TAU+.5);
    float v=clamp(.63-h*.47,.0,.992);
    float k=clamp(min(u,1.-u)*2.,.0,1.);
    float x=u+sin((u-.5)*TAU)*.57/TAU;
    vec3 s=texture(backdrop,vec2(x,v)).rgb;
    vec3 edge=texture(backdrop,vec2(.01,v)).rgb*.43+texture(backdrop,vec2(.99,v)).rgb*.57;
    s=mix(edge,s,smoothstep(.0,.134,k));
    vec2 y=d.xz/max(.11,d.y+.12);
    float t=0.;
    if(!AT_CUBEMAP_PASS){t=TIME*.017;}
    vec3 f=texture(sea,y*.31+vec2(t,-t*.61)).rgb;
    vec3 b=texture(sea,y*vec2(.831,.336)-vec2(t*.61,t*.94)).rgb;
    vec3 c=texture(sea,y*2.2+f.rg*.126+vec2(.0,t*1.7)).rgb;
    vec3 m=texture(sea,y*1.334+b.xy*.24+vec2(t*.54,.0)).rgb;
    float cap=smoothstep(.029,.316,h+f.r*.094-.163+breaking*.23);
    float warp=abs(m.r-.51)+abs(c.g-.47)*.39;
    float band=1.-smoothstep(.017,.078,warp);
    float ripple=pow(clamp(c.r*.44+m.x*.193+f.x*.46+b.z*.29,.0,1.),4.);
    float sun=max(.0,dot(d,sun_dir));
    vec3 wet=mix(lightwater,seabed,smoothstep(.13,.941,d.y+f.b*.21-b.x*.23));
    wet*=.427+.944*f.b+.76*ripple;
    wet+=mix(vec3(.28,.62,.65),noon,.61)*band*.53;
    wet+=noon*(pow(sun,19.)*(.47+1.14*ripple)+pow(sun,86.)*.93);
    wet=mix(wet,s,.267+.49*(1.-smoothstep(.0,.43,h)));
    s=mix(s,wet,cap);
    s=mix(s,noon,.46*(1.-smoothstep(.0,.08,abs(d.y))));
    s=mix(s,vec3(.52,.617,.734),smoothstep(.59,1.7,-d.y));
    COLOR=s*gain;
}
