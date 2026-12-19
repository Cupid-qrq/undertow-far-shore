// The machine coating chars along pre-baked worn edges and returns to
// streaks of phosphorescence. Kept separate so intact objects can use early Z.
shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D atlas:filter_nearest,repeat_disable;
uniform sampler2D patina:filter_linear_mipmap,repeat_enable;
uniform vec4 paint:source_color;
uniform vec4 enamel:source_color;
uniform vec4 inlay:source_color;
uniform vec4 salt:source_color;
instance uniform float spent=0.;
varying vec3 coat;
varying vec3 local;
varying vec3 metal;
void vertex(){
    int index=int(clamp(floor(UV.x*64.),0.,63.));
    coat=texelFetch(atlas,ivec2(index,0),0).rgb;
    if(index==7){coat=enamel.rgb;}
    if(index==9){coat=paint.rgb;}
    if(index==30){coat=inlay.rgb;}
    local=VERTEX;
    metal=texelFetch(atlas,ivec2(index,1),0).xyz;
}
void fragment(){
    vec2 uv=local.yz+vec2(local.x*.64,local.x*.31);
    vec3 scale_a=texture(patina,uv*1.63).rgb;
    vec3 scale_b=texture(patina,uv*3.17).rgb;
    float crystalline=.68*scale_a.r+.32*scale_b.g;
    float fade=smoothstep(.53,.998,spent);
    float shore=crystalline*.775+UV2.x*.11+scale_a.g*.23-fade*1.214;
    float veil=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
    if(shore<.0 || length(VERTEX)<.24+veil*.92){discard;}
    float smoke=smoothstep(.23,.78,scale_a.r*.78+scale_b.b*.22);
    float heat=(1.-smoothstep(.0,.43,spent));
    float rim=smoothstep(.33,.71,UV.y+scale_b.r*.13);
    float cover=mix(.263,.79,smoke)*mix(.48,1.,UV2.x);
    ALBEDO=mix(coat,vec3(.143,.125,.108),rim)*cover;
    METALLIC=clamp(metal.y+.27,.0,.93);
    ROUGHNESS=clamp(metal.x+.22,.16,.87);
    EMISSION=inlay.rgb*metal.z*heat*.39+salt.rgb*(heat*rim*.99+heat*smoke*.37);
    EMISSION+=salt.rgb*2.16*(1.-smoothstep(.0,.076,shore))*smoothstep(.0,.13,fade);
}
