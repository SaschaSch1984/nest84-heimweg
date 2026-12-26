shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float dusk=0.;
uniform float wet=0.;
varying float strength;
varying float type;
varying float seed;
void vertex() {
	// Shared billboard batch. The alpha channel identifies the source.
	type=COLOR.a;
	seed=COLOR.r;
	vec2 at=UV*2.-1.;
	float phase=VERTEX.x*.57+VERTEX.z*.13+seed*3.;
	float size;
	float dist=distance(CAMERA_POSITION_WORLD,VERTEX);
	vec3 to_eye=normalize(CAMERA_POSITION_WORLD-VERTEX);
	if(type>.8) {
		// Layer of scattered light in front of the lantern glass.
		strength=dusk*(.94+.045*sin(TIME*4.+phase)+.043*sin(TIME*7.+phase));
		strength*=smoothstep(.66,2.,dist);
		size=COLOR.g*1.35;
		VERTEX+=to_eye*.32;
	} else if(type>.4) {
		float age=fract(seed+TIME*.168);
		float drift=age*age*(2.5+wet*2.);
		VERTEX+=vec3(drift+.15*age*sin(TIME*2.+phase),age*4.74,.34*age*sin(2.5*age+phase));
		size=.22+age*1.04;
		strength=.205*smoothstep(.0,.14,age)*(1.-smoothstep(.27,1.,age));
	} else {
		// Glow-worms stay low over the banks.
		float t=TIME*(.61+seed*.8);
		VERTEX+=vec3(.67*sin(t+phase),.22*cos(1.37*t+phase),.53*cos(.79*t+phase));
		strength=dusk*(1.-wet)*(.18+.82*smoothstep(-.86,.75,sin(t*2.+phase)));
		size=.146;
	}
	if (strength<.001) size=0.;
	VERTEX+=(INV_VIEW_MATRIX[0].xyz*at.x+INV_VIEW_MATRIX[1].xyz*at.y)*size;
}
void fragment() {
	vec2 at=UV*2.-1.;
	float r=dot(at,at);
	if(type>.8){
		ALBEDO=vec3(1.,.648,.201);
		ALPHA=strength*(.41*exp(-7.74*r)+.28*exp(-19.*r));
	} else if(type>.4){
		float wave=sin(at.y*8.+TIME+seed*9.)*sin(at.x*8.+TIME*.9);
		ALBEDO=mix(vec3(.798,.787,.759),vec3(.343,.361,.397),dusk);
		ALPHA=strength*(1.-smoothstep(0.,.98,r+.115*wave));
	} else {
		ALBEDO=vec3(1.,.957,.52);
		ALPHA=strength*(.6*exp(-6.*r)+.7*exp(-38.*r));
	}
}
