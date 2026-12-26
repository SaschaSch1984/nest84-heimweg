extends SceneTree
# External two-engine test. Run with qa/migrate811.sh, never from suite.sh.
# Both versions create their own saves via production paths. Only the broken
# 0.8.14 primary in the recovery test below is written by this test itself.
const JOB=[3,2]
const HERO=["Nelia","Silas"]
const WEAPON=["user/mondhain.winterzahn","hw1_longbow_6_3"]
const NEW_STARTER=["hw1_mace_0_0","hw1_bow_1_0"]
const SHIELD="hw1_offhand_2_1"
const LIMIT=8388608
const SAME=["name","build","rank","lv","coins","metal","day","hour","room","disciplines","grimoire","gear87","hw_front","hw_runes","forge810","rings","gearsets","aliases","box","vault","trade","enchanted","tough","hw_stock","theo_found"]
var g
var version=""
var checks=0
var failures=0

func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",version," slot ",g.slot," ",label)
	return ok

func start(which):
	await g.begin(which)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false

func create_old(i):
	g.new_name=HERO[i]
	await start(JOB[i])
	var a=g.inv
	var ar=a.arsenal
	var s=g.s
	ck(s.build[0]==JOB[i] and s.worn.weapon==0 and not s.worn.has("offhand"),"0.8.11 start")
	s.trade.fill(10)
	s.coins=25000
	s.metal=99
	g.codex.grant(450)
	var weapon=ar.lookup[WEAPON[i]]
	ck(a.award(weapon),"award special weapon")
	a.equip(weapon)
	ar.inscribe(weapon,1)
	var key=g.smith.key_for(weapon)
	g.smith.refresh()
	var req=g.smith.forge.current_request(key)
	req.name=["Mondlicht","Weitblick"][i]
	var plan=g.smith.forge.plan_craft(req)
	if not ck(plan.ok and g.smith.transact(plan).ok,"forge and name weapon"):return
	ck(a.worn(weapon)==1 and ar.runes(weapon)==[1] and a.label(weapon)==req.name,"custom weapon equipped")
	if i==1:
		var shield=ar.lookup[SHIELD]
		ck(a.award(shield),"old shield")
		a.equip(shield)
		ar.inscribe(shield,0)
		a.modify(shield,"enchant",1)
		for j in 12:
			if a.carried()==a.capacity():break
			a.award(a.provisions+j)
		ck(a.carried()==a.capacity() and a.worn(shield)==1 and a.worn(weapon)==1,"old bow and shield with full inventory")
	a.preset(0,true)
	s.coins=[12345,98765][i]
	ck(g.save_game(),"write old primary")
	g.to_title()
	var stored=g.read_slot()
	ck(stored.name==HERO[i] and stored.worn.weapon==weapon and stored.coins==s.coins,"original character")
	ck(not stored.city_life.has("council812") and stored.has("realms811"),"original format")
	ck(FileAccess.file_exists(g.FILE+".bak") and g.FILE.ends_with("0811_%d.sav"%(i+1)),"old backup")
	print("Original ",HERO[i]," job=",JOB[i]," main=",weapon," offhand=",stored.worn.get("offhand",-1)," bag=",a.carried(),"/",a.capacity())

func check_gear(i,old):
	var a=g.inv
	var ar=a.arsenal
	var weapon=ar.lookup[WEAPON[i]]
	var expected=old.worn.duplicate()
	var bag=old.bag_items.duplicate()
	var copies=old.copies.duplicate()
	var chest=old.chest_items.duplicate()
	if i==1:
		var shield=ar.lookup[SHIELD]
		expected.erase("offhand")
		bag.erase(shield)
		copies.erase(shield)
		chest[shield]=1
		ck(a.have(shield)==1 and a.qty(shield)==0 and ar.runes(shield)==[0],"shield stored exactly once with its rune")
		ck(a.carried()==a.capacity() and not g.hero.outfit_data.get("arsenal",{}).has("offhand"),"full bag and no visible second item")
		ck("Nebenhand" in a.preset(0,false),"old invalid preset refused")
	ck(g.s.worn==expected and a.worn(weapon)==1 and a.have(weapon)==1,"same personal weapon")
	ck(ar.runes(weapon)==[1] and a.label(weapon)==["Mondlicht","Weitblick"][i],"name and rune")
	ck(g.s.bag_items==bag and g.s.copies==copies and g.s.chest_items==chest,"no duplicate, gift or loss")
	ck(a.have(ar.lookup[NEW_STARTER[i]])==0 and a.have(a.find("quiver",1))==0,"no new class kit")
	ck(g.s.forge810==old.forge810 and g.s.hw_runes==old.hw_runes and g.s.enchanted==old.enchanted,"forge identity")

