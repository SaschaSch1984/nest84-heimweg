extends SceneTree
# Echte Angriffe und Geschosse gegen alle 100 Bestiariumsarten.
# XDG_DATA_HOME="$(mktemp -d /tmp/heimkampf.XXXXXXXX)" godot --headless --path game --script "$PWD/qa/bestiary_arsenal_test.gd"
const FIELD=Vector2(144,112)
var g
var b
var arm
var kinds={}
var materials={}
var used={}
var passed=0
var failed=0
var attacks=0

func _initialize():call_deferred("run")

func check(ok,note):
	if ok:passed+=1
	else:
		failed+=1
		printerr("FAIL ",note)

func settle():
	for step in 64:
		if b.jobs.is_empty():break
		b.tick(.048)

func equip(id):
	g.s.worn.weapon=id
	g.s.tough[id]=100
	g.inv.recount()
	b.hits=0
	b.blade_cd=0.0
	g.face=Vector2.UP
	return arm.current()

func exercise(data,number):
	var key=data.key
	var mat=data.mat
	var stock=int(g.s.hw_stock.get(mat,0))
	b.spawn(key,FIELD+Vector2.RIGHT)
	var u=g.units.back()
	check(u.id==key and u.species==b.Beasts.row(key) and u.label.begins_with(u.species[0]),key+" Modell und Name")
	check(u.species[6]==data.trophy and u.species[2]==data.zone,key+" Trophäe und Gebiet")
	check(arm.sources.get(key,"")==mat and arm.source_hint(key)==materials[mat],key+" Werkstoff im Bestiarium")
	var pool_size=g.actor_pool.size()
	var kills=g.s.kill
	# Beim Boss liegen die Ziele knapp jenseits der normalen Reichweite.
	var boss=b.Beasts.rank(key)=="Boss"
	var order=kinds.keys()
	for i in order.size():
		var kind=order[(number+i)%order.size()]
		var choices=kinds[kind]
		var id=choices[number%choices.size()]
		if g.inv.qty(id)==0:g.inv.deposit(id,1)
		var w=equip(id)
		used[id]=true
		check(w.mat!="" and w.kind==kind,key+" "+kind+" Werkstoffvariante")
		var final_hit=i==order.size()-1
		var dist=w.reach+.30 if boss else w.reach*.8
		u.p=FIELD+Vector2.RIGHT*dist
		u.home=u.p
		u.maxhp=100000
		u.hp=1 if final_hit else u.maxhp
		u.ice=60.
		u.anger=false
		b.attack()
		attacks+=1
		if kind in b.ArsenalCombat.SPEED:
			check(b.jobs.size()==1 and u.hp==(1 if final_hit else u.maxhp),key+" "+kind+" Abschuss")
		settle()
		check(b.hits==1 and (u.hp==0 if final_hit else u.hp>0 and u.hp<u.maxhp),key+" "+kind+" Treffer")
		check(b.jobs.is_empty() and g.actor_pool.size()==pool_size,key+" "+kind+" Projektil entfernt")
	check(u.hp==0 and not u.ob.visible and g.s.kill==kills+1,key+" genau ein Sieg")
	var new_stock=int(g.s.hw_stock.get(mat,0))
	check(new_stock==stock+1,key+" Beute "+mat)
	b._damage(u,999999,g.GOLD)
	check(g.s.hw_stock.get(mat,0)==new_stock,key+" keine doppelte Werkstoffbeute")
	check(g.s.trophies.get(key,0)==1 and g.s.kill==kills+1,key+" genau eine Trophäe")
	g.units.erase(u)
	g.actor_pool.erase(u.ob)
	u.ob.queue_free()

func legacy(key,mat):
	var old=int(g.s.hw_stock.get(mat,0))
	var count=g.s.get(key,0)
	b.spawn(key,FIELD+Vector2.RIGHT)
	var u=g.units.back()
	equip(kinds.bow[0])
	u.hp=1
	u.ice=60.
	b.attack()
	settle()
	check(g.s.get(key,0)==count+1 and u.hp==0,key+" alter Gegnerzähler")
	check(g.s.hw_stock.get(mat,0)==old+1 and not g.s.trophies.has(key),key+" eigene Beute")
	g.units.erase(u)
	g.actor_pool.erase(u.ob)
	u.ob.queue_free()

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
	await g.begin(0)
	g.set_process(false)
	g.optsound=false
	g.show_screen("")
	g.units.clear()
	g.blocks.clear()
	g.a=FIELD
	b=g.battle
	b.auto=false
	arm=g.inv.arsenal
	var sources=JSON.parse_string(FileAccess.get_file_as_string("res://arsenal/materials.json"))
	for m in sources.materials:materials[m.key]=m.name
	check(sources.beasts.size()==100,"100 Werkstoffquellen")
	for id in range(arm.start,arm.base_end):
		var d=arm.get_item(id)
		if d.slot!="weapon" or d.kind in kinds:continue
		kinds[d.kind]=arm.choices(id).slice(1)
		check(kinds[d.kind].size()>0,d.kind+" Werkstoffauswahl")
	check(kinds.size()==20,"20 Waffenarten")
	for i in 100:
		var data=sources.beasts[i]
		check(data.key==b.Beasts.id(i),"Quellenindex "+str(i))
		exercise(data,i)
		await process_frame
	for key in sources.specials:legacy(key,sources.specials[key])
	check(attacks==2000,"2.000 Angriffe")
	g.save_game()
	var saved=g.read_slot()
	check(saved.trophies.size()==100,"100 Trophäen gespeichert")
	check(saved.hw_stock==g.s.hw_stock,"Werkstoffe gespeichert")
	print("BESTIARY ARSENAL ",attacks," attacks, ",used.size()," item variants, ",passed," checks passed, ",failed," failures")
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if failed>0 else 0)
