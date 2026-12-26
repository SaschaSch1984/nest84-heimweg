extends RefCounted
## Compact component masks exported by waffenkammer/kunst/layers.cjs.
## The source silhouette, engraved shadows and house ornaments survive the pass.
const LAYERS="res://arsenal/layers.bin"
const TILE=192
const FIRST=196
const METAL=2
const WOOD=4
const WRAP=8
const JEWEL=16
const TRIM=32
const STRING=64
const FAMILIES=["","wood","metal","stone","bone","horn","leather","scale","cloth","gem"]
static var _data:=PackedByteArray()
static var _masks:={}

static func mask(base_id:int)->PackedByteArray:
	var i:=base_id-FIRST
	if _masks.has(i):return _masks[i]
	if _data.is_empty() and FileAccess.file_exists(LAYERS):
		_data=FileAccess.get_file_as_bytes(LAYERS)
	if _data.size()<8 or _data.decode_u32(0)!=0x314c5748 or i<0 or i>=_data.decode_u32(4):
		return PackedByteArray()
	var header:=8+i*8
	if header+8>_data.size():return PackedByteArray()
	var start:=_data.decode_u32(header)
	var end:=start+_data.decode_u32(header+4)
	if end>_data.size():return PackedByteArray()
	var bytes:=_data.slice(start,end).decompress(TILE*TILE,FileAccess.COMPRESSION_DEFLATE)
	if _masks.size()>=24:_masks.erase(_masks.keys().front())
	_masks[i]=bytes
	return bytes

## Shared by the flat artwork and the avatar's mesh builder.
static func zones(d:Dictionary)->int:
	var finish:String=d.get("surface","")
	if finish=="":return 0
	var part:String=d.get("part","")
	var kind:String=d.kind
	var hand:bool=d.slot=="weapon"
	var ranged:bool=kind in ["crossbow","repeater"]
	if finish=="inlay":
		if part=="Bolzenführung":return METAL
		if part in ["Verschluss","Zierbeschlag","Verstärkung","Fassung"]:return TRIM
		return JEWEL
	if finish=="wrap":
		if part=="Sehne":return STRING
		if kind=="tome":return TRIM
		if ranged:return WOOD
		if hand:return WRAP
		if part=="Riemen":return WOOD|TRIM
		if int(d.weight)>1 and kind!="cloak":return WRAP|TRIM
		return WRAP
	if hand:
		if kind=="tome":return WRAP|WOOD
		if part in ["Stiel","Schaft","Stab"]:return WOOD
		if part=="Griff":return WOOD if ranged else WRAP
		if kind in ["bow","longbow"]:return METAL|WOOD
		return METAL
	if kind=="necklace":return TRIM
	if kind=="ring":return METAL
	if kind in ["pack","quiver","belt","pouch"]:return WOOD|WRAP
	if kind in ["shirt","cloak","offhand"]:return WRAP|METAL
	return WRAP if int(d.weight)<=1 else METAL

