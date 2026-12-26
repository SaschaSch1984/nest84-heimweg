extends RefCounted
## Hand-built meshes for the Heimweg armoury. All coordinates are in metres.
## The builder appends triangles to the actor's current animated limb.
## Only a string and an arrow need their own animation nodes. The actor owns
## the finished meshes, the existing materials, and the outfit cache.

const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const DARK=Color("202033")
const LINEN=Color("ffefcb")
const RUST=Color("814430")
const STEEL=Color("dbedf5")
const WOOD=Color("774129")
const STEPS=[0.,.135,.31,.52]

const Finish=preload("res://arsenal/finish.gd")
static var surfaces:ShaderMaterial
static var mantle:ShaderMaterial

## The mesh already has an unused interval between the rune glow channel
## (0.035..0.39) and opaque cloth (1). Store nine surface tags there. There
## is no ALPHA write: every limb stays one opaque pass, including the cape.
static func _surface(color:Color,r:Dictionary)->Color:
	var family_id:=Finish.FAMILIES.find(r.get("family",""))
	if family_id<1:return color
	return Color(color,(20.+family_id)/32.)

static func material_for(cape:bool)->ShaderMaterial:
	if surfaces==null:
		surfaces=ShaderMaterial.new()
		surfaces.shader=Shader.new()
		surfaces.shader.code="""
shader_type spatial;
uniform bool drape=false;
varying vec3 local_pos;
void vertex(){
	local_pos=VERTEX;
	if(drape){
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
	float fine=1.-smoothstep(.002,.012,pixel);
	float detail=1.-smoothstep(.01,.04,pixel);
	int tag=int(floor(COLOR.a*32.+.5))-20;
	float shade=1.;
	float gloss=0.;
	float glow=0.;
	ROUGHNESS=.72;
	if(tag==1){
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
		glow=(1.-COLOR.a)*(1.4+.37*sin(TIME*3.7+VERTEX.y*6.));
	}
	float rim=pow(clamp(1.-dot(NORMAL,VIEW),0.,1.),2.5);
	ALBEDO=base*shade;
	EMISSION=base*glow+mix(base,vec3(1.),.24)*rim*gloss;
}"""
		mantle=surfaces.duplicate()
		mantle.set_shader_parameter("drape",true)
	return mantle if cape else surfaces

static func aged(col:Color,wear:int)->Color:
	if wear==0:return col
	var out:=col.lerp(Color("71503e"),STEPS[wear]*.77).darkened(STEPS[wear]*.57)
	if wear==3:out.a=1.
	return out

static func tone(row:Dictionary,dye,part:String)->Color:
	var hard:bool=int(row.weight)>=2 or part in ["offhand","necklace"]
	var primary:=Color(row.metal if hard else row.cloth)
	if part=="necklace":primary=Color(row.gem)
	if part in ["boots","gloves","legs"]:primary=primary.lerp(Color(row.cloth),.41)
	var coated:bool=(row.get("surface","")=="primary" and part!="necklace") or (part=="necklace" and row.get("part","")=="Einlage")
	if coated:primary=Color(row.tint)
	if dye!=null:primary=dye
	primary=aged(primary,row.wear)
	return _surface(primary,row) if coated else primary

static func trim(row:Dictionary,glow)->Color:
	var col:=Color(row.trim)
	if glow!=null:col=Color(glow,.06)
	elif row.rune_color!="":col=Color(Color(row.rune_color),.18)
	elif row.get("surface","")!="" and row.slot!="weapon":
		var zone:=Finish.zones(row)
		if (zone&Finish.TRIM)!=0 or row.get("surface","")=="wrap":
			return _surface(aged(Color(row.tint),row.wear),row)
	return aged(col,row.wear)

static func stone(r:Dictionary)->Color:
	var col:=Color(r.gem)
	if r.rune_color!="":col=Color(Color(r.rune_color),.035)
	elif Finish.zones(r)&Finish.JEWEL:return _surface(aged(Color(r.tint),r.wear),r)
	elif r.rank>=3:col.a=.39
	return aged(col,r.wear)

