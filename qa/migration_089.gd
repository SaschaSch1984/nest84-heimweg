extends SceneTree
# Run twice under the same NEW temporary XDG_DATA_HOME, first with the
# 0.8.9 release pack, then the current project or pack. No imported fixtures.
#   export XDG_DATA_HOME="$(mktemp -d /tmp/heim-migration.XXXXXXXX)"
#   godot --headless --main-pack "$OLD_PACK" --script "$PWD/qa/migration_089.gd"
#   godot --headless --path game --script "$PWD/qa/migration_089.gd"
const NAMES=["Karl","Theo","Asgard"]
const STAGE=[3,5,6]
const DAYS=[1,52,369]
const HOURS=[9.,23.75,8.5]
const KM=[0.,.0625,32.75]
const RIDE=[0,3,6]
const CORE=["name","rank","coins","lv","build","known","metal","domain","zweirad","theo_found","house","paw_step","rose","reputation","day","hour","room","origin","chests","events","defeated","unlocked","worn","rings","bag_items","chest_items","routes86","treasures86","wild_seed","trophies","hw_runes","gear87","disciplines","grimoire","study88","evolution89","hw_stock"]
const ADDED=["forge810","wildlife810","realms811","guild813","arts813","frontier813","rivals813","press813"]
var current=""
var g
var checks=0
var failures=0

func _initialize():call_deferred("run")

func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",current," slot ",g.slot," ",label)
	return ok

func make_profile(idx):
	g.new_name=NAMES[idx]
	await g.begin(idx)
	g.show_screen("")
	g.optsound=false
	var s=g.s
	g.gain(39*(idx+1),0)
	g.codex.grant(539)
	g.study88.toggle(644)
	g.study88.earn(7)
	g.codex.state.favorite[644]=true
	ck(s.gear87.size()>=2,"two legacy pack items")
	for i in 2:
		var id=1576+i
		s.bag_items.append(id)
	s.zweirad.stage=STAGE[idx]
	s.zweirad.tips=2 if idx==0 else 4
	s.zweirad.ride=RIDE[idx]
	s.zweirad.km=KM[idx]
	s.zweirad.signed=idx==2
	s.domain.bike=idx==2
	s.day=DAYS[idx]
	s.hour=HOURS[idx]
	s.worldbook.settled=s.day
	s.worldbook.post.date=s.day
	s.city_life.last=s.day
	# Sync the old pocket clock after preparing a late-game day.
	g.domain.sync()
	s.domain.seed=-1.
	s.rank=idx
	s.coins=[99,10000,2345678][idx]
	s.metal=4*idx
	s.house=idx==2
	s.theo_found=idx>0
	s.paw_step=3 if idx>0 else 0
	if idx==2:
		s.fix=true
		s.dog=true
		g.story.act("friends")
		g.show_screen("")
		ck(s.rose==1 and g.inv.have(g.inv.find("pack",7))==1,"earned insignia")
	g.atlas.rep("mira",idx*9)
	if idx==2:
		s.domain.stage=3
		s.domain.built=[0,2,9]
		s.domain.speed=2
		s.domain.herbs=7
		s.domain.eggs=5
		s.chests=["d1"]
		s.events=["d1"]
		s.defeated=["d1-0","d1-1","d1-2","d1-3","d1-4","d2-0"]
		s.unlocked=2
		g.enter("d2")
	g.save_game()
	g.to_title()
	var saved=g.read_slot()
	ck(saved.get("name")==NAMES[idx] and saved.get("day")==DAYS[idx],"0.8.9 fixture")
	for key in ADDED:ck(not saved.has(key),"unexpected field "+key)

func migrate(idx):
	var path="user://heimweg_089_%d.sav"%(idx+1)
	var next="user://heimweg_e2_0816_%d.sav"%(idx+1)
	if not ck(FileAccess.file_exists(path) and not FileAccess.file_exists(next),"expected clean source"):return
	var original=FileAccess.get_file_as_bytes(path)
	var backup=FileAccess.get_file_as_bytes(path+".bak")
	var before=g.read_slot()
	if not ck(before.get("name")==NAMES[idx] and before.get("day")==DAYS[idx],"slot selection"):return
	await g.begin(-1)
	g.show_screen("")
	g.optsound=false
	if not ck(g.started and g.room==before.room and g.passable(g.a),"playable location"):return
	for key in before.domain:
		if g.s.domain[key]!=before.domain[key]:printerr("Domain changed ",key," from ",before.domain[key]," to ",g.s.domain[key])
	ck(g.s.hw_catalog==2,"material catalog")
	for i in 2:ck(g.inv.arsenal.get_item(1576+i).get("title","")==before.gear87[i].name,"original equipment ID")
	for key in CORE:ck(before.has(key) and g.s.get(key)==before[key],"preserve "+key)
	for key in ADDED:ck(not before.has(key) and g.s.has(key) and g.s[key].v==1,"initialize "+key)
	ck(g.worldbook.d.settled==before.day and g.city.d.last==before.day and g.life86.d.date==before.day,"no retroactive years")
	ck(g.hound.away()==false and g.theo.visible==before.theo_found,"Theo")
	ck(g.moped.state.km==KM[idx] and g.moped.state.stage==STAGE[idx] and g.moped.state.ride==RIDE[idx] and g.moped.stored()==(idx==2),"moped")
	if idx<2:
		g.moped.handle()
		ck(g.moped.riding()==(idx==1) and (idx==1 or g.menu=="moped"),"moped interaction")
		if g.moped.riding():g.moped.handle()
		g.show_screen("")
	else:
		ck(g.atlas.enemies_left()==4 and "starseam" in g.npcs and "stairs" in g.npcs,"new layout, preserved encounters")
		g.leave()
	g.city.gift(2,"QA")
	var supply=g.city.d.stock
	g.s.coins+=11
	g.save_game()
	g.to_title()
	if not ck(FileAccess.file_exists(next),"0.8 file"):return
	await g.begin(-1)
	g.optsound=false
	ck(g.s.name==NAMES[idx] and g.s.coins==before.coins+11 and g.city.d.stock==supply,"reload prefers 0.8")
	for key in ADDED:ck(g.s[key].v==1,"v1 on reload "+key)
	ck(g.room=="" and "karst" in g.npcs and "quell" in g.npcs,"caves on return")
	g.to_title()
	ck(FileAccess.get_file_as_bytes(path)==original and FileAccess.get_file_as_bytes(path+".bak")==backup,"0.8.9 bytes unchanged")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	current=ProjectSettings.get_setting("application/config/version","")
	if not temp.begins_with("/tmp/heim-migration.") or not OS.get_user_data_dir().begins_with(temp+"/") or not (current=="0.8.9" or current=="0.8.16"):
		printerr("Use a dedicated /tmp/heim-migration.* profile and a 0.8.9 or 0.8.x pack.")
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var old=current=="0.8.9"
	if old and not g.slots_empty():
		quit(3)
		return
	for idx in 3:
		g.choose_slot(idx+1)
		var prev=failures
		if old:await make_profile(idx)
		else:await migrate(idx)
		if failures==prev:print("PASS ",current," slot ",idx+1," ",NAMES[idx]," day ",DAYS[idx]," stage ",STAGE[idx])
	print("Migration ",current," checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
