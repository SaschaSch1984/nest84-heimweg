shader_type spatial;
render_mode cull_disabled;

// All live parameters belong to a per-animal material override. Vertex colours
// are authored in sRGB by the original rig, including an emissive alpha mask.
uniform vec3 tint = vec3(1.);
uniform int morph = 0;
uniform vec3 weather = vec3(0.); // wetness, snow, mud
uniform float ground;
uniform float height = 1.;
uniform float markings;
uniform int surface_kind; // 1 fur, 2 scales, 3 gel, 4 metal
uniform vec3 diet_color = vec3(1.);
uniform float growth;
uniform float wound;
uniform float night;
uniform float aged;
uniform float legend;
uniform int lod;
uniform bool broken;
uniform float side = 1.;
uniform bool scar;
uniform int mask; // 1 wild skull, 2 jelly, 3 iron shell, 4 other face
uniform int fracture; // 1 paired horns, 2 centre horn, 3 antlers
uniform vec4 head = vec4(0.,0.,0.,1.);

varying vec3 local;
varying vec3 mark;
varying vec2 above;

void vertex() {
	local = VERTEX;
	mark = (VERTEX-head.xyz) / max(.001, head.w);
	float x = side * mark.x;
	if (broken) {
		// Fractures stop at a joint. Never resize another character's mesh.
		if (mask == 1) {
			if (fracture == 1 && x > .55 && mark.y > .99 && mark.z > .36) {
				VERTEX.y -= max(mark.y-1.10,0.) * .91 * head.w;
				VERTEX.z -= max(mark.z-.63,0.) * .91 * head.w;
			}
			if (fracture == 2 && abs(x)<.31 && mark.z<-.51 && mark.y>1.0) {
				VERTEX.y -= (mark.y-1.0)*head.w*.92;
				VERTEX.z += max(-.68-mark.z,0.)*head.w*.92;
			}
			if (fracture == 3 && x > .51 && mark.y > 1.53) {
				VERTEX.y -= (mark.y-1.53)*head.w*.92;
				VERTEX.x -= side*max(x-1.05,0.)*head.w*.90;
			}
		} else if (mask==3 && x>.79) {
			VERTEX.x -= side*(x-.79)*head.w*.9;
			VERTEX.y -= max(0.,mark.y-.44)*head.w;
		}
	}
	above.x = (MODEL_MATRIX * vec4(VERTEX,1.)).y-ground;
	above.y = (MODEL_NORMAL_MATRIX * NORMAL).y;
	above.y = above.y / max(.001,length(MODEL_NORMAL_MATRIX * NORMAL));
}

float notch(vec2 at) {
	float h = clamp(abs(at.y)*2., 0., 1.);
	float cut = abs(at.x - .36*at.y + .036*sin(16.*at.y));
	return (1.-smoothstep(.032, .065, cut+.042*h))*(1.-smoothstep(.83,1.,h));
}

void fragment() {
	vec3 base = COLOR.rgb;
	float v = dot(base,vec3(.30,.58,.12));
	float lit = 1. - COLOR.a;
	float ink = smoothstep(.105,.235,v)*(1.-smoothstep(.83,.99,v));
	float fur = surface_kind==1 ? 1. : 0.;
	float metal = surface_kind==4 || mask==3 ? 1. : 0.;
	vec3 coat=base*tint;
	if (morph==1) {
		coat=mix(base,vec3(.96,.95,1.)*(.60+.56*v)+vec3(.087,.009,.023),smoothstep(.095,.29,v));
	} else if (morph==2) {
		coat=mix(base*tint,vec3(.068,.105,.17)+vec3(.25,.33,.41)*v*v, .63*ink+.13);
	} else if (morph==3) {
		coat = mix(base,vec3(1.09,.61,.09)*(.58+v)+vec3(.08,.27,.39)*v*v,ink);
		metal = max(metal,.64*ink);
	}
	coat=mix(coat,vec3(.87,.86,.81),aged*ink*.48);
	if (growth>.0) {
		coat=mix(coat,diet_color*(.49+v),.64*growth*ink);
	}
	coat=mix(coat,base,smoothstep(.04,.44,lit));
	float rough = surface_kind==3 ? .39 : (surface_kind==2 ? .54 : .78);
	vec3 glow=base;
	if (morph==1) glow=mix(base,vec3(1.,.32,.34),.75*float(mask>0));
	if (morph==2) glow=mix(base,vec3(1.,.52,.11),.70*float(mask>0));
	glow*=lit*(1.12+night*(mask>0?2.45:.61)+.21*sin(TIME*3.1+local.y*6.));
	float frost = weather.y*smoothstep(.25,.91,above.y);
	float soil = weather.z*(1.-smoothstep(.05,.35,above.x/max(.01,height)));
	if (lod==0) {
		// Patterns remain fixed to the limb as the creature runs.
		float flow = sin(27.*local.x+19.*local.z+markings+sin(local.y*23.));
		float stripe = smoothstep(.62,1.,flow)*(.06+.13*fur);
		coat*=1.-stripe*ink;
		frost*=.82+.18*flow;
		soil*=.81+.19*flow;
	}
	if (lod<2 && mask>0 && scar) {
		vec2 p=vec2(side*mark.x,mark.y);
		float cut = notch(p-vec2(.52,.095)) + .66*notch((p-vec2(.70,.07))*1.64);
		if (mask==2) cut=notch((p-vec2(.59,-.085))*1.75);
		if (mask==3) cut=notch((p-vec2(.40,.45))*1.44);
		coat=mix(coat,mix(vec3(.99,.74,.56),vec3(.49,.15,.13),wound),clamp(cut,0.,1.)*float(mark.z<-.10)*(1.-lit));
	}
	float wet = weather.x*(1.-frost);
	if (morph==2) {
		float edge=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),2.);
		coat+=edge*vec3(.12,.21,.31)*(.49+.51*wet);
	}
	coat *= 1.-wet*(.21+.08*fur);
	coat = mix(coat,vec3(.34,.225,.15),soil*.87);
	coat = mix(coat,vec3(.88,.96,1.),frost*(1.-lit));
	coat = mix(coat,coat*vec3(1.,.80,.75),wound*.69);
	if (legend>.0) {
		float rim=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
		glow+=vec3(.94,.49,.11)*rim*.74;
	}
	ALBEDO=OUTPUT_IS_SRGB?coat:pow(max(coat,vec3(0.)),vec3(2.2));
	EMISSION=OUTPUT_IS_SRGB?glow:glow*glow;
	METALLIC=.46*metal*(1.-frost);
	ROUGHNESS=mix(mix(rough,.21+.08*fur,wet),.88,frost);
	SPECULAR=.32+wet*.38;
}
