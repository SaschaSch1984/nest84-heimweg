extends SceneTree
# Bridge probe only. Exercise the live actor factory without starting the
# main scene, opening a save or building the landscape.
const Main=preload("res://main.gd")
const Actor=preload("res://actors.gd")
const Figures=preload("res://figures813/e1_model.gd")
var failures:=0
var checks:=0

func _initialize():
	call_deferred("test_factory")

func ck(ok:bool,where:String):
	checks+=1
	if not ok:
		printerr("FAIL "+where)
		failures+=1

func test_factory():
	var g=Main.new()
	g.world=Node3D.new()
	root.add_child(g.world)
	g.actor_script=Actor
	g.soft_shadow=QuadMesh.new()
	g.a=Vector2(-126,46)
	g.grid.region=Rect2i(-135,40,20,20)
	g.grid.update()
	Figures.prepare()
	g.hero=g.make_actor("hero",g.a,1.,"hero")
	ck(g.hero.e1_role=="hero" and g.hero.e1_model!=null,"hero")
	g.theo=g.make_actor("theo",g.a+Vector2.RIGHT)
	ck(g.theo.e1_role.is_empty() and g.theo.e1_model==null,"Theo stays canine")
	var animal=g.make_actor(Main.Beasts.id(0),g.a+Vector2.DOWN)
	ck(animal.get_script()!=Actor and animal.kind==Main.Beasts.id(0),"bestiary keeps one-argument setup")
	for row in [["tailor814","woman","elske"],["bridge811","man","falk"],["patrol811","father","borik"],["test_kai","father","person"]]:
		g.new_npc(row[0],g.a+Vector2.LEFT,row[1],row[0])
		var actor=g.npcs[row[0]].ob
		ck(actor.e1_role==row[2] and actor.e1_model!=null,"sample "+row[0])
		ck(actor.figures813._id==row[0] and g.actor_pool.count(actor)==1,"one tagged instance "+row[0])
		ck(actor.position==Vector3(-127,0,46),"quay coordinates "+row[0])
		actor.pose(.016,false,0.)
	var old=g.npcs.test_kai.ob
	var old_mesh=old.rig.head.mesh
	g.new_npc("test_kai",g.a,"father","Werftmeister")
	var current=g.npcs.test_kai.ob
	ck(old.is_queued_for_deletion() and old not in g.actor_pool and not old.visible,"replacement releases prior NPC")
	await process_frame
	ck(not is_instance_valid(old) and g.actor_pool.size()==7 and g.world.get_child_count()==7,"one instance after frame")
	ck(current.rig.head.mesh==old_mesh,"cached geometry")
	var boat=Node3D.new()
	boat.name="Postkahn"
	g.world.add_child(boat)
	var pilot=Actor.new()
	boat.add_child(pilot)
	pilot.setup("father")
	ck(pilot.e1_role=="person" and pilot.e1_model!=null,"post boat pilot")
	ck(pilot.rig.head!=current.rig.head and pilot.rig.head.mesh==current.rig.head.mesh,"separate joints on shared geometry")
	g.world.free()
	g.free()
	print("E2 Kai factory checks=",checks," failures=",failures)
	quit(1 if failures>0 else 0)
