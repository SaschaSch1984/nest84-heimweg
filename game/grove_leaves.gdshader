shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
uniform sampler2D bough : filter_linear_mipmap,repeat_disable;
uniform vec3 foliage_tint=vec3(1.);
uniform float winter=0.;
uniform float wet=0.;
uniform float frost=0.;
varying vec3 shade;
varying float snow;
void vertex() {
	vec3 pos = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	float sweep = sin(dot(pos.xz, vec2(.74, .56)) + TIME * 1.37) + .38 * sin(dot(pos.xz, vec2(3.41, -.52)) + TIME * 2.45);
	float tone=sin(dot(MODEL_MATRIX[3].xz,vec2(.65,1.67)));
	vec3 dir=vec3(.89,0.,.3);
	vec2 local=vec2(dot(MODEL_MATRIX[0].xyz,dir),dot(MODEL_MATRIX[2].xyz,dir));
	VERTEX.xz+=local*sweep*(.009+.039*(1.-UV.y));
	shade=COLOR.rgb*foliage_tint*(.98+.043*sweep+.063*tone)*vec3(1.+.095*tone,1.,1.-.073*tone);
	snow=max(frost,winter)*clamp(.44+.30*NORMAL.y+.25*(.5-UV.y)+.18*tone,0.,.94);
}
void fragment() {
	vec4 leaflet = texture(bough, UV);
	ALPHA = leaflet.a;
	ALPHA_SCISSOR_THRESHOLD = .43 - .20 * smoothstep(13., 40., length(VERTEX));
	vec3 tint = mix(shade * (1.-.15*wet),vec3(.91,.935,.96),snow)*(leaflet.rgb*.77+.28);
	ALBEDO = OUTPUT_IS_SRGB ? tint : pow(tint, vec3(2.2));
	BACKLIGHT = ALBEDO * .33;
	ROUGHNESS = .90-.30*wet;
	SPECULAR = .08+.15*wet;
}
