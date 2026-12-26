shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform int kind = 0;
uniform float dusk=0.;
uniform sampler2D city_lamps : hint_default_black, filter_linear, repeat_disable;
uniform float rain=0.;
varying vec3 worldp;
varying vec3 worldn;
float dice(vec2 p){
 vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
 v+=dot(v,v.zxy+33.33);
 return fract((v.x+v.y)*v.z);
}
float noise2(vec2 uv) {
 vec2 l=floor(uv);
 vec2 f=fract(uv);
 f=f*f*(3.-2.*f);
 return mix(mix(dice(l),dice(l+vec2(1.,0.)),f.x),mix(dice(l+vec2(0.,1.)),dice(l+vec2(1.)),f.x),f.y);
}
float ridge(vec2 p) {
 return 1.-abs(2.*noise2(p)-1.);
}
float alpine(vec2 p) {
 return (ridge(p*.061)-.54)*.6+(ridge(p*.129)-.51)*.295+(ridge(p*.37)-.51)*.105;
}
void vertex() {
 if (kind==4) {
    float distant=smoothstep(76.,153.,distance(CAMERA_POSITION_WORLD,VERTEX));
    VERTEX.y+=alpine(VERTEX.xz)*19.*distant*smoothstep(14.,42.,VERTEX.y);
 }
 worldp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 worldn=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
}
uniform float winter=0.;
void fragment() {
 vec3 base=COLOR.rgb;
 vec3 n=abs(worldn);
 vec2 uv=n.y>.65?worldp.xz:n.x>.65?worldp.zy:worldp.xy;
 float distance_m=length(VERTEX);
 float far_f=1.-smoothstep(9.,32.,distance_m);
 float footprint=max(length(dFdx(uv)),length(dFdy(uv)));
 float cloud=noise2(uv*.86);
 float grit=noise2(uv*8.13);
 float grain=(noise2(uv*87.)-.5)*(1.-smoothstep(.004,.045,footprint));
 float dust=(noise2(uv*26.15)-.5)*(1.-smoothstep(.012,.065,footprint));
 float h=0.;
 float emission=0.;
 vec3 sheen=vec3(0.);
 float wet=0.;
 bool path=kind==1 || (kind==2 && n.y>.8 && worldp.y<.03 && abs(worldp.x)<3.54) || (kind==3 && worldp.y<.04 && base.r>base.g);
 if ((kind==4 && worldp.y>13.) || (kind==5 && length(worldp.xz)>400.)){
    vec2 p=worldp.xz+worldp.y*vec2(.39,.17);
    float rock=alpine(p);
    float bands=.47*ridge(p*.47)+.25*ridge(p*.96)+.125*noise2(p*1.9);
    float slope=1.-n.y;
    float snow=smoothstep(47.,71.,worldp.y+rock*49.+bands*17.-slope*89.);
    vec3 mineral=mix(vec3(.151,.182,.238),vec3(.51,.532,.54),clamp(.35+rock*.69+bands*.61+worldn.x*.25,0.,1.));
    vec3 cap=mix(mineral,vec3(.78,.848,.907)*(.79+.29*bands),snow);
    base=mix(base,cap,smoothstep(13.,29.,worldp.y));
    base*=.81+.14*cloud;
    h=.018*rock+.005*bands;
 } else if(kind==4) {
   // Leave the coloured road network intact. Sand grades into a darker wet strand.
   float patch=noise2(uv*.238+vec2(.34*cloud));
   float sand=smoothstep(.86,1.08,base.r/max(.01,base.g)) * smoothstep(.44,.64,base.r);
   float dark=1.-smoothstep(.15,.55,worldp.y-(worldp.x>270.?4.52:2.25)+.089*patch);
   float wave=sin(dot(uv,vec2(4.4,17.1))+3.3*noise2(uv*vec2(.75,1.85))+.28*grit);
   float flint=smoothstep(.69,.86,dust+.61*grit)*far_f;
   float tufts=smoothstep(.27,.75,.48*patch+.29*grit+.18*cloud+.23*grain);
   vec3 moor=base*mix(vec3(.55,.65,.60),vec3(.98,.89,.76),tufts);
   vec3 beach=base*vec3(.897,.822,.762)*(.81+.29*patch+.16*grit+.23*dust+.29*grain+.036*wave*far_f);
   beach=mix(beach,beach*vec3(.568,.612,.668),dark);
   base=mix(moor,beach,sand)*(.998-.145*rain);
   base=mix(base,vec3(.24,.205,.167),flint*.52);
   h=far_f*(.006*grit+.004*dust+.002*grain+.004*wave*sand+.009*flint);
   wet=sand*dark*.77+.21*rain;
 } else if(path) {
   vec2 st=(uv+vec2(grit-.5,dust*.38+cloud-.5)*.032)*vec2(2.84,4.35);
   float row=floor(st.y);
   st.x+=dice(vec2(row,3.456))*.29+.49*mod(row,2.);
   vec2 brick=floor(st);
   float a=dice(brick);
   vec2 f=abs(fract(st)-.5);
   float edge=1.-pow(pow(f.x*2.,5.)+pow(f.y*2.,5.),.2);
   float grout=smoothstep(.02,.135,edge);
   float grit2=.58*grit+.29*dust+.3*grain;
   float coverage=kind==2?1.:1.-smoothstep(2.08,3.47,abs(worldp.x)+.56*cloud+.46*grit);
   if(worldp.z<17.3)coverage=1.;
   vec3 tint=mix(vec3(.355,.36,.36),vec3(.677,.615,.532),a*.88+.14*grit);
   vec3 stone=mix(vec3(.28,.242,.20),tint,grout);
   vec3 soil=mix(vec3(.39,.313,.234),vec3(.68,.53,.344),grit2+.19*cloud);
   base=mix(soil,stone,coverage);
   base=mix(vec3(.54,.485,.391),base,far_f);
   base*=.87+.22*grit2+.19*grain+.13*dust+.13*cloud;
   h=(.014*grout*coverage+.005*grit+.0015*dust+.0007*grain)*far_f;

   // Inlaid sun compass and fan-laid paving on the market square.
   vec2 offset=worldp.xz+vec2(0.,2.);
   float radius=length(offset);
   if(radius<5.43 && kind==1) {
     float d=radius+.009*(grit+dust-.5);
     float phi=atan(offset.y,offset.x+.00001);
     float radial=abs(fract(phi*(16./PI)+.5)-.5);
     float width=clamp(footprint*.66,.008,.077);
     float arc=1.-smoothstep(.425-width,.457+width,abs(d-4.92));
     float joints=smoothstep(.03,.113,radial);
     float blocks=(1.-smoothstep(.18,.226,abs(d-4.92)))*joints;
     float rim=1.-smoothstep(.034,.074+width,abs(abs(d-4.92)-.331));
     vec3 tile=mix(vec3(.29,.262,.241),vec3(.596,.53,.42),.27*grit+.67*blocks);
     vec3 bronze=vec3(.825,.62,.345)*(.752+.21*cloud+.104*grit+.1*grain);
     base=mix(base,mix(tile,bronze,rim),arc*far_f);
     // A pair of four-pointed stars with alternating stone and brass facets.
     float sector=mod(phi+.785398,1.570796)-.785398;
     vec2 local=vec2(cos(sector),sin(sector))*d;
     float length_a=local.x+abs(local.y)*3.22;
     float length_b=(local.x+abs(local.y)+3.9*(local.x-abs(local.y)))*.7071;
     float sd=min(length_a-3.98,length_b-2.67);
     float star=1.-smoothstep(-.02,.08+width*2.7,sd);
     float rings=min(abs(d-2.52),abs(d-1.44));
     float border=1.-smoothstep(.06,.099+width,rings);
     float fine=1.-smoothstep(.018,.038+width,abs(rings-.148));
     float center=1.-smoothstep(.39,.437+width,d);
     float outer=1.-smoothstep(.17,.27+width*2.7,sd);
     vec3 shade=mix(vec3(.174,.219,.225),vec3(.376,.363,.321),step(0.,sector)*.86+.14*grit);
     base=mix(base,shade,(border*.928+fine*.45)*far_f*(1.-star));
     base=mix(base,shade,outer*far_f);
     float patina=(.67+.33*step(0.,sin(phi*4.)))*(.69+.31*grout);
     base=mix(base,bronze,star*patina*far_f);
     base=mix(base,vec3(.33,.249,.131),center*far_f);
     base=mix(base,bronze,(1.-smoothstep(.283,.334,d))*far_f);
     h+=.004*(blocks+border+star)*far_f;
   }
   if(kind==2) {
     float curb=smoothstep(3.015,3.05,abs(worldp.x));
     float stripe=1.-smoothstep(.027,.047,abs(abs(worldp.x)-3.157));
     base=mix(base,vec3(.406,.362,.28)*(.76+.22*grout+.17*grit),curb*.74);
     base=mix(base,vec3(.76,.563,.306),stripe*.87);
   }
   if(rain>.0 && distance_m<33.) {
     wet=smoothstep(.525,.693,cloud*.74+.185*grit+.12*(1.-grout)+.06*dust)*far_f;
     float sky=smoothstep(.31,.91,1.-dot(VIEW,NORMAL))*(1.-.86*dusk);
     base=mix(base*.776,vec3(.526,.608,.696),wet*.355*sky);
     vec2 cell=uv*1.77;
     float t=fract(TIME*1.47+dice(floor(cell)));
     float ring=length(fract(cell)-.5)-t*.426;
     float ripple=(1.-smoothstep(.009,.051,abs(ring)))*(1.-t);
     wet=clamp(wet*1.54,0.,1.);
     h=h*(1.-.81*wet)+.005*ripple*wet;
     float lantern=0.;
     if(kind==2 || abs(worldp.z-22.)<14.){
       vec2 delta=abs(worldp.xz-vec2(0.,22.))-vec2(3.86,4.4);
       lantern=1.-smoothstep(.18,3.8,length(vec2(delta.x*1.24,delta.y*.49)));
     }
     sheen=wet*(vec3(.156,.204,.237)*(.24+.76*sky)+vec3(1.,.51,.128)*lantern*dusk*.39+vec3(ripple*.29));

   }
 } else {
   float raw=dot(base,vec3(.24,.62,.14));
   if(kind==2 && worldp.y>1.61 && worldp.y<2.32 && base.r>.82 && base.g>.53 && base.b<.64){
     emission=dusk*(.89+.06*sin(TIME*4.5+worldp.x)+.05*sin(TIME*8.7+worldp.z));
   }
   if(kind==0 && (distance(base,vec3(1.,.706,.282))<.021 || (distance(base,vec3(1.,.804,.361))<.021 && worldp.y>2. && worldp.y<2.68 && worldp.z< -9.6 && worldp.z> -10.1 && abs(worldp.x+22.)<1.6))) {
     emission=(.09+.87*dusk)*(.94+.05*sin(TIME*4.4+worldp.x)+.05*sin(TIME*7.+worldp.z));
   }
   bool pane=distance(base,vec3(.204,.318,.439))<.018 || distance(base,vec3(.392,.533,.608))<.018;
   base=mix(vec3(raw),base,.93);
   bool wood=base.r>base.g*1.22 && base.b<base.r*.84 && base.r<.74;
   bool stone=(kind==0 || kind==2) && n.y<.35 && base.r>.52 && abs(base.r-base.b)<.181 && base.r>base.b;
   bool roof=kind==0 && worldp.y>2.9 && n.y>.24 && n.y<.94 && (base.r>base.g*1.46 || base.b>base.r*1.47);
   bool downtown=abs(worldp.x+8.)<24. && abs(worldp.z+4.)<18.;
   bool glass=kind==0 && worldp.y>0.85 && n.y<.01 && (downtown ? pane : (base.b>base.r*1.51 && base.b<.66 && base.g<.57));
   if(roof){
     vec2 tile=vec2(n.x>n.z?worldp.z:worldp.x,worldp.y)*vec2(3.88,4.0);
     tile.x+=mod(floor(tile.y),2.)*.5;
     vec2 q=fract(tile);
     float tile_tone=dice(floor(tile));
     float seam=smoothstep(.0,.08,min(min(q.x,1.-q.x),q.y));
     float rim=smoothstep(.028,.08,q.y)-smoothstep(.09,.15,q.y);
     base*=.52+.25*seam+.2*tile_tone+rim*.17+.095*dust+.12*cloud;
     h=(.009*seam+.008*(1.-q.y)+.001*dust)*far_f;
   } else if(glass){
     vec2 panes=abs(fract(uv*vec2(4.,3.2))-.5);
     float grille=smoothstep(.447,.49,max(panes.x,panes.y));
     float gleam=smoothstep(.35,.8,cloud*.75+grit*.17+.17*worldn.z);
     base=mix(vec3(.10,.158,.205),vec3(.395,.623,.668),gleam);
     base=mix(base,vec3(.263,.203,.151),grille);
     float occupied=smoothstep(.22,.51,dice(vec2(floor(worldp.y/3.15),floor((worldp.x+worldp.z)*.235))));
     emission=(1.-grille)*occupied*dusk*(.63+.27*cloud+.1*grit);
     base=mix(base,vec3(.98,.58,.21),emission);
     h=-.002*grille*far_f;
   } else if(stone){
     vec2 coursing=(uv+vec2(grit-.5,dust*.38+cloud-.5)*.045)*vec2(1.73,3.19);
     coursing.x+=floor(coursing.y)*.537;
     vec2 q=2.*abs(fract(coursing)-.5);
     float mortar=1.-smoothstep(.838,.996,max(q.y,q.x)+.29*pow(q.x*q.y,3.));
     base*=.46+.33*mortar+.16*dice(floor(coursing))+.14*grit+.18*grain;
     h=(.011*mortar+.002*grit+.002*grain)*far_f;
   } else if(wood) {
     float fibre=noise2(uv*vec2(54.,1.6)+vec2(cloud*1.38,0.));
     base*=.71+.28*fibre+.14*grit+.1*grain;
     h=(.0023*fibre+.0004*grain)*far_f;
   } else if(base.g>base.r*1.05) {
     base*=vec3(.83,.78,.79)*(.73+.24*grit+.24*cloud+.24*grain+.16*dust);
     h=(grit*.003+dust*.003)*far_f;
   } else {
     base*=.708+.205*grit+.166*cloud+.214*dust+.25*grain;
     if (kind==0 && base.r>.60 && base.r>base.b*1.25 && n.y<.4) {
        float floor_wear=1.-smoothstep(.0,.58,mod(worldp.y,3.15));
        base*=vec3(.94,.938,1.015)*(.95-.19*floor_wear+.09*noise2(uv*vec2(5.,.53)));
     }
     base*=.78+.22*smoothstep(-.05,.42,worldp.y);
     h=(.002*grit+.0016*dust+.00055*grain)*far_f;
   }
 }
 if (winter>0.) {
   float cover=smoothstep(.22,.82, n.y+grit*.11-.04);
   vec3 drift=vec3(.84,.9,.98)*(.79+.14*grit+.08*cloud+.05*dust);
   base=mix(base,drift,cover*(kind==1?.44:.94));
   h*=1.-.71*cover;
 }
 vec3 axisX=dFdx(VERTEX);
 vec3 axisY=dFdy(VERTEX);
 vec3 t=cross(axisY,NORMAL);
 vec3 b=cross(NORMAL,axisX);
 float det=dot(axisX,t);
 vec3 deriv=dFdx(h)*t+dFdy(h)*b;
 NORMAL=normalize(max(abs(det),.0000001)*NORMAL-sign(det)*deriv*.29);
 EMISSION=vec3(1.,.616,.245)*emission+sheen;
 if (dusk>.01 && kind<3 && worldp.y<5. && distance_m<65.) {
    vec2 p=(worldp.xz+vec2(48.,24.))/64.;
    float glow=texture(city_lamps,p).r;
    float slope=1.-smoothstep(2.35,5.,worldp.y);
    float shimmer=1.+.025*sin(4.5*TIME+worldp.x*.41);
    float bounce=glow*slope*dusk*shimmer*(1.-smoothstep(49.,65.,distance_m));
    EMISSION+=vec3(1.,.53,.174)*(.065+.57*base)*bounce*(.81+.24*grit+.18*wet);
 }
 ALBEDO=OUTPUT_IS_SRGB?base:pow(base,vec3(2.2));
 ROUGHNESS=path?.82-.62*wet:.94-.49*wet;
 SPECULAR=path?.29+.42*wet:.16;
}
