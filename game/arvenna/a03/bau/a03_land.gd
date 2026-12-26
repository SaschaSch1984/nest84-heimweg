extends StaticBody3D
@export var weg: PackedVector3Array
func _ready():
	var feld: PackedVector3Array = $a03_Feld.shape.get_faces()
	a03_mesh(feld,Color("73855c"),"a03_Hang")
	if not weg.is_empty():
		a03_mesh(weg,Color("c9ad7e"),"a03_Strasse")

func a03_mesh(punkte:PackedVector3Array,ton:Color,titel:String):
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = punkte
	var n := PackedVector3Array()
	for i in range(0,punkte.size(),3):
		var normal := (punkte[i+2]-punkte[i]).cross(punkte[i+1]-punkte[i]).normalized()
		n.append_array(PackedVector3Array([normal,normal,normal]))
	arrays[Mesh.ARRAY_NORMAL] = n
	var teil := MeshInstance3D.new()
	teil.name = titel
	teil.mesh = ArrayMesh.new()
	teil.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var farbe := StandardMaterial3D.new()
	farbe.albedo_color = ton
	farbe.cull_mode = BaseMaterial3D.CULL_DISABLED
	teil.material_override = farbe
	add_child(teil)
