extends SceneTree
## Isolated scenery test. Loads no character, creates no save.
const Land=preload("res://land.gd")
const Grove=preload("res://land_grove.gd")
var errors:=0
var checks:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,name:String):
	checks+=1
	if not ok:
		print("FAIL forest ",name)
		errors+=1

func sample(land,cell:Vector2i):
	var job:=Land.StreamJob.new()
	job.cell=cell
	job.elevation=land._heights
	job.paths=land._roads
	job.forest=land._tree_cells.get(cell,[])
	job.bake()
	return job

func run():
	var land:=Land.new()
	root.add_child(land)
	land.set_process(false)
	var before:=land.obstacles.duplicate()
	var trees:=0
	var harbor_trees:=0
	var quay:=Rect2(-152.,-13.,55.,72.)
	for cell in land._tree_cells:
		var records:Array=land._tree_cells[cell]
		trees+=records.size()
		for record in records:
			var trunk:Vector3=record[1].origin
			if quay.has_point(Vector2(trunk.x,trunk.z)):harbor_trees+=1
		if land._lod[cell].mesh.surface_get_array_index_len(0)!=records.size()*6:
			check(false,"distant count")
			break
	check(trees==11627,"silhouettes including Westkai clearance")
	check(harbor_trees==0,"dry docks and basin stay clear")
	var grove:=Grove.new().create(land)
	grove.visible=false
	land.add_child(grove)
	check(not land._forest_active,"low")
	land.stream(Vector2(434,152))
	var lake:=Vector2i(13,4)
	var j=sample(land,lake)
	check(j.batches.size()==11,"plant prototypes")
	check(j.batches==sample(land,lake).batches,"deterministic")
	check(j.batches[7].size()>0,"field")
	check(j.batches[9].size()>0,"minerals")
	land._commit_job(j)
	if not land._loaded.has(lake):
		check(false,"commit")
		quit(1)
		return
	for profile:bool in [true,false,true]:
		grove.visible=profile
		check(land._forest_active==profile,"profile")
		for n in land._loaded[lake].get_children():
			var kind:int=n.get_meta(&"forest_kind")
			check(n.visible==(profile or kind<7),"cull")
			if not n.visible:continue
			check(n.multimesh.mesh==(land._enhanced[kind] if profile else land._prototypes[kind]),"shared mesh")
			check(n.multimesh.instance_count==j.batches[kind].size(),"preserve instances")
	land.visible=false
	grove.visible=false
	land.visible=true
	check(not land._forest_active,"switch while indoors")
	grove.visible=true
	check(land._enhanced[1].surface_get_material(1)!=land._enhanced[2].surface_get_material(1),"different oak palettes")
	for state:Vector2 in [Vector2(1.,0.),Vector2(0.,1.),Vector2.ZERO]:
		land.forest_weather(state.x,state.y)
		for mat in land._canopy_materials:
			check(is_equal_approx(mat.get_shader_parameter("winter"),state.x),"winter")
			check(is_equal_approx(mat.get_shader_parameter("wet"),state.y),"rain")
	check(before==land.obstacles,"obstacles")
	land.stream(Vector2.ZERO)
	check(not land._loaded.has(lake),"unload")
	if land._lod.has(lake):check(land._lod[lake].visible,"restore silhouettes")
	land.queue_free()
	await process_frame
	print("Forest810 trees=",trees," checks=",checks," failures=",errors)
	quit(1 if errors else 0)
