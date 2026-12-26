extends SceneTree
# Direct rig and cache regression checks. Runs with the dummy renderer and
# deliberately never opens a save slot or touches the player's configuration.
const Actor=preload("res://actors.gd")
const Fight=preload("res://fight.gd")
var checks:=0
var failures:=0
var peak_foe:=0
var peak_crowd:=0

func _initialize():
	call_deferred("run")

func check(condition:bool,what:String):
	checks+=1
	if not condition:
		failures+=1
		printerr("FAIL ",what)

func model(id:String,look:int):
	var ob=Actor.new()
	root.add_child(ob)
	ob.setup(id)
	if look:ob.life_style(look)
	return ob

func inspect(id:String,look:int=0):
	var actor=model(id,look)
	var cached=model(id,look)
	var key:String=actor.mesh_key
	var count:=0
	var pieces:=0
	for part in actor.rig:
		var obj=actor.rig[part]
		if not obj is MeshInstance3D:continue
		pieces+=1
		var m:Mesh=obj.mesh
		check(cached.rig[part].mesh==m,key+" shares "+part)
		check(m.get_surface_count()==1 and m.get_aabb().is_finite(),key+" mesh "+part)
		var data=m.surface_get_arrays(0)
		var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
		check(points.size()%3==0 and normals.size()==points.size(),key+" triangles "+part)
		count+=points.size()
		for i in points.size():
			if not points[i].is_finite() or not normals[i].is_finite() or normals[i].length_squared()<.86:
				check(false,key+" bad vertex "+part+" "+str(i))
				break
	check(pieces<=20,key+" mesh instances "+str(pieces))
	if id in Actor.VILLAGERS:
		peak_crowd=maxi(peak_crowd,count)
		check(count>=11000 and count<22000,key+" crowd budget "+str(count))
		check(actor.rig.head.mesh.surface_get_array_len(0)>5900,key+" portrait")
	if id in Fight.FOES:
		peak_foe=maxi(peak_foe,count)
		var cap:=80000 if id=="asgardfight" else 48000 if id=="dragon" else 26000
		check(count>=9500 and count<cap,id+" enemy budget "+str(count))
	if id in ["armor","crossbow"]:
		check(Actor.sentries.has(id) and Actor.sentries[id].get_aabb().is_finite(),id+" distant body")
	var motion:String={"slime":"crest","wolf":"jaw","theo":"ear1","horse":"tail","wraith":"veil","titan":"halo","dragon":"wing1","drake":"wing1","hatchling":"wing1"}.get(id,"head")
	var initial:Transform3D=actor.rig[motion].global_transform
	for i in 32:
		actor.pose(.05,i>=9 and i<23,.95-(i-17)*.09 if i>=17 and i<28 else 0.)
		for obj in actor.rig.values():
			if not obj.global_transform.is_finite() or obj.global_transform.basis.determinant()<.0001:
				check(false,key+" invalid pose "+str(i))
				break
	check(not initial.is_equal_approx(actor.rig[motion].global_transform),key+" motion "+motion)
	actor.free()
	cached.free()

func run():
	seed(86)
	for id in Fight.FOES:inspect(id)
	for id in ["theo","spirit","horse","drake","hatchling","asgard","mira","jorin","smith","lina1","hero"]:
		inspect(id)
	for id in Actor.VILLAGERS:
		for look in [0,5,10,15]:inspect(id,look)
	print("Bodies 0.8.6 checks ",checks," failures ",failures," peak enemy vertices ",peak_foe," peak crowd vertices ",peak_crowd)
	quit(1 if failures else 0)
