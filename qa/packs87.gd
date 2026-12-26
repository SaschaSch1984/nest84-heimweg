extends SceneTree
# Shipping fixture mondhain.json + a real seeded dragon roll. Always use an empty profile.
const P=preload("res://packs87.gd")
const C=preload("res://bestiary/catalog.gd")
var g
var checks=0
var failures=0
func ck(result,label):
	checks+=1
	if not result:
		failures+=1
		printerr("FAIL ",label)
	return result
func _initialize():call_deferred("run")
func data_tests():
	var book=P.new()
	var path=ProjectSettings.globalize_path("user://inbox")
	DirAccess.make_dir_recursive_absolute(path)
	var docs={
		"00.json":"{ bad",
		"10.json":String.chr(65279)+JSON.stringify({"format":"heimweg.pack/1","id":"my.pack","title":"A","regions":{"pass":{"dragon":0.0001},"riss":{"slime":0},"startwald":{"dragon":105},"other":{}},"gear":[{"id":"my.item","name":"Ähre"},null],"enemies":[{"id":"my.wolf","name":"Otto"},{"id":"my.wolf"},{"id":"hw011"},{"id":"my.err","drop_chance":100},{"id":"bad","drop":"../class.gd"}]}),
		"11.json":JSON.stringify({"format":"heimweg.pack/1","id":"my.pack","title":"B"}),
		"20.JSON":JSON.stringify({"id":"next","format":"heimweg.pack/1","regions":{"riss":{"slime":98},"ufer":{"slime":100.1}},"gear":[{"id":"my.item"}]}),
		"40.txt":"{}"
	}
	for fn in docs:
		var file=FileAccess.open(path.path_join(fn),FileAccess.WRITE)
		file.store_string(docs[fn])
		file.close()
	book.load_folder(path)
	ck(book.rules.riss.slime==0 and book.rules.pass.dragon==.0001 and book.rules.startwald.dragon==.0001 and book.rules.ufer.slime==100,"rule priority and invalid fallback")
	ck(book.included.size()==2 and book.included.get("10.json")=="A","ignore bad pack and duplicate")
	ck(book.gear.size()==1 and book.enemies.size()==1 and book.gear.front().name=="Ähre","BOM UTF-8 & IDs")
	ck(book.notes.size()>=10,"visible diagnostics")
	for v in [-1,0.00001,"1",INF,NAN,100.001,[],null]:ck(not book.percent(v),"bad pct "+str(v))
	for v in [0,.0001,.01,12.4321,100]:ck(book.percent(v),"valid pct "+str(v))
	for k in ["axe","ein.tk-1","abc_de"]:ck(book.valid_id(k),"valid "+k)
	for k in ["a","1xx","aa bla","new/abc","abc:ref","de\n",null,1]:ck(not book.valid_id(k),"bad id "+str(k))
func rolls():
	var w=g.wild86
	var p=g.packs87
	g.s.day=1
	g.s.hour=9.
	g.s.wild_seed=76954
	w.watch=w.period()
	var won=0
	for i in 1000000:
		if w.win(p.rules.startwald.dragon,i):won+=1
	ck(won==1 and w.win(0.0001,0) and not w.win(0.0001,1),"one ticket in a million")
	ck(w.win(100,999999) and not w.win(0,0),"boundary")
	var cell=Vector2i(-2,-3)
	var coord=Vector2(-85.79539,-128.1336)
	ck(w.region(coord)=="startwald","northern woods")
	var first=w.encounters(cell,coord)
	ck(first[0]==["dragon","dragon"] and first[1][0]=="slime","simultaneous seeded rare and slime")
	ck(first==w.encounters(cell,coord),"stable roll")
	var seen={}
	var all_good=true
	for n in 9:
		var at=Vector2.from_angle(PI*n/4.)*718. if n!=8 else Vector2(30,-123)
		var z=w.region(at)
		seen[z]=true
		var copy=p.rules[z].duplicate()
		p.rules[z]={"dragon":0,"slime":0}
		for count in 90:
			var list=w.encounters(Vector2i(n,count),at)
			if list.any(func(e):return P.family(e[1])!="other"):all_good=false
		p.rules[z]={"dragon":100,"slime":100}
		var duo=w.encounters(cell,at)
		ck(P.family(duo[0][1])=="dragon" and P.family(duo[1][1])=="slime","both at 100 in "+z)
		p.rules[z]=copy
	ck(seen.size()==9 and all_good,"no family bypass in normal pool")
	var dragons=0
	var wolves=0
	var wild=Vector2(-731,0)
	for i in 10000:
		var key=Vector2i(-4,i)
		if w.rolled(key,"dragon",p.rules.schlund.dragon):dragons+=1
		if w.rolled(key,"mondhain.frostwolf/spawn",15):wolves+=1
	ck(dragons>2300 and dragons<2700 and wolves>1300 and wolves<1700,"sampler "+str([dragons,wolves]))
	print("Dragon winners ",won,"/1000000    Feuertiegel ",dragons,"/10000    Frostwolf ",wolves,"/10000")
	ck(w.region(wild)=="schlund","fire sector")
	g.a=coord+Vector2(4,23)
	w.scout()
	var duo=g.units.filter(func(u):return u.get("cell86")==cell)
	print("Rare starter encounter ",duo.map(func(u):return [u.id,u.home]))
	ck(duo.size()>=2 and duo[0].id=="dragon" and P.family(duo[1].id)=="slime","real group")
	for u in duo:ck(w.region(u.home)=="startwald" and not w.safe(u.home) and not u.get("lured",false),"legal point")
	if duo.size()>=2:
		var dragon=duo.front()
		g.battle._damage(dragon,9999999,g.GOLD)
		var mark=dragon.pack86
		ck(g.s.wild_taken.has(mark),"slain mark")
		g.save_game()
		g.to_title()
		await g.begin(-1)
		g.set_process(false)
		w.scout()
		ck(g.s.wild_taken.has(mark) and not g.units.any(func(e):return e.get("pack86")==mark),"no reload reroll")
		g.s.hour=12.1
		w.scout()
		ck(not g.s.wild_taken.has(mark),"new watch")
