shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float daylight=.7;
varying vec2 off;
void vertex(){off=VERTEX.xz;}
void fragment(){
	vec2 v=off/vec2(7.5,6.6);
	float r=length(v);
	if (r>1.) discard;
	float w=sin(27.*r+1.6*TIME+sin(7.*v.y))*sin(v.y*26.+TIME)*sin(v.x*12.+.8*TIME);
	vec3 color=mix(vec3(.065,.259,.40),vec3(.20,.70,.70),r*r);
	color+=vec3(.27,.44,.49)*smoothstep(.39,.65,w);
	color=mix(color,vec3(.76,.97,.92),.75*smoothstep(.951,.996,r+w*.017));
	ALBEDO=color*(.70+.30*daylight);
}
