extends RefCounted
## Drei endliche Geschichten. Nur 01 bestätigt Orte, Dialoge und Kampfausgänge.
## Keine Weltabfragen, Positionsänderungen, Gegenstände oder Speicherzugriffe.
const Region=preload("res://ecology/diet.gd")
const TraitRules=preload("res://wildlife810/traits.gd")
const ORDER=["nera","mirai","orun"]
const TALES={
	"nera":{"name":"Nera","base":"hw048","route":["karst"],"places":["karst","karst","karst","karst","karst"]},
	"mirai":{"name":"Mirai","base":"hw049","route":["wald","wiese","wald","gruft"],"places":["wiese","wald",""]},
	"orun":{"name":"Orun","base":"hw100","route":["ruine","riss","pass","riss"],"places":["ruine","pass",""]}}
const TITLES={
	"nera":["Der zweite Atem","Zwei kleine Löcher","Gegen den Wind","Eine Stimme im Basalt","Die offene Hand","Die schwarze Königstochter"],
	"mirai":["Die siebte Spur","Zwei Augen im Laternenlicht","Ein Pfad für die Verlorenen","Die Sechsflamme"],
	"orun":["Ein Schlag zu viel","Die gestohlene Minute","Eine Minute für alle","Die Weltenuhr"]}
const ENDS={
	"adopt":"Nera fliegt bis zum Höhlenmund. Dort kehrt sie um und landet auf deiner Schulter. Aus deinem Kragen kommt ein zufriedenes Schnarchen.",
	"release":"Nera steigt zu ihrer Mutter auf. Seitdem schlägt über dem Eingang jeden Abend ein Flügel zweimal gegen den Wind.",
	"quiet":"Du verwischst die Spur. Am Morgen kommt der letzte vermisste Bote mit einem Fuchshaar auf der Jacke nach Hause.",
	"mark":"Du zeichnest eine Laterne in die Rinde. Fortan entzünden die Boten dort ein Licht für alle, die noch unterwegs sind.",
	"unwind":"Du löst das Pendel. Für eine Minute stehen alle Uhren still. Von der Höhe hörst du, wie unten im Tal eine Tür aufgeht.",
	"keep":"Du ziehst die Uhr wieder auf. Einmal im Jahr schenkt Orun jedem Heimkehrer die letzte Minute vor dem Schließen des Tores.",
	"mirai_defeat":"Die sechs Feuer erlöschen. In der siebten Spur tragen die Boten jetzt ihre eigenen Laternen.",
	"orun_defeat":"Das Pendel sinkt ins Gras. Die Passwache lässt den Schlag vor Torschluss fortan von Hand aus."}
const MAX_DAY=50000000
const MAX_EVENTS=11 # 5 + 3 + 3, auch nach vielen Spieljahren
const SCENT_RANGE=72.0

var _history:Array=[]
var _paths:Dictionary={}
var _seen:Dictionary={}
var _last_day:=0
var _last_period:=0

func _init()->void:
	_reset()

func _reset()->void:
	_history.clear()
	_paths.clear()
	_seen.clear()
	for key in ORDER:_paths[key]=[]
	_last_period=0
	_last_day=0

func init_state(saved:Variant,_context:Dictionary={}) -> void:
	_reset()
	if not saved is Dictionary or saved.get("v")!=1 or not saved.get("history") is Array:return
	# Nur erfolgreiche, normierte Schritte stehen im Protokoll. Niemals Effekte
	# aus der Wiederherstellung an die Hauptentwicklung zurückgeben.
	for i in mini(MAX_EVENTS,saved.history.size()):
		var step=saved.history[i]
		if not step is Dictionary:break
		# Bei der JSON-Rundreise der Testdaten werden ganze Zahlen zu Floats.
		var raw:Dictionary={}
		for field in ["story","action","day","period","event_id","biome","confirmed","sandbox","base","encounter_id","cause"]:
			if step.has(field):raw[field]=step[field]
		if _simulated(step):break
		for field in ["day","period"]:
			var n=raw.get(field)
			if n is float and is_finite(n) and n==floor(n) and n>=0 and n<=MAX_DAY*4+3:raw[field]=int(n)
		if not act(raw).ok:break

func export_state()->Dictionary:
	return {"v":1,"history":_history.duplicate(true)}

