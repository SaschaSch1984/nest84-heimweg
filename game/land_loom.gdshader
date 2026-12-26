shader_type spatial;
render_mode cull_disabled;
uniform sampler2D silk : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float wind = 1.0;
void vertex() {
	// Blue standard, pennants, stall awnings and their scalloped fringe.
	float tag = COLOR.a;
	if (tag>.9) {
		float phase=VERTEX.z*.65+wind*TIME*2.7-UV.y*5.2+UV.x*2.3;
		float drop=UV.y;
		VERTEX.z+=.029*sin(UV.x*18.)+drop*(.17*sin(phase)+.053*sin(phase*1.9+UV.x*6.));
		VERTEX.x+=drop*drop*(.14+.11*cos(.81*phase));
		VERTEX.y+=drop*(.043*sin(phase+UV.x*5.)+.035);
		NORMAL=normalize(vec3(-.25*sin(UV.x*18.)+.31*drop*cos(phase),.15*sin(phase),1.));
	} else if (tag>.6) {
		float phase=TIME*wind*3.1+VERTEX.x*.73-UV.y*2.;
		VERTEX.z+=UV.y*(.19*sin(phase)+.08);
		VERTEX.y+=UV.y*.055*cos(phase);
		VERTEX.x+=UV.y*(.15+.09*sin(phase));
	} else if (tag>.25) {
		VERTEX.z+=UV.y*.044*sin(TIME*wind*3.+VERTEX.x+VERTEX.z);
	}
}
void fragment() {
	vec3 cloth=COLOR.rgb;
	float stripe=sin(UV.x*6.28318);
	if(COLOR.a>.9){
		cloth=texture(silk,UV).rgb;
		cloth*=.96+.047*cos(UV.x*18.+.4*UV.y)+.035*sin(UV.x*39.);
	} else if(COLOR.a>.6) {
		cloth=mix(cloth,vec3(.99,.78,.41),1.-smoothstep(.043,.08,min(min(UV.x,1.-UV.x),UV.y)));
	} else {
		cloth*=.93+.055*cos(UV.x*6.28318)+.035*stripe;
		if (COLOR.a>.25) cloth=mix(cloth,vec3(.97,.67,.29),smoothstep(.79,.88,UV.y));
	}
	if(!FRONT_FACING) NORMAL=-NORMAL;
	ALBEDO=cloth;
	EMISSION=cloth*(COLOR.a>.6?.19:.05);
	ROUGHNESS=.86;
	SPECULAR=.12;
}
