extends SceneTree

const BASIS = "res://arvenna/a07/bau/"
const O = Vector2(25344,0)
var host = Node3D.new()
var strom
var fehler = 0
var raum
var texte
var lauf = 0
var frei = 0
var halte = 0
var probe = CharacterBody3D.new()
var ziele = {}
var tabelle

func _initialize():
	call_deferred("run")

func pruefe(ok,info):
	if not ok:
		fehler+=1
		if fehler<16:printerr("Befund ",info)

func aktiviere(p):
	var world = O+p
	for i in 3600:
		strom.tick(world,Vector2.ZERO)
		await physics_frame
		if strom.coverage(world):
			return
		if not strom.failures.is_empty():break
	pruefe(false,["Laden",p,strom.failures])

func abbau():
	for i in 3600:
		strom.tick(Vector2.ZERO,Vector2.ZERO,[],true)
		await physics_frame
		if strom.drained():break
	pruefe(strom.drained() and host.get_child_count()==0,"Abbau")

func hoehe(p):
	var v = Vector3(p.x,0,p.y)
	var q = PhysicsRayQueryParameters3D.create(v+100*Vector3.UP,v-20*Vector3.UP)
	q.exclude=[probe.get_rid()]
	var h = raum.intersect_ray(q)
	return "" if h.is_empty() else "%.5f"%h.position.y

func rand():
	var plan = JSON.parse_string(FileAccess.get_file_as_string(BASIS+"../region.json"))
	var traeger = FileAccess.open(BASIS+"a07_Profile.csv.txt",FileAccess.READ)
	var reihen = []
	while traeger.get_position()<traeger.get_length():
		var zeile = traeger.get_line().split(";")
		if zeile.size()>12 and zeile[2]=="0":reihen.append(zeile)
	for lokal in [true,false]:
		host.position.x = -O.x if lokal else 0.
		var bezug = "lokal" if lokal else "Welt"
		for g in plan.gates:
			if not g.id in ["P05","P06","P12","P18"]:continue
			var n = Vector2(g.outward[0],g.outward[1])
			await aktiviere(Vector2(g.xz[0],g.xz[1])-n*8.)
			var direkt = 0
			var innen = 0
			var alt = 0
			for zeile in reihen:
				if zeile[0]!=g.id:continue
				var p = Vector2(float(zeile[6]),float(zeile[7]))
				if not lokal:p+=O
				var a = hoehe(p)
				var b = hoehe(p-n*0.005)
				var ersatz = zeile[13].contains("Ersatz")
				if ersatz:alt+=1
				if a!="":direkt+=1
				if b!="":innen+=1
				pruefe(b!="" and abs(float(b)-g.y)<0.01,[g.id,p,b])
				if a!="":pruefe(abs(float(a)-g.y)<0.01,[g.id,p,a])
				tabelle.store_line("%s;%s;%s;%s;%s;%s;%s;%s;%s;%s;%s;%s"%[bezug,g.id,zeile[3],zeile[6],zeile[7],zeile[4],zeile[5],zeile[8],a,b,"ja" if ersatz else "nein",zeile[10] if ersatz else ""])
			print(bezug," ",g.id," direkt ",direkt," innen ",innen," E2-Ersatz ",alt)
			await abbau()
	tabelle.close()

func schild(id,wort):
	var gefunden = host.find_children(id,"Label3D",true,false)
	pruefe(gefunden.size()==1,[id,gefunden.size()])
	if gefunden.size()==1:
		var s = gefunden[0]
		pruefe(s.text==wort and s.is_visible_in_tree() and not s.shaded and s.outline_size>=10,id)
		if lauf==1:pruefe(ziele.get(id)==s.global_position,id)
		ziele[id]=s.global_position

