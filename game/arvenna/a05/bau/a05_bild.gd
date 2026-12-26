extends SceneTree
# Orthografische CPU-Ansicht im Headless-Modus, nur BoxMesh.
const W = 1280
const H = 800
var image = Image.create(W,H,false,Image.FORMAT_RGB8)
var depth := PackedFloat32Array()
var view = Basis.looking_at(Vector3(-.85,-.62,-.42)).inverse()
func _initialize():
	call_deferred("draw_scene")
func draw_scene():
	var area = load(get_script().resource_path.get_base_dir()+"/region.tscn").instantiate()
	root.add_child(area)
	await process_frame
	depth.resize(W*H)
	depth.fill(-10000)
	image.fill(Color("a9d8db"))
	for item in area.find_children("*","MeshInstance3D",true,false):
		if not item.mesh is BoxMesh: continue
		var col = item.mesh.material.albedo_color
		if col.a==0: continue
		var v = []
		for i in range(8):
			var s = Vector3(1 if i&1 else -1,1 if i&2 else -1,1 if i&4 else -1)
			var p = view*(item.to_global(item.mesh.size*s*.5)-Vector3(-1967,0,-1415))
			v.append(Vector3(640+p.x*9,400-p.y*9,p.z))
		for f in [[0,1,2,.66],[4,5,6,.86],[0,2,4,.63],[1,3,5,.79],[0,1,4,.52],[2,3,6,1.0]]:
			face(v[f[0]],v[f[1]],v[f[2]],col*f[3])
	print(image.save_png("user://a05_bucht.png")," ",ProjectSettings.globalize_path("user://a05_bucht.png"))
	quit()
func face(a:Vector3,b:Vector3,c:Vector3,col:Color):
	var d = b+c-a
	var u = b-a
	var v = c-a
	var det = u.x*v.y-v.x*u.y
	if abs(det)<.001: return
	var left = maxi(0,floor(min(a.x,b.x,c.x,d.x)))
	var right = mini(W,ceil(max(a.x,b.x,c.x,d.x)))
	for y in range(maxi(0,floor(min(a.y,b.y,c.y,d.y))),mini(H,ceil(max(a.y,b.y,c.y,d.y)))):
		for x in range(left,right):
			var s = ((x-a.x)*v.y-(y-a.y)*v.x)/det
			if s<0 or s>1: continue
			var t = ((y-a.y)*u.x-(x-a.x)*u.y)/det
			if t<0 or t>1: continue
			var z = a.z+s*u.z+t*v.z
			var idx = y*W+x
			if z>depth[idx]:
				image.set_pixel(x,y,col)
				depth[idx] = z
