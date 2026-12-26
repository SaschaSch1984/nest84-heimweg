extends "a05_e2_cell.gd"
# Four existing interior cell scenes. Local offsets follow the original posts.
const WOOD = "613829"
const HONEY = "b97943"
const IVORY = "ffefc9"
const BRASS = "efb54b"
const SEA = "116163"
const RED = "ac452b"
const IRON = "303942"
const STONE = "958d7c"
const SITES = {
	"a05_e2_22_0":[5648,8,143,-1,SEA,"a05_wegehaus"],
	"a05_e2_1_8":[399,8,2160,1,RED,"a05_porto"],
	"a05_e2_2_14":[751,8,3826,1,"284e68","a05_cindaro"],
	"a05_8_6":[-1950,.14,-1406,-1,"ce6338","a05_strand"]
}
var site
var anchor: Node3D
var batches := {}
var front: int
var accent: String
var key_id: String
var signs := {}
func _ready():
	super()
	site = SITES[scene_file_path.get_file().get_basename()]
	front = site[3]
	accent = site[4]
	key_id = site[5]
	anchor = Node3D.new()
	anchor.position = Vector3(site[0],site[1],site[2])
	anchor.name = key_id+"_ausbau"
	add_child(anchor)
	for label in get_children():
		if label is Label3D and label.position.distance_to(anchor.position)<10:
			label.visible = false
	if key_id!="a05_strand":
		roof()
	for x in [-6,6]:
		for z in [-4,4]:
			for y in [.27,3.42]:
				timber(Vector3(x,y,z),Vector3(.49,.09,.49),IRON)
			timber(Vector3(x,3.84,z),Vector3(.65,.24,.66),HONEY)
		lamp(Vector3(x,2.86,front*4.4))
	match key_id:
		"a05_wegehaus": post_office()
		"a05_porto": stable()
		"a05_cindaro": lookout()
		"a05_strand": nets()
	flush()

func timber(p:Vector3,s:Vector3,color:String,rot:=Vector3.ZERO,finish:="wood"):
	if not batches.has(finish): batches[finish]=[]
	var basis = Basis.from_euler(rot)*Basis.from_scale(s)
	batches[finish].append([Transform3D(basis,p),Color(color)])
func flush():
	for finish in batches:
		var mat = StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = .86
		if finish=="metal":
			mat.metallic = .52
			mat.roughness = .36
		if finish=="glass":
			mat.emission_enabled = true
			mat.emission = Color("ffbc54")
			mat.emission_energy_multiplier = 1.4
		var boxes = MultiMesh.new()
		boxes.transform_format = MultiMesh.TRANSFORM_3D
		boxes.use_colors = true
		boxes.mesh = BoxMesh.new()
		boxes.mesh.material = mat
		boxes.instance_count = batches[finish].size()
		for i in boxes.instance_count:
			boxes.set_instance_transform(i,batches[finish][i][0])
			boxes.set_instance_color(i,batches[finish][i][1])
		var m = MultiMeshInstance3D.new()
		m.name = "a05_"+finish
		m.multimesh = boxes
		m.visibility_range_end = 75 if finish=="trim" else 175
		anchor.add_child(m)
	batches.clear()
func a05_detail(low):
	super(low)
	if anchor:anchor.get_node("a05_trim").visible = not low
func ring(p:Vector3,r:float,col:String):
	for i in 16:
		var a = i*TAU/16
		timber(p+Vector3(cos(a),sin(a),0)*r,Vector3(.085,r*.41,.1),col,Vector3(0,0,a),"trim")
func lamp(p:Vector3):
	timber(p,Vector3(.25,.42,.24),BRASS,Vector3.ZERO,"glass")
	for y in [-.23,.23]:
		timber(p+Vector3.UP*y,Vector3(.37,.075,.36),IRON,Vector3.ZERO,"metal")
	for x in [-.13,.13]:
		timber(p+Vector3.RIGHT*x,Vector3(.04,.46,.28),IRON,Vector3.ZERO,"metal")
	timber(p+Vector3(0,.42,-front*.2),Vector3(.09,.42,.55),IRON,Vector3.ZERO,"metal")
func roof():
	for side in [-1,1]:
		var angle = side*.30
		timber(Vector3(0,5.06,side*2.6),Vector3(14.6,.18,5.56),accent,Vector3(angle,0,0))
		for j in range(1,10):
			var d = j*.53
			timber(Vector3(0,5.98-d*tan(.30),side*d),Vector3(14.62,.075,.115),HONEY if j==9 else WOOD,Vector3(angle,0,0),"trim")
		for x in [-7.05,7.05]:
			timber(Vector3(x,5.02,side*2.6),Vector3(.23,.34,5.63),IVORY,Vector3(angle,0,0))
		timber(Vector3(0,4,side*4.96),Vector3(14.42,.38,.17),WOOD)
		for i in range(10):
			timber(Vector3(side*7,4.36+i*.14,0),Vector3(.17,.15,9.4-i*.93),HONEY if i%2==0 else "a96639")
	timber(Vector3(0,5.94,0),Vector3(14.85,.23,.28),BRASS)
func plaque(code:String,words:String,p:Vector3,width:float):
	var id = key_id+"_"+code
	signs[id] = words
	timber(p,Vector3(width,.72,.14),accent)
	for y in [-.33,.33]:timber(p+Vector3.UP*y,Vector3(width+.06,.05,.17),BRASS)
	var label = Label3D.new()
	label.name = id
	label.text = words
	label.position = p+Vector3(0,0,front*.09)
	label.rotation.y = PI if front<0 else 0.
	label.font_size = 64
	label.pixel_size = min(.006,width/(words.length()*42.0))
	label.modulate = Color(IVORY)
	label.no_depth_test = false
	label.shaded = false
	label.visibility_range_end = 45
	anchor.add_child(label)
