extends Node3D
# Local fittings on existing solid counters, roofs and walls. No input or gameplay.
@export var a06_teil: String
const OAK = "92552f"
const DARK = "492f2a"
const PINE = "c08a51"
const GREEN = "19594f"
const LINEN = "f5e4b3"
const BRASS = "d69a42"
const GLASS = "83b6c3"
const RED = "a84631"
var batches := {}

func _ready():
	match a06_teil:
		"treppe": town()
		"markt_nord": market(-1)
		"markt_sued": market(1)
		"muehle": mill()
	for color in batches:
		var part := MultiMeshInstance3D.new()
		part.name = "a06_Farbe_" + color
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = .85
		if color == BRASS:
			mat.metallic = .52
			mat.roughness = .38
		if color in [LINEN,GLASS]:
			mat.emission_enabled = true
			mat.emission = Color(color)
			mat.emission_energy_multiplier = .24
		var box := BoxMesh.new()
		box.material = mat
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = box
		batch.instance_count = batches[color].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,batches[color][i])
		part.multimesh = batch
		part.visibility_range_end = 150
		add_child(part)
	batches.clear()

func block(x,y,z,w,h,d,color,angle=0.):
	if not batches.has(color):
		batches[color] = []
	var basis := Basis(Vector3.BACK,angle)*Basis.from_scale(Vector3(w,h,d))
	batches[color].append(Transform3D(basis,Vector3(x,y,z)))

func lettering(id,x,y,z,words,turn=0.,scale_m=.004):
	var plate := Label3D.new()
	plate.name = "a06_" + id
	plate.text = words
	plate.position = Vector3(x,y,z)
	plate.rotation.y = turn
	plate.font_size = 54
	plate.pixel_size = scale_m
	plate.outline_size = 8
	plate.modulate = Color("fff0c0")
	plate.outline_modulate = Color("2b231f")
	plate.double_sided = false
	plate.no_depth_test = false
	plate.visibility_range_end = 50
	add_child(plate)

func town():
	# West room opens east onto the upper landing. Headroom stays clear.
	block(0,3.55,14.29,7.8,.7,.12,GREEN)
	lettering("podest",0,3.57,14.37,"←  Fensterzimmer       ·       Webstube  →",0,.005)
	for s in [-1,1]:
		var x = 10*s
		for end in [16.91,19.09]:
			block(5*s,4.37,end,.2,2.68,.15,DARK)
			block(5*s,4.14,end,.24,.15,.2,BRASS)
		block(5*s,5.55,18,.23,.34,2.3,GREEN)
		lettering("tuer_links" if s<0 else "tuer_rechts",4.86*s,5.55,18,"Besichtigung frei" if s<0 else "Gästezimmer",-s*PI/2,.0037)
		# Window recess above the writing table and woven runner.
		block(x,4.99,21.65,1.86,1.23,.085,DARK)
		block(x,4.99,21.594,1.62,1.02,.045,GLASS)
		block(x,4.99,21.55,.08,1.1,.075,PINE)
		block(x,4.99,21.55,1.68,.08,.075,PINE)
		for edge in [-1,1]:
			block(x+edge*1.05,4.97,21.55,.25,1.53,.18,GREEN)
			block(x+edge*2.18,3.061,18,.12,.007,2.9,LINEN)
		for j in range(7):
			block(x+j*.59-1.77,3.062,18,.22,.008,.22,BRASS,PI/4)
		block(x-.6,4.06,20.7,.55,.055,.35,DARK)
		block(x-.6,4.1,20.7,.48,.035,.32,LINEN)
		# Tool rack and loom behind the existing benches.
		block(x,1.94,14.42,4.8,1.33,.15,DARK)
		for j in range(9):
			var u = x-1.92+j*.48
			if s<0:
				block(u,1.89,14.56,.085,.75,.09,PINE,-.15 if j%2 else .12)
				block(u,2.24,14.58,.32,.17,.15,BRASS if j%3==0 else "86999b")
			else:
				block(u,1.89,14.56,.43,1.15,.07,[RED,LINEN,GREEN,BRASS][j%4])
				for k in range(3):
					block(u,1.52+k*.12,14.62,.43,.028,.03,LINEN)
		for u in [-2,2]:
			block(x+u,1.34,22.16,.26,.2,.18,BRASS)
	# Brass edges mark the stair nosings on the two sides.
	for i in range(20):
		for s in [-1,1]:
			block(4.12*s,.15*(i+1)+.022,31.94-i*.5,.41,.018,.11,BRASS)
	for s in [-1,1]:
		for z in [22,27,32]:
			for edge in [-.19,.19]:
				block(s*4.68+edge,(32-z)*.3+1.56,z,.04,.68,.42,DARK)
			block(s*4.68,(32-z)*.3+1.56,z+.185,.32,.54,.03,LINEN)
	block(-6,1.55,33,3.9,.36,.13,OAK)
	lettering("weg_wohnung",-6,1.55,33.083,"Zimmer  ·  oben links")

