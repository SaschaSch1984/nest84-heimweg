extends RefCounted
## QA-only geometry trace for software rendering. No notes or state in the game save.
var _out:String
var _binary:FileAccess
var _meta:FileAccess
var _catalog:Dictionary={}
var _mapped:Dictionary={}
var _cursor:=0
var _frame:int=0
var _width:int
var _height:int
var _eye:Vector3
var _limit:float
var _forward:Vector3
var _right:Vector3
var _up:Vector3
var _tanx:float
var _tany:float
var _mat_cache:Dictionary={}
const OMIT=["air810","land_air","land_flight","lantern810","precip810","traces810","grove_skyline"]
const FUR_KEYS=["tint","morph","weather","ground","height","markings","surface_kind","diet_color","growth","wound","night","aged","legend","lod","broken","side","scar","mask","fracture","head"]
const PARAMS={
	"look_coat":FUR_KEYS,
	"people_face":["expression","origin_y","fiber_phase","fine"],
	"people_weave":["dye","nap","bias","fine"],
	"beasts_mark":["anchor","bounds","sign_x","rank","plated","relief","coverage"],
	"visual_weather":["drape","gear_only","weather","mud_height","lod","patina","spirit","inscription"],
	"grove_leaves":["foliage_tint","wet","winter","frost"]
}
func begin(directory:String,width:int=640,height:int=420)->void:
	assert(directory.is_absolute_path() and not directory.begins_with("user://") and not directory.begins_with("res://"))
	DirAccess.make_dir_recursive_absolute(directory)
	_out=directory
	_width=width
	_height=height
	_binary=FileAccess.open(directory.path_join("meshes.bin"),FileAccess.WRITE)
	_meta=FileAccess.open(directory.path_join("frames.jsonl"),FileAccess.WRITE)
	assert(_binary and _meta)
func finish()->void:
	_binary.close()
	_meta.close()
	var index=FileAccess.open(_out.path_join("catalog.json"),FileAccess.WRITE)
	index.store_string(JSON.stringify({"format":1,"width":_width,"height":_height,"count":_frame,"meshes":_catalog}))
	index.close()
	print("QA capture frames=",_frame," surfaces=",_catalog.size()," bytes=",_cursor)
func _xf(t:Transform3D)->Array:
	var b=t.basis
	var p=t.origin
	return [b.x.x,b.x.y,b.x.z,b.y.x,b.y.y,b.y.z,b.z.x,b.z.y,b.z.z,p.x,p.y,p.z]
func _stream(buffer:PackedByteArray)->int:
	var count=buffer.size()
	_binary.store_buffer(buffer)
	_cursor+=count
	return count
func _save_mesh(mesh:Mesh,s:int)->int:
	var key="%d/%d"%[mesh.get_instance_id(),s]
	if _mapped.has(key):return _mapped[key]
	var data=mesh.surface_get_arrays(s)
	if data.is_empty() or data[0]==null or data[0].is_empty():return -1
	if mesh is ArrayMesh and mesh.surface_get_primitive_type(s)!=Mesh.PRIMITIVE_TRIANGLES:return -1
	var id=_catalog.size()
	var info=[_cursor]
	for i in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_INDEX]:
		info.append(0 if data[i]==null else _stream(data[i].to_byte_array()))
	_mapped[key]=id
	_catalog[id]=info
	return id
func _mat(mat:Material)->Array:
	if not mat:return ["default",[1.,1.,1.,1.],{}]
	var key=mat.get_instance_id()
	if _mat_cache.has(key):return _mat_cache[key]
	var color=Color.WHITE
	var tag="default"
	var attrs={}
	if mat is StandardMaterial3D:
		color=mat.albedo_color
		if not mat.vertex_color_use_as_albedo:tag="solid"
		if mat.transparency==0:color.a=1.
	elif mat is ShaderMaterial and mat.shader:
		tag=mat.shader.resource_path.get_file().get_basename()
		if PARAMS.has(tag):
			for field in PARAMS[tag]:
				var attr=mat.get_shader_parameter(field)
				if attr is Vector3:attr=[attr.x,attr.y,attr.z]
				if attr is Vector4:attr=[attr.x,attr.y,attr.z,attr.w]
				if attr is Color:attr=[attr.r,attr.g,attr.b]
				if attr!=null:attrs[field]=attr
		elif tag=="study":attrs.kind=mat.get_shader_parameter("kind")
	var result=[tag,[color.r,color.g,color.b,color.a],attrs]
	_mat_cache[key]=result
	return result
