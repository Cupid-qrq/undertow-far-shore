shader_type sky;
uniform sampler2D backdrop : source_color,filter_linear_mipmap,repeat_disable;
uniform float longitude=.0;
uniform float stretch=1.32;
uniform float height=.56;
uniform float horizon=.789;
uniform float gain=1.;
uniform vec3 zenith:source_color=vec3(.021,.046,.27);
uniform vec3 dusk:source_color=vec3(.121,.176,.28);
uniform vec3 sun_dir=vec3(.5,.29,-.87);
uniform float storm=.0;

float ribbon(vec3 d,float facet,float amplitude,float at,float period) {
    float h=asin(clamp(d.y,-1.,1.));
    float a=atan(d.z,d.x);
    float low=at+.12*cos(a*3.+period*.13)+.042*sin(a*7.-period*.115)+.057*sin(a*11.-period*.06);
    float v=h-low;
    float fringe=.51+.119*cos(a*61.+sin(a*23.)*5.-period)+.14*sin(a*117.+period*.81+sin(a*11.));
    float w=smoothstep(-.082,.011,v+.057*fringe)*exp(-abs(v)*facet);
    return w*amplitude*(.47+.64*fringe);
}
void sky(){
    vec3 d=normalize(EYEDIR);
    float h=asin(clamp(d.y,-1.,1.));
    float a=atan(d.x,-d.z)-longitude;
    float u=fract(a/TAU+.5);
    float v=horizon-height*h;
    float x=u+sin((u-.5)*TAU)*(stretch-1.)/TAU;
    float f=clamp(min(u,1.-u)*2.,0.,1.);
    vec3 col=texture(backdrop,vec2(x,v)).rgb;
    vec3 join=(texture(backdrop,vec2(.012,v)).rgb+texture(backdrop,vec2(.988,v)).rgb)*.5;
    col=mix(join,col,smoothstep(.0,.09,f));
    float sun=max(dot(sun_dir,d),.0);
    col+=vec3(.32,.46,.72)*(pow(sun,42.)*.17+pow(sun,345.)*.37+smoothstep(.99936,.99954,sun)*1.61);
    if(!AT_CUBEMAP_PASS) {
        float t=TIME*.54;
        col+=ribbon(d,13.,.044,.631,t)*vec3(.073,1.23,.773);
        col+=ribbon(d,8.,.031,.525,t+.427)*vec3(.71,.197,.69);
        col*=.986+.034*cos(a*46.+h*11.-t*.35);
    }
    col=mix(col,zenith,smoothstep(.87,1.56,h));
    col=mix(dusk,col,smoothstep(-.36,-.01,h));
    col=mix(col,dusk,.77*storm);
    COLOR=col*gain;
}
