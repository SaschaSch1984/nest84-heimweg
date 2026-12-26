extends Node3D

# District-local triangles cut at the global 256 m grid. One collision surface per tile.
@export_multiline var a08_payload:String
var a08_grove:Node3D

func _ready():
	a08_surface()

func a08_material(tint):
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(tint)
	return mat

func a08_solid(at,size,col):
	var body=StaticBody3D.new()
	add_child(body)
	body.position=at-position
	var ob=CollisionShape3D.new()
	ob.shape=BoxShape3D.new()
	ob.shape.size=size
	body.add_child(ob)
	var v=MeshInstance3D.new()
	v.mesh=BoxMesh.new()
	v.mesh.size=size
	v.material_override=a08_material(col)
	body.add_child(v)

func a08_marker(p,words):
	var label=Label3D.new()
	add_child(label)
	label.position=p-position
	label.text=words
	label.pixel_size=.022
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.visibility_range_end=80
	label.outline_size=9
	label.modulate=Color("ffe6aa")

func a08_height(x,z,faces):
	for i in range(0,faces.size(),3):
		var a=faces[i]
		var b=faces[i+1]
		var c=faces[i+2]
		var p=Vector2(x,z)
		var u=Vector2(a.x,a.z)
		var v=Vector2(b.x,b.z)
		var w=Vector2(c.x,c.z)
		if minf((v-u).cross(p-u),minf((w-v).cross(p-v),(u-w).cross(p-w)))>=-.0002:
			var n=(b-a).cross(c-a)
			return a.y-((x-a.x)*n.x+(z-a.z)*n.z)/n.y
	return 0.0

func a08_surface():
	var pack=JSON.parse_string(a08_payload)
	var all=PackedVector3Array()
	for k in 2:
		var pts=PackedVector3Array()
		for i in range(0,pack[k].size(),3):
			pts.append(Vector3(pack[k][i],pack[k][i+1],pack[k][i+2])-position)
		if pts.is_empty():continue
		all.append_array(pts)
		var mesh=ArrayMesh.new()
		var buffers=[]
		buffers.resize(Mesh.ARRAY_MAX)
		buffers[Mesh.ARRAY_VERTEX]=pts
		var normals=PackedVector3Array()
		for j in range(0,pts.size(),3):
			var n=(pts[j+2]-pts[j]).cross(pts[j+1]-pts[j]).normalized()
			normals.append_array(PackedVector3Array([n,n,n]))
		buffers[Mesh.ARRAY_NORMAL]=normals
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,buffers)
		var surface=MeshInstance3D.new()
		surface.name="a08_fahrbahn" if k else "a08_land"
		surface.mesh=mesh
		surface.material_override=a08_material("ba996f" if k else "839151")
		add_child(surface)
	var body=StaticBody3D.new()
	body.name="a08_terrain"
	add_child(body)
	var floor_shape=CollisionShape3D.new()
	floor_shape.shape=ConcavePolygonShape3D.new()
	if not pack[4].is_empty():
		all.clear()
		for i in range(0,pack[4].size(),3): all.append(Vector3(pack[4][i],pack[4][i+1],pack[4][i+2])-position)
	var pivot=Vector3(round(all[0].x/128)*128,0,round(all[0].z/128)*128)
	body.position=pivot
	var local_faces=all.duplicate()
	for k in local_faces.size(): local_faces[k]-=pivot
	floor_shape.shape.set_faces(local_faces)
	body.add_child(floor_shape)
	for block in pack[2]:
		var r=block.rect
		var x=r[0]+r[2]/2
		var z=r[1]+r[3]/2
		var y=a08_height(x-position.x,z-position.z,all)+position.y
		a08_solid(Vector3(x,y+block.height*.5,z),Vector3(r[2],block.height,r[3]),block.color)
		a08_interior(block,Vector3(x,y,z))
		var labels={"a08_p06":"Rabenfurt","a08_p13":"Dornwacht","a08_p17":"Ostkap","a08_lotsen":"Lotsen","a08_kai":"Frachtkai"}
		if labels.has(block.site):a08_marker(Vector3(x,y+block.height+1,z),labels[block.site])
		if block.site=="a08_koenigssitz" and x==-4598:a08_marker(Vector3(x,y+10,z),"Regierungssitz · Veyrath")
		if block.site=="a08_reiterhof" and block.height==1:
			a08_marker(Vector3(x,y+3,z),"Reiterhof · Grauwölfe und Ährensiegel\nBotentasche")
			for s in [-1,1]:
				a08_solid(Vector3(x+s*.32,y+1.56,z),Vector3(.17,1.12,.17),"d09e37")
			a08_solid(Vector3(x,y+1.6,z),Vector3(.44,.46,.5),"abb2bb")
		if block.site=="a08_lager" and block.height==1:a08_marker(Vector3(x,y+3,z),"Küstenlager")
	if pack[3].is_empty():return
	a08_grove=Node3D.new()
	add_child(a08_grove)
	for p in pack[3]:
		var v=MeshInstance3D.new()
		v.mesh=CylinderMesh.new()
		v.mesh.radial_segments=5
		v.mesh.top_radius=0
		v.mesh.bottom_radius=4
		v.mesh.height=13
		v.position=Vector3(p[0],a08_height(p[0],p[1],all)+6.1,p[1])
		v.visibility_range_end=520
		v.material_override=a08_material("385844")
		a08_grove.add_child(v)

