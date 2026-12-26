shader_type spatial;
// 0.8.12 portrait UV contract. Per-instance expression is advanced by game time.
// x = closed lid, y = gaze in metres, z = jaw opening, w = smile.
uniform vec4 expression = vec4(0.0);
uniform float origin_y = .229;
uniform float fiber_phase = 0.0;
uniform bool fine = true;
varying vec3 point;

void vertex() {
	point = VERTEX;
	if (UV.x > 5.5) {
		// Deform the centre of the authored eye patch and retain the lid corners.
		float r = abs(abs(VERTEX.x)-.056);
		float center = 1.0-smoothstep(.011,.026,r);
		float band = smoothstep(-.023,-.015,VERTEX.y-origin_y)
			*(1.0-smoothstep(-.008,-.001,VERTEX.y-origin_y));
		VERTEX.x += expression.y*center*band*(1.0-expression.x);
		VERTEX.y += (UV.x-6.0)*expression.x;
	} else if (UV.x < 1.5 && VERTEX.z < -.090) {
		// Lips and the supporting lower cheek move together, also on a beard.
		float rise = VERTEX.y-origin_y;
		float x = abs(VERTEX.x);
		float lower = 1.0-smoothstep(-.114,-.099,rise);
		float skin = (1.0-smoothstep(.045,.109,x))
			*(1.0-smoothstep(.135,.184,rise* -1.0));
		float corners = smoothstep(.016,.039,x)*(1.0-smoothstep(.039,.071,x));
		VERTEX.y += -.008*expression.z*skin*lower +
			.0034*corners*expression.w*(1.0-smoothstep(.0,.033,abs(rise+.103)));
		VERTEX.z -= lower*skin*.0017*expression.z;
	}
}

void fragment() {
	vec3 base = COLOR.rgb;
	float rim = 1.0-clamp(dot(NORMAL,VIEW),0.0,1.0);
	float width = max(fwidth(point.x),fwidth(point.y));
	float detail = fine ? 1.0-smoothstep(.0008,.004,width) : 0.0;
	float gloss = .31;
	float rough = .76;
	vec3 light = vec3(0.0);
	if (UV.x > 5.5) {
		// Keep the pupil geometry, including the slit irises of two peoples.
		float open_eye = 1.0-expression.x;
		float catchlight = smoothstep(.62,.95,base.b);
		base *= mix(.21,1.0,open_eye);
		rough = mix(.77,.257,open_eye);
		gloss = mix(.22,.62,open_eye);
		light = base*open_eye*catchlight*.216;
	} else if (UV.x > 1.5) {
		float strand = UV.x * mix(73.0,576.0,step(3.55,UV.x));
		strand += .81*sin(UV.y*5.2+UV.x*4.0)+fiber_phase;
		float stroke = strand*3.23+1.7*sin(strand*1.38+UV.y*2.0);
		float strand_width = fwidth(strand);
		float stroke_width = fwidth(stroke);
		float band = 1.0-smoothstep(.025,.236,abs(UV.y-.47+.071*sin(strand*.12)));
		float shine = 0.0;
		if (fine) {
			float line = .095*sin(strand)+.076*sin(strand*1.68+UV.y*3.0);
			shine = line*(1.0-smoothstep(.9,3.2,strand_width));
			shine += .103*sin(stroke)*(1.0-smoothstep(.9,3.0,stroke_width));
		}
		base *= .90+shine+.137*band;
		rough = .556-.127*band;
		gloss = .45+.099*band;
		light = vec3(1.,.88,.75) * (rim*rim*.036+.014*band);
	} else if (UV.x > .5) {
		vec2 p = vec2(abs(point.x),point.y-UV.y)*1000.0;
		if (detail>0.0 && point.z<-.08) {
			float grain = fract(52.982*fract(dot(floor(p*1.15),vec2(.06711,.005837))));
			float cheek = 1.0-smoothstep(.0,44.0,length((p-vec2(71.,-58.))*vec2(.83,1.1)));
			base *= 1.0+detail*(grain-.5)*.043;
			base *= vec3(1.0,.965,.949)*vec3(1.0+.041*cheek,1.0,1.0);
			if (UV.x > 1.16) {
				float crow = smoothstep(75.,96.,p.x)*(1.0-smoothstep(102.,118.,p.x));
				float fold = abs(p.y+31.-.27*(p.x-92.));
				float brow = abs(p.y-44.-.0018*p.x*p.x);
				float crease = crow*(1.0-smoothstep(.0,2.1,fold));
				crease += (1.0-smoothstep(32.,74.,p.x))*(1.0-smoothstep(.0,2.,brow));
				base *= 1.0-.094*detail*crease;
			}
		}
		base *= vec3(.976,.953,.944);
		light = base*vec3(1.,.635,.54)*(.048+rim*rim*.136);
		rough = .65;
		gloss = .26;
	}
	ALBEDO = OUTPUT_IS_SRGB ? base : pow(max(base,vec3(0.0)),vec3(2.2));
	EMISSION = OUTPUT_IS_SRGB ? light : light*.51;
	ROUGHNESS = rough;
	SPECULAR = gloss;
}
