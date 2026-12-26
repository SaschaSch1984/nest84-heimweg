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
	await g.begin(0)
	g.show_screen("")
	g.optsound=false
	h=g.hud
	f=h.fauna
	press(KEY_F12)
	await process_frame
	await process_frame
	check(g.menu=="fauna","F12")
	check(not candidates().has("lure:hw001"),"city protection")
	for i in 200:
		var p=Vector2.from_angle(2.4*i)*166
		if not g.passable(p) or g.wild86.safe(p):continue
		var fine=true
		for j in 17:
			if not g.passable(p+Vector2.UP*j*.5):fine=false
		if fine:g.a=p;break
	print("loc ",g.a," ",g.bound," ",g.passable(g.a)," ",g.wild86.safe(g.a)," ",g.room)
	await process_frame
	await process_frame
	print(g.a," ",h.hot.size()," ",candidates());check(candidates().has("lure:hw001"),"outdoor lure")
	var marks=["hw001","hw048","hw051","hw074","hw100"]+Catalog.extras.keys()
	for mark in marks:
		h.action("fauna:select:"+mark)
		await process_frame
		await process_frame
		check(candidates().has("lure:"+mark),"lure control")
		for btn in h.hot.duplicate():
			if btn[1]=="lure:"+mark:
				h.down(-1,btn[0].get_center())
				break
		await process_frame
		check(g.menu=="","closed bestiary")
		var last=g.units.back()
		for u in g.units:
			if u.has("lured"):last=u;break
		print("Encounter ",mark," spawned ",last.id, " ",g.msg)
		check(last.id==mark and last.has("lured"),"lure spawn")
		g.battle._damage(last,999999,g.GOLD)
		check(g.s.trophies.get(mark,0)==1,"loot")
		press(KEY_F12)
	check(f.acquired==marks.size(),"all trophies")
	check(g.read_slot().trophies.size()==marks.size(),"saved")
	print("LURE ",ok," passed, ",bad," failed")
	g.started=false
	g.queue_free()
	await process_frame
	quit(1 if bad>0 else 0)