func companion()->Dictionary:
	# Als Identitätsnachweis für die Wiederherstellung, keine weitere Vergabe.
	if _paths.nera.size()==5 and _paths.nera[-1].action=="adopt":
		return {"base":"hw048","name":"Nera","story":"nera"}
	return {}

static func _integer(x:Variant,low:int,high:int)->bool:
	return x is int and x>=low and x<=high

static func _key(x:Variant)->bool:
	return TraitRules.token_ok(x,168)

static func _fail(reason:String)->Dictionary:
	return {"ok":false,"reason":reason}

static func _simulated(data:Dictionary)->bool:
	for flag in ["test","simulation","test_feed","test_feeding","free","free_feed","free_feeding","lured","preview","sandbox"]:
		if data.get(flag,false)!=false:return true
	return data.get("source","") in ["test","simulation","trial","sandbox","free","feeding","free_feed","free_feeding","test_feed","test_feeding","lure","preview"]

func _earliest(key:String)->int:
	var steps:Array=_paths[key]
	if key=="nera" and steps.size() in [2,3]:
		return steps[-1].day+1
	return 0 if steps.is_empty() else steps[-1].day

func _place(key:String,period:int)->String:
	var places:Array=TALES[key].places
	var i:int=_paths[key].size()
	if i==places.size():return _paths[key][-1].biome
	if places[i]!="":return places[i]
	var route:Array=TALES[key].route
	return route[posmod(period,route.size())]

func _actions(key:String)->Dictionary:
	match key:
		"nera":
			match _paths.nera.size():
				0:return {"find":"Dem zweiten Atem folgen"}
				1:return {"warm":"Den Mantel um sie legen","splint":"Den Flügel schienen"}
				2:return {"practice":"Den ersten Sprung begleiten"}
				3:return {"echo":"Den Ruf erwidern"}
				4:return {"adopt":"Die offene Hand reichen","release":"Den Weg zum Himmel freigeben"}
		"mirai":
			match _paths.mirai.size():
				0:return {"prints":"Den Klee untersuchen"}
				1:return {"lantern":"Die Laterne abdecken"}
				2:return {"quiet":"Den Pfad geheim halten","mark":"Ein Wegzeichen schnitzen"}
		"orun":
			match _paths.orun.size():
				0:return {"count":"Die Schläge zählen"}
				1:return {"gate":"Am Tor lauschen"}
				2:return {"unwind":"Die Minute heute freigeben","keep":"Die Minute für die Zukunft bewahren"}
	return {}

func _text(key:String)->String:
	var steps:Array=_paths[key]
	if steps.size()==TALES[key].places.size():
		var ending:String=steps[-1].action
		return ENDS[key+"_defeat" if ending=="defeat" else ending]
	match key:
		"nera":
			match steps.size():
				0:return "Ein Bergmann schwört, die Windkluft atme zweimal. Beim zweiten Mal riecht es nach angebranntem Brot."
				1:return "Unter einem Brett kauert ein schwarzes Drachenjunges. Ein Flügel hängt schief. Es hat zwei Löcher ins Holz gebrannt, gerade groß genug, um dich anzusehen."
				2:
					if steps[1].action=="warm":return "Du teilst die Nacht mit einem kleinen Ofen. Nera hat deinen Mantel am Saum versengt. Morgen kannst du ihn als Landetuch ausbreiten."
					return "Nera hält still, bis du den letzten Knoten schließt. Dann prüft sie jeden einzelnen mit den Zähnen. Morgen könnt ihr den ersten Sprung wagen."
				3:
					if steps[1].action=="warm":return "Genau auf dem Brandfleck setzt Nera auf. Ihr Flügelschlag hallt im Basalt nach. Aus dem Berg antwortet ein tieferer Ton. Komm morgen wieder."
					return "Du löst die Schiene. Nera fliegt eine wacklige Runde und legt sie dir vor die Füße. Aus dem Berg antwortet ein tiefer Ton. Komm morgen wieder."
				4:return "Nera ruft in die Tiefe. Über dem Grat verneigt sich die schwarze Drachenkönigin. Die Zacken ihrer Krone passen genau zu den hellen Linien auf Neras Stirn. Die Königin wartet auf die Entscheidung ihrer Tochter."
		"mirai":
			match steps.size():
				0:return "Im Klee führen sechs Fuchsspuren zur alten Poststraße. Eine siebte sieht aus wie die Stiefelspuren eines Kindes."
				1:return "Auf jedem Blatt klebt ein Tropfen Wachs. Die Spur führt zur hohlen Buche im Bernsteinwald. Ein Bote hält seine Laterne davor."
				2:return "Im Dunkeln erkennst du Mirais sechs Flammen. Eine nach der anderen führt einen verirrten Boten nach Hause. Die siebte Spur gehört dir."
		"orun":
			match steps.size():
				0:return "Die Glöcknerin zählt zwölf Schläge. Ihre taube Schwester legt die Hand auf die Mauer und zählt dreizehn."
				1:return "Beim letzten Schlag fehlt auf der Turmuhr eine Minute. Am Windpass erzählt eine Wache von einem Läufer, der das Tor immer knapp verpasst."
				2:return "Im Takt von Oruns Pendel klopft jemand von außen ans Tor. Die verlorene Minute genügt gerade, um den Riegel zu heben."
	return ""