## A finger offers three units. The band and bevels follow its proximal
## phalanx. Offset the visible crown just beyond the stylized palm or glove.
static func finger(h,items:Array,root:Vector3,joint:Vector3,outward:Vector3,radius:float)->void:
	var cursor:=0
	var axis:=(joint-root).normalized()
	var normal:=(outward-axis*axis.dot(outward)).normalized()
	for row:Dictionary in items:
		var width:=clampi(int(row.get("width",1)),1,3)
		if cursor+width>3:break
		var t:=(cursor+width*.5)/3.
		cursor+=width
		if not row.has("metal"):continue
		var metal_color:=aged(Color(row.metal),row.wear)
		if row.get("surface","")=="primary":
			metal_color=_surface(aged(Color(row.tint),row.wear),row)
		var bevel:=aged(Color(row.trim),row.wear)
		var magic:int=row.get("enchant",-1)
		if row.wear<3 and magic in [0,1,2]:
			bevel=Color([Color("ff6637"),Color("79dcff"),Color("78ffa9")][magic],.12)
		var center:=root.lerp(joint,.12+.76*t)+normal*(.017 if radius<.022 else .003)
		var half_width:=root.distance_to(joint)*(.117*width-.009)
		var band:=radius+.003
		h._rod(center-axis*half_width,center+axis*half_width,band,band,metal_color,10)
		for signum:int in [-1,1]:
			var end:=center+axis*(half_width*signum)
			h._rod(end-axis*.001,end+axis*.001,band+.0008,band+.0008,bevel,9)
		var top:=center+normal*band
		var size:=.0041+.0017*width
		h._rod(top-normal*.002,top+normal*.002,size*1.14,size*1.28,bevel,6)
		h._rod(top+normal*.002,top+normal*.009,size,size*.59,stone(row),4+int(row.school)%3)
		if row.wear>1:
			var side:=axis.cross(normal)
			h._rod(top-side*size*1.8-axis*half_width,top-side*size+axis*half_width,.0017,.0004,DARK,4)

## Shape of a family seal, repeated on armour, buckles and shield.
static func crest(h,r:Dictionary,p:Vector3,n:Vector3,u:Vector3,radius:float)->void:
	var v:=n.cross(u)
	var gem:=stone(r)
	var frame:=aged(Color(r.trim),r.wear)
	var rim:=aged(Color(r.cloth),r.wear)
	if Finish.zones(r)&Finish.TRIM:frame=_surface(aged(Color(r.tint),r.wear),r)
	var sides:=4+int(r.school)%3
	var bar:=radius*.092
	h._rod(p-n*radius*.22,p+n*radius*.07,radius,radius*.92,frame,2*sides)
	h._rod(p+n*radius*.066,p+n*radius*.11,radius*.85,radius*.83,rim,2*sides)
	var top:=p+n*radius*.15
	for j in sides:
		var theta:=TAU*j/sides + (PI/sides if r.school>=5 else 0.)
		var ray:=u*sin(theta)+v*cos(theta)
		h._rod(top+ray*radius*.21,top+ray*radius*.81,bar*1.63,.0004,frame,4)
		if r.rank>=2:
			h._rod(top+ray*radius*.77,top+ray*radius*.77+n*bar,bar,bar*.6,gem,5)
	h._rod(top,top+n*radius*.25,radius*.41,radius*.18,gem,sides)
	if r.wear>=1:
		var point:=top-v*radius*.42+u*radius*.43
		h._rod(point+v*radius*.25,point-u*radius*.49,bar,.001,DARK,4)
		if r.wear>=2:
			h._rod(point+u*radius*.26,point-u*radius*.53-v*radius*.27,bar,.001,RUST,4)

## Extra plates and embroidered leather on the existing tailored torso.
static func cuirass(h,r:Dictionary,plate:Color,hem:Color)->void:
	var center:=Vector3(0,1.083,-.213)
	var light:bool=r.weight==1
	if r.get("family","")=="scale" and r.surface=="primary":
		for row in 3:
			for i in 9:
				var a:float=(float(i)-4.+.45*(row%2))*.209
				var n:=Vector3(sin(a),0.,-cos(a))
				var at:=Vector3(n.x*.244,.992+row*.046,n.z*.212)
				if absf(at.x)<.072 and row!=0:continue
				h._scute(at,n,-Y,.026,.046,plate.lightened(.039*row),plate.darkened(.42))
	for d:int in [-1,1]:
		var dir:=X*d
		var seam:=center+dir*.057
		var q:=Vector3(.126*d,1.182,-.185)
		var lower:=Vector3(.088*d,.966,-.195)
		h._rod(lower,seam,.012,.017,hem,6)
		h._rod(seam,q,.016,.009,hem,6)
		if light:
			for j in 3:
				var p:=seam+Y*(.031*j)
				h._rod(p,p-dir*.113+Y*.031,.005,.005,hem,5)
		else:
			var count:int=3 if r.weight==3 else 2
			for i in count:
				var at:=Vector3(d*(.064+.025*i),1.187-i*.051,-.201+.009*i)
				h._form(at,[[-.064,.006,.003,0,-.021*d],[-.008,.042,.014],[.037,.033,.019,.004,.013*d]],plate.lightened(.11+.06*i),6)
				h._rod(at-dir*.017-Y*.051,at-Z*.014+Y*.021,.004,.008,hem,4)
		if r.rank>=2:
			h._rod(q,Vector3(d*.146,1.222,-.191),.014,.005,stone(r),5)
		for j in int(r.wear):
			var cut:=Vector3(d*(.042+j*.029),1.273-.077*j,-.227+.008*j)
			h._rod(cut,cut+dir*.056-Y*.064+Z*.019,.009,.002,DARK,5)
			h._rod(cut+Y*.005,cut+dir*.049-Y*.049+Z*.016,.004,.001,RUST if j else STEEL,4)
	crest(h,r,center-Y*.036-Z*.014,-Z,-X,.041 if light else .058)
	if r.weight==3:
		for d:int in [-1,1]:
			var anchor:=Vector3(.196*d,.932,0)
			for j in 3:
				var y:=.047*j
				h._form(anchor,[[-.12-y,.062,.137,0,.03*d],[-.042-y,.057,.131,0,.016*d]],plate.darkened(.094*j),8)
				h._form(anchor,[[-.122-y,.064,.138,0,.03*d],[-.11-y,.064,.14,0,.029*d]],hem,8)

