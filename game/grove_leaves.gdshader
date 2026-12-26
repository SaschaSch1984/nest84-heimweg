shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
uniform sampler2D bough : filter_linear_mipmap,repeat_disable;
varying vec3 shade;
void vertex() {
	vec3 pos = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float sweep = sin(dot(pos.xz, vec2(.74, .56)) + TIME * 1.37) + .38 * sin(dot(pos.xz, vec2(3.41, -.52)) + TIME * 2.45);
	VERTEX.xz += vec2(.89,.3) * sweep * (.009 + .039 * (1.-UV.y));
	shade = COLOR.rgb * (.99 + .049 * sweep);
}
void fragment() {
	vec4 leaflet = texture(bough, UV);
	ALPHA = leaflet.a;
	ALPHA_SCISSOR_THRESHOLD = .44 - .14 * smoothstep(13., 40., length(VERTEX));
	vec3 tint = shade * (leaflet.rgb * .76 + .31);
	if (!FRONT_FACING) NORMAL=-NORMAL;
	ALBEDO = OUTPUT_IS_SRGB ? tint : pow(tint, vec3(2.2));
	BACKLIGHT = ALBEDO * .40;
	ROUGHNESS = .90;
	SPECULAR = .08;
}