func _card(key:String,period:int)->Dictionary:
	var stage:int=_paths[key].size()
	var finished:bool=stage==TALES[key].places.size()
	var biome:=_place(key,period)
	var options:Array=[]
	var commands:=_actions(key)
	for command in commands:options.append({"action":command,"label":commands[command]})
	var roaming:bool=key!="nera" and stage==2
	var result:={"story":key,"name":TALES[key].name,"base":TALES[key].base,
		"stage":stage,"title":TITLES[key][stage],"text":_text(key),"biome":biome,
		"region":Region.REGION[biome],"choices":options,"earliest_day":_earliest(key),
		"period":period,"roaming":roaming,"finished":finished}
	if roaming:
		result["next_biome"]=_place(key,period+1)
		result["next_region"]=Region.REGION[result.next_biome]
	if finished:result["outcome"]=_paths[key][-1].action
	return result

func _period(context:Dictionary)->int:
	var p=context.get("period",_last_period)
	return p if _integer(p,0,MAX_DAY*4+3) else _last_period

func rumors(context:Dictionary={}) -> Array:
	var result:Array=[]
	var period:=_period(context)
	for key in ORDER:
		var info:=_card(key,period)
		if info.finished:continue
		if _integer(context.get("day"),0,MAX_DAY) and context.day<info.earliest_day:
			info.choices=[]
		result.append(info)
	return result

func logbook()->Array:
	var result:Array=[]
	for key in ORDER:
		if not _paths[key].is_empty():result.append(_card(key,_last_period))
	return result

func act(event:Dictionary)->Dictionary:
	# Ausschließlich für von 01 autorisierte Interaktionen. Eine UI sendet
	# nur Wünsche an 01. Kampfausgänge sind keine angebotenen Dialogoptionen.
	if event.get("confirmed")!=true or event.get("sandbox")!=false or _simulated(event):return _fail("unconfirmed")
	var eid=event.get("event_id")
	var key=event.get("story")
	var command=event.get("action")
	var day=event.get("day")
	var place=event.get("biome")
	if not TraitRules.token_ok(eid) or not key is String or key not in ORDER or not _key(command) or not _key(place):return _fail("invalid")
	if _seen.has(eid):return _fail("duplicate")
	if not _integer(day,0,MAX_DAY) or day<_last_day:return _fail("day")
	var steps:Array=_paths[key]
	if steps.size()>=TALES[key].places.size():return _fail("finished")
	if day<_earliest(key):return _fail("wait")
	var moving:bool=key!="nera" and steps.size()==2
	if moving and not event.has("period"):return _fail("watch")
	var period=event.get("period",maxi(day*4,_last_period))
	if not _integer(period,day*4,day*4+3) or period<_last_period:return _fail("watch")
	if place!=_place(key,period):return _fail("location")
	var normalized:={"story":key,"action":command,"day":day,"period":period,
		"event_id":eid,"biome":place,"confirmed":true,"sandbox":false}
	if command=="defeat" and moving:
		if event.get("base")!=TALES[key].base or event.get("cause")!="player" or not _key(event.get("encounter_id")):
			return _fail("not_credited")
		for prior in _history:
			if prior.get("encounter_id")==event.encounter_id:return _fail("duplicate")
		normalized.merge({"base":TALES[key].base,"encounter_id":event.encounter_id,"cause":"player"})
	elif not _actions(key).has(command):return _fail("action")
	steps.append(normalized)
	_history.append(normalized)
	_seen[eid]=true
	_last_day=day
	_last_period=period
	var result:=_card(key,period)
	result.ok=true
	if command=="adopt":result["companion"]=companion()
	return result

