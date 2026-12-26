shader_type spatial;
// Woven wool, leather grain and burnished brass on the original limb batches.
// No texture reads, outlines, transparency or additional render passes.
varying vec3 local;
void vertex() { local=VERTEX; }

void fragment() {
	vec3 base = COLOR.rgb;
	float brass = smoothstep(.67,.89,base.r)*smoothstep(.21,.32,base.g-base.b);
	float steel = smoothstep(.54,.79,base.b)*smoothstep(.05,.2,base.b-base.r);
	float trim = max(brass, steel);
	float fresnel = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	vec2 p = vec2(local.x+.73*local.z,local.y+.17*local.z);
	float area = max(fwidth(p.x), fwidth(p.y));
	float detail = step(.995,COLOR.a)*(1.-smoothstep(.0012,.006,area));
	float glint = .0;
	if (detail > 0.) {
		float warp = sin((p.x+p.y*.41)*1190.);
		float weft = sin((p.y-p.x*.41)*1235.);
		float grain = fract(52.982 * fract(dot(floor(p*607.), vec2(.06711, .005837))));
		base *= 1.+detail*(.092*warp*weft+.142*(grain-.5))*(1.-.61*trim);
		glint = detail * (.5+.5*warp) * .052;
	}
	base *= mix(.9,.985,trim);
	base *= 1. + trim*(.11*cos(p.y*97.+p.x*39.)+glint);
	vec3 bounce = fresnel*fresnel*(base*.129 + .017);
	ALBEDO = OUTPUT_IS_SRGB?base:pow(max(base,vec3(0.)),vec3(2.2));
	EMISSION = OUTPUT_IS_SRGB?bounce:bounce*.43;
	METALLIC = trim*.49;
	ROUGHNESS = mix(.76,.344,trim);
	SPECULAR = mix(.27,.53,trim);
}
