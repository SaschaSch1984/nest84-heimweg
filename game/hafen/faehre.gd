extends RefCounted
## Doppelseitige Werftfähre. Die Wasserlinie ist lokal bei Y 0.
## Eine gemeinsame Zeichenfläche, keine Hindernisse im festen Stadtgitter.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const OAK=Color("69402d")
const TAR=Color("33282a")
const IRON=Color("344054")
const TEAL=Color("176162")
const GREEN=Color("34746b")
const BRASS=Color("bb7d35")
const LIGHT=Color("f1c373")
const ROPE=Color("d9b07c")
const LINEN=Color("f4e3ba")
const FLAG=Color("a43e32")
const PLANKS=[Color("b67a4c"),Color("c48b5e"),Color("ba8153"),Color("b9784a"),Color("c99564")]
const DECK_Y=.80
const MIDDLE=.90
const HALF_LENGTH=2.98

static func build(b:Node3D) -> Node3D:
	# Use a private, detached buffer even if the caller is still building the quay.
	var work=b.get_script().new()
	work.material=b.material
	work._space()
	_hull(work)
	for side in [-1,1]:
		_rail(work,side)
		_wheel(work,side)
		_lamp(work,side)
		_cleats(work,side)
	_brake(work)
	work._done("Werftfaehre")
	var ferry:MeshInstance3D=work.get_child(0)
	work.remove_child(ferry)
	work.free()
	b.add_child(ferry)
	return ferry

# Long flat landing faces at both ends, tapered clinker planks on the sides.
static func _frame(y:float,x:float,z:float)->PackedVector3Array:
	var pts:=PackedVector3Array()
	for pair in [[-1,-1],[-1,1],[1,1],[1,-1]]:
		var sx:float=pair[0]
		var sz:float=pair[1]
		var a=Vector3(sx*(x-.35),y,sz*z)
		var b=Vector3(sx*(x-.11),y,sz*(z-.085))
		var c=Vector3(sx*x,y,sz*(z-.39))
		if sx==sz:pts.append_array(PackedVector3Array([a,b,c]))
		else:pts.append_array(PackedVector3Array([c,b,a]))
	return pts

static func _hull(m):
	var prior=_frame(-.46,1.03,2.51)
	for i in 12:m._tri(Vector3(0,-.46,0),prior[(i+1)%12],prior[i],TAR)
	for tier in [[-.09,1.32,2.79,TAR],[.05,1.36,2.85,Color("713a31")],[.13,1.372,2.87,Color("ac5230")],[.27,1.40,2.88,TEAL],[.29,1.391,2.88,TAR],[.44,1.413,2.90,GREEN],[.48,1.42,2.92,BRASS],[.59,1.404,2.91,TEAL],[.64,1.42,2.94,OAK],[.697,1.43,2.955,TAR]]:
		var rim=_frame(tier[0],tier[1],tier[2])
		for i in 12:
			var j=(i+1)%12
			m._quad(prior[i],prior[j],rim[j],rim[i],tier[3])
		prior=rim
	for i in 12:m._tri(Y*.697,prior[i],prior[(i+1)%12],TAR)
	for i in 24:
		var z=(i-11.5)*.24
		var w=1.386 if absf(z)<2.57 else 1.31 if absf(z)<2.8 else 1.08
		m._b(0,.745,z,2.*w,.11,.232,PLANKS[(i*3+i/5)%5])
		# Flush square pegs and grain marks in the upper surface.
		for s in [-1,1]:
			var x=s*(w-.149)
			m._face(Vector3(x,.8002,z),Z*.018,X*.018,IRON)
			var q=Vector3(s*(.25+fposmod(.29+.27*i+.21*cos(i),.71)),.80015,z+.043)
			m._tri(q-X*.18,q+Z*.009,q+X*.154,Color("97603e"))
	for s in [-1,1]:
		m._b(0,.734,s*2.914,2.22,.132,.068,BRASS)
		m._b(0,.702,s*2.963,2.18,.136,.034,TAR)
		m._b(s*1.38,.73,0,.117,.161,5.21,TEAL)
		m._b(s*1.38,.811,0,.055,.009,5.2,LIGHT)
		for j in [-1,1]:
			m._beam(Vector3(s*1.37,.731,j*2.571),Vector3(s*1.053,.731,j*2.906),.117,TEAL)

