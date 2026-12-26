extends SceneTree
# Hauptschnittstelle mit Dialog-, Kampf-, Speicher- und Wachwechselereignissen.
const Wildlife=preload("res://wildlife810/wildlife.gd")
var good:=0
var bad:=0

func check(passed:bool,what:String):
	if passed:good+=1
	else:
		printerr("FAIL  ",what)
		bad+=1

func restore(m,period:int):
	var fresh=Wildlife.new()
	var save={} if m==null else bytes_to_var(var_to_bytes(m.export_state()))
	var status=fresh.init_state(save,{"wild_seed":123,"period":period})
	check(status.get("ok",false) and status.get("ignored",0)==0,"Wiederherstellung")
	return fresh

func encounter(hit:bool,credit:bool,interrupt:bool):
	var m=restore(null,4)
	for act in ["prints","lantern"]:
		var v=m.story_action({"event_id":act,"day":1,"period":4,"story":"mirai","action":act,
			"biome":"wiese" if act=="prints" else "wald","sandbox":false,"confirmed":true})
		check(v.get("ok",false),"Mirais Spur "+act)
	var a=m.individualize({"placed":true,"base":"hw049","period":4,"pack86":"-10/10/ordinary",
		"biome":"wald","p":Vector2(-448,480)})
	var seen=m.sightings({"period":4})
	if not seen.has("mirai"):
		check(false,"Sichtung")
		return
	var e=seen.mirai.duplicate()
	check(e.entity_id==a.entity_id and e.encounter_id==a.encounter_id,"geprüfte Begegnung")
	e.merge({"day":1,"action":"defeat","cause":"player","outcome":"creature_down","event_id":"vic:1",
		"sandbox":false,"confirmed":true,"credited":credit})
	check(not m.story_action(e).get("ok",false),"Sichtung ist kein Sieg")
	if hit:
		var lethal=e.duplicate()
		lethal.event_id="hit:1"
		lethal.hp_ratio=0.
		check(m.on_hit(lethal).get("fracture",false),"letzter Treffer")
	var receipt=m.on_defeat(e)
	check(receipt.get("review",false) and not receipt.get("grants",true),"Vormerkung ohne Vergabe")
	check(not m.story_action(e).get("ok",false),"Entscheidung ausstehend")
	if interrupt:m=restore(m,4)
	var decision=m.settle_defeat(e)
	check(decision.get("closed",false) and decision.recorded==credit,"zentrale Bestätigung")
	check(m.settle_defeat(e).is_empty(),"einmalige Gutschrift")
	if interrupt:m=restore(m,4)
	var wrong=e.duplicate()
	wrong.event_id="vic:2"
	check(not m.story_action(wrong).get("ok",false),"unpassender Nachweis")
	var reply=m.story_action(e)
	check(reply.get("ok",false)==credit,"Erzählfortschritt folgt Anrechenbarkeit")
	check(not m.story_action(e).get("ok",false),"keine Doppelwertung")
	var reload=restore(m,4)
	check(reload.logbook().size()==1 and reload.logbook()[0].finished==credit,"dauerhafter Ausgang")

func growth():
	var m=restore(null,4)
	var uid:=""
	for p in [["find",1],["warm",1],["practice",2],["echo",3],["adopt",3]]:
		m.advance_watch(p[1]*4)
		var event={"day":p[1],"period":p[1]*4,"action":p[0],"story":"nera","event_id":"adopt:"+p[0],
			"biome":"karst","confirmed":true,"sandbox":false}
		var result=m.story_action(event)
		check(result.get("ok",false),"Nera "+p[0])
		check(result.has("companion")==(p[0]=="adopt"),"Begleiterangebot")
		if result.has("companion"):uid=result.entity_id
		m=restore(m,p[1]*4)
	if uid=="" or m.companions().size()!=1:
		check(false,"Nera wurde nicht aufgenommen")
		return
	var nera=m.describe(uid)
	check(nera.story=="nera" and nera.morph=="dark" and nera.name=="Nera" and nera.young,"Identität")
	check(m.choose_follower(uid,{"event_id":"take","safe_place":true,"confirmed":true,"sandbox":false}).get("active","")==uid,"eigener Platz")
	for day in range(3,7):
		m.advance_watch(day*4)
		var f=m.accompany(Vector2(-450,475))
		check(f.get("entity_id","")==uid and f.active,"Begleiter bleibt erhalten")
		var intent={"entity_id":uid,"encounter_id":f.origin,"day":day,"period":day*4,"action":"raise",
			"event_id":"look_after:%d"%day,"confirmed":true,"sandbox":false}
		var reply=m.care(intent)
		if day==3:check(reply.is_empty(),"keine Zusatzpflege am Aufnahmetag")
		else:check(reply.get("raised",0)==day-3 and not reply.get("grants",true),"genau ein Pflegetag")
		intent.event_id+="_again"
		check(m.care(intent).is_empty(),"wiederholte Pflege gesperrt")
		m=restore(m,day*4)
		check(m.companions().size()==1 and m.describe(uid).young==(day<6),"drei Pflegetage")
	check(m.describe(uid).grown and m.describe(uid).scale>nera.scale and m.describe(uid).scar,"ausgewachsene Nera mit Narbe")
	check(m.logbook().size()==1 and m.logbook()[0].outcome=="adopt","Geschichte erhalten")

func _initialize():
	for credit in [true,false]:
		for hit in [true,false]:
			for interrupt in [true,false]:
				encounter(hit,credit,interrupt)
	growth()
	print("Wildnis · Anschlüsse der Geschichten  ",good," bestanden, ",bad," Fehler")
	quit(1 if bad or good<164 else 0)
