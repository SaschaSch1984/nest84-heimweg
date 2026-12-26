extends Node3D

var data: Dictionary
var meshes := {}
var person := Node3D.new()
var details := Node3D.new()
var terrain := Node3D.new()
var house := Node3D.new()
var props := Node3D.new()
var routes := Node3D.new()
var group: Node3D
const WOOD = "563329"
const GOLD = "ffca60"

func part(x,y,z,w,h,d,c,shape=0,roll=0.0):
	var key = str([c,shape])
	if not meshes.has(key):
		var m
		if shape == 0:
			m = BoxMesh.new()
		else:
			m = CylinderMesh.new()
			m.radial_segments = 8
			m.height = 1
			m.top_radius = 0 if shape==2 else 0.5
			m.rings = 0
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(c)
		m.material = mat
		meshes[key] = m
	var a = MeshInstance3D.new()
	a.mesh = meshes[key]
	group.add_child(a)
	a.position = Vector3(x,y,z)
	a.rotation.z = roll
	a.scale = Vector3(w,h,d)
	a.visibility_range_end = 48 if group==details else (95 if group==props else 0)
	return a

func solid(id,x,z,w,d,h,y):
	var body = StaticBody3D.new()
	body.name = id
	group.add_child(body)
	body.position = Vector3(x,y,z)
	var box = CollisionShape3D.new()
	box.shape = BoxShape3D.new()
	box.shape.size = Vector3(w,h,d)
	body.add_child(box)

