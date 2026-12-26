extends RefCounted
## Only the campaign's Windpass exit. Never alter the cached PackedScene or the A05 records.
const EAST_SCENE = "res://arvenna/a05/bau/cells/a05_e2_4_m1.tscn"
const EAST_STOP = "a05_e2_4_-1_0"
const Z = -147.
const FIRST = 828.
const LAST = 1024.

# The same cubic as qa/e2/ausgang/ostprofil.py. Join the measured E2 slope at X1024.
static func height(x:float,z:float) -> float:
	var t:=clampf((x-FIRST)/(LAST-FIRST),0.,1.)
	var edge:=9.2571 - (z-Z)*.0258
	return 21. + (edge-21.)*t*t*(3.-2.*t) - 196.*.0734*t*t*(t-1.)

# Must be called on the detached instance, before any meshes, bodies or signs are built.
# Fail closed on modified gate assets, including a duplicate ID.
static func unlock(item:Node3D) -> bool:
	if item==null or item.scene_file_path!=EAST_SCENE or item.is_inside_tree() or item.get_child_count()!=0:
		return false
	var parts=item.get("parts")
	if not parts is Array:return false
	var found:=-1
	for i in parts.size():
		var p=parts[i]
		if not p is Array or p.is_empty():return false
		if p[0]!=EAST_STOP:continue
		if found>=0 or p.size()!=13 or p[1]!="Bau" or p[9]!=true or p[10]!=0 or p[12]!="Altstadt · gesperrt":return false
		if not Vector3(p[2],p[3],p[4]).is_equal_approx(Vector3(1056,8.8,-147)):return false
		if not Vector3(p[5],p[6],p[7]).is_equal_approx(Vector3(1.,1.6,18.)):return false
		found=i
	if found<0:return false
	var copy=parts.duplicate()
	copy.remove_at(found)
	item.set("parts",copy)
	return true

# The old game renders a purely visual apron to X1485 and a second ring of
# procedural mountains. Fold back the east apron around the new route, and
# omit only distant mountain groups that would stand ON the approach.
static func _horizon(land:Node3D) -> void:
	var rim=land.get_node("Gebirgsrand")
	var data=rim.mesh.surface_get_arrays(0)
	var pts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	for i in pts.size():
		var p:=pts[i]
		if p.x<1484. or absf(p.z)>900.:continue
		var z:=p.z/1.45
		var width:=absf(z-Z)
		var inset:=Vector3(LAST+28.*smoothstep(8.,80.,width),-4.,z)
		pts[i]=inset.lerp(p,smoothstep(170.,290.,width))
	data[Mesh.ARRAY_VERTEX]=pts
	rim.mesh.clear_surfaces()
	rim.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	rim.mesh.surface_set_material(0,land.material)
	var sky=land.get_node("Fernsicht")
	var far=sky.mesh.surface_get_arrays(0)
	var verts:PackedVector3Array=far[Mesh.ARRAY_VERTEX]
	var keep:=PackedInt32Array()
	# land._skyline: 9 triangular flanks of three triangles, 6 four-triangle foothills.
	const MOUNTAIN=3*(9*3+6*4)
	for i in 208:
		var low:=INF
		for j in range(MOUNTAIN*i,MOUNTAIN*(i+1)):
			var v:=verts[j]
			if v.x>LAST:
				low=minf(low,absf(v.z-(Z+(v.x-1056.)*275./4576.)))
		if low>=85.:
			for j in range(MOUNTAIN*i,MOUNTAIN*(i+1)):keep.append(j)
	for j in range(208*MOUNTAIN,verts.size()):keep.append(j)
	far[Mesh.ARRAY_INDEX]=keep
	sky.mesh.clear_surfaces()
	sky.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,far)
	sky.mesh.surface_set_material(0,land.material)

# First two A05 triangles in the 32 m approach. Cosmetic top layer only.
# Collisions at or beyond x=1024 are supplied exclusively by the E2 cells.
static func _p(x:float,across:float) -> Vector3:
	var z:=Z+across
	var h:=height(x,z)
	if x>LAST:
		var k:=3.302196/128.
		var a:=8.766938-(z+128.)*k-(x-LAST)*(.766938+30.*k)/21.
		var b:=8.+.766938*(1045.-x)/21.
		h=maxf(8.,maxf(a,b))
	return Vector3(x,h,z)

