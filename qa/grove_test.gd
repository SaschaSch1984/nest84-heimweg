extends SceneTree
var g
var errors=0
func _initialize():call_deferred("run")
func ck(value,id):
	if not value:
		print("FAIL ",id)
		errors+=1
func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	await g.begin(0)
	g.set_process(false)
	var before=g.landscape.obstacles.duplicate(true)
	var mark=Time.get_ticks_msec()
	g.polish.set_enabled(true)
	print('detail ms: ',Time.get_ticks_msec()-mark)
	var grove=g.landscape.get_node("Uferhain")
	var instances=0
	var faces=0
	for child in grove.get_children():
		var surf=child.multimesh.mesh if child is MultiMeshInstance3D else child.mesh
		var amount=child.multimesh.instance_count if child is MultiMeshInstance3D else 1
		instances+=amount
		for i in surf.get_surface_count():
			faces+=surf.surface_get_array_index_len(i)*amount/3
	print('Grove batches=',grove.get_child_count(),' instances=',instances,' tris=',faces, ' original-hidden=',g.polish.classic.size())
	for i in 6:
		var old=g.npcs["plant"+str(i)].ob
		ck(old.get_child(0).mesh is ArrayMesh,'herb on')
	for j in 3:
		g.polish.set_enabled(false)
		for node in g.polish.classic:ck(node.visible,'legacy')
		ck(not grove.visible,'off')
		for i in 6:
			var old=g.npcs["plant"+str(i)].ob
			ck(old.get_child(0).mesh is PrismMesh,'prism restored')
		g.polish.set_enabled(true)
		ck(grove.visible,'on')
		for node in g.polish.classic:ck(not node.visible,'no legacy')
	ck(g.landscape.obstacles==before,'obstacles')
	g.s.outdoor_detail=true
	g.enter("gilde")
	ck(not grove.visible,'indoors')
	g.leave()
	ck(grove.visible,'outside')
	for i in 6:
		var old=g.npcs["plant"+str(i)].ob
		ck(old.get_child(0).mesh is ArrayMesh,'herb restored')
	g.queue_free()
	await process_frame
	print('errors=',errors)
	quit(1 if errors else 0)
