extends SceneTree
# Distribution, progressive loading, social reactions and real reloads.
const Groups=preload("res://groups811.gd")
const Family=preload("res://packs87.gd")
var g
var failures=0
var checks=0

func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<=15:printerr("FAIL ",label)
	return ok

func distribution():
	for row in [["slime",1,5],["hw001",1,5],["wolf",1,5],["hw041",1,5],["goblin",2,6],["hw051",2,6],["hw059",2,4],["hw072",1,3],["dragon",1,1],["hw048",1,1],["hw050",1,1],["hw024",1,1],["hw074",1,1],["mondhain.frostwolf",1,1]]:
		var counts={}
		for ticket in 100:
			var size=Groups.size_at(row[0],ticket)
			counts[size]=counts.get(size,0)+1
		ck(counts.keys()==range(row[1],row[2]+1),"size "+row[0]+" "+str(counts))
	ck(Groups.acceptance("hw059","slime")==0 and Groups.acceptance("goblin","hw072")==0,"orc camps")
	ck(Groups.acceptance("wolf","hw026")==0 and Groups.acceptance("hw048","hw004")==0,"no predator treaties")
	var near=0
	var far=0
	var w=g.wild86
	var p=Vector2(-300,0)
	var viewer=p+Vector2(35,0)
	for i in 200:
		var jobs=w.plans(Vector2i(-7,i),p,[["slime","slime"],["ordinary","goblin"]],24,viewer)
		if jobs.size()<2 or jobs[1].species!="goblin":continue
		if jobs[1].camp==jobs[0].camp:
			near+=1
			ck(jobs[1].at.distance_to(p)<6.,"shared camp")
		else:
			far+=1
			ck(jobs[1].at.distance_to(p)>=17.9,"separate camp")
	ck(near>8 and far>near*3,"mixed camp probability")
	print("Camp samples together=",near," apart=",far)

func wild():
	return g.units.filter(func(u):return u.has("pack86") and u.hp>0)

func stress():
	var w=g.wild86
	var hist={}
	var peak=0
	for k in 16:
		var prior=wild().map(func(u):return u.ob.get_instance_id())
		g.a=Vector2.from_angle(k*TAU/16)*430.
		w.tick(.65)
		var total=wild().size()+w.pending.size()
		var new_units=wild().filter(func(u):return not prior.has(u.ob.get_instance_id()))
		ck(new_units.size()<=1 and total<=24,"one model on survey frame")
		for i in 26:
			var before=wild().size()
			w.tick(.016)
			ck(wild().size()<=before+1 and wild().size()+w.pending.size()<=24,"one model per frame")
		var units=wild()
		peak=maxi(peak,units.size())
		var ids={}
		var camps={}
		var dragons={}
		for u in units:
			ck(not ids.has(u.pack86) and not w.safe(u.p) and g.passable(u.p) and not w.FIELD.has_point(u.p),"safe and distinct")
			ids[u.pack86]=true
			camps[u.camp811]=camps.get(u.camp811,0)+1
			if Family.family(u.id)=="dragon":
				ck(not dragons.has(u.cell86),"one per dragon ticket")
				dragons[u.cell86]=true
		for n in camps.values():hist[n]=hist.get(n,0)+1
		await process_frame
	print("Field group histogram ",hist," max concurrent ",peak)
	ck(peak==24 and hist.has(1) and hist.has(2) and hist.has(3) and hist.size()>=4,"real group variety")
	g.a=Vector2(-85.79539,-105.1336)
	w.scout()
	var goblins=wild().filter(func(u):return u.cell86==Vector2i(-2,-3) and u.social811=="goblin")
	if not ck(goblins.size()>=2,"natural goblin camp"):return
	var target=goblins.front()
	var ally=goblins[1]
	g.a=target.p+Vector2(1,0)
	g.battle._damage(target,1,g.GOLD)
	ck(ally.anger and target.anger,"sentinel responds to attack")
	ck(not wild().any(func(u):return u.anger and u.camp811!=target.camp811),"no propagation to outsiders")
	var mark=ally.pack86
	g.battle._damage(ally,999999,g.GOLD)
	var camp=target.camp811
	var id=target.fauna_id
	var hp=target.hp
	var point=target.home
	ck(g.save_game(),"save within 18 m")
	g.to_title()
	await process_frame
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	ck(g.fauna.live.has(id),"camp still present next to the player")
	if g.fauna.live.has(id):
		var restored=g.fauna.live[id]
		ck(restored.hp==hp and restored.camp811==camp and restored.home.is_equal_approx(point),"same camp, same injury")
	w=g.wild86
	w.scout()
	ck(wild().size()<=24 and g.s.wild_taken.has(mark) and not wild().any(func(u):return u.pack86==mark),"taken seat remains empty")
	if g.fauna.live.has(id):
		var elder=g.fauna.live[id]
		g.s.hour+=6.
		w.scout()
		g.battle._damage(elder,999999,g.GOLD)
		ck(not g.s.wild_taken.has(elder.pack86),"previous watch cannot consume next watch's seat")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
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
	g.s.erase("wildlife810")
	g.fauna.init_save()
	distribution()
	await stress()
	g.started=false
	g.queue_free()
	await process_frame
	print("PACKS811 checks=",checks," failures=",failures)
	quit(1 if failures>0 else 0)
