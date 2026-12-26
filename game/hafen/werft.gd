extends RefCounted
## Südufer, Kapitel 245. The visitor path runs along Z 45..48. Only the
## launch cradle below the quay lip extends into water. No ship is spawned.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const POST=Color("4a3129")
const LOFT=Color("ecdbaf")
const WOOD=Color("9d6040")
const LIGHT=Color("dc9959")
const IRON=Color("323845")
const METAL=Color("596575")
const BRASS=Color("edb753")
const ROPE=Color("d4ad72")
const PAINT=Color("a02e24")
const DEEP=Color("244e59")
const TEAL=Color("39786e")
const SALT=Color("afa89c")
const DARK=Color("2b2023")
const BLUE=Color("304b67")
const FLAG=Color("c13b34")
const GLASS=Color("517888")
const HULL=Color("69432f")
const SLIP_X=-128.
const WINCH_X=[-144.4,-141.1,-137.8,-134.5,-121.5,-118.2,-114.9,-111.6]

static func build(b):
	if b.has_node("Werft_Slip"):return
	# Preserve the landscape seed for future blocks, even when reusing the house kit.
	var seed_state=b.rng.state
	_slip(b)
	for i in WINCH_X.size():_winch(b,i)
	_hall(b)
	_shed(b)
	_joinery(b)
	b.rng.state=seed_state
	b._space()

static func _slip(b):
	b._space(SLIP_X,44.)
	# Laid from the toe at -1.05 m to the top at the quay. A horizontal
	# extension carries the recessed rails up to the double doors.
	var angle=-atan(.26)
	for i in 18:
		var z=-3.87+i*.22
		b._box(Vector3(0,z*.26-.11,z),Vector3(8.35,.17,.212),WOOD.lightened(.025*(i%4)),Basis(X,angle))
	for i in 25:
		b._b(0,.002,.112+i*.22,8.35,.025,.212,HULL.lightened(.046*(i%5)))
	for s in [-1,1]:
		for rail in [2.41,3.98]:
			var x=s*rail
			b._beam(Vector3(x,-1.16,-3.93),Vector3(x,-.12,0),.24,POST)
			b._beam(Vector3(x,-1.,-3.93),Vector3(x,.039,0),.094,METAL)
			b._b(x,.021,2.77,.16,.028,5.54,IRON)
			b._b(x,.04,2.77,.065,.016,5.54,METAL)
			for i in 5:b._b(x,.042,.38+i*1.1,.22,.022,.071,BRASS)
		for j in 3:
			var z=-3.54+j*1.65
			b._tube(Vector3(s*3.86,-1.94,z),Vector3(s*3.86,z*.26-.15,z),.19,.18,POST)
		# Paired timber bunks on a common launching carriage with chocks.
		var a=Vector3(s*2.41,-.83,-3.65)
		var c=Vector3(s*2.41,.055,-.42)
		b._beam(a,c,.22,LIGHT)
		for i in 3:
			var p=a.lerp(c,.13+.37*i)
			b._beam(p-X*s*.63+Y*.09,p+X*s*.42+Y*.56,.22,WOOD)
			b._beam(p+X*s*.36,p+X*s*.32+Y*.5,.135,POST)
			b._tube(p-Z*.065,p+Z*.065,.144,.144,IRON)
	for i in 3:
		var z=-3.36+1.4*i
		b._b(0,z*.26+.026,z,5.65,.18,.21,WOOD)
	b._done("Werft_Slip")

