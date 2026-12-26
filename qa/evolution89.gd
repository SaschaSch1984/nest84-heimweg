extends SceneTree
# Isolated gameplay, profile and combat tests. Casts use real grimoire routes.
# Cooldowns and mana are reset between accepted casts to avoid waiting in real time.
var g
var c
var e
var failures=0
var checks=0
func _initialize():call_deferred("run")
func ck(ok,note):
	checks+=1
	if not ok:
		failures+=1
		if failures<=15:printerr("FAIL ",note)
func use(id):
	g.s.mp=g.maxmp()
	c.cooldowns.erase(id)
	ck(c.cast(id),"cast "+str(id))
func pair(a,b,n):
	for i in n:
		use(a if i%2==0 else b)
		use(b if i%2==0 else a)

func check_index():
	var n=0
	var maxlen=0
	for id in c.TOTAL:
		if c.kind(id)==1:
			ck(not e.supports(id) and e.options(id).is_empty(),"passive "+str(id))
			continue
		n+=1
		var rows=e.options(id)
		ck(rows.size()==4 and e.active(id)==0,"four options "+str(id))
		for row in rows:
			var partner=row.partner
			maxlen=maxi(maxlen,row.desc.length())
			ck(partner!=id and e.supports(partner),"example "+str([id,partner]))
			ck(e._link(id,partner)==row.key if row.key!=4 else c.base(partner)==5,"working example "+str([id,partner,row.key]))
			ck(row.count==0 and not row.ready and not row.active and row.need==(5 if row.key==4 else 3),"initial state")
	ck(n==1240 and maxlen<=74,"castable catalogue and description budget")
	for bad in [-1,1688,null,"105",105.0]:
		ck(not e.choose(bad,0) and e.options(bad).is_empty(),"invalid id")
	ck(not e.choose(105,-1) and not e.choose(105,5) and not e.choose(105,null),"invalid key")
	ck(not e.choose(105,1) and not e.choose(111,0) and not e.choose(525,0),"locked and unknown")
	print("Evolution catalogue ",n," arts with ",n*4," options, longest effect ",maxlen)

func check_unlocks():
	for id in [525,1050,1110,630,1066,0,1681,1081]:c.grant(id)
	g.s.mp=0.
	ck(not c.cast(105),"mana check")
	ck(not c.cast(1066) and e.pending.is_empty(),"no pair from failed cast")
	use(105)
	ck(not c.cast(105) and e.pending.size()==1,"cooldown check")
	e.tick(15.05)
	use(1050)
	ck(e.options(105)[0].count==0,"expired pair")
	e.clear()
	use(105)
	e.tick(15.)
	use(1050)
	ck(e.options(105)[0].count==1 and e.options(1050)[1].count==1,"15s boundary, both directions")
	ck(e.pending.is_empty(),"pair consumed")
	use(105)
	use(105)
	ck(e.options(105)[0].count==1,"same cast cannot pair")
	e.clear()
	pair(1050,105,2)
	ck(e.options(105)[0].ready and e.active(105)==0,"unlocked fire with no auto selection")
	pair(105,525,1)
	ck(e.options(105)[3].count==0 and not e.choose(105,4),"unselected fire form")
	e.clear()
	ck(e.choose(105,1) and e.title(105)=="Glutwolf","choose fire")
	pair(105,525,4)
	ck(e.options(105)[3].count==4 and not e.choose(105,4),"mastery threshold")
	pair(525,105,1)
	ck(e.options(105)[3].ready and e.active(105)==1,"earned hellhound")
	var active_pet=g.pacts.pack.back()
	ck(active_pet.id==105 and active_pet.ob.affinity==1,"fire wolf presentation")
	ck(e.choose(105,4) and e.title(105)=="Untoter Höllenwolf","hellhound")
	ck(active_pet.ob.affinity==1 and active_pet.mods.aspect==1,"existing summons keep their affinity")
	use(105)
	var hell=g.pacts.pack.back()
	ck(hell.ob.affinity==4 and hell.ob.dead and hell.ob.coat!=active_pet.ob.coat,"hellhound presentation")
	g.pacts.redress(105)
	ck(hell.ob.affinity==4 and active_pet.ob.affinity==1,"redress preserves each snapshot")
	e.clear()
	pair(105,1110,3)
	pair(105,630,3)
	ck(e.count_ready(105)==4,"all wolf forms")
	var old=e.data.duplicate(true)
	g.room="aula"
	c.bind()
	use(105)
	use(630)
	ck(e.data==old and not e.choose(105,0) and e.pending.is_empty(),"practice isolation")
	ck(g.pacts.pack.back().ob.affinity==0,"practice uses ordinary form")
	g.room=""
	c.bind()
	ck(c.level(105)>1 and c.in_book(105) and c.in_book(525),"base art retained")
	c.snapshot(0)
	ck(e.choose(105,0) and e.title(105)=="" and e.count_ready(105)==4,"restore original")
	c.restore(0)
	ck(e.active(105)==4,"grimoire set restores selected form")
	g.save_game()