func barrier(id:String,p:Vector3,s:Vector3):
	var wall = StaticBody3D.new()
	wall.name = "a05_"+id
	wall.position = p
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = s
	wall.add_child(shape)
	anchor.add_child(wall)
func bench(x:float,z:float):
	barrier(key_id.trim_prefix("a05_")+"_bank",Vector3(x,.5,z),Vector3(4,1,.72))
	for side in [-1,1]:
		timber(Vector3(x+side*1.62,.24,z),Vector3(.22,.48,.64),WOOD)
		timber(Vector3(x+side*1.62,.65,z-front*.26),Vector3(.15,.7,.12),IRON)
	for i in [-1,0,1]:timber(Vector3(x,.49,z+i*.22),Vector3(4,.12,.20),HONEY)
	for h in [.76,.94]:timber(Vector3(x,h,z-front*.29),Vector3(4,.15,.1),HONEY)
func post_office():
	plaque("schild","WEGEHAUS  ·  MIRAS GILDE",Vector3(0,3.72,-5.09),7.4)
	plaque("weg","←  Ostweg nach Kleehagen",Vector3(0,2.83,-5.09),6)
	barrier("postwand",Vector3(0,2,3.9),Vector3(11.6,4,.22))
	for i in 29:timber(Vector3(-5.6+i*.4,2,3.9),Vector3(.397,4,.2),SEA if i%2 else "206e68")
	for i in range(7):timber(Vector3(-4+i*.58,1.72,3.64),Vector3(.055,1.88,.36),HONEY)
	for i in range(5):timber(Vector3(-2.26,.8+i*.46,3.64),Vector3(3.57,.06,.38),HONEY)
	for i in [0,1,3,5]:timber(Vector3(-3.7+i*.58,1.35+(i%3)*.46,3.48),Vector3(.41,.15,.16),IVORY,Vector3.ZERO,"trim")
	for i in range(4):timber(Vector3(2.75,2.17,3.69),Vector3(.17,2.15 if i%2==0 else 1.42,.11),BRASS,Vector3(0,0,i*PI/4),"metal")
	timber(Vector3(3,1.03,0),Vector3(2.08,.075,1.06),HONEY)
	timber(Vector3(3,.71,-.51),Vector3(1.86,.4,.06),SEA)
	for x in [-2,2]:timber(Vector3(x,3.18,-5.07),Vector3(.07,.65,.08),IRON)
func stable():
	for i in 5:
		timber(Vector3(406.47,.017,.8+i*1.06),Vector3(.44,.022,.12),IVORY,Vector3.ZERO,"trim")
	plaque("schild","PORTO SALICE  ·  GESPANNHOF",Vector3(0,4.24,5.09),8.5)
	ring(Vector3(0,5.17,5.14),.53,BRASS)
	for i in range(4):timber(Vector3(0,5.17,5.14),Vector3(.045,1,.055),IVORY,Vector3(0,0,i*PI/4),"trim")
	barrier("trog",Vector3(10,.44,4),Vector3(4,.88,1.1))
	timber(Vector3(10,.37,4),Vector3(3.95,.74,1.06),STONE)
	timber(Vector3(10,.77,4),Vector3(3.7,.06,.84),"3b9190")
	for z in [3.52,4.48]:timber(Vector3(10,.8,z),Vector3(4,.16,.14),IVORY)
	for x in [8.07,11.93]:timber(Vector3(x,.8,4),Vector3(.14,.16,.86),IVORY)
	for x in [-4,6]:
		for z in [17.4,24,32.6]:
			timber(Vector3(x,1.02,z),Vector3(.38,.12,.37),BRASS,Vector3.ZERO,"metal")
			ring(Vector3(x,.69,z+.22),.12,IRON)
func lookout():
	plaque("schild","CINDARO  ·  HAFENBLICK",Vector3(0,3.8,5.1),7.6)
	plaque("weg","←  Anlegestelle",Vector3(0,2.91,5.1),5)
	for x in [-1.6,1.6]:timber(Vector3(x,3.36,5.08),Vector3(.07,.64,.08),IRON)
	bench(0,-3.36)
	for i in range(9):
		timber(Vector3(-5.1+i*1.28,3.36,4.18),Vector3(.75,.82,.06),IVORY if i%2 else RED,Vector3.ZERO,"trim")
	ring(Vector3(-6,1.83,4.32),.41,RED)
	for i in range(4):
		var a=i*PI/2
		timber(Vector3(-6+.41*cos(a),1.83+.41*sin(a),4.34),Vector3(.11,.23,.12),IVORY,Vector3(0,0,a),"trim")
func nets():
	plaque("schild","STADTSTRAND  ·  NETZSTAND",Vector3(0,3.8,-4.63),8)
	for x in [-3,3]:timber(Vector3(x,4.27,-4.62),Vector3(.08,.43,.08),WOOD)
	bench(10,1)
	for i in range(9):
		timber(Vector3(-5.25+i*.19,1.85,3.72),Vector3(.045,2.45,.05),IVORY,Vector3(0,0,.19),"trim")
	for i in range(7):timber(Vector3(-4.5,1+i*.32,3.71),Vector3(1.93,.045,.04),IVORY,Vector3.ZERO,"trim")
	for x in [3.5,4.35,5.2]:ring(Vector3(x,2.1,3.66),.33,HONEY)
