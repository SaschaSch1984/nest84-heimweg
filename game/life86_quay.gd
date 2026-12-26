extends RefCounted
## Der Steg steht in der gesperrten Flussfläche. Postfach und Ankerplatz
## bleiben vor und nach Gründung am selben Wegpunkt erreichbar.
const TEAL=Color("116570")
const DARK=Color("133842")
const GOLD=Color("e9ab4e")
const PAPER=Color("f7dfb3")
const WAX=Color("a63832")
const OAK=Color("56332e")
const PINE=Color("a56a45")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
var pier
var office
var boat
var pilot
var rowing=false
func _finish(b,target,label):
	b._done(label)
	var m=b.get_child(0)
	b.remove_child(m)
	target.add_child(m)
	m.visibility_range_end=200.
	return m
func _parcel(b,p,scale_factor):
	b._box(p,Vector3(.53,.32,.38)*scale_factor,b._tone(Color("c4915c")))
	b._box(p,Vector3(.043,.33,.396)*scale_factor,Color("f0daae"))
	b._box(p,Vector3(.543,.05,.391)*scale_factor,Color("f0daae"))
	b._box(p+Z*.20*scale_factor,Vector3(.065,.065,.028)*scale_factor,WAX,Basis(Z,.6))
func _stamp(b,p):
	b._box(p,Vector3(.54,.35,.035),PAPER)
	for s in [-1,1]:
		b._beam(p+Vector3(s*.27,.17,.023),p+Vector3(0,-.024,.023),.021,OAK)
		b._beam(p+Vector3(s*.27,-.17,.023),p+Vector3(s*.054,.008,.023),.021,OAK)
	b._tube(p+Z*.04,p+Z*.06,.048,.045,WAX)
func _dock(b):
	for i in 20:
		b._b(-2.28+.24*i,-.056,0,.233,.15,2.52,b._tone(PINE,.13))
	for s in [-1,1]:
		for z in [-1.,1.]:
			var foot=Vector3(2.16*s,0,z)
			b._tube(foot-Y*1.35,foot+Y*.42,.125,.11,OAK)
			for k in 4:
				b._tube(foot+Y*(.13+.043*k),foot+Y*(.169+.043*k),.119,.12,b._tone(PAPER))
			b._tube(foot+Y*.42,foot+Y*.44,.119,.10,GOLD)
	b._b(.08,.50,.76,2.75,.95,.47,OAK)
	for i in 14:
		b._b(-1.18+.194*i,.5,1.005,.183,.88,.041,b._tone(TEAL,.11))
	for y in [.10,.88]:b._b(.08,y,1.039,2.72,.035,.038,GOLD)
	b._b(.08,1,.75,2.91,.083,.59,PINE)
	b._b(.08,.54,1.06,1.26,.69,.07,DARK)
	_stamp(b,Vector3(.08,.54,1.11))
	for i in 3:_parcel(b,Vector3(-.84+.53*i,1.21,.75),.99)
	_parcel(b,Vector3(-.58,1.53,.75),.96)
	b._b(1.02,1.14,.81,.41,.19,.30,WAX)
	b._b(1.02,1.239,.81,.42,.015,.32,PAPER)
	# Die erste Anlegestelle braucht nur einen Briefkasten und eine Laterne.
	b._b(-1.73,1.185,.70,.14,2.38,.14,OAK)
	b._lantern(Vector3(-1.73,2.36,.70))
	b._b(-1.74,1.22,.91,.61,.77,.45,TEAL)
	b._b(-1.74,1.58,.91,.68,.095,.53,GOLD)
	b._b(-1.74,1.39,1.139,.42,.06,.02,DARK)
	b._b(-1.74,.94,1.14,.41,.12,.02,GOLD)
