extends SceneTree

var g
var w
var failed=0
var checks=0
func ck(condition,label):
	checks+=1
	if not condition:
		failed+=1
		printerr("FAIL "+str(label))

func _initialize():call_deferred("run")
func arrive(id):
	g.show_screen("")
	g.a=w.PLACES[id][0]
	g.near=id
	g.dispatch(id)
	ck(g.menu=="dialog","open "+id)
	ck(id in g.s.ways,"known "+id)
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
	g.optsound=false
	g.show_screen("")
	w=g.world86
	var l=g.landscape
	ck(g.bound==Rect2(-1024,-1024,2048,2048),"extent")
	ck(l._heights.size()==1025*1025 and l._roads.size()==l._heights.size(),"lattice")
	for q in [Vector2(-1024,-1024),Vector2(-1024,1024),Vector2(1024,1024),Vector2(1024,-1024),Vector2(1023.99,1023.99)]:
		ck(is_finite(l.height_at(q)) and l.height_at(q)>0.,"edge "+str(q))
	var job=l.StreamJob.new()
	for i in 200:
		var q:=Vector2(sin(i*.34),cos(i*.47))*1024.
		ck(absf(l.height_at(q)-job._linear(l._heights,q.x,q.y))<.003,"height mismatch "+str(q))
	for bridge in l.BRIDGES+[0]:
		for z in range(16,28):
			ck(g.passable(Vector2(bridge,z)),"bridge "+str(bridge)+" / "+str(z))
	for x in [-950,-456,43,545,712,905]:ck(not g.passable(Vector2(x,21)),"river "+str(x))
	# Sample the centre line every half metre, including custom bridges.
	# Route success alone wouldn't catch a road drawn straight through a shed.
	for trail in l.Routes.TRAILS+l.TRAILS:
		for i in range(1,trail.size()):
			var start:Vector2=trail[i-1]
			var end:Vector2=trail[i]
			var steps:=ceili(start.distance_to(end)*2.)
			var open=true
			for k in range(steps+1):
				if not g.passable(start.lerp(end,float(k)/steps)):
					open=false
					break
			ck(open,"painted path "+str(start)+" -> "+str(end))
	# Both edges of the actual six-metre carriageway must be clear.
	for z in [-150,-144]:
		for i in range(828*2,1024*2+1):
			ck(g.passable(Vector2(i*.5,z)), "Windpass carriageway %s, %s" % [i*.5,z])
	for k in w.PLACES:
		var p=w.PLACES[k][0]
		ck(k in g.npcs and g.npcs[k].p==p,"marker "+k)
		ck(g.passable(p) and not g.grid.is_point_solid(Vector2i(p)),"passable "+k)
		ck(not g.grid.get_id_path(Vector2i(g.START),Vector2i(p)).is_empty(),"route "+k)
		for s in [-1,1]:
			for t in [-1,1]:
				var corner:Vector2=p+Vector2(s,t)*4.5
				if k=="wind" and s>0:
					# At X828 the horizontal platform joins the Windpass cubic.
					# Allow 1 mm for interpolation on the 2 m terrain grid.
					var design:float=l.Routes.Windpass.height(corner.x,corner.y)
					ck(g.height(p)==21. and design<21. and absf(g.height(corner)-design)<.001,"Windpass departure")
				else:
					ck(absf(g.height(p)-g.height(corner))<.001,"site slope "+k)
	for p in [Vector2(-61,41),Vector2(-75,47),Vector2(-59,40),Vector2(-85,-18),Vector2(-50,59),Vector2(65,-25),Vector2(0,-115)]:
		ck(g.passable(p),"legacy spot "+str(p))
	ck(not w.interact("wind"),"remote")
	var j=0
	for k in w.JOBS:
		var city=w.JOBS[k][0]
		arrive(k)
		g.hud.action("dialog:0")
		ck(k in w.d.cargo and g.track==city,"take "+k)
		g.story.act("world86:take:"+k)
		ck(w.d.cargo.count(k)==1,"repeat "+k)
		arrive(city)
		g.hud.action("dialog:0")
		var coins=g.s.coins
		g.hud.action("dialog:"+str(j%2))
		var money=80 if j%2==0 else 0
		ck(g.s.coins==coins+money,"reward "+k)
		ck(k in w.d.signed and k not in w.d.cargo and l.works.trophies[k].visible,"badge "+k)
		g.story.act("world86:pay:"+k)
		ck(g.s.coins==coins+money,"no duplicate "+k)
		j+=1
	var old=g.city.d.stock
	g.s.day+=7
	w.tick(.016)
	w.tick(.016)
	ck(g.city.d.stock==old+8,"trade")
	g.show_screen("")
	g.save_game()
	await g.begin(-1)
	ck(w.d.signed.size()==8 and w.d.weekly.size()==4 and w.d.cargo.is_empty(),"save reload")
	for k in l.works.trophies:ck(l.works.trophies[k].visible,"banner "+k)
	ck(g.s.rank==0 and not g.s.theo_found and not g.s.house,"voluntary")
	print("Lands86 checks=",checks," failed=",failed)
	quit(0 if not failed else 1)
