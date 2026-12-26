extends Node3D

var a02_data: Dictionary
var a02_cache := {}
var a02_worker := Node3D.new()
var a02_gate := StaticBody3D.new()
var a02_details := Node3D.new()
var a02_closed := false
var a02_materials := {}
var a02_foam: Array[Node3D] = []

func a02_box(p: Vector3, size: Vector3, tint: String, solid := false, angle := 0.0, holder: Node3D = self) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	if not a02_cache.has(size):
		var cube := BoxMesh.new()
		cube.size = size
		a02_cache[size] = cube
	mesh.mesh = a02_cache[size]
	if not a02_materials.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tint)
		if tint in ["ffd080","dafbf1"]:
			mat.emission_enabled = true
			mat.emission = Color(tint)
			mat.emission_energy_multiplier = 0.55
		a02_materials[tint] = mat
	mesh.material_override = a02_materials[tint]
	var parent := holder
	if solid:
		var body := StaticBody3D.new()
		holder.add_child(body)
		parent = body
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
		body.position = p
		body.rotation.x = angle
	parent.add_child(mesh)
	if not solid:
		mesh.position = p
		mesh.rotation.x = angle
	if holder == a02_details:
		mesh.visibility_range_end = 105
	return mesh

func _ready() -> void:
	a02_data = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir().path_join("inhalt.json")))
	add_child(a02_details)
	add_child(a02_worker)
	add_child(a02_gate)
	a02_box(Vector3(0,27,128),Vector3(256,2,256),"237e84")
	for s in [-1,1]:
		a02_box(Vector3(s*79,37.85,128),Vector3(98,19.7,256),"70665d",true)
		a02_box(Vector3(s*79,47.85,128),Vector3(98,.3,256),"bfaa83",true)
		# Die Brüstungen bleiben mit dem jeweils tragenden Nachbarboden geladen.
		# Eckpfeiler verbinden sie beidseits mit den seitlichen Kesselmauern.
		for end_z in [0.45,255.55]:
			a02_box(Vector3(s*30.85,48.8,end_z),Vector3(.9,1.6,.9),"726455",true)
			a02_box(Vector3(s*30.85,49.65,end_z),Vector3(.9,.1,.9),"e5bd80")
		for z in [30,82,113,144,175,206,237]:
			for x in [46,76,106]:
				var h := float(9+(x+z)%8)
				a02_box(Vector3(s*x,52+h/2,z),Vector3(14,h-8,12),"e0bf8c" if z%2 else "e5d4ad")
				for k in [-1,1]:
					a02_box(Vector3(s*x,49.8+h,z+k*3.5),Vector3(15,.6,8.5),"a44832" if x!=76 else "365461",false,k*.53)
				a02_box(Vector3(s*x,48+h,z),Vector3(14,3,7),"633f35")
				for y in [51,54]:
					for dz in [-4,0,4]:
						a02_box(Vector3(s*(x-7),y,z+dz),Vector3(.2,2,1.4),"473a39",false,0,a02_details)
						a02_box(Vector3(s*(x-7.12),y,z+dz),Vector3(.1,1.5,1),"ffd080",false,0,a02_details)
				for dx in [-4,0,4]:
					for side in [-1,1]:
						a02_box(Vector3(s*x+dx,52,z+side*6.02),Vector3(1.7,2.4,.15),"554338",false,0,a02_details)
						a02_box(Vector3(s*x+dx,52,z+side*6.12),Vector3(1.3,2,.1),"ffd080",false,0,a02_details)
				a02_box(Vector3(s*(x+4),h+51,z+2),Vector3(1,5,1),"69554b")
		for i in range(3):
			var sign := Label3D.new()
			sign.text = ["←  Steinlager  ·  Westpass","Ostpass  →","Südpass  ↓"][i]
			sign.position = Vector3(s*30.4,50.6-i*.43,52.7)
			sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			sign.pixel_size = .008
			sign.visibility_range_end = 24
			add_child(sign)
		for i in range(13):
			var height := 35.0+sin(i*4.3)*9
			a02_box(Vector3(s*(5+9.6*i),28+height/2,5.6),Vector3(11,height,9.5),"455761" if i%2 else "53646a").rotation.y = sin(i)*.12
		a02_box(Vector3(s*23,37.8,56),Vector3(5,19.6,5),"857564")
		a02_box(Vector3(s*12,34,56-36*s),Vector3(1.2,11,1.2),"644330")
		a02_box(Vector3(0,34,56+s*20),Vector3(1.7,11,2),"674735")
		a02_box(Vector3(s*15,47.75,56),Vector3(30,.5,6),"c9b797",true)
		a02_box(Vector3(s*15,48.015,56+s*1.6),Vector3(30,.03,.24),"97826b")
		a02_box(Vector3(s*78,48.014,56),Vector3(96,.028,6),"c9b797")
		for x in [6,17,28]:
			for side in [-1,1]:
				a02_box(Vector3(x*s,48.85,56+side*3.3),Vector3(.38,1.7,.39),"715746")
				a02_box(Vector3(x*s,49.94,56+side*3.3),Vector3(.32,.54,.32),"ffd080")
				a02_box(Vector3(x*s,50.25,56+side*3.3),Vector3(.53,.13,.53),"33434b")
			a02_box(Vector3(x*s,46.6,56),Vector3(1.3,1.8,6),"887462")
		a02_box(Vector3(14.4*s,39.8,56-36*s),Vector3(31.2,.4,2.4),"aa7144",true)
		a02_box(Vector3(27*s,39.8,56-34.4*s),Vector3(2.4,.4,.8),"aa7144",true)
		a02_box(Vector3(27*s,43.79,56-21.44*s),Vector3(2.4,.4,26.25),"be8652",true,-s*atan(.32))
		a02_box(Vector3(27*s,47.8,56-8.37*s),Vector3(2.4,.4,.74),"aa7144",true)
		a02_box(Vector3(27.9*s,47.8,56-7*s),Vector3(4.2,.4,2.4),"aa7144",true)
	a02_box(Vector3(0,39.78,56),Vector3(2.4,.44,69.6),"ba8651",true)
	for i in range(69):
		a02_box(Vector3(0,40.01,22+i),Vector3(2.38,.02,.055),"52382b",false,0,a02_details)
	for entry in a02_data.a02_kessel_blocks:
		var b: Array = entry.duplicate()
		var x : float = float(b[0])+128+b[2]/2
		var z : float = float(b[1])+b[3]/2
		var y := 48.0
		var angle := 0.0
		var height := 1.15
		var color := "6c4835"
		if b[2]==14:
			height = 8
			color = "e5d4ad"
		elif abs(x)<29 and abs(z-56)>3.5 or abs(x)<2 and b[3]>60:
			y = 40
			if abs(x)>24:
				y = clampf(40+(34-abs(z-56))*.32,40,48)
				if b[3]>10:
					angle = -signf(x)*atan(.32)
					b[3] *= 1.05
		elif b[2]==.5:
			height = 5
		elif b[2]==6:
			height = 3
		elif b[3]==.4 or b[2]==.4:
			color = "948475"
		a02_box(Vector3(x,y+height/2,z),Vector3(b[2],height,b[3]),color,true,angle)
		if height==1.15:
			a02_box(Vector3(x,y+1.16,z),Vector3(b[2],.12,b[3]),"d7af74",false,angle)
	a02_box(Vector3(0,57.55,9),Vector3(15,.85,9),"74d2d7")
	for i in range(17):
		var x := (i-8)*.89
		var z := 13.5+sin(i*3.7)
		a02_box(Vector3(x,43,z),Vector3(1,30,1.7),["57bcc7","a1e2db","70d9dc"][i%3])
		a02_foam.append(a02_box(Vector3(x,32+(i*7)%23,z+1),Vector3(.26,5,.15),"dafbf1"))
		a02_box(Vector3(x,28.5,z+1),Vector3(2,1.5+sin(i),4),"dafbf1")
	# Abgestufte Hausteinbögen über der freien Durchgangshöhe.
	for s in [-1,1]:
		for k in range(6):
			var rise := 2.7 * sqrt(1.0-pow(float(k)/6.0,2))
			a02_box(Vector3(s*(2+k*3.4),44.2+rise,56),Vector3(3.4,1.1,5.8),"847771")
	# Seilzug und offene Maurerhalle
	for dx in [-2,2]:
		a02_box(Vector3(-36+dx,55,76),Vector3(.6,14,.6),"543829")
		a02_box(Vector3(-36+dx,55,74),Vector3(.1,11,.1),"292934")
	a02_box(Vector3(-36,62,75),Vector3(6,1,4),"76472d")
	a02_box(Vector3(-36,53,74),Vector3(5,.4,3),"c48346")
	a02_box(Vector3(-38,53,45),Vector3(10,.5,10),"346065")
	for i in range(4):
		a02_box(Vector3(-39.5+i,49.4,43),Vector3(.8,.5,.7),"b5aba2")
	a02_box(Vector3(0,0.87,0),Vector3(.65,1.15,.42),"33676b",false,0,a02_worker)
	a02_box(Vector3(0,1.63,0),Vector3(.46,.46,.45),"d89a68",false,0,a02_worker)
	a02_box(Vector3(0,1.9,0),Vector3(.62,.15,.61),"aa4627",false,0,a02_worker)
	for x in [-.18,.18]:
		a02_box(Vector3(x,.23,0),Vector3(.24,.46,.34),"43312b",false,0,a02_worker)
	a02_gate.position = Vector3(0,40.8,71)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.4,1.6,.25)
	col.shape = shape
	a02_gate.add_child(col)
	a02_box(Vector3.ZERO,shape.size,"b44428",false,0,a02_gate)
	a02_set_state(10,false,false)

func _process(delta: float) -> void:
	for strip in a02_foam:
		strip.position.y = 31+fposmod(strip.position.y-31-delta*11,24)

func a02_set_state(hour: int, reduced: bool, closed: bool) -> void:
	var slot: Array = a02_data.actors[0].schedule[0 if hour>=6 and hour<18 else 1]
	a02_worker.position = Vector3(slot[1]+128,slot[2],slot[3])
	a02_details.visible = not reduced
	a02_closed = closed
	a02_gate.visible = closed
	a02_gate.collision_layer = 1 if closed else 0

func a02_talk(point: Vector3) -> String:
	if point.distance_to(a02_worker.global_position)>3:
		return ""
	var lines: Dictionary = a02_data.dialogues[0]
	return lines.closed if a02_closed else (lines.day if a02_worker.position.x == -38 else lines.night)
