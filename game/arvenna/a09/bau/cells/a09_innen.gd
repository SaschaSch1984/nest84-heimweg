extends RefCounted

# Local visual kit. Collision is only created for the open weigh house.
const TIMBER = "503631"
const OAK = "905634"
const LINEN = "f4d698"
const BRASS = "e2ad4c"
const TEAL = "165060"
const ROOF = "883f31"
var a09_mats := {}
var a09_unit := BoxMesh.new()

func piece(parent: Node3D, p: Vector3, dim: Vector3, hex: String, far := 90.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	if not a09_mats.has(hex):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(hex)
		mat.roughness = .9
		if hex == BRASS:
			mat.metallic = .55
			mat.roughness = .32
		if hex == "ffd277":
			mat.emission_enabled = true
			mat.emission = Color("ffad48")
			mat.emission_energy_multiplier = .6
		a09_mats[hex] = mat
	m.mesh = a09_unit
	m.material_override = a09_mats[hex]
	m.position = p
	m.scale = dim
	m.visibility_range_end = far
	parent.add_child(m)
	return m

func plaque(n: Node3D, p: Vector3, caption: String, w: float):
	piece(n,p,Vector3(w,.76,.12),TEAL)
	for s in [-1,1]:
		piece(n,p+Vector3(0,.347*s,.07),Vector3(w,.045,.04),BRASS)
	var l := Label3D.new()
	l.text = caption
	l.font_size = 48
	l.pixel_size = .008
	l.modulate = Color("fff1b6")
	l.outline_size = 5
	l.position = p+Vector3(0,0,.086)
	l.visibility_range_end = 55
	n.add_child(l)

func solid(n: StaticBody3D, id: String, p: Vector3, dim: Vector3, color: String):
	piece(n,p,dim,color,0)
	var h := CollisionShape3D.new()
	h.name = id
	h.position = p
	h.shape = BoxShape3D.new()
	h.shape.size = dim
	n.add_child(h)

func weigh_house(n: StaticBody3D):
	# Flush edging on the market square. All stones stay in grid 27/29.
	for side in [-1,1]:
		for k in range(19):
			piece(n,Vector3(1.94*side,-2.995,6.62+k*1.24),Vector3(.28,.018,1.18),"98775b" if k%3 else "dbc69e",65)
		for k in range(5):
			piece(n,Vector3(side*(2.65+.98*k),-2.78,6.06),Vector3(.94,.44,.2),"796457",95)
	solid(n,"a09_rueckwand",Vector3(0,0,-5.8),Vector3(15,6,.4),"cb905b")
	for s in [-1,1]:
		var end := "west" if s<0 else "ost"
		solid(n,"a09_seite_"+end,Vector3(7.3*s,0,0),Vector3(.4,6,11.2),"d4a969")
		solid(n,"a09_front_"+end,Vector3(4.75*s,0,5.8),Vector3(5.5,6,.4),"e5bc83")
	solid(n,"a09_sturz",Vector3(0,1.8,5.8),Vector3(4,2.4,.4),TIMBER)
	solid(n,"a09_waage",Vector3(0,-2.45,-2),Vector3(5,1.1,1.2),OAK)
	piece(n,Vector3(0,-1.86,-2),Vector3(5.1,.08,1.26),TIMBER)
	piece(n,Vector3(0,-1.21,-2),Vector3(.1,1.34,.1),BRASS)
	piece(n,Vector3(0,-.64,-2),Vector3(2,.08,.1),BRASS)
	for s in [-1,1]:
		piece(n,Vector3(s*.9,-1.02,-2),Vector3(.025,.7,.025),BRASS)
		piece(n,Vector3(s*.9,-1.38,-2),Vector3(.64,.07,.56),BRASS)
		for z in [-2,2]:
			piece(n,Vector3(7.04*s,0,z),Vector3(.08,3.2,1.6),TEAL)
			piece(n,Vector3(6.98*s,0,z),Vector3(.08,1,1),BRASS).rotation.x=PI/4
	for z in [-5,0,5]:
		piece(n,Vector3(0,2.7,z),Vector3(14.5,.35,.32),TIMBER)
	piece(n,Vector3(0,2.96,0),Vector3(15,.08,12),OAK,0)

func house(n: StaticBody3D, id: String, size_m: Vector3):
	var w := size_m.x
	var h := size_m.y
	var l := size_m.z
	var front := l/2
	var base := -h/2
	var open := id=="a09_haus_1_1"
	if open: weigh_house(n)
	var title := "SPEICHER"
	if id.begins_with("a09_haus_0"): title="SPANTENHOF"
	if open: title="MARKTWAAGE"
	if id.begins_with("a09_haus_2"): title="HOFKANZLEI"
	if id.begins_with("a09_haus_3"): title="HOFREITER"
	if id=="a09_haus_anwesen": title="KRANICHHOF"
	var roof_color := "305862" if title in ["HOFKANZLEI","KRANICHHOF"] else ROOF
	var span := front+.45
	for s in [-1,1]:
		piece(n,Vector3(0,h/2+1.1,s*span/2),Vector3(w+.85,.22,sqrt(span*span+4.84)),roof_color,0).rotation.x=s*atan2(2.2,span)
		for k in range(8):
			piece(n,Vector3(s*w/2,h/2+.13+.26*k,0),Vector3(.18,.28,2*span*(1-(.28+.26*k)/2.2)),OAK,165)
		for z in [-front,front]:
			piece(n,Vector3(s*(w/2-.12),0,z),Vector3(.32,h,.29),TIMBER,150)
		piece(n,Vector3(s*2.14,0,front+.06),Vector3(.26,h,.21),TIMBER,150)
		var x: float = s*(w/2-2.65)
		piece(n,Vector3(x,base+2,front+.06),Vector3(2.05,2.3,.16),TIMBER)
		piece(n,Vector3(x,base+2,front+.16),Vector3(1.68,1.93,.08),TEAL)
		for bar in [Vector3(.095,2,.11),Vector3(1.75,.1,.11)]:
			piece(n,Vector3(x,base+2,front+.21),bar,LINEN)
		piece(n,Vector3(s*2.5,base+2.55,front+.27),Vector3(.3,.52,.32),"ffd277")
		piece(n,Vector3(s*2.5,base+2.86,front+.27),Vector3(.42,.12,.43),TIMBER)
		if not open:
			piece(n,Vector3(s,base+1.7,front+.04),Vector3(1.96,3.4,.11),OAK)
			for y in [.42,2.87]:
				piece(n,Vector3(s,base+y,front+.13),Vector3(1.92,.13,.1),TIMBER)
			piece(n,Vector3(s*.22,base+1.46,front+.18),Vector3(.14,.3,.1),BRASS)
	piece(n,Vector3(0,h/2+2.22,0),Vector3(w+.96,.24,.35),TIMBER,170)
	piece(n,Vector3(0,base+3.63,front+.12),Vector3(w,.22,.25),TIMBER,155)
	plaque(n,Vector3(0,base+4.24,front+.2),title,4.45)

func stall(n: StaticBody3D,w: float):
	var color := TEAL if n.position.x < -3566 else ROOF
	for i in range(7):
		var x := (i-3)*w/7
		var stripe: String = color if i%2==0 else LINEN
		piece(n,Vector3(x,2.28,0),Vector3(w/7+.002,.13,3.35),stripe,125).rotation.x=.16
		piece(n,Vector3(x,1.82,1.62),Vector3(w/7,.4,.08),stripe)
	for s in [-1,1]:
		piece(n,Vector3(s*(w/2-.14),1.3,.4),Vector3(.13,2.02,.13),TIMBER)
	for i in range(3):
		var x := (i-1)*w*.29
		piece(n,Vector3(x,.63,.36),Vector3(w*.27,.18,1.3),TIMBER)
		for j in range(3):
			piece(n,Vector3(x,.825,.02+j*.36),Vector3(w*.22,.22,.3),[BRASS,"a4a654","bc4937"][i])

