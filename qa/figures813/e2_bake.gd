extends SceneTree
# Offline only. Run after changes to actor geometry with HEIM_BAKE_E2=1.
# No user profiles, imports or shaders are serialized.
const Actor=preload("res://actors.gd")
const Model=preload("res://figures813/e1_model.gd")
const Cache=preload("res://figures813/e2_mesh.gd")
var index:Dictionary={}
var parts:Dictionary={}
var out:FileAccess
var tri=[0,0,0]
var faces=[0,0,0]
var errors:=0

func _initialize():call_deferred("run")

func compact(arr:Array,indices:PackedInt32Array):
	var remap:=PackedInt32Array()
	remap.resize(arr[0].size())
	remap.fill(-1)
	var used:=PackedInt32Array()
	for i in indices.size():
		var n:=indices[i]
		if n<0 or n>=remap.size():
			errors+=1
			return null
		if remap[n]<0:
			remap[n]=used.size()
			used.push_back(n)
		indices[i]=remap[n]
	var result:Array=[]
	result.resize(Mesh.ARRAY_MAX)
	for key in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV]:
		if arr[key]==null:continue
		var values=arr[key].slice(0,used.size())
		for j in used.size():values[j]=arr[key][used[j]]
		result[key]=values
	result[Mesh.ARRAY_INDEX]=indices
	return result

func write(mesh:Mesh,label:String,mat:int,levels:bool):
	var data:=mesh.surface_get_arrays(0)
	var check:=HashingContext.new()
	check.start(HashingContext.HASH_SHA256)
	check.update(var_to_bytes([mat,levels,data]))
	var signature:=check.finish().hex_encode()
	if parts.has(signature):return parts[signature]
	var tool:=SurfaceTool.new()
	tool.create_from(mesh,0)
	tool.index()
	data=tool.commit_to_arrays()
	var im:=ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES,data)
	var distance:Array=[data,null,null]
	if levels and data[Mesh.ARRAY_INDEX].size()>=270:
		im.generate_lods(60,25,[])
		var count:=im.get_surface_lod_count(0)
		if count:
			var surface=im.get_surface_arrays(0)
			for i in [1,2]:
				var level:=mini(count-1,0 if i==1 else (3 if label=="head" else 2))
				if i==2 and level==0:continue
				var ids:=im.get_surface_lod_indices(0,level)
				distance[i]=compact(surface,ids)
	for i in 3:
		var t=distance[i] if distance[i]!=null else (distance[1] if distance[1]!=null else data)
		tri[i]+=t[Mesh.ARRAY_INDEX].size()/3
		if label=="head":faces[i]+=t[Mesh.ARRAY_INDEX].size()/3
	var raw:=var_to_bytes(distance)
	var packed:=raw.compress(FileAccess.COMPRESSION_ZSTD)
	var entry:=[out.get_position(),packed.size(),raw.size()]
	out.store_buffer(packed)
	parts[signature]=entry
	return entry

func capture(a):
	if index.has(a.mesh_key):return
	var slots:=[]
	for row in a.stored[a.mesh_key]:
		var mat:=[a.mat,a.tailoring812,a.portrait812,a.silk,a.runes].find(row[3].surface_get_material(0))
		assert(mat>=0)
		slots.append([row[0],row[1],row[2],mat,write(row[3],row[0],mat,not a.baby and a.kind!="hero")])
	index[a.mesh_key]=slots
	a.stored.erase(a.mesh_key)

func run():
	if OS.get_environment("HEIM_BAKE_E2")!="1":
		print("Offline only. Set HEIM_BAKE_E2=1 to rebuild.")
		quit(2)
		return
	Cache.baking=true
	var path=Cache.PATH+".new"
	out=FileAccess.open(path,FileAccess.WRITE)
	out.store_32(Cache.MAGIC)
	out.store_32(Cache.FORMAT)
	out.store_64(0)
	for id in Actor.VILLAGERS+Actor.LINA+Actor.HOUSE+Actor.GHOULS+["mira","jorin","smith","innkeeper","ally0","ally1","ally2","elian","alva","hero"]:
		if id in ["armor","crossbow"]:continue
		var a=Actor.new()
		root.add_child(a)
		a.setup(id,"person")
		capture(a)
		if id in Actor.VILLAGERS:
			for n in range(1,16):
				a.life_style(n)
				capture(a)
				await process_frame
		a.free()
	for special in [["woman","elske",0],["man","falk",5],["father","borik",8]]:
		var a=Actor.new()
		root.add_child(a)
		a.setup(special[0],special[1])
		capture(a)
		if special[2]:
			a.life_style(special[2])
			capture(a)
		a.free()
	var offset=out.get_position()
	out.store_var(index)
	out.seek(8)
	out.store_64(offset)
	out.close()
	if not errors and DirAccess.rename_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(Cache.PATH))!=OK:errors+=1
	print("E2 archive rigs=",index.size()," distinct parts=",parts.size()," triangles=",tri," heads=",faces," errors=",errors)
	quit(1 if errors else 0)
