extends SceneTree
# Test the companion controller with the campaign's actual model, animation, collar
# and hound state. Never run this script against a player's save directory.
const Walk=preload("res://ost/theo.gd")
const Actor=preload("res://actors.gd")
const Motion=preload("res://figures813/motion.gd")
const Nose=preload("res://nose.gd")
const Hound=preload("res://hound.gd")
var world=Node3D.new()
var hero=Node3D.new()
var a=Vector2.ZERO
var dog=Vector2.ZERO
var s={"theo_found":false,"dog":false,"day":8,"hour":9.,"weather":0,"saga":{},"paw_step":0,"outdoor_detail":true}
var hound=Hound.new()
var nose=Nose.new()
var theo
var road
var walk=Walk.new()
var room=""
var menu=""
var near=""
var track=""
var running=false
var moped
var saga
var age=0.
var route=[]
var npcs={}
var calls=0
var bad=0
var samples=0
var max_gap=0.
var max_step=0.
var old_slot
var free_mode=0
var loaded=false
func _initialize():call_deferred("run")
func riding():return false
func angle(p):return atan2(-p.x,-p.y)
func flat(p):return Vector2(p.x,p.z)
func v3(p):return Vector3(p.x,21.,p.y)
func freepoint(p):return Vector2(0,40) if free_mode==2 else p
func passable(_p):return free_mode==0
func solid(c):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=c
	return mat
func check(cond,label):
	calls+=1
	if not cond:
		bad+=1
		if bad<12:printerr("FAIL ",label)
func spawn():
	theo=Actor.new()
	world.add_child(theo)
	theo.setup("theo")
	theo.position=v3(dog)
	theo.visible=s.theo_found
	theo.figures813=Motion.new()
	theo.figures813.attach(self,theo)
	hound.g=self
	hound.init_save()
	nose.g=self
	nose.init_save()
	if s.theo_found:nose.dress()
	hound.spawn()
func place(d,side,dir):
	hero.position=road.pos(d,side)
	hero.rotation.y=angle(road.tangent(d)*dir)
	a=flat(hero.position)
func unit(d,side,dir,dt):
	var old=theo.position
	place(d,side,dir if dir!=0 else walk.heading)
	check(walk.tick(self,d,side,dir,dt),"active")
	check(theo.visible and (walk.handoff or theo.position==road.pos(walk.distance,walk.lateral)),"position")
	check(flat(theo.position)==dog,"flat position")
	check(absf(walk.lateral)<=road.width(walk.distance)+.0001,"width")
	var gap=theo.position.distance_to(hero.position)
	check(gap<=2.75,"gap")
	check(world.get_child_count()==2 and nose.decor.get_parent()==theo.rig.trunk,"single actor and gear")
	max_gap=maxf(max_gap,gap)
	max_step=maxf(max_step,old.distance_to(theo.position))
	samples+=1
func saved_dog():
	return var_to_bytes([s.theo_found,s.paw_step,s.dog,s.hund,s.saga.dog])
