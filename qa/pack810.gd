extends SceneTree
# Invoked in four separate projects/processes by pack810.sh. No saved data
# is manufactured or rewritten outside the corresponding game's save writer.
const BOOK=preload("res://bestiary/catalog.gd")
const KEY="mondhain.winterzahn"
const BLADE="user/"+KEY
const SOURCE="user://heimweg_089_1.sav"
const TARGET="user://heimweg_e2_0816_1.sav"
const REFERENCE="user://after-forge.bin"
var stage=""
var g
var checks=0
var failures=0
var completed=false

func ck(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL ",stage," ",label)
		failures+=1
	return ok

func _initialize():call_deferred("run")
func raw(path):
	var file=FileAccess.open(path,FileAccess.READ)
	if file==null or file.get_length()>=8388608:return {}
	var result=file.get_var(false)
	file.close()
	return result

func common(source,id):
	var s=g.s
	ck(id==source.worn.weapon and s.worn==source.worn,"equipped ID")
	ck(g.inv.qty(id)==1 and g.inv.have(id)==1 and g.inv.worn(id)==1,"one equipped copy")
	ck(s.hw_front==source.hw_front and s.gear87==source.gear87,"reserved range and catalog")
	ck(g.inv.arsenal.runes(id)==[2] and s.hw_runes==source.hw_runes,"rune identity")
	ck(s.saga.weapons==source.saga.weapons,"weapon memories")
	for k in ["bag_items","box","chest_items","vault","copies","rings","hw_stock","metal"]:
		ck(s[k]==source[k],"unchanged "+k)

func exercise():
	var legacy=stage=="legacy"
	var migrate=stage=="migrate"
	var missing=stage=="absent"
	if not ck(g.slots_empty()==legacy and FileAccess.file_exists(TARGET)==(not legacy and not migrate),"expected slot"):return
	var before=g.read_slot()
	await g.begin(0 if legacy else -1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	ck(BOOK.extras.has("mondhain.frostwolf")!=missing,"pack enemy available according to disk")
	var ar=g.inv.arsenal
	var blade=ar.lookup.get(BLADE,-1)
	if not ck(blade>=ar.start,"stable key"):return
	ck(ar.get_item(blade).get("archived",false)==missing,"archive mode")
	var s=g.s
	if legacy:
		s.coins=10008
		if not ck(g.inv.award(blade),"normal old acquisition"):return
		g.inv.equip(blade)
		ar.inscribe(blade,2)
		g.saga.hit()
		g.save_game()
		var old=raw(SOURCE)
		if not ck(not old.is_empty() and old==g.read_slot(),"authentic 0.8.9 slot"):return
		ck(not old.has("forge810") and not old.has("wildlife810"),"old schema")
		ck(old.coins==10000 and old.worn.weapon==blade and old.saga.weapons[blade].xp==1,"old copper and weapon")
		common(old,blade)
	else:
		var original=raw(SOURCE)
		if not ck(not original.is_empty() and original.coins==10000,"source preserved"):return
		common(original,blade)
		ck(s.forge810.v==1 and s.wildlife810.v==1,"v1 blocks initialized")
		if "work" in g.inv:g.a=g.npcs[g.inv.work.OUTSIDE[0]].p
		var f=g.smith.forge
		if migrate:
			ck(before==original and s.coins==original.coins and s.forge810.instances.is_empty(),"first migration")
			# Package blueprints have fixed parts. Change the name and mark on
			# the equipped original through the paid reforge, never create a copy.
			var req=f.current_request(KEY)
			req.name="Eisblüte"
			req.mark="N84"
			var plan=f.plan_craft(req)
			if not ck(plan.ok and plan.action=="reforge" and plan.costs.coins==3,"package quote "+str(plan.errors)):return
			var result=g.smith.transact(plan)
			if not ck(result.ok,"paid order "+str(result.errors)):return
			ck(not g.smith.transact(plan).ok,"no replay")
			common(original,blade)
		else:
			var ref=raw(REFERENCE)
			if not ck(not ref.is_empty(),"reference slot"):return
			ck(before.forge810==ref.forge810 and s.forge810==ref.forge810,"preserved instance metadata")
			ck(before.coins==ref.coins and s.coins==ref.coins,"no second migration or debit")
			ck(s.aliases==ref.aliases and s.hw_runes==ref.hw_runes,"alias and rune continuity")
			var trial=f.current_request(KEY)
			trial.mark="Probe"
			ck(g.smith.can_open(blade)!=missing and f.plan_craft(trial).ok!=missing,"archived changes blocked until return")
		var iid=f.instance_for(KEY)
		ck(iid=="alt/"+KEY and s.forge810.instances.size()==1 and s.forge810.rev==1,"original instance identity")
		ck(f.visual_state(iid).name=="Eisblüte" and f.visual_state(iid).mark=="N84","name and mark")
		ck(s.coins==9997 and s.aliases[blade]=="Eisblüte","one debit in copper")
		ck(g.save_game(),"current save")
		var persisted=raw(TARGET)
		ck(persisted.forge810==s.forge810 and persisted.coins==9997 and persisted.worn.weapon==blade,"saved on disk")
	print("PACK810 ",stage," version=",ProjectSettings.get_setting("application/config/version")," id=",blade," archived=",missing," count=",g.inv.have(blade)," runes=",ar.runes(blade)," copper=",s.coins," checks=",checks," failures=",failures)
	completed=true

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	var args=OS.get_cmdline_user_args()
	if not temp.begins_with("/tmp/heim-pack810.") or not OS.get_user_data_dir().begins_with(temp+"/") or args.size()!=1 or args[0] not in ["legacy","migrate","absent","restored"]:
		quit(3)
		return
	stage=args[0]
	var version="0.8.9" if stage=="legacy" else "0.8.16"
	if ProjectSettings.get_setting("application/config/version")!=version:
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await exercise()
	g.started=false
	g.queue_free()
	await process_frame
	quit(0 if completed and failures==0 else 1)
