shader_type spatial;
render_mode unshaded, cull_front, blend_add, depth_draw_never, shadows_disabled;
uniform vec4 tint : source_color=vec4(1.,.65,.32,.4);
uniform float reach=64.;
uniform float radius=4.;
uniform float source_radius=.47;
varying vec3 obj;
varying vec3 eye;
void vertex(){
    obj=VERTEX;
    eye=(inverse(MODELVIEW_MATRIX)*vec4(0.,0.,0.,1.)).xyz;
}
void fragment(){
    float h=length(obj.xz);
    float along=clamp(-obj.y/reach+.5,0.,1.);
    vec3 to_eye=eye-obj;
    vec2 axis=normalize(to_eye.xz);
    float dist=length(obj.xz-dot(obj.xz,axis)*axis);
    float falloff=pow(1.-along,1.44);
    float core=clamp(1.-dist/mix(source_radius,radius,along),0.,1.);
    ALBEDO=tint.rgb*(1.3+2.4*pow(1.-along,16.));
    ALPHA=clamp(tint.a*core*core*falloff,0.,1.);
}