func checkpoint(d,side,dir):
	var file=FileAccess.open("user://theo_trial.bin",FileAccess.WRITE)
	file.store_var(s)
	file.close()
	var id=theo.get_instance_id()
	hound.clear()
	nose.clear()
	theo.free()
	# Leave may also be called after a scene has already been torn down.
	check(not walk.leave(self),"freed actor guarded")
	file=FileAccess.open("user://theo_trial.bin",FileAccess.READ)
	s=file.get_var(false)
	file.close()
	place(d,side,dir)
	dog=Vector2(1,.7)
	spawn()
	check(theo.get_instance_id()!=id,"fresh actor after reload")
	check(walk.enter(self,road) and flat(theo.position)==dog,"resume")
	check(saved_dog()==old_slot,"flags on resume")
	loaded=true
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if temp.is_empty() or not OS.get_user_data_dir().begins_with(temp+"/") or not "/theo/tmp." in temp:
		quit(3)
		return
	road=load("res://ost/achse.gd").new()
	root.add_child(world)
	world.add_child(hero)
	moped=self
	saga=self
	place(0,0,1)
	dog=a+Vector2(-1,.7)
	spawn()
	check(not walk.enter(self,road),"unfound")
	check(not walk.tick(self,0,0,1,.05) and not walk.leave(self),"inactive")
	check(not theo.visible and not s.theo_found and not hound.d.joined,"still locked")
	s.theo_found=true
	s.paw_step=3
	theo.visible=true
	nose.d.pack=2
	nose.d.collar=3
	nose.d.stage=4
	nose.d.day=s.day
	nose.dress()
	hound.spawn()
	hound.d.trip=2
	hound.d.clue=1
	hound.d.until=hound.now()+.4
	var keep=saved_dog()
	check(not walk.enter(self,road) and not walk.tick(self,0,0,1,.05),"away")
	check(not walk.leave(self) and saved_dog()==keep,"walk unchanged")
	hound.d.trip=-1
	hound.d.clue=0
	hound.d.started=s.day-1
	hound.d.due=0.
	hound.d.pets=s.day
	hound.d.love=28
	old_slot=saved_dog()
	var old_gate=theo.position
	check(walk.enter(self,road) and walk.enter(self,road),"enter and re-enter")
	check(theo.position==old_gate,"no gate teleport")
	var end:float=road.length()
	var dt=.05
	var step=5.15*dt
	for dir in [1.,-1.]:
		var steps=ceili(end/step)
		var init=theo.get_instance_id()
		var anim=theo.figures813.poses
		var seen=0
		for i in steps+1:
			var d=minf(end,i*step) if dir>0. else maxf(0.,end-i*step)
			var side=.32*sin(d*.084)
			unit(d,side,dir,dt)
			if i==steps/2:
				check(theo.get_instance_id()==init and theo.figures813.poses>anim,"animation and identity")
				var still=theo.position
				for pause in 80:unit(d,side,0.,dt)
				check(still.is_equal_approx(theo.position),"pause")
				s.day+=1
				hound.new_day(s.day)
				if dir<0.:
					checkpoint(d,side,dir)
					init=theo.get_instance_id()
			seen+=1
		check(theo.get_instance_id()==init and saved_dog()==old_slot,"one companion and same flags")
		print("TRIP ",dir," frames ",seen," current id ",init," resets ",theo.figures813.resets)
	check(loaded,"reload")
	var resets=theo.figures813.resets
	var before=theo.figures813.poses
	for dir in [1.,-1.]:
		for i in 501:
			var d=(i if dir>0. else 500-i)*7.1*.56
			unit(d,0.,dir,.56)
	check(theo.figures813.resets==resets and theo.figures813.poses>before+2000,"accelerated animation")
	print("FAST steps ",1002," poses ",theo.figures813.poses-before," resets ",theo.figures813.resets-resets)
	check(walk.leave(self) and not walk.leave(self),"leave")
	check(theo.visible and theo.position==v3(dog) and dog.distance_to(a)<=2.,"at gate")
	var id=theo.get_instance_id()
	for i in 45:
		age+=dt
		a.x-=.2
		running=true
		var moving=dog.distance_to(a)>1.65
		if moving:dog=dog.move_toward(a,dt*minf(17.,4.7*dog.distance_to(a)))
		theo.position=v3(dog)
		theo.pose(dt,moving,0.)
		hound.tick(dt)
	check(theo.get_instance_id()==id and dog.distance_to(a)<2. and not hound.away(),"city follow")
	for fallback in [1,2]:
		free_mode=fallback
		place(0.,0.,1.)
		walk.enter(self,road)
		walk.leave(self)
		check(dog.distance_to(a)<2.,"bounded fallback")
	check(saved_dog()==old_slot,"unchanged end")
	print("THEO checks ",calls," failures ",bad," samples ",samples," max gap ",max_gap," max step ",max_step)
	world.free()
	quit(1 if bad>0 else 0)
