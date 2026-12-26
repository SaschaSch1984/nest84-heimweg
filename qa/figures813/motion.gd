extends SceneTree
# End-to-end and analytic checks. Only the QA fixture calls a pose without simulation.
var g
var checks:=0
var failures:=0
const DT=1./60.
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		if failures<12:printerr("FAIL ",label)
		failures+=1
func simulate(a,fps:int):
	a.position=g.v3(Vector2(-2.16,12.))
	a.rotation.y=0.
	a.figures813.release()
	a.pose(1./fps,false,0.)
	var start:float=a.step
	for i in fps*2:
		a.position.z=12.-2.32*(i+1)/(fps*2.)
		a.pose(1./fps,true,0.)
		ck(a.body.transform.is_finite() and a.rig.rshin.transform.is_finite(),"finite knees")
	return a.step-start

func distance_checks(a):
	for fps in [24,30,60,120]:
		ck(absf(simulate(a,fps)-2.*TAU)<.0001,"same distance at "+str(fps))
	var s=a.step
	for n in 30:a.pose(DT,true,0.)
	ck(a.step==s and a.pace<.001,"blocked walker")
	var previous=a.figures813.resets
	a.position.x+=28.
	a.pose(DT,true,0.)
	ck(a.step==s and a.figures813.resets==previous+1 and a.pace==0.,"teleport")
	a.position.x-=28.
	a.pose(DT,true,0.)
	var clock=a.clock
	a.pose(0.,true,0.)
	ck(a.step==s and a.clock==clock,"paused pose")
	a.position.z-=.125
	a.pose(.48,true,0.)
	ck(a.step==s and a.pace==0.,"time discontinuity")
	var old=a.step
	for j in 35:
		a.rotation.y+=.045
		a.position+=a.basis.z*-.021
		a.pose(DT,true,0.)
		ck(a.body.global_transform.is_finite() and a.step>=old,"turn continuity")
		old=a.step
	# Stop at different points in the cycle. Test both toes in world space.
	var largest=0.
	for count in 42:
		a.rotation.y=0.
		a.position=g.v3(Vector2(-2.16,12.))
		a.figures813.release()
		a.pose(DT,false,0.)
		for j in 48+count:
			a.position.z-=.027
			a.pose(DT,true,0.)
		var leg="rfoot" if a.figures813.support()==0 else "lfoot"
		var foot=a.rig[leg]
		var xyz=foot.global_position
		var forward=foot.global_basis.z
		a.rotation.y=.72
		for j in 27:
			a.pose(DT,false,0.)
			var delta=xyz.distance_to(foot.global_position)
			largest=maxf(largest,delta)
			ck(delta<.003 and forward.distance_to(foot.global_basis.z)<.001,"contact "+str(count))
	print("Foot contact 42 stops, peak 3D delta mm=",largest*1000.)

func bands(a):
	var core=a.figures813
	var p=g.flat(a.position)
	for reduced in [false,true]:
		g.s.outdoor_detail=not reduced
		g.polish.set_enabled(not reduced)
		var edges=[]
		var prev=-1
		var last=core.phase()
		for n in 721:
			var d=absf(n-360)*.1
			a.position.z-=.018
			g.a=g.flat(a.position)+Vector2(d,0.)
			a.pose(DT,true,0.)
			var phase=core.phase()
			ck(phase>=last and phase-last<.15 and a.rig.lleg.transform.is_finite(),"no camera jump")
			if core.lod!=prev:
				edges.append(core.lod)
				prev=core.lod
			last=phase
		ck(edges==[2,1,0,1,2],"approach and retreat "+str(edges))
		var limit=23. if reduced else 30.
		var count=0
		for k in 60:
			g.a=g.flat(a.position)+Vector2(limit+.28*(1 if k%2 else -1),0.)
			a.pose(DT,false,0.)
			if prev!=core.lod:count+=1
			prev=core.lod
		ck(count==0,"boundary jitter")
		var before=core.poses
		var start=core.phase()
		for i in 60:
			a.position.z-=.02
			a.pose(DT,true,0.)
		ck(core.poses-before<30 and core.phase()>start+6.,"distant cadence and distance")
		a.position=g.v3(p)
	g.s.outdoor_detail=true
	g.polish.set_enabled(true)
	g.a=p

func road():
	var w=g.roadfolk
	g.s.hour=8.-8./300.
	g.a=Vector2(1.,16.)
	w.tick(.05)
	var x=w.horse
	var key=g.npcs.bridge811.ob
	var s=g.npcs.patrol811.ob
	ck(x.visible and key.visible and s.visible,"guard group and horse")
	var start=x.figures813.phase()
	var travelled:=0.
	for i in 120:
		var old=x.position
		g.s.hour+=DT/300.
		w.tick(DT)
		travelled+=g.flat(old).distance_to(g.flat(x.position))
		ck(x.rig.head.global_transform.is_finite(),"mounted movement")
	ck(absf(x.figures813.phase()-start-TAU*travelled/2.22)<.0002,"actual horse displacement")
	ck(key.figures813!=s.figures813 and key.figures813.phase()!=s.figures813.phase(),"independent pace")
	g.s.hour=9.
	g.a=Vector2(-1.,28.)
	g._process(.03)
	var frozen=[g.s.hour,key.step,key.clock,key.position,x.step,x.clock]
	g.show_screen("bag")
	for i in 90:g._process(DT)
	ck(frozen==[g.s.hour,key.step,key.clock,key.position,x.step,x.clock],"menu pause")
	g.show_screen("")
	g._process(.03)
	ck(g.s.hour>frozen.front() and key.step>frozen[1],"resume")
	var ids=g.npcs.keys()
	for k in ids:
		var n=g.npcs[k]
		if n.item or not "figures813" in n.ob:continue
		ck(n.ob.figures813!=null and n.ob.kind!="","attached "+str(k))
	print("NPC dictionary size=",ids.size()," moving horse m=",travelled)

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
	g.a=Vector2(-1.,10.)
	var a=g.npcs.bridge811.ob
	distance_checks(a)
	bands(a)
	road()
	print("MOTION813 checks=",checks," failures=",failures)
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
