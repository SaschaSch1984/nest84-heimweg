extends Node3D

@export var boden: PackedFloat32Array
@export var weg: PackedFloat32Array
@export var teile: Array
@export var schilder: Array = []
static var farben := {}

func farbe(code):
	if not farben.has(code):
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(code)
		farben[code] = mat
	return farben[code]

func flaeche(coords:PackedFloat32Array,belag:bool):
	if coords.is_empty(): return
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,coords.size(),3):
		st.add_vertex(Vector3(coords[i],coords[i+1]+(0.018 if belag else 0.0),coords[i+2]))
	st.generate_normals()
	var view = MeshInstance3D.new()
	view.name = "a07_strasse" if belag else "a07_boden"
	view.mesh = st.commit()
	view.material_override = farbe("caa36c" if belag else "879854")
	add_child(view)
	if not belag:
		var col = CollisionShape3D.new()
		col.shape = view.mesh.create_trimesh_shape()
		body.add_child(col)

var body = StaticBody3D.new()
func _ready():
	body.name = "a07_kollision"
	add_child(body)
	flaeche(boden,false)
	flaeche(weg,true)
	for p in teile:
		var size3 = Vector3(p[3],p[4],p[5])
		var center = Vector3(p[0],p[1],p[2])-position
		if p[6]!="":
			var mesh = MeshInstance3D.new()
			mesh.mesh = BoxMesh.new()
			mesh.mesh.size = size3
			if p[6]=="295d60":
				mesh.mesh.size = Vector3(0.48,1.05,0.55)
				center.y -= 0.3
			mesh.position = center
			mesh.material_override = farbe(p[6])
			mesh.visibility_range_end = 480
			add_child(mesh)
		if p[7]:
			var col = CollisionShape3D.new()
			col.shape = BoxShape3D.new()
			col.shape.size = size3
			col.position = center
			body.add_child(col)

	for sign_data in schilder:
		var sign_text = Label3D.new()
		sign_text.name = "a07_weg_"+str(name)
		sign_text.modulate = Color("fff2c9")
		sign_text.outline_modulate = Color("162829")
		sign_text.outline_size = 12
		sign_text.shaded = false
		sign_text.text = sign_data[3]
		sign_text.font_size = 32
		sign_text.pixel_size = 0.007
		sign_text.position = Vector3(sign_data[0],sign_data[1],sign_data[2])-position
		sign_text.visibility_range_end = 36
		sign_text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(sign_text)

	if not teile.is_empty() or (absf(position.x+2048)==128 and absf(position.z-2048)==128):
		preload("a07_handwerk.gd").new().bauen(self)
