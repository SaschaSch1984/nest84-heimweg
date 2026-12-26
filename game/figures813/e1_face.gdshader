shader_type spatial;
// Painted E2 portrait. Based on figures813/people_face.gdshader.
// Broad colour planes and local roughness catch the scene lights. No baked sun rim.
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
		float center = 1.0-smoothstep(.013,.029,r);
		float band = smoothstep(-.025,-.017,VERTEX.y-origin_y)
			*(1.0-smoothstep(-.007,.002,VERTEX.y-origin_y));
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
			.0021*corners*expression.w*(1.0-smoothstep(.0,.033,abs(rise+.103)));
		VERTEX.z -= lower*skin*.0017*expression.z;
	}
}

void fragment() {
	vec3 base = COLOR.rgb;
	float grazing = 1.0-clamp(dot(NORMAL,VIEW),0.0,1.0);
	float detail = 0.0;
	if (fine) {
		float width = max(fwidth(point.x),fwidth(point.y));
		detail = 1.0-smoothstep(.0008,.004,width);
	}
	float gloss = .29;
	float rough = .76;
	vec3 light = vec3(0.0);
	if (UV.x > 5.5) {
		// Darken the lash line as both lids meet. Keep the two slit irises
		// and all authored eye colours intact.
		float open_eye = 1.0-expression.x;
		float catchlight = smoothstep(.62,.95,base.b);
		base *= mix(.24,.982,open_eye);
		rough = mix(.77,.283,open_eye);
		gloss = mix(.22,.58,open_eye);
		light = base*open_eye*catchlight*.14;
	} else if (UV.x > 1.5) {
		// The large swept highlight stays visible across LOD boundaries.
		float turn = UV.x*10.0+UV.y*3.2+fiber_phase;
		float sweep = sin(turn)*.5+.5;
		float band = 1.0-smoothstep(.026,.255,abs(UV.y-.47+.088*(sweep-.5)));
		float shine = 0.0;
		if (fine) {
			float strand = UV.x * mix(48.0,302.0,step(3.55,UV.x));
			strand += .81*sin(UV.y*5.2+UV.x*4.0)+fiber_phase;
			float line = .126*sin(strand)+.054*sin(strand*1.68+UV.y*3.0);
			shine = line*(1.0-smoothstep(.9,3.2,fwidth(strand)));
			float stroke = strand*2.61+1.7*sin(strand*1.38+UV.y*2.0);
			shine += .072*sin(stroke)*(1.0-smoothstep(.9,3.0,fwidth(stroke)));
		}
		base *= .876+shine+.122*band+.104*sweep;
		base += (vec3(.033,.023,.017)*band+.008)*sweep;
		rough = .598-.129*band-.052*sweep-.048*grazing;
		gloss = .314+.109*band+.051*sweep;
	} else if (UV.x > .5) {
		if (detail>0.0 && point.z<-.08) {
			vec2 p = vec2(abs(point.x),point.y-UV.y)*1000.0;
			float grain = fract(52.982*fract(dot(floor(p*1.15),vec2(.06711,.005837))));
			float cheek = 1.0-smoothstep(.0,44.0,length((p-vec2(71.,-58.))*vec2(.83,1.1)));
			float sweep = sin(p.x*.31+p.y*.47+sin(p.x*.14))*sin(p.x*.14-p.y*.09);
			base *= 1.0+.026*detail*sweep*cheek;
			base *= 1.0+detail*(grain-.5)*.043;
			// Slightly translucent cheek and cool socket. No change of hue
			// on toggling fine detail or when the character moves away.
			base *= 1.0+detail*cheek*vec3(.036,-.006,-.022);
			float mature = smoothstep(1.02,1.08,UV.x);
			float old = smoothstep(1.17,1.23,UV.x);
			float eye = abs(p.x-55.0);
			float orbital = abs(p.y+28.0-.0058*eye*eye);
			float fold = (1.0-smoothstep(12.,32.,eye))*(1.0-smoothstep(.0,2.1,orbital));
			float nose = abs(p.x-29.0+.39*(p.y+64.0));
			float side = (1.0-smoothstep(.0,4.0,nose))*(1.0-smoothstep(11.,33.,abs(p.y+87.)));
			base *= 1.0-detail*(.049*mature+.082*old)*(fold+side);
			if (old>0.0) {
				float crow = smoothstep(75.,96.,p.x)*(1.0-smoothstep(102.,118.,p.x));
				float fan = abs(p.y+30.-.27*(p.x-92.));
				float brow = abs(p.y-44.-.0018*p.x*p.x);
				float crease = crow*(1.0-smoothstep(.0,2.2,fan));
				crease += (1.0-smoothstep(32.,74.,p.x))*(1.0-smoothstep(.0,2.,brow));
				base *= 1.0-.103*detail*crease;
			}
		}
		base *= vec3(1.0,.982,.958);
		light = base*vec3(1.,.737,.64)*.044;
		rough = .765-.051*grazing;
		gloss = .232;
	}
	ALBEDO = OUTPUT_IS_SRGB ? base : pow(max(base,vec3(0.0)),vec3(2.2));
	EMISSION = OUTPUT_IS_SRGB ? light : light*.51;
	ROUGHNESS = rough;
	SPECULAR = gloss;
}
