extends RefCounted
# Orthografische CPU-Ansicht für Werkstätten ohne Display.
const W = 1440
const H = 900
var img = Image.create(W,H,false,Image.FORMAT_RGB8)
var depth = PackedFloat32Array()
var eye = Vector3(0.39,0.84,1).normalized()
var right = Vector3.UP.cross(eye).normalized()
var up = eye.cross(right)
var sun = Vector3(-0.55,1,0.5).normalized()
var faces = {}

func project(p:Vector3)->Vector3:
	p -= Vector3(1,0,-3)
	return Vector3(W*0.5+right.dot(p)*32,H*0.5-up.dot(p)*32,eye.dot(p))

func draw(a:Vector3,b:Vector3,c:Vector3,tint:Color):
	var p := project(a)
	var q := project(b)
	var r := project(c)
	var bottom := maxi(0,ceili(minf(p.y,minf(q.y,r.y))))
	var top := mini(H-1,floori(maxf(p.y,maxf(q.y,r.y))))
	var first := maxi(0,ceili(minf(p.x,minf(q.x,r.x))))
	var last := mini(W-1,floori(maxf(p.x,maxf(q.x,r.x))))
	if bottom>top or first>last: return
	var n := (c-a).cross(b-a).normalized()
	if n.dot(eye)<0.0001: return
	var color := tint*(0.66+0.41*maxf(0,n.dot(sun)))
	var u := q-p
	var v := r-p
	var det := u.x*v.y-u.y*v.x
	if absf(det)<0.00001: return
	for y in range(bottom,top+1):
		for x in range(first,last+1):
			var s := ((x-p.x)*v.y-(y-p.y)*v.x)/det
			if s<0 or s>1: continue
			var t := ((y-p.y)*u.x-(x-p.x)*u.y)/det
			if t<0 or t+s>1: continue
			var z := p.z+s*u.z+t*v.z
			var k := y*W+x
			if z>depth[k]:
				depth[k] = z
				img.set_pixel(x,y,color)

func render(cell):
	depth.resize(W*H)
	depth.fill(-1000)
	img.fill(Color("a4d5e4"))
	for m in cell.find_children("*","MeshInstance3D",true,false):
		if not m.is_visible_in_tree(): continue
		var trans = cell.global_transform.affine_inverse()*m.global_transform
		if not faces.has(m.mesh):
			faces[m.mesh] = m.mesh.get_faces()
		var f = faces[m.mesh]
		for i in range(0,f.size(),3):
			draw(trans*f[i],trans*f[i+1],trans*f[i+2],m.mesh.material.albedo_color)
	for y in range(H-3):
		for x in range(W-3):
			var i = y*W+x
			if depth[i]+0.4<max(depth[i+2],depth[i+2*W]):
				img.set_pixel(x,y,img.get_pixel(x,y)*0.74)
	print("CPU Bild ",img.save_png("user://a07_steinfurt.png"))
