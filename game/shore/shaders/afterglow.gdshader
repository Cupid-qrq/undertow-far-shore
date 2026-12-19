shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 color_start : source_color=vec3(.09,.72,1.);
uniform vec3 color_end : source_color=vec3(.2,1.,.92);
uniform float luminance=1.;
uniform float force=.0;
void fragment(){
    float along=clamp(UV.x,0.,1.);
    float fade=(1.-along)*(1.-along);
    float outer=smoothstep(.0,.043,UV.y)*(1.-smoothstep(.047,.077,UV.y));
    float lines=.51+.32*sin(UV.y*66.+UV.x*4.)+.17*sin(UV.y*121.-4.*UV.x);
    float head=(1.-smoothstep(.012,.36,UV.y))*(.273+lines*.27);
    float glimmer=(1.-smoothstep(.0,.014,abs(UV.y-.284)))*.43;
    float edge=smoothstep(.0,.013,UV.y)*(1.-smoothstep(.0,.92,UV.y));
    vec3 tint=mix(color_start,color_end,UV.y+along*.36);
    ALBEDO=tint*(.68+head*1.14+outer*1.63+glimmer)+vec3(.36,.41,.51)*outer;
    ALPHA=clamp((head+outer+glimmer+(.17+.32*force)*edge*lines)*fade*edge*luminance,0.,.817);
}
