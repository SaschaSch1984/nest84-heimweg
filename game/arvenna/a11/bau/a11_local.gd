extends Node3D
var a11_data = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir().path_join("inhalt.json")))
var a11_mira := Node3D.new()


func _ready():
 a11_mira.name = "a11_mira"
 add_child(a11_mira)
 for piece in [[0.65,0.5,1.3,"225965"],[1.53,0.38,0.4,"d59461"],[1.8,0.54,0.17,"efb036"]]:
  var part := MeshInstance3D.new()
  part.mesh = BoxMesh.new()
  part.mesh.size = Vector3(piece[1],piece[2],piece[1])
  part.mesh.material = StandardMaterial3D.new()
  part.mesh.material.albedo_color = Color(piece[3])
  part.position.y = piece[0]
  a11_mira.add_child(part)
 a11_hour(8)

func a11_hour(hour):
 for row in a11_data.hooks[1].schedule:
  if hour >= row[0]:
   a11_mira.position = Vector3(row[1],row[2],row[3])

func a11_use(pos: Vector3) -> String:
 if pos.distance_to(a11_mira.position) < 1.9:
  return a11_data.dialogues[0].text
 if pos.distance_to(Vector3(1654,9,5754)) < 1.8:
  return a11_data.dialogues[1].text
 for point in a11_data.hooks:
  if point.get("proposal",false):
   var xyz = point.xyz
   if pos.distance_to(Vector3(xyz[0],xyz[1],xyz[2])) < point.radius_m:
    for line in a11_data.dialogues:
     if line.id == point.dialogue:
      return line.text
 return ""
