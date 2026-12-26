extends SceneTree
# Bridge-only regression tests. No direct construction of a wildlife module,
# no mock encounters. The two slimes come from the standard wild86 scout.
var g
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<=24:printerr("FAIL ",label)
	return ok

func reload_game():
	ck(g.save_game(),"save")
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false

func pair_test(u,other):
	var f=g.fauna
	var id=u.fauna_id
	var other_id=other.fauna_id
	ck(id!=other_id and f.live[id]==u and f.live[other_id]==other,"individual links")
	var untouched=other.meals.duplicate()
	g.a=u.p+Vector2(2,0)
	g.s.weather=3
	g.polish.apply()
	f.tick(.21)
	ck(f.animals.visual_state(id).wetness==1. and f.animals.visual_state(id).lod<2,"rain near")
	ck(f.nearby().any(func(row):return row.entity_id==id),"field notes")
	ck(u.form in f.animals.journal().seen,"observed in the field")
	g.a=u.p+Vector2(56,0)
	f.tick(.21)
	ck(f.animals.visual_state(id).lod==2,"distance LOD")
	g.a=u.p+Vector2(2,0)
	g.s.weather=0
	g.polish.apply()
	f.tick(.21)
	ck(f.animals.visual_state(id).wetness==0.,"rain ends")
	g.a=u.p
	g.s.hw_stock.iron=5
	var saved=f.animals.export_state()
	g.hud.feeding.open(g.hud)
	g.hud.action("feed:five:iron")
	ck(g.hud.feeding.preview(u).form=="hw001/iron" and u.form=="hw001","preview")
	ck(g.s.hw_stock.iron==5 and f.animals.export_state()==saved,"preview isolated")
	var history=u.meals.duplicate()
	g.saving=true
	ck(not f.feed_iron(u),"blocked save rejects food")
	g.saving=false
	ck(u.meals==history and g.s.hw_stock.iron==5 and f.live[id]==u,"no food committed")
	for i in 5:
		ck(f.feed_iron(u),"real iron %d"%i)
		var form="hw001" if i<4 else "hw001/iron"
		ck(u.form==form and f.animals.describe(id).form==form and u.ob.kind==form,"synchronous form")
		ck(other.meals==untouched and other.form=="hw001","other slime unchanged")
	g.hud.action("back")
	ck(not f.feed_iron(u) and not g.s.hw_stock.has("iron"),"empty stock")
	# nav.gd swaps its combat controller after a load. An existing animal's
	# form can precede the combat controller's lazily-populated form cache.
	for key in ["hw026/moss",u.form]:
		g.battle.combat_stats.erase(key)
		ck(f._stats(key)==f.Book.stats(key) and g.battle.combat_stats.has(key),"cold form lookup "+key)
	ck(f._stats("missing_form").is_empty(),"unknown form ignored")
	ck(g.battle.wild_hurt(u,ceili(u.maxhp*.70)),"injury through fight")
	var hp=u.hp
	ck(hp>0 and f.animals.visual_state(id).broken,"armor broken")
	ck(f.player_down(u,true).is_empty() and not f.animals.describe(id).rival,"rescued")
	ck(f.player_down(u,false).rank==1 and f.power(u)>1.,"rival")
	g.a=Vector2(-300,0)
	await reload_game()
	g.wild86.scout()
	if not ck(id in f.live and other_id in f.live,"same two live identities"):return
	u=f.live[id]
	other=f.live[other_id]
	ck(u.hp==hp and u.form=="hw001/iron" and f.animals.visual_state(id).broken,"injury + form reload")
	ck(f.animals.describe(id).rival and f.power(u)>1.,"rival reload")
	var bread=g.inv.find("food",3)
	if not ck(bread>=0,"food catalog"):return
	g.inv.deposit(bread,5)
	var base=g.inv.freeqty(bread)
	g.a=other.p
	for i in 3:
		if i>0:
			g.s.hour+=6.
			g.wild86.scout()
		var result=f.care(other_id,"offer")
		ck(f.animals.describe(other_id).trust==mini(100,(i+1)*35),"care %d "%i+result)
		f.care(other_id,"offer")
		ck(g.inv.freeqty(bread)==base-i-1,"only one meal debited")
	if not ck(other_id not in f.live and other not in g.units and f.animals.describe(other_id).tamed,"taming detaches unit"):return
	g.a=Vector2.ZERO
	f.follow(other_id)
	f.tick(.21)
	ck(f.follower==other_id and f.buddy.get("id","")==other_id,"tamed follows")
	await reload_game()
	f.tick(.21)
	ck(f.follower==other_id and f.buddy.get("id","")==other_id,"follower reload")
	f.follow("")
	ck(f.buddy.is_empty() and f.follower=="","wait")

