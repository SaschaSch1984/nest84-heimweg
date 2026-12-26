extends RefCounted
## Pure geometry, no Nodes, Resources, actors or save data in the archive.
## If the optional file is absent, actors.gd still has the procedural builder.
const PATH="res://figures813/e2_meshes.bin"
const MAGIC=0x32334648
const FORMAT=1
const MATERIALS=["mat","tailoring812","portrait812","silk","runes"]
static var baking:=false
static var _index:Dictionary={}
static var _checked:=false
static var _shared:Dictionary={}

static func prepare():
	if _checked or baking:return
	_checked=true
	if not FileAccess.file_exists(PATH):return
	var f:=FileAccess.open(PATH,FileAccess.READ)
	if not f or f.get_32()!=MAGIC or f.get_32()!=FORMAT:return
	var offset:=f.get_64()
	if offset<16 or offset>=f.get_length():return
	f.seek(offset)
	var catalog=f.get_var(false)
	if catalog is Dictionary:_index=catalog

static func _part(f:FileAccess,entry:Array,mat:Material)->ArrayMesh:
	var offset:int=entry[0]
	if offset in _shared:return _shared[offset]
	if entry[2]<1 or entry[2]>16777216 or entry[1]<=0 or entry[1]>16777216:return null
	f.seek(offset)
	var raw:=f.get_buffer(entry[1]).decompress(entry[2],FileAccess.COMPRESSION_ZSTD)
	if raw.size()!=entry[2]:return null
	var parts=bytes_to_var(raw)
	if not parts is Array or parts.size()!=3:return null
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,parts[0])
	mesh.surface_set_material(0,mat)
	# Private metadata points only to immutable geometry. No per-actor pose.
	for i in [1,2]:
		if parts[i]==null:continue
		var lod:=ArrayMesh.new()
		lod.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,parts[i])
		lod.surface_set_material(0,mat)
		mesh.set_meta(&"e2_mid" if i==1 else &"e2_far",lod)
	_shared[offset]=mesh
	return mesh

static func fetch(a):
	if baking or a.mesh_key.begins_with("outfit"):return
	prepare()
	if not _index.has(a.mesh_key):return
	var file:=FileAccess.open(PATH,FileAccess.READ)
	if file==null:return
	var slots:Array=[]
	var materials:Array=[a.mat,a.tailoring812,a.portrait812,a.silk,a.runes]
	for record in _index[a.mesh_key]:
		var part:=_part(file,record[4],materials[record[3]])
		if not part:return
		slots.append([record[0],record[1],record[2],part])
	a.stored[a.mesh_key]=slots
