extends SceneTree
const Zubringer=preload("res://ost/zubringer.gd")
const GATE=Vector2(828,-147)
const EAST=Vector2(831,-147)
var g
var failures=0
var checks=0
func ck(value,msg):
	checks+=1
	if not value:
		failures+=1
		if failures<=10:printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func travel(origin,target,speed):
	g.a=origin
	var track=g.track
	var start=Time.get_ticks_usec()
	var result=Zubringer.guide(g,target)
	var us=Time.get_ticks_usec()-start
	print("Guide ",origin," to ",target," result ",result," nodes ",g.route.size()," ms ",us*.001)
	ck(result,"guide")
	if not result:return
	ck(g.track==track and g.dest==target,"track preserved")
	var crossed=false
	var prev=origin
	var path_m=0.
	var seg_clear=true
	for p in g.route:
		path_m+=prev.distance_to(p)
		for j in 20:
			var m=prev.lerp(p,j*.05)
			if not g.passable(m):
				seg_clear=false
				print("blocked ",m)
				break
		prev=p
	ck(seg_clear,"clear")
	for i in 20000:
		while not g.route.is_empty() and g.a.distance_to(g.route.front())<.35:g.route.pop_front()
		if g.route.is_empty() or g.a.distance_to(g.dest)<1.65:break
		if absf(g.a.x-660.)<3.45 and g.a.y>18 and g.a.y<26:crossed=true
		var point=g.route.front()
		var result_step=(g.a.direction_to(point)*speed).limit_length(g.a.distance_to(point))
		var old=g.a
		g.a=g.shift(g.a,result_step)
		if g.a.distance_to(old)<.01 or not g.passable(g.a):
			ck(false,"stuck "+str(old)+" next "+str(point))
			break
	ck(g.a.distance_to(target)<1.65,"target")
	ck(crossed,"bridge")
	print("LENGTH ",path_m," final ",g.a," bridge ",crossed)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if temp.is_empty() or not OS.get_user_data_dir().begins_with(temp+"/") or not "/theo/tmp." in temp:
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await g.begin(1)
	g.set_process(false)
	g.show_screen("")
	for step in [.086,.2575,.39]:
		travel(g.START,EAST,step)
		travel(GATE,g.START,step)
	travel(Vector2(0,7),EAST,.27)
	ck(not Zubringer.guide(g,Vector2(28,8)) and g.route.is_empty(),"closed gate")
	ck(not Zubringer.guide(g,Vector2(5000,0)) and g.route.is_empty(),"out of bounds")
	print("STADT ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
