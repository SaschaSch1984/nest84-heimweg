extends SceneTree
# Orthografische CPU-Projektion der tatsächlichen BoxMesh-Flächen.
const W = 1440
const H = 900
var bild := Image.create_empty(W,H,false,Image.FORMAT_RGB8)
var tiefe := PackedFloat32Array()
var auge := Vector3(-.32,.68,1).normalized()
var rechts := Vector3.UP.cross(auge).normalized()
var oben := auge.cross(rechts)
var spanne := 27.0
func proj(p:Vector3)->Vector3:
	p -= Vector3(0,58,-259)
	return Vector3(W*.5+p.dot(rechts)*spanne,H*.5-p.dot(oben)*spanne,p.dot(auge))

func dreieck(a:Vector3,b:Vector3,c:Vector3,farbe:Color):
	var e := b-a
	var f := c-a
	var den := e.x*f.y-e.y*f.x
	if absf(den)<.001: return
	for y in range(maxi(0,floori(minf(a.y,minf(b.y,c.y)))),mini(H,ceili(maxf(a.y,maxf(b.y,c.y)))+1)):
		for x in range(maxi(0,floori(minf(a.x,minf(b.x,c.x)))),mini(W,ceili(maxf(a.x,maxf(b.x,c.x)))+1)):
			var u := ((x-a.x)*f.y-(y-a.y)*f.x)/den
			if u<-.00001: continue
			var v := ((y-a.y)*e.x-(x-a.x)*e.y)/den
			if v<-.00001 or u+v>1.00001: continue
			var z := a.z+u*e.z+v*f.z
			if tiefe[y*W+x]<z:
				tiefe[y*W+x]=z
				bild.set_pixel(x,y,farbe)

func _initialize(): call_deferred("bildbau")
func bildbau():
	var basis:String=get_script().resource_path.get_base_dir()
	var ort=load(basis.path_join("region.tscn")).instantiate()
	root.add_child(ort)
	await process_frame
	tiefe.resize(W*H)
	tiefe.fill(-10000)
	var licht := Vector3(-.65,1,.42)
	for teil in ort.find_children("*","MeshInstance3D",true,false):
		if not teil.mesh is BoxMesh: continue
		var m = teil.material_override if teil.material_override else teil.mesh.material
		var aabb:AABB=teil.mesh.get_aabb()
		var p := []
		for i in 8: p.append(teil.global_transform*aabb.get_endpoint(i))
		for seite in [[0,1,3,2],[4,6,7,5],[0,4,5,1],[2,3,7,6],[0,2,6,4],[1,5,7,3]]:
			var a:Vector3=p[seite[0]]
			var b:Vector3=p[seite[1]]
			var c:Vector3=p[seite[2]]
			var d:Vector3=p[seite[3]]
			var n := (b-a).cross(c-a).normalized()
			if n.dot(a-teil.global_position)<0: n=-n
			if n.dot(auge)<=0: continue
			var ton:Color=m.albedo_color*(.63+.54*maxf(0,n.dot(licht.normalized())))
			dreieck(proj(a),proj(b),proj(c),ton)
			dreieck(proj(a),proj(c),proj(d),ton)
			if a.y>56.1 or b.y>56.1:
				var s := []
				for q in [a,b,c,d]: s.append(proj(q-licht*(q.y-56.05)))
				dreieck(s[0],s[1],s[2],Color("635f4d"))
				dreieck(s[0],s[2],s[3],Color("635f4d"))
	quit(bild.save_png(basis.path_join("a03_Grauwehr.png")))
