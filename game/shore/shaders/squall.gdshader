shader_type spatial;
// Wind-advected periodic 3D lattice. The camera only recentres the cell origins.
// An instance entering one face is a true neighbour, even at high rail speed.
render_mode unshaded, cull_disabled, depth_draw_never, skip_vertex_transform, shadows_disabled;
uniform float age=0.;
uniform vec3 field=vec3(50.,27.,50.);
uniform vec3 drift=vec3(2.,-23.,.37);
uniform vec2 meters=vec2(.016,.71);
uniform vec3 color_a:source_color=vec3(.39,.67,.98);
uniform vec3 color_b:source_color=vec3(.91,.84,.86);
uniform float opacity=.26;
uniform float scatter=.0;
uniform float rain_mask=.0;
uniform float car_mask=.0;
uniform float ice_mask=.0;
uniform float energy=1.;
uniform float storm=1.;
uniform int mode=0;
varying vec4 shade;
varying float shape;

float rain_cover(vec3 p){
    // Open street, station and covered cinema. Only near-surface particles
    // are masked, so rain is still visible past the roof line.
    bool low = p.y<17.4;
    bool indoors = p.z < -122.5 && p.z > -158.7 && abs(p.x+31.5)<13.3;
    bool platform = p.z< -191.1 && p.z> -210.9 && abs(p.x+13.)<29.32;
    bool pier = p.z>6.34 && p.z<23.72 && abs(p.x)<8.;
    bool bridge = p.y<8.44 && p.z< -51.38 && p.z> -55.43 && abs(p.x)<10.7;
    return (low && (indoors || platform || pier || bridge)) ? 0. : 1.;
}
void vertex(){
    vec4 seed=INSTANCE_CUSTOM;
    float phase=seed.w*6.2831853;
    float life=age*(.763+.36*seed.y);
    vec3 wind=drift*vec3(storm,1.,storm);
    vec3 diff=seed.xyz*field+wind*life;
    float tumble=phase+life*(.56+1.86*seed.z);
    vec3 shake=vec3(sin(tumble*.93+phase),cos(phase+age*.78+seed.x*23.),cos(tumble+.13));
    diff+=shake*scatter;
    vec3 eye=INV_VIEW_MATRIX[3].xyz;
    vec3 rel=mod(diff-eye+field*.5,field)-field*.5;
    vec3 p=rel+eye;
    vec3 f=abs(rel)*2./field;
    float weight=smoothstep(.45,2.74,length(rel))*(1.-smoothstep(.74,.999,max(f.x,max(f.y,f.z))));
    if (rain_mask>.5){weight*=rain_cover(p);}
    if(ice_mask>.5 && p.y<35. && length(p.xz-vec2(.0,-237.4))<21.4){weight=.0;}
    if(car_mask>.5 && p.y<5.64 && abs(p.x)<3.36 && p.z> -26.24 && p.z<19.21){weight=0.;}
    vec3 pos=mat3(VIEW_MATRIX)*rel;
    vec2 screen_dir=(mat3(VIEW_MATRIX)*(wind+shake*.19)).xy;
    vec2 axis=screen_dir/max(length(screen_dir),.00001);
    if (mode==1){axis=vec2(sin(tumble),cos(tumble));}
    if (mode==2){axis=vec2(0.,1.);}
    vec2 lateral=vec2(axis.y,-axis.x);
    vec2 sz=meters*(.49+seed.w*.95);
    if(mode==0){
        sz.x+=.00034*length(rel);
        sz.y*=clamp(length(screen_dir)/length(wind),.17,1.);
    }
    if(mode==1){sz.x*=.52+.48*sin(tumble*1.29);}
    pos.xy+=(lateral*VERTEX.x*sz.x+axis*VERTEX.y*sz.y);
    VERTEX=pos;
    float light=.83+.17*cos(phase+life*4.5);
    shade=vec4(mix(color_a,color_b,seed.x)*energy,weight*(.39+.76*seed.w)*opacity*light);
    shape=seed.w;
}
void fragment(){
    vec2 d=abs(UV-.5)*2.;
    float soft=1.-smoothstep(.2,1.,length(d));
    if (mode==0){soft=(1.-smoothstep(.18,1.,d.x))*(1.-d.y*d.y);}
    if (mode==1){soft=1.-smoothstep(.54,.96,length(d));}
    ALBEDO=shade.rgb;
    ALPHA=shade.a*soft;
}