static func _winch(b,i:int):
	var x:float=WINCH_X[i]
	b._space(x,44.48)
	b._block(0,0,1.05,.82)
	b._b(0,.07,0,1.27,.14,.82,SALT)
	b._tube(Y*.13,Y*.25,.44,.44,IRON,12)
	b._tube(Y*.25,Y*.34,.43,.365,WOOD,12)
	b._tube(Y*.31,Y*.74,.287,.287,HULL,12)
	for j in 5:
		var h=.33+j*.068
		b._tube(Y*h,Y*(h+.061),.31,.31,ROPE.darkened(.11*(j%2)),12)
	b._tube(Y*.68,Y*.79,.35,.4,IRON,12)
	b._tube(Y*.79,Y*1.18,.36,.33,WOOD,12)
	b._tube(Y*1.16,Y*1.23,.38,.38,IRON,12)
	b._tube(Y*1.23,Y*1.29,.19,.16,BRASS,8)
	# Removable oak handspikes are stowed lengthwise along the quay.
	b._tube(-X*1.22+Y*.99,X*1.22+Y*.99,.054,.054,LIGHT)
	for side in [-1,1]:
		var arm=X*side
		b._tube(arm*.92+Y*.99,arm*1.19+Y*.99,.066,.066,PAINT)
		b._tube(arm*1.17+Y*.99,arm*1.23+Y*.99,.068,.068,BRASS)
		b._tube(arm*.34+Y*.99,arm*.39+Y*.99,.111,.111,IRON)
		b._tube(Vector3(.5*side,.14,-.27),Vector3(.5*side,.18,-.27),.042,.042,IRON,6)
	# Mooring eye and rope leading down to a fairlead on the quay.
	b._tube(Vector3(.15,.43,-.23),Vector3(.4,.25,-.365),.034,.034,ROPE,6)
	b._b(.4,.2,-.33,.115,.18,.12,IRON)
	b._done("Werft_Winde_%02d"%(i+1))

static func _hall(b):
	# A broad red shipyard gate with two wicket doors and a loading crane.
	# local +Z faces the basin, local +X points west
	b._space(SLIP_X,52.85,PI)
	b._block(0,0,13.63,7.08)
	b._b(0,3.22,0,13.36,6.44,6.8,LOFT)
	b._b(0,.31,0,13.55,.62,6.96,SALT)
	for y in [.65,4.52,6.4]:
		b._b(0,y,0,13.7,.215,7.08,POST)
	for side in [-1,1]:
		for x in [4.1,6.61]:
			b._b(x*side,3.27,3.44,.27,6.54,.35,POST)
			b._b(x*side,.35,3.46,.39,.69,.41,IRON)
			b._b(x*side,3.19,-3.42,.25,6.38,.29,POST)
		for z in [-3.34,-1.66,0.,1.66,3.34]:
			b._b(6.68*side,3.25,z,.21,6.5,.19,POST)
		for j in 4:
			var z=-2.49+1.66*j
			var x=6.71*side
			b._beam(Vector3(x,.67,z-.8*side),Vector3(x,4.45,z+.8*side),.132,WOOD)
			b._b(x,5.5,z,.12,1.,1.04,GLASS)
			b._b(x+.07*side,5.5,z,.1,1.02,.08,POST)
		b._window(side*5.36,2.73,3.47,1.38)
		b._beam(Vector3(side*4.15,4.58,3.5),Vector3(side*6.6,6.43,3.5),.143,POST)
		b._beam(Vector3(side*6.6,4.58,3.5),Vector3(side*4.15,6.43,3.5),.143,POST)
		b._lantern(Vector3(side*4.41,3.38,3.84))
		b._b(side*4.41,4.,3.68,.125,.146,.92,IRON)
		b._b(side*2.,2.2,3.53,4.,4.47,.14,DARK)
		for j in 13:
			b._b(side*(.18+.30*j),2.2,3.63,.285,4.39,.09,PAINT.lightened(.036*(j%3)))
		for y in [.33,2.1,4.13]:
			b._b(side*2.,y,3.72,3.87,.15,.12,POST)
			b._b(side*3.25,y,3.81,1.55,.132,.066,IRON)
			for x in [2.65,3.68]:
				b._tube(Vector3(side*x,y,3.84),Vector3(side*x,y,3.87),.038,.038,BRASS,6)
		for y in [.41,2.19]:
			b._beam(Vector3(side*3.82,y,3.69),Vector3(side*.1,y+1.86,3.69),.148,HULL)
		b._b(side*.13,2.17,3.77,.17,4.28,.14,POST)
		b._ring(Vector3(side*.38,1.39,3.86),X*.111,Y*.111,.032,BRASS,12)
		b._b(side*.38,1.515,3.78,.106,.108,.216,IRON)
	b._b(0,4.55,3.62,8.67,.29,.3,POST)
	for bay in range(-2,3):
		var x=bay*1.54
		b._b(x,5.52,3.5,1.39,1.27,.23,POST)
		b._b(x,5.52,3.63,1.21,1.11,.07,GLASS)
		b._b(x,5.52,3.681,.071,1.1,.054,BRASS)
		b._b(x,5.52,3.68,1.21,.069,.056,WOOD)
	for x in range(-3,4):
		b._b(x*1.62,3.21,-3.42,.21,6.42,.19,POST)
		b._b(x*1.62+.81,2.48,-3.444,.94,1.73,.11,GLASS)
	b._roof(Y*6.53,13.4,6.9,4.38,BLUE)
	for s in [-1,1]:
		b._beam(Vector3(s*4.93,6.56,3.54),Vector3(s*.36,9.12,3.54),.125,WOOD)
		b._b(s*2.26,7.67,3.52,.184,2.31,.18,POST)
		b._banner(Vector3(s*5.55,6.47,3.82),1.37,2.22,TEAL)
	# Guild wheel at the peak. The block hangs high over the double doors.
	b._b(0,8.35,3.55,2.42,2.51,.21,DEEP)
	var c=Y*8.34+Z*3.705
	b._ring(c,X*.798,Y*.798,.089,BRASS,20)
	for i in 8:
		var n=X.rotated(Z,i*TAU/8.)
		b._beam(c,n*1.048+c,.072,BRASS)
		b._tube(c+n*.95,c+n*1.04,.071,.071,LIGHT)
	b._tube(c,c+Z*.19,.206,.167,BRASS)
	b._b(0,6.81,4.58,.22,.28,2.44,POST)
	b._beam(Vector3(0,7.22,3.63),Vector3(0,6.94,5.72),.06,IRON)
	b._beam(Vector3(0,6.8,5.59),Vector3(0,5.69,5.59),.041,ROPE)
	b._tube(Vector3(-.14,5.56,5.59),Vector3(.14,5.56,5.59),.174,.174,WOOD)
	b._tube(Y*11.06,Y*13.39,.076,.058,POST)
	b._banner(Vector3(.76,13.29,0),1.52,1.62,FLAG)
	b._done("Werft_Faehrhalle")