static func _rail(m,s):
	var start=Vector3.ZERO
	for i in 5:
		var z=(i-2)*1.24
		var b=Vector3(s*1.311,.78,z)
		m._box(b+Y*.37,Vector3(.104,.787,.106),OAK)
		m._box(b+Y*.075,Vector3(.166,.144,.158),IRON)
		m._box(b+Y*.696,Vector3(.124,.058,.129),BRASS)
		m._box(b+Y*.808,Vector3(.123,.047,.126),LIGHT)
		if i>0:
			m._beam(start+Y*.736,b+Y*.736,.076,Color("a86c3b"))
			m._beam(start+Y*.785,b+Y*.785,.028,LINEN)
			# Hemp line hangs below the oak handrail.
			var a=start+Y*.447
			for turn in range(1,6):
				var t=turn*.2
				var next=start.lerp(b,t)+Y*(.447-.5*t*(1.-t))
				m._tube(a,next,.021,.021,ROPE,5)
				a=next
		start=b
	for j in [-1,1]:
		var p=Vector3(s*1.423,.49,j*1.91)
		m._tube(p-Y*.286,p+Y*.327,.1,.132,Color("af774a"),8)
		for y in [-.181,-.07,.04,.15,.261]:
			m._tube(p+Y*y,p+Y*(y+.038),.131,.132,ROPE,8)
		m._tube(p+Y*.324,p+Y*1.03-X*s*.113,.018,.018,ROPE,5)

# Paired brass-rimmed side wheels, with the blades shielded from the deck.
static func _wheel(m,s):
	var p=Vector3(s*1.542,.45,0.)
	m._tube(p-X*s*.18,p+X*s*.118,.112,.103,IRON,10)
	for dx in [-.076,.08]:m._ring(p+X*dx,Y*.44,Z*.44,.036,BRASS,16)
	for i in 10:
		var basis=Basis(X,i*TAU/10.)
		var t=basis.y
		m._beam(p+t*.073,p+t*.465,.044,OAK)
		m._box(p+t*.481,Vector3(.195,.109,.182),GREEN if i%2 else TEAL,basis)
	m._tube(p+X*s*.117,p+X*s*.152,.075,.061,LIGHT,10)
	for i in 12:
		var a=Y.rotated(X,(i-6)*PI/12.)
		var b=Y.rotated(X,(i-5)*PI/12.)
		m._quad(p+a*.575-X*.131,p+b*.575-X*.131,p+b*.575+X*.131,p+a*.575+X*.131,TEAL)
		m._beam(p+a*.575+X*s*.131,p+b*.575+X*s*.131,.025,LIGHT)

static func _lamp(m,s):
	var p=Vector3(s*1.305,.811,s*2.478)
	m._tube(p,p+Y*1.98,.058,.034,OAK,8)
	m._tube(p+Y*.845,p+Y*1.055,.065,.074,BRASS,8)
	var foot=p+Y*1.08
	m._tube(foot-Y*.052,foot+Y*.011,.158,.15,IRON,6)
	m._tube(foot,foot+Y*.288,.114,.146,Color("ffcc5d"),6)
	for i in 6:
		var dir=Z.rotated(Y,TAU*i/6.)
		m._beam(foot+dir*.113,foot+dir*.146+Y*.282,.019,BRASS)
	m._tube(foot+Y*.278,foot+Y*.423,.19,.049,IRON,6)
	m._tube(p+Y*1.96,p+Y*2.05,.05,.024,LIGHT,8)
	# Opposite corners carry matching short pennants in the harbour colours.
	var a=p+Y*1.89
	for i in 6:
		var u=i/6.
		var v=(i+1)/6.
		var q=a-Z*s*u*.72+X*sin(7.*u)*.089-Y*.062*u
		var r=a-Z*s*v*.72+X*sin(7.*v)*.089-Y*.062*v
		var h=Y*(.36-u*.235)
		var k=Y*(.36-v*.235)
		var c=LINEN if i==1 else FLAG
		m._quad(q,r,r-k,q-h,c)
		m._quad(q-h,r-k,r,q,c)

static func _cleats(m,s):
	var p=Vector3(s*1.124,.8,-s*1.697)
	m._tube(p,p+Y*.296,.055,.067,IRON,8)
	m._beam(p+Y*.238-Z*.163,p+Y*.238+Z*.163,.054,BRASS)
	for i in 4:m._ring(p+Y*(.019+.039*i),Z*.104,X*.095,.035,ROPE,10)

static func _brake(m):
	var p=Vector3(-1.154,1.313,.224)
	m._b(-1.158,1.032,.224,.164,.496,.109,TEAL)
	m._tube(p-X*.216,p+X*.127,.069,.061,BRASS,8)
	m._ring(p+X*.073,Y*.224,Z*.224,.041,OAK,16)
	for i in 6:
		var v=Y.rotated(X,TAU*i/6.)
		m._beam(p+X*.073,p+X*.073+v*.27,.033,BRASS)
