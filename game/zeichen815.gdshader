shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D seal : source_color, filter_linear_mipmap, repeat_disable;
varying float alpha;
void vertex() {
	// Keep the enamel face towards the eye while the parent can turn freely.
	vec4 center = MODELVIEW_MATRIX[3];
	float depth = max(.01, -center.z);
	float px = mix(48.0,27.0,smoothstep(3.,21.,depth));
	float radius = clamp(depth * px * 2.0 / (720.0 * abs(PROJECTION_MATRIX[1][1])), .10, 1.26);
	alpha = smoothstep(.60,1.25,depth) * (1.-smoothstep(23.,31.,depth));
	POSITION = PROJECTION_MATRIX * vec4(center.xyz + vec3(VERTEX.xy * radius, 0.), 1.);
}
void fragment() {
	vec4 tex = texture(seal, UV);
	ALBEDO = tex.rgb*1.12;
	ALPHA = tex.a*alpha;
}
