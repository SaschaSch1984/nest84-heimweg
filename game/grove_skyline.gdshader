shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
uniform sampler2D stand:filter_linear_mipmap,repeat_disable;
uniform float winter=0.;
void vertex(){
	vec3 side=INV_VIEW_MATRIX[0].xyz;
	VERTEX+=(side-vec3(1.,0.,0.))*UV2.x;
	NORMAL=normalize(vec3(0.,1.,0.)+side*UV2.x*.32);
}
void fragment(){
	vec4 canopy=texture(stand, UV);
	ALPHA=canopy.a;
	ALPHA_SCISSOR_THRESHOLD=.39;
	vec3 tint=canopy.rgb*UV2.y*(1.12-.25*UV.y);
	tint=mix(tint,vec3(.76,.815,.82),winter*(1.-smoothstep(.15,.83,UV.y)));
	ALBEDO=OUTPUT_IS_SRGB?tint:pow(tint,vec3(2.2));
	ROUGHNESS=.97;
	SPECULAR=.08;
}
