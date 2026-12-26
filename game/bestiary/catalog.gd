extends RefCounted
## Registration order is a save-game contract. Append new books, never shuffle existing IDs.
const GROUPS=[preload("res://bestiary/bloom.gd"),preload("res://bestiary/wild.gd"),preload("res://bestiary/clans.gd"),preload("res://bestiary/abyss.gd")]
const Eco=preload("res://ecology/diet.gd")
const ZONE=Eco.REGION
const HINT={
	"bite":"Geh vor dem Treffer aus der Reichweite von 2,15 m.",
	"slam":"Rolle aus dem Kreis oder direkt durch die Wucht des Aufpralls.",
	"charge":"Weiche quer zur markierten Bahn aus. Der Ansturm folgt dir dann nicht mehr.",
	"bolt":"Verlasse den Zielkreis, sobald er am Boden erscheint.",
	"rain":"Drei Kreise schlagen gleichzeitig ein. Laufe aus der Reihe heraus.",
	"ring":"Bleib im sicheren Zentrum unter 1,65 m oder geh weiter als 5,25 m zurück.",
	"fan":"Umlaufe die Spitze des Fächers und greife von hinten an.",
	"twin":"Warte auch den zweiten Schlag ab, bevor du zurück in den Nahkampf gehst.",
	"leap":"Laufe aus dem Landekreis. Greife nach dem Sprung von der Seite an.",
	"drain":"Verlasse die Markierung. Jeder Treffer heilt den Angreifer um die Hälfte des Schadens."
}
const REACH={"bite":1.65,"slam":2.45,"charge":7.,"bolt":10.,"rain":10.,"ring":5.,"fan":5.,"twin":1.85,"leap":6.5,"drain":7.5}
const SPEED={"bite":3.35,"slam":1.97,"charge":3.38,"bolt":2.44,"rain":2.24,"ring":2.72,"fan":2.95,"twin":3.59,"leap":3.2,"drain":2.75}
const SECTORS=["pass","ufer","wiese","wald","schlund","ruine","gruft","riss"]

const BUILTINS=100
const META_FIELDS=["id","_file","model","habitat","family","rank","attack","element","color","chance","drop","drop_chance"]
const SKILLS={
	"bite":"Biss","slam":"Bodenstoß","charge":"Ansturm","bolt":"Geschoss","rain":"Splitterregen",
	"ring":"Ringwelle","fan":"Fächerstoß","twin":"Doppelschlag","leap":"Sprung","drain":"Lebensraub"
}
const ELEMENTS=["Feuer","Eis","Wind","Blitz","Gift","Licht","Schatten","Erde","Wasser","Äther","Stahl","Natur"]
const TEXT_LIMITS={"name":40,"type":28,"skill":40,"trophy":36,"lore":150}
const LIMITS={"level":[1,10],"hp":[1,100000],"damage":[1,2000],"xp":[0,10000],"coins":[0,10000],"speed":[.25,9.],"scale":[.5,2.]}

## The numeric positions of add-ons exist only while this catalog is loaded.
## Combat, trophy counters and encounters keep the original string IDs.
static var extras:Dictionary={}
static var _keys:Array[String]=[]
static var _rows:Dictionary={}

static func _built_in(key:String)->bool:
	if key.length()!=5 or not key.begins_with("hw"):return false
	var n:=int(key.right(3))
	return n>0 and n<=BUILTINS and "hw%03d"%n==key

