shader_type spatial;
render_mode cull_disabled;
varying vec3 wp;
uniform float snow = 0.0;
uniform float wet = 0.0;
float hash(vec2 p){
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise2(vec2 p){
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p=wp.xz;
	float clouds=noise2(p*.066);
	float mid=noise2(p*.87);
	float close=1.-smoothstep(20.,95.,length(VERTEX));
	float grit=noise2(p*8.)-.5;
	float variation=(mid-.5)*.24+(clouds-.5)*.23+grit*.22*close;
	vec3 base=COLOR.rgb;
	bool is_road=base.r>base.g && base.g>base.b && base.r>0.56;
	if(is_road){
		float across=abs(p.y+147.);
		if (p.x>=1056.){across=abs(p.y+147.-(p.x-1056.)*(275./4576.))*.9982;}
		if (p.x>=5632.){across=abs(p.y-128.);}
		if (p.x>=12093.){across=min(abs(p.x-12096.),min(abs(p.y-128.),abs(p.y-512.)));}
		if (p.x>=12100.){across=abs(p.y-512.);}
		if (p.x>=13885.){across=min(abs(p.x-13888.),min(abs(p.y-512.),abs(p.y+1499.)));}
		if (p.x>=13892.){across=abs(p.y+1499.);}
		float rim=1.-smoothstep(2.28,3.0,across+variation*.91);
		float rut=1.-smoothstep(.049,.22,abs(.88-across+variation*.27));
		base=mix(vec3(.58,.47,.303),vec3(.77,.625,.43),rim);
		base*=1.+variation*.94-rut*.16;
		base+=vec3(.12,.10,.08)*smoothstep(.29,.44,grit)*close;
	}else if(base.g>base.r && base.g>base.b){
		base=mix(vec3(.227,.351,.174),vec3(.556,.649,.302),clouds*.65+mid*.28);
		base*=1.+variation;
	}
	ALBEDO=mix(base*(1.-wet*.23),vec3(.84,.9,.95),snow*(is_road?.25:.78));
	ROUGHNESS=.96-wet*.4;
}
