extends Node3D
@export var land: PackedVector3Array
@export var road: PackedVector3Array
@export var lake: PackedVector3Array
@export var groves: PackedVector3Array
@export var forms: Array
var woods: MeshInstance3D

func _ready():
	if not land.is_empty():
		surface(land,"86915c","a10_grund")
		var ground := ConcavePolygonShape3D.new()
		# Die Physik der äußeren X-Zellen wird relativ zur Naht berechnet.
		var origin := Vector3.ZERO
		if position.x==-4352 and position.z==-1024: origin.x=63.7356
		if position.x==3840 and (position.z==-1280 or position.z==-1024): origin.x=254.3626
		var faces := land.duplicate()
		if position.x==3840 and (position.z==-1280 or position.z==-1024):
			var lip := BoxShape3D.new()
			lip.size = Vector3(64,0.5,256)
			body(lip,Vector3(origin.x-32,4.75,128),"a10_rand")
			for i in faces.size():
				if faces[i].x==origin.x: faces[i].x-=64
		for i in faces.size():
			faces[i]-=origin
		ground.set_faces(faces)
		body(ground,origin,"a10_boden")
	if not road.is_empty():
		surface(road,"d4b68a","a10_strasse")
	if not lake.is_empty():
		surface(lake,"437e95","a10_teich")
	if not groves.is_empty():
		var points := PackedVector3Array()
		for p in groves:
			for i in 8:
				var u = p+Vector3(18,-3,0).rotated(Vector3.UP,i*PI/4)
				var v = p+Vector3(18,-3,0).rotated(Vector3.UP,(i+1)*PI/4)
				points.append_array([u,p+Vector3.UP*13,v])
		woods = surface(points,"3d6546","a10_waldsaum")
		woods.visibility_range_end = 720
	for f in forms:
		var size = Vector3(f[4],f[5],f[6])
		var mesh := BoxMesh.new()
		mesh.size = size
		var m = show_mesh(mesh,f[7],f[0]+"_form")
		m.position = Vector3(f[1],f[2],f[3])
		if f[8]:
			var shape := BoxShape3D.new()
			shape.size = size
			body(shape,m.position,f[0])

func body(shape,at,id):
	var b := StaticBody3D.new()
	b.name = id
	b.position = at
	var col := CollisionShape3D.new()
	col.shape = shape
	b.add_child(col)
	add_child(b)

func surface(points,color,id):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in points:
		st.add_vertex(p)
	st.generate_normals()
	return show_mesh(st.commit(),color,id)

func show_mesh(mesh,color,id):
	var m := MeshInstance3D.new()
	m.name = id
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	add_child(m)
	return m

func a10_detail(reduced):
	if has_node("a10_handel"): get_node("a10_handel/a10_kleinteile").visible = not reduced
	if woods:
		woods.visible = not reduced
