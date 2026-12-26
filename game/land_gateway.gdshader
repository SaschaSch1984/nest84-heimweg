shader_type spatial;
render_mode cull_disabled, unshaded;
uniform vec3 center;
uniform vec2 size=vec2(2.42,3.8);
uniform float star=0.;
varying vec2 p;
void vertex() {
	p=(VERTEX.xy-center.xy)/size;
}
void fragment() {
	float r=length(p);
	float a=atan(p.y,p.x+.0002);
	float time=TIME*.48;
	float ribbon=sin(21.*r-time*4.+3.*a+sin(7.*a+time*3.-7.*r)*.62);
	float whorl=.5+.5*cos(r*10.-time*2.+4.*a+ribbon*.59);
	vec3 col=mix(vec3(.067,.029,.16), vec3(.51,.21,.97),whorl*(.27+.63*r));
	col+=vec3(.62,.67,1.)*pow(max(0.,ribbon),7.)*r*r*.6;
	col+=vec3(.33,.86,.94)*smoothstep(.85,1.,r);
	col+=vec3(.68,.75,1.)*smoothstep(.78,.80,r)*(1.-smoothstep(.81,.825,r))*step(.0,sin(33.*a-time*4.));
	if(star>.5) {
		col=col.bgr*vec3(.31,1.,1.)+col*vec3(.0,.17,.56);
		float thread=abs(p.y-.076*sin(p.x*3.2+time*3.)+.35);
		col=mix(col,vec3(1.,.07,.04),1.-smoothstep(.007,.018,thread));
	}
	ALBEDO=col;
}
