extends SceneTree
# Only run via profil813.sh with two private copies of the game.
const SAME=["name","schema","build","rank","lv","coins","pots","xp","kill","day","hour",
	"wild_seed","room","worn","bag_items","chest_items","forge810","tough","gear87","hw_runes",
	"hw_front","gearsets","theo_found","rivals813","press813","guild813","frontier813","arts813"]
var g
var checks=0
var failures=0

func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		printerr("FAIL ",label)
		failures+=1
	return ok

func start(which):
	await g.begin(which)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false

func create_source():
	g.new_name="Sonnenfarn"
	await start(2)
	g.s.coins=10040
	var pots=g.s.pots
	var child=g.guild813.CHILD
	g.enter("gilde")
	g.a=g.npcs[child].p
	g.dispatch(child)
	g.hud.action("guild813:band")
	g.hud.action("guild813:teach")
	ck(g.guild813.d.paid==g.s.day and g.s.coins==10000 and g.s.pots==pots-1,"Solenne and tuition")
	g.show_screen("")
	g.leave()
	g.a=g.npcs.front813_3.p
	g.dispatch("front813_3")
	g.hud.action("front813:work:3")
	ck(g.frontier813.d.sites[3].power==1 and g.frontier813.d.sites[3].work==g.s.day,"sabotage at Eichenfurt")
	g.show_screen("")
	# Select the normal watch with two Tauschleime, then use ordinary damage
	# and the escape branch, never a planted enemy or a defeat event.
	g.s.wild_seed=77021
	g.s.erase("wildlife810")
	g.fauna.init_save()
	g.rivals813.init_save()
	g.a=Vector2(-300,0)
	g.wild86.scout()
	var examples=g.fauna.live.values().filter(func(u):return u.id=="hw001" and u.form=="hw001" and u.biome=="schlund")
	if not ck(examples.size()>=2,"natural encounter"):return
	var u=examples.front()
	var id=u.fauna_id
	g.a=u.p+Vector2.RIGHT*.48
	if not ck(g.arts813.observe() and g.arts813.mark(u) in g.arts813.d.studied and g.arts813.current(g.arts813.affinity(u))>0,"field study equipped"):return
	g.a=u.p+Vector2.RIGHT*1.35
	g.battle._damage(u,roundi(u.maxhp*.74),g.GOLD,1)
	var m=g.rivals813
	m.tick(.25)
	ck(g.fauna.evade(u) and not m.book.records.has(id),"fleeing before escape")
	g.a=u.p+Vector2.RIGHT*6.
	m.tick(1.)
	if not ck(m.book.records.has(id) and g.fauna.animals.describe(id).rival,"individual escaped"):return
	m.selected=id
	g.press813.open(1)
	g.hud.action("riv813:hunt")
	g.show_screen("")
	ck(m.book.records[id].bounty>0 and m.book.records[id].last_style==1,"contract and remembered fire")
	ck(g.s.coins==10000 and g.s.kill==0 and g.save_game(),"write old backup candidate")
	# Deliberately distinguish the two legitimate files without changing gameplay data.
	g.s.coins+=7
	ck(g.save_game() and g.read_slot().coins==10007,"write old primary")
	ck(FileAccess.file_exists(g.FILE+".bak"),"old backup exists")

func scar(id):
	if not ck(g.fauna.live.has(id),"individual is present"):return []
	var u=g.fauna.live[id]
	var hp=u.hp
	var record=g.fauna.animals.export_state()
	var pos=g.a
	g.a=u.p+Vector2(3,0)
	g.fauna._weather()
	u.ob.pose(.075,false,0.)
	g.fauna.views.pose(u,.075)
	g.a=pos
	ck(u.hp==hp and g.fauna.animals.export_state()==record,"visual pose is read only")
	var nodes=u.ob.find_children("RivalKerbe813","MeshInstance3D",true,false)
	if not ck(nodes.size()==1 and nodes[0].visible,"one local notch enabled"):return []
	var material=nodes[0].material_override
	ck(material.get_shader_parameter("rank")==record.animals[id].rival_rank,"notch shows correct rank")
	var result=[]
	for k in ["sign_x","rank","anchor","bounds","plated"]:result.append(material.get_shader_parameter(k))
	return result

