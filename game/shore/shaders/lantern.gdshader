shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform vec4 tone:source_color=vec4(.9,.32,.17,1.);
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
varying float pulse;
void vertex(){
    pulse=sin(dot(MODEL_MATRIX[3].xz,vec2(.743,3.127))+TIME*2.266);
}
void fragment(){
    float lat=abs(UV.y-.5)*2.;
    float rib=pow(abs(cos(UV.y*PI*24.)),15.);
    float yarn=pow(abs(sin(UV.x*PI*12.)),24.);
    float rim=smoothstep(.59,.72,lat);
    float weave=texture(grain,UV*vec2(1.44,.88)).g;
    float edge=pow(max(.0,dot(VIEW,NORMAL)),1.45);
    vec3 color=mix(tone.rgb,vec3(1.,.53,.18),(.39+.07*pulse)*edge*edge);
    float value=(.805+.38*weave-rib*.29-yarn*.12-rim*.24)*(.935+.05*pulse);
    ALBEDO=color*value;
    EMISSION=color*value*(.16+1.83*edge*(1.-lat*.58));
    ROUGHNESS=.74;
}
