extends SceneTree
# Main-branch integration. The full model/diet matrix is in ecology_catalog.gd.
const B=preload("res://bestiary/catalog.gd")
const Eco=preload("res://ecology/diet.gd")
const Pack=preload("res://packs87.gd")
var g
var failures:=0
var checks:=0
func _initialize():call_deferred("run")
func ck(condition,label):
	checks+=1
	if not condition:
		if failures<18:printerr("FAIL ",label)
		failures+=1
	return condition

func check_pools():
	var w=g.wild86
	var destinations={}
	var loaded_forms={}
	var found_slime=false
	var encountered={}
	for n in 9:
		var at=Vector2.from_angle(PI*n/4.)*718. if n!=8 else Vector2(30,-123)
		var z=w.region(at)
		var habitat=B.habitat(at)
		var group=w.pools(at)
		var choices=group.dragon+group.slime+group.Normal+group.Elite+group.Boss
		for k in group.migrants:
			for parent in group.migrants[k]:
				ck(B._built_in(parent) and Pack.family(parent)==("slime" if k=="slime" else "other"),"eligible migrant "+parent)
				if k!="slime":ck(B.rank(parent)==k,"migrant rank "+parent)
			choices.append_array(group.migrants[k])
		for parent in choices:
			if not B._built_in(parent):continue
			for food in Eco.local(parent,habitat):
				var key=Eco.full(parent,food)
				destinations[key]=true
				ck(Pack.family(key)==Pack.family(parent),"form stays in family "+key)
		var old=g.packs87.rules[z]
		for pct in [0,100]:
			g.packs87.rules[z]={"dragon":pct,"slime":pct}
			for j in 120:
				var all=w.encounters(Vector2i(n,j),at)
				var families={"slime":0,"dragon":0}
				for roll in all:
					var tag=Pack.family(roll[1])
					if tag in families:families[tag]+=1
					if B.extras.has(roll[1]):
						ck(B.row(roll[1])[2]==habitat,"extra habitat")
						encountered[roll[1]]=true
					if not B._built_in(roll[1]):continue
					var full=Eco.resolve(roll[1],habitat,Eco.born(roll[1],habitat,j*33+n))
					if full!=roll[1]:loaded_forms[full]=true
					if tag=="slime" and full!=roll[1]:found_slime=true
				ck(families.slime==pct/100 and families.dragon==pct/100,"no repeat or separate family roll")
		g.packs87.rules[z]=old
	ck(destinations.size()==448,"actual regional pools cover 448 forms, got "+str(destinations.size()))
	ck(found_slime and loaded_forms.size()>40,"natural diet variety")
	ck(g.packs87.rules.startwald.dragon==.0001 and g.packs87.rules.startwald.slime==100,"starter tickets unchanged")
	print("Wild candidates ",destinations.size()," sampled forms ",loaded_forms.size()," extras ",encountered.size())

func check_extras():
	var p=g.packs87
	ck(p.valid_id("hw001_iron") and not p.valid_id("hw001/iron"),"IDs disjoint")
	ck(Eco.base("hw001_iron")=="hw001_iron" and Eco.profile("hw001_iron")=="","old names intact")
	ck(B._validate({"id":"synthetic.test","name":"Test","model":"hw001","habitat":"quell"})!="","caves not a pack region")
	ck(B._validate({"id":"synthetic.test","name":"Test","model":"hw001/iron","habitat":"wald"})!="","model rule intact")
	g.a=Vector2(420,-444)
	for id in B.extras:
		g.wild86.lure(id)
		var u=g.units.back()
		ck(u.id==id and u.form==id and not u.has("meals"),"extra remains independent")
		g.wild86.feed(u,"iron")
		ck(u.id==id and u.ob.kind==id and u.form==id,"no accidental conversion of pack model")
		ck(u.ob.mesh_key==B.extras[id].model,"mesh unchanged")
		ck(u not in g.hud.feeding.near(g),"pack cannot select feeding")

func check_caves():
	var ar=g.inv.arsenal
	var bound=0
	for i in 100:
		var base=B.id(i)
		if ar.source_hint(base)!="":bound+=1
	ck(bound==100,"material sources for all species")
	g.enter("karst")
	var u=g.units.filter(func(e):return e.get("form")=="hw001/iron").front()
	if not ck(u!=null,"iron resident"):return
	var mat=ar.sources[u.id]
	var before=g.s.hw_stock.get(mat,0)
	var kills=g.s.slime
	var xp=g.s.xp
	var coins=g.s.coins
	var seen=g.s.trophies.get("hw001",0)
	var details=B.stats(u.form)
	g.battle._damage(u,999999,g.GOLD)
	ck(g.s.hw_stock.get(mat,0)==before+1 and g.s.slime==kills+1,"one salvage and one quest credit")
	ck(g.s.trophies.get("hw001")==seen+1 and g.s.trophies.get("hw001/iron")==1,"dual credit")
	ck(g.s.coins==coins+details[6] and g.s.xp==xp+details[5],"form rewards")
	var young=g.units.filter(func(e):return e.get("form")=="hw001").front()
	for j in 5:g.wild86.feed(young,"crystal")
	ck(young.form=="hw001/crystal" and g.s.cave_meals.has(young.code),"saved meals")
	var id=young.code
	g.leave()
	g.enter("karst")
	ck(g.units.any(func(e):return e.code==id and e.get("form")=="hw001/crystal"),"same cycle")
	g.leave()
	g.s.day+=1
	g.s.hour=7.
	g.change.rollover()
	g.enter("karst")
	ck(g.units.size()==3 and g.s.cave_meals.is_empty() and not g.units.any(func(e):return e.get("form")=="hw001/crystal"),"morning resets cave")
	g.leave()

func check_watch():
	var w=g.wild86
	w.scout()
	var current=g.s.wild_watch
	g.s.wild_meals["test"]=["honey","honey","honey","honey","honey"]
	g.s.hour=11.9
	w.scout()
	ck(g.s.wild_watch==current and "test" in g.s.wild_meals,"same watch")
	g.s.hour=12.1
	w.scout()
	ck(g.s.wild_watch!=current and g.s.wild_meals.is_empty(),"new watch resets meals")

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
	g.s.wild_seed=76954
	check_pools()
	check_extras()
	check_caves()
	check_watch()
	print("Subspecies89 checks=",checks," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
