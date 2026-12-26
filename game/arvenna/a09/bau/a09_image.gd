extends RefCounted
# Optional orthographic CPU proof for Godot --headless. Uses the loaded mesh faces.
const W = 1280
const H = 800
var pixels := Image.create_empty(W,H,false,Image.FORMAT_RGB8)
var depth := PackedFloat32Array()

func a09_render(cell: Node3D):
	depth.resize(W*H)
	depth.fill(-INF)
	pixels.fill(Color("a9d2dc"))
	var view := Vector3(-0.64,0.7,1).normalized()
	var right := Vector3.UP.cross(view).normalized()
	var up := view.cross(right)
	for item in cell.find_children("*","MeshInstance3D",true,false):
		var verts: PackedVector3Array = item.mesh.get_faces()
		var tint: Color = item.mesh.material.albedo_color
		for i in range(0,verts.size(),3):
			var pts := PackedVector3Array()
			for k in range(3):
				var v: Vector3 = item.global_transform*verts[i+k]-cell.global_position-Vector3(-2,3,43)
				pts.append(Vector3(640+v.dot(right)*12.5,429-v.dot(up)*12.5,v.dot(view)))
			var n := (pts[1]-pts[0]).cross(pts[2]-pts[0])
			if n.z<=0: continue
			n = Vector3(n.x*12.5,-n.y*12.5,n.z).normalized()
			var light := 0.63+0.46*maxf(0,n.dot(Vector3(-0.52,0.79,0.31)))
			a09_tri(pts[0],pts[1],pts[2],Color(tint.r*light,tint.g*light,tint.b*light))
	print("PNG ",pixels.save_png("user://a09_caldris.png"))

func a09_tri(a: Vector3,b: Vector3,c: Vector3,color: Color):
	var u := b-a
	var v := c-a
	var det := u.x*v.y-u.y*v.x
	if det<0.00001: return
	for y in range(maxi(0,floori(min(a.y,b.y,c.y))),mini(H,ceili(max(a.y,b.y,c.y)))):
		for x in range(maxi(0,floori(min(a.x,b.x,c.x))),mini(W,ceili(max(a.x,b.x,c.x)))):
			var dx := x+0.5-a.x
			var dy := y+0.5-a.y
			var s := (dx*v.y-dy*v.x)/det
			var t := (dy*u.x-dx*u.y)/det
			if s<0 or t<0 or s+t>1: continue
			var z := a.z+s*u.z+t*v.z
			var idx := y*W+x
			if z>depth[idx]:
				depth[idx] = z
				pixels.set_pixel(x,y,color)
