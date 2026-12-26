shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never;
// One surface for the river and all four lakes. The opaque depth buffer
// supplies the real shoreline. The scene colour tap never sees this mesh.
uniform float running = 1.;
uniform vec2 lake;
uniform vec2 shore;
uniform vec3 sky_tint : source_color;
uniform vec3 sun_dir;
uniform float daylight;
uniform float sun_glow;
uniform float rain;
uniform bool quality;
uniform sampler2D opaque_scene : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
varying vec3 pos;
float noise_hash(vec2 xy){
 vec3 q=fract(xy.xyx*vec3(.1031,.103,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float value_noise(vec2 p){
 vec2 a=floor(p);
 vec2 f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(noise_hash(a),noise_hash(a+vec2(1.,0.)),f.x),mix(noise_hash(a+vec2(0.,1.)),noise_hash(a+vec2(1.)),f.x),f.y);
}
float eye_depth(vec2 uv, mat4 inv) {
 float d=textureLod(depth_tex,uv,0.).x;
 #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 d=d*2.-1.;
 #endif
 return 1./max(.0001,d*inv[2].w+inv[3].w);
}
vec3 scene(vec2 uv){
 vec3 c=textureLod(opaque_scene,uv,0.).rgb;
 return OUTPUT_IS_SRGB?c:pow(max(vec3(0.),c),vec3(.45455));
}
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float t=TIME;
 VERTEX.y+=.023*sin(pos.x*1.35+t*1.64 + pos.z*.68)+.021*cos(pos.z*2.7+t*.74+pos.x*.23);
}
void fragment(){
 vec2 x=pos.xz;
 float dist=length(VERTEX);
 float near_factor=1.-smoothstep(15.,70.,dist);
 vec2 p=x*vec2(1.,1.84)+TIME*vec2(.45+running*.68,.17);
 float a=value_noise(p*.69+value_noise(p*.2));
 float b=value_noise(p*vec2(1.6,2.1)-TIME*vec2(.45,.7)+a*1.35);
 float c=value_noise(p*vec2(3.9,6.1)+b*2.5);
 vec2 slopes=vec2(.105*(a-.5)+.044*(c-.5),.17*(b-.5)+.064*(c-.5))*(.38+.62*near_factor);
 if(rain>.0 && dist<50.){
  vec2 q=x*1.83;
  float cycle=fract(TIME*1.52+noise_hash(floor(q)));
  vec2 ring=fract(q)-.5;
  slopes+=sin((length(ring)-cycle*.436)*76.)*ring*(1.-cycle)*.25*(1.-smoothstep(.0,.11,abs(length(ring)-cycle*.436)));
 }
 vec3 n=normalize(vec3(slopes.x,1.,slopes.y));
 vec3 v=normalize(CAMERA_POSITION_WORLD-pos);
 vec3 ray=reflect(-v,n);
 float fres=pow(max(0.,1.-max(0.,dot(n,v))),3.);
 float ground=max(.0,eye_depth(SCREEN_UV,INV_PROJECTION_MATRIX)+VERTEX.z);
 float height=ground*max(.09,v.y);
 vec3 reflected=mix(sky_tint,vec3(.11,.35,.53)*daylight,smoothstep(.04,.77,ray.y));
 vec2 uv=SCREEN_UV+slopes*.056*near_factor;
 // Short ray march towards the far bank, with a sky fallback beyond the frame.
 if(dist<99. && ray.y>-.04) {
  vec3 r=(VIEW_MATRIX*vec4(ray,0.)).xyz;
  float t=.05;
  for(int i=0;i<18;i++){
   if(!quality && i>=10)break;
   t+=.16+.044*float(i*i)*(quality?1.:2.2);
   vec3 test=VERTEX+t*r;
   vec4 clip=PROJECTION_MATRIX*vec4(test,1.);
   if(clip.w<.01)break;
   vec2 proj=clip.xy/clip.w*.5+.5;
   float border=min(min(proj.x,proj.y),min(1.-proj.x,1.-proj.y));
   if(border<=.0)break;
   float dz=-test.z-eye_depth(proj,INV_PROJECTION_MATRIX);
   if(dz>=0.){
    float w=(1.-smoothstep(.7,1.3+.36*t,dz))*smoothstep(.0,.074,border);
    reflected=mix(reflected,scene(proj),w*.93);
    break;
   }
  }
 }
 float shine=pow(max(0.,dot(ray,sun_dir)),344.)*sun_glow;
 vec3 deep=mix(vec3(.032,.21,.227),vec3(.07,.41,.42),.30+.7*a);
 vec3 body=mix(vec3(.32,.68,.59),deep,smoothstep(.04,1.82,height))*(.20+.80*daylight);
 float reveal=1.-smoothstep(.0,1.9,height);
 body=mix(body,scene(uv),reveal*.52);
 vec3 surface=mix(body,reflected,.26+.61*fres);
 float boundary=running>.5?abs(x.y-22.)/4.18:length((x-lake)/shore);
 if(running>.5 && x.x>=-146. && x.x<=-100.) {
  float side = abs(x.y-22.)<4. ? 46. : min(x.x+146., -100.-x.x);
  float rim = min(side,min(x.y-4.,44.-x.y));
  boundary = 1.-max(0.,rim)*.133;
 }
 float edge=1.-smoothstep(.0,.24,height);
 float bubbles=smoothstep(.38,.66,c*.76+b*.39);
 float foam=max(edge,smoothstep(.947,.99,boundary+b*.027)*.57);
 surface+=vec3(.55,.65,.59)*foam*bubbles*(.32+.68*daylight);
 surface+=vec3(1.,.839,.507)*(shine*1.21+smoothstep(.64,.74,c*b)*fres*.33*daylight);
 surface=mix(surface,sky_tint,smoothstep(42.,203.,dist)*.66);
 ALBEDO=OUTPUT_IS_SRGB?surface:pow(surface,vec3(2.2));
 ALPHA=1.;
}
