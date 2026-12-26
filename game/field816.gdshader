shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec3 pigment : source_color;
uniform bool masonry=false;
varying vec3 world;
float grain(vec2 v) {
	vec3 p=fract(vec3(v.xyx)*vec3(.1031,.103,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float rough(vec2 p){
	vec2 i=floor(p);
	vec2 d=fract(p);
	d=d*d*(3.-2.*d);
	return mix(mix(grain(i),grain(i+vec2(1.,0.)),d.x),mix(grain(i+vec2(0.,1.)),grain(i+vec2(1.)),d.x),d.y);
}
void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 x=world.xz+.57*world.y;
	float m=rough(x*1.1),chip=rough(x*14.),dust=rough(x*96.);
	vec3 color=pigment*(.61+.26*m+.24*chip+.16*dust);
	if(masonry) {
		float rim=1.-smoothstep(.005,.047,min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y)));
		color*=1.-rim*(.25+.15*chip);
		color=mix(color,vec3(.28,.29,.145),smoothstep(.83,1.,m+.14*chip)*.65);
	}
	ALBEDO=color;
	ROUGHNESS=.88;
	SPECULAR=.12;
}
