extends Node3D
# Vertices are in district coordinates. A single triangle list drives surface and physics.
@export var a06_faces: PackedVector3Array
@export var a06_tints: PackedByteArray
const PALETTE = [Color("83a65e"),Color("719653"),Color("527948"),Color("d0b280"),Color("6392a0"),Color("adbb72"),Color("a48969")]

func _ready():
	var colors := PackedColorArray()
	var normals := PackedVector3Array()
	for i in range(0,a06_faces.size(),3):
		var normal := (a06_faces[i+2]-a06_faces[i]).cross(a06_faces[i+1]-a06_faces[i]).normalized()
		for j in 3:
			colors.append(PALETTE[a06_tints[i/3]])
			normals.append(normal)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = a06_faces
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var land := MeshInstance3D.new()
	land.name = "a06_Boden"
	land.mesh = ArrayMesh.new()
	land.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	land.material_override = StandardMaterial3D.new()
	land.material_override.vertex_color_use_as_albedo = true
	land.visibility_range_end = 1100
	land.visibility_range_end_margin = 20
	add_child(land)
	var body := StaticBody3D.new()
	body.name = "a06_Bodenphysik"
	var hit := CollisionShape3D.new()
	hit.shape = ConcavePolygonShape3D.new()
	hit.shape.set_faces(a06_faces)
	body.add_child(hit)
	add_child(body)
