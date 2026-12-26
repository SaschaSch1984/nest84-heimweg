extends Node3D
@export var parts: Array
var meshes := {}
func _ready():
	for p in parts:
		var group = get_node_or_null(p[1])
		if not group:
			group = Node3D.new()
			group.name = p[1]
			add_child(group)
		var size = Vector3(p[5],p[6],p[7])
		var item = MeshInstance3D.new()
		item.name = p[0]
		var key = str(size,p[8])
		if not meshes.has(key):
			var mesh = BoxMesh.new()
			mesh.size = size
			var mat = StandardMaterial3D.new()
			mat.albedo_color = Color(p[8])
			if p[8]=="a5dace":
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				mat.albedo_color.a = 0
			mesh.material = mat
			meshes[key] = mesh
		item.mesh = meshes[key]
		item.position = Vector3(p[2],p[3],p[4])
		item.rotation.y = p[10]
		group.add_child(item)
		if p[1]=="Zier":
			item.visibility_range_end = 105
		if p[9]:
			var body = StaticBody3D.new()
			var collider = CollisionShape3D.new()
			collider.shape = BoxShape3D.new()
			collider.shape.size = size
			item.add_child(body)
			body.add_child(collider)
func a05_detail(low):
	if has_node("Zier"):
		$Zier.visible = not low