func confirm(original,id):
	ck(g.started and g.s.name=="Sonnenfarn","restored character")
	if original.has("chapter814"):
		ck(g.s.chapter814==original.chapter814,"chapter clocks")
		ck(g.s.realms811==original.realms811,"letter archive and council")
	for k in SAME:
		ck(original.has(k) and original[k]==g.s.get(k),"unchanged "+k)
	ck(g.fauna.animals.export_state().animals.get(id)==original.wildlife810.animals[id],"injury and identity")
	if not ck(id in g.fauna.live,"same individual"):return
	var u=g.fauna.live[id]
	ck(g.arts813.analysis()>0 and g.arts813.mark(u) in g.arts813.d.studied and not g.arts813.observe(),"study and cooldown persist")
	ck(is_equal_approx(g.rivals813.incoming(u,1),1.),"loading did not cause an early counter")
	ck(g.inv.qty(g.s.worn.weapon)==1 and g.s.worn.has("quiver"),"no duplicate class equipment")

func import_copy():
	g.choose_slot(1)
	var primary=g.read_slot()
	var backup=g.inspect_slot(2)
	if not ck(primary.get("coins")==10007 and backup.get("coins")==10000,"source priority including old backup"):return
	var id=primary.rivals813.records.keys().front()
	ck(backup.rivals813.records.has(id),"backup has the same rival")
	var old="user://heimweg_0813_1.sav"
	var original=FileAccess.get_file_as_bytes(old)
	await start(-1)
	ck(original.size()>16 and FileAccess.get_file_as_bytes(old)==original and g.FILE!=old and FileAccess.file_exists(g.FILE),"old primary intact and separate new save")
	g.wild86.scout()
	confirm(primary,id)
	var first=scar(id)
	g.to_title()
	await process_frame
	await start(-1)
	g.wild86.scout()
	confirm(primary,id)
	ck(not first.is_empty() and first==scar(id),"same notch after integrated save and reload")
	g.to_title()
	await process_frame
	g.choose_slot(2)
	old="user://heimweg_0813_2.sav"
	var previous=FileAccess.get_file_as_bytes(old+".bak")
	await start(-1)
	g.wild86.scout()
	confirm(backup,id)
	ck(previous.size()>16 and FileAccess.get_file_as_bytes(old+".bak")==previous and FileAccess.get_file_as_string(old)=="oops" and g.FILE!=old and g.read_slot().coins==10000,"damaged legacy slot and original fallback unchanged, recovery written to new slot")
	ck(first==scar(id),"same notch after recovery")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	var args=OS.get_cmdline_user_args()
	var project=ProjectSettings.globalize_path("res://").simplify_path().trim_suffix("/")
	if args.size()!=1 or args[0] not in ["vorab","integriert"] or not temp.begins_with("/tmp/heim-test.") or temp.get_file()!=args[0] or project!=temp+"/game" or OS.get_user_data_dir().simplify_path()!=temp+"/NEST84/Heimweg" or ProjectSettings.get_setting("application/config/version","") not in (["0.8.13","0.8.14"] if args[0]=="vorab" else ["0.8.16"]):
		printerr("Run only via qa/profil813.sh.")
		quit(3)
		return
	var before=args[0]=="vorab"
	if before==FileAccess.file_exists("res://stadtzeichen815.gd") or (before and not DirAccess.get_files_at("user://").is_empty()):
		quit(3)
		return
	seed(10471)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	if before:await create_source()
	else:await import_copy()
	print("PROFILE813 ",args[0]," checks=",checks," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
