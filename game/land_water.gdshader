shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform float running = 1.0;
uniform float detail=0.;
uniform vec2 lake;
uniform vec2 shore;
varying vec3 point;

float hash(vec2 p) {
  vec3 q=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
  q+=dot(q,q.yzx+33.33);
  return fract((q.x+q.y)*q.z);
}
float ripple(vec2 p){
 vec2 a=floor(p);
 vec2 f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(a),hash(a+vec2(1.,0.)),f.x),mix(hash(a+vec2(0.,1.)),hash(a+vec2(1.)),f.x),f.y);
}
float swells(vec2 p,float t){
 vec2 d=vec2(t*.57,t*.091);
 float i=ripple((p+d)*vec2(1.55,3.98));
 float j=ripple((p-d*.32)*vec2(2.4,6.1)+i*.78);
 return i*.078+j*.042+ripple(p*vec2(6.6,10.)+j*1.1+d*3.)*.017;
}
void vertex() {
	point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float t=TIME;
	float k=0.029*sin(point.x*1.35+t*1.64 + point.z*.68)+.021*cos(point.z*2.7+t*.74+point.x*.23);
	VERTEX.y+=k;
}

void fragment() {
	vec2 x=point.xz;
	float t=TIME;
	vec2 rip=x+vec2(.31*sin(x.y*.84+x.x*.58+t*.52),.47*cos(x.y*.44-x.x*.76+t*.67));
	float glints=sin(rip.y*5.7+sin(rip.x*1.5+t*1.2)+t*1.8);
	float wave=cos(rip.x*1.27+t*1.31+sin(rip.y*4.04-t*.94));
	float wide=sin(x.x*.41+sin(x.y*.65)+t*.7)+cos(x.y*1.22+t*.44);
	float foam=0.;
	if(running>.5) {
		foam=smoothstep(3.21,4.27,abs(point.z-22.) + .3*wave + .19*wide);
		if (point.x >= -146. && point.x <= -100.) {
			float side = abs(point.z - 22.) < 4. ? 46. : min(point.x + 146., -100. - point.x);
			float rim = min(side,min(point.z - 4.,44. - point.z));
			foam = 1. - smoothstep(-.1, .77, rim - .2 * wave - .13 * wide);
		}
	} else {
		foam=smoothstep(.916,.99,length((x-lake)/shore)+.015*wave);
	}
	float fleck=smoothstep(1.75,2.,glints+wave+.11*sin(x.x*5.-x.y*2.+t));
	vec3 rgb=mix(vec3(.067,.31,.49),vec3(.12,.59,.63),.58+.18*wide+.21*foam);
	rgb=mix(rgb,vec3(.83,.96,.91),clamp(foam+.57*fleck,0.,1.));
	if(detail>.5) {
	    vec2 p=x+vec2(.13*wave,.095*wide);
	    float a=swells(p,t);
	    vec2 grad=vec2(a-swells(p+vec2(.037,0.),t),a-swells(p+vec2(0.,.037),t));
	    vec3 nw=normalize(vec3(grad.x,.067,grad.y));
	    vec3 dir=normalize(CAMERA_POSITION_WORLD-point);
	    NORMAL=normalize((VIEW_MATRIX*vec4(nw,0.)).xyz);
	    float fres=pow(clamp(1.-dot(nw,dir),0.,1.),3.);
	    float f=ripple(vec2(x.x*1.1+t*.68,x.y*9.+a*5.));
	    float channel=smoothstep(1.7,4.2,abs(x.y-22.)+.33*wave);
	    vec3 base=mix(vec3(.048,.22,.262),vec3(.19,.429,.355),.4*channel+.35+a*1.7);
	    vec3 sky=mix(vec3(.282,.482,.546),vec3(.81,.928,.97),f);
	    vec3 late=mix(base,sky,.18+.77*fres);
	    float spume=smoothstep(.52,.96,f+foam*.36);
	    float spark=smoothstep(.69,.94,fres)*smoothstep(.59,.87,f);
	    vec3 fringe=mix(late,vec3(.87,.981,.936),min(1.,spume*foam+spark));
	    rgb=mix(rgb,fringe,1.-smoothstep(59.,84.,abs(x.x)));
	}
	if(!OUTPUT_IS_SRGB) {rgb=pow(rgb,vec3(2.2));}
	ALBEDO=rgb;
	ROUGHNESS=.42-.04*detail;
	SPECULAR=.24-.092*detail;
}
