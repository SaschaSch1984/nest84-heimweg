extends SceneTree
# Move to six active front doors. Exercise isolated transitions, wear, a year
# of civic works and exact restoration of the scheduler across saves.
var g
var c
var checks=0
var failures=0
func ck(condition,label):
	checks+=1
	if not condition:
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
	g.show_screen("")
	c=g.city
	var blocks=g.obstacles.size()
	ck(c.roots.size()==6,"six plots")
	for i in 6:
		ck(not g.passable(c.CENTERS[i]),"solid "+str(i))
		var key="city"+str(i)
		var dest=c.ENTRIES[i]
		ck(g.passable(dest) and g.npcs[key].p==dest,"entrance "+str(i))
		ck(g.grid.get_id_path(Vector2i(g.START),Vector2i(dest.round())).size()>1,"walk "+str(i))
		g.a=dest
		g.near=key
		g.dispatch(key)
		ck(c.selected==i and c.close_enough(),"interact "+str(i))
		g.show_screen("")
	var start=c.d.duplicate(true)
	c.act("select:0")
	var n=c.d.sites[0]
	c.act("build")
	ck(c.d.stock==start.stock-4 and c.d.sites[0]==n+12 and c.rendered[0]==3,"materials")
	c.d.stock=0
	c.act("build")
	ck(c.d.sites[0]==n+12,"no materials")
	c.gift(7,"Bretter")
	ck(c.d.stock==7,"active delivery")
	c.act("focus")
	ck(c.d.focus==0,"priority")
	g.a=c.ENTRIES[0]
	c.act("help")
	c.act("help")
	ck(c.d.sites[0]==n+28,"work once")
	c.act("select:2")
	g.a=c.ENTRIES[2]
	var pots=g.s.pots
	c.act("visit")
	c.act("visit")
	ck(g.s.pots==pots+1,"visit once")
	c.act("select:4")
	var coins=g.s.coins
	c.act("pay")
	ck(g.s.coins==coins-8 and c.d.sites[4]==start.sites[4]+10,"restoration")
	for j in 5:
		c.d.sites.fill(c.LIMIT[j])
		c._refresh()
		for i in 6:
			ck(c.rendered[i]==j and c.roots[i].get_node("Mauerwerk").mesh.get_surface_count()==1,"masonry")
			ck(c.bonus(c.TYPES[i])==maxi(0,j-1),"benefit")
		ck(g.obstacles.size()==blocks,"unchanged footprint")
		await process_frame
	g.s.hour=23.
	c.tick(1.)
	ck(c.roots[1].get_node("Licht").visible,"night")
	g.s.hour=12.
	c.tick(1.)
	ck(not c.roots[1].get_node("Licht").visible,"day")
	var old=c.d.duplicate(true)
	c.new_day(c.d.last,17,12)
	ck(c.d==old,"no double day")
	g.enter("gilde")
	ck(not is_instance_valid(c.scene),"indoor")
	for i in 64:
		g.s.day+=1
		c.new_day(g.s.day,0,0)
	ck(c.prosperity()<25,"decay")
	var before=c.prosperity()
	g.leave()
	c.tick(.5)
	ck(g.obstacles.size()==blocks and c.roots.size()==6,"return")
	for i in 90:
		g.s.day+=1
		c.new_day(g.s.day,16,11)
	c.tick(.5)
	ck(c.prosperity()>70,"growth")
	ck(c.d.history.size()<=40,"log bound")
	var saved=c.d.duplicate(true)
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(saved==c.d,"restore all")
	var snapshot=c.d.duplicate(true)
	var once
	for trial in 2:
		c.d=snapshot.duplicate(true)
		g.s.city_life=c.d
		for i in 365:c.new_day(c.d.last+1,9+i%3,6)
		if trial==0:once=c.d.duplicate(true)
		else:ck(once==c.d,"stable schedule")
	print("City checks ",checks," failures ",failures," prosperity ",before," -> ",saved.sites," year ",c.d.sites)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
