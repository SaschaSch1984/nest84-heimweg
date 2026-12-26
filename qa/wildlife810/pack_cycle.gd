extends SceneTree
# Three separate editor processes, same empty temporary player profile.
const W=preload("res://wildlife810/wildlife.gd")
const BLADE="user/mondhain.winterzahn"
const BOOK=preload("res://bestiary/catalog.gd")
var checks:=0
var failures:=0
func _initialize():call_deferred("run")
func ck(condition,label):
	checks+=1
	if not condition:
		printerr("FAIL ",label)
		failures+=1
	return condition

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	var args=OS.get_cmdline_user_args()
	if not temp.begins_with("/tmp/heim-03.") or not OS.get_user_data_dir().begins_with(temp+"/") or args.size()!=1 or args[0] not in ["new","without","again"]:
		quit(3)
		return
	var phase=args[0]
	var create=phase=="new"
	var missing=phase=="without"
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if g.slots_empty()!=create:
		quit(3)
		return
	var old=g.read_slot() if not create else {}
	await g.begin(1 if create else -1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	ck(BOOK.extras.has("mondhain.frostwolf")!=missing,"package presence")
	var ar=g.inv.arsenal
	var blade=ar.lookup.get(BLADE,-1)
	if not ck(blade>=0,"archived key"):
		quit(1)
		return
	ck(ar.get_item(blade).get("archived",false)==missing,"archive mode")
	var w=W.new()
	var info=w.init_state(g.s.get("wildlife810"),{"wild_seed":g.s.wild_seed,"period":g.wild86.period()})
	ck(info.ok and info.ignored==0,"read block")
	if create:
		if not g.inv.have(blade):g.inv.award(blade)
		g.inv.equip(blade)
		var a=w.individualize({"placed":true,"base":"hw001","period":g.wild86.period(),"pack86":"6/2/slime","p":Vector2(312,88),"biome":"pass"})
		var e={"entity_id":a.entity_id,"encounter_id":a.encounter_id,"event_id":"test.1","hp_ratio":.3,"confirmed":true,"sandbox":false}
		ck(w.on_hit(e).fracture,"marked animal")
	else:
		ck(w.export_state()==old.wildlife810 and info.size==1,"original block")
		var id=old.wildlife810.animals.keys()[0]
		ck(w.describe(id).broken and w.describe(id).scar,"original injury")
		ck(old.get("worn")==g.s.worn and old.hw_front==g.s.hw_front and old.bag_items==g.s.bag_items,"indices")
		ck(old.gear87.size()==g.s.gear87.size(),"no duplicate slots")
	ck(g.inv.have(blade)==1 and g.inv.worn(blade),"winterzahn equipped once")
	g.s.wildlife810=w.export_state()
	g.save_game()
	ck(g.read_slot().wildlife810==w.export_state(),"central writer")
	print("Wildlife810 Mondhain ",phase," item=",blade," checks=",checks," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