func gasse(a,b,breite):
	var q = PhysicsShapeQueryParameters3D.new()
	q.shape = BoxShape3D.new()
	q.shape.size = Vector3(breite,3.8 if breite==6 else 1.9,a.distance_to(b))
	q.exclude=[probe.get_rid()]
	q.transform = Transform3D(Basis.looking_at(b-a),Vector3(O.x,0,0)+(a+b)/2.+Vector3.UP*(q.shape.size.y/2.+0.1))
	var treffer = raum.intersect_shape(q)
	pruefe(treffer.is_empty(),[a,b,treffer.size()])
	if treffer.is_empty():frei+=1

func fahren(a,b):
	var schritte = roundi(a.distance_to(b)*15)
	var offset=Vector3(O.x,0,0)
	probe.position = offset+a+Vector3.UP*0.01
	probe.velocity = Vector3.ZERO
	var ohne = 0
	for i in schritte:
		await physics_frame
		var ziel = offset+a.lerp(b,float(i+1)/schritte)
		var schritt = (ziel-probe.position)*Vector3(60,0,60)
		probe.velocity = schritt.limit_length(4.25)+Vector3.DOWN*maxf(0.,-probe.velocity.y+22./60.)
		probe.move_and_slide()
		if i>4 and not probe.is_on_floor():ohne+=1
	pruefe(ohne==0 and probe.position.distance_to(offset+b)<0.05,[a,b,ohne,probe.position-offset])
	if ohne==0:halte+=1

func run():
	root.add_child(host)
	raum = root.world_3d.direct_space_state
	strom = load("res://wege_e2/vorlauf.gd").new(host,["a07"])
	var c = CollisionShape3D.new()
	c.shape = CapsuleShape3D.new()
	c.shape.radius = 0.33
	c.shape.height = 1.8
	c.position.y = 0.9
	probe.add_child(c)
	root.add_child(probe)
	texte = JSON.parse_string(FileAccess.get_file_as_string(BASIS+"a07_texte.json"))
	tabelle = FileAccess.open("user://a07_rand_e3.csv",FileAccess.WRITE)
	tabelle.store_line("bezug;tor;quer_m;lokal_x;lokal_z;welt_x;welt_z;soll_y;direkt_y;innen_5mm_y;e2_ersatz;e2_ersatz_y")
	await rand()
	var orte = [
		[[2176,-2176],["steg","furt","lager"],[[2176,30,-2195,2176,-2157,6],[2166,30,-2184,2166,-2167,2.4],[2188,30,-2184,2188,-2190,2]]],
		[[1792,-1280],["post","holt"],[[1796,28,-1277,1802,-1277,2],[1800,28,-1296,1784,-1264,6]]],
		[[-640,1280],["krone"],[[-648,26,1266,-648,1245,2],[-624.8,26,1264,-655.2,1296,6]]],
		[[-2048,2048],["markt"],[[-2048,23,2048,-2048,2022,2],[-2048,23,2048,-1960,2000,6],[-2048,23,2048,-2138,2006.62,6],[-2048,23,2048,-2092,2136.56,6]]]]
	for runde in 2:
		lauf = runde
		strom.time_sample(12 if lauf==0 else 18)
		for s in texte.schilder:
			await aktiviere(Vector2(s.xyz[0],s.xyz[2]))
			schild(s.id,s.text)
		await abbau()
		for ort in orte:
			await aktiviere(Vector2(ort[0][0],ort[0][1]))
			for suffix in ort[1]:
				var id="a07_schild_"+suffix
				schild(id,texte.ortstexte[id])
			for leg in ort[2]:
				var a=Vector3(leg[0],leg[1],leg[2])
				var b=Vector3(leg[3],leg[1],leg[4])
				gasse(a,b,leg[5])
				await fahren(a,b)
				await fahren(b,a)
			await abbau()
		print("Runde ",lauf+1," Schilder ",ziele.size()," freie Boxen kumuliert ",frei," Bodenläufe ",halte," Fehler ",fehler)
	pruefe(strom.failures.is_empty() and strom.total_created==strom.total_freed and ziele.size()==77,"Bilanz")
	print("Zellen ein/aus ",strom.total_created,"/",strom.total_freed," Gesamtfehler ",fehler)
	strom.shutdown()
	quit(1 if fehler else 0)
