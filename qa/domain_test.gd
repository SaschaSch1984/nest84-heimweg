extends SceneTree
# Drive the actual build, production, time, travel and dialogue actions.
# A disposable profile is mandatory. Supply currency for later upgrades.
var g
var m
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(value,text):
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL ",text)
func step(cmd):
	if cmd.begins_with("smith:") or cmd.begins_with("sell:"):
		var place=7 if cmd.begins_with("sell:") else [1,4,3,1,5,5,8][int(cmd.get_slice(":",1))]
		if "dom"+str(place) in g.npcs:g.a=g.npcs["dom"+str(place)].p
	m.act("domain:"+cmd)
func actions():
	var d=m.d
	var s=g.s
	ck(d.stage==-1 and s.box_lv==0 and not s.house,"independent start")
	g.hud.action("domain")
	ck(g.menu=="domain","opens from UI")
	g.hud.action("domain:enter")
	ck(m.in_realm() and s.box_lv==1 and d.stage==0 and not s.house,"free chamber")
	ck("domstar" in g.npcs and "leave" in g.npcs,"core and exit")
	step("build:1")
	ck(d.built.is_empty(),"no workshop in chamber")
	s.coins=36
	step("expand")
	ck(d.stage==1 and d.built==[0] and m.crop()==1 and s.coins==28,"orchard")
	ck(is_instance_valid(g.indoor.sprouts),"seed geometry")
	step("expand")
	ck(d.stage==1,"field condition")
	step("rate:12")
	ck(d.speed==2,"rate limit")
	step("build:2")
	ck(m.present(2) and g.indoor.chicken.size()==4,"hens")
	var before=m._hours()
	step("wait:24")
	ck(m.crop()==2 and d.eggs==2 and absf(m._hours()-before-12.)<.001,"local day")
	step("wait:24")
	step("crop")
	step("eggs")
	ck(m.crop()==0 and s.harvest==8 and d.herbs==4 and d.harvests==1 and g.indoor.sprouts==null,"first harvest")
	ck(d.eggs==0 and s.eggs==4,"collect eggs")
	step("expand")
	ck(d.stage==1,"insufficient resources")
	s.coins=2500
	s.metal=99
	step("expand")
	ck(d.stage==2 and d.speed==4 and g.indoor.water_material!=null,"lake")
	step("expand")
	ck(d.stage==2,"two wishes required")
	for i in [1,3,4,5,6,7]:
		step("build:"+str(i))
		ck(m.present(i) and "dom"+str(i) in g.npcs,"site "+str(i))
		await process_frame
	step("fish")
	step("fish")
	ck(d.fish==2,"daily catch")
	step("give:0")
	var gold=s.coins
	step("give:0")
	ck(s.coins==gold and d.thanks==[0],"once per wish")
	step("give:1")
	step("expand")
	ck(d.stage==3 and d.speed==8,"village")
	for i in [8,9]:
		step("build:"+str(i))
		ck(m.present(i),"city plot "+str(i))
		await process_frame
	ck(m.barracks(),"barracks")
	step("give:2")
	step("give:3")
	step("expand")
	ck(d.stage==4 and d.speed==12 and "domthrone" in g.npcs,"castle")
	ck(d.built.size()==10,"ten places")
	var pots=s.pots
	step("smith:1")
	ck(s.pots==pots+1 and d.herbs==2,"alchemy")
	s.hp=5
	step("smith:2")
	ck(s.hp==g.maxhp() and d.fish==1,"kitchen")
	s.tough[s.worn.weapon]=60
	step("smith:0")
	ck(s.tough[s.worn.weapon]==100,"smith")
	gold=s.coins
	step("sell:0")
	ck(s.coins>gold and s.harvest==0,"sell")
	step("sell:4")
	ck(s.coins==gold+3,"buy")
	step("park:0")
	ck(not d.bike,"bike gated")
	g.moped.state.stage=5
	step("park:0")
	ck(d.bike and g.moped.stored() and is_instance_valid(g.moped.parked),"bike parked")
	s.carriage=true
	step("park:1")
	ck(d.cart and not s.carriage,"carriage parked")
	gold=s.coins
	g.company.act("p:car")
	ck(s.coins==gold and not s.carriage,"no second carriage")
	step("build:9")
	ck(m.present(9),"fold blocked when occupied")
	step("build:8")
	ck(not m.barracks() and not "dom8" in g.npcs,"barracks stored")
	step("build:8")
	ck(m.barracks() and "dom8" in g.npcs and s.coins==gold,"restore")
	step("build:2")
	before=d.eggs
	step("wait:24")
	ck(d.eggs==before,"no eggs while folded")
	step("build:2")
	step("rate:1")
	before=m._hours()
	step("bed")
	ck(absf(m._hours()-before-8.)<.001,"independent pace")
	step("rate:12")
func check_paths():
	g.show_screen("")
	for k in g.npcs:
		var p=g.npcs[k].p
		var path=g.grid.get_id_path(Vector2i(g.indoor.entry),Vector2i(p.round()))
		ck(g.passable(p) and not path.is_empty(),"path "+k)
		if k.begins_with("dom"):
			g.a=p
			g.near=k
			g.interact()
			ck(g.menu=="dialog" or g.menu=="domain","meet "+k)
			if k=="dom0":
				g.story.act("domain:visit:0")
				ck(m.tab==2 and g.menu=="domain","dialog action")
			g.show_screen("")
	g.a=g.indoor.entry
	g.clockwork.apply()
	g._process(.05)
	step("walk:-1")
	for i in 650:
		if g.route.is_empty():break
		g._process(.05)
	ck(g.a.distance_to(g.npcs.domthrone.p)<2.45,"walk through gate to throne")
	step("crop")
	step("wait:48")
	ck(m.crop()==3,"fresh sprouts")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.inspect_slot(1).is_empty():
		quit(3)
		return
	await g.begin(1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	g.saving=true
	m=g.domain
	var original=g.a
	await actions()
	check_paths()
	g.saving=false
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(m.d.stage==4 and m.d.bike and m.d.cart and m.d.built.size()==10 and m.d.thanks.size()==4,"persistence")
	ck(m.estate() and m.crop()==3 and "domthrone" in g.npcs,"reloaded terrain")
	step("park:0")
	step("park:1")
	ck(not g.moped.stored() and g.s.carriage,"vehicle retrieval")
	step("exit")
	ck(g.room=="" and g.a.distance_to(original)<1. and g.s.rank==0,"return to original spot")
	print("Domain checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