func nera_test():
	var f=g.fauna
	# Existing story companion and Theo occupy their own slots.
	g.s.theo_found=true
	g.lives.drake_friend()
	g.s.dragon_follow=true
	var story=g.lives.path(1).duplicate(true)
	g.enter("karst")
	ck(f.live.is_empty() and f.buddy.is_empty(),"dungeon protected")
	for step in [["find",0],["warm",0],["practice",1],["echo",1],["adopt",0]]:
		g.s.day+=step[1]
		var result=f.story("nera",step[0])
		ck(not result.begins_with("Diese") and not result.begins_with("Suche") and not result.begins_with("Komm"),"Nera "+step[0]+" "+result)
	var nera=f.animals.companions().filter(func(a):return f.animals.describe(a.entity_id).story=="nera")
	if not ck(nera.size()==1,"unique Nera"):return
	var id=nera[0].entity_id
	g.leave()
	g.a=Vector2(0,40)
	var old_flag=g.s.theo_found
	var old_funkel=var_to_bytes(g.s.get("hatchling"))
	f.follow(id)
	f.tick(.21)
	ck(f.follower==id and f.buddy.get("id","")==id,"Nera follows")
	ck(g.theo.visible and g.company.followers.filter(func(p):return p.id==3).size()==1,"Theo, existing hatchling and Nera together")
	ck(old_flag==g.s.theo_found and old_funkel==var_to_bytes(g.s.get("hatchling")),"independent follower")
	for i in 3:
		g.s.day+=1
		f.care(id,"raise")
		f.care(id,"raise")
		ck(f.animals.describe(id).raised==i+1,"one growth per day")
	await reload_game()
	f.tick(.21)
	ck(g.theo.visible and g.s.dragon_follow and g.company.followers.filter(func(p):return p.id==3).size()==1 and g.lives.path(1)==story,"Theo and Funkel persist through Nera reload")
	ck(f.follower==id and f.animals.describe(id).grown and not f.buddy.is_empty(),"mature + follower reload")
	f.follow("")

func sweep():
	var peak=0
	var fed=false
	for j in 90:
		g.a=Vector2.from_angle(.049*j)*656.
		g.wild86.scout()
		if not fed:
			for u in g.fauna.live.values():
				if u.get("forage","")=="" or u.p.distance_to(g.a)>63.:continue
				u.feed_cd=0.
				break
		g.fauna.tick(.21)
		for u in g.fauna.live.values():
			if u.get("feed_cd",-1.)==32. and u.meals.back()!="":fed=true
		var n=g.units.filter(func(u):return u.has("pack86")).size()
		if n==24 and peak<24:
			for frame in 24:
				for unit in g.units:g.battle._ai(unit,.05)
				g.fauna.tick(.05)
				ck(g.fauna.live.size()<=24,"integrated frame at full occupancy")
		peak=maxi(peak,n)
		ck(g.fauna.live.size()<=n and n<=24,"budget")
		for u in g.fauna.live.values():
			ck(u in g.units and not g.wild86.safe(u.p) and u.code=="","safe")
		if j%5==0:await process_frame
	ck(fed,"confirmed local foraging")
	ck(peak==24,"reached the real 24-slot cap")
	print("Observed dynamic peak=",peak)
	g.fauna.clear()
	ck(g.fauna.live.is_empty() and g.fauna.views._links.is_empty(),"clear")
	var unknown={"v":99,"future":"kept"}
	g.s.wildlife810=unknown
	g.fauna.init_save()
	g.fauna.sync_save()
	ck(not g.fauna.enabled and g.s.wildlife810==unknown,"future schema untouched")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	g.s.wild_seed=77021
	g.s.erase("wildlife810")
	g.fauna.init_save()
	g.a=Vector2(-300,0)
	g.wild86.scout()
	var pair=g.units.filter(func(u):return u.has("fauna_id") and u.id=="hw001" and u.form=="hw001" and u.biome=="schlund" and u.meals.back()!="iron")
	if ck(pair.size()>=2,"two natural slimes"):await pair_test(pair[0],pair[1])
	await nera_test()
	await sweep()
	print("Integrated wildlife checks=",checks," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
