shader_type sky;
// Cloud layer projected onto the sky independently of player movement.
uniform vec3 zenith : source_color;
uniform vec3 haze : source_color;
uniform vec3 sun_vector;
uniform vec3 moon_vector;
uniform float coverage;
uniform float daylight;
uniform float ember;
float dice(vec2 p) {
 vec3 q=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float noise2(vec2 uv) {
 vec2 l=floor(uv);
 vec2 f=fract(uv);
 f=f*f*(3.-2.*f);
 return mix(mix(dice(l),dice(l+vec2(1.,0.)),f.x),mix(dice(l+vec2(0.,1.)),dice(l+vec2(1.)),f.x),f.y);
}
float layer(vec2 p){
 mat2 r=mat2(vec2(.84,-.54),vec2(.54,.84));
 float d=0.;
 float a=.51;
 for(int i=0;i<6;i++) {
   d+=noise2(p)*a;
   p=2.09*r*p;
   a*=.5;
 }
 return d;
}
void sky(){
 vec3 v=EYEDIR;
 float h=max(.01,v.y);
 vec3 col=mix(haze,zenith,pow(clamp(1.28*h,0.,1.),.58));
 if(v.y>.012) {
    vec2 p=v.xz*1.12/(h+.068)+vec2(.008*TIME,-.0019*TIME);
    float n=layer(p);
    float shadow=layer(p+sun_vector.xz*.099);
    float phase=clamp(dot(v,sun_vector),0.,1.);
    float edge=pow(phase,12.)*.25;
    float den=smoothstep(.454-.26*coverage,.695-.24*coverage,n);
    float shade=clamp(.99-(shadow-.49)*1.61+1.23*(n-shadow)-coverage*.28,0.,1.);
    vec3 ivory=mix(vec3(.99,.979,.935),vec3(1.,.616,.342),ember);
    vec3 vapor=mix(vec3(.427,.533,.614),ivory,shade);
    vapor=mix(vec3(.15,.202,.294),vapor,daylight);
    col=mix(col,vapor,den*smoothstep(.01,.123,h)*.95);
    float transmission=clamp((1.-.86*den)*(1.13-coverage),.0,1.);
    float disc=1.-smoothstep(.021,.023,length(v-sun_vector));
    col+=vec3(1.,.642,.352)*daylight*transmission*(.72*edge+pow(phase,224.)*.57);
    col+=vec3(1.,.939,.741)*transmission*(.9*daylight*disc+pow(phase,1500.)*.34*daylight);
    col+=vec3(.58,.258,.074)*pow(phase,8.)*ember*(1.-den)*(.81-h);
    if(daylight<.46){
      float a=length(v-moon_vector);
      float maria=layer(v.xz*86.+v.y*53.);
      float intensity=(1.-smoothstep(.024,.026,a))*(.81+.35*maria);
      col+=vec3(.692,.844,1.)*transmission*(intensity+.17*exp(-a*12.))*(1.-smoothstep(.0,.46,daylight));
    }
 }
 COLOR=col;
}
