extends SceneTree
# Loaded by regions816.py only, with disposable synthetic districts.
var count=0
var failed=0
func _initialize():call_deferred("run")
func ck(ok,label):
	count+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or not ProjectSettings.globalize_path("res://").begins_with(temp+"/"):
		quit(2)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	await g.begin(0)
	g.set_process(false)
	g.charts.book.owned.world=1
	var ar=g.arvenna
	ar.open()
	var seams=0
	for key in ar.catalog:
		ar.pick(key)
		for index in ar.current.gates.size():
			ar.choice=index
			var gate=ar.current.gates[index]
			seams+=1
			ar.launch()
			for i in [0,1,0]:
				if i==1:
					ar.at.y=-81.
					ar.tick(.03)
					ck(ar.loaded.size()==1,"evict")
					ar.at.y=0.
					ar.tick(.03)
				var block=ar.loaded[i]
				ck(block.get_meta("authored",false),gate.id+" fixture")
				var marker=block.get_node_or_null("Test/"+gate.id)
				ck(marker!=null,gate.id+" missing marker")
				if marker==null:continue
				ck(marker.get_parent().get_child_count()==1,"near cells only")
				ck(marker.global_position.length()<.015,"coincidence")
				var anchor=marker.get_node("Inland").global_position
				ck(anchor.distance_to(Vector3(0,0,12 if i==0 else -12))<.015,gate.id+" inland "+str(anchor))
			ar.leave()
	ck(seams==40,"all 40 directions")
	ck(ar.progress.surveyed.size()==20,"unique records")
	print("Regions 816 | ",count," checks | ",seams," directions | ",failed," failures")
	quit(0 if failed==0 else 1)