static func headpiece(h,r:Dictionary,head:Vector3,style:int)->void:
	var trim_color:=h._trim("head") as Color
	var pin:=head+Y*.034-Z*(.256 if style in [5,6] else .22)
	if style==2:pin=head+Vector3(.0,.121,-.193)
	if style==1:pin=head+Y*.043-Z*.197
	if style in [4,7]:return
	crest(h,r,pin,-Z,-X,.032 if style<=2 else .044)
	if r.rank>=2 and style==3:
		var anchor:=head+Y*.189
		for i in 4:
			var vane:=anchor+Z*.033*i
			h._rod(vane,vane+Y*(.14-.016*i)+Z*.052,.035,.01,trim_color if i==0 else stone(r),5)
	if r.wear>=2:
		var at:=pin+X*.02+Y*.015
		h._rod(at,at+X*.047+Y*.031+Z*.021,.007,.002,DARK,4)

static func shield(h,r:Dictionary,p:Vector3,n:Vector3,right:Vector3,round_shield:bool)->void:
	var size:=.116 if round_shield else .158
	var core:=p+n*(.119 if round_shield else .097)
	crest(h,r,core,n,right,size)
	for side:int in [-1,1]:
		var at:=core+right*.043*side
		for i in int(r.wear):
			var cut:=at+right*.032*i*side+Y*(.08-.067*i)+n*(.038-.012*i)
			h._rod(cut,cut+right*.085*side-Y*.096-n*.05,.011,.002,RUST if i==1 else DARK,4)

var h
var family:int
var rank:int
var wear:int
var mode:String
var grip:Vector3
var axis:Basis
var edge:Color
var gem:Color
var metal:Color
var gild:Color
var wrap:Color
var wood:Color
var width:float
var hook:float
var cord:Color
var cross_grip:=false
var gem_pommel:=false

func _frame(shaft:Vector3,side:Vector3)->void:
	var dy:=shaft.normalized()
	var dz:=side.cross(dy).normalized()
	axis=Basis(dy.cross(dz),dy,dz)

func _p(x:float,y:float,z:float=0.)->Vector3:
	return grip+axis*Vector3(x,y,z)

func _bar(x1:float,y1:float,x2:float,y2:float,r1:float,r2:float,col:Color,z:float=0.,n:int=6)->void:
	h._rod(_p(x1,y1,z),_p(x2,y2,z),r1,r2,col,n)

func _cut_gem(x:float,y:float,z:float,w:float,length:float,d:float,col:Color)->void:
	h._form(_p(x,y,z),[[-length,.001,.001],[-length*.08,w,d],[length*.26,w*.79,d*.79],[length,.001,.001]],col,5+family%3,axis)

func _hoop(x:float,y:float,z:float,radius:float,band:float,col:Color,steps:int=12,arc:float=TAU)->void:
	for j in steps:
		var a:=(TAU-arc)*.5+arc*j/steps
		var b:=a+arc/steps
		_bar(x+radius*sin(a),y+radius*cos(a),x+radius*sin(b),y+radius*cos(b),band,band,col,z,5)

func _handle(start:float,end:float,thick:float)->void:
	_bar(0,start,0,end,thick,thick*.92,wood,0,9)
	_bar(0,-.108,0,.109,thick*1.19,thick*1.22,wrap,0,8)
	for i in 6:
		var y:=-.097+i*.038
		_bar(0,y,0,y+.008,thick*1.27,thick*1.27,gild if i in [0,5] else wrap.lightened(.14),0,8)
	for t:float in [start,end-.037]:
		_bar(0,t,0,t+.041,thick*1.35,thick*1.45,gild,0,8)
	if wear>0:
		_bar(-thick*.74,end-.073,thick*.63,end-.042,.006,.001,DARK,thick*.86,4)

