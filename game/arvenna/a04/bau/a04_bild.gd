extends RefCounted
# CPU-Projektion der Laufzeitmeshes für Systeme ohne Display.
const W = 1280
const H = 720
var img = Image.create(W,H,false,Image.FORMAT_RGB8)
var depth = PackedFloat32Array()
var camera
var sun = Vector3(.5,.8,-.52).normalized()

func zeichnen(test):
	camera = test.auge
	test.figur.position = test.ANKER+Vector3(-3.8,2.1,-32)
	camera.look_at(test.to_global(test.ANKER+Vector3(4,4.7,-8)))
	var post = "--a04-posten" in OS.get_cmdline_user_args()
	if post:
		test.figur.position = Vector3(269.0,36.9,1536.2)
		camera.look_at(Vector3(276,39.45,1555))
	depth.resize(W*H)
	for y in H:
		img.fill_rect(Rect2i(0,y,W,1),Color("7ca6bf").lerp(Color("f9dbaa"),float(y)/420) if y<420 else Color("829252"))
	for node in test.ort.find_children("*","MeshInstance3D",true,false):
		var mid = node.global_position
		if node.mesh is ArrayMesh:
			mid = node.get_aabb().get_center()
		if mid.distance_to(camera.global_position)>220 and node.scale.length()<50:
			continue
		var face = node.mesh.get_faces()
		var tint = (Color("768850") if node.name=="a04_boden" else Color("b99060")) if node.mesh is ArrayMesh else node.mesh.material.albedo_color
		for i in range(0,face.size(),3):
			var a = node.global_transform*face[i]
			var b = node.global_transform*face[i+1]
			var c = node.global_transform*face[i+2]
			var n = (c-a).cross(b-a).normalized()
			if n.dot(camera.global_position-a)<0: continue
			var color = tint*(.63+.58*maxf(0,n.dot(sun)))
			if not node.mesh is ArrayMesh and node.mesh.material.emission_enabled: color = tint
			color = color.lerp(Color("efd5ab"),clampf((mid.distance_to(camera.global_position)-25)/110,0,.54))
			var pts = []
			for p in [a,b,c]:
				pts.append(camera.to_local(p))
			var cut = []
			for j in 3:
				var p = pts[j-1]
				var q = pts[j]
				if (p.z<-.2)!=(q.z<-.2):
					cut.append(p.lerp(q,(-.2-p.z)/(q.z-p.z)))
				if q.z<-.2: cut.append(q)
			for j in cut.size():
				var p = cut[j]
				cut[j] = Vector3(640-565*p.x/p.z,360+565*p.y/p.z,-1/p.z)
			for j in range(2,cut.size()):
				tri(cut[0],cut[j-1],cut[j],color)
	a04_schilder(test.ort)
	print("PNG ",img.save_png("user://a04_posten.png" if post else "user://a04_dornwacht.png"))

func tri(a:Vector3,b:Vector3,c:Vector3,col:Color):
	if maxf(a.x,maxf(b.x,c.x))<0 or minf(a.x,minf(b.x,c.x))>=W: return
	if a.y>b.y:
		var t=a
		a=b
		b=t
	if b.y>c.y:
		var t=b
		b=c
		c=t
	if a.y>b.y:
		var t=a
		a=b
		b=t
	for y in range(maxi(0,ceili(a.y)),mini(H,ceili(c.y))):
		var l=a.lerp(c,(y-a.y)/(c.y-a.y))
		var r=a.lerp(b,(y-a.y)/(b.y-a.y)) if y<b.y else b.lerp(c,(y-b.y)/(c.y-b.y))
		if l.x>r.x:
			var t=l
			l=r
			r=t
		for x in range(maxi(0,ceili(l.x)),mini(W,ceili(r.x))):
			var z=lerpf(l.z,r.z,(x-l.x)/(r.x-l.x))
			var idx=y*W+x
			if z>depth[idx]:
				depth[idx]=z
				img.set_pixel(x,y,col)

func a04_schilder(ort):
	var font = {"B":"e99e99e","·":"0002000","Ü":"9099996","A":"699f999","C":"7888887","D":"e99999e","E":"f88e88f","F":"f88e888","G":"788b997","H":"999f999","I":"7222227","L":"888888f","M":"9ff9999","N":"9ddbb99","O":"6999996","R":"e99ea99","S":"788611e","T":"f222222","U":"9999996","W":"9999ff9","Z":"f11248f"," ":"0000000"}
	for schild in ort.find_children("*","Label3D",true,false):
		var p = camera.to_local(schild.global_position)
		if p.z>=0 or p.length()>36:continue
		var k = -minf(.073,6.1*schild.pixel_size)*565/p.z
		var msg = schild.text.replace("ß","ss").to_upper()
		for i in msg.length():
			for j in 7:
				var bits = font.get(msg[i],"0000000")[j].hex_to_int()
				for x in 4:
					if bits & (8>>x):
						var u = 640-565*p.x/p.z+(i*5+x-msg.length()*2.5)*k
						var v = 360+565*p.y/p.z+(j-3.5)*k
						img.fill_rect(Rect2i(roundi(u),roundi(v),maxi(1,roundi(k)),maxi(1,roundi(k))),schild.modulate)
