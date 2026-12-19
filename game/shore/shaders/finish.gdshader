shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D atlas : filter_nearest,repeat_disable;
uniform sampler2D wear_map : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D fine_map : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D patina : filter_linear_mipmap, repeat_enable;
uniform float grain_scale=1.;
uniform float distressed=.67;
uniform float luminosity=1.;
uniform vec4 paint:source_color=vec4(.942,.25,.08,1.);
uniform vec4 inlay:source_color=vec4(.13,.962,1.,1.);
uniform vec4 enamel:source_color=vec4(.826,.872,.856,1.);
uniform float heat=0.;
uniform float charged=0.;
uniform float impact=0.;
uniform float gloss=1.;
uniform float focus=0.;
varying vec3 at;
varying vec3 curvature;
varying vec4 material;
varying vec4 response;
varying float aperture;
varying float coating;
varying float hot;

void vertex(){
    int index=int(clamp(floor(UV.x*64.),0.,63.));
    material=texelFetch(atlas,ivec2(index,0),0);
    response=texelFetch(atlas,ivec2(index,1),0);
    if (index==9){material.rgb=paint.rgb;}
    if (index==7){material.rgb=enamel.rgb;}
    if (index==30){material.rgb=inlay.rgb;}
    hot=(index==30||index==31||index==44||index==26)?1.:0.;
    curvature=abs(NORMAL);
    at=VERTEX*grain_scale;
    aperture=UV2.x;
    coating=UV.y;
}

void fragment(){
    float rough=response.x;
    float metal=response.y;
    float light=response.z;
    float layer=response.w;
    vec3 n=normalize(curvature);
    vec3 w=pow(n,vec3(5.));
    w/=max(.001,w.x+w.y+w.z);
    vec3 t=at*1.73;
    vec3 texture_a=texture(wear_map,t.zy).rgb*w.x+texture(wear_map,t.xz).rgb*w.y+texture(wear_map,t.xy).rgb*w.z;
    vec2 coords=t.zy+t.xy*.82;
    vec3 scratch=texture(patina,coords*.64).xyz;
    vec3 detail=texture(patina,coords*2.11).xyz;
    float spots=smoothstep(.41,.68,scratch.b*.37+scratch.g*.31+detail.r*.32);
    float oxidation=clamp(texture_a.r*1.63,.0,.88);
    float exposed=clamp(coating*1.16+smoothstep(.6,.76,scratch.x*.57+detail.y*.43)*.14,.0,1.);
    float edge=exposed*mix(1.,smoothstep(.34,.64,detail.g),distressed);
    float mark=mix(1.,1.28,.53-UV2.y);
    float matt=(1.-step(.01,light));
    float leather=step(1.4,layer)*(1.-step(2.5,layer));
    float bare=step(.45,layer)*(1.-step(1.4,layer));
    float glazing=step(2.7,layer);
    float scuff=clamp(oxidation*.33+spots*.35+.135*scratch.r,0.,1.)*distressed;
    vec3 paint_color=material.rgb*mark;
    paint_color*=1.+(scratch.x-.5)*.24*distressed;
    vec3 coat=mix(paint_color,paint_color*(.81+texture_a*.88)+texture_a*.085,scuff*1.42);
    float chipped = (1.-leather)*(1.-glazing)*bare*smoothstep(.16,.81,edge)*distressed;
    vec3 steel=vec3(.34,.34,.332)*(.47+.73*detail.g);
    coat=mix(coat,steel,chipped);
    if(leather>.5) {
        vec3 micro=texture(fine_map,coords*2.92).rgb;
        coat*=.68+.64*micro.g;
        rough+=.27*(micro.x-.51);
        NORMAL=normalize(NORMAL+vec3(dFdx(micro.x),dFdy(micro.x),0.)*.43);
    }
    if(glazing>.5){
        float rim=pow(1.-clamp(dot(VIEW,NORMAL),.0,1.),2.8);
        coat+=rim*inlay.rgb*.19;
    }
    float occlusion=mix(.21,1.,pow(clamp(aperture,0.,1.),1.3));
    coat=coat*(.44+.56*occlusion);
    vec3 dye=mix(material.rgb,vec3(1.,.079,.011),hot*heat);
    ALBEDO=mix(coat,dye,.86*(1.-matt));
    ROUGHNESS=clamp((rough+focus*.088+scuff*.24-.058+(detail.b-.5)*.14)*gloss,.08,.97);
    METALLIC=clamp(metal+chipped*.55,0.,1.);
    SPECULAR=.43-focus*.18;
    AO=occlusion;
    AO_LIGHT_AFFECT=.56;
    EMISSION=dye*light*(luminosity+hot*charged*(.632+.169*sin(TIME*8.)))+ALBEDO*focus*.255;
    EMISSION+=vec3(1.,.39,.21)*impact*1.53;
}
