extends SceneTree
var count=0
var failures=0
const Actor=preload("res://actors.gd")
const Portrait=preload("res://portrait.gd")
const Identity=preload("res://identity.gd")
func _initialize():call_deferred("run")
func check(passval,where):
	count+=1
	if not passval:
		print("FAIL ",where)
		failures+=1
func run():
	for data in [null,{},[],{"sex":"x","folk":"1"},{"sex":-1,"folk":999}]:
		var fixed=Identity.clean_profile(data,0)
		check(fixed.sex==0 and (fixed.folk==0 or fixed.folk==7),"sanitize")
	var actor=Actor.new()
	root.add_child(actor)
	actor.setup("hero")
	var max_tri=0
	var config={"portrait":Identity.preset(0),"cloak":1,"shirt":1}
	actor.outfit(config)
	var base=actor.rig.head.mesh.surface_get_arrays(0)
	var base_pos=base[Mesh.ARRAY_VERTEX]
	var base_h=hash(base)
	var memo=Time.get_ticks_msec()
	for i in range(1,8):
		config.boots=i
		config.armor=i%5
		config.cloak=i%7
		config.portrait.height=i%5
		actor.outfit(config)
		var changed=actor.rig.head.mesh.surface_get_arrays(0)
		check(base_pos==changed[Mesh.ARRAY_VERTEX],"cache")
		check(hash(changed)==base_h,"cache hash")
	print("cached 7 outfits total ms=",Time.get_ticks_msec()-memo)
	for key in ["eye","haircut","nose","face","beard","bristle","brow","mark","sex","folk"]:
		var meshes=[]
		for i in Identity.SHADES[key].size():
			config.portrait=Identity.preset(0)
			config.portrait[key]=i
			actor.outfit(config)
			var geo=actor.rig.head.mesh.surface_get_arrays(0)
			var h=hash(geo)
			if key=="bristle" and i==1:check(h==meshes[0],"ebony matches standard black hair")
			else:check(h not in meshes,key+"."+str(i))
			meshes.append(h)
			var p=geo[Mesh.ARRAY_VERTEX]
			var n=geo[Mesh.ARRAY_NORMAL]
			var c=geo[Mesh.ARRAY_COLOR]
			check(p.size()==n.size() and p.size()==c.size(),"matching array lengths")
			max_tri=max(max_tri,p.size()/3)
			var valid=true
			for j in p.size():
				if not p[j].is_finite() or not n[j].is_finite() or p[j].length()>1.:
					valid=false
					break
			check(valid,key+" finite")
			await process_frame
	for folk in 8:
		var features=[]
		for aspect in 3:
			config.portrait=Identity.preset(0)
			config.portrait.folk=folk
			config.portrait.aspect=aspect
			actor.outfit(config)
			var geo=actor.rig.head.mesh.surface_get_arrays(0)
			var code=hash(geo)
			check(code not in features,"distinct trait "+str([folk,aspect]))
			features.append(code)
			actor.pose(.05,false,0.)
			var tilt=actor.rig.lleg.rotation.z
			for i in 5:actor.pose(.03,false,0.)
			check(is_equal_approx(tilt,actor.rig.lleg.rotation.z),"steady stance")
			if folk in [4,5]:
				actor.saddle(true)
				check(not actor.rig.plume.visible,"hide tail riding")
				actor.saddle(false)
				check(actor.rig.plume.visible,"show tail after riding")
			await process_frame
	for i in 8:
		config.head=i
		config.portrait=Identity.preset(i%6)
		actor.outfit(config)
		var pos=actor.rig.head.mesh.get_aabb()
		check(pos.is_finite() and pos.position.y>-.6 and pos.end.y<1.,"helmet "+str(i))
		await process_frame
	check(Portrait._recent.size()<=4,"bounded cache")
	actor.queue_free()
	for id in ["mira","jorin","asgard","asgardfight","yuna","liora","sabela","elou","smith","mareva","hasko","innkeeper","tavia","ravna","elin","rike","teren","ally0","ally1","ally2","lina2","lina3","lina4"]:
		actor=Actor.new()
		root.add_child(actor)
		actor.setup(id)
		check(actor.rig.has("head") and actor.rig.head.mesh.get_aabb().is_finite(),"npc "+id)
		actor.queue_free()
		await process_frame
	print("Portrait QA ",count," checks ",failures," failures max head triangles ",max_tri)
	quit(failures)
