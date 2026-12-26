shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
uniform float winter=0.;
uniform float wet=0.;
varying vec3 tint;
void vertex() {
	vec3 pos = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float gust = sin(dot(pos.xz, vec2(.89, .74)) + TIME * 1.65) + .55 * sin(dot(pos.xz, vec2(3.14, -.63)) + TIME * 2.45);
	float h = clamp(VERTEX.y * 1.75,0.,1.);
	float head = max(VERTEX.y-.42,0.);
	// Transform world wind into the local basis so rotated clumps follow
	// the same gusts. Keep every grass blade and stem fixed at its base.
	vec3 dir=vec3(.89,0.,.36);
	vec2 local=vec2(dot(MODEL_MATRIX[0].xyz,dir),dot(MODEL_MATRIX[2].xyz,dir));
	VERTEX.xz += local * gust * h * (.012+.030*h+.055*head);
	float patch=sin(dot(pos.xz,vec2(.34,.72)))+sin(dot(pos.xz,vec2(.55,-.17)));
	tint=COLOR.rgb*(.94+.026*gust+.096*patch);
	tint*=vec3(1.+.055*patch,1.,1.-.04*patch);
	float snow=winter*clamp(.65+.13*patch+.10*gust-.35*head,0.,.91);
	tint=mix(tint*(1.-wet*.16), vec3(.83,.88,.90),snow);
}
void fragment() {
	// The tuft normals point up the blade, including the back faces.
	ALBEDO = OUTPUT_IS_SRGB ? tint : pow(tint, vec3(2.2));
	BACKLIGHT = ALBEDO * .26;
	ROUGHNESS = .91-.23*wet;
	SPECULAR = .093+.15*wet;
}
