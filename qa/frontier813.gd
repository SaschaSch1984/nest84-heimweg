extends SceneTree
var g
var checks=0
var failed=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
	return ok
func shot(label):
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()=="headless" or OS.get_environment("SHOTS")=="":return
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(OS.get_environment("SHOTS")+"/"+label+".png")==OK,"screenshot")
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	var f=g.frontier813
	var unit_count=g.units.size()
	if DisplayServer.get_name()!="headless":
		var prev=g.a
		g.a=f.P[3]+Vector2(.6,6.)
		g.hero.position=g.v3(g.a)
		g.hero.rotation.y=0.
		g.yaw=.04
		g.elev=.15
		g.zoom=7.1
		g.update_cam(.1,true)
		g.msgtime=0.
		f.tick(.5)
		g.hud.photo=true
		await shot("Frontier813-Lager")
		f.d.sites[3].power=4
		f.tick(.5)
		await shot("Frontier813-Festung-Pruefszene")
		f.d.sites[3].power=3
		g.hud.photo=false
		f.interact(f.IDS[3])
		await shot("Frontier813-Wildnis")
		g.show_screen("")
		g.a=prev
	for i in f.P.size():
		var p=f.P[i]
		var key=f.IDS[i]
		ck(g.passable(p) and not g.wild86.safe(p) and not g.wild86.FIELD.has_point(p),"site outside safety boundaries "+key)
		if not ck(key in g.npcs and g.npcs[key].get("road811",false),"neutral "+key):continue
		f.act("front813:pick:"+str(i))
		f.act("front813:walk:"+str(i))
		ck(g.track==key and not g.route.is_empty(),"walkable "+key)
		g.route.clear()
		g.a=g.npcs[key].p
		f.tick(.5)
		ck(f.nodes.has(i) and f.nodes[i].get_child_count()==1,"single merged mesh "+key)
	ck(g.units.size()==unit_count,"no spawns")
	ck(not f.interact("unknown"),"unrelated interact")
	var site=f.d.sites[3]
	f.act("front813:pick:3")
	f.act("front813:work:3")
	ck(site.power==3 and f.blockade(3),"remote sabotage rejected")
	g.a=g.npcs[f.IDS[3]].p
	ck(f.interact(f.IDS[3]) and f.selected==3,"local interaction")
	f.act("front813:work:3")
	ck(site.power==1 and not f.blockade(3),"road reopened")
	f.act("front813:work:3")
	ck(site.power==1,"one action daily")
	var state=f.d.duplicate(true)
	ck(g.save_game(),"save")
	await g.begin(-1)
	g.show_screen("")
	ck(f.d==state,"save and reload")
	site=f.d.sites[3]
	f.defeat({"id":"hw052","p":f.P[3]})
	f.defeat({"id":"hw052","p":f.P[3],"pack86":"test","lured":true})
	ck(site.power==1,"lures / non-wild events ignored")
	f.defeat({"id":"hw052","p":f.P[3],"pack86":"test"})
	ck(site.power==0 and site.peace==4,"credit favours region")
	var where=f.clan(1,f.P[1],"Marn",false)
	ck(where==f.TITLES[1] and f.d.sites[1].leader=="Marn","rival takes camp")
	ck(f.clan(1,f.P[1],"Marn",true)==where and f.d.sites[1].peace==4,"peace disbands")
	ck(f.clan(1,f.P[1],"Marn",true)=="","peace only once")
	g.fauna.live["fixture"]={"id":"dragon","p":f.P[0],"hp":1,"pack86":"wild","lured":true}
	f.tick(.5)
	ck(f.d.sites[0].power>0,"test creature ignored")
	g.fauna.live.fixture.lured=false
	f.tick(.5)
	ck(f.d.sites[0].power==0 and f.d.sites[0].peace==4,"real spawn logic for dragon")
	g.fauna.live.erase("fixture")
	g.s.wild_seed=171588
	var wolves=f.d.wolves
	var growth=false
	var migrated=false
	var occupied=false
	for day in range(2,79):
		g.s.day=day
		if day==7:g.guild813.d.heroes[0].jobs=3
		f.dawn(day)
		if day==7:ck(g.guild813.d.last_hunt==7,"patrol clears strongest camp")
		state=f.d.duplicate(true)
		f.dawn(day)
		ck(f.d==state,"once daily "+str(day))
		if day<=4:ck(site.power==0,"protected after liberation")
		migrated=migrated or wolves!=f.d.wolves
		occupied=occupied or f.d.sites[2].power>0
		for s in f.d.sites:
			growth=growth or s.power==4
			ck(s.power in range(5),"bounded power")
	g.a=f.P[0]
	f.tick(.5)
	ck(growth and migrated and occupied,"fort, migration, reoccupation")
	ck(var_to_bytes(f.d).size()<5000,"bounded save")
	for s in f.d.sites:
		s.power=4
		s.peace=0
	g.city.d.stock=12
	g.s.day=84
	f.dawn(84)
	ck(g.city.d.stock==10 and g.guild813.d.last_hunt==84,"patrol opens one of three barricades before convoy costs")
	var backup=f.d.duplicate(true)
	g.a=g.npcs[f.IDS[0]].p
	f.act("front813:pick:0")
	var before=g.city.d.stock
	g.saving=true
	f.act("front813:work:0")
	g.saving=false
	ck(f.d==backup and g.city.d.stock==before,"failed save does not claim an action")
	var future={"v":2,"next":"future schema"}
	g.s.frontier813=future.duplicate(true)
	f.init_save()
	f.dawn(79)
	f.act("front813:work:0")
	ck(g.s.frontier813==future and f.unsupported,"foreign schema unchanged")
	g.s.erase("frontier813")
	f.init_save()
	ck(g.s.frontier813.v==1 and f.d.last==g.s.day,"old save default migration")
	print("FRONTIER813 ",checks," checks, ",failed," failed.")
	quit(1 if failed>0 else 0)