static func _road(land:Node3D) -> void:
	var faces:=PackedVector3Array()
	var edges:=[-3.,-2.71,-1.03,-.68,.68,1.03,2.71,3.]
	var earth:=Color("d4ad75")
	var rut:=Color("bf9565")
	var border:=Color("ad9370")
	for x in range(828,1056):
		var a:=_p(x,-3.)
		var b:=_p(x,3.)
		var c:=_p(x+1,-3.)
		var d:=_p(x+1,3.)
		if x<1024:faces.append_array(PackedVector3Array([a,c,b,d,b,c]))
		for i in 7:
			var u:float=edges[i]
			var v:float=edges[i+1]
			var tint:=border if i==0 or i==6 else rut if i==2 or i==4 else earth
			tint=tint.lerp(Color("d8b47d"),smoothstep(1030.,1056.,x))
			tint=tint.darkened(.018+.018*cos(1.47*x+i))
			var lift:=Vector3.UP*.012
			land._quad(_p(x,u)+lift,_p(x,v)+lift,_p(x+1,v)+lift,_p(x+1,u)+lift,tint)
	land._done("Ostweg",false)
	var body:=StaticBody3D.new()
	body.name="WindpassFahrbahn"
	body.collision_mask=0
	var shape:=ConcavePolygonShape3D.new()
	shape.backface_collision=true
	shape.set_faces(faces)
	var collision:=CollisionShape3D.new()
	collision.shape=shape
	body.add_child(collision)
	land.add_child(body)

static func _post(land:Node3D,x:float,side:int,major:bool) -> void:
	var p:=_p(x,side*(5.2 if major else 4.65))
	var y:=Vector3.UP
	var h:=4.85 if major else 1.28
	var w:=1.35 if major else .45
	land._block(p.x,p.z,w,w)
	land._box(p+y*(h*.5-.18),Vector3(w,h+.4,w),Color("746957") if major else land.BEAM)
	if major:
		for i in 7:
			land._box(p+y*(i*.67+.295),Vector3(1.42,.625,1.42),Color("b1a695").darkened((i%3)*.07))
		land._box(p+y*4.77,Vector3(1.76,.31,1.76),land.CHALK)
		land._tube(p+y*4.92,p+y*6.38,1.45,.15,land.SLATE,8)
		land._tube(p+y*6.33,p+y*6.87,.21,.03,land.GOLD,6)
		land._banner(p+Vector3(0,4.27,-.82*side),1.08,2.23,Color("17615f"))
		for facing in [-1,1]:
			var q:=p+Vector3(.98*facing,3.54,0)
			land._lantern(q)
			land._beam(q+y*.48,p+y*4.02,.11,land.BEAM)
	else:
		land._box(p+y*h,Vector3(.59,.19,.59),land.STONE)
		land._box(p+y*.88,Vector3(.49,.12,.49),land.GOLD)

static func _sign(land:Node3D,x:float,side:int,text:String) -> void:
	var p:=_p(x,side*4.64)
	land._block(p.x,p.z,.34,.34)
	land._box(p+Vector3.UP*1.41,Vector3(.26,3.08,.26),land.BEAM)
	land._box(p+Vector3.UP*2.35,Vector3(.22,.91,2.76),land.BRASS)
	land._box(p+Vector3.UP*2.35,Vector3(.29,.77,2.64),Color("174247"))
	land._lantern(p+Vector3.UP*3.23)
	var sign:=Label3D.new()
	sign.name="Wegweiser"
	sign.font_size=58
	sign.pixel_size=.0062
	sign.modulate=Color("ffeaaf")
	sign.outline_size=3
	sign.double_sided=false
	sign.text=text
	sign.position=p+Vector3(.17*side,2.35,0)
	sign.rotation.y=side*PI*.5
	sign.visibility_range_end=55.
	land.add_child(sign)

static func install(land:Node3D) -> void:
	if land.has_node("WindpassFahrbahn"):return
	_horizon(land)
	land._space()
	_road(land)
	_sign(land,839.,-1,"Kleehagen")
	_sign(land,1011.,1,"Aurecanto")
	for side in [-1,1]:
		_post(land,865.,side,true)
		_post(land,1018.,side,true)
		for x in range(882,1009,18):_post(land,x,side,false)
	land._done("Windpass · Osttor")