func build(actor,hand:Vector3,r:Dictionary)->void:
	h=actor
	mode=r.kind
	grip=hand
	family=int(r.school)
	rank=int(r.rank)
	wear=int(r.wear)
	var primary:Color=h.outfit_data.get("dyes",{}).get("weapon",Color(r.metal))
	metal=aged(primary,wear)
	wrap=aged(Color(r.cloth),wear)
	wood=aged(WOOD.lerp(Color(r.cloth),.52),wear)
	gild=aged(Color(r.trim),wear)
	edge=trim(r,h.outfit_data.get("glow",{}).get("weapon"))
	if edge.a>.96:edge=aged(STEEL.lerp(Color(r.trim),.29),wear)
	gem=stone(r)
	cord=edge
	var target:=Finish.zones(r)
	if target:
		var tint:=_surface(aged(Color(r.tint),wear),r)
		if target&Finish.METAL:
			metal=_surface(aged(h.outfit_data.get("dyes",{}).get("weapon",Color(r.tint)),wear),r)
			if edge.a>.96:edge=metal.lightened(.42)
		if target&Finish.WOOD:
			if mode in ["crossbow","repeater"] and r.surface=="wrap":
				wrap=tint
				cross_grip=true
			elif mode!="tome":wood=tint
		if target&Finish.WRAP:wrap=tint
		if target&Finish.TRIM:gild=tint
		gem_pommel=r.part=="Knaufstein"
		if target&Finish.STRING:cord=tint
	width=.88+.094*(family%3)+rank*.037
	hook=(family-4.5)*.021
	_frame(Vector3(.468,-.36,-.818),Vector3(.06,.91,-.463))
	match mode:
		"sword","greatsword","saber","rapier","dagger","twin":_sword()
		"axe","greataxe","hammer","mace":_impact()
		"spear","halberd","scythe":_pole()
		"bow","longbow":_bow()
		"crossbow","repeater":_crossbow()
		"staff","wand":_staff()
		"tome":_book()

func _sword()->void:
	if mode=="twin":_frame(Vector3(-.122,-.305,-.914),Vector3(.112,.91,-.45))
	var spec:Vector3={
		"sword":Vector3(.83,.065,.168),"greatsword":Vector3(1.075,.102,.248),
		"saber":Vector3(.857,.06,.154),"rapier":Vector3(.907,.027,.161),
		"dagger":Vector3(.422,.058,.107),"twin":Vector3(.546,.067,.135)}[mode]
	var guard_y:=.142
	var guard_w:=spec.z*width
	_handle(-.285 if mode=="greatsword" else -.153,guard_y,.027)
	if mode!="twin":_cut_gem(0,-.291 if mode=="greatsword" else -.17,0,.048,.075,.05,gem)
	for side:int in [-1,1]:
		var tip:=guard_w*side
		var high:=guard_y+hook*(1. if mode!="saber" else float(side))
		_bar(0,guard_y,tip*.61,guard_y-.016,.043,.028,gild)
		_bar(tip*.61,guard_y-.016,tip,high,.026,.014,gild)
		_cut_gem(tip,high,0,.021,.036,.027,gem)
		if rank>=2:
			_bar(.032*side,guard_y,tip*.62,guard_y+.118,.027,.001,edge)
		if rank>=4:
			_bar(tip*.58,guard_y,tip*1.18,high+.11,.022,.001,gild)
			_bar(tip*.26,guard_y,tip*.83,guard_y-.096,.019,.001,metal)
		if mode=="twin":_bar(0,-guard_y,-tip,-high,.039,.012,gild)
	if mode in ["saber","rapier"]:
		var x:=guard_w
		_bar(x,guard_y+hook,x*.81,-.087,.015,.013,gild)
		_bar(x*.81,-.087,0,-.138,.014,.013,gild)
		if mode=="rapier":
			h._form(_p(0,guard_y),[[-.095,.138,.122],[-.026,.108,.107],[.036,.051,.041]],metal,10,axis)
			_bar(0,guard_y-.096,0,guard_y-.078,.145,.143,gild,0,10)
	for side:int in [-1,1]:
		_cut_gem(0,.15,.046*side,.044,.069,.023,gild)
		_cut_gem(0,.15,.064*side,.027,.042,.015,gem)
	var bend:=.245 if mode=="saber" else hook*.43 if mode=="twin" else 0.
	_blade(guard_y+.016,spec.x,spec.y*width,bend)
	if mode=="twin":
		axis=axis.rotated(axis.z,PI)
		_blade(guard_y+.016,spec.x,spec.y*width,bend)

