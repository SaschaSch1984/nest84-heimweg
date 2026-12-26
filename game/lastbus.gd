extends RefCounted
## A small, anonymous rural single-decker frozen on a strip of road.
const Batch=preload("res://land.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const MILK=Color("f7ecc8")
const NAVY=Color("222b37")
const MOSS=Color("138673")
const DEEP=Color("125662")
const RED=Color("c73635")
const PANE=Color("23394e")
const SKY=Color("608ca1")
const SILVER=Color("b1c2c7")
const AMBER=Color("ffd266")
var b
var cache
func streets():
	b._b(0,-.061,0,13,.27,5.28,Color("3a424e"))
	for s in [-1,1]:
		b._b(0,.084,s*2.35,12.9,.015,.11,MILK)
		for j in 17:
			b._b(-6.12+j*.765,.038,s*2.71,.754,.21,.23,SILVER)
		for j in 3:
			var p=Vector3((5.64+j*.36)*s,.065,s*(1.9-j*1.78))
			b._box(p,Vector3(1.37,.091,.66),Color("44474b"),Basis(Y,.21*s))
	for j in 9:b._b(j*1.47-5.8,.081,1.31,.92,.012,.09,MILK)
func car():
	b._b(0,.67,-.38,7.85,.94,2.38,MOSS)
	b._b(.01,1.08,-.38,7.86,.28,2.39,MILK)
	b._b(.01,1.775,-.38,7.84,1.27,2.33,NAVY)
	b._b(0,2.54,-.38,7.88,.38,2.39,MILK)
	b._b(0,2.74,-.38,7.66,.08,2.25,MILK)
	b._b(-.4,2.866,-.38,2.5,.18,1.52,SILVER)
	for j in 3:
		b._b(.8+j*.08,2.875,-.38,.04,.155,1.15,NAVY)
	for s in [-1,1]:
		var z=-.38+s*1.195
		b._b(0,.29,z,7.78,.156,.036,DEEP)
		b._b(0,.85,z,7.85,.066,.038,AMBER)
		b._b(0,2.42,z,7.857,.093,.025,MOSS)
		for i in 7:
			var x=-3.275+i*1.091
			if s==1 and i in [2,6]:
				b._b(x,1.263,z,1.06,2.16,.045,NAVY)
				for k in [-.25,.25]:
					b._b(x+k,1.35,z+.037,.42,1.84,.027,PANE)
					b._b(x+k,1.32,z+.061,.422,.06,.025,SILVER)
					b._b(x+k,.37,z+.051,.45,.029,.03,AMBER)
			else:
				b._b(x,1.8,z,1.006,1.063,.052,PANE)
				b._b(x,2.18,z+s*.034,.972,.24,.036,SKY)
				b._b(x,2.032,z+s*.035,.99,.029,.023,SILVER)
				b._b(x,1.42,z+s*.034,.97,.15,.025,Color("344961"))
				b._beam(Vector3(x-.37,1.555,z+s*.04),Vector3(x-.09,1.96,z+s*.04),.026,SKY)
		for x in [-2.49,2.23]:
			var p=Vector3(x,.548,z+s*.083)
			b._tube(p-Z*s*.297,p,.48,.48,Color("151923"),24)
			b._tube(p,p+Z*s*.031,.287,.296,SILVER,18)
			b._tube(p+Z*s*.033,p+Z*s*.063,.189,.189,NAVY,16)
			for j in 6:
				var center=p+Z*s*.057+Vector3(.126,0,0).rotated(Z,j*TAU/6.)
				b._tube(center,center+Z*s*.018,.027,.023,SILVER,7)
		var xx=s*3.947
		b._b(xx,.323,-.38,.064,.205,2.36,NAVY)
		b._b(xx,1.832,-.38,.047,1.133,2.263,PANE)
		b._b(xx+.027*s,2.522,-.38,.053,.364,2.3,NAVY)
		for sign in [-1,1]:
			b._b(xx,.659,-.38+.89*sign,.048,.224,.37,NAVY)
			b._b(xx+.021*s,.668,-.38+.89*sign,.054,.15,.319,RED if s<0 else Color("ffffdb"))
			b._beam(Vector3(3.84,2.555,-.38+sign*1.12),Vector3(4.171,2.45,-.38+sign*1.34),.043,NAVY)
			b._b(4.17,2.224,-.38+sign*1.34,.09,.43,.222,NAVY)
			b._beam(Vector3(3.993,1.327,-.37+sign*.16),Vector3(3.993,1.551,-.38+sign*.888),.043,NAVY)
		b._b(xx+.04*s,.44,-.38,.04,.133,.669,MILK)
	for j in 5:b._b(3.934,.559+j*.057,-.38,.042,.026,1.123,NAVY)
	b._b(-1.966,2.541,.826,3.586,.328,.04,NAVY)
func stop():
	var pole=Vector3(3.6,.02,3.07)
	b._tube(pole,pole+Y*2.78,.048,.045,Color("51846a"))
	pole.y=2.52
	b._tube(pole,pole+Z*.09,.361,.361,DEEP,24)
	b._tube(pole+Z*.098,pole+Z*.11,.309,.309,AMBER,24)
	b._b(3.6,1.57,3.127,.486,.698,.077,MILK)
	for i in 6:b._b(3.6,1.76-i*.066,3.175,.32,.021,.015,RED if i==0 else PANE)
	for s in [-1,1]:b._b(.41+s*.885,.31,3.4,.109,.611,.43,DEEP)
	for i in 4:
		b._b(.41,.588,3.19+i*.142,2.18,.065,.132,Color("ac6742"))
		b._b(.41,.709+i*.117,3.129,2.18,.11,.058,Color("9b6039"))
	# Old fuel pump and its cracked canopy.
	for x in [-4.94,-2.16]:
		b._b(x,1.73,-3.69,.13,3.46,.128,MILK)
	b._b(-3.55,3.463,-3.74,4.42,.3,1.956,RED)
	b._b(-3.55,3.28,-3.74,4.42,.103,1.958,MILK)
	for x in [-4.39,-2.71]:
		b._b(x,.81,-3.68,.7,1.62,.451,RED)
		b._b(x,1.42,-3.677,.76,.686,.486,MILK)
		b._b(x,1.5,-3.421,.586,.263,.056,NAVY)
		for i in 4:b._b(x-.188+i*.122,1.498,-3.389,.074,.116,.015,AMBER)
		for i in 10:
			var ang=PI*i*.1
			var start=Vector3(x+.5+cos(ang)*.132,1.15-sin(ang)*.846,-3.636)
			var end=Vector3(x+.5+cos(ang+.315)*.132,1.15-sin(ang+.315)*.846,-3.636)
			b._beam(start,end,.045,NAVY)
func inscription(root,txt,pos,height,col=AMBER,rot=0.):
	var l=Label3D.new()
	l.text=txt
	l.font=preload("res://Inter_700Bold.ttf")
	l.font_size=64
	l.pixel_size=height/64.
	l.modulate=col
	l.outline_size=0
	l.double_sided=false
	l.position=pos
	l.rotation.y=rot
	l.visibility_range_end=63.
	root.add_child(l)
	return l
func build(g,root):
	if not cache:
		b=Batch.new()
		b.rng.seed=20084
		streets()
		car()
		stop()
		b._done("Linie 84")
		cache=b.get_child(0).mesh
		b.free()
	var mesh=MeshInstance3D.new()
	mesh.mesh=cache
	mesh.material_override=g.landscape.material
	root.add_child(mesh)
	inscription(root,"H",Vector3(3.6,2.52,3.19),.54,DEEP)
	inscription(root,"84  NETTERSHEIM",Vector3(4.017,2.52,-.38),.221,AMBER,PI/2.)
	inscription(root,"T A N K S T E L L E",Vector3(-3.55,3.46,-2.74),.265,MILK)
	return inscription(root,"84    NETTERSHEIM",Vector3(-1.966,2.536,.866),.263)
