shader_type spatial;
// A rotating strip through the centre of the lighthouse search beam.
// All positions are local to the existing turning lens. No additional light pass.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_add;
uniform float strength=0.;
uniform int lamp=0;
uniform float answer=0.;
void vertex(){
 vec3 eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
 vec3 side=normalize(cross(vec3(1.,0.,0.),eye)+vec3(0.,0.,.00001));
 vec2 q=UV*2.-1.;
 if(lamp==0){
   VERTEX=vec3(q.x*87.,0.,0.)+side*(1.9+10.2*abs(q.x))*q.y;
 }else{
   vec3 center=MODEL_MATRIX[3].xyz;
   center.y+=sin(.98*TIME+center.x)*.097;
   float r=lamp==1?10.4:(lamp==2?2.45:4.19);
   POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(center+(INV_VIEW_MATRIX[0].xyz*q.x+INV_VIEW_MATRIX[1].xyz*q.y)*r,1.);
 }
 // Setting POSITION anywhere bypasses the normal transform for all vertices.
 if(lamp==0)POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
}
void fragment(){
 vec2 q=UV*2.-1.;
 float r=dot(q,q);
 float k=0.;
 if(lamp==0){
   float t=abs(q.x);
   k=exp(-q.y*q.y*5.)*smoothstep(.017,.041,t)*pow(max(0.,1.-t),2.)*.321;
 }else if(lamp==1){
   k=.49*exp(-r*4.55)+.86*exp(-r*29.);
 }else{
   k=(.36*exp(-r*4.6)+1.4*exp(-r*55.))*answer;
 }
 ALBEDO=vec3(1.,.684,.293);
 ALPHA=k*strength;
}
