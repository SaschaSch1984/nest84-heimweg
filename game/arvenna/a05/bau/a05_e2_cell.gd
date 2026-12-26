extends "a05_cell.gd"
@export var faces: Array
@export var prisms: Array
func _ready():
	super()
	var ground = MeshInstance3D.new()
	ground.name = "a05_land"
	add_child(ground)
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var collision := PackedVector3Array()
	var surfaces := PackedStringArray()
	for f in faces:
		for i in range(1,f[2].size()-1):
			if f[1]: surfaces.append(f[0])
			for j in [0,i,i+1]:
				var p = f[2][j]
				var v = Vector3(p[0],p[1],p[2])
				verts.push_back(v)
				colors.push_back(Color(f[0]))
				if f[1]: collision.push_back(v)
	if not verts.is_empty():
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in verts.size():
			st.set_color(colors[i])
			st.add_vertex(verts[i])
		st.generate_normals()
		ground.mesh = st.commit()
		var mat = StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		ground.material_override = mat
	if not collision.is_empty():
		var body = StaticBody3D.new()
		var shape = CollisionShape3D.new()
		shape.shape = ConcavePolygonShape3D.new()
		shape.shape.backface_collision = true
		shape.shape.set_faces(collision)
		body.set_meta("a05_surface",surfaces)
		ground.add_child(body)
		body.add_child(shape)
	for item in parts:
		if item.size()>12 and item[12]!="":
			var label = Label3D.new()
			label.text = item[12]
			label.position = Vector3(item[2],item[3]+item[6]*.5+.55,item[4])
			label.font_size = 64
			label.pixel_size = .007
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.visibility_range_end = 60
			add_child(label)
	for part in prisms:
		var wall = StaticBody3D.new()
		wall.name = part[0]+"_schnitt"
		var hull = CollisionShape3D.new()
		var pts = PackedVector3Array()
		for p in part[1]: pts.append(Vector3(p[0],p[1],p[2]))
		wall.position = pts[0]
		for index in pts.size(): pts[index] -= wall.position
		var hull_shape = ConvexPolygonShape3D.new()
		hull_shape.points = pts
		hull_shape.margin = .001
		hull.shape = hull_shape
		wall.add_child(hull)
		add_child(wall)