## Diamond grind with a faceted fuller and two bevels. Edge nicks displace
## only one side of a section. A broken weapon ends at a jagged fracture.
func _blade(start:float,length:float,breadth:float,bend:float)->void:
	var depth:=minf(.033,breadth*.48)
	var spear:bool=mode in ["spear","halberd"]
	var facets:=[edge,metal.lightened(.09),metal.darkened(.29),edge,edge,metal.lightened(.11),metal.darkened(.17),edge]
	var prev:=[]
	var count:=15 if wear!=3 else 9
	var distance:=length*(.952+.015*rank+.014*(family%4))
	for i in count:
		var t:=i/14.
		var y:=start+distance*t
		var cx:=bend*t*t*t
		var taper:=1.-.273*t
		if spear:taper=.33+sin(pow(t,.71)*PI)*.74-.22*t
		elif family%3==1:taper+=.16*sin(t*PI*3.)
		elif family%3==2:taper+=.08*sin(t*PI*5.)-.095
		if i>=12:taper*=(14-i)*.337
		var w:=breadth*taper
		var d:=depth*taper
		var fracture:bool=i==8 and wear==3
		var chip_l:float=.36 if wear>=1 and i==5 or wear>=2 and i==10 else 1.
		var chip_r:float=.41 if wear>=2 and i==7 else 1.
		var row:=[]
		for j in 8:
			var x:float=[-1.,-.66,0.,.66,1.,.66,0.,-.66][j]*w
			if j in [0,1,7]:x*=chip_l
			if j in [3,4,5]:x*=chip_r
			var z:float=[0.,.57,1.,.57,0.,-.57,-1.,-.57][j]*d
			var notch:=.073*sin(2.347*j) if fracture else 0.
			row.append(_p(cx+x,y+notch,z))
		if i>0:
			for j in 8:
				h._quad(prev[j],row[j],row[j-1],prev[j-1],facets[j])
				if fracture:h._tri(_p(cx,y-.012),row[j],row[j-1],RUST)
			if i in [2,3,4,5,6] and (i-1<=rank or gem.a<.1) and w>.032:
				for side:int in [-1,1]:
					var py:=y-.011
					var col:=gem if i%2 else gild
					var z:=side*(d+.001)
					_bar(cx-w*.37,py,cx,py+.026,.005,.007,col,z,4)
					_bar(cx,py+.026,cx+w*.37,py,.007,.005,col,z,4)
		prev=row

func _impact()->void:
	var big:bool=mode in ["greataxe","hammer"]
	var y:float=(.819 if big else .617)+.009*rank
	_handle(-.234,y+.09,.035)
	_cut_gem(0,-.229,0,.04,.078,.042,gem if gem_pommel else gild)
	if mode in ["axe","greataxe"]:
		_axe(y,1.,1. if big else .84)
		if big:_axe(y,-1.,1.)
		else:_bar(-.029,y,-.194,y+.021,.071,.003,metal)
	elif mode=="hammer":
		for side:int in [-1,1]:
			var basis:=Basis(axis.z*side,axis.x*side,axis.y)
			h._form(_p(0,y),[[.01,.147,.162],[.144,.146,.152],[.193,.206,.203],[.242,.206,.212],[.267,.167,.174]],metal,4,basis)
			h._form(_p(0,y),[[.17,.193,.196],[.197,.218,.221]],gild,4,basis)
			h._form(_p(0,y),[[.259,.18,.181],[.277,.172,.177]],edge,4,basis)
			if wear>=2:
				h._rod(_p(.278*side,y+.086,-.073),_p(.278*side,y-.049,.067),.011,.002,RUST)
		for side:int in [-1,1]:
			_cut_gem(0,y,side*.114,.078,.108,.041,gild)
			_cut_gem(0,y,side*.145,.047,.067,.024,gem)
	else:
		var lobes:=5+family%4
		_cut_gem(0,y,0,.141,.231,.131,metal)
		for j in lobes:
			var v:=axis.x*cos(TAU*j/lobes)+axis.z*sin(TAU*j/lobes)
			var p:=_p(0,y)+v*.144
			h._rod(_p(0,y-.18),p-axis.y*.078,.045,.054,gild,5)
			h._rod(p-axis.y*.078,p+axis.y*.092,.067,.061,metal,5)
			h._rod(p+axis.y*.092,_p(0,y+.18),.062,.026,edge,5)
			if rank>=2:h._rod(p,p+v*(.108+.016*rank),.048,.002,gem,5)
	_cut_gem(0,y+.117,0,.059,.131,.054,gild if rank<3 else gem)
	if rank>=3:
		for j in 3:_bar(0,y-.246-.033*j,0,y-.232-.033*j,.054,.052,gild)

