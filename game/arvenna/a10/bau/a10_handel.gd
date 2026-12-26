extends Node3D
# Fassaden und Zeichen an bestehenden Körpern, alle Koordinaten gebietslokal.
const OAK="50342a"
const LINEN="f4e4bd"
const BRASS="daaa57"
const SEA="145453"
var materials := {}
var shapes := {}
var small := Node3D.new()

func piece(x,y,z,w,h,d,tone,detail=false):
	var dim := Vector3(w,h,d)
	if not shapes.has(dim):
		var box := BoxMesh.new()
		box.size=dim
		shapes[dim]=box
	if not materials.has(tone):
		var mat := StandardMaterial3D.new()
		mat.albedo_color=Color(tone)
		mat.roughness=0.9
		if tone==BRASS:
			mat.metallic=0.47
			mat.roughness=0.38
		if tone=="ffca74":
			mat.emission_enabled=true
			mat.emission=Color(tone)
			mat.emission_energy_multiplier=0.65
		materials[tone]=mat
	var part := MeshInstance3D.new()
	part.mesh=shapes[dim]
	part.material_override=materials[tone]
	part.position=Vector3(x,y+26,z)-get_parent().position
	part.visibility_range_end=58 if detail else 155
	if detail: small.add_child(part)
	else: add_child(part)
	return part

func board(id,x,y,z,width,words,side=1):
	piece(x,y,z,width,0.85,0.12,SEA)
	for dy in [-0.39,0.39]:
		piece(x,y+dy,z+side*0.07,width,0.047,0.035,BRASS)
	var text := Label3D.new()
	text.name=id
	text.text=words
	text.font_size=56
	text.pixel_size=minf(0.009,1.52*width/(56*words.length()))
	text.rotation.y=0 if side==1 else PI
	text.position=Vector3(x,y+26,z+side*0.11)-get_parent().position
	text.modulate=Color(LINEN)
	text.outline_size=5
	text.outline_modulate=Color("162728")
	text.visibility_range_end=85
	add_child(text)

func hall(id,x,z,width,words,tone):
	board(id,x,3.83,z+0.12,width*0.64,words)
	for s in [-1,1]:
		var xx=x+s*(width/2-1.68)
		piece(xx,1.68,z+0.055,2.96,3.36,0.11,tone)
		for j in 6:
			piece(xx,0.21+j*0.53,z+0.12,2.96,0.045,0.035,OAK,true)
		for shift in [-1.28,1.28]:
			piece(xx+shift,1.77,z+0.14,0.16,3.54,0.15,OAK)
		piece(xx,2.32,z+0.24,0.39,0.52,0.29,"ffca74")
		for h in [2.04,2.60]:
			piece(xx,h,z+0.24,0.48,0.09,0.36,OAK)
		for j in 5:
			piece(xx-1+j*0.5,0.42,z+0.147,0.46,0.69,0.06,"9d8b74",true)
	for j in 11:
		piece(x+(j-5)*0.48,0.048,z+0.04,0.46,0.022,1.6,"b49370",true)
	piece(x,3.30,z,width-0.3,0.17,0.42,OAK)
	for y in [3.08,3.49]:
		piece(x,y,z-4,width-0.45,0.16,0.32,OAK)

func facade(x,z,width,height):
	for h in [0.45,height*0.5,height-0.11]:
		piece(x,h,z,width,0.21,0.15,OAK)
	for j in [-1,0,1]:
		var xx=x+j*width*0.30
		for h in [height*0.26,height*0.73]:
			piece(xx,h,z+0.09,1.36,1.66,0.09,SEA)
			piece(xx,h,z+0.14,0.96,1.32,0.06,"ffca74",true)
			piece(xx,h,z+0.19,0.08,1.46,0.07,OAK,true)
			piece(xx,h,z+0.19,1.16,0.09,0.07,OAK,true)
			piece(xx,h-0.84,z+0.14,1.64,0.12,0.29,OAK)

func _ready():
	small.name="a10_kleinteile"
	add_child(small)
	match str(get_parent().name):
		"a10_74_33":
			hall("a10_schild_fuhrhof",-362,-1694.5,15,"PELLUCA   ·   WAGENHOF","935737")
			facade(-404,-1678,12,5)
			board("a10_schild_markt",-404,2.6,-1677.7,9,"MERISANDE  SW    ·    SEREVIA  NO")
			board("a10_schild_waagweg",-360,3.3,-1649.64,8,"WAAGE   ·   SÜDOST",-1)
		"a10_65_39":
			hall("a10_schild_herberge",-2799,-156,16,"MERISANDE   ·   HERBERGE","958b7b")
			facade(-2799,-109,11,4)
			board("a10_schild_stall",-2799,2.68,-117.15,9,"STALL    ·    PELLUCA  NO",-1)
		"a10_75_43":
			hall("a10_schild_boerse",-108,791,19,"WAAGE   ·   HANDELSVERMITTLUNG",SEA)
			facade(-151,788,12,5)
			board("a10_schild_boerse_nord",-108,3.2,776.86,12,"WARENBÖRSE   ·   ZUGANG SÜD",-1)
			board("a10_schild_karten",-119,0.58,773.89,4.8,"KARTEN",-1)
			for x in [-120.4,-119.4,-118.4]:
				piece(x,1.14,775,0.87,0.08,1.24,LINEN)
				piece(x,1.19,775,0.07,0.03,1.22,SEA,true)
		"a10_84_25":
			for x in [2258,2272,2286]: facade(x,-3604,11,9)
			board("a10_schild_pelluca",2288,3.7,-3594.34,8,"PELLUCA   ·   SÜDWEST")
		"a10_85_25":
			board("a10_schild_stadt",2319,4,-3597.67,10,"SEREVIA   ·   MARKT  SO",-1)
			board("a10_schild_nord",2319,3.7,-3594.34,8,"RABENFURT   ·   NORDEN")
		"a10_85_26":
			for x in [2309,2323,2337]: facade(x,-3506.5,9,8)
			board("a10_schild_kopisten",2336,2.14,-3560.94,5.8,"LINAS KOPIERSTUBE")
			for j in 5:
				piece(2334.8+j*0.6,0.038,-3555,0.54,0.028,0.64,"cfb68a",true)
