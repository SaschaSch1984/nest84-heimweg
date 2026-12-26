shader_type spatial;
// Retain the 0.8.9 armoury surface codes and thread animation.
// All overrides belong to one actor. No global shader parameters.
uniform bool drape=false;
uniform bool gear_only=false;
uniform vec3 weather = vec3(0.0);
uniform float mud_height = .3;
uniform int lod = 0;
uniform float patina = 0.;
uniform float spirit = 0.;
uniform vec3 inscription = vec3(0.0);
varying float upward;
varying vec3 local_pos;
void vertex(){
	local_pos=VERTEX;
	upward = (MODEL_NORMAL_MATRIX * NORMAL).y;
	if(drape && lod<2){
		float drop=clamp(-VERTEX.y,0.,1.);
		float scarf=max(0.,-VERTEX.x-.28);
		float phase=TIME*3.35+VERTEX.x*6.-drop*5.;
		VERTEX.z+=drop*drop*.058*sin(phase)+scarf*.055*cos(phase);
		VERTEX.x+=drop*drop*.048*cos(phase*.7);
		VERTEX.y+=scarf*.071*sin(phase*1.1);
	}
}
void fragment(){
	vec3 base=OUTPUT_IS_SRGB?COLOR.rgb:pow(COLOR.rgb,vec3(2.2));
	vec2 p=local_pos.xy+vec2(.58,-.35)*local_pos.z;
	float pixel=max(fwidth(p.x),fwidth(p.y));
	float fine=(1.-smoothstep(.002,.012,pixel))*float(lod==0);
	float detail=(1.-smoothstep(.01,.04,pixel))*float(lod==0);
	int tag=int(floor(COLOR.a*32.+.5))-20;
	float shade=1.;
	float gloss=0.;
	float glow=0.;
	ROUGHNESS=.72; METALLIC=0.;
	if(lod>0){
		if(tag==2||tag==7||tag==9){
			ROUGHNESS=.42; METALLIC=.3; gloss=.12;
		}
		if(COLOR.a<.5) glow=1.-COLOR.a;
	}else if(tag==1){
		float fibre=p.x*190.+3.6*sin(p.y*18.+p.x*21.)+sin(p.y*41.);
		shade+=detail*.13*sin(fibre)+fine*.075*sin(fibre*2.7);
		ROUGHNESS=.63;
	}else if(tag==2){
		ROUGHNESS=.29; METALLIC=.52; gloss=.21;
		shade+=detail*.066*cos(dot(p,vec2(54.,27.)))+fine*.03*cos(p.x*904.);
	}else if(tag==3){
		float vein=sin(p.x*102.+p.y*64.)+.78*sin(p.y*126.);
		shade+=detail*.072*floor(vein*1.4);
		ROUGHNESS=.88;
	}else if(tag==4){
		shade+=detail*.079*sin(p.x*118.+sin(p.y*24.));
		ROUGHNESS=.58;
	}else if(tag==5){
		shade+=detail*.109*sin(dot(p,vec2(42.,132.))+sin(p.x*51.));
		ROUGHNESS=.43;
	}else if(tag==6){
		shade+=fine*.101*sin(p.x*637.+sin(p.y*341.))*sin(p.y*527.);
		ROUGHNESS=.81;
	}else if(tag==7){
		vec2 tile=p*vec2(14.,21.);
		float x=2.*abs(fract(tile.x+.5*floor(tile.y))-.5);
		float y=fract(tile.y-.65*x*x);
		shade+=detail*(.19-.24*y-.13*x+.19*step(.85,y)-.25*step(.95,y));
		ROUGHNESS=.37; METALLIC=.18; gloss=.16;
	}else if(tag==8){
		shade+=fine*.096*sin(p.x*745.)*sin(p.y*720.);
		ROUGHNESS=.95;
	}else if(tag==9){
		vec2 cut=fract(vec2(p.x*34.+p.y*18.,p.y*26.-p.x*12.));
		shade+=detail*.15*sign(cut.x-cut.y);
		ROUGHNESS=.17; gloss=.45; glow=.21;
	}else if(COLOR.a<.5){
		glow=(1.-COLOR.a)*(1.25+.64*spirit+.32*sin(TIME*3.7+local_pos.y*6.));
		if(gear_only && dot(inscription,inscription)>.001){
			vec3 ink=OUTPUT_IS_SRGB?inscription:pow(inscription,vec3(2.2));
			vec3 origin=local_pos;
			float wave=pow(.5+.5*cos(TIME*3.-length(origin)*12.),4.);
			base=mix(base,ink,wave*.72);
		}
	}
	// Do not tint untagged skin or eyes in the combined hero meshes.
	if((gear_only || (tag>=1 && tag<=10)) && COLOR.a>.5){
		float film=weather.x;
		float grain=.5;
		if(lod==0){
			grain+=.19*sin(dot(p,vec2(38.,112.)))+.14*sin(p.x*125.+sin(p.y*50.)*7.);
			float scored=smoothstep(.957,1.,sin(dot(p,vec2(485.,287.))+sin(p.y*89.)*.84));
			shade-=patina*scored*fine*.44*smoothstep(.42,.54,grain);
		}
		float dirt=smoothstep(.48,1.,weather.z*mud_height+grain*.42);
		float frost=smoothstep(.54,1.,weather.y*(.43+.75*max(upward,0.))+grain*.35);
		vec3 soil=OUTPUT_IS_SRGB?vec3(.30,.205,.135):vec3(.071,.030,.013);
		vec3 snow=OUTPUT_IS_SRGB?vec3(.89,.94,1.):vec3(.77,.87,1.);
		base=mix(base,soil,dirt*.89);
		base=mix(base*(1.-film*.23),snow,frost);
		ROUGHNESS=mix(mix(ROUGHNESS,.14,film),.91,frost);
		METALLIC*=1.-max(frost,dirt);
		gloss=(gloss+film*.24)*(1.-frost);
	}
	float rim=lod<2?pow(clamp(1.-dot(NORMAL,VIEW),0.,1.),2.5):0.;
	ALBEDO=base*shade;
	EMISSION=base*glow+mix(base,vec3(1.),.24)*rim*gloss;
}
