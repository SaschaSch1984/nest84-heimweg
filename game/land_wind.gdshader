shader_type spatial;
render_mode cull_disabled;
uniform float grass = 0.0;
varying float breeze;
void vertex() {
	vec3 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float sway=sin(dot(pos.xz,vec2(.55,.36))+TIME*1.62)+.62*cos(dot(pos.xz,vec2(.13,-.84))+TIME*2.18);
	float weight=grass>.5 ? clamp(VERTEX.y*2.6,0.,1.)*.082 : clamp(VERTEX.y*.083,0.,1.)*.16;
	VERTEX.xz+=vec2(.85,.38)*sway*weight;
	breeze=sway*.04;
}
void fragment() {
	vec3 rgb=COLOR.rgb*(.85+breeze);
	if(!OUTPUT_IS_SRGB){rgb=pow(rgb,vec3(2.2));}
	ALBEDO=rgb;
	ROUGHNESS=1.;
	SPECULAR=.09;
}
