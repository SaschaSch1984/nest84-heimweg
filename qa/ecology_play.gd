extends SceneTree
# Integration on a disposable profile only. Includes real UI and live transitions.
const B=preload("res://bestiary/catalog.gd")
var g
var h
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<=22:printerr("FAIL ",label)
func press(key,shift=false):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=key
	e.shift_pressed=shift
	h._input(e)
func member(id):
	for u in g.units:
		if u.get("form","")==id and u.hp>0:return u
	return {}
func controls():
	return h.hot.map(func(p):return p[1])
func cave():
	g.enter("karst")
	var u=member("hw001")
	ck(g.units.size()==3 and not member("hw001/iron").is_empty() and not u.is_empty(),"young and adult in Windkluft")
	if u.is_empty():return
	g.a=u.p
	press(KEY_F12,true)
	await process_frame
	await process_frame
	ck(g.menu=="feeding" and "feed:one:iron" in controls() and "feed:five:" in controls(),"feeding HUD")
	var before=g.s.metal
	g.s.hw_stock.iron=5
	var saved=g.s.cave_meals.duplicate(true)
	var journal=g.fauna.animals.export_state()
	h.action("feed:five:iron")
	ck(h.feeding.preview(u).form=="hw001/iron" and u.form=="hw001" and u.meals.count("iron")==0,"free preview is local")
	ck(saved==g.s.cave_meals and journal==g.fauna.animals.export_state() and g.s.hw_stock.iron==5,"preview has no ledger")
	for j in 4:h.action("feed:iron")
	ck(u.form=="hw001" and u.meals.count("iron")==4,"not before fifth")
	var slot=u.code
	h.action("back")
	g.save_game()
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	h=g.hud
	u=member("hw001")
	if u.is_empty():
		ck(false,"missing on reload")
		return
	ck(g.room=="karst" and slot==u.code and u.meals.count("iron")==4,"four meals restored")
	g.a=u.p
	g.show_screen("")
	u.hp=20
	g.battle._warn(u)
	ck(u.wind>0 and u.warning.visible,"primed")
	press(KEY_F12,true)
	h.action("feed:iron")
	ck(u.form=="hw001/iron" and u.species[0]=="Eisenschleim" and u.ob.kind=="hw001/iron","live transformation")
	ck(u.wind==0 and not u.warning.visible and g.s.metal==before and g.s.hw_stock.get("iron",0)==0,"no stale attack and exact iron deduction")
	ck(u.maxhp==g.battle.Threat.health(B.stats(u.form)[0],g.battle.Threat.profile(u.form)) and absf(float(u.hp)/u.maxhp-20./39.)<.02,"health fraction preserved")
	h.action("feed:book")
	ck(g.menu=="fauna" and h.fauna.selected=="hw001/iron","feeding to 3D")
	press(KEY_UP)
	ck(h.fauna.selected=="hw001","form previous")
	press(KEY_DOWN)
	ck(h.fauna.selected=="hw001/iron","form next")
	h.action("feeding")
	h.action("feed:one:honey")
	ck(h.feeding.preview(u).form=="hw001" and u.form=="hw001/iron","mixed breaks iron in preview")
	h.action("feed:five:honey")
	ck(h.feeding.preview(u).form=="hw001" and u.form=="hw001/iron","wrong habitat")
	h.action("feed:five:crystal")
	ck(h.feeding.preview(u).form=="hw001/crystal" and u.form=="hw001/iron","a different valid form")
	h.action("feed:five:")
	h.action("back")
	u.anger=false
	for i in 5:g.wild86.feed(u,"")
	ck(u.form=="hw001","natural mixed meals reset live animal")
	for i in 5:g.wild86.tick(33.)
	ck(u.form=="hw001/iron","automatic foraging")
	g.battle._damage(u,999999,g.GOLD)
	ck(g.s.trophies.get("hw001")==1 and g.s.trophies.get("hw001/iron")==1,"dual credit")
	ck(g.read_slot().trophies.get("hw001/iron")==1,"saved")
	g.leave()
	g.enter("karst")
	ck(g.units.size()==2 and not g.units.any(func(e):return e.code==slot),"no respawn")
	g.leave()
	g.enter("quell")
	ck(not member("hw004/tide").is_empty(),"second cave")
	g.leave()
func field():
	var eligible={}
	for area in B.SECTORS:
		for group in ["Normal","Elite","Boss"]:
			for candidate in B.migrants(area,group,10):
				for branch in B.Eco.local(candidate,area):
					eligible[B.Eco.full(candidate,branch)]=true
	ck(eligible.size()==448,"all 448 forms possible in the open world")

	for j in 90:
		g.a=Vector2.from_angle(2.4*j)*705.
		g.wild86.scout()
		for u in g.units:
			if not u.has("pack86") or not u.has("meals"):continue
			ck(u.form==B.Eco.resolve(u.id,u.biome,u.meals),"natural "+u.form)
			var local=B.Eco.local(u.id,u.biome)
			if local.is_empty():continue
			var key=local.front()
			for i in 5:g.wild86.feed(u,key)
			ck(u.form==B.Eco.full(u.id,key) and g.s.wild_meals.get(u.pack86)==u.meals,"same watch")
		if j%10==0:await process_frame
	g.a=Vector2(420,-444)
	g.yaw=0.
	var count=0
	for j in 100:
		var parent=B.id(j)
		for food in B.Eco.profiles(parent):
			var id=B.Eco.full(parent,food)
			g.wild86.lure(id)
			var u=g.units.back()
			if not ck_spawn(u,parent,id):return
			g.battle._warn(u)
			ck(u.move_name==B.row(id)[4] and u.warning.visible and u.wind>0.,"warning "+id)
			g.battle._cancel(u)
			count+=1
			if count%12==0:await process_frame
	ck(count==448,"every subtype lured")
func ck_spawn(u,parent,id):
	var valid=u.has("lured") and u.id==parent and u.get("form","")==id and u.ob.kind==id and u.hp==g.battle.Threat.health(B.stats(id)[0],g.battle.Threat.profile(id)) and u.species==B.row(id)
	ck(valid,"spawn "+id)
	return valid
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
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	h=g.hud
	await cave()
	await field()
	print("Ecology play checks=",checks," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
