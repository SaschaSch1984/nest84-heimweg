# Orthografische Geometrieprüfung ohne Display. Getrennt von der Testszene.
extends SceneTree
const W = 1600
const H = 940
const CENTER = Vector3(-640,27,-1513)
var sun := Vector3(-.6,.95,.56).normalized()
var view := Basis.looking_at(Vector3(-.31,-.54,-1))
var light := Basis.looking_at(-sun)
var depth := PackedFloat32Array()
var shadow := PackedFloat32Array()
var img := Image.create_empty(W,H,false,Image.FORMAT_RGB8)
var to_light := light.inverse()*view

func _initialize():
	call_deferred("draw_scene")

func draw_scene():
	var scene = load("res://arvenna/a06/bau/region.tscn").instantiate()
	root.add_child(scene)
	depth.resize(W*H)
	depth.fill(-500)
	shadow = depth.duplicate()
	img.fill(Color("a9cedb"))
	for pass_id in [0,1]:
		var axes := light if pass_id==0 else view
		for node in scene.find_children("*","MeshInstance3D",true,false):
			var mesh: BoxMesh = node.mesh
			var tf: Transform3D = node.global_transform
			tf.origin -= CENTER
			if tf.origin.length()>45 and mesh.size.length()<40:
				continue
			var pts := mesh.get_faces()
			for i in range(0,pts.size(),3):
				var a: Vector3 = tf*pts[i]
				var b: Vector3 = tf*pts[i+1]
				var c: Vector3 = tf*pts[i+2]
				var n := (c-a).cross(b-a).normalized()
				if n.dot(axes.z)<=0:
					continue
				tri(project(axes,a),project(axes,b),project(axes,c),mesh.material.albedo_color,n,pass_id)
	img.resize(1280,752,Image.INTERPOLATE_LANCZOS)
	quit(img.save_png("res://arvenna/a06/bau/a06_Kleehagen.png"))

func project(axes: Basis,v: Vector3) -> Vector3:
	return (v*axes)*Vector3(39,-39,39)+Vector3(W/2,H/2,0)

func tri(p: Vector3,q: Vector3,r: Vector3,col: Color,n: Vector3,k: int):
	var u := q-p
	var v := r-p
	var det := u.x*v.y-u.y*v.x
	if absf(det)<.001:
		return
	var arr := shadow if k==0 else depth
	var brightness := maxf(0,n.dot(sun))*.52
	var ambient := .62+.15*n.y
	for y in range(maxi(0,floori(minf(p.y,minf(q.y,r.y)))),mini(H,ceili(maxf(p.y,maxf(q.y,r.y))))):
		for x in range(maxi(0,floori(minf(p.x,minf(q.x,r.x)))),mini(W,ceili(maxf(p.x,maxf(q.x,r.x))))):
			var a := ((x+.5-p.x)*v.y-(y+.5-p.y)*v.x)/det
			var b := ((y+.5-p.y)*u.x-(x+.5-p.x)*u.y)/det
			if a<0 or b<0 or a+b>1:
				continue
			var z := p.z+a*u.z+b*v.z
			var j := y*W+x
			if arr[j]>=z:
				continue
			arr[j]=z
			if k==1:
				var s := to_light*Vector3(x+.5-W/2,H/2-y-.5,z)
				var sx := floori(s.x+W/2)
				var sy := floori(H/2-s.y)
				var dark := sx>=0 and sx<W and sy>=0 and sy<H and shadow[sy*W+sx]>s.z+2.3
				img.set_pixel(x,y,col*(ambient if dark else ambient+brightness))
