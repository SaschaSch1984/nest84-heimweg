extends RefCounted
# Orthografische Prüfaufnahme aus den Godot-Meshes ohne Displayserver.
const W = 1280
const H = 800
var img := Image.create(W,H,false,Image.FORMAT_RGB8)
var depth := PackedFloat32Array()

func draw_scene(root: Node3D, cam: Camera3D) -> void:
	depth.resize(W*H)
	depth.fill(-INF)
	img.fill(Color("a2c9d4"))
	cam.global_position = Vector3(-175,114,151)
	cam.look_at(Vector3(-128,44,52))
	var view := cam.global_transform.affine_inverse()
	for mesh in root.find_children("*","MeshInstance3D",true,false):
		if not mesh.is_visible_in_tree(): continue
		var faces: PackedVector3Array = mesh.mesh.get_faces()
		var tint: Color = mesh.material_override.albedo_color
		for i in range(0,faces.size(),3):
			var a: Vector3 = mesh.global_transform*faces[i]
			var b: Vector3 = mesh.global_transform*faces[i+1]
			var c: Vector3 = mesh.global_transform*faces[i+2]
			var normal := (c-a).cross(b-a).normalized()
			if (view.basis*normal).z<=0: continue
			var light := .72+.36*normal.dot(Vector3(-.48,.78,.4))
			var col := (tint*light).lerp(Color("acc6ca"),clampf((48-a.z)*.003,0,.24))
			triangle(screen(view*a),screen(view*b),screen(view*c),col)
	print("PNG ",img.save_png("user://a02_kessel.png")," ",OS.get_user_data_dir())

func screen(p: Vector3) -> Vector3:
	return Vector3(640+p.x*11,400-p.y*11,p.z)

func triangle(a: Vector3,b: Vector3,c: Vector3,color: Color) -> void:
	var u := b-a
	var v := c-a
	var det := u.x*v.y-u.y*v.x
	if absf(det)<.001: return
	for y in range(maxi(0,floori(min(a.y,b.y,c.y))),mini(H,ceili(max(a.y,b.y,c.y)))):
		for x in range(maxi(0,floori(min(a.x,b.x,c.x))),mini(W,ceili(max(a.x,b.x,c.x)))):
			var f := ((x-a.x)*v.y-(y-a.y)*v.x)/det
			var g := ((y-a.y)*u.x-(x-a.x)*u.y)/det
			if f<0 or g<0 or f+g>1: continue
			var z := a.z+u.z*f+v.z*g
			if z>depth[y*W+x]:
				depth[y*W+x] = z
				img.set_pixel(x,y,color)
