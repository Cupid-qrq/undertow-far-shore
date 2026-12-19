shader_type sky;
uniform sampler2D backdrop: source_color,filter_linear_mipmap,repeat_disable;
uniform float longitude=0.;
uniform float stretch=1.23;
uniform float horizon=.647;
uniform float height=.54;
uniform vec3 sun_dir=vec3(.58,.46,-1.);
uniform float sun_gain=1.;
uniform vec3 zenith : source_color=vec3(.11,.296,.5);
uniform vec3 horizon_tint : source_color=vec3(.95,.78,.62);
uniform vec3 wash : source_color=vec3(1.);
uniform float gain=1.0;
uniform float air=.18;
uniform float dome=1.0;
void sky() {
    vec3 d=normalize(EYEDIR);
    float a=atan(d.x,-d.z)-longitude;
    float u=fract(a/TAU+.5);
    float h=asin(clamp(d.y,-1.,1.));
    float v=horizon-h*height;
    // Keep the discontinuity in the distant shaded hemisphere.
    float k=clamp(min(u,1.-u)*2.,0.,1.);
    float coord=u;
    coord=u+sin((u-.5)*TAU)*(stretch-1.)/TAU;
    vec3 s=texture(backdrop,vec2(coord,v)).rgb;
    vec3 edge=(texture(backdrop,vec2(.015,v)).rgb+texture(backdrop,vec2(.985,v)).rgb)*.5;
    s=mix(edge,s,smoothstep(0.,.07,k));
    s=mix(s,zenith,smoothstep(dome*.86,1.52*dome,h));
    s*=wash;
    float solar=max(0.,dot(d,normalize(sun_dir)));
    vec3 halo=vec3(1.,.715,.425)*sun_gain;
    vec3 sheen=halo*(pow(solar,7.)*.29+pow(solar,66.)*.83+pow(solar,850.)*.93+pow(solar,6800.)*13.);
    s+=sheen;
    s=mix(s,min(s,vec3(1.4,1.1,.99)),smoothstep(.999,.99999,solar)*.72);
    s=mix(s,horizon_tint,air*(1.-smoothstep(.01,.195,abs(d.y))));
    s=mix(zenith*.36,s,smoothstep(-.47,-.04,d.y));
    if(AT_CUBEMAP_PASS){s=min(s,vec3(1.4,1.1,.99));}
    COLOR=s*gain;
}
