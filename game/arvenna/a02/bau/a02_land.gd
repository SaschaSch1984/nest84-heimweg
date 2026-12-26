extends Node3D
# Dreiecke in lokalen Gebietsmetern. Keine zusätzliche Zelltranslation.
@export var a02_faces: PackedFloat32Array
@export var a02_props: Array
const PALETTE = ["81865c","d6b27b","948874","76808a","536e53","b67644"]

func _ready() -> void:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	for k in range(0,a02_faces.size(),10):
		var first := vertices.size()
		for j in [k,k+3,k+6]:
			vertices.append(Vector3(a02_faces[j],a02_faces[j+1],a02_faces[j+2]))
		var n := (vertices[first+2]-vertices[first]).cross(vertices[first+1]-vertices[first]).normalized()
		for j in 3:
			normals.append(n)
			colors.append(Color(PALETTE[int(a02_faces[k+9])]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var terrain := ArrayMesh.new()
	terrain.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	var surface := MeshInstance3D.new()
	surface.mesh = terrain
	surface.material_override = mat
	add_child(surface)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(vertices)
	a02_solid(shape,Vector3.ZERO)
	for p in a02_props:
		var at := Vector3(p[0],p[1],p[2])
		if p.size()==4:
			var sign := Label3D.new()
			sign.position = at
			sign.text = p[3]
			sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			sign.visibility_range_end = 65
			sign.pixel_size = .012
			add_child(sign)
			continue
		var cube := BoxMesh.new()
		cube.size = Vector3(p[3],p[4],p[5])
		var obj := MeshInstance3D.new()
		obj.mesh = cube
		obj.position = at
		var color := StandardMaterial3D.new()
		color.albedo_color = Color(p[6])
		obj.material_override = color
		add_child(obj)
		if p[7]:
			var hit := BoxShape3D.new()
			hit.size = cube.size
			a02_solid(hit,at)

func a02_solid(shape: Shape3D, at: Vector3) -> void:
	var body := StaticBody3D.new()
	var hit := CollisionShape3D.new()
	hit.shape = shape
	body.position = at
	body.add_child(hit)
	add_child(body)
