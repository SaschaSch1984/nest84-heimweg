shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, fog_disabled;
uniform float daylight = 0.8;
uniform float orbit = 0.0;
varying vec3 ray;
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031, .1030, .0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float softnoise(vec2 p) {
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	vec2 a=floor(p);
	return mix(mix(hash(a),hash(a+vec2(1.,0.)),f.x),mix(hash(a+vec2(0.,1.)),hash(a+1.),f.x),f.y);
}
void vertex() {
	ray=VERTEX;
}
void fragment() {
	vec3 r=normalize(ray);
	float z=clamp(r.y+.04,0.,1.);
	vec3 upper=mix(vec3(.045,.054,.152),vec3(.116,.47,.74),daylight);
	vec3 lower=mix(vec3(.31,.24,.52),vec3(.97,.73,.60),daylight);
	vec3 col=mix(lower,upper,1.-exp(-4.3*z));
	float a=.14+daylight*.10;
	vec3 sun=normalize(vec3(.31,a,-1.));
	float d=length(r-sun);
	float d2=length(r-normalize(vec3(-.25,.25,-1.0)));
	vec3 white=mix(vec3(.69,.78,1.),vec3(1.,.92,.68),daylight);
	col=mix(col,white,.43*exp(-5.*d)+.33*exp(-14.*d));
	col=mix(col,white,1.-smoothstep(.064,.066,d));
	col=mix(col,vec3(.72,.93,1.),(1.-smoothstep(.035,.036,d2))*.91+.20*exp(-10.*d2));
	vec2 sky=r.xz/(abs(r.y)+.08);
	vec2 p=sky*1.35+vec2(TIME*.006+orbit*.08,0.);
	float w=.63*softnoise(p)+.27*softnoise(3.*p)+.10*softnoise(7.*p);
	vec3 cloud=mix(vec3(.6,.5,.9),vec3(1.,.92,.81),daylight);
	col=mix(col,cloud,smoothstep(.51,.81,w)*.72*smoothstep(.02,.23,z));
	vec2 q=(r.xz/(abs(r.y)+1.))*188.;
	float star=hash(floor(q));
	float sparkle=1.-smoothstep(.02,.18,length(fract(q)-.5));
	col+=sparkle*step(.91,star)*(1.-.86*daylight)*(.72+.28*sin(TIME*2.+star*330.))*smoothstep(.05,.21,z);
	ALBEDO=col;
}