func _axe(y:float,side:float,s:float)->void:
	var prev:=[]
	for i in 11:
		var t:=i*.2-1.
		var tip_y:=y+s*t*(.251+hook*.47)
		var chip:=.056 if wear>=1 and i==3 or wear>=2 and i==7 else 0.
		var tip_x:=s*side*(.357-.085*t*t+hook*.3-chip)
		var row:=[_p(.022*side,y+.093*s*t,-.055),_p(.018*side,y+.096*s*t,.055),_p(tip_x*.8,tip_y,.037),_p(tip_x,tip_y),_p(tip_x*.8,tip_y,-.037)]
		if side<0:row.reverse()
		if i>0:
			for j in 5:
				h._quad(prev[j],row[j],row[j-1],prev[j-1],edge if j in ([3,4] if side>0 else [1,2]) else metal)
			h._rod(prev[3 if side>0 else 1],row[3 if side>0 else 1],.008,.008,edge,4)
		if i in [0,10]:
			for j in 5:
				var mid:=_p(.13*side,y+.16*t)
				if i==0:h._tri(mid,row[j-1],row[j],metal)
				else:h._tri(mid,row[j],row[j-1],metal)
		prev=row
	for signum:int in [-1,1]:
		_cut_gem(.097*side,y,.05*signum,.045,.067,.021,gild)
		_cut_gem(.097*side,y,.068*signum,.026,.042,.013,gem)

func _pole()->void:
	h._part("lance",grip,"rarm")
	_frame(Vector3(.113,.84,-.537),Vector3(.83,-.27,-.773))
	_handle(-.702,1.019,.031)
	_cut_gem(0,-.708,0,.034,.095,.037,gem if gem_pommel else metal)
	var span:=.465 if mode=="spear" else .358
	if mode=="halberd":
		_axe(.961,1.,.81)
		_bar(-.008,.952,-.241,1.048,.072,.002,metal)
	if mode=="scythe":
		var anchor:=grip
		var prior:=axis
		grip=_p(-.099,1.041)
		axis=axis.rotated(axis.z,-1.62)
		_blade(0,.887,.099*width,-.395)
		axis=prior
		grip=anchor
		_bar(-.273,1.012,.013,1.019,.012,.072,metal)
	else:_blade(1.02,span,.097*width,0.)
	for d:int in [-1,1]:
		_bar(0,1.,.105*d,.949+hook,.039,.018,gild)
		_cut_gem(0,1.005,.036*d,.057,.082,.022,gem)
	if rank>=1:
		for j in 2:
			var x:=-.038-.031*j
			_bar(.0,.833,x,.674,.036,.029,wrap,0,4)
			_bar(x,.674,x*2,.524-j*.114,.029,.001,gild if j>0 else wrap,0,4)

## Bow limbs end at a common plane. The string is a daughter of the hand,
## scaled about that plane for a shot, so neither of its tips detaches.
func _bow()->void:
	h._part("ranged",grip,"rarm")
	_frame(Y,-Z)
	var tall:bool=mode=="longbow"
	var span:float=(.768 if tall else .574)+hook*.38
	var pull:=.231+.01*rank
	_handle(-.138,.138,.027)
	for side:int in [-1,1]:
		var points:=[Vector2(0.,.125),Vector2(.016,.35*span),Vector2(-pull*.486,.61*span),Vector2(-pull*1.173,.82*span),Vector2(-pull,span)]
		if tall:points[3].x=-pull*.746
		for j in 4:
			var p:Vector2=points[j]
			var q:Vector2=points[j+1]
			var r0:=.047-j*.008
			var r1:=r0-.006
			_bar(p.x,p.y*side,q.x,q.y*side,r0,r1,wood if j%2==0 else metal)
			_bar(p.x+r0*.84,p.y*side,q.x+r1*.84,q.y*side,.011,.007,gild)
			if j<3:
				_cut_gem(q.x,q.y*side,0,.043-j*.006,.06,.044-j*.006,gild)
				if rank>=1:_cut_gem(q.x,q.y*side,.024,.021,.029,.028,gem)
			if rank>=3 and j in [1,2]:
				_bar(q.x,q.y*side,q.x+.103,(q.y+.148)*side,.029,.002,edge)
			if wear>=1 and j==2:
				_bar(p.x-.022,p.y*side,p.x+.012,(p.y+.043)*side,.007,.003,DARK,r0*.87)
		_bar(-pull,span*side,.035-pull,(span+.052)*side,.024,.002,gild)
	h._part("bowstring",_p(-pull,0),"ranged")
	for side:int in [-1,1]:
		h._rod(_p(-pull,span*side),_p(-pull-.043,.06,.038),.004,.005,cord,4)
	h._part("loaded",grip,"ranged")
	_frame(-Z,X)
	_arrow(.038,.06,-pull-.043,.472)