func _office(b):
	for s in [-1,1]:
		for z in [-.82,.5]:
			b._b(s*1.46,1.31,z,.14,2.62,.14,OAK)
			for y in [.16,2.12]:b._b(s*1.46,y,z,.17,.09,.17,GOLD)
			b._beam(Vector3(s*1.46,1.92,z),Vector3(s*.91,2.47,z),.095,PINE)
	for row in 11:b._b(0,.12+row*.21,-.83,2.84,.199,.12,b._tone(PINE,.125))
	b._b(0,1.49,-.56,2.76,.10,.46,OAK)
	for shelf in 2:
		for col in 6:
			b._b(-1.15+col*.46,1.742+shelf*.43,-.455,.438,.392,.16,b._tone(TEAL))
			b._b(-1.15+col*.46,1.75+shelf*.43,-.353,.14,.08,.05,GOLD)
	for i in 4:_parcel(b,Vector3(-1+i*.68,.255,.0),1.25)
	for s in [-1,1]:
		for i in 12:
			var color=b._tone(TEAL if i%2 else PAPER)
			var x=(i-5.5)*.313
			var axis=Basis(X,.43*s)
			b._box(Vector3(x,2.78,s*.73),Vector3(.314,.095,1.66),color,axis)
			b._b(x,2.36,s*1.464,.314,.222,.08,color)
			b._tube(Vector3(x,2.25,s*1.43),Vector3(x,2.25,s*1.5),.153,.153,color,12)
		b._b(s*1.89,2.95,0,.076,.95,.083,GOLD)
		b._blob(Vector3(s*1.89,3.46,0),Vector3(.12,.16,.12),GOLD)
	b._b(0,3.15,0,3.91,.12,.16,GOLD)
	b._b(0,2.37,1.59,2.26,.53,.093,GOLD)
	b._b(0,2.37,1.641,2.16,.45,.04,DARK)
	for s in [-1,1]:b._box(Vector3(s*.94,2.37,1.671),Vector3(.105,.105,.05),GOLD,Basis(Z,PI/4))
	# Kleine Standarte am Bug des Dachs.
	b._b(0,3.6,0,.073,1.05,.073,OAK)
	b._tube(Vector3(0,4.12,0),Vector3(0,4.29,0),.075,0,GOLD)
	b._b(.48,3.78,0,.95,.54,.04,TEAL)
	_stamp(b,Vector3(.48,3.78,.036))
func _hull(b):
	for s in [-1,1]:
		var last=Vector3(-1.96,.6,0)
		for point in [Vector3(-1.41,.4,.51*s),Vector3(-.76,.33,.66*s),Vector3(.89,.33,.66*s),Vector3(1.53,.48,.41*s),Vector3(1.68,.52,0)]:
			var low=Vector3(point.x*.89,-.12,point.z*.58)
			var prev=Vector3(last.x*.89,-.12,last.z*.58)
			b._quad(last,point,low,prev,OAK)
			b._quad(point,last,prev,low,PINE)
			b._beam(last,point,.08,GOLD)
			b._beam(last-Y*.102,point-Y*.10,.102,TEAL)
			last=point
	for x in [-.96,0,.92]:b._b(x,.242,0,.33,.11,1.09,PINE)
	b._b(0,.04,0,2.79,.16,.78,DARK)
	for x in [-.58,.48]:_parcel(b,Vector3(x,.41,0),1.28)
	b._b(.92,.9,0,.078,1.69,.078,OAK)
	b._b(1.28,1.49,0,.66,.43,.045,TEAL)
	_stamp(b,Vector3(1.27,1.49,.045))
	for s in [-1,1]:
		b._beam(Vector3(-1.24,.47,s*.49),Vector3(1.04,.278,s*.73),.061,PINE)
func spawn(g):
	pier=Node3D.new()
	pier.name="Poststeg"
	g.world.add_child(pier)
	g.actor_pool.append(pier)
	pier.position=Vector3(-7,0,24.92)
	var b=preload("res://land.gd").new()
	b.rng.seed=860617
	b.material=g.landscape.material
	_dock(b)
	_finish(b,pier,"Anleger")
	_office(b)
	office=_finish(b,pier,"Kontor")
	var label=Label3D.new()
	label.text="Auen & Lenz"
	label.font=preload("res://Lora_700Bold.ttf")
	label.font_size=76
	label.pixel_size=.00343
	label.modulate=PAPER
	label.outline_size=0
	label.position=Vector3(0,2.36,1.684)
	office.add_child(label)
	_hull(b)
	boat=_finish(b,pier,"Postkahn")
	pilot=g.actor_script.new()
	boat.add_child(pilot)
	pilot.setup("father")
	pilot.life_style(8)
	pilot.figures813=preload("res://figures813/motion.gd").new()
	pilot.figures813.attach(g,pilot)
	pilot.figures813.tag("postkahn","Fährmann")
	pilot.position=Vector3(0,.29,0)
	b.free()
func show_post(built,active,hour):
	office.visible=built
	rowing=active
	motion(0.,hour,active)
func motion(age,hour,active,dt=0.):
	var phase=(hour-6.)/5. if hour<12. else (hour-14.)/4.
	var distance=0.
	pilot.visible=active and rowing and phase>0. and phase<1.
	if pilot.visible:
		distance=pow(sin(phase*PI),2)*72.
		pilot.rotation.y=PI/2.
		pilot.pose(dt,false,0.)
	boat.rotation.y=PI*smoothstep(.454,.546,phase) if pilot.visible else 0.
	boat.position=Vector3(-.5-distance,-.785+.021*sin(age*1.45),-2.55+.04*cos(age*.67))
	boat.rotation.z=.021*sin(age*1.6)
	boat.rotation.x=.033*cos(age*.76)
