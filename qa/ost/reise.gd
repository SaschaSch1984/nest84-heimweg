extends SceneTree
# Campaign director. No jumps, entry calls, bypasses of ground checks or restarted worlds.
var g
var end=15811.255774
var maxdog=0.
var maxstep=0.
var frames=0
var errs=0
var actors=[]
var screenshots=OS.get_environment("OST_SHOTS")
var kind=OS.get_environment("OST_MODE")
var waiting=0
var maxw=0.
var coat=false
func _initialize():call_deferred("run")
func ck(x,k):
	if not x:
		printerr("FAIL ",k)
		errs+=1
	return x
func key(k,ctrl=false):
	var e=InputEventKey.new()
	e.keycode=k
	e.ctrl_pressed=ctrl
	e.pressed=true
	g.hud._input(e)
func snap(id):
	if screenshots=="":return
	RenderingServer.render_loop_enabled=true
	g.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(screenshots.path_join(id+".png"))==OK,id)
	RenderingServer.render_loop_enabled=false
func ids():return [g.world.get_instance_id(),g.hero.get_instance_id(),g.theo.get_instance_id(),g.cam.get_instance_id()]
func step():
	var p=g.a
	g._process(.0666667)
	frames+=1
	if g.menu!="" or p.distance_to(g.a)>3.1 or ids()!=actors or g.room!="":
		printerr("FAIL continuity ",frames," ",p," -> ",g.a," menu ",g.menu," HP ",g.s.hp," ids ",ids())
		return false
	if g.s.theo_found and (not g.theo.visible or g.hound.away() or g.dog.distance_to(g.a)>5.):
		printerr("FAIL dog ",g.a," ",g.dog," ",g.theo.visible)
		return false
	if not g.s.theo_found and g.theo.visible:return false
	maxdog=maxf(maxdog,g.dog.distance_to(g.a))
	maxstep=maxf(maxstep,p.distance_to(g.a))
	return true
func town(back):
	var count=0
	if not back:key(KEY_K,true)
	while (g.ost.heading_home if back else not g.ost.active):
		if not step():return false
		count+=1
		if count>6500 or (not g.ost.active and g.route.is_empty() and not back):
			printerr("STOP ",g.a," near ",g.near," route ",g.route.size()," hp ",g.s.hp," msg ",g.msg," dog ",g.hound.away())
			return false
		if count%25==0:await physics_frame
	print("CITY ",g.a," back ",back," frames ",count," HP ",g.s.hp," dog ",maxdog)
	return true
func walk(target,id):
	var limit=0
	while g.ost.active and (g.ost.d<target if g.ost.direction>0 else g.ost.d>target):
		var r=g.ost
		if not step():return false
		if r.active and (r.loader.failures.size()>0 or r.lock_time>2. or not r.auto and r.d<end or limit>20000):
			printerr("STOP ",r.d," ",g.a," ",r.loader.failures," ",r.lock_time," auto ",r.auto)
			return false
		if r.lock_time>0. and r.lock_time<.067:print("WAIT ",g.a," d ",r.d," jobs ",r.loader.pending.size())
		await physics_frame
		limit+=1
	print(id," ",g.hero.position," t ",snapped(g.ost.d,.01)," frame ",frames," dog ",snapped(maxdog,.01)," wait ",g.ost.wait_frames," at ",g.clockwork.time_label())
	await snap(id)
	return true
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.choose_slot(1)
	var forward=kind!="back"
	if forward:
		if not DirAccess.get_files_at("user://").is_empty():
			quit(3)
			return
		await g.begin(0)
		g.show_screen("")
		g.optsound=false
		# Fixture only: companion already earned. No item or power change.
		g.s.theo_found=true
		g.s.paw_step=3
		g.theo.visible=true
		g.hound._ready_for_walk()
		g.save_game()
	else:
		await g.begin(-1)
		ck(g.ost.active and absf(g.ost.d-end)<.01 and not g.ost.auto,"campaign save")
		ck(g.s.theo_found and g.theo.visible and g.dog.distance_to(g.a)<2.,"Theo on resume")
	actors=ids()
	var o=g.ost
	var coins=g.s.coins
	var house=g.s.get("house",false)
	var initial=g.a
	if forward:
		await snap("00-Aurecanto")
		if not await town(false):quit(1);return
		ck(o.active and o.auto,"automatic entry")
		key(KEY_T)
		key(KEY_T)
		for point in [[29.,"01-Osttor"],[185.,"02-Rand"],[4799.,"03-Wegehaus"],[8920.,"04-P04"],[11718.,"05-Markthalle"],[15734.,"06-Kleehagen"],[15784.,"07-Treppe"],[end,"08-Fenster"]]:
			if not await walk(point[0],point[1]):quit(1);return
			if point[0]==185.:
				key(KEY_G)
				ck(not o.auto,"halt")
				var here=o.d
				g.hud.joy_vec=Vector2.RIGHT
				for i in 12:ck(step(),"right")
				ck(o.side< -1.92 and absf(o.d-here)<.001,"right limit")
				g.hud.joy_vec=Vector2.LEFT
				for i in 23:ck(step(),"left")
				ck(o.side>1.92,"left limit")
				g.hud.joy_vec=Vector2.DOWN
				ck(step() and o.d<here,"back step")
				g.hud.joy_vec=Vector2.UP
				ck(step() and absf(o.d-here)<.01,"forward step")
				g.hud.joy_vec=Vector2.ZERO
				key(KEY_G)
				key(KEY_ESCAPE)
				var stamp=[o.d,g.playtime,g.s.hour]
				g._process(.065)
				ck(stamp==[o.d,g.playtime,g.s.hour] and g.menu=="pause","pause")
				key(KEY_ESCAPE)
			if point[0]==4799.:
				g.s.weather=1
				g.clockwork.apply()
				ck(g.clockwork.rain.visible,"rain")
			if point[0]==8920.:
				key(KEY_R)
				if not await walk(8860.,"Kehrprobe"):quit(1);return
				key(KEY_R)
		ck(g.hero.position.distance_to(Vector3(14199,27,-1518))<.03,"window")
		ck(not o.auto and not g.clockwork.rain.visible,"stop and dry")
	key(KEY_E)
	print("FREE ",o.note)
	ck(o.note.contains("kostenlos") and g.s.coins==coins and house==g.s.get("house",false),"free inspection")
	await snap("09-Besichtigung")
	key(KEY_E)
	ck(g.save_game(),"save")
	if kind=="out":
		print("OUT ",errs," errors, maxstep ",maxstep," loaded ",o.loader.peak," items ",o.loader.completed," waits ",o.wait_frames," time ",o.longest_wait)
		quit(int(errs>0))
		return
	key(KEY_R)
	if o.pace==0:
		key(KEY_T)
		key(KEY_T)
	if not await walk(8920.,"10-Heimweg"):quit(1);return
	if not await walk(0.,"11-Windpass"):quit(1);return
	ck(not o.active and o.heading_home,"return guide")
	if not await town(true):quit(1);return
	ck(g.a.distance_to(Vector2(0,40))<1.7 and not o.active,"home")
	ck(g.save_game() and not g.read_slot().has("ost816"),"regular save")
	await snap("12-Daheim")
	print("FINISH ",errs," errors, maxstep ",maxstep," dog ",maxdog," road probes ",o.stages," waits ",o.wait_frames," wait time ",o.longest_wait," frames ",frames)
	quit(int(errs>0))