# Interior sites only. All input positions are district-local, including E1 offset cells.
var a08_paints={}
var a08_models={}
var a08_trim:Node3D
const A08_SLATE="35465b"
const A08_TRUSS="593928"
const A08_BRASS="d9a456"
const A08_STONE="aaa593"
const A08_PORT="256067"

func a08_piece(p:Vector3,size:Vector3,color:String,angle:=0.,fine:=false):
	var v=MeshInstance3D.new()
	if not a08_models.has(size):
		var m=BoxMesh.new()
		m.size=size
		a08_models[size]=m
	if not a08_paints.has(color):
		var mat=a08_material(color)
		mat.roughness=.88
		if color==A08_BRASS:
			mat.metallic=.58
			mat.roughness=.34
		elif color=="ffd881":
			mat.emission_enabled=true
			mat.emission=Color("d68539")
			mat.emission_energy_multiplier=.75
		a08_paints[color]=mat
	v.mesh=a08_models[size]
	v.material_override=a08_paints[color]
	v.position=p-position
	v.rotation.z=angle
	v.visibility_range_end=55 if fine else 180
	if fine:
		if not a08_trim:
			a08_trim=Node3D.new()
			a08_trim.name="a08_fein"
			add_child(a08_trim)
		a08_trim.add_child(v)
	else:add_child(v)
	return v

func a08_board(id:String,p:Vector3,words:String,width:float,side:int):
	var mount=a08_piece(p,Vector3(width,.76,.12),A08_SLATE)
	mount.name=id
	for dy in [-.34,.34]:
		a08_piece(p+Vector3(0,dy,.07*side),Vector3(width,.045,.04),A08_BRASS)
	var text=Label3D.new()
	text.position=p-position+Vector3(0,0,.09*side)
	text.text=words
	text.modulate=Color("fff1d0")
	text.font_size=48
	text.pixel_size=minf(.007,width/(32.*words.length()))
	text.rotation.y=PI if side<0 else 0.
	text.visibility_range_end=60
	text.shaded=false
	add_child(text)