func limits():
	# Match the exact four-byte length prefix and the Variant padding.
	g.s._qa_limit=PackedByteArray()
	var extra=LIMIT-4-var_to_bytes(g.s).size()
	g.s._qa_limit.resize(extra-4)
	if not ck(g.save_game() and FileAccess.get_file_as_bytes(g.FILE).size()==LIMIT-4,"largest aligned file below limit"):return
	ck(g.read_slot().get("_qa_limit",PackedByteArray()).size()==extra-4,"read just below limit")
	g.s._qa_limit.resize(extra)
	var previous=FileAccess.get_file_as_bytes(g.FILE)
	var backup=FileAccess.get_file_as_bytes(g.FILE+".bak")
	ck(4+var_to_bytes(g.s).size()==LIMIT and not g.save_game() and "zu groß" in g.latest_save,"reject exactly 8 MiB")
	g.s._qa_limit.resize(extra+4)
	ck(not g.save_game() and not FileAccess.file_exists(g.FILE+".new"),"reject oversize and leave no partial file")
	ck(previous==FileAccess.get_file_as_bytes(g.FILE) and backup==FileAccess.get_file_as_bytes(g.FILE+".bak"),"reject without rotating primary or backup")
	g.s.erase("_qa_limit")
	ck(g.save_game(),"continue normal saving after overflow")

func migrate(i):
	var path="user://heimweg_0811_%d.sav"%(i+1)
	var original=FileAccess.get_file_as_bytes(path)
	var backup=FileAccess.get_file_as_bytes(path+".bak")
	if not ck(not original.is_empty() and not backup.is_empty() and not FileAccess.file_exists(g.FILE),"fresh migration"):return
	var old=g.read_slot()
	if not ck(old.get("name")==HERO[i] and old.build[0]==JOB[i],"selected source"):return
	await start(-1)
	ck(g.started and g.passable(g.a) and g.FILE.ends_with("0813_%d.sav"%(i+1)) and FileAccess.file_exists(g.FILE),"playable and new file")
	for key in SAME:ck(old.has(key) and g.s.get(key)==old[key],"preserve "+key)
	var city=g.s.city_life.duplicate(true)
	ck(city.get("council812",{}).get("v")==1,"initialize council")
	city.erase("council812")
	ck(city==old.city_life,"no retroactive city changes")
	check_gear(i,old)
	if i==1:
		ck("Gildendepot" in g.inv.hand_notice,"migration feedback")
		limits()
	# to_title saves one more time. Give the backup and primary different
	# values so the recovery cannot pass by falling back to the old slot.
	g.s.coins+=7
	ck(g.save_game(),"first post-migration save")
	var prev=FileAccess.get_file_as_bytes(g.FILE)
	g.s.coins+=9
	g.to_title()
	ck(g.read_slot().coins==old.coins+16 and FileAccess.get_file_as_bytes(g.FILE+".bak")==prev,"rotation and current priority")
	var broken=FileAccess.open(g.FILE,FileAccess.WRITE)
	broken.store_32(0)
	broken.close()
	ck(g.read_slot().coins==old.coins+7,"valid new backup outranks old primary")
	await start(-1)
	ck(g.started and g.s.coins==old.coins+7 and g.inv.hand_notice=="","backup loaded without another transfer")
	ck(FileAccess.get_file_as_bytes(g.FILE+".bak")==prev and FileAccess.get_file_as_bytes(g.FILE+".bad").size()==4,"backup retained, corrupt file quarantined")
	check_gear(i,old)
	g.to_title()
	ck(FileAccess.get_file_as_bytes(path)==original and FileAccess.get_file_as_bytes(path+".bak")==backup,"source files unchanged")
	print("Migrated ",HERO[i]," main=",old.worn.weapon," backup=",old.coins+7," shield in depot=",i==1)

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	version=ProjectSettings.get_setting("application/config/version","")
	var code="811" if version=="0.8.11" else "814"
	var project=ProjectSettings.globalize_path("res://").simplify_path().trim_suffix("/")
	if not temp.begins_with("/tmp/heim-test.") or version not in ["0.8.11","0.8.14"] or project!=temp+"/h"+code+"/game" or OS.get_user_data_dir().simplify_path()!=temp+"/NEST84/Heimweg":
		printerr("Run only via qa/migrate811.sh.")
		quit(3)
		return
	if code=="811" and not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	for i in 2:
		g.choose_slot(i+1)
		if code=="811":await create_old(i)
		else:await migrate(i)
	print("MIGRATION_",code," checks=",checks," failures=",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
