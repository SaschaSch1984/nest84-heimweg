shader_type spatial;
// A single quad per footfall. Each animal print has a pad and four toes.
// Age comes from the game clock so opening a menu actually freezes the tracks.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float time_played;
uniform vec3 ink : source_color;
varying vec4 stamp;
void vertex(){ stamp=INSTANCE_CUSTOM; }
float oval(vec2 p,vec2 size){return length(p/size)-1.;}
void fragment(){
 vec2 u=(UV-.5)*2.;
 u.x*=stamp.z;
 float d;
 if(stamp.y>.5){
   u.y+=.08;
   d=oval(u-vec2(0.,.39),vec2(.52,.38));
   d=min(d,oval(vec2(abs(u.x)-.24,u.y+.385),vec2(.195,.32)));
   d=min(d,oval(vec2(abs(u.x)-.621,u.y+.126),vec2(.167,.257)));
 }else{
   d=oval(u+vec2(.029,.31),vec2(.45,.623));
   d=min(d,max(oval(u-vec2(-.04,.63),vec2(.389,.32)),.41-u.y));
   float tread=abs(fract(u.y*4.+abs(u.x)*.69)-.5);
   if(u.y<.01)d=max(d,.084-tread);
 }
 float fade=1.-smoothstep(.59,1.,(time_played-stamp.x)/stamp.w);
 float mask=1.-smoothstep(-.19,.115,d);
 float rim=smoothstep(.03,.175,d)*(1.-smoothstep(.175,.28,d));
 ALBEDO=ink+vec3(rim*.195);
 ALPHA=(.53*mask+.147*rim)*fade;
}