static func _ribs(b):
	# A small hull frame on trestles in the open boatwright's shed.
	for x in [-2.4,-.92,.92,2.4]:
		b._b(x,.61,0,.24,.14,2.79,WOOD)
		for s in [-1,1]:
			b._beam(Vector3(x,.59,s*.85),Vector3(x,.03,s*1.35),.135,HULL)
			b._beam(Vector3(x,.61,s*.54),Vector3(x,1.58,s*1.4),.102,POST)
	b._b(0,.76,0,7.37,.19,.177,POST)
	var last=[]
	for i in 13:
		var x=(i-6)*.57
		var t=absf(x/3.6)
		var rise=pow(t,3.)*.86
		var breadth=1.47-.855*t*t
		var crown=[]
		for s in [-1,1]:
			var p=Vector3(x,.797+rise,0.)
			for j in 4:
				var a=(j+1)*PI/8.
				var q=Vector3(x,.797+rise+(1.-cos(a))*(1.49-.55*rise),s*breadth*sin(a))
				b._beam(p,q,.103,LIGHT)
				crown.append(q)
				p=q
		if i>0:
			for j in [0,2,3,4,6,7]:
				b._beam(last[j],crown[j],.098 if j%4!=3 else .155,WOOD if j%4!=3 else HULL)
		last=crown
	for s in [-1,1]:
		b._beam(Vector3(3.21*s,.78,0),Vector3(3.86*s,2.83,0),.205,WOOD)

