shader_type spatial;
render_mode unshaded,blend_mix,cull_back,depth_prepass_alpha,shadows_disabled,fog_disabled;
uniform vec3 source:source_color=vec3(.17,.88,1.);
uniform vec3 edge:source_color=vec3(.78,1.,.96);
uniform float strength=1.;
varying vec3 wp;
varying float marker;
void vertex(){
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float metal=floor(UV.x*64.);
    marker=(metal>=26.&&metal<=32.)?1.:.0;
}
void fragment(){
    float intensity=smoothstep(.72,2.071,length(VERTEX))*strength;
    if(intensity<.014)discard;
    float rim=pow(1.-abs(dot(normalize(NORMAL),VIEW)),2.36);
    float grid=smoothstep(.84,1.,fract(wp.y*46.-TIME*1.13));
    float scan=pow(max(.0,cos(wp.y*3.74-TIME*3.61)),16.);
    float glass=.42*step(.35156,UV.x)*step(UV.x,.390625);
    float lum=grid*.237+rim*.78+marker+.32*scan;
    vec3 dim=mix(vec3(.02,.09,.17),source,.278+.441*UV2.x);
    ALBEDO=mix(dim*(.46+UV2.x*.54),edge,clamp(lum,.0,1.))*(.69+lum*1.16);
    ALPHA=clamp(.43+lum*.57+glass,.0,1.)*intensity;
}
