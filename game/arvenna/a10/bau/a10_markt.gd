extends Node3D

var data: Dictionary
var meshes := {}
var palette := {}
var extras := []
var lina := Node3D.new()
var buildings := Node3D.new()
var ground := Node3D.new()
var props := Node3D.new()
var route := Node3D.new()

func _ready():
	var folder: String = get_script().resource_path.get_base_dir()
	data = JSON.parse_string(FileAccess.get_file_as_string(folder+"/inhalt.json"))
	for node in [ground, buildings, props, route, lina]:
		add_child(node)
	ground.name = "a10_boden"
	buildings.name = "a10_bau"
	props.name = "a10_ausstattung"
	route.name = "a10_wege"
	lina.name = "a10_lina"
	for f in JSON.parse_string(FileAccess.get_file_as_string(folder+"/a10_formen.json")):
		var parent_node = ground if f[10]=="Grund" else buildings
		if abs(f[0])<3 and f[1]<2.3 and f[2]<1:
			parent_node = props
		var m = part(parent_node, Vector3(32+f[0],f[1],26+f[2]),Vector3(f[3],f[4],f[5]),f[6])
		m.rotation_degrees = Vector3(0,f[7],f[8])
		if f[9]:
			m.visibility_range_end = 24
			extras.append(m)
	solid(ground,"a10_grund",Vector3(128,-0.12,128),Vector3(256,0.24,256))
	for block in data.blocks:
		if block.get("cell")!="a10_85_26": continue
		var r = block.rect
		solid(buildings,block.id,Vector3(r[0]-2304+r[2]/2,block.height/2,r[1]+3584+r[3]/2),Vector3(r[2],block.height,r[3]))
	for path in data.paths:
		if path.get("cell")!="a10_85_26": continue
		var line := Path3D.new()
		line.curve = Curve3D.new()
		line.name = path.id
		for p in path.points:
			line.curve.add_point(local(p))
		route.add_child(line)
	for h in data.hooks:
		if h.get("cell")!="a10_85_26": continue
		var point := Marker3D.new()
		point.name = h.id
		point.position = local(h.xz)
		route.add_child(point)
	a10_sign("W A G E N H O F",Vector3(48.47,4.35,32),-90)
	person(lina,"973832")
	a10_hour(10)

func local(p):
	return Vector3(p[0]-2304,0,p[1]+3584)

func a10_sign(words,at,angle):
	var label := Label3D.new()
	label.position = at
	label.rotation_degrees.y = angle
	label.text = words
	label.font_size = 60
	label.pixel_size = 0.005
	label.modulate = Color("ffdf90")
	label.visibility_range_end = 42
	props.add_child(label)

func part(parent_node,at,size,color):
	if not meshes.has(size):
		var box := BoxMesh.new()
		box.size = size
		meshes[size] = box
	if not palette.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(color)
		palette[color] = material
	var m := MeshInstance3D.new()
	m.mesh = meshes[size]
	m.material_override = palette[color]
	m.position = at
	if parent_node != ground:
		m.visibility_range_end = 115 if size.length()>3 else 55
	parent_node.add_child(m)
	return m

func solid(parent_node,id,at,size):
	var body := StaticBody3D.new()
	body.name = id
	body.position = at
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	parent_node.add_child(body)

func person(node,color):
	for x in [-0.12,0.12]:
		part(node,Vector3(x,0.34,0),Vector3(0.18,0.68,0.21),"423028")
		part(node,Vector3(2.2*x,1,0),Vector3(0.12,0.58,0.24),"f5d399")
		part(node,Vector3(x*0.68,1.52,0.16),Vector3(0.04,0.05,0.04),"38252a")
	part(node,Vector3(0,0.95,0),Vector3(0.44,0.8,0.33),color)
	part(node,Vector3(0,0.88,0.17),Vector3(0.39,0.59,0.04),"f7deb0")
	part(node,Vector3(0,1.5,0),Vector3(0.32,0.34,0.31),"cb8353")
	part(node,Vector3(0,1.69,0),Vector3(0.39,0.14,0.37),"4a2d24")
	part(node,Vector3(0,1.75,-0.18),Vector3(0.22,0.21,0.21),"4a2d24")

func a10_hour(hour):
	var state = data.npc.schedule.back()
	for s in data.npc.schedule:
		if hour>=s.hour:
			state = s
	lina.position = local(state.xz)
	route.get_node("a10_lina").position = lina.position
	return state.task

func a10_detail(reduced):
	if has_node("a10_handel"): get_node("a10_handel/a10_kleinteile").visible = not reduced
	for extra in extras:
		extra.visible = not reduced

func a10_near(world):
	var best = 1.65
	var result = {}
	for h in data.hooks:
		if h.get("cell")!="a10_85_26": continue
		var d = route.get_node(h.id).global_position.distance_to(world)
		if d<best:
			result = h
			best = d
	return result

func a10_use(world):
	var h = a10_near(world)
	if h.is_empty():
		return ""
	if h.id=="a10_druck":
		var sheet = part(props,Vector3(31.8,1.06,26.24),Vector3(0.84,0.025,0.52),"fff7dd")
		var tween = create_tween()
		tween.tween_property(sheet,"position:z",26.55,0.45)
		tween.tween_interval(1.0)
		tween.tween_callback(sheet.queue_free)
	return h.text
