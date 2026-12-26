extends SceneTree
# Exercise house insignia with real gear, actor meshes, inventory saves and storage.
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(condition,label):
	checks+=1
	if not condition:
		failures+=1
		printerr("FAIL ",label)
func all_counts(a):
	var list=[]
	for i in a.ITEMS.size():list.append(a.have(i))
	return list
func cloth(actor):return actor.rig.cape.mesh.surface_get_array_len(0)
func run():
	var path=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not path.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(path+"/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		printerr("Use a fresh XDG_DATA_HOME below /tmp.")
		quit(2)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	var a=g.inv
	var s=g.s
	var cloak=a.find("cloak",6)
	var pack=a.find("pack",7)
	var helm=a.find("head",6)
	var shield=a.find("offhand",6)
	var insignia=[cloak,pack,helm,shield]
	var base=cloth(g.hero)
	var base_stats=a.total.duplicate()
	ck(s.rose==0 and a.variant("cloak")==1 and a.variant("pack")==1,"initial travel clothes")
	for k in ["ally0","ally1","ally2","hero","jorin","lina4","asgard"]:
		var actor=load("res://actors.gd").new()
		root.add_child(actor)
		actor.setup(k)
		actor.pose(.05,true,.3)
		ck(actor.rig.has("trunk"),"ready "+k)
		if k in ["ally1","hero","jorin","lina4"]:ck(cloth(actor)==base,"plain cloak "+k)
		if k=="asgard":ck(cloth(actor)>base,"house cloak")
		actor.queue_free()
	for id in insignia:
		ck(a.have(id)==0,"no insignia at birth "+str(id))
		ck(a.locked(id) and id not in a.recipes(a.ITEMS[id][8]),"locked recipe "+str(id))
		ck(not a.award(id,1,true),"no wild insignia "+str(id))
		ck(a.craft(id)==a.PERMISSION,"no craft "+str(id))
		ck(a.equip(id)==a.PERMISSION,"no equip "+str(id))
		if id!=helm:ck(not a.award(id),"no informal grant "+str(id))
	ck(a.award(helm) and a.equip(helm)==a.PERMISSION,"quest keepsake cannot be worn")
	ck(not a.locked(12) and not a.locked(a.find("pack",6)) and not a.locked(a.provisions+8),"unrelated items are allowed")
	ck(not a.home_access(),"no depot on road")
	g.enter("gilde")
	ck(a.home_access(),"depot at guild")
	a.transfer(helm,"chest_items",true)
	ck(a.have(helm)==1 and a.qty(helm)==0,"stored keepsake")
	a.transfer(helm,"chest_items",false)
	g.leave()
	s.coins=2500
	s.metal=99
	s.trade[0]=10
	s.rose=1
	a.rose_changed()
	ck(a.award(cloak) and a.award(pack),"public mantle and pack granted")
	ck(shield in a.recipes(0),"recipe after friendship")
	g.a=g.npcs[g.inv.work.OUTSIDE[g.inv.work.job(shield)]].p
	a.craft(shield)
	for id in insignia:
		a.equip(id)
		ck(a.worn(id)==1 and not a.locked(id),"wear insignia "+str(id))
	ck(cloth(g.hero)>base and a.capacity()==112 and a.total.magic>base_stats.magic,"insignia present")
	a.preset(0,true)
	for i in range(97):
		a.award(i)
	a.ring(a.ringstart,0)
	a.deposit(a.ringstart+5,7)
	ck(a.carried()>76,"overloaded when pack is lost")
	var owned=all_counts(a)
	var before=s.duplicate(true)
	s.rose=-1
	a.rose_changed()
	ck(all_counts(a)==owned and a.carried()<=a.capacity() and not s.chest_items.is_empty(),"all belongings safe")
	ck(a.worn(a.ringstart)==1,"already worn ring left untouched")
	ck(a.variant("cloak")==1 and a.variant("pack")!=7 and cloth(g.hero)==base,"appearance reverted")
	for id in insignia:ck(not a.worn(id),"stripped "+str(id))
	ck(a.total.attack==base_stats.attack and a.total.magic==base_stats.magic,"old effects stripped")
	var worn=s.worn.duplicate()
	ck(a.preset(0,false)==a.PERMISSION and s.worn==worn,"set refused without partial changes")
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(g.s.rose==-1 and g.s.worn==worn and all_counts(a)==owned,"post-feud save")
	# Pre-patch data can have the ceremonial pieces still equipped as a neutral guest.
	g.s=before.duplicate(true)
	g.s.rose=0
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(g.s.rose==0 and g.s.worn==worn and all_counts(a)==owned,"old neutral save")
	ck(a.preset(0,false)==a.PERMISSION and a.carried()<=a.capacity(),"old preset cannot re-equip")
	# An old friend is entitled to the gift once, even if a different piece was worn.
	g.s=before.duplicate(true)
	g.s.worn.erase("cloak")
	a.subtract(cloak,1)
	ck(a.have(cloak)==0,"simulate old friend without a mantle")
	g.save_game()
	for j in 2:
		g.to_title()
		await g.begin(-1)
		ck(g.s.rose==1 and a.have(cloak)==1 and all_counts(a)==owned,"old friend gift "+str(j))
	print("Insignia checks ",checks," failures ",failures)
	for bank in g.soundbanks:bank.stop()
	for i in 6:await process_frame
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
