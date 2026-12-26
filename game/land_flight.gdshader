shader_type spatial;
render_mode cull_disabled, unshaded;
void vertex() {
	// The long axis of the body follows the tangent to the flight path.
	float seed=COLOR.g*6.28;
	float group=step(.51,COLOR.r);
	float t=TIME*(.637-.128*group)+seed+group*PI;
	float radius=10.+group*4.+COLOR.b*2.35;
	vec3 center=vec3(radius*cos(t)-1.,9.85+group*5.8+COLOR.b+1.23*sin(1.43*t+seed),9.2+radius*.59*sin(t));
	vec3 forward=normalize(vec3(-sin(t),.075*cos(t+seed),.59*cos(t)));
	vec3 right=normalize(cross(forward,vec3(0.,1.,0.)));
	vec3 up=cross(right,forward);
	float x=VERTEX.x;
	float stroke=sin(24.*TIME+seed)*smoothstep(-.4,.51,sin(t*4.4))*.82+.17;
	float wing=max(0.,abs(x)-.038);
	float roll=.32+.13*cos(t*2.3);
	float span=sign(x)*(min(.038,abs(x))+wing*cos(stroke));
	float height=VERTEX.y+wing*sin(stroke);
	VERTEX=center+forward*VERTEX.z+right*(span*cos(roll)-height*sin(roll))+up*(height*cos(roll)+span*sin(roll));
}
void fragment() {
	ALBEDO=mix(vec3(.104,.136,.181),vec3(.765,.754,.697),COLOR.a);
}