## Each value adjusts local light, never the object's opacity.
static func _relief(f:int,u:float,v:float,grain:float)->float:
	match f:
		1: # Fibres curving around the eye of a knot
			var knot:=exp(-.009*u*u-.00092*(v+13.)*(v+13.))
			var line:=u+1.9*sin(v*.067+u*.14)+.51*sin(.122*v-u*.37)+knot*5.
			return .081*sin(line*1.41)+.046*sin(line*2.7)+.043*sin(line*.51)+grain*.044
		2: # Polished, brushed planes
			var light:=maxf(0.,cos(v*.112+u*.038))
			return .138*pow(light,14.)-.047*sin(v*.17+u*.037)+.016*sin(u*3.1)+grain*.015
		3: # Cleavage planes and small mineral inclusions
			var fault:=sin(.36*u+.17*v)+.55*sin(.41*v-.07*u)
			return .04*floorf(fault*1.76)+grain*.137+(.127 if absf(fault)<.071 else 0.)
		4: # Bone
			return .046*sin(.7*u+.64*sin(v*.083))+.021*sin(u*2.6+v*.097)+grain*.036
		5: # Curved growth rings of horn
			var band:=sin(v*.56+u*.19+2.42*sin(u*.051))
			return .047*band-.073*pow(absf(band),11.)+.047*sin(v*.09)+grain*.054
		6: # Leather grain with pinholes
			var pore:=sin(.81*u+1.34*sin(v*.63))*sin(.97*v+sin(u*.52))
			return grain*.108+.05*pore-(.13 if pore>.84 else 0.)
		7: # Staggered rows of pointed scales with a bright lip
			var y:=v/7.8
			var x:=absf(frac_pos(u/12.+.5*floorf(y))-.5)*2.
			var ridge:=frac_pos(y+.62*x*x)
			return .18*ridge-.07-.10*x+(.136 if ridge>.84 else (-.235 if ridge<.14 else 0.))+grain*.036
		8: # Over- and under-crossing threads
			return .042*sin(u*2.12)*sin(v*2.19)+.047*sin((u+v)*1.77)+.035*sin(u*.42)+grain*.036
		9: # Cut crystal
			var a:=frac_pos((u+.32*v)*.099)
			var b:=frac_pos((v-.43*u)*.132)
			return (.074 if a>b else -.086)+(.115 if absf(a-b)<.102 else 0.)+.061*sin(.39*u+.24*v)
	return 0.

static func frac_pos(x:float)->float:
	return x-floorf(x)

static func _ramp(tint:Color,f:int)->PackedColorArray:
	var tones:=PackedColorArray()
	var polished:=f in [2,7,9]
	var shade:=tint.darkened(.78).lerp(Color("110f25"),.57)
	var sheen:=tint.lightened(.88 if polished else .51)
	for i in 256:
		var t:=i/255.
		var col:=shade.lerp(tint,pow(t/.63,1.18)) if t<.63 else tint.lerp(sheen,pow((t-.63)/.37,1.55))
		tones.append(col)
	return tones

static func apply(piece:Image,d:Dictionary)->void:
	var region:=zones(d)
	if region==0 or d.get("tint","")=="" or piece.is_empty():return
	var layers:=mask(FIRST+int(d.icon) if d.has("icon") else int(d.get("base_id",-1)))
	var indexed:=layers.size()==TILE*TILE and piece.get_width()==TILE and piece.get_height()==TILE
	var f:=FAMILIES.find(d.family)
	var tones:=_ramp(Color(d.tint),f)
	var cross_grip:bool=d.kind in ["crossbow","repeater"] and d.surface=="wrap" and d.part!="Sehne"
	var tilted:bool=d.slot=="weapon" and d.kind!="tome"
	var salt:=float(hash(d.get("mat",""))%300)*.103
	var rect:=piece.get_used_rect()
	for y in range(rect.position.y,rect.end.y):
		for x in range(rect.position.x,rect.end.x):
			var k:int=layers[y*TILE+x] if indexed else 0xf1
			var role:=k&7
			if indexed and (region&(1<<role))==0:continue
			if cross_grip and .788*(y-96)-.616*(x-96)<26.:continue
			var old:=piece.get_pixel(x,y)
			if old.a<.02:continue
			if not indexed and (old.v<.18 or (old.s>.71 and region!=JEWEL)):continue
			var u:float=(.731*x+.682*y-135.65) if tilted else x-96.
			var v:float=(.731*y-.682*x) if tilted else y-96.
			var grain:=float(((x*193+y*313+1037)*(y*53+x*137+2671))%797)/797.-.5
			var tone:=old.v*.66+(old.r+old.g+old.b)*.11333
			match role:
				1:tone=.053+.84*tone
				2:tone=.12+tone*1.02
				3:tone=.127+tone*1.26
				4:tone=.072+tone*.96
				5:tone=tone*.91
				6:tone=tone*.57
			tone+=_relief(f,u+salt,v-salt*.39,grain)
			var col:=tones[clampi(roundi(tone*255.),0,255)]
			if k<240:col=old.lerp(col,(k>>4)/15.)
			col.a=old.a
			piece.set_pixel(x,y,col)
