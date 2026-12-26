shader_type spatial;
render_mode cull_disabled;
uniform float wet=0.;
uniform float winter=0.;
float hash(vec2 p) {
	vec3 a = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	a += dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float noise2(vec2 uv) {
	vec2 cell = floor(uv);
	vec2 f = fract(uv);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(cell),hash(cell+vec2(1.,0.)),f.x),mix(hash(cell+vec2(0.,1.)),hash(cell+vec2(1.)),f.x),f.y);
}
void fragment() {
	vec2 p = UV;
	float t = noise2(p*4.);
	float cloud = noise2(p*vec2(8.,1.5));
	float bark = noise2(p*vec2(30.,4.)+vec2(t+cloud,0.));
	float cracks = smoothstep(.47,.52,abs(bark-.5) + .17*t);
	float fibre = noise2(p*vec2(118.,14.)+vec2(4.*t+cloud,0.));
	float moss = smoothstep(.46,.79,cloud*.68+t*.32)*(1.-smoothstep(.2,2.,p.y));
	float fade = 1.-smoothstep(8.,19.,length(VERTEX));
	vec3 c = mix(COLOR.rgb,vec3(.36,.42,.18),moss) * (.81+.34*cloud + fade * (.23*bark+.36*fibre-.26-.36*cracks));
	c=mix(c*(1.-wet*.22),vec3(.79,.85,.85),winter*.52*(1.-smoothstep(.0,.45,p.y)));
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ROUGHNESS=.96-.29*wet;
	SPECULAR=.12;
}
