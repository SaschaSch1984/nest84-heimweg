extends RefCounted
## QA only. Orthographic CPU projection of actual posed rig triangles for CI.
## This does not run the spatial shader or emulate the renderer.
var image:Image
var depth:=PackedFloat32Array()
var width:int
var height:int
var light:=Vector3(.51,.68,-.58).normalized()
var eye:=Vector3.FORWARD
var half_ray:=(light+eye).normalized()
var origin:Vector2
var zoom:float

func _init(w:int,h:int)->void:
	width=w*2
	height=h*2
	depth.resize(width*height)
	depth.fill(INF)
	image=Image.create(width,height,false,Image.FORMAT_RGBA8)

func _screen(p:Vector3)->Vector3:
	return Vector3(origin.x-p.x*zoom,origin.y-p.y*zoom,p.z)

func _shade(c:Color,n:Vector3)->Color:
	var tag:=roundi(c.a*32.)-20
	var lightness:=maxf(0.,light.dot(n))
	var shine:=pow(maxf(0.,half_ray.dot(n)),27.)
	var rim:=pow(1.-clampf(eye.dot(n),0.,1.),3.)
	var diffuse:=Color(c,1.)
	if c.a<.5:return diffuse.lightened(.32)
	var spec:=(.7 if tag in [2,7,9] else .15)*shine
	var sun:=Color(1.05,1.,.92)*lightness*.82
	var bounce:=Color(.49,.53,.64)*(.92+.14*n.y)
	var lit:=diffuse*(sun+bounce)+Color(.42,.8,1.)*rim*.31+Color(1.,.93,.74)*spec
	return Color(lit,1.).clamp()

func _triangle(a:Vector3,b:Vector3,c:Vector3,ca:Color,cb:Color,cc:Color)->void:
	var u:=b-a
	var v:=c-a
	var area:=u.x*v.y-u.y*v.x
	if area<=.00001:return
	var x0:=maxi(0,ceili(minf(a.x,minf(b.x,c.x))))
	var x1:=mini(width-1,floori(maxf(a.x,maxf(b.x,c.x))))
	var y0:=maxi(0,ceili(minf(a.y,minf(b.y,c.y))))
	var y1:=mini(height-1,floori(maxf(a.y,maxf(b.y,c.y))))
	var inv:=1./area
	var db:=cb-ca
	var dc:=cc-ca
	for y in range(y0,y1+1):
		var yy:=y-a.y
		var ix:=width*y
		for x in range(x0,x1+1):
			var xx:=x-a.x
			var wb:=(xx*v.y-yy*v.x)*inv
			if wb<0.:continue
			var wc:=(u.x*yy-u.y*xx)*inv
			if wc<0. or wb+wc>1.:continue
			var z:=a.z+u.z*wb+v.z*wc
			if depth[ix+x]<=z:continue
			depth[ix+x]=z
			image.set_pixel(x,y,ca+db*wb+dc*wc)

func mesh(node:MeshInstance3D,pose:Transform3D)->void:
	if node.mesh==null or not node.is_visible_in_tree():return
	var arrays:=node.mesh.surface_get_arrays(0)
	var pos:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var colors:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var basis:=pose.basis.orthonormalized()
	for i in range(0,pos.size()-2,3):
		var a:=_screen(pose*pos[i])
		var b:=_screen(pose*pos[i+1])
		var c:=_screen(pose*pos[i+2])
		if (b-a).cross(c-a).z<=.00001:continue
		var ca:=_shade(colors[i],basis*normals[i])
		var cb:=_shade(colors[i+1],basis*normals[i+1])
		var cc:=_shade(colors[i+2],basis*normals[i+2])
		_triangle(a,b,c,ca,cb,cc)

func portrait(actor,x:float,y:float,scale:float)->void:
	origin=Vector2(x,y)*2.
	zoom=scale*2.
	for part in actor.rig.values():
		if part is MeshInstance3D:mesh(part,part.global_transform)

func png(path:String)->Error:
	image.resize(width/2,height/2,Image.INTERPOLATE_LANCZOS)
	return image.save_png(path)
