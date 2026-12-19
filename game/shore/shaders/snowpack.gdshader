shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D powder:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D grains:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D shelf:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D striae:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D rock:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D chips:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform float gust=.0;
varying vec3 position;
varying vec3 normal;
varying vec4 paths;

vec2 hash(vec2 cell){
    vec2 h=vec2(dot(cell,vec2(117.41,93.773)),dot(cell,vec2(233.7,41.9381)));
    return fract(sin(h)*1947.723);
}

float joints(vec2 u){
    vec2 id=floor(u);
    vec2 q=fract(u);
    vec2 dist=vec2(77.);
    for(int j=-1;j<=1;j++){
        for(int i=-1;i<=1;i++){
            vec2 offset=vec2(float(i),float(j));
            vec2 rel=offset+hash(id+offset)-q;
            float d=dot(rel,rel);
            if(d<dist.x){dist.y=dist.x;dist.x=d;}
            else if(d<dist.y){dist.y=d;}
        }
    }
    return sqrt(dist.y)-sqrt(dist.x);
}

void vertex(){
    position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    paths=COLOR;
}

void fragment(){
    vec2 p=position.xz;
    vec2 n=texture(grain,p*.022).rb;
    vec3 m=texture(grain,p*.215).rgb;
    vec2 v=p*.19;
    vec2 uv=p*.094+(n-.5)*.16;
    vec3 surface=texture(powder,v).rgb;
    vec3 snow_nt=texture(grains,v).rgb;
    vec3 land=texture(shelf,uv).rgb;
    vec3 ice_nt=texture(striae,uv).rgb;
    float lake=smoothstep(.41,.75,paths.r*.853+(.51*n.r+.36*m.g-.384)*.78);
    float stone=smoothstep(.631,.862,paths.g*.853+1.-normal.y+(m.b-.5)*.61);
    float boot=paths.b;
    vec2 off=vec2(0.);
    float crack=0.;
    vec3 dark=vec3(.009,.062,.106);
    vec3 blue=vec3(.054,.28,.42);
    float icefoam=smoothstep(.46,.756,.44*m.b+.556*n.r);
    if(lake>.0){
        float acuity=1.-smoothstep(29.,123.,length(VERTEX));
        if(acuity>.0){
            float k=joints(p*.147+n*.436+(m.xy-.5)*.082);
            crack=(1.-smoothstep(.001,.016,k))*.683+(1.-smoothstep(.01,.079,k))*.287;
            crack*=acuity;
        }
    }
    vec3 ice=mix(dark,blue,clamp(.57*n.g+.33*land.r,.0,1.));
    ice=ice*(.52+.81*land)+icefoam*vec3(.08,.167,.233)+vec3(.061,.246,.273)*crack;
    float flakes=texture(grain,p*.876).z;
    float sparkle=pow(max(.0,(flakes-.523)*2.1),5.);
    vec3 snow=surface*vec3(.71,.877,1.04)*(.744+.56*n.x+.084*flakes);
    vec2 q=vec2(p.x-p.y*.167,p.y+position.y*.66)*.228;
    vec3 surf=mix(mix(snow,ice,lake),texture(rock,q).rgb*vec3(.64,.82,1.2),stone);
    ALBEDO=surf*(1.-boot*.12);
    NORMAL_MAP=mix(mix(snow_nt,ice_nt,lake),texture(chips,q).rgb,stone);
    NORMAL_MAP_DEPTH=mix(mix(.668,.249+icefoam*.27,lake),1.166,stone);
    ROUGHNESS=mix(mix(.544+.173*m.b,.091+.21*icefoam,lake),.441,stone);
    SPECULAR=.51+.13*lake;
    METALLIC=.289*lake;
    EMISSION=(vec3(.018,.176,.226)*crack*lake+vec3(.13,.363,.481)*sparkle*.314)*(1.-stone);
    AO=.71+.29*m.g;
}
