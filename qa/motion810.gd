extends SceneTree
# Contact and recovery use the live battle. Always use an empty test profile.
const FIELD=Vector2(144.,112.)
const LIFE=100000
var g
var b
var u
var ids={}
var errors=0
var checks=0

func _initialize():call_deferred("run")
func check(ok,msg):
	checks+=1
	if not ok:
		errors+=1
		printerr("FAIL ",msg)

func prepare(kind):
	var id=ids[kind]
	g.a=FIELD
	g.face=Vector2.RIGHT
	g.s.worn.weapon=id
	g.s.tough[id]=100
	g.inv.recount()
	g.inv.dress()
	u.p=FIELD+Vector2.RIGHT*1.35
	u.home=u.p
	u.hp=LIFE
	u.maxhp=LIFE
	u.ice=60.
	u.anger=false
	b.hits=0
	b.blade_cd=0.
	b.haste=0.
	b.roll=0.
	b.auto=false

func timing():
	var gestures={}
	for kind in ids:
		prepare(kind)
		var hero=g.hero
		var cfg=hero.Motion.profile(kind)
		gestures[cfg[2]]=true
		check(hero.Motion.hand_weapon(hero)==kind,kind+" rig")
		b.attack()
		b.attack()
		check(b.jobs.size()==1 and u.hp==LIFE,kind+" no damage at wind-up")
		if b.jobs.is_empty():continue
		var t=b.jobs[0].wait
		check(t>0. and t<b.blade_cd and is_equal_approx(t,.30*cfg[1]/b.swing_speed),kind+" clock")
		b.tick(t-.001)
		check(u.hp==LIFE and b.hits==0,kind+" before contact")
		b.tick(.002)
		var remaining=u.hp
		check(remaining<LIFE and b.hits==1 and b.jobs.is_empty(),kind+" contact")
		check(hero.body.position.z<-.09 and hero.rig.rarm.rotation.x>.8,kind+" drive")
		check(u.has("recoil810") and u.p==u.home,kind+" visual recoil only")
		b.tick(.20)
		check(remaining==u.hp and b.hits==1 and not u.has("recoil810"),kind+" recovery")
	check(gestures.size()==4 and ids.size()==13,"all melee profiles")
	for hz in [15,30,60,144]:
		prepare("hammer")
		b.haste=5.
		b.attack()
		var t=b.jobs[0].wait
		for i in hz:
			b.tick(1./hz)
			if i+1<t*hz:check(b.hits==0,"early hammer at "+str(hz))
		check(b.hits==1 and b.jobs.is_empty(),"exactly one hammer at "+str(hz))

func cancellation():
	for event in ["evade","swap","retreat","dodge","broken"]:
		prepare("sword")
		b.attack()
		b.tick(.02)
		match event:
			"evade":u.p+=Vector2.RIGHT*10.
			"swap":g.s.worn.weapon=ids.axe
			"retreat":g.a=Vector2(105.,0.)
			"dodge":b.dodge()
			"broken":g.s.tough[ids.sword]=0
		b.tick(.32)
		check(u.hp==LIFE and b.hits==0 and b.jobs.is_empty(),event+" cancels pending contact")

func body():
	var h=g.hero
	var size=h.body.scale
	for dir in [Vector2.RIGHT,Vector2.DOWN,Vector2.UP,Vector2(-1,1).normalized()]:
		for i in 16:
			h.locomotion(.016,.14*dir,.255-.016*i,dir)
			h.pose(.016,true,0.)
			check(h.body.transform.is_finite(),"roll finite")
			if i==7:check(h.body.basis.y.y<0.,"roll inverted")
		h.locomotion(.07,Vector2.ZERO,0.,dir)
		h.pose(.07,false,0.)
		check(h.body.transform.basis.is_equal_approx(Basis.from_scale(size)) and abs(h.rig.larm.rotation.y)<.001,"roll release")
	h.locomotion(.08,Vector2(.42,.02),0.,Vector2.ZERO)
	h.pose(.08,true,0.)
	check(h.stride_speed>2. and h.push>0.,"acceleration")
	h.locomotion(.08,Vector2.ZERO,0.,Vector2.ZERO)
	h.pose(.08,false,0.)
	check(h.push<0.,"braking")
	var n=load("res://actors.gd").new()
	root.add_child(n)
	n.setup("mira")
	for i in 15:
		n.notice(.1,Vector2(1.,-1.))
		n.pose(.1,false,0.)
	check(n.noticed and n.eye_contact>.95 and n.look_yaw<-.4 and n.salutation==0.,"NPC gaze without greeting loop")
	n.notice(.1,Vector2(0.,-7.))
	n.notice(.1,Vector2(0.,-1.))
	check(n.salutation>0.,"NPC greets after return")
	n.queue_free()
	g.theo.pose(.21,true,0.)
	var ear=g.theo.rig.ear1.rotation
	g.theo.pose(.087,true,0.)
	check(g.theo.rig.ear1.rotation.distance_to(ear)>.01,"Theo ears animated")

func run():
	if not OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/"):
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		printerr("Bitte leeres Testprofil in /tmp verwenden.")
		quit(2)
		return
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	g.units.clear()
	g.blocks.clear()
	b=g.battle
	b.spawn("goblin",FIELD+Vector2.RIGHT)
	u=g.units.back()
	var a=g.inv.arsenal
	for i in range(a.start,a.base_end):
		var piece=a.get_item(i)
		if piece.slot=="weapon" and piece.kind in b.ArsenalCombat.ANGLES and not piece.kind in ids:
			ids[piece.kind]=i
			g.inv.deposit(i,1)
	timing()
	cancellation()
	body()
	print("MOTION 810 checks ",checks," failures ",errors)
	quit(1 if errors>0 else 0)
