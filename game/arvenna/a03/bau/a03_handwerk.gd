extends Node3D
# Diese Bauteile folgen ihrer eigenen Zelle. Ein MultiMesh je Oberfläche.
const HOLZ="54372c"
const EICHE="a06a40"
const GRUEN="195e5c"
const SCHIEFER="364357"
const KALK="e1d1ad"
const ROT="a6442a"
const MESSING="d99e48"
const GLAS="ffcc76"
const STAHL="343538"
const STEIN="798184"
var teile: Dictionary = {}

func balken(p:Vector3,masse:Vector3,ton:String,neigung:=0.0):
	if not teile.has(ton): teile[ton]=[]
	var basis:=Basis(Vector3.FORWARD,neigung)*Basis.from_scale(masse)
	teile[ton].append(Transform3D(basis,p))

func laterne(p:Vector3):
	balken(p,Vector3(.23,.33,.23),GLAS)
	for i in [-1,1]:
		balken(p+Vector3(0,i*.2,0),Vector3(.34,.075,.34),STAHL)
		for j in [-1,1]:
			balken(p+Vector3(i*.123,0,j*.123),Vector3(.024,.39,.024),MESSING)
	balken(p+Vector3(0,.29,0),Vector3(.14,.12,.14),STAHL)

func tafel(p:Vector3,titel:String,ton:String):
	var breite:=maxf(2.35,titel.length()*.15+.55)
	balken(p,Vector3(breite,.58,.10),ton)
	for j in [-1,1]:
		balken(p+Vector3(0,.261*j,.06),Vector3(breite,.035,.02),MESSING)
		balken(p+Vector3((breite*.5-.12)*j,0,.064),Vector3(.065,.065,.03),MESSING)
	var schild:=Label3D.new()
	schild.name="a03_Tafel"+str(get_child_count())
	schild.text=titel
	schild.position=p+Vector3(0,0,.067)
	schild.font_size=56
	schild.pixel_size=.0043
	schild.outline_size=5
	schild.modulate=Color("fff3cf")
	schild.visibility_range_end=80
	add_child(schild)

func haus(p:Vector3,hof:bool):
	var dach:=ROT if hof else SCHIEFER
	for i in [-1,1]:
		for j in [-1,1]:
			balken(p+Vector3(i*3.5,2,j*4),Vector3(.26,4,.26),HOLZ)
		# Dachflächen und versetzte Firstbalken
		balken(p+Vector3(i*2,5.53,0),Vector3(4.42,.19,9.25),dach,i*.43)
		balken(p+Vector3(i*2,5.5,4.64),Vector3(4.42,.22,.18),HOLZ,i*.43)
		for k in range(7):
			balken(p+Vector3(i*(3.52-k*.54),4.84+k*.248,4.45),Vector3(.56,.32,.18),EICHE)
		balken(p+Vector3(i*2.12,2.17,4.05),Vector3(1.34,1.57,.15),HOLZ)
		for k in [-1,1]:
			balken(p+Vector3(i*2.12+k*.28,2.17,4.14),Vector3(.48,1.27,.07),GRUEN)
			balken(p+Vector3(i*2.12,2.17+k*.45,4.2),Vector3(1.18,.09,.05),STAHL)
		balken(p+Vector3(i*2.12,1.3,4.17),Vector3(1.6,.15,.35),KALK)
	balken(p+Vector3(0,6.47,0),Vector3(.34,.22,9.54),HOLZ)
	balken(p+Vector3(0,.45,4.06),Vector3(6.8,.9,.12),STEIN)
	balken(p+Vector3(0,1.26,4.16),Vector3(1.66,2.52,.16),HOLZ)
	for k in range(5):
		balken(p+Vector3((k-2)*.268,1.22,4.265),Vector3(.245,2.36,.06),EICHE)
	for k in [.4,1.2,2.07]:
		balken(p+Vector3(0,k,4.32),Vector3(1.45,.105,.05),STAHL)
	balken(p+Vector3(0,1.28,4.37),Vector3(.21,.23,.08),MESSING)
	for y in [3.64,4.65]:
		balken(p+Vector3(0,y,4.15),Vector3(7.5,.19,.26),HOLZ)

func schalter(p:Vector3,feuer:bool):
	for i in [-1,1]:
		balken(p+Vector3(i*1.64,1.33,0),Vector3(.16,2.66,.18),HOLZ)
		laterne(p+Vector3(i*1.64,2.95,0))
	balken(p+Vector3(0,1.25,0),Vector3(4.1,.11,1.6),EICHE)
	balken(p+Vector3(0,.64,.78),Vector3(3.75,.87,.08),ROT if feuer else GRUEN)
	for j in range(3):
		balken(p+Vector3((j-1)*.22,.63,.84),Vector3(.1,.62 if j==1 else .36,.05),MESSING)
	balken(p+Vector3(0,1.33,.34),Vector3(.88,.034,.51),KALK)

