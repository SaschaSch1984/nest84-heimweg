extends SceneTree
# Automated civic life test. Never write into a player's game directory.
var g
var w
var p
var checks=0
var failures=0
func ck(condition,label):
	checks+=1
	if not condition:
		failures+=1
		printerr("FAIL "+str(label))
func _initialize():call_deferred("run")
func inspect_people():
	var minimum=[101,101,101]
	var sums=[0,0,0,0,0,0]
	var jobs=[0,0,0,0,0,0,0,0]
	for f in p.folk:
		var goods=[f.food,f.health,f.energy,f.wish,f.level,f.cash]
		for i in 3:minimum[i]=mini(minimum[i],goods[i])
		for i in goods.size():sums[i]+=goods[i]
		jobs[f.plan]+=1
	for i in sums.size():sums[i]/=17.
	print("DAY ",g.s.day," food/hp/energy min ",minimum," means + wish/level/cash ",sums," plans ",jobs," workers ",w.d.workers," bread ",w.d.bread," city ",g.city.d.sites)
func transit(hour):
	g.s.hour=hour
	g.a=g.START+Vector2(0,10)
	p.tick(.08)
	var safe=true
	for n in 1560:
		p.tick(.08)
		if p.paths.is_empty() and p.index==17:break
		if n%5:continue
		for i in p.paths:
			var u=g.npcs[p.key(i)]
			if not g.passable(u.p):safe=false
	ck(safe,"paths solid "+str(hour))
	var poses=[]
	for i in 17:
		var u=g.npcs[p.key(i)]
		ck(u.p.distance_to(p.spot(i))<.2,"did not arrive "+p.nm(i)+" at "+str(hour)+" pos "+str(u.p)+" expected "+str(p.spot(i)))
		ck(u.ob.position.distance_to(g.v3(u.p))<.2,"body position")
		ck(not poses.has(u.p),"unique meeting space "+str(i))
		poses.append(u.p)
	ck(p.paths.is_empty(),"paths remain "+str(p.paths.keys()))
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
	w=g.worldbook
	p=w.people
	ck(p.folk.size()==17,"roster")
	inspect_people()
	for i in 17:
		var key=p.key(i)
		var point=g.npcs[key].p
		ck(g.passable(point) and g.grid.get_id_path(Vector2i(g.START),Vector2i(point.round())).size()>1,"spawn "+key)
		var r=p.folk[i]
		g.a=point
		g.near=key
		g.interact()
		ck(g.menu=="dialog" and g.story.who==p.nm(i) and p.focus==i,"dialog "+key)
		ck(p.is_here(i) and r.talk==g.s.day and r.trust==2,"trust")
		g.show_screen("")
	for h in [12,16,19,23,9]:transit(h)
	g.a=g.START
	w.act("people:show:0")
	w.act("people:visit")
	ck(g.track=="citizen0" and not g.route.is_empty(),"start visit")
	for i in 520:
		g._process(.068)
		if g.route.is_empty():break
	ck(p.is_here(0),"walked to citizen")
	g.interact()
	ck(g.menu=="dialog" and p.focus==0 and g.story.who==p.nm(0),"visit and E "+g.near)
	g.show_screen("")
	var coins=g.s.coins
	var f=p.folk[0]
	w.act("people:help")
	w.act("people:help")
	ck(g.s.coins==coins-3 and f.trust==8 and f.paid==g.s.day,"meal once")
	w.act("people:guide")
	ck(f.guided==0,"advice")
	w.act("people:errand")
	var pots=g.s.pots
	ck(f.contract==1,"contract")
	w.act("people:errand")
	ck(f.contract==0 and g.s.pots==pots-1 and f.trust==20 and f.hope==8,"delivery")
	w.act("people:friend")
	ck(p.focus==f.friend,"relation")
	g.a=g.npcs[p.key(1)].p
	w.act("people:errand")
	ck(p.folk[1].contract>0,"new delivery")
	g.a=g.START
	var before=g.s.day
	w.wait(7)
	ck(w.ask==7 and g.s.day==before,"wait confirmation")
	w.wait(7)
	ck(g.s.day==before+7 and p.folk[1].contract==0 and p.folk[1].trust==-2,"missed deadline")
	ck(p.folk[0].guided==-1,"considered advice")
	inspect_people()
	before=g.s.day
	var age=p.age(1)
	w.wait(365)
	w.wait(365)
	ck(g.s.day==before+365 and p.age(1)==age+1 and w.d.settled==g.s.day,"one year")
	inspect_people()
	ck(w.d.projects>0 and w.d.log.size()<=120,"projects")
	for r in p.folk:
		ck(r.food>=0 and r.food<=100 and r.health>=8 and r.health<=100 and r.energy>=0 and r.energy<=100 and r.memory.size()<=4,"stats")
	for h in [12,16,19,23,9]:transit(h)
	g.a=g.START
	g.save_game()
	var saved=p.folk.duplicate(true)
	g.to_title()
	await g.begin(-1)
	ck(saved==p.folk,"loaded all fields")
	var low=0
	var poor=0
	var tired=0
	var busy=0
	var avg=0
	var stocks=0
	var distribution=[0,0,0,0,0,0,0,0]
	var changes=0
	var falls=0
	for j in 365:
		var old=g.city.d.sites.duplicate()
		g.clockwork.advance(24.)
		for i in 6:
			var diff=g.city.tier(g.city.d.sites[i])-g.city.tier(old[i])
			changes+=int(diff>0)
			falls+=int(diff<0)
		busy+=w.d.workers
		stocks+=w.d.bread
		avg+=g.city.prosperity()
		for r in p.folk:
			low+=int(r.food<20)
			poor+=int(r.health<45)
			tired+=int(r.energy<15)
			distribution[r.plan]+=1
		if j%60==0:inspect_people()
	print("YEAR 2 average workers ",busy/365.," bread ",stocks/365.," prosperity ",avg/365.," plans ",distribution," low food ",low," poor health ",poor," tired ",tired)
	ck(low<365 and poor<365,"long-term food and care")
	ck(changes>0 and falls>0,"later architecture still changes")
	ck(distribution.min()>0,"each response over a year")
	ck(p.folk.all(func(f):return f.cash<150),"bounded savings")
	print("Building stage gains ",changes," losses ",falls)
	# Exercise a real birthday and succession without simulating decades.
	var senior=posmod((g.s.day-1)/365+1,17)
	p.folk[senior].born=g.s.day-76*365
	var inherited=p.folk[senior].trust/2
	var old_name=p.nm(senior)
	var days=365-(g.s.day-1)%365
	for i in days:g.clockwork.advance(24.)
	ck(p.nm(senior)!=old_name and p.folk[senior].gen==1 and p.age(senior)<26,"next generation")
	ck(p.folk[senior].trust==inherited,"inheritance")
	for i in 20:p.tick(.15)
	ck(g.npcs[p.key(senior)].generation==1,"new appearance")
	print("Citizens checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
