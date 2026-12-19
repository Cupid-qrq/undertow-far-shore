shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform sampler2D bark : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D mulch : source_color,repeat_enable,filter_linear_mipmap;
uniform vec4 base:source_color=vec4(.0,.26,.131,1.);
uniform vec4 tip:source_color=vec4(.47,.646,.223,1.);
uniform float motion=.08;
uniform float curl=.45;
uniform float emission=.0;
uniform int type=0;
varying vec3 pos;
varying float rise;
varying float seed;
varying float ao;
varying float age;
varying vec3 N;

void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    pos=p;
    rise=clamp(VERTEX.y*.021,0.,1.);
    seed=UV2.y;
    ao=UV2.x;
    age=fract(MODEL_MATRIX[3].x*2.23-MODEL_MATRIX[3].z*.525);
    N=MODEL_NORMAL_MATRIX*NORMAL;
    float phase=TIME*(1.44+.38*seed)+dot(p.xz,vec2(.411,.381));
    if (type!=0) {
        float t=clamp(UV.y,.0,1.);
        float wave=sin(phase)*.6+sin(phase*1.89+age*6.28)*.25+cos(phase*3.28+p.y)*.11;
        float f=wave*motion*mix(.21,1.,t);
        VERTEX.xyz+=vec3(f,f*.23*cos(phase),f*.31+motion*.24*t*sin(phase*2.7));
    }
}

void fragment(){
    if (!FRONT_FACING){NORMAL=-NORMAL;}
    vec2 xy=(pos.xz+pos.y*.27);
    vec3 n=texture(grain,xy*.127).rgb;
    vec3 m=texture(grain,xy*.787).rgb;
    float damp=1.-smoothstep(.0,5.,pos.y);
    if(type==0){
        vec2 tex=UV*vec2(.289,.174)+vec2(.01,.0)*cos(UV.y*.75);
        vec3 wood=texture(bark,tex).rgb;
        vec3 top=texture(mulch,xy*.23).rgb;
        float moss=smoothstep(.28,.69,n.r*.43+n.y*.12+normalize(N).y*.36+m.g*.31+.13*damp-.132);
        vec3 body=wood*vec3(1.32,1.53,1.46);
        vec3 crust=vec3(.071,.121,.021)*(.42+1.56*n.r)+top*vec3(.188,.391,.231);
        ALBEDO=mix(body,crust,moss)*(.79+.41*m.r)*(.42+.68*ao)*(.82+.26*seed);
        ROUGHNESS=.53+.26*n.b-.13*damp;
        NORMAL_MAP=texture(relief,tex).rgb;
        NORMAL_MAP_DEPTH=1.43;
        SPECULAR=.34;
    } else {
        vec2 uv=UV;
        float vein=abs(uv.x-.5);
        float center=1.-smoothstep(.0,.021,vein);
        float veins=sin((uv.y-vein*.59+sin(vein*4.)*.029)*99.);
        float small=smoothstep(.86,1.,veins);
        float blade=uv.y;
        float variation=seed*.48+age*.22+n.r*.3;
        float stripe=.78+.22*abs(sin((uv.x+uv.y*.1)*12.566));
        float f=clamp(seed*.41+age*.28+m.r*.26+rise*.21+blade*.236-.17,.0,1.);
        vec3 color=mix(base.rgb,tip.rgb,f);
        color*=.75+.46*n.g+center*.41+small*.12;
        color*=mix(.571,1.175,ao)*mix(1.,stripe,curl);
        color+=vec3(.085,.143,.031)*pow(vein*2.,12.)*curl;
        ALBEDO=color;
        ROUGHNESS=.34+.35*variation;
        NORMAL=normalize(NORMAL+TANGENT*veins*.096+BINORMAL*small*.042);
        BACKLIGHT=ALBEDO*1.16+vec3(.026,.033,.007);
        EMISSION=color*emission*(.58+.34*ao);
        SPECULAR=.286;
    }
    AO=.47+.53*ao;
    AO_LIGHT_AFFECT=.52;
}
