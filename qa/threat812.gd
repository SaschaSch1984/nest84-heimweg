extends SceneTree
const T=preload("res://threat812.gd")
const Book=preload("res://bestiary/catalog.gd")
const Hits=preload("res://bestiary/hits.gd")
const FIELD=Vector2(420,-444)
var checks=0
var failures=0
var g
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<=15:printerr("FAIL ",label)
	return ok
func _initialize():call_deferred("run")
func profiles():
	var forms=0
	for j in Book.BUILTINS:
		var id=Book.id(j)
		var m=T.profile(id)
		var grade=clampi(int((m.level-1)/2)+["Normal","Elite","Boss"].find(Book.rank(id)),0,6)
		ck(m.rank==T.RANKS[grade] and m.level==Book.row(id)[3],id+" tier")
		ck(m.hp_pct==2*(m.level-1)+2*grade and m.hit_pct==m.level-1+grade,id+" multipliers")
		for food in Book.Eco.profiles(id):
			var form=Book.Eco.full(id,food)
			forms+=1
			ck(T.profile(form)==m,form+" family")
			ck(T.health(Book.stats(form)[0],m)==roundi(Book.stats(form)[0]*(100.+m.hp_pct)/100.),form+" one rounding")
	ck(forms==448,"all variants")
	ck(T.profile("slime").hp_pct==0 and T.profile("goblin").hit_pct==0,"beginner")
	ck(T.profile("titan").rank=="S" and T.profile("titan").hp_pct==30 and T.profile("titan").hit_pct==15,"Titan")
	ck(T.profile("wolf").level==2 and T.profile("wolf",5).level==7,"deep levels")
	for k in Book.extras:
		var m=T.profile(k)
		if Book.extras[k].has("hp"):ck(m.hp_pct==0,"absolute pack life")
		if Book.extras[k].has("damage"):ck(m.hit_pct==0,"absolute pack damage")
	for k in ["hw001","hw048","hw050"]:
		var m=T.profile(k)
		var counts={}
		var n=0
		for i in 10000:
			var gift=T.pick(m,i,"exemplar",k)
			if gift!="":
				counts[gift]=true
				n+=1
		print(k,"   ",n," / 10000    ",counts.keys())
		var rate={"hw001":0,"hw048":40,"hw050":75}[k]
		ck(absi(n-100*rate)<200 and counts.size()==(0 if rate==0 else 6),k+" distribution")
	ck(T.chance(T.profile("hw001"),{"legendary":true})==100,"legend")
	ck(T.chance(T.profile("hw001"),{"ancient":true})==85,"ancient")
	ck(T.chance(T.profile("hw001"),{"strong":true})==25,"strong")

func combat():
	g.a=FIELD
	var b=g.battle
	b.spawn("hw048",FIELD+Vector2.RIGHT*1.1,"witness")
	var u=g.units.back()
	var m=u.threat812
	var raw=b.combat_stats.hw048
	ck(u.hp==roundi(raw[0]*(1.+m.hp_pct*.01)) and u.hp>raw[0],"actual hp bonus")
	u.move_name="fan"
	u.gift812=""
	var before=g.s.hp
	var hit=roundi(raw[4]*(1.+m.hit_pct*.01)*g.inv.defense()*g.classes.protection(false))
	b._deliver(u)
	ck(before-g.s.hp==hit and hit>roundi(raw[4]*g.inv.defense()*g.classes.protection(false)),"scaled hit actual")
	g.s.hp=before
	u.hp=u.maxhp-80
	u.gift812="Blutdurst"
	b.hurts=0.
	b.roll=1.
	b._deliver(u)
	ck(u.hp==u.maxhp-80 and g.s.hp==before,"no heal on roll")
	b.roll=0.
	b._deliver(u)
	ck(u.hp==u.maxhp-80+roundi(hit*.30),"drain on contact")
	g.s.hp=before
	u.gift812="Panzerhaut"
	u.hp=u.maxhp
	b._damage(u,100,g.GOLD)
	var guarded=u.maxhp-u.hp
	u.hp=u.maxhp
	u.gift812=""
	b._damage(u,100,g.GOLD)
	ck(absi(guarded-roundi((u.maxhp-u.hp)*.8))<=1 and guarded>0,"armour")
	u.gift812="Raserei"
	u.hp=int(.3*u.maxhp)
	b.hurts=0.
	b._deliver(u)
	ck(before-g.s.hp>hit,"enraged hit")
	g.s.hp=before
	u.gift812="Frostherz"
	u.ice=1.
	u.slow=1.
	b._ai(u,.1)
	ck(is_equal_approx(u.ice,.8) and is_equal_approx(u.slow,.8),"thaw")
	u.ice=0.
	u.slow=0.
	u.gift812="Donnerhall"
	u.turn=2
	b._warn(u)
	ck(u.move_name=="ring" and u.warning.visible and u.wind>=1. and not Hits.contains(u,u.p) and Hits.contains(u,u.p+Vector2.RIGHT*3.),"third telegraph and safe core")
	b._cancel(u)
	for power in ["","Windschritt"]:
		b._restore(u)
		g.a=FIELD
		u.p=FIELD+Vector2.RIGHT*8.
		u.anger=true
		u.recover=1.
		u.gift812=power
		var point=u.p
		b._ai(u,.10)
		var moved=point.distance_to(u.p)
		ck(absf(moved-raw[1]*.10*(1.25 if power!="" else 1.))<.01,"pursuit "+power+" "+str(moved))
	ck(g.s.rank==0 and raw==Book.stats("hw048"),"guild rank and shared rows unchanged")

func resume():
	g.s.wild_seed=77021
	g.s.erase("wildlife810")
	g.fauna.init_save()
	var sample=null
	for j in 35:
		g.a=Vector2.from_angle(.32*j)*435.
		if not g.passable(g.a):continue
		g.wild86.scout()
		for u in g.units:
			if u.has("fauna_id") and u.gift812!="":
				sample=[u.fauna_id,u.gift812,u.threat812.duplicate(),u.maxhp]
				break
		if sample!=null:break
	if not ck(sample!=null,"real scout with gift"):return
	print("Scout ",g.a," ",sample)
	ck(g.save_game(),"save encounter")
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	g.wild86.scout()
	var saved=g.fauna.live.get(sample[0])
	if ck(saved!=null,"individual restored"):
		ck(sample[1]==saved.gift812 and sample[2]==saved.threat812 and sample[3]==saved.maxhp,"gift and rank survive save")
	ck(g.fauna.live.size()<=24,"budget")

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
	profiles()
	combat()
	await resume()
	print("THREAT812 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
