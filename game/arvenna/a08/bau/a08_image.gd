extends RefCounted
# Optionaler CPU-Raster für Godot ohne DisplayServer. Nur Testszene.
const W=1280
const H=720
var img=Image.create_empty(W,H,false,Image.FORMAT_RGB8)
var depth=PackedFloat32Array()
var camera:Camera3D
var light=Vector3(-.55,1,.48).normalized()
func draw(region,cam):
	camera=cam
	camera.global_position=Vector3(-4608,20,3328)+Vector3(-6,9,34)
	camera.look_at(Vector3(-4604,24,3325))
	camera.fov=49
	depth.resize(W*H)
	for y in H:
		img.fill_rect(Rect2i(0,y,W,1),Color("7cb5d3").lerp(Color("f9e9c9"),min(1.0,y/320.0)))
	for n in region.find_children("*","MeshInstance3D",true,false):
		var f=n.mesh.get_faces()
		var tint=n.material_override.albedo_color
		for i in range(0,f.size(),3):
			var a=n.global_transform*f[i]
			var b=n.global_transform*f[i+1]
			var c=n.global_transform*f[i+2]
			var normal=(c-a).cross(b-a).normalized()
			if normal.dot(camera.global_position-a)<0: continue
			var color=tint*(.66+.48*maxf(0,normal.dot(light)))
			tri(a,b,c,color)
			if minf(a.y,minf(b.y,c.y))>20.06 and n.mesh.get_aabb().size.length()>1:
				tri(a-light*(a.y-20.055)/light.y,b-light*(b.y-20.055)/light.y,c-light*(c.y-20.055)/light.y,Color("827b70"))
	for l in region.find_children("*","Label3D",true,false):
		inscription(l)
	print("CPU image ",img.save_png(get_script().resource_path.get_base_dir()+"/a08_blick.png"))

func tri(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var inv=camera.global_transform.affine_inverse()
	var az=-(inv*a).z
	var bz=-(inv*b).z
	var cz=-(inv*c).z
	if minf(az,minf(bz,cz))<.2:
		if maxf(az,maxf(bz,cz))<.2:return
		if az<.2:
			if bz<.2: tri(a.lerp(c,(.22-az)/(cz-az)),b.lerp(c,(.22-bz)/(cz-bz)),c,color)
			elif cz<.2: tri(a.lerp(b,(.22-az)/(bz-az)),b,c.lerp(b,(.22-cz)/(bz-cz)),color)
			else:
				var p=a.lerp(b,(.21-az)/(bz-az))
				tri(p,b,c,color)
				tri(p,c,a.lerp(c,(.21-az)/(cz-az)),color)
		elif bz<.2: tri(b,c,a,color)
		else: tri(c,a,b,color)
		return
	var p=project(a)
	var q=project(b)
	var r=project(c)
	var u=q-p
	var v=r-p
	var det=u.cross(v)
	if absf(det)<.01:return
	var x0=maxi(0,floori(minf(p.x,minf(q.x,r.x))))
	var x1=mini(W,ceili(maxf(p.x,maxf(q.x,r.x))))
	for y in range(maxi(0,floori(minf(p.y,minf(q.y,r.y)))),mini(H,ceili(maxf(p.y,maxf(q.y,r.y))))):
		for x in range(x0,x1):
			var d=Vector2(x+.5,y+.5)-p
			var s=d.cross(v)/det
			var t=u.cross(d)/det
			if s<0 or t<0 or s+t>1: continue
			var z=(1-s-t)/az+s/bz+t/cz
			if z>depth[y*W+x]:
				depth[y*W+x]=z
				img.set_pixel(x,y,color)

func project(point:Vector3):
	var v=camera.global_transform.affine_inverse()*point
	return Vector2(W*.5,H*.5)+Vector2(v.x,-v.y)*H*.5/tan(deg_to_rad(camera.fov*.5))/(-v.z)

func inscription(l):
	var font={"G":"75517","R":"65655","A":"25755","U":"55557","S":"74717","T":"72222","E":"74747","I":"72227","N":"57775","D":"65556","O":"75557","W":"55572","C":"74447","H":"55755","K":"55655","Z":"71247","L":"44447","↑":"27222"}
	var words=l.text.to_upper().replace(" ","")
	if words.length()>12:return
	var scale_m=.081 if words.length()<9 else .061
	for k in words.length():
		if not font.has(words[k]):continue
		for j in 5:
			for i in 3:
				if int(font[words[k]][j]) & (4>>i):
					var p=l.global_position+Vector3((k*4+i-words.length()*2)*scale_m,(2-j)*scale_m,0)
					var dx=Vector3.RIGHT*scale_m
					var dy=Vector3.UP*scale_m
					tri(p,p+dx,p+dy,Color("ffe7b0"))
					tri(p+dx,p+dy,p+dx+dy,Color("ffe7b0"))
