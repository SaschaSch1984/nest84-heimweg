extends SceneTree
# Run only against a disposable Linux user data directory, e.g.
# XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --script ../qa/interiors_qa.gd
# This test drives the normal interaction and combat reward paths. It bypasses
# combat difficulty by delivering lethal damage directly to each dungeon enemy.

var g
var errors:=0
var targets:=0
var floors:=0
var destinations:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,what:String)->bool:
	if not ok:
		errors+=1
		printerr("FAIL ",what)
	return ok

func inspect_room(id:String)->bool:
	if not check(g.room==id,"expected "+id+" got "+g.room):return false
	check(g.indoor.entry==g.a,id+" spawn")
	check(g.smooth_cam>2.65,id+" camera")
	var positions=g.indoor.points.duplicate()
	positions["leave"]=g.indoor.entry
	for i in g.indoor.foes.size():
		positions[str(i)]=g.indoor.foes[i]
	for key in positions:
		var p=positions[key]
		var start=Vector2i(g.indoor.entry)
		var end=Vector2i(p)
		check(g.passable(p) and not g.grid.is_point_solid(end),id+" passable "+key)
		var path=g.grid.get_id_path(start,end)
		check(not path.is_empty(),id+" path "+key)
		var k="mira" if key=="clerk" else key
		if not k.is_valid_int():
			check(k in g.npcs and g.npcs[k].p==p,id+" registered "+k)
		targets+=1
	return true

func visit(key:String,walk:=false)->bool:
	g.show_screen("")
	if not check(key in g.npcs,g.room+" missing "+key):return false
	var p=g.npcs[key].p
	if walk:
		g.walk_to(key)
		var frames:=0
		while not g.route.is_empty() and frames<450:
			g._process(.05)
			frames+=1
		check(g.a.distance_to(p)<2.45,g.room+" auto-walk "+key+" ends "+str(g.a)+" target "+str(p))
	else:
		g.a=p
	g._process(.001)
	if not check(g.near==key,g.room+" nearest "+g.near+" instead of "+key):return false
	g.hud.action("interact")
	destinations+=1
	return true

func choose(id:String)->bool:
	for i in g.story.options.size():
		if g.story.options[i][1]==id:
			g.hud.action("dialog:"+str(i))
			return true
	return check(false,g.room+" dialog lacks "+id+" options "+str(g.story.options))

func houses():
	for exterior in ["gilde","taverne","schmiede","haus","rosen","wagon"]:
		var id="wagen" if exterior=="wagon" else exterior
		if not visit(exterior):return
		var outside=g.origin if exterior!="wagon" else g.a
		if exterior=="wagon" and not choose("a:wagen"):return
		if not inspect_room(id):return
		for k in g.npcs.keys():
			if k=="leave":continue
			visit(k,true)
			check(g.menu!="",id+" no interaction with "+k)
		visit("leave",true)
		if not check(g.room.is_empty(),id+" exit"):return
		check(g.a.is_equal_approx(outside),id+" outside return")
		print("Visited ",id," and returned to ",g.a)
		await process_frame