func facade(x,z,width,title):
	# Overlay only the solid parts of the facade, preserve the 2.40 m opening.
	for s in [-1,1]:
		for u in [1.31,width/2-.19]:
			block(x+s*u,2,z+.07,.18,4,.19,DARK)
		var mid = x+s*(width/4+.6)
		block(mid,1.81,z+.07,2.1,1.65,.14,DARK)
		block(mid,1.81,z+.16,1.85,1.39,.08,GLASS)
		block(mid,1.81,z+.235,.1,1.47,.08,PINE)
		block(mid,1.81,z+.235,1.95,.1,.08,PINE)
		block(mid,.94,z+.19,2.38,.15,.41,OAK)
		for k in range(4):
			block(mid-.77+k*.51,1.11,z+.25,.38,.22,.18,GREEN)
	block(x,3.73,z+.12,width,.22,.32,DARK)
	block(x,2.55,z+.08,2.82,.16,.21,OAK)
	block(x,3.01,z+.048,4.18,.64,.095,GREEN)
	lettering(title,x,3.02,z+.19,title.replace("_"," ").to_upper())

func stock(x,z,n):
	for j in range(n):
		block(x+j*1.1,1.32,z,.98,.64,.86,LINEN)
		block(x+j*1.1,1.33,z,.12,.67,.89,RED)

func market(side):
	for x in [-14,0,14]:
		block(x,.48,8.5*side,.68,.96,.68,"847364")
		block(x,4.58,8.5*side,.82,.25,.81,BRASS)
		for s in [-1,1]:
			block(x+s*.79,4.12,8.5*side,.2,2.21,.25,OAK,-s*.78)
	for i in range(-7,8):
		block(i*2,4.86,5.5*side,.15,.24,10.97,OAK)
	block(0,4.72,8.5*side,31,.32,.34,DARK)
	for x in [-10,10]:
		for j in range(9):
			block(x-3.04+.76*j,1.03,side*10,.73,.06,1.53,PINE if j%2 else OAK)
		if side==1 and x==10:continue
		for j in range(5):
			block(x-2.3+1.15*j,1.24,side*10,.93,.34,1,[GREEN,RED,BRASS,LINEN,OAK][j])
	if side<0:
		facade(-28,-14,12,"Drechslerei")
		facade(26,-15,15,"Sattelhof")
		# Lathe on the north work surface. The spindle stays within the table footprint.
		block(-28,1.15,-22.6,4.7,.3,.7,GREEN)
		for end in [-1,1]:
			block(-28+end*1.88,1.56,-22.6,.37,.81,.56,DARK)
		for j in range(11):
			var h = .34+.12*cos(j*PI/2)
			block(-29.5+j*.3,1.62,-22.6,.295,h,h,PINE,PI/4.)
		# Harness straps on the left-hand wall, with brass buckles.
		for j in range(5):
			block(18.88,1.62,-25+j*.85,.12,1.59,.22,DARK)
			block(18.96,1.24,-25+j*.85,.07,.21,.27,BRASS)
		block(0,3.91,-8.12,6.2,.59,.16,GREEN)
		lettering("halle",0,3.9,-8.015,"Handwerksvermittlung",0,.006)
		# Pages sit on either side of the central post.
		for s in [-1,1]:
			block(s*1.16,1.25,-9.79,1.04,1.2,.08,LINEN)
			for k in range(5):
				block(s*1.16,1.58-k*.14,-9.737,.73-.035*k,.033,.015,DARK)
	else:
		block(10,1.84,10,4.7,1.45,.15,GREEN)
		lettering("anzeige",10,2.17,9.90,"Fensterzimmer  ·  Kleehagen",PI)
		lettering("anzeige_frei",10,1.72,9.90,"Besichtigung kostenlos",PI,.0036)
		block(0,3.91,8.12,8.7,.59,.16,GREEN)
		lettering("weg_markt",0,3.91,8.015,"←  Kleehagen       ·       Aurecanto  →",PI,.005)
	for s in [-1,1]:
		block(s*14,3.87,side*4.5,.18,.66,6.8,GREEN)
		lettering("giebel_ost" if s==1 else "giebel_west",s*14.113,3.87,side*4.5,"MARKTHALLE" if side<0 else "Handwerk  ·  Wohnen",s*PI/2,.005)

func mill():
	facade(0,-15,18,"Mühlenrain")
	facade(-36,-16,12,"Pachthof")
	facade(34,-18,16,"Kornspeicher")
	for j in range(16):
		var a = j*PI/8.
		block(14+3.38*cos(a),3.7+3.38*sin(a),-19.51,.18,1.36,.12,DARK,a)
		block(14+2.95*cos(a),3.7+2.95*sin(a),-19.51,.11,1.2,.11,BRASS,a)
	block(14,3.7,-19.42,1.27,1.27,.52,OAK,PI/4)
	block(14,3.7,-19.11,.47,.47,.2,BRASS,PI/4)
	stock(-5,-27.6,10)
	stock(29,-28.6,10)
	stock(-39,-24.6,6)
