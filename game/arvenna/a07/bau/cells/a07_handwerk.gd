extends RefCounted
# Fassaden und Beschläge bleiben auf den vorhandenen Grundrissen.
# Ein MultiMesh pro Zelle, ortsfeste Labels mit eigenen Sprachkennungen.
const HOLZ = "503329"
const BLAU = "17464a"
const MESSING = "e9b95e"
const PUTZ = "ebdab3"
var ort: Node3D
var formen = []
var toene = []
static var wuerfel: BoxMesh

func tafel(id,wort,x,y,z,weite=25):
	var schild = Label3D.new()
	schild.name = id
	schild.text = wort
	schild.modulate = Color("fff2c9")
	schild.outline_modulate = Color("17262a")
	schild.outline_size = 12
	schild.font_size = 36
	schild.pixel_size = 0.0052
	schild.shaded = false
	schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	schild.visibility_range_end = weite
	schild.position = Vector3(x,y,z)-ort.position
	ort.add_child(schild)

func stueck(x,y,z,w,h,d,ton):
	var p = ort.position
	var links = maxf(x-w/2.,p.x-128.)
	var rechts = minf(x+w/2.,p.x+128.)
	var nord = maxf(z-d/2.,p.z-128.)
	var sued = minf(z+d/2.,p.z+128.)
	if rechts-links<0.001 or sued-nord<0.001:return
	var pos = Vector3((links+rechts)/2.,y,(nord+sued)/2.)-p
	formen.append(Transform3D(Basis.from_scale(Vector3(rechts-links,h,sued-nord)),pos))
	toene.append(Color(ton))

func haus(x,y,z,w,h,d):
	var front = z+d/2.
	var farbe = [BLAU,"843c2d","576238"][absi(int(x+z))%3]
	for s in [-1,1]:
		var seite = x+s*(w/2.-0.12)
		stueck(seite,y+h/2.,z,0.27,h,d+0.2,HOLZ)
		for j in [0.32,h-0.25]:
			stueck(x,y+j,z,w+0.18,0.28,d+0.15,HOLZ)
		for j in range(0,2 if h>5 else 1):
			var b = y+1.95+2.65*j
			var a = x+s*w*0.285
			stueck(a,b,front+0.09,1.54,1.7,0.2,HOLZ)
			stueck(a,b,front+0.21,1.25,1.4,0.08,"e4b46c")
			stueck(a,b,front+0.26,0.09,1.45,0.1,HOLZ)
			stueck(a,b,front+0.26,1.35,0.09,0.1,HOLZ)
			for k in [-1,1]:
				stueck(a+0.98*k,b,front+0.11,0.4,1.62,0.13,farbe)
			stueck(seite+s*0.21,b,z,0.15,1.65,1.32,farbe)
			stueck(seite+s*0.31,b,z,0.08,1.32,1.04,"d4aa68")
		stueck(x+s*0.92,y+1.3,front+0.12,0.16,2.6,0.26,HOLZ)
	stueck(x,y+2.66,front+0.15,2.24,0.23,0.32,HOLZ)
	stueck(x+0.54,y+1.06,front+0.2,0.12,0.22,0.1,MESSING)
	for j in 6:
		stueck(x,y+h+1.45+0.21*j,z,w-1.6,(0.22),maxf(0.6,(d-1.8)*(6-j)/6.),"813d30" if j%2 else "9e5037")
	stueck(x+w*0.28,y+h+2,z,0.8,2.9,0.8,"806157")
	stueck(x+w*0.28,y+h+3.48,z,1,0.21,1,"514843")

func speicher():
	for z in [-1279.1,-1274.9]:
		stueck(1799.75,29.92,z,0.32,3.84,0.23,HOLZ)
		stueck(1799.45,30.3,z,0.34,0.57,0.34,MESSING)
		for y in [29.98,30.62]:stueck(1799.45,y,z,0.45,0.08,0.45,HOLZ)
	stueck(1804,29.04,-1277,1.15,0.1,5.14,HOLZ)
	for i in 5:
		stueck(1803.47,28.51,-1279+i,0.09,0.74,0.86,BLAU)
		stueck(1803.4,28.63,-1279+i,0.05,0.08,0.32,MESSING)
	for j in 4:
		stueck(1809.56,28.65+0.55*j,-1276,0.5,0.08,6,HOLZ)
		for k in 7:
			stueck(1809.55,28.9+0.55*j,-1279+k,0.52,0.54,0.06,HOLZ)
			if k<6 and (j+k)%3:
				stueck(1809.52,28.78+0.55*j,-1278.5+k,0.47,0.17,0.65,PUTZ)
	for i in 4:
		stueck(1804,29.11+i*0.045,-1278.25,0.58,0.04,0.82,PUTZ)
	stueck(1804,29.28,-1278.25,0.06,0.025,0.84,"aa4232")
	stueck(1804,29.14,-1276.15,0.66,0.08,0.94,"a96335")
	stueck(1804,29.19,-1276.15,0.59,0.03,0.87,PUTZ)
	for i in 5:stueck(1804,29.21,-1276.45+i*0.14,0.36,0.01,0.02,HOLZ)
	# Maren, hinter dem bestehenden Tresen
	stueck(1805.5,29.17,-1277,0.44,0.51,0.61,"7a4536")
	stueck(1805.5,29.56,-1277,0.37,0.37,0.38,"d9a079")
	stueck(1805.55,29.76,-1277,0.43,0.14,0.43,HOLZ)
	stueck(1805.71,29.59,-1277,0.12,0.45,0.41,HOLZ)
	for k in [-1,1]:
		stueck(1805.3,29.59,-1277+0.09*k,0.04,0.05,0.04,"3e2c23")
		stueck(1805.37,29.14,-1277+0.35*k,0.35,0.34,0.13,BLAU)
	tafel("a07_schild_post","Speicher · Post und Karten",1799.34,30.75,-1277,19)
	tafel("a07_schild_holt","Maren Holt",1805.5,30.11,-1277,7)