func _visible(center:Vector3,radius:float)->bool:
	var v=center-_eye
	var z=v.dot(_forward)
	if z < -radius or z > _limit+radius:return false
	return absf(v.dot(_right)) < maxf(z,0.)*_tanx+radius*2. and absf(v.dot(_up)) < maxf(z,0.)*_tany+radius*2.
func _check_mesh(m:MeshInstance3D,rows:Array)->void:
	var mesh=m.mesh
	if mesh==null or mesh.get_surface_count()==0:return
	var t=m.global_transform
	var b=mesh.get_aabb()
	var c=t*b.get_center()
	var shape_scale=t.basis.get_scale().abs()
	var r=b.size.length()*.5*shape_scale[shape_scale.max_axis_index()]
	if not _visible(c,r):return
	var distance=c.distance_to(_eye)
	if distance<m.visibility_range_begin or (m.visibility_range_end>0 and distance>m.visibility_range_end):return
	if not m.visibility_parent.is_empty():
		var parent=m.get_node_or_null(m.visibility_parent)
		if parent and parent is GeometryInstance3D and _eye.distance_to(parent.global_position)>=parent.visibility_range_begin:return
	for i in mesh.get_surface_count():
		var detail=_mat(m.get_active_material(i))
		if detail[0] in OMIT or detail[1][3]<.02:continue
		var ix=_save_mesh(mesh,i)
		if ix>=0:rows.append([ix,_xf(t),detail])
func _check_multi(m:MultiMeshInstance3D,rows:Array)->void:
	var data=m.multimesh
	if not data or not data.mesh:return
	var n=data.instance_count if data.visible_instance_count==-1 else data.visible_instance_count
	var t=m.global_transform
	var bounds=data.mesh.get_aabb()
	for j in n:
		var inst=t*data.get_instance_transform(j)
		var center=inst*bounds.get_center()
		if not _visible(center,bounds.size.length()*.8):continue
		if m.visibility_range_end>0 and center.distance_to(_eye)>m.visibility_range_end:continue
		for i in data.mesh.get_surface_count():
			var detail=_mat(m.material_override if m.material_override else data.mesh.surface_get_material(i))
			if detail[0] in OMIT:continue
			var ix=_save_mesh(data.mesh,i)
			if ix>=0:rows.append([ix,_xf(inst),detail])
func _visit(root:Node,rows:Array)->void:
	if root is Camera3D or root.is_queued_for_deletion():return
	if root is Node3D and not root.visible:return
	if root is MeshInstance3D:_check_mesh(root,rows)
	elif root is MultiMeshInstance3D:_check_multi(root,rows)
	for child in root.get_children():_visit(child,rows)
func frame(camera:Camera3D,context:Dictionary={})->void:
	var t=camera.global_transform.orthonormalized()
	_eye=t.origin
	_forward=-t.basis.z
	_right=t.basis.x
	_up=t.basis.y
	_limit=float(context.get("range",46.))
	_tany=tan(deg_to_rad(camera.fov)*.5)
	if camera.keep_aspect==Camera3D.KEEP_WIDTH:_tany*=float(_height)/_width
	_tanx=_tany*_width/_height
	_mat_cache.clear()
	var rows=[]
	_visit(camera.get_parent(),rows)
	var record={"camera":_xf(t),"fovy":2.*atan(_tany),"near":camera.near,"far":minf(camera.far,_limit+5.),
		"time":context.get("time",_frame/20.),"rain":context.get("rain",0.),"rows":rows}
	_meta.store_line(JSON.stringify(record,"",false,true))
	_frame+=1
