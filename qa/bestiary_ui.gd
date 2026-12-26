extends SceneTree
const Catalog=preload("res://bestiary/catalog.gd")
var g
var h
var f
var ok:=0
var bad:=0

func _initialize():
	call_deferred("run")
func press(key):
	var e=InputEventKey.new()
	e.keycode=key
	e.pressed=true
	h._input(e)
func check(test,note):
	if test:
		ok+=1
	else:
		print("FAIL ",note)
		bad+=1
func candidates():
	return h.hot.map(func(p):return p[1])
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	if not g.inspect_slot(1).is_empty():
		quit(3)
		return
	g.optsound=false
	g.s={"talked":false,"day":1,"hour":9.0,"theo_found":true,"trophies":{"hw021":2,"hw044":3}}
	g.saving=true
	g.started=true
	g.menu="pause"
	h=g.hud
	f=h.fauna
	press(KEY_F12)
	await process_frame
	await process_frame
	check(g.menu=="fauna","F12")
	check(f.entries.size()==Catalog.count(),"catalog size")
	check(candidates().has("fauna:rank:4")==not Catalog.extras.is_empty(),"packages tab visibility")
	check(f.acquired==2,"trophies")
	check(f.viewport.world_3d!=g.get_world_3d(),"world isolation")
	print("Controls ",candidates())
	check(candidates().has("fauna:select:hw001"),"click targets ready")
	check(not candidates().has("lure:hw001"),"city protection")
	g.a=Vector2(321,320)
	await process_frame
	await process_frame
	check(candidates().has("lure:hw001"),"outdoor lure")
	g.room="d1"
	await process_frame
	await process_frame
	check(not candidates().has("lure:hw001"),"dungeon no lure")
	for i in Catalog.count():
		check(f.selected==Catalog.id(i),"page "+str(i))
		h.action("fauna:strike")
		for _j in 18:
			f.tick(h,.05)
			check(f.lens.size>.01 and is_finite(f.lens.size),"valid lens")
		await process_frame
		press(KEY_RIGHT)
	check(f.selected=="hw001","loop")
	press(KEY_LEFT)
	check(f.selected==Catalog.id(Catalog.count()-1),"backwards")
	press(KEY_A)
	var angle=f.angle
	press(KEY_D)
	check(f.angle>angle and not f.turning,"manual rotation")
	h.action("fauna:turn")
	check(f.turning,"automatic rotation")
	h.action("fauna:page:1")
	check(f.selected=="hw001","page loop")
	var counts=[100,72,20,8,0]
	for k in Catalog.extras:
		counts[0]+=1
		counts[4]+=1
		counts[f.RANKS.find(Catalog.rank(k))]+=1
	for i in (4 if Catalog.extras.is_empty() else 5):
		h.action("fauna:rank:"+str(i))
		check(f.entries.size()==counts[i],"rank "+str(i))
		if i==4:
			for k in Catalog.extras:
				h.action("fauna:select:"+k)
				check(f.selected==k and f.actor.kind==k and f.actor.mesh_key==Catalog.extras[k].model,k+" model")
				check(is_equal_approx(f.actor.scale.x,Catalog.stats(k)[7]),k+" scale")
	for i in 8:
		h.action("fauna:area:1")
		check(f.entries.size()>0 and f.zone==i+1,"region "+str(i))
	h.action("fauna:area:0")
	h.action("fauna:select:hw074")
	check(f.selected=="hw074","select")
	press(KEY_F12)
	g.set_process(false)
	h.visible=false
	await process_frame
	check(g.menu=="" and f.viewport==null and f.actor==null,"close")
	press(KEY_F12)
	check(f.selected=="hw074" and g.menu=="fauna","reopen")
	press(KEY_ESCAPE)
	check(g.menu=="" and f.viewport==null,"Esc")
	g.started=false
	g.queue_free()
	await process_frame
	print("BOOK ",ok," passed, ",bad," failed")
	quit(1 if bad>0 else 0)