func bauen(zelle):
	ort = zelle
	var p = ort.position
	if p==Vector3(2176,30,-2176):
		tafel("a07_schild_steg","Fußsteg",2164.65,31.65,-2171)
		tafel("a07_schild_furt","Steinfurt · Wagenfurt",2178.64,31.14,-2180)
		tafel("a07_schild_lager","Umschlag · Post nach Süden",2188,33.15,-2185.5)
		for s in [-1,1]:
			for i in 10:
				stueck(2176+s*2.82,30.008,-2180.5+i,0.2,0.014,0.7,"ede0be")
			for i in 5:
				stueck(2166+s*1.35,30.87,-2181+2.5*i,0.26,0.12,0.26,BLAU)
		for i in 3:stueck(2187,31.12+i*0.06,-2191,0.7,0.05,0.4,PUTZ)
		stueck(2187,31.27,-2191,0.12,0.04,0.42,"974232")
	else:
		for teil in ort.teile:
			var x = teil[0]
			var y = teil[1]
			var z = teil[2]
			var w = teil[3]
			var h = teil[4]
			var d = teil[5]
			match teil[6]:
				"dfc693":
					if x==1763:haus(1763,28,-1282,9,4,8)
					elif w>=9 and h!=8:haus(x,y-h/2.,z,w,h,d)
				"877966","76675b","90806c","9a8b74":
					var ruine = x>-1000
					stueck(x,y+h/2.+0.07,z,w,0.14,d,"73794b" if ruine else "625b54")
					for j in range(1,int(h)):
						stueck(x,y-h/2.+j,z,w+0.035,0.045,d+0.035,"564e44")
					if ruine:
						for j in 3:stueck(x-w*0.32+j*w*0.29,y+h/2.+0.18,z+sin(x+j),w*0.24,0.11+0.2*absf(sin(x+j)),0.74,"868060")
					elif h>5:
						for j in [-1,1]:
							stueck(x+w*0.32*j,y+h/2.+0.47,z,w*0.22,0.8,d,"786f64")
		if p==Vector3(1920,0,-1152):speicher()
		if p==Vector3(-640,0,1152):
			tafel("a07_schild_krone","Versunkene Krone", -654,29.7,1259.25)
			for j in 3:
				stueck(-654+(j-1)*0.38,28.5,1259.06,0.15,0.65 if j==1 else 0.43,0.08,MESSING)
			stueck(-654,28.22,1259.06,1.05,0.14,0.08,MESSING)
			for j in 13:
				for k in [-1,1]:stueck(-648+1.3*k,26.027,1246+j*1.35,0.24,0.028,0.91,"9e9275")
		if absf(p.x+2048)==128 and absf(p.z-2048)==128:
			haus(-2048,23,2014,18,8,12)
			for j in range(-10,11):
				for k in range(-10,11):
					if abs(j)>8 or abs(k)>8 or abs(j)==abs(k):
						stueck(-2048+j*1.58,23.026,2048+k*1.58,1.55,0.018,1.55,"b29e80" if (j+k)%2 else "a79172")
			if p==Vector3(-1920,0,1920):
				tafel("a07_schild_markt","Rabenfurt · Markt", -2046,26.4,2020.45,38)
			for s in [-1,1]:
				stueck(-2048+s*2.4,27.3,2020.3,0.9,3.7,0.12,BLAU)
				stueck(-2048+s*2.4,25.7,2020.4,0.92,0.21,0.09,MESSING)
	if formen.is_empty():return
	if wuerfel==null:
		wuerfel = BoxMesh.new()
		var mat = StandardMaterial3D.new()
		mat.roughness = 0.87
		mat.vertex_color_use_as_albedo = true
		wuerfel.material = mat
	var gruppe = MultiMeshInstance3D.new()
	gruppe.name = "a07_handwerk"
	gruppe.multimesh = MultiMesh.new()
	gruppe.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	gruppe.multimesh.use_colors = true
	gruppe.multimesh.mesh = wuerfel
	gruppe.multimesh.instance_count = formen.size()
	for i in formen.size():
		gruppe.multimesh.set_instance_transform(i,formen[i])
		gruppe.multimesh.set_instance_color(i,toene[i])
	gruppe.visibility_range_end = 145
	ort.add_child(gruppe)