static func _shed(b):
	b._space(-114.38,53.35)
	b._block(0,0,10.8,6.12)
	b._b(0,1.81,2.89,10.84,3.8,.22,HULL)
	for x in [-5.16,-2.58,0.,2.58,5.16]:
		b._b(x,1.95,3.04,.21,3.9,.2,POST)
		for y in [.67,1.25,1.83,2.41,2.99]:b._b(x,y,3.023,2.5,.053,.064,WOOD)
	for s in [-1,1]:
		for z in [-2.91,0.,2.91]:
			b._b(5.18*s,1.86,z,.29,3.9,.29,POST)
			b._b(5.18*s,.25,z,.53,.58,.53,SALT)
			b._b(5.18*s,.63,z,.36,.176,.36,IRON)
		b._beam(Vector3(5.18*s,2.45,-2.94),Vector3(4.05*s,3.73,-2.94),.185,HULL)
		b._beam(Vector3(5.18*s,2.45,0),Vector3(5.18*s,3.7,1.36),.17,WOOD)
		b._lantern(Vector3(5.18*s,2.31,-3.22))
		b._b(5.24*s,3.72,0,.33,.31,6.45,POST)
	for x in [-3.88,-1.29,1.29,3.88]:
		b._b(x,2.36,2.74,2.22,1.75,.15,GLASS)
		b._b(x,2.36,2.635,.125,1.86,.13,LIGHT)
		b._b(x,2.36,2.635,2.39,.093,.13,WOOD)
	for s in [-1,1]:b._b(0,3.68,s*2.88,10.82,.33,.34,POST)
	b._roof(Y*3.86,10.55,5.91,2.65,TEAL)
	_ribs(b)
	b._done("Werft_Spantenboden")

static func _cart(b):
	b._block(0,0,3.33,1.79)
	for s in [-1,1]:
		var p=Vector3(.32,.54,s*.86)
		b._ring(p,X*.499,Y*.499,.096,HULL,16)
		b._ring(p,X*.554,Y*.554,.04,IRON,16)
		for i in 10:b._beam(p,p+X.rotated(Z,i*TAU/10.)*.47,.041,WOOD)
		b._tube(p-Z*s*.13,p+Z*s*.16,.131,.131,HULL)
		b._tube(p+Z*s*.15,p+Z*s*.2,.069,.069,BRASS)
		b._beam(Vector3(-2.2,.085,s*.49),Vector3(.75,.72,s*.49),.083,WOOD)
		b._b(.29,.98,s*.695,2.27,.254,.077,WOOD)
		for x in [-.78,1.35]:b._b(x,1.,s*.7,.091,.54,.097,IRON)
	b._b(.26,.81,0,2.27,.13,1.36,HULL)
	for j in 4:
		b._b(.26,.96,j*.28-.42,1.98,.17,.24,LIGHT.darkened(.045*j))
		b._b(.26,1.16,j*.28-.42,2.427,.16,.24,LIGHT.darkened(.064*(3-j)))
	for x in [-.49,.95]:b._b(x,1.08,0,.056,.39,1.18,ROPE)

static func _joinery(b):
	b._space(-141.63,54.29)
	b._block(0,0,7.9,3.49)
	for x in [-3.62,-1.81,0.,1.81,3.62]:
		b._b(x,1.15,1.32,.19,2.3,.19,POST)
		b._b(x,1.22,-1.32,.19,2.44,.19,POST)
		for y in [.1,1.,1.89]:
			b._b(x,y,0,.18,.13,3.,POST)
			b._b(x,y,-1.42,.253,.164,.112,IRON)
	for i in 9:
		var y=.23+i*.164+(.11 if i>=5 else 0.)
		b._b(.13*sin(i*8.),y,0,6.69+.38*cos(i*2.),.143,2.38,LIGHT.darkened(.11*(i%3)))
	b._box(Vector3(0,2.51,0),Vector3(8.27,.234,3.23),BLUE,Basis(X,.065))
	b._space(-142.45,49.94)
	_cart(b)
	b._space(-139.56,50.06)
	b._block(0,0,1.77,1.85)
	for i in 3:
		var p=Vector3(-.2,.14,(i-1)*.52)
		for j in 3:
			var a=p+Y*.23*j
			b._tube(a-X*.67,a+X*.71,.123,.123,WOOD.lightened(.09*j))
	for j in 5:b._ring(Y*(.78+j*.058),X*.38,Z*.38,.065,ROPE,14)
	b._done("Werft_Bohlenlager")
