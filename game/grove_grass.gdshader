shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
varying vec3 tint;
void vertex() {
	vec3 pos = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float gust = sin(dot(pos.xz, vec2(.89, .74)) + TIME * 1.65) + .55 * sin(dot(pos.xz, vec2(3.14, -.63)) + TIME * 2.45);
	float h = clamp(VERTEX.y * 1.75,0.,1.);
	VERTEX.xz += vec2(.89,.36) * gust * h * (.013+.042*h);
	tint = COLOR.rgb * (.98 + .03 * gust);
}
void fragment() {
	if (!FRONT_FACING) NORMAL=-NORMAL;
	ALBEDO = OUTPUT_IS_SRGB ? tint : pow(tint, vec3(2.2));
	BACKLIGHT = ALBEDO * .22;
	ROUGHNESS = .91;
	SPECULAR = .093;
}
