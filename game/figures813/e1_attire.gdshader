shader_type spatial;
// Pigment stays in object space. Cloth, worn edges and metal catch scene light.
// Only the added garment batch uses alpha for fabric tags. Existing meshes
// keep all skin, equipment and crest conventions of the source.
uniform float wet = 0.0;
uniform float wind = 0.0;
uniform bool fine = true;
uniform bool seam = false;
uniform int role = 0;
varying vec3 cloth_p;

void vertex() {
	cloth_p = VERTEX;
	if (seam && COLOR.a > .65) {
		// The scarf hangs from its shoulder knot. Water weighs down the tip.
		float tip = smoothstep(.16,.76,-VERTEX.x);
		float phase = wind-5.3*tip;
		float amplitude = tip*(1.0-.52*wet);
		VERTEX.y += amplitude*(.043*sin(phase)+.013*cos(phase*1.75))-.094*wet*tip;
		VERTEX.z += amplitude*.037*cos(phase);
		VERTEX.x += amplitude*.021*cos(phase*1.25);
	} else if (role == 10) {
		// Original cape, same travel for the border and its embroidery.
		float drop = smoothstep(.09,1.05,-VERTEX.y);
		float arc = wind-5.6*drop+VERTEX.x*4.8;
		float sway = drop*drop*(1.-.62*wet);
		VERTEX.x -= sway*(.073+.045*cos(arc*.5));
		VERTEX.y += sway*(.014+.025*sin(arc+.87));
		VERTEX.z += sway*(.044+.046*cos(arc)+.014*cos(arc*1.5));
		// The earned house mantle has two long ties above the shoulders.
		float tie = max(0.,-VERTEX.x-.28)*(1.-drop);
		VERTEX.z += tie*.062*cos(arc);
		VERTEX.y += tie*(.084*sin(arc*1.25)-.094*wet);
	} else if (role >= 11) {
		// Ankle-length robe. The waistband is fixed. A stride lifts the passing
		// side of the hem together with its stitching. Wind is signed foot phase.
		float drop = smoothstep(.1,.74,-VERTEX.y);
		float lift = wind*clamp(3.*VERTEX.x,-1.,1.);
		float side = 1.-.38*wet;
		float hem = drop*drop*side;
		VERTEX.x += hem*.016*wind;
		VERTEX.y += hem*.033*max(0.,lift);
		VERTEX.z -= hem*.046*lift;
		VERTEX.xz *= 1.+.014*drop*sin(VERTEX.x*35.+VERTEX.z*16.);
	}
}

void fragment() {
	vec3 base = COLOR.rgb;
	float hide, metal, wool, thread;
	if (seam) {
		// 10 wool, 20 leather, 30 brass, 40 piping, 50 stone,
		// 70 loose wool, 80 piping on the loose edge.
		int tag = int(floor(COLOR.a*10.0+.5));
		hide = float(tag == 2);
		metal = float(tag == 3 || tag == 5);
		wool = float(tag == 1 || tag == 7);
		thread = float(tag == 4 || tag == 8);
	} else {
		float textile = step(.995,COLOR.a);
		float gold = smoothstep(.64,.87,base.r)*smoothstep(.15,.26,base.g-base.b);
		float steel = smoothstep(.68,.89,base.b)*smoothstep(.05,.2,base.b-base.r);
		metal = textile*max(gold,steel);
		hide = (textile-metal)*smoothstep(.058,.134,base.r-base.g)*(1.0-smoothstep(.43,.64,base.r));
		wool = textile-metal-hide;
		thread = 0.;
	}

	// Continuous base tone in all bands. The distant surface skips twill,
	// nap, irregular brush marks and the extra fold-light calculation.
	float shade = 1.;
	float leaf = 0.;
	float lay = 0.;
	float large = 0.;
	if (fine) {
		vec2 p = vec2(cloth_p.x+.63*cloth_p.z, cloth_p.y+.19*cloth_p.z);
		float area = max(fwidth(p.x),fwidth(p.y));
		float middle = 1.0-smoothstep(.007,.02,area);
		large = sin(17.*p.y+4.*p.x+sin(11.*p.x));
		float sweep = p.x*46.+13.*p.y+2.6*large;
		lay = .59*cos(sweep)+.41*sin(1.63*sweep+3.*p.y);
		float crest = smoothstep(.26,.9,lay);
		shade += (.051*lay+.035*large+.038*crest)*wool;
		if (role >= 10) {
			float d = smoothstep(.015,.6,-cloth_p.y);
			float fold = 22.*p.x/(.62+.42*d)+2.4*d+.26*large;
			float groove = cos(fold)+.36*cos(2.*fold+.42);
			shade += d*wool*(.064*groove-.034);
		}
		if (middle>0.) {
			float diagonal = abs(fract(14.*p.x+.41*large)-.5);
			float twill = sin(203.*p.y+diagonal*8.);
			shade += middle*(wool*.034*twill+metal*.069*sin(86.*p.x+27.*p.y));
			float fibre = 1.-smoothstep(.0012,.0045,area);
			if (fibre>0.) {
				float nap = sin((p.x+.44*p.y)*1063.)*cos((p.y-.44*p.x)*1121.);
				float tooth = fract(52.982*fract(dot(floor(p*521.),vec2(.06711,.005837))));
				leaf = (tooth-.5)*fibre;
				shade += leaf*(.113*wool+.163*hide+.038*metal)+fibre*.067*nap*(wool+thread);
			}
		}
	}
	float edge = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	float wear = hide*smoothstep(.29,.83,edge+.22*lay+.09*leaf);
	base = mix(base,vec3(.69,.421,.239),.27*wear);
	shade += .082*hide*lay+.039*thread*large;
	// These mild, role-specific glazes leave skin, metal and badges intact.
	// Skirts encode the same dye family as the corresponding sleeves.
	int family = role>=11 ? role-11 : role;
	vec3 tint = vec3(.956,.972,1.);
	if (family==1 || family==4) tint = vec3(1.,.976,.949);
	if (family==5 || family==9) tint = vec3(.932,.964,1.012);
	if (family==6) tint = vec3(.942,1.,.983);
	if (family==7) tint = vec3(1.023,1.,.978);
	if (family==8) tint = vec3(.971,.969,.953);
	base *= mix(vec3(1.),tint,wool);
	float film = wet*clamp(wool+hide+metal+thread,0.,1.);
	base *= shade*(1.-film*(.18*wool+.28*hide+.1*thread+.045*metal));
	ALBEDO = OUTPUT_IS_SRGB?base:pow(max(base,vec3(0.)),vec3(2.2));
	METALLIC = metal*.59;
	ROUGHNESS = clamp(.73+.19*wool-.19*hide-.47*metal-.26*film+.035*leaf,.19,.96);
	SPECULAR = clamp(.25+.115*hide+.29*metal-.09*wool+.23*film,.12,.66);
	// Preserve the pre-existing rune signal on original enchanted capes only.
	if (role == 10 && COLOR.a<.975) {
		EMISSION=ALBEDO*(1.-COLOR.a)*(1.12+.31*sin(wind));
	}
}
