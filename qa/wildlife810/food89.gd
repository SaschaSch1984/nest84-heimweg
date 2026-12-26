extends SceneTree
## Linux only. Empty temporary XDG_DATA_HOME and the standard 0.8.9 packs.
const W=preload("res://wildlife810/wildlife.gd")
const Link=preload("res://wildlife810/link.gd")
var g
var failures:=0
var checks:=0

func _initialize():call_deferred("run")

func ck(ok,label):
	checks+=1
	if not ok:
		if failures<18:printerr("FAIL ",label)
		failures+=1
	return ok

func find_pair():
	# First morning, natural placements -8/0/slime and -7/1/slime in the Feuertiegel.
	g.s.wild_seed=77021
	g.a=Vector2(-300,0)
	g.wild86.scout()
	return g.units.filter(func(u):return u.has("pack86") and u.id=="hw001" and u.form=="hw001" and u.biome=="schlund" and u.meals.back()!="iron")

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
	var pair=find_pair()
	if ck(pair.size()>=2,"two natural slimes"):
		check_food(pair[0],pair[1])
	print("Wildlife810 food 0.8.9 checks=",checks," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)

func event(ids,token):
	var data=ids.duplicate()
	data.merge({"event_id":token,"confirmed":true,"sandbox":false})
	return data

func check_food(u,other):
	var w=W.new()
	var link=Link.new()
	ck(w.init_state({},{"wild_seed":g.s.wild_seed,"period":g.wild86.period()}).ok,"init")
	var a=link.bind(w,u)
	var b=link.bind(w,other)
	if not ck(not a.is_empty() and not b.is_empty(),"two live links"):return
	ck(a.entity_id!=b.entity_id and a.form==b.form and a.form=="hw001","independent base slimes")
	var ids=link.identity(u)
	var saved_meals=other.meals.duplicate()
	for index in 5:
		link.before_form_change(u)
		g.wild86.feed(u,"iron")
		var meal=event(ids,"iron."+str(index))
		meal.merge({"meals":u.meals.duplicate(),"forage":u.forage,"form":u.form})
		var state=w.sync_food(meal)
		ck(u.form==("hw001/iron" if index==4 else "hw001"),"threshold "+str(index))
		ck(state.get("form")==u.form and w.describe(a.entity_id).meals==u.meals,"diet synchronized")
		ck(link.refresh(w,u) and link.identity(u)==ids,"same link")
		link.pose(u,.12)
		ck(other.meals==saved_meals and other.form=="hw001" and w.describe(b.entity_id).meals==saved_meals,"second remains unaltered")
	ck(g.s.wild_meals[u.pack86].count("iron")==5 and w.visual_state(a.entity_id).diet=="iron","iron history and visuals")
	# Simulate a wildlife report only. The 0.8.9 player damage path must never be called here.
	var prior=g.s.duplicate(true)
	var wild=event(link.identity(other),"wild.1")
	wild.merge({"outcome":"creature_down","cause":"wildlife"})
	var report=w.on_defeat(wild)
	ck(report.get("cause")=="wildlife" and not report.review and not report.grants,"wildlife cause")
	ck(w.yield_candidates(wild).is_empty() and w.pending_reports().is_empty(),"no wildlife claim")
	wild.credited=true
	ck(w.settle_defeat(wild).is_empty() and g.s==prior and w.journal().records.is_empty(),"no wildlife reward")
	link.release(w,other)
	var death=event(ids,"victory.1")
	death.merge({"outcome":"creature_down","cause":"player"})
	ck(g.inv.arsenal.sources[u.id]=="quartz","0.8.9 mapping")
	# Stand-in for 01's confirmed kill callback. Only fight.gd distributes loot.
	g.battle._damage(u,999999,g.GOLD)
	ck(u.hp==0 and g.s.wild_taken.has(u.pack86),"central victory")
	var result=w.on_defeat(death)
	ck(result.get("review",false) and not result.grants and result.base=="hw001" and result.form=="hw001/iron","claim")
	var hint=w.yield_candidates(death)
	ck(hint.get("material_hint")=="quartz" and hint.additional.is_empty() and not hint.grants,"quartz hint only")
	ck(w.pending_reports().size()==1 and w.journal().records.is_empty(),"await central confirmation")
	death.credited=true
	ck(w.settle_defeat(death).get("recorded",false),"confirmed")
	var paid=g.s.duplicate(true)
	g.battle._damage(u,999999,g.GOLD)
	ck(w.on_defeat(death).is_empty() and w.settle_defeat(death).is_empty(),"replay refused")
	ck(w.pending_reports().is_empty() and w.yield_candidates(death).is_empty(),"claim closed")
	ck(g.s==paid and g.s.kill==prior.kill+1 and g.s.slime==prior.slime+1,"one kill and quest credit")
	var expected=prior.hw_stock.duplicate()
	expected.quartz=expected.get("quartz",0)+1
	ck(g.s.hw_stock==expected,"exactly one quartz and no extra iron")
	var journal=w.journal()
	ck(journal.records.size()==1 and journal.records.get("hw001",{}).get("count")==1 and journal.forms==["hw001/iron"],"one journal entry")
	link.clear(w)
