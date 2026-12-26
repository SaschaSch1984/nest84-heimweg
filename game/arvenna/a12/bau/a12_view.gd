extends SceneTree
# Orthografische CPU-Ansicht der BoxMesh-Geometrie für fensterlose Prüfrechner.
const W = 1600
const H = 940
var img := Image.create(W,H,false,Image.FORMAT_RGB8)
var depth := PackedFloat32Array()
var eye := Vector3(.38,.82,1).normalized()
var right := Vector3.UP.cross(eye).normalized()
var up := eye.cross(right)

func _initialize():
	call_deferred("draw_port")

func project(p: Vector3):
	p -= Vector3(1825,1,1659)
	return Vector3(800+right.dot(p)*13,470-up.dot(p)*13,eye.dot(p))

func triangle(a: Vector3,b: Vector3,c: Vector3,color: Color):
	var u := b-a
	var v := c-a
	var det := u.x*v.y-u.y*v.x
	if abs(det)<.001:
		return
	for y in range(maxi(0,floori(min(a.y,b.y,c.y))),mini(H,ceili(max(a.y,b.y,c.y)))):
		for x in range(maxi(0,floori(min(a.x,b.x,c.x))),mini(W,ceili(max(a.x,b.x,c.x)))):
			var s := ((x-a.x)*v.y-(y-a.y)*v.x)/det
			var t := ((y-a.y)*u.x-(x-a.x)*u.y)/det
			if s<0 or t<0 or s+t>1:
				continue
			var z := a.z+u.z*s+v.z*t
			if depth[y*W+x]<z:
				depth[y*W+x]=z
				img.set_pixel(x,y,color)

func draw_port():
	var scene = load(get_script().resource_path.get_base_dir()+"/region.tscn").instantiate()
	root.add_child(scene)
	depth.resize(W*H)
	depth.fill(-10000)
	for node in scene.find_children("*","MeshInstance3D",true,false):
		if node.get_parent().get_parent().name not in ["a12_142_45","a12_143_45"]:
			continue
		var faces = node.mesh.get_faces()
		for i in range(0,faces.size(),3):
			var a: Vector3 = node.to_global(faces[i])
			var b: Vector3 = node.to_global(faces[i+1])
			var c: Vector3 = node.to_global(faces[i+2])
			var n := (c-a).cross(b-a).normalized()
			if n.dot(eye)<=0:
				continue
			var light := .56+.44*maxf(0,n.dot(Vector3(-.4,.85,.33)))
			triangle(project(a),project(b),project(c),node.get_active_material(0).albedo_color*light)
	quit(img.save_png(get_script().resource_path.get_base_dir()+"/a12_e2.png"))