func check_combat():
	g.transition("d10")
	g.saving=true
	var foe=g.units.back()
	ck(foe.id=="titan","titan target")
	for u in g.units:
		if u!=foe:u.hp=0
	g.a=foe.home+Vector2.DOWN*2.7
	g.face=Vector2.UP
	var models={}
	for key in 5:
		g.pacts.clear()
		g.battle._restore(foe)
		foe.recover=500.
		g.s.hp=g.maxhp()*.43
		var before=g.s.hp
		ck(e.choose(105,key),"wolf form "+str(key))
		use(105)
		var pet=g.pacts.pack.back()
		var ob=pet.ob
		models[ob.mesh_key]=true
		ck(ob.affinity==key and ob.rig.has("head") and ob.rig.has("torso"),"mesh "+str(key))
		for piece in ob.rig.values():
			if piece is MeshInstance3D:
				ck(piece.mesh.get_aabb().size.is_finite() and piece.mesh.get_aabb().size.length()<5.,"finite bounds")
		g.pacts._bolt(pet,foe,30.)
		ck(foe.hp<foe.maxhp,"pact damage")
		ck((foe.fire>0)==(key in [1,4]),"ignite "+str(key))
		ck((foe.slow>0.)==(key==2),"slow "+str(key))
		ck((g.s.hp>before)==(key in [3,4]),"life steal "+str(key))
	ck(models.size()==5,"five distinct wolf models")
	g.pacts.clear()
	# Verify non-pact branches via an actual warrior cast, including the second-stage form.
	for partner in [1050,1110,630]:
		e.clear()
		pair(0,partner,3)
	ck(e.choose(0,1),"warrior heat")
	e.clear()
	pair(0,525,5)
	ck(e.count_ready(0)==4,"warrior mastery")
	for key in range(1,5):
		g.battle._restore(foe)
		g.s.hp=g.maxhp()*.41
		var old=g.s.hp
		ck(e.choose(0,key),"warrior form")
		use(0)
		if key in [1,4]:ck(foe.fire>0,"burn from extra bolt")
		if key in [3,4]:ck(g.s.hp>old,"spell healing")
		if key==2:ck(foe.ice>0. and foe.ice<=.4,"boss frost")
	e.clear()
	pair(1681,630,3)
	ck(e.choose(1681,3),"fusion selection")
	g.s.hp=g.maxhp()*.4
	var last=g.s.hp
	use(1681)
	ck(g.s.hp>last,"fusion effect")
	var prev=e.data.duplicate(true)
	g.s.evolution89={"progress":{105:[100,-1,"3",9],525:[0,0,0,9],111:[3,3,3,5],99999:[3,3,3,5],630:[]},
		"selected":{105:4,525:4,111:1,99999:1,630:3,1050:"4"}}
	e.init_save(g)
	ck(e.data.progress=={105:[3,0,0,5],525:[0,0,0,0]} and e.data.selected=={105:4},"sanitized profile")
	g.s.evolution89=prev
	e.init_save(g)

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(1)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	c=g.codex
	e=c.evo
	check_index()
	check_unlocks()
	g.to_title()
	ck(FileAccess.file_exists("user://heimweg_e2_0816_1.sav"),"0.8.16 slot")
	await g.begin(-1)
	g.set_process(false)
	g.show_screen("")
	ck(e.active(105)==4 and e.count_ready(105)==4 and e.pending.is_empty(),"persistent progress only")
	check_combat()
	print("Evolution89 checks ",checks," failures ",failures)
	for bank in g.soundbanks:bank.stop()
	await create_timer(.2).timeout
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