func _ready():
	match str(get_parent().name):
		"a03_84_m37":
			for i in [-1,1]:
				laterne(Vector3(-6+i*1.37,57.57,-260.84))
				balken(Vector3(-6+i*.32,56.65,-260.41),Vector3(.73,.06,.06),MESSING,i*-.48)
			balken(Vector3(-6,56.59,-260.43),Vector3(1.42,.76,.05),GRUEN)
			for i in range(4):
				balken(Vector3(-7.14+i*.145,57.41,-261.3),Vector3(.12,.31,.35),[ROT,GRUEN,EICHE,KALK][i])
			tafel(Vector3(-10,57.97,-264.79),"← Wehrgang",GRUEN)
			laterne(Vector3(-3.87,58.44,-264.55))
		"a03_85_m37":
			laterne(Vector3(3.87,58.44,-264.55))
			for i in range(4):
				balken(Vector3(12,56.95+i*.39,-260.69),Vector3(3.3,.08,.35),EICHE)
				for j in range(6):
					balken(Vector3(10.75+j*.48,57.11+i*.39,-260.65),Vector3(.19,.22,.18),[GRUEN,KALK,ROT][j%3])
			for x in [9.3,14.7]:
				balken(Vector3(x,56.94,-258),Vector3(1.5,.05,.112),KALK)
				balken(Vector3(x,56.94,-258),Vector3(.12,.052,.57),KALK)
		"a03_85_m36":
			for x in [10.68,13.32]:
				laterne(Vector3(x,58.18,-252.56))
			for i in range(7):
				balken(Vector3(12,56.049,-252+i*.79),Vector3(2.15,.013,.73),KALK if i%2 else STEIN)
		"a03_84_m36":
			for i in [-1,1]:
				laterne(Vector3(-14+i*1.88,57.46,-245))
				balken(Vector3(-14+i*.23,56.06,-243.7),Vector3(.65,.022,.12),KALK)
		"a03_95_m46":
			schalter(Vector3(2688,182,-2699),true)
			for x in [2671,2705]:haus(Vector3(x,182,-2703),false)
			for x in [2660,2716]:
				for z in [-2714,-2662]:
					for j in range(4):
						for i in [-1,1]:
							balken(Vector3(x-2.7+1.8*j,193.48,z+i*3),Vector3(.96,1.06,.64),STEIN)
							balken(Vector3(x+i*3,193.48,z-2.7+1.8*j),Vector3(.64,1.06,.96),STEIN)
					for h in [184,188,191]:
						balken(Vector3(x,h,z),Vector3(6.14,.22,6.14),KALK)
			for h in range(184,204,3):
				balken(Vector3(2699,h,-2694),Vector3(5.25,.31,5.25),SCHIEFER)
			for i in [-1,1]:
				laterne(Vector3(2660,186.38,-2688+i*3.52))
				balken(Vector3(2699+i*2.73,204.65,-2694),Vector3(.24,1.75,5.94),STAHL)
		"a03_73_m28":
			schalter(Vector3(-2944,77,1909),false)
			for x in [-2978,-2910]:haus(Vector3(x,77,1905),true)
			for x in [-2964,-2956,-2932]:
				for i in [-1,1]:
					balken(Vector3(x,78.08,1929+i*.51),Vector3(1.03,.8,.21),EICHE)
					balken(Vector3(x,78.1,1929+i*.64),Vector3(.12,.8,.06),HOLZ)
				balken(Vector3(x,78.86,1929),Vector3(1.32,.13,1.12),GRUEN)
	for ton in teile:
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(ton)
		m.roughness=.44 if ton in [MESSING,STAHL] else .87
		if ton in [MESSING,STAHL]:m.metallic=.52
		if ton==GLAS:
			m.emission_enabled=true
			m.emission=Color("ffb851")
			m.emission_energy_multiplier=1.65
		var batch:=MultiMeshInstance3D.new()
		batch.name="a03_"+ton
		batch.multimesh=MultiMesh.new()
		batch.multimesh.transform_format=MultiMesh.TRANSFORM_3D
		batch.multimesh.mesh=BoxMesh.new()
		batch.multimesh.mesh.material=m
		batch.multimesh.instance_count=teile[ton].size()
		for i in teile[ton].size():batch.multimesh.set_instance_transform(i,teile[ton][i])
		batch.visibility_range_end=180
		add_child(batch)
	teile.clear()
