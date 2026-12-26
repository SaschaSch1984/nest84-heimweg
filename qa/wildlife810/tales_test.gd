extends SceneTree
# Eigene Zustandsmaschine, ohne Hauptszene, echte Profile oder fremde Module.
const Tales=preload("res://wildlife810/tales.gd")
const Catalog=preload("res://bestiary/catalog.gd")
var good:=0
var bad:=0

func check(value:bool,label:String)->void:
	if value:good+=1
	else:
		printerr("FAIL  ",label)
		bad+=1

func event(key:String,command:String,place:String,d:int=1)->Dictionary:
	return {"story":key,"action":command,"event_id":key+"."+command,
		"biome":place,"day":d,"confirmed":true,"sandbox":false}

func reject(t,ev:Dictionary,label:String)->void:
	var old=t.export_state()
	var reply=t.act(ev)
	check(not reply.ok and not reply.has("companion") and t.export_state()==old,label)

func step(t,ev:Dictionary)->Dictionary:
	var label:String=ev.event_id
	var reply=t.act(ev)
	check(reply.ok,label+" angenommen")
	if not reply.ok:return {}
	check(reply.story==ev.story and not reply.text.is_empty() and not reply.title.is_empty(),label+" Karte")
	check(Catalog.matches(reply.base),label+" Referenz")
	check(reply.has("companion")==(ev.action=="adopt"),label+" einmalig")
	var old=t.export_state()
	var copy=Tales.new()
	copy.init_state(bytes_to_var(var_to_bytes(old)),{})
	check(copy.export_state()==old and t.logbook()==copy.logbook(),label+" binär")
	copy.init_state(JSON.parse_string(JSON.stringify(old)),{})
	check(copy.export_state()==old and t.logbook()==copy.logbook(),label+" JSON")
	reject(copy,ev,label+" Wiederholung")
	return reply

func dragon_tests()->void:
	for path in ["warm","splint"]:
		for ending in ["adopt","release"]:
			var t=Tales.new()
			check(t.rumors({}).size()==3 and t.logbook().is_empty(),"Gerüchte ohne Fortschritt")
			reject(t,event("nera","adopt","karst"),"Abkürzung")
			reject(t,event("nera","find","quell"),"falsche Höhle")
			step(t,event("nera","find","karst"))
			var duplicate_id=event("nera",path,"karst")
			duplicate_id.event_id="nera.find"
			reject(t,duplicate_id,"gleiche ID bei anderer Handlung")
			step(t,event("nera",path,"karst"))
			check(t.rumors({"day":1})[0].choices.is_empty(),"Ruhetag")
			reject(t,event("nera","practice","karst"),"zu früh")
			var practice=step(t,event("nera","practice","karst",2))
			check(practice.text.contains("Brandfleck" if path=="warm" else "Schiene"),"eigener Zweig")
			reject(t,event("nera","echo","karst",2),"zweite Nacht")
			var echo=step(t,event("nera","echo","karst",3))
			check(echo.text.contains("Drachenkönigin"),"Herkunft")
			for key in ["sandbox","test","simulation","test_feed","test_feeding","free","free_feed","free_feeding","lured","preview"]:
				var cheat=event("nera",ending,"karst",3)
				cheat[key]=true
				reject(t,cheat,key)
			var result=step(t,event("nera",ending,"karst",3))
			check(result.finished and result.outcome==ending and result.choices.is_empty(),"Abschluss")
			check(t.rumors({}).size()==2,"kein erneuter Aufruf")
			var clone=Tales.new()
			clone.init_state(t.export_state(),{})
			if ending=="adopt":
				check(result.companion=={"base":"hw048","name":"Nera","story":"nera"},"Nera-Bindung")
				check(clone.companion()==result.companion,"dauerhafter Nachweis")
			else:check(clone.companion().is_empty(),"freier Flug")
			for attempt in ["adopt","release"]:
				var ev=event("nera",attempt,"karst",4)
				ev.event_id="retry"
				reject(clone,ev,"anderer Ausgang bleibt gesperrt")

func clues(t,key:String)->void:
	if key=="mirai":
		step(t,event(key,"prints","wiese"))
		step(t,event(key,"lantern","wald"))
	else:
		step(t,event(key,"count","ruine"))
		step(t,event(key,"gate","pass"))

