extends SceneTree
# The usual single-pass mode reconstructs 0.8.8 fields in a fresh temporary
# profile. To test the actual release, first run this script with the 0.8.8
# PCK and the same new XDG_DATA_HOME=/tmp/heim-mat89.*. This writes a fixture
# with all seven colliding IDs occupied, including a half-open chest.
var g
var ar
var checks=0
var failed=0
const BLADE="user/mondhain.winterzahn"
const COAT="user/mondhain.harzwams"
const NEW_ITEM="user/qa.neu"
const STEEL="hw1_sword_0_0@mithril"
func ck(ok,msg):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func fill_extra():
	for i in 8:
		var key="qa.vorlage"+str(i)
		ar.custom.definitions[key]={"id":key,"name":"Probe "+str(i),"template":"hw1_ring_0_1"}
func prepare():
	fill_extra()
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	ck(ar.lookup[BLADE]==1576 and ar.lookup[COAT]==1577,"pack origins")
	g.s.coins=2000
	g.s.box_lv=60
	g.inv.award(1576)
	g.inv.award(1577)
	g.inv.award(1584)
	g.inv.equip(1576)
	g.inv.equip(1577)
	g.inv.ring(1584,3)
	if "work" in g.inv:g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
	ar.inscribe(1576,2)
	ar.spoil(1576,25)
	g.s.treasures86["probe89"]=[[1583,1]]
	g.s.aliases[1576]="Reif"
	g.inv.preset(0,true)
	for key in ["hw_front","hw_stock","hw_abrasion"]:g.s.erase(key)
	g.s.hw_catalog=1
	g.to_title()
	await process_frame
func check_loaded():
	ck(g.s.hw_front==10 and g.s.hw_catalog==2,"layout")
	ck(ar.lookup[BLADE]==1576 and ar.lookup[COAT]==1577,"unchanged identities")
	ck(g.s.worn.weapon==1576 and g.s.worn.armor==1577 and g.s.rings[3]==[1584],"equipped")
	ck(g.s.tough[1576]==75 and ar.runes(1576)==[2] and g.inv.label(1576)=="Reif","custom properties")
	ck(g.s.treasures86["probe89"]==[[1583,1]] and ar.get_item(1583).key=="user/qa.vorlage5","chest")
	ck(ar.get_item(1586).has("legacy") and ar.get_item(1586).icon==1380,"replica relocated, art unchanged")
	ck(ar.lookup[NEW_ITEM]>=ar.variant_end and ar.is_custom(ar.lookup[NEW_ITEM]),"late item")
	ck(ar.lookup[BLADE] not in ar.buckets[2] and ar.lookup[COAT] not in ar.buckets[1],"named drops")
	ck(ar.lookup[STEEL]==ar.variant_for(ar.lookup.hw1_sword_0_0,"mithril"),"lookup")
	ck(ar.variant_end-ar.base_end==106207 and ar.lookup.size()==g.inv.ITEMS.size()-ar.start,"no collisions")
func load_game():
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	var version=ProjectSettings.get_setting("application/config/version","")
	var real=temp.begins_with("/tmp/heim-mat89.")
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/") or (version=="0.8.8" and not real):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	ar=g.inv.arsenal
	var old_path="user://heimweg_088_1.sav"
	var original=PackedByteArray()
	if g.slots_empty():
		await prepare()
	elif real and version!="0.8.8" and FileAccess.file_exists(old_path) and not FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		original=FileAccess.get_file_as_bytes(old_path)
	else:
		quit(3)
		return
	if version!="0.8.8":
		ar.custom.definitions["qa.neu"]={"id":"qa.neu","name":"Neues Stück","template":"hw1_sword_0_0"}
		await load_game()
		check_loaded()
		var steel=ar.lookup[STEEL]
		var late=ar.lookup[NEW_ITEM]
		g.inv.award(steel)
		g.inv.award(late)
		if "work" in g.inv:g.a=g.npcs[g.inv.work.OUTSIDE[4]].p
		ar.inscribe(steel,1)
		ar.spoil(steel,27)
		var hp=g.s.tough[steel]
		var fraction=g.s.hw_abrasion[steel]
		var workshop=g.closet.workshop
		g.closet.open_custom()
		ck(late in workshop.rows and 1576 in workshop.rows and steel not in workshop.rows,"mixed pack index")
		workshop.owned=true
		workshop.rebuild(g.closet,late)
		ck(late in workshop.rows and steel not in workshop.rows,"custom inventory after extension")
		g.to_title()
		await process_frame
		g.choose_slot(2)
		ar.custom.definitions.clear()
		await g.begin(0)
		g.set_process(false)
		ck(ar.base_end==1583 and ar.lookup[STEEL]!=steel and ar.get_item(1576).has("legacy"),"second slot independent")
		g.to_title()
		await process_frame
		g.choose_slot(1)
		await load_game()
		check_loaded()
		ck(ar.lookup[STEEL]==steel and ar.lookup[NEW_ITEM]==late and ar.get_item(late).archived,"restored IDs after removal")
		ck(g.s.tough[steel]==hp and g.s.hw_abrasion[steel]==fraction and ar.runes(steel)==[1],"separate wear and effects")
		if original.size()>0:ck(FileAccess.get_file_as_bytes(old_path)==original,"0.8.8 unchanged")
	print("MATERIALS89 ",version," checks ",checks," failures ",failed)
	for bank in g.soundbanks:bank.stop()
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