func a08_interior(ob:Dictionary,p:Vector3):
	var w=ob.rect[2]
	var depth=ob.rect[3]
	var h=ob.height
	if ob.site=="a08_koenigssitz":
		for level in [.48,h-.42]:
			a08_piece(p+Vector3.UP*level,Vector3(w,.4,depth+.14),A08_STONE)
		if w<5:return
		var front=p+Vector3.FORWARD*(depth*.5+.08)
		for i in [-1,0,1]:
			var bay=front+Vector3(i*w*.28,h*.6,0)
			a08_piece(bay,Vector3(1.05,2.72,.12),A08_SLATE)
			for j in [-1,1]:
				a08_piece(bay+Vector3(j*.19,0,-.08),Vector3(.23,2.18,.06),"ffd881",0,true)
			a08_piece(bay+Vector3(0,1.45,0),Vector3(1.6,.22,.4),A08_STONE)
		if h==16:
			for i in 5:
				for side in [-1,1]:
					a08_piece(p+Vector3((i-2)*1.25,16.45,side*2.62),Vector3(.76,.96,.76),A08_STONE)
			a08_piece(front+Vector3(0,4,0),Vector3(1.65,5,.22),"8c2439")
			for a in [-.55,.55]:
				a08_piece(front+Vector3(0,4,-.14),Vector3(.15,1.95,.07),A08_BRASS,a,true)
		if h==9:
			if p.x< -4608:a08_board("a08_hof",front+Vector3(0,2.5,-.1),"Königshof · Veyrath",5,-1)
			else:a08_board("a08_kanzleiweg",p+Vector3(0,2.5,depth*.5+.12),"Kanzlei · Nordost",5,1)
	elif ob.site in ["a08_reiterhof","a08_lager","a08_ostwerft"]:
		var port=ob.site!="a08_reiterhof"
		var hue=A08_PORT if port else "92372a"
		if h==6:
			var face=p+Vector3.FORWARD*(depth*.5+.08)
			for s in [-1,1]:
				a08_piece(face+Vector3(s*1.05,1.9,-.008),Vector3(2,3.8,.16),A08_TRUSS)
				a08_piece(face+Vector3(s*1.05,1.9,-.11),Vector3(.16,3.82,.12),"ab7e4e",s*.43)
				for t in [.55,3.25]:a08_piece(face+Vector3(s*1.05,t,-.12),Vector3(1.8,.14,.08),A08_SLATE)
			a08_piece(p+Vector3.UP*6.15,Vector3(w+.6,.38,depth+.6),hue)
			if port:a08_board("a08_fracht",face+Vector3.UP*4.65,"Ostwerft · Frachthalle",6,-1)
			else:a08_board("a08_garnison",face+Vector3.UP*4.65,"Garnison · Pferdewechsel",7,-1)
		elif h==4 and w==1:
			for dz in [-4.7,0,4.7]:
				a08_piece(p+Vector3(0,2,dz),Vector3(1.05,4,.26),A08_TRUSS)
			a08_piece(p+Vector3.UP*3.7,Vector3(1.15,.32,10.2),hue)
		elif h==4 and w==11:
			var centre=p+Vector3.FORWARD*5
			for side in [-1,1]:
				var panel=centre+Vector3(side*3.45,5.09,0)
				a08_piece(panel,Vector3(7.36,.24,11.1),hue,-side*.30)
				for j in range(-4,6):
					a08_piece(panel+Vector3(0,.15,j),Vector3(7.36,.09,.11),A08_TRUSS,-side*.30,true)
			a08_piece(centre+Vector3(0,4,-5),Vector3(13.2,.36,.35),A08_TRUSS)
			if port:a08_board("a08_lagerweg",centre+Vector3(0,3.55,-5.2),"Küstenlager · Annahme",6,-1)
			else:a08_board("a08_hofweg",centre+Vector3(0,3.55,-5.2),"Grauwölfe und Ährensiegel",7,-1)
		elif h==1:
			for i in range(-3,4):
				a08_piece(p+Vector3(i*.55,.5,-.51),Vector3(.52,.91,.04),"925c36" if i%2 else "78442c",0,true)
			for s in [-1,1]:
				a08_piece(p+Vector3(s*1.6,.5,-.55),Vector3(.09,.95,.04),A08_BRASS,0,true)
			if port:
				for i in [-1,1]:
					a08_piece(p+Vector3(i,1.27,0),Vector3(.83,.54,.65),"b69058")
					a08_piece(p+Vector3(i,1.27,0),Vector3(.11,.56,.67),A08_PORT)
			else:
				a08_piece(p+Vector3(1.2,1.24,0),Vector3(.75,.48,.46),"663224")
				a08_piece(p+Vector3(1.2,1.3,-.23),Vector3(.18,.18,.05),A08_BRASS)
