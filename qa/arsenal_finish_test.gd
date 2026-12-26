extends SceneTree
## godot --headless --path game --script /absolute/path/qa/arsenal_finish_test.gd
const Finish=preload("res://arsenal/finish.gd")
const Gear=preload("res://gear.gd")
const Actor=preload("res://actors.gd")
const Identity=preload("res://identity.gd")
var failures:=0
var coverage:=0
var pixels:=0

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,what:String)->void:
	if not ok:
		if failures<30:push_error(what)
		failures+=1

func verify_mesh(actor,d:Dictionary)->void:
	var outfit=Identity.starter([0,1,1,1],Identity.preset(0))
	if d.slot=="ring":
		outfit.ring_models=[[],[],[],[d],[],[],[],[],[],[]]
	else:
		outfit.arsenal={d.slot:d}
		outfit[d.slot]=int(d.look)
	actor.outfit(outfit)
	actor.pose(.05,true,.5)
	var tagged:=false
	for limb in actor.rig.values():
		if not limb is MeshInstance3D:continue
		var m=limb.mesh
		check(m.get_surface_count()==1,d.key+" draw count")
		check(m.surface_get_material(0) is ShaderMaterial,d.key+" surface")
		var arr=m.surface_get_arrays(0)
		var colors:PackedColorArray=arr[Mesh.ARRAY_COLOR]
		for color in colors:
			if roundi(color.a*32.)-20==Finish.FAMILIES.find(d.family):
				tagged=true
				break
	check(tagged,d.key+" "+d.part+" missing avatar component")

func verify_rings(actor,gear)->void:
	var ar=gear.arsenal
	var state={"worn":{},"rings":[],"tough":{},"hw_runes":{},"enchanted":{}}
	gear.g={"s":state}
	var outfit=Identity.starter([0,1,1,1],Identity.preset(0))
	actor.outfit(outfit)
	var left:int=actor.rig.larm.mesh.surface_get_array_len(0)
	var right:int=actor.rig.rarm.mesh.surface_get_array_len(0)
	# Keep all stones at the same facet count to compare the two hands.
	var metals:=["iron","bronze","gold","copper","silver","steel","mithril","thorn","rune","mist"]
	var rings:Array=state.rings
	for i in 10:
		var hand:=[]
		for j in 3:
			var id:int=ar.lookup["hw1_ring_0_%d@%s"%[j,metals[i]]]
			state.enchanted[id]=j
			state.hw_runes[ar.get_item(id).key]=[2]
			hand.append(id)
		rings.append(hand)
	state.rings=[rings[0],[],[],[],[],[],[],[],[],[]]
	ar.clothe(outfit)
	check(outfit.has("ring_models") and outfit.ring_models[0].size()==3,"finger mapping")
	actor.outfit(outfit)
	var three:int=actor.rig.larm.mesh.surface_get_array_len(0)-left
	check(three>0 and actor.rig.rarm.mesh.surface_get_array_len(0)==right,"left thumb isolation")
	state.rings=rings
	ar.clothe(outfit)
	check(outfit.ring_models[8][1].enchant==1 and outfit.ring_models[2][2].rune_color!="","jewellery effects")
	actor.outfit(outfit)
	check(actor.rig.larm.mesh.surface_get_array_len(0)==left+5*three,"left hand occupancy")
	check(actor.rig.rarm.mesh.surface_get_array_len(0)==right+5*three,"right hand occupancy")
	var coat=actor.rig.cape.mesh.surface_get_material(0)
	check(coat.get_shader_parameter("drape")==true,"cape animation")
	check(not coat.shader.get_shader_uniform_list().is_empty(),"material compiler")
	var same=actor.body
	actor.outfit(outfit)
	check(same==actor.body,"ring outfit cache")
	outfit.erase("ring_models")
	actor.outfit(outfit)
	check(actor.rig.larm.mesh.surface_get_array_len(0)==left and actor.rig.rarm.mesh.surface_get_array_len(0)==right,"rings removed")

func run()->void:
	var gear=Gear.new()
	var ar=gear.arsenal
	var count:int=ar.base_end-ar.start
	var atlas:Image
	check(ar.start==Finish.FIRST,"base ID mismatch")
	var seen:={}
	var actor=Actor.new()
	root.add_child(actor)
	actor.setup("hero")
	verify_rings(actor,gear)
	await process_frame
	for i in count:
		var b:Dictionary=ar.get_item(ar.start+i)
		if i%100==0:
			atlas=load("res://arsenal/icons/a%02d.png"%int(i/100)).get_image()
			if atlas.is_compressed():atlas.decompress()
		var layers:=Finish.mask(Finish.FIRST+i)
		check(layers.size()==192*192,b.key+" mask")
		if layers.is_empty():continue
		var available:=0
		for k in layers:available|=1<<(k&7)
		var profile:String=b.kind+"_"+str(int(b.weight))
		for id in ar.choices(b.base_id):
			if id==b.base_id:continue
			var d:Dictionary=ar.get_item(id)
			var target:=Finish.zones(d)
			check((target&available)!=0,b.key+" "+d.mat+" "+d.part)
			coverage+=1
			var key:String=profile+"_"+str(target)+"_"+d.part
			if seen.has(key):continue
			seen[key]=true
			var tile:=atlas.get_region(Rect2i(i%10*192,int(i%100/10)*192,192,192))
			var src:Image=tile.duplicate()
			Finish.apply(tile,d)
			var changed:=0
			for y in 192:
				for x in 192:
					var old:=src.get_pixel(x,y)
					var new:=tile.get_pixel(x,y)
					if old==new:continue
					changed+=1
					check(old.a==new.a,b.key+" silhouette")
					check((target&(1<<(layers[y*192+x]&7)))!=0,b.key+" mask leak")
			pixels+=changed
			check(changed>12,b.key+" "+d.part+" empty coating")
			var sample:=d.duplicate()
			sample.wear=0
			sample.rune_color=""
			verify_mesh(actor,sample)
			await process_frame
	actor.queue_free()
	await process_frame
	check(coverage==gear.ITEMS.size()-ar.base_end,"incomplete variant coverage")
	print("FINISH masks=",count," variants=",coverage," sampled components=",seen.size()," pixels=",pixels," errors=",failures)
	quit(1 if failures>0 else 0)
