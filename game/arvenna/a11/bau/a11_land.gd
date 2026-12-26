extends StaticBody3D

func _ready():
 var vertices = $a11_boden.shape.get_faces()
 var surface := SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for v in vertices:
  var tone = Color("9fba77") if v.y < 22 else Color("819c64")
  if v.y < 2:
   tone = Color("d3ba91")
  elif v.y > 33:
   tone = Color("b6b8a1")
  surface.set_color(tone)
  surface.add_vertex(v)
 surface.generate_normals()
 var land := MeshInstance3D.new()
 land.name = "a11_land"
 land.mesh = surface.commit()
 var mat := StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo = true
 land.material_override = mat
 add_child(land)