static func _available(a:Variant)->bool:
	if not a is Dictionary or _simulated(a) or a.get("tamed",false)!=false:return false
	if a.get("outcome","")!="" or a.get("dead",false)==true or a.get("active",false)==true or a.get("protected",false)==true:return false
	var hp=a.get("hp_ratio",1.)
	var at=a.get("location")
	return (hp is int or hp is float) and is_finite(hp) and hp>0. and at is Vector2 and at.is_finite()

func sightings(animals:Dictionary,context:Dictionary)->Dictionary:
	# Pro Geschichte erhält höchstens ein bereits vorhandener, lebender Boss
	# den Hinweis. Kein zusätzlicher Familienwurf, keine neue Karte oder Figur.
	var result:Dictionary={}
	if context.get("indoors",false)!=false or _simulated(context) or animals.size()>25:return result
	var period:=_period(context)
	for key in ["mirai","orun"]:
		if _paths[key].size()!=2:continue
		var place:=_place(key,period)
		for id in animals:
			if not _key(id) or (result.has(key) and result[key].entity_id<=id):continue
			var a=animals[id]
			if not _available(a) or a.get("base")!=TALES[key].base or a.get("biome")!=place:continue
			if a.get("period",period)!=period:continue
			var encounter=a.get("origin",id)
			if not _key(encounter):continue
			result[key]={"entity_id":id,"encounter_id":encounter,"base":TALES[key].base,
				"story":key,"period":period,"biome":place}
	return result

func _interest(animal:Dictionary,id:String,marked:Dictionary)->Dictionary:
	for key in marked:
		if marked[key].entity_id==id:return {"rank":100,"label":TALES[key].name,"story":key}
	if animal.get("rival")==true:return {"rank":90,"label":"ein alter Rivale"}
	if animal.get("legendary")==true:return {"rank":80,"label":"ein legendäres Wesen"}
	if animal.get("ancient")==true:return {"rank":70,"label":"ein uraltes Wesen"}
	if animal.get("morph")=="gold":return {"rank":60,"label":"goldenes Schimmern"}
	if animal.get("two_heads")==true:return {"rank":50,"label":"zwei Atemzüge im selben Takt"}
	if animal.get("morph")=="albino":return {"rank":40,"label":"ein schneeweißes Wesen"}
	if animal.get("morph")=="dark":return {"rank":40,"label":"ein dunkler Schatten"}
	if animal.get("giant")==true:return {"rank":30,"label":"ein riesiges Tier"}
	return {}

func trail(animals:Dictionary,context:Dictionary)->Dictionary:
	# Nur eine Richtung, keine Kartenkoordinate. Theo bleibt unberührt.
	var p=context.get("player")
	if context.get("theo")!=true or context.get("indoors",false)!=false or _simulated(context):return {}
	if not p is Vector2 or not p.is_finite() or animals.size()>25:return {}
	var marked:=sightings(animals,context)
	var best:Dictionary={}
	var best_rank:=0
	var best_d:=INF
	for id in animals:
		var a=animals[id]
		if not _key(id) or not _available(a):continue
		var at:Vector2=a.location
		var distance:float=p.distance_to(at)
		if distance<.1 or distance>SCENT_RANGE:continue
		var reason:=_interest(a,id,marked)
		if reason.is_empty() or reason.rank<best_rank:continue
		if reason.rank==best_rank and (distance>best_d or (distance==best_d and id>=best.entity_id)):continue
		best_rank=reason.rank
		best_d=distance
		best={"entity_id":id,"reason":reason.label,"story":reason.get("story",""),
			"text":"Theo hebt die Nase und legt eine Pfote auf deinen Stiefel.   ·   "+reason.label,
			"direction":p.direction_to(at),"distance":distance}
	return best
