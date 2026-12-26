extends SceneTree
# Same inputs, entry point, timeline and camera for both builds. Temporary Linux profile only.
const FPS=24
const STEP=1./FPS
const STOP=44
const GO=83
const TRADE=126
const SHOP=192
const END=252
var g
var rec
var fail:=0
var check_count:=0
var log_file
var boots=[]
var side:=""
var planted:=Vector3.ZERO
var drift:=0.
var gaze:=0.
var head_at:=0.
var frozen_at:=0.
var frames=[]
var samples_only:=false

func ck(ok,label):
	check_count+=1
	if not ok:
		fail+=1
		if fail<10:printerr("FAIL ",label)
	return ok

func _initialize():call_deferred("run")

func boot(a,key)->Vector3:
	if a.rig.has(key+"foot"):return a.rig[key+"foot"].global_position
	var shin=a.rig[key+"shin"]
	return shin.to_global(Vector3(.002 if key=="r" else -.002,-.335,.045))

func observe(a,i):
	var r=boot(a,"r")
	var l=boot(a,"l")
	if i==STOP-1:
		if "figures813" in a and a.figures813!=null:
			side="r" if a.figures813.support()==0 else "l"
		else:
			var prev=boots[-1]
			side="r" if prev[0].distance_to(r)<=prev[1].distance_to(l) else "l"
		planted=r if side=="r" else l
		head_at=a.rig.head.rotation.y
		frozen_at=g.s.hour
		print("Contact ",side," ",planted," near ",g.near)
	if i>=STOP and i<GO:
		var b=r if side=="r" else l
		drift=maxf(drift,Vector2(b.x-planted.x,b.z-planted.z).length())
		gaze=maxf(gaze,absf(head_at-a.rig.head.rotation.y))
		ck(g.menu=="dialog" and g.s.hour==frozen_at,"dialog protects time")
	boots.append([r,l])
	if log_file:
		log_file.store_csv_line(PackedStringArray([str(i),str(a.position.x),str(a.position.z),str(g.s.hour),str(a.step),str(a.pace),
			str(r.x),str(r.y),str(r.z),str(l.x),str(l.y),str(l.z),str(a.rig.head.rotation.y),side]))

func camera(i):
	g.hero.visible=false
	g.cam.fov=39.
	var on=g.npcs.bridge811.p if i<SHOP else g.npcs.smith.p
	if i<TRADE:
		var u=smoothstep(.0,1.,float(i)/TRADE)
		g.cam.position=g.v3(Vector2(-5.3+.38*u,on.y-2.6+.82*u),1.31)
		g.cam.look_at(g.v3(Vector2(-1.96,on.y+.12),.92))
	elif i<SHOP:
		var u=smoothstep(.0,1.,float(i-TRADE)/(SHOP-TRADE))
		g.cam.position=g.v3(Vector2(.24+.64*u,15.46+.28*u),1.46)
		g.cam.look_at(g.v3(Vector2(3.92,12.44),1.))
		g.cam.fov=34.
	else:
		var u=smoothstep(.0,1.,float(i-SHOP)/(END-SHOP))
		g.cam.position=g.v3(on+Vector2(1.48-.73*u,2.38),1.32)
		g.cam.look_at(g.v3(on,1.10))
		g.cam.fov=39.

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	seed(81303)
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(1)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	g.hud.photo=true
	g.s.day=1
	g.s.weather=0
	g.s.tempo=120
	g.a=Vector2(-3.21,11.38)
	g.hero.position=g.v3(g.a)
	g.route.clear()
	g.track=""
	var out=OS.get_environment("CAPTURE_ROOT")
	if out!="":
		rec=load(OS.get_environment("CAPTURE_SCRIPT")).new()
		rec.begin(out,640,420)
		log_file=FileAccess.open(out.path_join("stride.csv"),FileAccess.WRITE)
		log_file.store_line("frame,x,z,hour,step,pace,rx,ry,rz,lx,ly,lz,head,side")
		samples_only=OS.get_environment("SAMPLES")=="1"
	var w=g.roadfolk
	var row=w.ROSTER["bridge811"]
	var route=w._routes.bridge811
	var arrive=(2.*route.length+row[6]*row[4]-(12.4+7.)-row[5])/row[4]
	g.s.hour=9.+(arrive-(STOP+36)*STEP)/(g.s.tempo*2.5)
	g.clockwork.apply()
	for i in 36:g._process(STEP)
	var falk=g.npcs.bridge811.ob
	var first=falk.position.z
	for i in END:
		if i==STOP:
			ck(g.near=="bridge811","E at bridge guard")
			g.interact()
			ck(g.menu=="dialog","E opens Falk dialogue")
		if i==GO:g.show_screen("")
		if i==TRADE:
			ck(falk.position.z<first-3.8,"watch resumed")
			g.s.weather=1
			g.clockwork.apply()
		if i==SHOP:
			g.s.weather=0
			g.transition("schmiede")
			g.show_screen("")
			g.a=g.npcs.smith.p+Vector2(.6,2.35)
			g.hero.position=g.v3(g.a)
			for j in 17:g._process(STEP)
		g._process(STEP)
		if i<TRADE:observe(falk,i)
		if not rec or (samples_only and i not in [0,38,43,48,72,95,133,156,179,202,229]):continue
		camera(i)
		rec.frame(g.cam,{"range":46.,"rain":.75 if i>=TRADE and i<SHOP else 0.,"time":float(i)/FPS})
		frames.append(i)
	if rec:
		rec.finish()
		log_file.close()
	if ResourceLoader.exists("res://figures813/motion.gd"):
		ck(drift<.003,"support foot drift")
		ck(gaze>.08,"gaze response")
	print("MARKET813 fps=",FPS," saved=",frames.size()," drift_mm=",drift*1000.," yaw_delta=",gaze," checks=",check_count," failures=",fail)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if fail else 0)
