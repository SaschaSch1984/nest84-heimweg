extends SceneTree
## Linux only. Run in an empty, temporary XDG_DATA_HOME. Never use a player slot.
const W=preload("res://wildlife810/wildlife.gd")
const Link=preload("res://wildlife810/link.gd")
const Book=preload("res://bestiary/catalog.gd")
const BLADE="user/mondhain.winterzahn"
var g
var failures:=0
var checks:=0
var linked:=0
var sample:Dictionary={}
var first_site:Vector2
var first_rolls:Array=[]

func _initialize():call_deferred("run")

func ck(ok,label):
	checks+=1
	if not ok:
		if failures<18:printerr("FAIL ",label)
		failures+=1
	return ok

func inventory(s):
	var result={}
	for key in ["hw_front","gear87","hw_stock","hw_abrasion","bag_items","worn","copies","box","chest_items","vault","coins","kill","xp","trophies"]:
		result[key]=s.get(key)
	return result.duplicate(true)

func units():
	var result=[]
	for u in g.units:
		result.append([u.ob.get_instance_id(),u.ob.visible,u.id,u.p,u.hp,u.get("home"),u.get("period"),u.get("pack86"),u.get("form"),u.get("meals")])
	return result

func encounters():
	var result=[]
	for u in g.units:
		if u.has("pack86"):result.append([u.pack86,g.wild86.encounters(u.cell86,u.p)])
	return result

func region(w,link,at,index):
	g.a=at
	g.wild86.scout()
	var roster=units()
	var before=encounters()
	var gear=inventory(g.s)
	var local=0
	var ids={}
	ck(before.size()<=24,"wild cap")
	w.apply_environment({"wetness":.7,"mud":.4,"snow":.3,"night":true,"lod":index%3})
	for u in g.units:
		var row=link.bind(w,u,g.room)
		if not u.has("pack86") or Book.extras.has(u.id) or u.get("code","")!="":
			ck(row.is_empty(),"protected/package "+u.id)
			continue
		if not ck(not row.is_empty(),"bind "+u.id+" "+u.pack86):continue
		local+=1
		var identity=link.identity(u)
		ck(identity.entity_id==row.entity_id and identity.encounter_id==row.encounter_id and row.base==u.id,"identity")
		ck(not ids.has(row.entity_id),"unique")
		ids[row.entity_id]=true
		if sample.is_empty():
			sample=identity.duplicate()
			first_site=at
			first_rolls=before
			var event=identity.duplicate()
			event.merge({"confirmed":true,"sandbox":false,"event_id":"real89.1","hp_ratio":.25,"cause":"player"})
			ck(not w.on_hit(event).is_empty(),"hit")
		ck(link.refresh(w,u),"refresh")
		link.pose(u,.12)
	linked+=local
	ck(w.audit_state().active==local,"bound count")
	w.tick_wildlife(.25,{"player":g.a,"period":g.wild86.period(),"safe":g.wild86.safe,"passable":g.passable})
	ck(roster==units() and before==encounters(),"roster and family draws unchanged")
	ck(gear==inventory(g.s),"inventory untouched")
	link.clear(w)
	ck(w.audit_state().active==0 and roster==units(),"unbound")

func revisit(w,link):
	g.a=first_site
	g.wild86.scout()
	ck(encounters()==first_rolls,"same encounters after reload")
	var found=false
	for u in g.units:
		if not u.has("pack86"):continue
		var row=link.bind(w,u,g.room)
		if row.is_empty():continue
		if row.entity_id==sample.get("entity_id"):
			found=true
			ck(link.identity(u)==sample and row.scar and row.broken,"same actor and injury on rebind")
			ck(link.refresh(w,u),"refresh after reload")
			link.release(w,u)
			ck(link.identity(u).is_empty(),"release")
	link.clear(w)
	ck(found and w.audit_state().active==0,"revisited wounded individual")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	g.s.wild_seed=76954
	var blade=g.inv.arsenal.lookup.get(BLADE,-1)
	if ck(blade>=0,"Mondhain available"):
		if not g.inv.have(blade):g.inv.award(blade)
		g.inv.equip(blade)
		ck(g.inv.have(blade)==1,"Mondhain owned")
	g.save_game()
	var old=g.read_slot()
	ck(not old.is_empty() and not old.has("wildlife810") and old.has("gear87") and old.has("hw_front"),"old slot")
	var w=W.new()
	var link=Link.new()
	ck(w.init_state(old.get("wildlife810"),{"wild_seed":old.wild_seed,"period":g.wild86.period()}).ok,"empty migration")
	for n in 9:
		region(w,link,Vector2.from_angle(PI*n/4.)*718. if n!=8 else Vector2(30,-123),n)
	ck(linked>=9 and not sample.is_empty(),"real actor coverage")
	ck(inventory(old)==inventory(g.s),"gear unchanged across regions")
	g.s.wildlife810=w.export_state()
	g.save_game()
	var slot=g.read_slot()
	ck(slot.get("wildlife810")==w.export_state() and inventory(slot)==inventory(old),"read_slot round trip")
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	var resumed=W.new()
	var report=resumed.init_state(g.s.get("wildlife810"),{"wild_seed":g.s.wild_seed,"period":g.wild86.period()})
	ck(report.ok and report.ignored==0 and report.size==w.audit_state().stored,"restore wildlife")
	var restored=resumed.describe(sample.get("entity_id",""))
	ck(restored.get("scar",false) and restored.get("broken",false) and restored.get("encounter_id")==sample.get("encounter_id"),"restore injury and encounter")
	ck(inventory(old)==inventory(g.s) and g.inv.arsenal.lookup.get(BLADE)==blade and blade>=0 and g.inv.have(blade)==1,"restore package and gear")
	revisit(resumed,link)
	print("Wildlife810 main 0.8.9 checks=",checks," linked=",linked," stored=",report.get("size")," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