func dungeon():
	if not visit("dungeon"):return
	var outside=g.a
	if not choose("a:d1"):return
	for floor_no in range(1,11):
		var id="d"+str(floor_no)
		if not inspect_room(id):return
		check(g.units.size()==g.indoor.foes.size(),id+" enemy count")
		if floor_no==5:
			check(g.units.back().id=="dragon",id+" dragon")
		if floor_no==10:
			check(g.units.back().id=="titan",id+" titan")
		for place in ["seal","chest","stairs"]:
			visit(place)
			check(id not in g.s.chests and id not in g.s.events,id+" premature reward")
			for opt in g.story.options:check(not opt[1].begins_with("a:d"),id+" premature stairs")
		g.show_screen("")
		for u in g.units.duplicate():
			if u.id=="titan":
				g.battle._damage(u,roundi(u.maxhp*.37),g.GOLD)
				check(u.turn==1 and u.hp>0,"titan phase 2")
				g.battle._damage(u,roundi(u.maxhp*.36),g.GOLD)
				check(u.turn==2 and u.hp>0,"titan phase 3")
			g.battle._damage(u,999999,g.GOLD)
			check(u.hp==0 and u.code in g.s.defeated,id+" enemy persistence "+u.code)
		check(g.atlas.enemies_left()==0,id+" cleared")
		visit("stairs")
		check(not id in g.s.events,id+" cannot skip seal")
		visit("chest",true)
		check(g.menu=="loot86",id+" chest preview")
		g.hud.action("loot86:all")
		check(id in g.s.chests,id+" treasure")
		var coins=g.s.coins
		visit("chest")
		check(coins==g.s.coins,id+" chest claimed twice")
		visit("seal",true)
		check(id in g.s.events and g.s.unlocked==mini(10,floor_no+1),id+" unlock")
		if floor_no in [3,8]:
			g.save_game()
			await g.begin(-1)
			check(g.room==id and id in g.s.events and id in g.s.chests and g.units.is_empty(),id+" saved and restored")
		visit("stairs",true)
		floors+=1
		print("Cleared ",id," with ",g.s.defeated.size()," defeats")
		if not choose("a:d"+str(floor_no+1) if floor_no<10 else "a:leave"):return
		await process_frame
	check(g.room=="" and g.a.is_equal_approx(outside),"dungeon exit")
	check(g.s.dragon==1 and g.inv.have(5)>0,"dragon reward")
	check(g.s.titan==1 and g.inv.have(g.inv.find("pouch",6))>0,"titan reward")
	if not visit("dungeon") or not choose("a:d10"):return
	check(g.units.is_empty(),"cleared dungeon persists")
	if not visit("leave") or not choose("a:d9"):return
	check(g.room=="d9" and g.units.is_empty(),"upward stairs")
	visit("leave")
	choose("a:leave")
	check(g.room=="" and g.a.is_equal_approx(outside),"upper floor exit")

func homes():
	var original=g.a
	g.s.estate=true
	g.s.crop=3
	g.s.animals=true
	for i in 3:
		var id="hof" if i==0 else "pocket"
		g.s.box_lv=[0,90,100][i]
		g.s.furniture[id]={0:1,1:2,2:3,3:4,4:5,5:6,6:2,7:3}
		g.enter(id)
		if not inspect_room(id):return
		check(g.indoor.squares.size()==8,id+" furniture grid")
		var size=g.indoor.bounds.size.x
		if i>0:check(size>32. if i==2 else size<32.,"item box expansion")
		if i==0:check(g.indoor.chicken.size()>0,"henhouse occupied")
		if i==2:check(g.indoor.floating.size()>0,"pocket island animations")
		for p in g.indoor.squares:
			check(not g.passable(p),id+" solid furniture "+str(p))
			var path=g.grid.get_id_path(Vector2i(g.a),Vector2i(p)+Vector2i(0,2))
			check(not path.is_empty(),id+" furniture path "+str(p))
		for k in g.npcs.keys():
			if k=="leave":continue
			visit(k,true)
			check(g.menu!="",id+" interaction "+k)
		if i==2:
			g.save_game()
			await g.begin(-1)
			check(g.room==id and g.s.furniture[id].size()==8 and g.s.box_lv==100,"home persistence")
		visit("leave",true)
		check(g.room=="" and g.a.is_equal_approx(original),id+" return")
		print("Visited ",id," at box level ",g.s.box_lv)
		await process_frame

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		printerr("Refusing to overwrite game data. Use a disposable XDG_DATA_HOME below /tmp.")
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	if not g.slots_empty():
		printerr("Refusing to overwrite existing slots.")
		quit(2)
		return
	await g.begin(0)
	# Fixture for later content. The new prologue is exercised by spur.gd and nav.gd.
	g.s.theo_found=true
	g.s.paw_step=3
	g.theo.visible=true
	g.s.house=true
	g.optsound=false
	g.show_screen("")
	g.s.welcome=true
	g.create_grid_gate()
	await houses()
	if g.room=="":await dungeon()
	if g.room=="":await homes()
	check(g.s.rank==0,"voluntary guild rank")
	check(floors==10 and targets==158,"expected six houses, ten dungeon floors, farm, storage and pocket dimension")
	print("INTERIORS targets=",targets," interactions=",destinations," floors=",floors," errors=",errors)
	g.queue_free()
	await process_frame
	quit(1 if errors>0 else 0)