func _arrow(x:float,z:float,start:float,end:float)->void:
	_bar(x,start,x,end,.009,.009,aged(LINEN,wear),z,6)
	_bar(x,end-.007,x,end+.101,.045,.001,edge,z,4)
	for d:int in [-1,1]:
		_bar(x,start+.117,x+d*.032,start+.012,.006,.014,gem,z,4)
		_bar(x+d*.032,start+.012,x,start+.021,.014,.006,gem,z,4)

func _crossbow()->void:
	h._part("ranged",grip,"rarm")
	_frame(-Z,X)
	var multi:bool=mode=="repeater"
	var span:float=(.337 if multi else .438)+.014*rank+.16*hook
	h._form(grip,[[-.306,.056,.099,-.064],[-.249,.055,.086,-.043],[-.089,.043,.049],[.02,.051,.056],[.412,.048,.045],[.547,.052,.059]],wood,6,axis)
	if cross_grip:
		for i in 5:
			var y:=-.245+.037*i
			var z:=lerpf(-.057,-.043,float(i)/4.)
			h._form(grip,[[y,.063,.098,z],[y+.028,.064,.097,z]],wrap.lightened(.043*(i%2)),6,axis)
	_bar(0,-.071,0,.571,.029,.026,metal,.046,4)
	_bar(0,0,0,.064,.071,.061,gild,0,8)
	_bar(0,.468,0,.537,.064,.061,gild,0,8)
	for side:int in [-1,1]:
		var w:=side*span
		_bar(0,.492,w*.568,.461,.046,.039,metal)
		_bar(w*.568,.461,w,.312,.039,.018,metal)
		_bar(w*.568,.493,w,.327,.013,.008,edge)
		_cut_gem(w*.535,.47,.02,.055,.052,.045,gild)
		_cut_gem(w*.535,.47,.055,.026,.037,.023,gem)
		h._rod(_p(w,.312),_p(w,.312,.08),.018,.012,gild,6)
		_bar(w,.312,0,-.046,.005,.006,cord,.077,4)
		_bar(w,.312,w*1.091,.366,.022,.003,gild)
		_bar(.041*side,-.186,.042*side,.414,.008,.008,gild,.031,4)
		if rank>=2:
			_bar(w*.289,.483,w*.754,.572,.036,.001,gild)
	if multi:
		h._form(_p(0,.177,.106),[[-.085,.134,.116],[.088,.118,.123]],metal,4,axis)
		for j in 5:
			_arrow((j-2)*.033,.132,-.016,.402)
		for t:float in [.102,.243]:
			h._form(_p(0,t,.106),[[0.,.14,.127],[.016,.139,.129]],gild,4,axis)
		for side:int in [-1,1]:_bar(.048*side,.097,.06*side,-.2,.022,.018,metal,.148)
		_bar(-.064,-.2,.064,-.2,.021,.021,wrap,.148)
	if wear>=1:_bar(-.049,-.153,-.049,-.092,.007,.003,RUST,-.034)
	h._part("loaded",grip,"ranged")
	_arrow(0,.082,-.046,.561)

func _staff()->void:
	var long_staff:bool=mode=="staff"
	if long_staff:
		h._part("lance",grip,"rarm")
		_frame(Vector3(.118,.916,-.426),X)
	else:
		h._part("wand",grip,"rarm")
		_frame(Vector3(.187,.302,-.907),X)
	var length:=.859 if long_staff else .395
	var start:=-.685 if long_staff else -.159
	var radius:=(.194 if long_staff else .101)*width
	var center:=length+radius*.83
	_handle(start,length,.031 if long_staff else .025)
	_cut_gem(0,start,0,.042,.085,.044,gild)
	for side:int in [-1,1]:
		var root:=length-.113
		var knee:=radius*(.831+hook)*side
		_bar(0,root,knee,center-.048,.033,.027,metal)
		_bar(knee,center-.048,knee*1.09,center+radius*.64,.027,.014,gild)
		_bar(knee*1.09,center+radius*.64,knee*.597,center+radius*1.07,.014,.001,edge)
		if rank>=2:_bar(0,root-.032,knee*1.617,center+.063,.027,.002,gild)
		if rank>=4:_cut_gem(knee*1.372,center+.037,0,.034,.072,.036,gem)
	var n:=6+family%5
	_hoop(0,center,0,radius,.012,gild,n,TAU if family%2==0 else 4.3)
	_cut_gem(0,center,0,radius*.508,radius*.916,radius*.505,gem)
	_cut_gem(0,center,-radius*.312,radius*.224,radius*.617,radius*.27,edge)
	for i in rank+1:
		var y:=length-.091-i*.036
		_bar(0,y,0,y+.016,.041,.045,gild,0,8)
	if wear>=2:_bar(0,center,-radius*.361,center+.044,.013,.001,RUST,radius*.42)

