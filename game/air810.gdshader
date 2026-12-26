shader_type spatial;
// Depth-aware contact shading on opaque surfaces, before foliage motes and rain.
// NDC ranges differ in OpenGL and Vulkan. Godot 4.8 uses reversed depth.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
uniform sampler2D frame_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D z_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 sun_dir = vec3(0.,1.,0.);
uniform float amber = 0.0;
uniform float daylight = 1.0;
uniform float clear_sky = 1.0;
uniform bool quality = false;
uniform float strength = 1.;
void vertex(){ POSITION=vec4(VERTEX.xy,1.,1.); }
float eye_dist(vec2 uv, mat4 inv){
 float d=textureLod(z_tex,uv,0.).x;
 #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 d=d*2.-1.;
 #endif
 return 1./max(0.0001,d*inv[2].w+inv[3].w);
}
float occlusion(vec2 uv,float z,float r,mat4 inv){
 float dz=z-eye_dist(uv,inv);
 return smoothstep(.015*r,.34*r,dz)*(1.-smoothstep(.76*r,r*2.,dz));
}
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 rgb=textureLod(frame_tex,uv,0.).rgb;
 if(!OUTPUT_IS_SRGB) rgb=pow(max(rgb,vec3(0.)),vec3(.45455));
 mat4 inv=INV_PROJECTION_MATRIX;
 float z=eye_dist(uv,inv);
 float occ=0.;
 if(z<51.){
   vec2 step_uv=vec2(PROJECTION_MATRIX[0][0],PROJECTION_MATRIX[1][1])*.5/max(1.3,z);
   for (int i=0;i<6;i++) {
      float a=float(i)*2.399963;
      float radius=(.036+.054*float(i));
      vec2 off=vec2(cos(a),sin(a))*step_uv*radius;
      float left=occlusion(uv+off,z,radius,inv);
      float right=occlusion(uv-off,z,radius,inv);
      occ+=max(left,right)*(.54+.46*min(left,right));
   }
   occ*=.167*(1.-smoothstep(27.,51.,z));
 }
 rgb*=1.-occ*vec3(.53,.49,.41)*strength;
 // Project the solar disk into the active camera; never leak rays behind it.
 vec3 to_sun=(VIEW_MATRIX*vec4(sun_dir,0.)).xyz;
 if(to_sun.z<-.40 && clear_sky>.18 && daylight>.02){
   vec4 sun_clip=PROJECTION_MATRIX*vec4(to_sun,0.);
   vec2 sun=sun_clip.xy/sun_clip.w*.5+.5;
   vec2 v=sun-uv;
   float radial=dot(v,v*vec2(2.4,1.));
   float intensity=clamp(1.-radial*.98,0.,1.)*smoothstep(.4,.8,-to_sun.z);
   float vis=0.;
   if(intensity>.002){
     float jitter=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
     int samples=quality ? 16 : 8;
     for(int i=0;i<16;i++){
       if(i>=samples)break;
       float f=(float(i)+jitter)/float(samples);
       vec2 p=uv+v*(.47*f*f+.14*f);
       float bounds=step(0.,min(p.x,p.y))*step(max(p.x,p.y),1.);
       vis+=bounds*smoothstep(121.,370.,eye_dist(p,inv))*(1.-f*.5);
     }
     vis/=float(samples);
     vec3 shaft=mix(vec3(1.,.91,.67),vec3(1.,.62,.29),amber);
     rgb+=shaft*vis*intensity*daylight*clear_sky*(.175+.35*amber)*(1.-.6*rgb.r);
   }
 }
 float luma=dot(rgb,vec3(.2126,.7152,.0722));
 rgb=mix(vec3(luma),rgb,1.10);
 rgb=mix(rgb, rgb*rgb*(3.-2.*rgb),.145);
 rgb+=vec3(.006,.013,.024)*(1.-smoothstep(.0,.44,luma));
 rgb*=1.-.145*smoothstep(.115,.55,dot(uv-.5,uv-.5));
 rgb=clamp(rgb,0.,1.);
 ALBEDO=OUTPUT_IS_SRGB?rgb:pow(rgb,vec3(2.2));
 ALPHA=1.;
}
