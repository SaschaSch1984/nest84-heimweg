extends SceneTree
# Every prebuilt near surface is compared to the unindexed fallback, joint by joint.
const Actor=preload("res://actors.gd")
const Cache=preload("res://figures813/e2_mesh.gd")
var checked:=0
var failures:=0
var visited:={}
var parts:=0
var tiers:=0

func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
	checked+=1
	if not ok:
		if failures<12:printerr("FAIL "+msg)
		failures+=1

func validate(a):
	var k:String=a.mesh_key
	if k in visited:return
	visited[k]=true
	ck(Cache._index.has(k),"missing "+k)
	if k not in Cache._index:return
	var procedural:Array=Actor.stored[k]
	Actor.stored.erase(k)
	Cache.baking=false
	Cache.fetch(a)
	Cache.baking=true
	ck(Actor.stored.has(k),"read "+k)
	if not Actor.stored.has(k):return
	var baked:Array=Actor.stored[k]
	ck(procedural.size()==baked.size(),"parts "+k)
	for i in mini(procedural.size(),baked.size()):
		parts+=1
		var m:Mesh=procedural[i][3]
		var n:Mesh=baked[i][3]
		var label:=k+"."+str(procedural[i][0])
		ck(procedural[i].slice(0,3)==baked[i].slice(0,3),"joint "+label)
		ck(m.surface_get_material(0)==n.surface_get_material(0),"surface "+label)
		ck(m.get_faces()==n.get_faces(),"vertices "+label)
		var prev:int=n.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()
		for tier in [&"e2_mid",&"e2_far"]:
			if not n.has_meta(tier):continue
			tiers+=1
			var other:Mesh=n.get_meta(tier)
			var count:int=other.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()
			ck(count>0 and count<=prev and count%3==0 and other.get_aabb().size.is_finite(),"LOD "+label)
			ck(other.surface_get_material(0)==m.surface_get_material(0),"material "+label)
			prev=count
	Actor.stored.erase(k)

func run():
	Cache.prepare()
	Cache.baking=true
	for k in Actor.VILLAGERS+Actor.LINA+Actor.HOUSE+Actor.GHOULS+["mira","jorin","smith","innkeeper","ally0","ally1","ally2","elian","alva","hero"]:
		if k in ["armor","crossbow"]:continue
		var a=Actor.new()
		root.add_child(a)
		a.setup(k,"person")
		validate(a)
		if k in Actor.VILLAGERS:
			for n in range(1,16):
				a.life_style(n)
				validate(a)
				await process_frame
		a.free()
	for pair in [["woman","elske",0],["man","falk",5],["father","borik",8]]:
		var a=Actor.new()
		root.add_child(a)
		a.setup(pair[0],pair[1])
		validate(a)
		if pair[2]:
			a.life_style(pair[2])
			validate(a)
		a.free()
	ck(visited.size()==200 and Cache._index.size()==visited.size(),"catalog coverage")
	Cache.baking=false
	print("E2 archive rigs=",visited.size()," parts=",parts," distance surfaces=",tiers," checks=",checked," failures=",failures)
	quit(1 if failures>0 else 0)