func _book()->void:
	h._part("folio",grip,"rarm")
	_frame(Vector3(.096,.287,-.929),Vector3(.932,.14,.12))
	var spine:=grip
	var origin_basis:=axis
	var scale_book:=.9+.034*rank+.031*(family%3)
	for side:int in [-1,1]:
		axis=origin_basis.rotated(origin_basis.y,-.32*side)
		grip=spine+axis.x*.114*side*scale_book
		h._form(_p(0,.107,0),[[-.168,.171*scale_book,.033],[.164,.171*scale_book,.033]],wrap,4,axis)
		h._form(_p(0,.107,.041),[[-.151,.155*scale_book,.035],[.15,.155*scale_book,.035]],aged(LINEN,wear),4,axis)
		for y:float in [-.038,.246]:
			_bar(-.106*scale_book,y,.106*scale_book,y,.009,.01,gild,-.023,4)
			_cut_gem(side*.1*scale_book,y,-.026,.018,.024,.011,gem)
		_bar(.101*side*scale_book,-.055,.101*side*scale_book,.268,.011,.009,gild,-.018,5)
		_cut_gem(0,.114,-.022,.069,.101,.017,gild)
		_cut_gem(0,.114,-.036,.042,.076,.011,gem)
		_hoop(0,.145,.067,.062,.007,aged(DARK,wear),4+family%5)
		_cut_gem(0,.145,.067,.031,.044,.009,gem)
		for j in 5:
			_bar(-.071,.003+j*.014,.075-.019*(j%3),.003+j*.014,.003,.003,wood,.067,4)
	grip=spine
	axis=origin_basis
	_bar(0,-.065,0,.274,.036,.039,gild)
	if rank>=1:_cut_gem(0,.136,.219,.035,.086,.041,gem)
	_bar(0,-.039,.014,-.183,.018,.013,wrap,.022,4)
	_cut_gem(.014,-.183,.023,.023,.035,.024,gem)

## Called only by the player. Keep release at 100 ms of the 300 ms swing,
## matching the projectile cue. Bow and bolt both point along local -Z.
static func prepare(rig:Dictionary)->void:
	if rig.has("ranged"):
		rig.larm.rotation.y=0.
		rig.ranged.rotation.x=-rig.rarm.rotation.x+(.24 if rig.has("bowstring") else -.235)
		rig.ranged.rotation.y=-.28
		rig.ranged.rotation.z=-rig.rarm.rotation.z+.135
		rig.loaded.visible=true
		rig.loaded.position.z=0.
		if rig.has("bowstring"):rig.bowstring.scale.z=1.
	if rig.has("folio"):rig.folio.rotation.x=-rig.rarm.rotation.x
	if rig.has("wand"):rig.wand.rotation.x=0.

static func shoot(rig:Dictionary,weight:float,t:float,free_hand:bool)->bool:
	if not (rig.has("ranged") or rig.has("folio") or rig.has("wand")):return false
	var release:=smoothstep(.325,.365,t)
	var tension:=smoothstep(.037,.278,t)*(1.-release)
	var recoil:=sin(PI*smoothstep(.329,.776,t))
	var pull:bool=free_hand and rig.has("bowstring")
	rig.trunk.rotation.y=((.93 if pull else .27)*tension-.094*recoil)*weight
	rig.rarm.rotation.x=lerpf(rig.rarm.rotation.x,1.31-.148*recoil,weight)
	rig.rarm.rotation.z=lerpf(rig.rarm.rotation.z,.34 if pull else .13,weight)
	if rig.has("ranged"):
		var aim:=Basis(Y,-rig.trunk.rotation.y)*Basis(X,.117*recoil)
		rig.ranged.basis=rig.ranged.basis.slerp(rig.rarm.basis.inverse()*aim,weight)
		rig.loaded.visible=t<.348
		if rig.has("bowstring"):
			rig.bowstring.scale.z=1.+2.72*tension
			rig.loaded.position.z=.043*2.72*tension
			if free_hand:
				var draw:float=tension+.35*recoil
				var nock:=Vector3(.038,.06,.043)
				var aim_at:Vector3=rig.rarm.transform*rig.ranged.transform*rig.bowstring.transform*nock
				var delta:Vector3=aim_at-rig.larm.position
				var bind:=Vector3(-.056,-.551,-.16)
				var pull_pose:=Basis(Quaternion(bind.normalized(),delta.normalized()))
				rig.larm.basis=rig.larm.basis.slerp(pull_pose,draw)
	elif rig.has("folio"):
		rig.folio.rotation.x=-rig.rarm.rotation.x+.47*weight
	else:
		rig.wand.rotation.x=-rig.rarm.rotation.x-.31*weight+.41*tension
	return true
