extends SceneTree
# Standalone combat regression for 0.3. Never overwrite an existing slot.
var g
var b
var errors=0
var checks=0
var titan
var casts=0

func _initialize():call_deferred("run")
func check(result,what):
	checks+=1
	if not result:
		errors+=1
		printerr("FAIL ",what," ",g.s.build)

func setup_room(n):
	g.transition("d"+str(n))
	b=g.battle

func trigger_test():
	var start=titan.home+Vector2.DOWN*2.
	for i in range(8,16):
		b._restore(titan)
		g.a=start
		g.s.mp=g.maxmp()
		b.auto=false
		b.roll=0.
		b.hurts=0.
		b.cd=0.
		g.s.build=[8,0,i,1]
		titan.recover=7.
		match i:
			8:
				b._warn(titan)
				b.roll=.04
				b._strike(titan)
			9:
				g.units[0].p=g.a+Vector2.LEFT*2.
				g.units[1].p=g.a+Vector2.RIGHT*2.
			10:g.a=titan.home+Vector2.DOWN*10.
			11:titan.hp=roundi(titan.maxhp*.2)
			12:
				titan.turn=1
				b._warn(titan)
			14:
				b.last_position=g.a+Vector2.LEFT*.8
				b.run_length=11.6
			15:b.melee_time=6.985
		b.tick(.07)
		check(b.cd>0. and g.s.mp<g.maxmp(),"Automatic trigger "+str(i))
		b._restore(g.units[0])
		b._restore(g.units[1])

func mechanics():
	b._restore(titan)
	g.a=titan.home+Vector2.DOWN*2.
	g.s.build=[0,0,0,0]
	b.shield=0.
	var before=g.s.hp
	b._warn(titan)
	b._strike(titan)
	check(g.s.hp<before,"Slam hit")
	b._damage(titan,titan.maxhp*.31,g.ICE)
	b._warn(titan)
	check(titan.heavy and titan.stars.size()==4 and titan.wind>0,"Titan wall")
	b.hurts=0.
	before=g.s.hp
	g.a=titan.stars[0]
	b._strike(titan)
	check(g.s.hp<before,"Secondary star hit")
	b.hurts=0.
	b._damage(titan,titan.maxhp*.36,g.ICE)
	b._warn(titan)
	check(titan.heavy and titan.stars.size()==5,"Titan constellation")
	g.a=titan.aim+Vector2.RIGHT*16.
	before=g.s.hp
	b._strike(titan)
	check(before==g.s.hp,"Escaped constellation")
	b._restore(titan)
	for id in [5,10]:
		g.inv.award(id)
		g.inv.equip(id)
	g.a=titan.home+Vector2.DOWN*2.
	b.hits=0
	for i in 8:
		b.blade_cd=0.
		b.attack()
		# Resolve contact without advancing the Titan AI between controlled hits.
		for j in b.jobs.duplicate():
			if j.kind=="melee810":b._advance_swing(j,j.wait)
	check(g.s.tough.get(5,100)==99,"Weapon wear")
	g.s.hp=g.maxhp()
	for i in 3:
		b.hurts=0.
		b._warn(titan)
		b._strike(titan)
	check(g.s.tough.get(10,100)==97,"Armor wear")
	b._restore(titan)
	g.s.hp=1
	b.hurts=0.
	b._warn(titan)
	b._strike(titan)
	check(g.s.hp==g.maxhp() and is_instance_valid(g.theo) and g.theo.visible and g.a==g.indoor.entry,"Theo revives player")

func all_builds():
	var classes={}
	for tab in b.SK:
		check(tab.size()==16,"16 choices per tab")
		for entry in tab:
			classes[entry[1]]=true
	check(classes.size()==64,"Distinct classes")
	var groups={}
	var valid=true
	for i in 65536:
		g.s.build=[i&15,(i>>4)&15,(i>>8)&15,(i>>12)&15]
		groups[b.skill_name()]=true
		valid=valid and b.cost()>0 and b.cost()<=80
	check(valid and groups.size()==256,"Costs and names on all 65536 recipes")
	for shape in 16:
		for element in 16:
			# Rotate the secondary effect so every form and every element pairs with all effects.
			g.s.build=[shape,element,0,(shape+element)%16]
			g.s.mp=g.maxmp()
			g.s.hp=g.maxhp()
			g.a=titan.home+Vector2.DOWN*2.
			b._restore(titan)
			titan.recover=100.
			b.cd=0.
			b.cast()
			check(b.cd>0. and g.s.mp<g.maxmp(),"Cast")
			for k in 93:b.tick(.10)
			check(titan.hp<titan.maxhp,"Active effect")
			check(b.jobs.is_empty(),"Effects resolved")
			casts+=1
		await process_frame
	check(b.spirits.is_empty(),"Temporary summons expire")
	g.s.build=[15,15,15,15]
	b._damage(titan,titan.hp+1,g.GOLD)
	check(g.s.titan==1 and titan.code in g.s.defeated and g.s.rank==0,"Titan victory and voluntary rank")
	g.save_game()
	check(g.inspect_slot(1).build==[15,15,15,15],"Last-index recipe persists")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		printerr("Use a fresh XDG_DATA_HOME below /tmp.")
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.choose_slot(1)
	await g.begin(0)
	# Fixture for later content. The new prologue is exercised by spur.gd and nav.gd.
	g.s.theo_found=true
	g.s.paw_step=3
	g.theo.visible=true
	g.show_screen("")
	g.optsound=false
	g.s.lv=18
	g.s.hp=g.maxhp()
	for n in range(6,11):
		setup_room(n)
		var u=g.units.front()
		check(u.depth==n-5 and u.maxhp>b.FOES[u.id][0],"Scaled enemy on floor "+str(n))
	titan=g.units.back()
	check(titan.id=="titan","Titan spawned")
	trigger_test()
	mechanics()
	await all_builds()
	print("Skills checks ",checks," failures ",errors," casts ",casts)
	g.queue_free()
	await process_frame
	quit(errors)

