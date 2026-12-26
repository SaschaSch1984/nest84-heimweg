extends SceneTree
const Starter=preload("res://starters812.gd")
var failures=0
var checks=0
func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
	return ok
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not DirAccess.get_files_at("user://").is_empty():
		quit(3)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var kinds=["sword","tome","bow","mace","greatsword","scythe","wand","dagger","spear","crossbow","staff","staff","rapier","staff","longbow","twin"]
	var ids=[]
	for i in kinds.size():
		var id=Starter.weapon(g.inv,i)
		ck(id not in ids,"own weapon %s"%i)
		ids.append(id)
		await g.begin(i)
		g.show_screen("")
		g.optsound=false
		var inv=g.inv
		var w=g.s.worn
		print("Start ",i," ",inv.label(id)," / ",w.get("offhand",-1)," / ",inv.carried()," of ",inv.capacity())
		ck(w.weapon==id and inv.qty(id)==1 and inv.carried()<=inv.capacity(),"weapon in inventory %s"%i)
		ck(w.has("offhand")== (i in [0,3]) and (not w.has("offhand") or w.offhand==inv.find("offhand",1)),"shield %s"%i)
		ck(w.has("quiver")== (i in [2,9,14]),"quiver %s"%i)
		if i:
			ck(inv.arsenal.get_item(id).kind==kinds[i],"kind %s"%i)
			ck(g.hero.outfit_data.get("arsenal",{}).get("weapon",{}).get("kind","")==kinds[i],"hero model %s"%i)
		ck(g.save_game(),"save %s"%i)
		var prev=w.duplicate(true)
		await g.begin(-1)
		g.show_screen("")
		ck(prev==g.s.worn and inv.qty(id)==1,"reload after class %s"%i)
		var b=g.battle
		g.optsound=false
		g.a=Vector2(420,-444)
		g.face=Vector2.RIGHT
		b.spawn("wolf",g.a+Vector2.RIGHT*1.35)
		var u=g.units.back()
		u.recover=7.
		var health=u.hp
		b.attack()
		var expected="arsenal_shot" if kinds[i] in ["tome","bow","wand","crossbow","staff","longbow"] else "melee810"
		if ck(b.jobs.size()==1 and b.jobs[0].kind==expected,"attack type "+kinds[i]):
			ck(b.jobs[0].item==id and health==u.hp,"contact pending "+kinds[i])
			for frame in 20:
				b.tick(.025)
				if b.jobs.is_empty():break
			ck(u.hp<health,"hit "+kinds[i])
	print("STARTER812 ",checks," checks, ",failures," failures")
	quit(int(failures>0))
