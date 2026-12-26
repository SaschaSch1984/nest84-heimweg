extends SceneTree
var g
var checks=0
var failures=0
func check(cond,label):
	checks+=1
	if not cond:
		failures+=1
		printerr("FAIL "+str(label))
func _initialize():call_deferred("run")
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
	var w=g.worldbook
	var t=w.tree
	w.open("folk")
	w.act("tree:show")
	check(t.open,"genealogy page")
	var lp=g.s.lp
	for stage in 5:
		while g.s.day<1+t.YEARS[stage]*365:
			g.clockwork.advance(24.)
		if stage>0:
			w.people.focus=0
			g.a=g.npcs[w.people.key(0)].p
			t.act("home" if stage==2 else "pledge")
			check(t.rows[0].phase==stage,"calendar spam cannot finish a project")
			g.playtime+=g.clockwork.wait_length(t.YEARS[stage]-t.YEARS[stage-1])
		print("Day ",g.s.day," city ",g.city.prosperity()," heap ",OS.get_static_memory_usage())
		for i in 17:
			w.people.focus=i
			var r=t.rows[i]
			g.a=g.npcs[w.people.key(i)].p
			if stage==0:
				t.act("pledge")
				check(r.phase==0,"needs trust")
				w.people.folk[i].trust=7
			if stage==2:
				t.act("pledge")
				check(r.phase==2,"needs choice")
				t.act("home" if i%2 else "town")
			else:t.act("pledge")
			check(r.phase==stage+1,"milestone "+str(stage)+" of "+str(i))
			t.act("pledge")
			check(r.phase==stage+1,"no repeated rewards")
		check(is_instance_valid(t.scene),"visible landmark")
	check(g.s.lp==lp+17*3,"final lessons")
	check(w.people.folk[10].gen>=1 and w.people.nm(10)!=t.rows[10].name,"promise handed down")
	check(g.s.rank==0 and not g.s.theo_found,"theo safe and rank voluntary")
	var prev=t.rows.duplicate(true)
	g.save_game()
	await g.begin(-1)
	check(t.rows==prev and is_instance_valid(t.scene),"preserved")
	check("apfel" in g.npcs,"visitor marker")
	print("Orchard checks ",checks," failures ",failures)
	quit(1 if failures>0 else 0)
