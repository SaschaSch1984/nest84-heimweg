extends SceneTree
# Eigene Projektion der Szenenflächen ohne Displayserver, kein GL-Screenshot.
const W = 1280
const H = 720
var img := Image.create_empty(W,H,false,Image.FORMAT_RGB8)
var depth := PackedFloat32Array()

func _initialize():
	call_deferred("draw_scene")

func draw_scene():
	var folder = get_script().resource_path.get_base_dir()
	var scene = load(folder+"/region.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	depth.resize(W*H)
	depth.fill(-INF)
	img.fill(Color("afced4"))
	var eye := Vector3(-30,34,-65)
	var basis := Basis.looking_at(Vector3(0,1.56,0)-eye)
	var light := Vector3(0.55,1,0.64).normalized()
	var count := 0
	for m in scene.find_children("*","MeshInstance3D",true,false):
		if m.global_position.distance_to(Vector3(-118,26,779))>420: continue
		var verts = m.mesh.get_faces()
		var base = m.material_override.albedo_color
		var t = m.global_transform
		t.origin -= Vector3(-118,26,779)
		for j in range(0,verts.size(),3):
			var pts := []
			var corners := []
			for k in 3:
				var p: Vector3 = t*verts[j+k]
				corners.append(p)
				var v := basis.inverse()*(p-eye)
				pts.append(Vector3(640+24*v.x,360-24*v.y,v.z))
			if pts.size()!=3:
				continue
			var n: Vector3 = (corners[2]-corners[0]).cross(corners[1]-corners[0]).normalized()
			if n.dot(eye-corners[0])<0:
				continue
			var c: Color = base*(0.62+0.48*maxf(0,n.dot(light)))
			c.a = 1
			triangle(pts[0],pts[1],pts[2],c)
			count+=1
	print("A10 Dreiecke ",count)
	var result = img.save_png(folder+"/a10_waage.png")
	scene.queue_free()
	quit(result)

func triangle(a:Vector3,b:Vector3,c:Vector3,col:Color):
	var u := b-a
	var v := c-a
	var det := u.x*v.y-u.y*v.x
	if abs(det)<0.001:
		return
	var x0 := maxi(0,ceili(min(a.x,b.x,c.x)))
	var x1 := mini(W-1,floori(max(a.x,b.x,c.x)))
	for y in range(maxi(0,ceili(min(a.y,b.y,c.y))),mini(H,floori(max(a.y,b.y,c.y))+1)):
		var dy := y-a.y
		for x in range(x0,x1+1):
			var dx := x-a.x
			var s := (dx*v.y-dy*v.x)/det
			var q := (dy*u.x-dx*u.y)/det
			if s<0 or q<0 or s+q>1:
				continue
			var z := a.z+s*u.z+q*v.z
			var i := y*W+x
			if z>depth[i]:
				depth[i] = z
				img.set_pixel(x,y,col)
