extends SceneTree
var szene
var gast
var fehler := 0
func _initialize(): call_deferred("lauf")
func check(ok,info):
	if not ok:
		fehler += 1
		print("FEHLER ",info," ",gast.position)
func taste(k):
	var e := InputEventKey.new()
	e.keycode=k
	e.pressed=true
	szene._input(e)
func gehe(x,z,h=56.0):
	var punkt := Vector2(x,z-256)
	for i in 550:
		var weg:Vector2 = punkt-Vector2(gast.position.x,gast.position.z)
		if weg.length()<.13:
			szene.ziel = Vector2.ZERO
			check(absf(gast.position.y-h)<.15,punkt)
			return
		szene.ziel=weg.normalized()
		await physics_frame
	check(false,punkt)
func lauf():
	szene=load(get_script().resource_path.get_base_dir().path_join("test.tscn")).instantiate()
	root.add_child(szene)
	gast=szene.gast
	szene.auto=true
	for i in 4:
		if i==1: taste(KEY_N)
		if i==2: taste(KEY_R)
		if i==3: taste(KEY_L)
		taste(KEY_HOME)
		await physics_frame
		taste(KEY_E)
		check(szene.brief=="","Fernabholung")
		await gehe(0,-22)
		await gehe(0,-4)
		await gehe(-6,-4)
		taste(KEY_E)
		check("gesperrt" in szene.brief,"Sperre")
		taste(KEY_T)
		check(szene.brief=="","Freigabe")
		taste(KEY_E)
		check("Entwarnung" in szene.brief,"Nachtrag")
		taste(KEY_T)
		szene.ziel=Vector2.UP
		for j in 18: await physics_frame
		check(gast.position.z> -260.2,"Pult")
		await gehe(-6,6)
		await gehe(12,6)
		await gehe(12,-2)
		await gehe(12,6)
		await gehe(0,6)
		await gehe(0,13)
		await gehe(-14,13)
		await gehe(-14,-12,60)
		await gehe(9,-12,60)
		taste(KEY_E)
		check("Zinnen" in szene.brief and szene.ort.a03_abholen(gast.position,12)=="","Oberdeck")
		var ray := PhysicsRayQueryParameters3D.create(szene.auge.global_position,szene.get_node("a03_Fernzeichen").position)
		ray.exclude=[gast.get_rid()]
		check(gast.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),"Sicht")
		check((szene.ort.a03_mara.position.x==12)==szene.nacht,"Schicht")
		szene.ziel=Vector2.UP
		for j in 45: await physics_frame
		check(gast.position.z> -270.3 and gast.position.y>59.9,"Brüstung")
		await gehe(9,-12,60)
		await gehe(-14,-12,60)
		await gehe(-14,13)
		print("Nacht ",szene.nacht," Regen ",szene.regen.visible," Voll ",szene.voll," Fehler ",fehler)
	quit(1 if fehler else 0)
