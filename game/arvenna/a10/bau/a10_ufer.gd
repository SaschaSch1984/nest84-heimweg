extends Node3D
# Die lokale Linie folgt der Geländehöhe 20,32 m. Kein Trigger.
@export var linie: PackedVector2Array
var faces := PackedVector3Array()
var colors := PackedColorArray()

func band(a:Vector3,b:Vector3,lo:float,hi:float,color:Color,half:float):
	var side := (b-a).normalized().cross(Vector3.UP)*half
	var ring := [a+side,b+side,b-side,a-side]
	var verts := PackedVector3Array()
	for h in [lo,hi]:
		for p in ring:
			verts.append(Vector3(clampf(p.x,0,256),h-5.68,clampf(p.z,0,256)))
	for n in [0,1,5,0,5,4,1,2,6,1,6,5,2,3,7,2,7,6,3,0,4,3,4,7,4,5,6,4,6,7]:
		faces.append(verts[n])
		colors.append(color)

func _ready():
	var collision := PackedVector3Array()
	for k in range(0,linie.size(),2):
		var a := Vector3(linie[k].x,0,linie[k].y)
		var b := Vector3(linie[k+1].x,0,linie[k+1].y)
		var base := Vector3.DOWN*5.93
		var top := Vector3.DOWN*4.42
		collision.append_array([a+base,b+base,b+top,a+base,b+top,a+top])
		band(a,b,-0.15,0.33,Color("82705c"),0.17)
		band(a,b,0.33,0.39,Color("c6ae86"),0.19)
		band(a,b,0.62,0.76,Color("704632"),0.075)
		band(a,b,1.06,1.20,Color("553527"),0.10)
		band(a,b,1.20,1.24,Color("dba358"),0.105)
		var count := ceili(a.distance_to(b)/3.4)
		for j in count:
			var p := a.lerp(b,(j+0.5)/count)
			var d := (b-a).normalized()*0.095
			band(p-d,p+d,0.35,1.28,Color("433126"),0.095)
			band(p-d,p+d,1.28,1.34,Color("d8b671"),0.095)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in faces.size():
		st.set_color(colors[i])
		st.add_vertex(faces[i])
	st.generate_normals()
	var rail := MeshInstance3D.new()
	rail.name="a10_bruestung"
	rail.mesh=st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=0.91
	rail.material_override=mat
	add_child(rail)
	var body := StaticBody3D.new()
	body.name="a10_ufersperre"
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision=true
	shape.set_faces(collision)
	var col := CollisionShape3D.new()
	col.shape=shape
	body.add_child(col)
	add_child(body)
	faces.clear()
	colors.clear()