static func _validate(data:Dictionary)->String:
	var key:String=data.id
	for field in data:
		if field not in META_FIELDS and not TEXT_LIMITS.has(field) and not LIMITS.has(field):
			return "Unbekanntes Gegnerfeld „%s“."%str(field).left(48)
	if _built_in(key) or extras.has(key):return "Die Gegner-ID ist schon belegt."
	if not data.get("model") is String or not _built_in(data.model):return "model muss hw001 bis hw100 sein."
	if data.get("habitat") not in SECTORS:return "habitat fehlt oder ist unbekannt."
	if data.get("family","other") not in ["other","slime","dragon"]:return "family muss other, slime oder dragon sein."
	if data.get("rank","Normal") not in ["Normal","Elite","Boss"]:return "rank muss Normal, Elite oder Boss sein."
	if data.has("attack") and not HINT.has(data.attack):return "Unbekannter Angriff in attack."
	if data.has("element") and data.element not in ELEMENTS:return "Unbekanntes Element in element."
	if data.has("color"):
		var c=data.color
		if not c is String or c.length()!=7 or not c.begins_with("#") or not Color.html_is_valid(c):
			return "color braucht sechs Hex-Zeichen, etwa #72c9ff."
	for field in TEXT_LIMITS:
		if field!="name" and not data.has(field):continue
		var text=data.get(field)
		if not text is String or text.strip_edges().is_empty() or text.length()>TEXT_LIMITS[field] or text.strip_escapes()!=text:
			return "%s braucht eine Zeile mit 1 bis %d Zeichen."%[field,TEXT_LIMITS[field]]
		for i in text.length():
			var code:int=text.unicode_at(i)
			if (code>=127 and code<=159) or code in [8232,8233]:return "%s enthält ein Steuerzeichen."%field
	for field in LIMITS:
		if not data.has(field):continue
		var n=data[field]
		var bounds:Array=LIMITS[field]
		if not (n is int or n is float) or not is_finite(n) or n<bounds[0] or n>bounds[1]:
			return "%s braucht eine Zahl zwischen %s und %s."%[field,bounds[0],bounds[1]]
		if field not in ["speed","scale"] and n!=floor(n):return "%s muss ganzzahlig sein."%field
	if data.has("chance"):
		if data.get("family","other")!="other":return "Für Drachen und Schleime gilt die Gebietsregel. Bitte chance entfernen."
		var n=data.chance
		if not (n is int or n is float) or not is_finite(n) or n<0 or n>100 or absf(n*10000.-roundf(n*10000.))>0.0000001:
			return "chance braucht 0 bis 100 Prozent mit höchstens vier Nachkommastellen."
	return ""

static func load_extras(loader)->void:
	extras.clear()
	_keys.clear()
	_rows.clear()
	for data in loader.enemies:
		var problem:=_validate(data)
		if problem!="":
			loader.reject(data,problem)
			continue
		var key:String=data.id
		var template:=row(data.model)
		var style:String=data.get("attack",template[4])
		var skill:String=template[5] if style==template[4] else SKILLS[style]
		var title:String=data.name.strip_edges()
		_rows[key]=[title,data.get("type",template[1]),data.habitat,int(data.get("level",template[3])),
			style,data.get("skill",skill),data.get("trophy","Zeichen · "+title),
			data.get("lore","Die Gilde hat dieses Wesen erst kürzlich in ihr Bestiarium aufgenommen."),data.get("element",template[8])]
		extras[key]=data
		_keys.append(key)
		loader.accept(data)

static func count()->int:return BUILTINS+_keys.size()
static func id(index:int)->String:
	if index>=BUILTINS and index<count():return _keys[index-BUILTINS]
	return "hw%03d"%(index+1)
static func index_of(key:String)->int:
	if extras.has(key):return BUILTINS+_keys.find(key)
	return int(Eco.base(key).right(3))-1
static func matches(key:String)->bool:
	if extras.has(key) or _built_in(key):return true
	var parent:=Eco.base(key)
	return _built_in(parent) and key.begins_with(parent+"/") and Eco.profile(key) in Eco.profiles(parent)
static func row(key:String)->Array:
	if _rows.has(key):return _rows[key]
	var n:=index_of(key)
	return Eco.variant(key,GROUPS[n/25].LIST[n%25])
static func _model(key:String)->String:
	return extras[key].model if extras.has(key) else key
