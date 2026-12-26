shader_type spatial;
// Shared quad for rain and snow. Direction is projected from the same world
// drift used in sky.gd, so the rain does not lean into the wind as you turn.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform bool winter;
uniform float wind;
uniform float sunlight=1.;
varying float gain;
void vertex(){
 vec3 where=MODEL_MATRIX[3].xyz;
 float seed=fract(float(INSTANCE_ID)*.61803398875);
 vec2 p=UV*2.-1.;
 vec3 down=normalize(vec3(wind,-1.,0.));
 vec3 horizontal=normalize(cross(down,normalize(CAMERA_POSITION_WORLD-where))+vec3(.00001));
 vec3 up=INV_VIEW_MATRIX[1].xyz;
 vec3 side=INV_VIEW_MATRIX[0].xyz;
 float d=distance(CAMERA_POSITION_WORLD,where);
 gain=smoothstep(.55,2.1,d)*(.44+.54*seed)*(.39+.61*sunlight);
 vec3 delta=winter?(side*p.x+up*p.y)*(.013+.025*seed):horizontal*p.x*(.0043+d*.00038)+down*p.y*(.077+.137*seed);
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(where+delta,1.);
}
void fragment(){
 vec2 q=UV*2.-1.;
 if(winter){
    float size=length(q);
    float phi=atan(q.y,q.x+.00001);
    float edge=.74+.075*cos(6.*phi+TIME);
    ALBEDO=vec3(.935,.966,1.);
    ALPHA=gain*(1.-smoothstep(edge-.42,edge+.20,size));
 }else{
    ALBEDO=vec3(.77,.866,1.);
    ALPHA=.58*gain*(1.-smoothstep(.0,1.0,abs(q.x)))*(1.-smoothstep(.25,1.,abs(q.y)));
 }
}
