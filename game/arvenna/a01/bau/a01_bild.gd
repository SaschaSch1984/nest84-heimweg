extends SceneTree
# Orthografische Prüfaufnahme aus den Meshes im laufenden Godot-Szenenbaum.
const W = 1440
const H = 810
var img := Image.create_empty(W,H,false,Image.FORMAT_RGB8)
var depth := PackedFloat32Array()
var view := Basis.looking_at(Vector3(.56,-.63,-.54).normalized(), Vector3.UP).inverse()

func _initialize():
	call_deferred("draw_cell")

func project(p: Vector3):
	var q := view*(p-Vector3(-12,4,0))
	return Vector3(720+q.x*11.7,405-q.y*11.7,q.z)

func tri(a: Vector3,b: Vector3,c: Vector3,col: Color):
	var u := b-a
	var v := c-a
	var det := u.x*v.y-u.y*v.x
	if abs(det)<.001: return
	var minx := maxi(0,floori(minf(a.x,minf(b.x,c.x))))
	var maxx := mini(W,ceili(maxf(a.x,maxf(b.x,c.x))))
	var miny := maxi(0,floori(minf(a.y,minf(b.y,c.y))))
	var maxy := mini(H,ceili(maxf(a.y,maxf(b.y,c.y))))
	for y in range(miny,maxy):
		for x in range(minx,maxx):
			var s := ((x-a.x)*v.y-(y-a.y)*v.x)/det
			var t := ((y-a.y)*u.x-(x-a.x)*u.y)/det
			if s<0 or t<0 or s+t>1: continue
			var z := a.z+u.z*s+v.z*t
			if z>depth[y*W+x]:
				depth[y*W+x] = z
				img.set_pixel(x,y,col)

func draw_cell():
	var scene = load(get_script().resource_path.get_base_dir().path_join("region.tscn")).instantiate()
	root.add_child(scene)
	var cell = scene.get_child(0)
	img.fill(Color("d4e4dd"))
	depth.resize(W*H)
	depth.fill(-200)
	var count := 0
	for obj in cell.find_children("*","MeshInstance3D",true,false):
		var tf: Transform3D = cell.global_transform.affine_inverse()*obj.global_transform
		var faces: PackedVector3Array = obj.mesh.get_faces()
		var color: Color = obj.mesh.material.albedo_color
		for i in range(0,faces.size(),3):
			var a := tf*faces[i]
			var b := tf*faces[i+1]
			var c := tf*faces[i+2]
			var n := (c-a).cross(b-a).normalized()
			if (view*n).z<=0: continue
			var light := .65+.4*maxf(0,n.dot(Vector3(-.4,.84,.35)))
			tri(project(a),project(b),project(c),color*light)
			if minf(a.y,minf(b.y,c.y))>.6 and a.x> -28:
				var p := Vector3(.65,-1,-.38)
				tri(project(a+p*(a.y-.525)),project(b+p*(b.y-.525)),project(c+p*(c.y-.525)),Color("ae926f"))
		count+=1
	print(count," Meshes")
	quit(img.save_png("res://arvenna/a01/bau/a01_bucht.png"))