static func actor(key:String):
	var model:=_model(key)
	var node=GROUPS[index_of(model)/25].new()
	if extras.has(key):
		node.template_id=model
		if extras[key].has("color"):node.tint_color=Color(extras[key].color)
	return node
static func rank(key:String)->String:
	if extras.has(key) and extras[key].has("rank"):return extras[key].rank
	var pos:=index_of(_model(key))%25
	return "Boss" if pos>=23 else ("Elite" if pos>=18 else "Normal")

static func stats(key:String)->Array:
	var branch=Eco.profile(key)
	if branch!="":
		var old=stats(Eco.base(key))
		var f=Eco.FOOD[branch]
		var reach:float=REACH[f[3]]
		return [roundi(old[0]*f[5]),snappedf(old[1]*f[6],.01),maxf(old[2],reach+2.35),reach,roundi(old[4]*f[7]),ceili(old[5]*1.18),ceili(old[6]*1.18),old[7]]
	var entry:=row(key)
	var tier:int=entry[3]
	var style:String=entry[4]
	var tag:=rank(key)
	var boss:=tag=="Boss"
	var elite:=tag=="Elite"
	var variation:float=((index_of(_model(key))*7)%13-6)*.018
	var mass:float={"slam":1.22,"rain":.81,"bolt":.86,"charge":1.1,"drain":.93}.get(style,1.)
	var hp:=roundi((27.+tier*14.+tier*tier*3.1)*(6.1 if boss else 1.77 if elite else 1.)*(mass+variation))
	var damage:=roundi((4.+tier*3.18)*(1.47 if boss else 1.17 if elite else 1.)*(1.-variation))
	var speed:=snappedf(SPEED[style]+(tier-3)*.094-variation*1.72,.01)
	var reach:float=REACH[style]
	var aggro:=maxf(reach+2.35,14.4 if boss else 7.4+tier*.49)
	var reward:float=(1.+tier*.48)*(5.7 if boss else 1.65 if elite else 1.)
	var result:=[hp,speed,snappedf(aggro,.01),reach,damage,roundi(11.*reward),roundi(4.*reward),1.]
	if extras.has(key):
		var data:Dictionary=extras[key]
		result[0]=int(data.get("hp",hp))
		result[1]=float(data.get("speed",speed))
		result[4]=int(data.get("damage",damage))
		result[5]=int(data.get("xp",result[5]))
		result[6]=int(data.get("coins",result[6]))
		result[7]=float(data.get("scale",1.))
	return result

static func habitat(point:Vector2)->String:
	if point.length()<202.:return "wiese" if point.y>0 else "wald"
	return SECTORS[posmod(roundi(point.angle()/(PI/4.)),8)]

# Baseline sampler for the original 100-species test. Actual encounters use
# wild86.encounters so pack and family rolls remain independent.
static func pick(point:Vector2,night:bool,rng:RandomNumberGenerator)->String:
	var area:=habitat(point)
	var dist:=point.length()
	var limit:=2 if dist<202 else (4 if dist<390 else (6 if dist<560 else 10))
	var v:=rng.randf()
	var group:="Boss" if dist>555. and v<(.12 if night else .077) else ("Elite" if dist>244. and v<.32 else "Normal")
	for which in [group,"Normal"]:
		var eligible:=[]
		for n in BUILTINS:
			var key:=id(n)
			var r:=row(key)
			if r[2]==area and rank(key)==which and r[3]<=limit:eligible.append(key)
		if eligible.size()>0:return eligible[rng.randi_range(0,eligible.size()-1)]
	return "wolf" if night else "slime"
# Migration rolls its own rank. A region without a native boss can still
# support a passing boss whose diet is available here.
static func migrants(area:String,group:String,limit:int)->Array:
	var possible:=[]
	for n in 100:
		var candidate:=id(n)
		if rank(candidate)!=group or row(candidate)[3]>limit:continue
		if not Eco.local(candidate,area).is_empty():possible.append(candidate)
	return possible
