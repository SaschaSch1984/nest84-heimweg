extends SceneTree
# Nur die vier Teilzellen der Westzufahrt in einem leeren Testbaum.
var strecke = Node3D.new()
var basis = "res://arvenna/a04/bau/cells/"
var figur = CharacterBody3D.new()
var fehler = 0
func _initialize():
	call_deferred("a04_start")

func a04_laden(x):
	for z in ["m31","m30"]:
		var id="a04_"+str(x)+"_"+z
		if strecke.has_node(id):
			fehler+=1
			return
		strecke.add_child(load(basis+id+".tscn").instantiate())

func a04_entladen(x):
	for z in ["m31","m30"]:
		strecke.get_node("a04_"+str(x)+"_"+z).free()

func a04_gehen(x):
	for i in 240:
		var rest=x-figur.position.x
		if abs(rest)<.02:return
		figur.velocity=Vector3(clampf(rest,-.2,.2)*60,-3,0)
		figur.move_and_slide()
		await physics_frame
		if not figur.is_on_floor() or abs(figur.position.y-45)>.02:
			print("Boden ",x," ",figur.position)
			fehler+=1
			return
	fehler+=1

	print("Ziel ",x," ",figur.position)
func a04_start():
	root.add_child(strecke)
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.height=1.8
	col.shape.radius=.34
	col.position.y=.9
	figur.add_child(col)
	root.add_child(figur)
	a04_laden(106)
	await physics_frame
	await physics_frame
	for z in [509.4,512,514.6]:
		figur.position=Vector3(-6386,45.01,z)
		await a04_gehen(-6394)
		a04_laden(105)
		await physics_frame
		await a04_gehen(-6411)
		a04_entladen(106)
		await physics_frame
		await a04_gehen(-6417)
		a04_laden(106)
		await physics_frame
		await a04_gehen(-6394)
		a04_entladen(105)
		await physics_frame
		await a04_gehen(-6386)
		var count=strecke.find_children("*","StaticBody3D",true,false).size()
		if count!=2:fehler+=1
		print("P03 Z ",z," zurück ",figur.position," Körper ",count)
	print("Zellwechsel Fehler ",fehler)
	quit(int(fehler>0))
