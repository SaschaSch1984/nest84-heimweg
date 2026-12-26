shader_type spatial;
// Do not recolour emblems. Thread colours affect dyed cloth only.
uniform vec3 dye = vec3(1.0);
uniform float nap = .0;
uniform float bias = .0;
uniform bool fine = true;
varying vec3 point;
void vertex() { point=VERTEX; }

void fragment() {
	vec3 base = COLOR.rgb;
	float brass = smoothstep(.67,.89,base.r)*smoothstep(.21,.32,base.g-base.b);
	float steel = smoothstep(.54,.79,base.b)*smoothstep(.05,.2,base.b-base.r);
	float trim = max(brass,steel);
	float hide = smoothstep(.064,.216,base.r-base.g)*(1.0-smoothstep(.49,.70,base.r));
	float fabric = step(.995,COLOR.a)*(1.0-trim)*(1.0-hide);
	float rim = 1.0-clamp(dot(NORMAL,VIEW),0.0,1.0);
	vec2 uv = vec2(point.x+.73*point.z,point.y+.17*point.z);
	float area = max(fwidth(uv.x),fwidth(uv.y));
	float close = (1.0-smoothstep(.0012,.006,area))*step(.995,COLOR.a);
	float middle = 1.0-smoothstep(.007,.017,area);
	float glint = .0;
	if (close>0.0 && fine) {
		float warp = sin((uv.x+uv.y*.41)*1190.);
		float weft = sin((uv.y-uv.x*.41)*1235.);
		float grain = fract(52.982*fract(dot(floor(uv*607.),vec2(.06711,.005837))));
		base *= 1.0+close*(.096*warp*weft*fabric+.143*(grain-.5))*(1.0-.66*trim);
		glint = close*(.5+.5*warp)*.052;
	}
	// Broad herringbone at normal conversation distance, antialiased by footprint.
	if (middle>0.0 && fine) {
		float diagonal = abs(fract(uv.x*11.+bias)-.5);
		float twill = sin(uv.y*214.0+diagonal*7.0);
		base *= 1.0+fabric*middle*twill*(.032+nap*.027);
	}
	base *= mix(vec3(1.0),dye,fabric);
	base *= mix(.91,.985,trim);
	base *= 1.0+trim*(.095*cos(uv.y*97.+uv.x*39.)*middle+glint);
	vec3 bounce = rim*rim*(base*(.118+fabric*nap*.062)+.017);
	ALBEDO = OUTPUT_IS_SRGB?base:pow(max(base,vec3(0.0)),vec3(2.2));
	EMISSION = OUTPUT_IS_SRGB?bounce:bounce*.43;
	METALLIC = trim*.49;
	ROUGHNESS = mix(.71+.12*fabric*nap-.085*hide,.344,trim);
	SPECULAR = mix(.278,.53,trim);
}
