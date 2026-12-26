shader_type spatial;
render_mode cull_disabled;
uniform float wet=0.;
uniform float winter=0.;
varying vec3 ws;
varying float slope;
void vertex(){
	ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	slope=(MODEL_MATRIX*vec4(NORMAL,0.)).y;
}
float hash(vec3 p){
	p=fract(p*vec3(.1031,.103,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float noise3(vec3 p){
	vec3 cell=floor(p);
	vec3 f=fract(p); f=f*f*(3.-2.*f);
	vec3 up=vec3(0.,1.,0.);vec3 right=vec3(1.,0.,0.);vec3 back=vec3(0.,0.,1.);
	return mix(mix(mix(hash(cell),hash(cell+up),f.y),mix(hash(cell+right),hash(cell+up+right),f.y),f.x),
	mix(mix(hash(cell+back),hash(cell+up+back),f.y),mix(hash(cell+back+right),hash(cell+up+back+right),f.y),f.x),f.z);
}
void fragment(){
	float lichen=noise3(ws*6.);
	float strata=noise3(ws*vec3(18.,51.,17.));
	float grit=noise3(ws*109.);
	float high=smoothstep(.15,.83,slope);
	float damp=max(wet,.72*(1.-smoothstep(4.5,4.87,ws.y))*step(4.36,ws.y));
	vec3 col=COLOR.rgb*(.68+.46*strata+.23*grit)*(1.-.21*damp);
	col=mix(col,vec3(.36,.44,.187)*(.36+.83*lichen),high*smoothstep(.77,1.24,lichen+.45*grit));
	col=mix(col,vec3(.84,.9,.93),winter*high);
	ALBEDO=OUTPUT_IS_SRGB?col:pow(col,vec3(2.2));
	ROUGHNESS=.98-.56*damp;SPECULAR=.125+.23*damp;
}
