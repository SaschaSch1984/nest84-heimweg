extends SceneTree
# Exhaustive, independent exercise of both spellbooks against a real titan.
# The separate UI, unlock and save tests are intentionally outside this loop.
var g
var p
var foe
var checks=0
var failed=0
var tested=0
var max_characters=0
var max_vertices=0
var _signatures={}
var _models={}
var _behaviours={}
var _names={}
var _powers={"power":1.,"heal":1.,"range":1.,"extra":0,"duration":1.}
func _initialize():call_deferred("run")
func ck(value,note):
	checks+=1
	if not value:
		printerr("FAIL ",note)
		failed+=1
func inspect_mesh(m):
	var ob=m.ob
	var count=0
	for part in ob.rig.values():
		if part is MeshInstance3D:
			ck(part.mesh!=null and part.mesh.get_surface_count()==1 and part.mesh.surface_get_material(0)!=null,"geometry "+str(m.id))
			if part.mesh!=null:
				count+=part.mesh.surface_get_array_len(0)
				var bounds=part.mesh.get_aabb()
				ck(bounds.position.is_finite() and bounds.end.is_finite() and bounds.size.length()<5.,"bounds "+str(m.id))
	max_vertices=maxi(max_vertices,count)
	ck(count>=100 and count<45000,"budget "+str(m.id)+" vertices "+str(count))
	_models[ob.form_id]=true
	_behaviours[m.key]=true
func reset():
	p.clear()
	p.passives([])
	g.battle._restore(foe)
	foe.recover=500.
	g.s.hp=g.maxhp()*.51
	g.s.mp=18
	g.a=foe.home+Vector2.DOWN*2.7
	g.face=Vector2.UP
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
	g.transition("d10")
	g.saving=true
	p=g.pacts
	foe=g.units.back()
	ck(foe.id=="titan","titan present")
	for u in g.units:
		if u!=foe:u.hp=0
	for c in [1,5]:
		for j in 7:
			var list=p.rows(c,j)
			ck(list.size()==15,"rows "+str([c,j]))
			for k in 15:
				reset()
				var id=105*c+15*j+k
				var row=list[k]
				ck(not _names.has(row.name),"name "+row.name)
				_names[row.name]=true
				ck(row.name.length()<=23 and row.desc.length()<=144 and row.tag.length()<=16,"label "+row.name)
				max_characters=maxi(max_characters,row.desc.length())
				g.codex.grant(id)
				if k in [6,7,8,9]:
					p.passives([id])
					p.tick(.03)
					ck(not p.cast(c,j,k,1,_powers),"no direct passive "+row.name)
				else:
					ck(p.cast(c,j,k,1,_powers),"cast "+row.name)
				ck(p.pack.size()==row.count,"count "+row.name)
				if p.pack.is_empty():continue
				var m=p.pack.front()
				var sig=m.key+"_"+str(m.element)
				ck(not _signatures.has(sig),"unique mechanics "+sig)
				_signatures[sig]=true
				inspect_mesh(m)
				for k2 in 50:
					p.tick(.06)
				ck(foe.hp<foe.maxhp,"contact "+row.name+" on "+str([c,j,k])+" at "+str(m.p)+" foe "+str(foe.p))
				if m.aura:
					ck(g.codex.level(id)>1,"active passive "+row.name)
					p.passives([])
					ck(p.pack.is_empty(),"unequip "+row.name)
				else:
					for pet in p.pack:pet.life=.01
					p.tick(.04)
					ck(p.pack.is_empty(),"expiry "+row.name)
				tested+=1
				if tested%8==0:await process_frame
	ck(_signatures.size()==210 and _names.size()==210,"both complete books")
	ck(_models.size()>=50 and _behaviours.size()>=36,"model and role variety")
	for key in p.SPECIAL:
		reset()
		ck(p.special(key,1.3),"fusion "+key)
		for index in 50:p.tick(.05)
		ck(foe.hp<foe.maxhp,"effect "+key)
	reset()
	g.a=foe.home+Vector2.DOWN*6.
	p.cast(1,0,0,1,_powers)
	ck(p.leash(7.,1.),"lightning")
	for index in 17:p.tick(.05)
	var before=foe.hp
	ck(p.pack.size()==2 and p.rewind(),"rewind")
	for index in 13:p.tick(.05)
	ck(foe.hp<before and p.pack[0].retreat.is_empty(),"travelling lightning")
	var ids=[111,112,113,114,531,532]
	for i in ids:g.codex.grant(i)
	p.passives(ids)
	p.cast(5,0,14,100,_powers)
	p.cast(1,3,14,100,_powers)
	for index in 6:p.tick(.04)
	ck(p.pack.size()==18,"6 familiars and 12 active")
	var slots=[]
	for m in p.pack:
		var pair=[m.aura,m.slot]
		ck(pair not in slots,"position "+str(pair))
		slots.append(pair)
	p.passives([])
	p.clear()
	ck(p.pack.is_empty() and p._fx.is_empty() and p._thread==null,"scene cleanup")
	ck(not p.leash() and not p.rewind(),"empty rewind")
	ck(not p.cast(0,0,0,0,{}) and not p.cast(1,7,0,0,{}) and not p.cast(1,0,15,0,{}),"index guard")
	# Profession multiplier, mastery choices and links between a Q wolf
	# and the new grimoire summons share the same combat and cleanup paths.
	var damage=[]
	for crafted in [false,true]:
		reset()
		g.codex.state.crafted.beast=crafted
		p.cast(1,0,0,1,_powers)
		for index in 23:p.tick(.04)
		damage.append(foe.maxhp-foe.hp)
	ck(damage[0]>0 and absf(1.25*damage[0]-damage[1])<=2,"25% harness "+str(damage))
	reset()
	g.codex.state.xp[111]=85
	p.passives([111])
	p.tick(.03)
	var link=p.pack[0]
	ck(link.mods.extra==0,"initial familiar")
	ck(g.codex.choose(111,2,1,false),"unlock passive echo")
	p.passives([111])
	ck(link.mods.extra==1 and p.pack.size()==1,"hot reload familiar")
	reset()
	p.cast(1,0,0,100,{"extra":1,"duration":1.8,"range":1.4})
	ck(p.pack.size()==3 and p.pack.front().charge>25.,"extra wolf and duration")
	reset()
	g.a=foe.home+Vector2.DOWN*8.
	g.battle._summon([1,0,0,1],10.)
	p.cast(5,0,0,1,_powers)
	var old=g.battle.spirits.back()
	ck(p.leash(),"hybrid link")
	for index in 16:
		g.battle._pet(old,.05)
		p.tick(.05)
	ck(old.path.size()>=7 and p.rewind() and not old.retreat.is_empty(),"Q history")
	p.pack[0].life=.001
	p.tick(.04)
	ck(p._thread==null,"disconnect expired leader")
	# The actual scene change must dispose both old and new creatures.
	g.transition("aula")
	ck(g.battle.spirits.is_empty() and p.pack.is_empty(),"portal")
	g.a=Vector2(0,-6.8)
	g.face=Vector2.UP
	p.cast(5,0,14,1,_powers)
	p.cast(1,0,0,1,_powers)
	for index in 28:p.tick(.05)
	ck(g.academy.hits>0 and g.academy.total>0,"training arena")
	var lanes={}
	for m in p.pack:
		if m.target!=null:lanes[m.target.school]=true
	ck(lanes.size()>1,"groups spread over dummies")
	p.clear()
	print("Pact checks ",checks," failures ",failed," attacks ",tested," bodies ",_models.size()," roles ",_behaviours.size()," longest text ",max_characters," peak vertices ",max_vertices)
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