func test_items():
	var ar=g.inv.arsenal
	var p=g.packs87
	for k in ["mondhain.frostwolf","mondhain.bernsteinschleim"]:
		var id=ar.lookup.get("user/"+C.extras[k].drop,-1)
		var chance=350000 if k.ends_with("wolf") else 250000
		ck(id>=0 and p.drops.get(k)==[id,chance],"linked reward "+k)
		if not p.drops.has(k):continue
		p.drops[k][1]=0
		ck(not p.reward(g,{"id":k}),"zero drop")
		p.drops[k][1]=1000000
		var field="wolf" if k.ends_with("wolf") else "slime"
		var count=g.s[field]
		g.battle.spawn(k,g.a+Vector2(3,0))
		var e=g.units.back()
		g.battle._damage(e,9999999,g.GOLD)
		ck(g.s[field]==count+1 and g.s.trophies.get(k)==1,"Mira & trophy "+k)
		ck(g.inv.have(id)==1 and not p.reward(g,e),"guaranteed single item "+k)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/") or FileAccess.file_exists("user://heimweg_e2_0816_1.sav"):
		quit(3)
		return
	data_tests()
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	print("Packs ",g.packs87.folder,"   ",g.packs87.included,"   ",g.packs87.notes)
	if not ck(C.extras.has("mondhain.frostwolf") and C.extras.has("mondhain.bernsteinschleim") and g.packs87.notes.is_empty(),"distributed pack"):
		quit(2)
		return
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.hud.action("pause")
	g.hud.action("packs87")
	ck(g.menu=="packs87","pause menu")
	g.hud.action("packs87:gear")
	ck(g.closet.tab==6,"workshop")
	g.hud.action("packs87:book")
	ck(g.menu=="fauna","book")
	g.show_screen("")
	await rolls()
	test_items()
	install_test()
	g.save_game()
	var original=FileAccess.get_file_as_bytes(g.FILE)
	g.s.deliberate_oversize="x".repeat(8388608)
	g.save_game()
	ck(g.latest_save.begins_with("Spielstand zu groß") and FileAccess.get_file_as_bytes(g.FILE)==original,"keep last readable save")
	g.s.erase("deliberate_oversize")
	for bank in g.soundbanks:bank.stop()
	await create_timer(.2).timeout
	print("Pack87 checks ",checks," failures ",failures)
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
func install_test():
	var p=g.packs87
	var actual=p.folder
	p.folder=ProjectSettings.globalize_path("user://stage")
	var target=p.folder.path_join("paket-dusk.json")
	var src=ProjectSettings.globalize_path("user://reserve.json")
	var item={"name":"Schattenfell","id":"dusk.chest","template":"hw1_armor_0_1"}
	var data={"format":"heimweg.pack/1","id":"dusk","gear":[item],"enemies":[{"name":"Kobold","model":"hw004","id":"dusk.wolf","habitat":"ufer","drop":"dusk.chest"}]}
	var f=FileAccess.open(src,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	g.show_screen("")
	root.files_dropped.emit(PackedStringArray([src]))
	ck(not FileAccess.file_exists(target),"no silent import")
	g.hud.action("packs87")
	root.files_dropped.emit(PackedStringArray([src]))
	ck(p.success and FileAccess.file_exists(target) and FileAccess.get_file_as_string(target)==JSON.stringify(data),"drop and copy")
	ck(p.pending.has("dusk") and not C.extras.has("dusk.wolf"),"stage until restart")
	data.gear[0].name="Manipuliert"
	f=FileAccess.open(src,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	root.files_dropped.emit(PackedStringArray([src]))
	ck(not p.success and not FileAccess.get_file_as_string(target).contains("Manipuliert"),"do not replace")
	data.id="second"
	data.gear[0].id="dusk.bad"
	data.gear[0].template="bad"
	data.enemies=[]
	f=FileAccess.open(src,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	root.files_dropped.emit(PackedStringArray([src]))
	ck(not p.success and not p.pending.has("second"),"bad blueprint")
	var next=P.new()
	next.load_folder(p.folder)
	ck(next.gear.size()==1 and next.enemies.size()==1 and next.gear[0].name=="Schattenfell","next boot")
	p.folder=actual
	g.show_screen("")