func boss_tests()->void:
	for key in ["mirai","orun"]:
		var base="hw049" if key=="mirai" else "hw100"
		for ending in (["quiet","mark","defeat"] if key=="mirai" else ["unwind","keep","defeat"]):
			var t=Tales.new()
			clues(t,key)
			var seen={}
			var card:Dictionary={}
			for period in range(4,8):
				for info in t.rumors({"period":period}):
					if info.story==key:card=info
				check(card.base==base and card.roaming and card.next_biome!=card.biome,"Wanderung "+key)
				check(base in Catalog.migrants(card.biome,"Boss",10),"zugelassener Lebensraum "+card.biome)
				check(card.choices.size()==2,"friedliche Optionen")
				seen[card.biome]=true
			check(seen.size()>=2,"wechselnde Gebiete")
			var ev=event(key,ending,card.biome)
			reject(t,ev,"fehlende Wache")
			ev.period=6
			reject(t,ev,"falsches Gebiet")
			ev.period=7
			if ending=="defeat":
				reject(t,ev,"fehlender Kampfnachweis")
				ev.merge({"encounter_id":"wb/01","cause":"wildlife","base":base})
				reject(t,ev,"wildes Tier")
				ev.cause="player"
				ev.base="hw001"
				reject(t,ev,"falscher Boss")
				ev.base=base
			var result=step(t,ev)
			check(result.finished and result.outcome==ending and not result.has("drop"),"Ende "+ending)
			ev.event_id="once_more"
			reject(t,ev,"Einzelwesen")
			check(not t.logbook()[0].roaming,"kein zweites Revier")

func scent_tests()->void:
	var t=Tales.new()
	var a={"location":Vector2(3,4),"base":"hw049","biome":"wald","sandbox":false}
	var animals={"fox":a}
	var ctx={"player":Vector2.ZERO,"period":4,"theo":true}
	check(t.trail(animals,ctx).is_empty(),"gewöhnliche Tiere")
	clues(t,"mirai")
	var old=animals.duplicate(true)
	var scent=t.trail(animals,ctx)
	check(not scent.is_empty() and scent.story=="mirai" and scent.entity_id=="fox","Geschichtenfährte")
	check(scent.distance==5. and scent.direction.is_equal_approx(Vector2(.6,.8)) and not scent.has("location"),"Richtung")
	check(old==animals,"unveränderte Übergabe")
	ctx.period=5
	check(t.trail(animals,ctx).is_empty(),"falsche Wache")
	a.morph="gold"
	check(t.trail(animals,ctx).entity_id=="fox","Farbspur")
	for key in ["sandbox","test","indoors"]:
		ctx[key]=true
		check(t.trail(animals,ctx).is_empty(),"Sperre "+key)
		ctx.erase(key)
	for key in ["protected","active","tamed","sandbox","lured"]:
		a[key]=true
		check(t.trail(animals,ctx).is_empty(),"Tier "+key)
		a.erase(key)
	ctx.theo=false
	check(t.trail(animals,ctx).is_empty(),"Theo fehlt")
	ctx.theo=true
	a.location=Vector2(73,0)
	check(t.trail(animals,ctx).is_empty(),"außer Reichweite")
	a.location=Vector2(5,-2)
	animals["b"]={"location":Vector2(12,1),"legendary":true}
	animals["a"]={"location":Vector2(12,-1),"legendary":true}
	check(t.trail(animals,ctx).entity_id=="a","Rang und stabiler Gleichstand")
	animals.a.hp_ratio=0.
	check(t.trail(animals,ctx).entity_id=="b","lebende Tiere")
	animals.a.hp_ratio=NAN
	check(t.trail(animals,ctx).entity_id=="b","unlesbare LP")