func _ready():
	data = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir().path_join("../inhalt.json")))
	for pair in [[terrain,"boden"],[props,"objekte"],[house,"lager"],[details,"details"],[person,"jette"],[routes,"wege"]]:
		pair[0].name = "a07_"+pair[1]
		add_child(pair[0])
	group = terrain
	for s in [-1,1]:
		part(0,-0.52,s*66.5,256,1,123,"879854")
		solid("a07_ufer"+str(s),0,s*66.5,256,123,1,-0.5)
		part(0,-0.23,s*5.15,256,0.44,0.35,"74684b")
	part(0,-0.39,0,256,0.1,10,"318d92")
	solid("a07_furt",0,0,6.08,10,0.6,-0.3)
	for side in [-1,1]:
		part(side*3.01,-0.22,0,0.06,0.44,10,"736657")
	solid("a07_steg",-10,0,3,10,0.4,-0.2)
	for i in 10:
		for j in 4:
			part(-2.25+j*1.5,-0.21,i-4.5,1.47,0.42,0.97,["998d79","afa18a","c4b598"][(i+j*2)%3])
	for i in 25:
		part(-10,-0.1,-4.8+i*0.4,3,0.2,0.38,"ab7143" if i%2 else "c79159")
	for x in [-11.35,-8.65]:
		for z in [-5,-2.5,0,2.5,5]:
			part(x,0.23,z,0.24,1.8,0.24,WOOD)
			part(x,1.14,z,0.28,0.09,0.28,GOLD)
		for y in [0.46,0.94]:
			part(x,y,0,0.15,0.12,10.2,"875033")
	group = routes
	for path in data.paths.slice(0,4):
		var prev
		var line = Node3D.new()
		line.name = path.id
		line.set_meta("points",path.points)
		routes.add_child(line)
		for p in path.points:
			var v = Vector2(p[0]-2176,p[1]+2176)
			if prev!=null:
				var mid = (v+prev)/2
				if v.y==-128:
					v += Vector2(0,1.4)
				if v.x==-128:
					v += Vector2(1.8,0)
				mid = (v+prev)/2
				var lane = part(mid.x,-0.052+path.width*0.001,mid.y,path.width,0.08,v.distance_to(prev),"caa36c")
				lane.rotation.y = atan2(v.x-prev.x,v.y-prev.y)
			prev = v
	for b in data.blocks.slice(0,30):
		var r = b.rect
		var x = r[0]-2176+r[2]/2
		var z = r[1]+2176+r[3]/2
		group = house if b.height==4 and not b.id.begins_with("a07_baum") else props
		solid(b.id,x,z,r[2],r[3],b.height,b.height/2)
		if b.color!="":
			part(x,b.height/2,z,r[2],b.height,r[3],b.color)
		if b.id.begins_with("a07_baum"):
			var t = 1.0+abs(sin(x*z))*0.6
			for i in 3:
				part(x,3+i*t,z,(4.6-i)*t,3.6*t,(4.6-i)*t,["215449","31705a","519060"][i],2)
		if b.id.begins_with("a07_kiste"):
			for y in [0.12,1.13]:
				part(x,y,z,1.29,0.12,1.29,WOOD)
			part(x,0.63,z+0.64,1.47,0.12,0.05,WOOD,0,0.72)
	group = house
	for s in [-1,1]:
		part(12+s*2.85,5.45,-14,6.92,0.27,9.7,"963e32",0,-s*0.55)
		for j in 9:
			part(12+s*(0.32+j*0.645),7.16-j*0.395,-14,0.8,0.13,9.8,"bc5439" if j%2 else "ad4632",0,-s*0.55)
		for z in [-10,-18]:
			part(12+s*2.85,5.36,z+s*0.01,6.9,0.24,0.55,WOOD,0,-s*0.55)
	for z in [-10,-18]:
		for j in 16:
			part(12,4.08+j*0.185,z,9.8-j*0.61,0.19,0.28,"cf9453")
		for x in [7,10.45,13.55,17,12]:
			var bottom = 3.65 if x==12 else 0.0
			var h = 6.95-abs(12-x)*0.61-bottom
			part(x,bottom+h/2,z,0.26,h,0.44,WOOD)
		for y in [3.7,4.06]:
			part(12,y,z,10.6,0.22,0.48,WOOD)
	for x in [8.75,15.25]:
		part(x,1.95,-9.82,1.72,1.85,0.13,WOOD)
		part(x,1.95,-9.73,1.46,1.59,0.08,"ffbc58")
		part(x,1.95,-9.65,0.1,1.62,0.12,WOOD)
		part(x,1.95,-9.65,1.48,0.1,0.12,WOOD)
	for x in [7,17]:
		for y in [0.25,3.75]:
			part(x,y,-14,0.43,0.35,8.4,WOOD)
		for z in [-12,-14,-16]:
			part(x,2,z,0.46,4,0.23,WOOD)
	part(12,4.82,-9.65,2.55,1.29,0.22,"174953")
	for i in [-1,1]:
		part(12+i*0.39,4.88,-9.51,0.94,0.11,0.1,GOLD,0,i*0.51)
		for y in [4.42,5.12]:
			part(12,y,-9.5,1.7,0.08,0.1,GOLD)
		part(12+i*0.82,4.77,-9.5,0.08,0.74,0.1,GOLD)
	part(12,1.04,-15,4.2,0.11,1.1,"cd9156")
	group = props
	for i in 12:
		var a = i*PI/6
		part(-8+0.87*sin(a),0.44,-11+0.87*cos(a),0.49,0.88,0.33,"b1a38b" if i%2 else "90877a").rotation.y = a
	part(-8,0.6,-11,1.55,0.1,1.55,"164d56",1)
	for s in [-1,1]:
		part(-8+s*0.86,1.48,-11,0.15,2.2,0.2,WOOD)
		part(-8+s*0.61,2.68,-11,1.51,0.17,2.5,"985039",0,-s*0.49)
	part(-8,1.95,-11,2.45,0.13,0.13,WOOD)
	part(-8,1.54,-11,0.04,0.85,0.04,GOLD)
	part(-8,1.06,-11,0.46,0.39,0.46,"7d4729",1)
	group = person
	part(0,0.59,0,0.65,1.2,0.52,"20626b",1)
	part(0,1.25,0,0.59,0.36,0.42,"c96739")
	part(0,1.59,0,0.4,0.44,0.4,"e6ab74",1)
	part(0,1.79,0,0.5,0.18,0.5,WOOD,1)
	for x in [-0.09,0.09]:
		part(x,1.59,0.19,0.045,0.06,0.045,WOOD)
	group = details
	for s in [-1,1]:
		for i in 24:
			var z = s*(5.6+i*0.83)
			for x in [-1.12,1.12]:
				part(x,-0.002,z,0.12,0.005,0.73,"b08a5d")
		for i in 36:
			var x = i*1.41-25
			if abs(x)>3.8 and abs(x+10)>2:
				part(x,-0.22,s*4.86,0.7+0.29*sin(i),0.46,0.59,"807d64",1)
	for x in [8.75,15.25]:
		part(x,1.02,-9.54,1.96,0.28,0.46,"884630")
		for i in 7:
			part(x-0.8+i*0.26,1.25,-9.51,0.28,0.27,0.32,"497735",1)
			part(x-0.8+i*0.26,1.43,-9.51,0.15,0.14,0.15,"ffbf38" if i%2 else "ef6854",1)
	var rng = RandomNumberGenerator.new()
	rng.seed = 707
	for i in 135:
		var x = rng.randf_range(-32,32)
		if abs(x)>3.2 and abs(x+10)>1.6:
			part(x,-0.33,rng.randf_range(-4.9,4.9),rng.randf_range(0.25,1.8),0.02,0.065,"91d7c8")
	for i in 220:
		var x = rng.randf_range(-30,30)
		var z = rng.randf_range(-22,22)
		if abs(x)>3.5 and abs(z)>5.4 and (abs(x)>20 or abs(z)>10 and x<0 or z>11):
			part(x,0.15,z,0.32,0.42,0.32,"638036" if i%4 else "f4c656",2)
	preload("a07_handwerk.gd").new().bauen(self)
	a07_hour(12)

func a07_hour(hour):
	for slot in data.hooks[0].schedule:
		if hour>=slot.hour:
			person.position = Vector3(slot.xz[0]-2176,0,slot.xz[1]+2176)

func a07_near(p):
	if p.distance_to(person.position)<2.7:
		return "a07_jette"
	if p.distance_to(Vector3(-8,0,-11))<2.4:
		return "a07_eimer"
	return ""

func a07_interact(p):
	match a07_near(p):
		"a07_jette": return data.dialogues[0].text
		"a07_eimer": return data.dialogues[1].text
	return ""
