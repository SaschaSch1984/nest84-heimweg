extends SceneTree
# Run only through migration816.sh. Both projects use this same external driver.
const NAMES=["Nela","Silas"]
const CASH=[12345,9999]
const CHARTS=["city","valley","land","rose","world"]
const ADDED=["charts816","lease816","economy816","arvenna816"]
var checks:=0
var failures:=0
var g

func _initialize():call_deferred("run")

func ck(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL slot ",g.slot," ",label)
		failures+=1

func start(which):
	await g.begin(which)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	ck(g.started,"entered play")

func stored(path):
	var f=FileAccess.open(path,FileAccess.READ)
	if not f:return {}
	var data=f.get_var(false)
	f.close()
	return data if g.valid_slot(data) else {}

func create(i):
	g.new_name=NAMES[i]
	await start(i)
	ck(g.FILE=="user://heimweg_0813_%d.sav"%(i+1),"real 0.8.15 path")
	ck(not g.s.house,"new player without house")
	g.s.coins=CASH[i]
	if i==0:
		# Use the actual 0.8.15 purchase, then save indoors with a stocked chest.
		g.s.coins+=120
		g.s.done.append(0)
		g.a=g.npcs.haus.p
		g.atlas.house_door()
		g.story.act("a:buy_house")
		g.show_screen("")
		ck(g.room=="haus" and g.s.house and g.inv.home_access(),"0.8.15 house purchase")
		var item=g.inv.provisions
		g.inv.award(item)
		g.inv.transfer(item,"chest_items",true)
		ck(g.s.chest_items.get(item,0)==1,"item deposited")
	ck(g.s.coins==CASH[i],"old balance")
	# Distinguish .bak from primary with a known one-copper difference.
	g.s.coins-=1
	ck(g.save_game(),"old backup seed")
	g.s.coins+=1
	g.to_title()
	var primary=stored(g.FILE)
	var bak=stored(g.FILE+".bak")
	ck(primary.get("coins")==CASH[i] and bak.get("coins")==CASH[i]-1,"distinct old balances")
	for data in [primary,bak]:
		ck(data.get("name")==NAMES[i] and data.get("house")== (i==0),"old identity and key")
		for k in ADDED:ck(not data.has(k),"old format lacks "+k)

func maps(inherited):
	var owned=g.s.charts816.owned
	ck(owned.size()==(CHARTS.size() if inherited else 0),"number of maps")
	for key in CHARTS:
		ck(owned.get(key)==0 if inherited else not owned.has(key),"map "+key)
	for sheet in [0,1,2,4,5]:ck(g.charts.has_sheet(sheet)==inherited,"sheet "+str(sheet))
	ck(g.charts.world_access()==inherited,"world map away from guild desk")

func check_player(i,balance):
	ck(g.s.name==NAMES[i] and g.s.coins==balance,"name and exact copper balance")
	ck(g.s.house==(i==0) and g.room==("haus" if i==0 else ""),"house and location")
	ck(g.atlas.lease.home_access()==(i==0) and g.inv.home_access()==(i==0),"key and chest access")
	ck(g.s.lease816=={"v":1,"home_end":0,"bond":0,"bed_end":0},"no imposed rent or deposit")
	if i==0:ck(g.s.chest_items.get(g.inv.provisions,0)==1,"deposited item preserved exactly once")
	maps(true)

func upgrade(i,backup_only):
	var cash=CASH[i]-(1 if backup_only else 0)
	ck(g.FILE=="user://heimweg_e2_0816_%d.sav"%(i+1) and not FileAccess.file_exists(g.FILE),"fresh target")
	var src=g.read_slot()
	ck(src.get("name")==NAMES[i] and src.get("coins")==cash,"old source priority")
	await start(-1)
	check_player(i,cash)
	var written=stored(g.FILE)
	for key in ADDED:ck(written.get(key,{}).get("v")==1,"saved "+key)
	for key in ["name","coins","house","estate","room","day","done","bag_items","chest_items","worn","build","rank"]:
		ck(src.has(key) and written.get(key)==src[key],"preserved "+key)
	if backup_only:
		g.to_title()
		return
	# Distinct primary and backup, both newer than the two old files.
	g.s.coins+=17
	ck(g.save_game(),"new backup seed")
	g.s.coins+=5
	g.to_title()
	ck(stored(g.FILE+".bak").get("coins")==cash+17,"new backup retained")
	ck(g.read_slot().get("coins")==cash+22,"new primary wins")
	await start(-1)
	check_player(i,cash+22)
	g.to_title()
	var digest=FileAccess.get_sha256(g.FILE+".bak")
	var f=FileAccess.open(g.FILE,FileAccess.WRITE)
	f.store_32(0)
	f.close()
	ck(g.read_slot().get("coins")==cash+22,"new backup wins over old primary")
	await start(-1)
	check_player(i,cash+22)
	ck(FileAccess.get_sha256(g.FILE+".bak")==digest,"good backup not displaced")
	ck(FileAccess.get_file_as_bytes(g.FILE+".bad").size()==4 and stored(g.FILE).get("coins")==cash+22,"damaged file quarantined and recovered")
	g.to_title()

func fresh():
	g.choose_slot(3)
	ck(g.read_slot().is_empty(),"empty third slot")
	g.new_name="Asche"
	for which in [0,-1]:
		await start(which)
		ck(g.s.name=="Asche" and not g.s.house and not g.atlas.lease.home_access(),"new character without key")
		maps(false)
		g.to_title()

func run():
	var mode=OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size()==1 else ""
	var code="815" if mode=="create" else "816"
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	var work=temp.get_base_dir()
	var project=ProjectSettings.globalize_path("res://").simplify_path().trim_suffix("/")
	var version=ProjectSettings.get_setting("application/config/version","")
	if mode not in ["create","upgrade","backup"] or version!=("0.8.15" if code=="815" else "0.8.16") or not work.begins_with("/tmp/heim-test.") or temp!=work+("/backup" if mode=="backup" else "/play") or project!=work+"/h"+code+"/game" or OS.get_user_data_dir().simplify_path()!=temp+"/NEST84/Heimweg":
		printerr("Use qa/migration816.sh with the original 0.8.15 game directory.")
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	if mode=="create" and not g.slots_empty():
		quit(3)
		return
	for i in 2:
		g.choose_slot(i+1)
		if mode=="create":await create(i)
		else:await upgrade(i,mode=="backup")
	if mode=="upgrade":await fresh()
	print("MIGRATION816 ",mode," checks=",checks," failures=",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