func sighting_tests()->void:
	var t=Tales.new()
	var a={"location":Vector2(12,4),"base":"hw049","biome":"wald","sandbox":false,"period":4,"origin":"cell1"}
	var b={"location":Vector2(3,10),"base":"hw049","biome":"wald","sandbox":false,"period":4,"origin":"cell2"}
	var c={"location":Vector2(18,2),"base":"hw100","biome":"ruine","sandbox":false,"period":4,"origin":"cell3"}
	var animals={"foxB":b,"foxA":a,"clock":c}
	var ctx={"player":Vector2.ZERO,"period":4,"theo":true}
	check(t.sightings(animals,ctx).is_empty(),"ohne Spuren keine Sichtung")
	clues(t,"mirai")
	clues(t,"orun")
	var state=t.export_state()
	var seen=t.sightings(animals,ctx)
	check(seen.size()==2 and seen.mirai.entity_id=="foxA" and seen.orun.encounter_id=="cell3","eine Sichtung je Legende")
	check(t.sightings({"clock":c,"foxA":a,"foxB":b},ctx)==seen,"stabile Reihenfolge")
	check(t.trail(animals,ctx).entity_id=="foxA","Theo zeigt exakt die ausgewählte Sichtung")
	a.sandbox=true
	check(t.sightings(animals,ctx).mirai.entity_id=="foxB","Testtier ausgeschlossen")
	b.period=3
	check(not t.sightings(animals,ctx).has("mirai"),"Wache abgelaufen")
	c.hp_ratio=0.
	check(t.sightings(animals,ctx).is_empty(),"toter Boss")
	c.hp_ratio=1.
	check(t.sightings(animals,{"period":4,"indoors":true}).is_empty(),"Innenraum")
	check(state==t.export_state(),"Sichtungen bleiben Vorschläge")
	var real_id="w810:123:4:hw049:10/2/ordinary"
	a.sandbox=false
	a.origin=real_id
	var report=t.sightings({real_id:a},ctx)
	check(report.mirai.entity_id==real_id and report.mirai.encounter_id==real_id,"vollständige Instanzkennung")
	var victory=report.mirai.duplicate()
	victory.merge({"action":"defeat","cause":"player","day":1,"confirmed":true,"sandbox":false,"event_id":"kill_123:4/01"})
	step(t,victory)
	var kill=seen.orun.duplicate()
	kill.merge({"action":"defeat","cause":"player","day":1,"confirmed":true,"sandbox":false,"event_id":"end_orun"})
	step(t,kill)
	check(t.sightings(animals,ctx).is_empty(),"erledigte Geschichte bleibt zu")

func validation_tests()->void:
	var t=Tales.new()
	var source=event("nera","find","karst")
	for field in source:
		var e=source.duplicate()
		e.erase(field)
		reject(t,e,"fehlendes Feld "+field)
	for value in [null,false,-1,NAN,INF,"1",[],{},Vector2.ZERO]:
		var e=source.duplicate()
		e.day=value
		reject(t,e,"ungültiger Tag")
	for value in ["",true,"x".repeat(97),"id\nabc","id$money",{}]:
		var e=source.duplicate()
		e.event_id=value
		reject(t,e,"ungültige Kennung")
	var injected=source.duplicate()
	injected.source="test_feeding"
	reject(t,injected,"Quelle")
	for value in [null,{},[],{"v":99},{"v":1,"history":[{}]}]:
		t.init_state(value,{})
		check(t.logbook().is_empty(),"sicherer Start")
	var n=Node.new()
	source.extra=n
	step(t,source)
	var raw=t.export_state()
	check(not raw.history.front().has("extra"),"keine fremden Objekte")
	n.free()
	raw.history[0].story="erfunden"
	check(t.logbook()[0].story=="nera","Ausgabe isoliert")
	var state=t.export_state()
	state.history.append({"confirmed":true})
	state.history.append(event("nera","warm","karst"))
	t.init_state(state,{})
	check(t.logbook()[0].stage==1,"gültiges Präfix")
	t=Tales.new()
	clues(t,"mirai")
	clues(t,"orun")
	step(t,event("nera","find","karst"))
	step(t,event("nera","warm","karst"))
	step(t,event("nera","practice","karst",2))
	step(t,event("nera","echo","karst",3))
	step(t,event("nera","adopt","karst",3))
	var kill=event("mirai","defeat","wald",3)
	kill.merge({"period":12,"cause":"player","encounter_id":"wb","base":"hw049"})
	step(t,kill)
	var other=event("orun","defeat","ruine",3)
	other.merge({"period":12,"cause":"player","encounter_id":"wb","base":"hw100"})
	reject(t,other,"gleiche Begegnung")
	other.encounter_id="wb2"
	step(t,other)
	check(t.rumors({}).is_empty() and t.logbook().size()==3,"alle abgeschlossen")
	check(t.export_state().history.size()==11,"begrenzte Anzahl")
	var size=var_to_bytes(t.export_state()).size()
	check(size<=8192,"kleine Historie")
	print("Wildnis · Protokoll mit 11 Schritten · ",size," Byte")

func _initialize():
	dragon_tests()
	boss_tests()
	scent_tests()
	sighting_tests()
	validation_tests()
	print("Wildnis · Geschichten  ",good," bestanden, ",bad," Fehler")
	quit(1 if bad or good<683 else 0)
