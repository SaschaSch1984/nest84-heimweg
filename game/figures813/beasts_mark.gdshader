shader_type spatial;
render_mode cull_back, depth_draw_opaque;

// Local coordinates project the notches onto the host's actual facets.
// Each overlay owns its uniforms. The base material and its dye stay intact.
uniform vec3 anchor;
uniform vec3 bounds;
uniform float sign_x = 1.;
uniform int rank = 1;
uniform bool plated;
uniform float relief = .002;
uniform float coverage = 1.;
varying vec3 skin;

void vertex() {
	skin = (VERTEX - anchor) / bounds;
	VERTEX += NORMAL * relief;
}

void fragment() {
	vec2 p = vec2(skin.x * sign_x, skin.y);
	p = vec2(.41,0.) + (p-vec2(.41,0.)) / max(coverage,.001);
	if (skin.z > .28 || p.y < -.42 || p.y > .38) { discard; }
	// Old ivory scar, with a kink in the middle and a brass lip on armour.
	float t = (p.y + .42) * 1.25;
	float ridge = .41 + .39*p.y + .078*smoothstep(-.06,.04,p.y);
	float taper = .013 + .077 * (1.-abs(2.*t-1.));
	float edge = (p.x-ridge)/taper;
	float cut = 4.;
	for (int i=0; i<5; i++) {
		if (i>=rank) { break; }
		float off = p.y+.285-.136*float(i)+.29*(p.x-ridge);
		cut = min(cut,max(abs(off)*44.,abs(p.x-ridge-.024)*6.));
	}
	if (abs(edge)>1. && cut>1.) { discard; }
	bool notch = cut<1.;
	vec3 rim = plated ? vec3(1.,.674,.205) : vec3(.991,.772,.616);
	vec3 groove = plated ? vec3(.086,.126,.184) : vec3(.302,.124,.116);
	vec3 ink = notch ? (cut<.59 ? rim : groove) : (edge<-.22 ? rim : groove);
	if (!OUTPUT_IS_SRGB) { ink=pow(ink,vec3(2.2)); }
	ALBEDO=ink;
	METALLIC=plated ? .53 : .0;
	ROUGHNESS=plated ? .43 : .86;
	EMISSION=.113*ink;
}
