shader_type spatial;
// Shared opaque portraits. UV ranges are per surface, including eyelashes,
// so two actors can share a material without touching each other's mesh.
varying vec3 local;
varying float closure;

void vertex() {
	local = VERTEX;
	closure = 0.0;
	if (UV.x > 5.5) {
		float beat = mod(TIME + UV.y * 5.1, 4.1 + 1.65 * UV.y);
		float blink = smoothstep(0., .062, beat) * (1.-smoothstep(.082, .19, beat));
		VERTEX.y += (UV.x - 6.) * blink;
		closure = blink;
	}
}

void fragment() {
	vec3 base = COLOR.rgb;
	float fresnel = 1.0 - clamp(dot(NORMAL, VIEW), 0., 1.);
	float gloss = .31;
	float rough = .76;
	vec3 light = vec3(0.);
	if (UV.x > 5.5) {
		// Catchlights in the cornea. As the upper lid drops,
		// the eye closes to a narrow line of lashes.
		base *= 1.0 - .78*closure;
		rough = .27;
		gloss = .64;
		light = base * .23*smoothstep(.57, .96, base.b);
	} else if (UV.x > 1.5) {
		float scalp = step(3.55, UV.x);
		float flow = UV.x * mix(73., 576., scalp) + .75*sin(UV.y*5.2+UV.x*4.);
		float stroke = flow*3.23 + 1.7*sin(flow*1.38+UV.y*2.);
		float fade = 1.-smoothstep(.9, 3.2, fwidth(flow));
		float silk = .095*sin(flow)+.076*sin(flow*1.68+UV.y*3.);
		silk += .098*sin(stroke)*(1.-smoothstep(.9, 3., fwidth(stroke)));
		float band = 1.-smoothstep(.02,.23,abs(UV.y-.47+.095*sin(flow*.12)));
		base *= .878+fade*silk+.139*band;
		rough = .51;
		gloss = .49;
		light = vec3(1.,.88,.75) * (fresnel*fresnel*.039+.016*band);
	} else if (UV.x > .5) {
		// Warm cheeks, soft reflected light on the jaw, a little skin grain
		// at portrait distance. Detail is filtered out by the time we walk away.
		vec2 p = vec2(local.x, local.y - UV.y)*1000.;
		float detail = 1.-smoothstep(.6, 2.8, fwidth(p.y));
		if (detail > 0. && local.z < -.08) {
			float grain = fract(52.982 * fract(dot(floor(p*1.15), vec2(.06711, .005837))));
			base *= 1. + detail * (grain-.5) * .046;
			if (UV.x > 1.16) {
				float crow = smoothstep(75.,96.,abs(p.x))*(1.-smoothstep(102.,118.,abs(p.x)));
				float fold = abs(p.y+31.-.27*(abs(p.x)-92.));
				float brow = abs(p.y-44.-.0018*p.x*p.x);
				float crease = crow * (1.-smoothstep(.0,2.1,fold));
				crease += (1.-smoothstep(32.,74.,abs(p.x)))*(1.-smoothstep(.0,2.,brow));
				base *= 1.-.094*detail*crease;
			}
		}
		base *= vec3(.97,.939,.917);
		float wrap = fresnel*fresnel*.14;
		light = base * vec3(1.,.61,.54)*(.048 + wrap);
		rough = .65;
		gloss = .26;
	}
	ALBEDO = OUTPUT_IS_SRGB ? base : pow(max(base,vec3(0.)), vec3(2.2));
	EMISSION = OUTPUT_IS_SRGB ? light : light*.51;
	ROUGHNESS = rough;
	SPECULAR = gloss;
}
