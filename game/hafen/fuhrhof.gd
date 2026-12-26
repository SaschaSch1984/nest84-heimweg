extends RefCounted
## Northern waterfront. Local fronts face +Z. One static mesh per building or vehicle.
## No crew, ward state, player inventory or vehicle simulation is stored in this layer.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const COAL=Color("2a2a35")
const IRON=Color("3c4658")
const OAK=Color("5c3c35")
const RAIL=Color("815039")
const PINE=Color("b07846")
const BRASS=Color("d79b48")
const LIMESTONE=Color("d0b694")
const SLATE=Color("4b6079")
const HONEY=Color("f1be66")
const BONE=Color("eddabc")
const BLUE=Color("206067")
const OXIDE=Color("ac4b33")
const MID=-5.7
const FRONT=3.55
const WHEEL_X=-115.

static func build(b):
	# Land helpers use a local RNG for timber and plaster. Don't change subsequent generation.
	var old_seed=b.rng.seed
	var state=b.rng.state
	b.rng.seed=2178
	_office(b)
	_store(b)
	_cart(b)
	_arch(b)
	b.rng.seed=old_seed
	b.rng.state=state
	b._space()

static func _letters(b,world:Vector3,caption:String,scale_m:float):
	var tag=Label3D.new()
	tag.name="Schriftzug "+caption
	tag.text=caption
	tag.font_size=56
	tag.font=preload("res://Lora_700Bold.ttf")
	tag.pixel_size=scale_m
	tag.outline_size=4
	tag.outline_modulate=Color("261b1a")
	tag.modulate=Color("ffe6a9")
	tag.double_sided=false
	tag.position=world
	tag.visibility_range_end=47.
	tag.visibility_range_end_margin=4.
	b.add_child(tag)

static func _sign(b,x:float,h:float,width:float,word:String):
	var z=FRONT+.42
	b._b(0,h,z,width,.70,.13,COAL)
	b._b(0,h,z+.074,width-.12,.58,.04,BRASS)
	b._b(0,h,z+.105,width-.20,.50,.04,BLUE)
	for s in [-1,1]:
		b._box(Vector3(s*(width*.5-.27),h,z+.14),Vector3(.14,.14,.045),BRASS,Basis(Z,PI*.25))
	_letters(b,Vector3(x,h,MID+z+.142),word,.0056)

static func _pane(b,x:float,y:float,w:float,shade:Color):
	var z=FRONT+.13
	b._window(x,y,z,w,false)
	for s in [-1,1]:
		var q=x+s*(w*.5+.32)
		b._b(q,y,z+.09,.38,1.52,.092,shade)
		for j in 4:b._b(q,y-.53+j*.35,z+.15,.39,.066,.056,shade.darkened(.23))
		for y0 in [-.53,.53]:b._b(q,y+y0,z+.19,.42,.072,.036,IRON)
		b._beam(Vector3(x+s*w*.42,y-.66,z+.16),Vector3(x,y-.05,z+.16),.026,BRASS)
		b._beam(Vector3(x+s*w*.42,y+.04,z+.16),Vector3(x,y+.66,z+.16),.026,BRASS)
	b._b(x,y+.91,z+.12,w+.59,.13,.36,OAK)

static func _door(b,x:float,w:float,h:float,color:Color):
	var z=FRONT+.12
	b._b(x,h*.5,z,w+.31,h+.10,.2,OAK)
	for i in 8:
		b._b(x+(i-3.5)*w/8.,h*.5,z+.126,w/8.-.015,h-.07,.074,b._tone(color,.085))
	for y in [.27,h*.67]:
		b._b(x,y,z+.192,w,.13,.06,RAIL)
		for s in [-1,1]:
			b._b(x+s*w*.365,y,z+.23,w*.275,.07,.045,IRON)
	b._b(x,h*.5,z+.205,.051,h,.083,COAL)
	for s in [-1,1]:
		b._beam(Vector3(x+s*w*.49,.32,z+.19),Vector3(x+s*.04,h*.65,z+.19),.1,RAIL)
		b._ring(Vector3(x+s*.16,1.2,z+.27),X*.079,Y*.079,.026,BRASS,10)
		b._b(x+s*w*.226,h*.835,z+.19,w*.36,h*.161,.05,HONEY)
		b._b(x+s*w*.226,h*.835,z+.23,.052,h*.17,.045,OAK)
	b._b(x,.073,z+.225,w+.57,.16,.60,LIMESTONE)

static func _shell(b,x:float,width:float,levels:int,roof:Color,plaster:Color):
	b._space(x,MID)
	var half=width*.5
	var height=3.25*levels
	b._block(0,.15,width+.26,FRONT*2.+.55)
	b._b(0,height*.5,0,width,height,FRONT*2.,plaster)
	for i in 3:
		b._b(0,.128+.25*i,0,width+.14,.244,FRONT*2.+.136,b._tone(LIMESTONE,.15))
	for i in levels+1:
		b._b(0,3.25*i+.06,0,width+.30,.23,FRONT*2.+.29,OAK)
		b._b(0,3.25*i+.195,0,width+.24,.055,FRONT*2.+.32,PINE)
	for s in [-1,1]:
		b._b(s*half,height*.5,0,.19,height,FRONT*2.+.23,OAK)
		for dz in [-1.25,1.25]:
			b._b(s*half,height*.5,dz,.125,height,.145,RAIL)
		for i in levels:
			var y=3.25*i
			for dx in [-1,1]:
				b._beam(Vector3(s*half,y+.2,dx*1.25),Vector3(s*half,y+3.1,dx*FRONT),.115,OAK)
			b._b(.568*s*half,y+1.67,-FRONT,.95,1.45,.12,IRON)
			b._b(.568*s*half,y+1.67,-FRONT-.09,.055,1.47,.05,PINE)
			b._b(s*half,y+1.68,0,.10,1.6,1.22,IRON)
			b._b(s*(half+.07),y+1.68,0,.08,1.62,.08,PINE)
			b._b(s*(half+.07),y+1.65,0,.09,.07,1.24,PINE)
			for e in [-1,1]:
				b._b(s*half,y+1.7,e*FRONT,.26,3.15,.25,OAK)
				b._beam(Vector3(s*(half-.92),y+.21,e*FRONT),Vector3(s*half,y+1.12,e*FRONT),.125,RAIL)
	b._roof(Vector3(0,height+.075,0),width,FRONT*2.,width*.50,roof)
	# Charpentry under the forward gable and copper ridge finial.
	var peak=height+width*.50
	b._tube(Vector3(0,peak+.03,FRONT+.15),Vector3(0,peak+.67,FRONT+.15),.14,.017,BRASS,6)
	for s in [-1,1]:
		b._b(half*s*.51,height+.23,FRONT+.24,.16,.39,.85,OAK)
		b._beam(Vector3(s*(half-.1),height-.13,FRONT+.08),Vector3(s*(half-.73),height-.91,FRONT+.08),.15,OAK)
		b._beam(Vector3(0,peak-.22,FRONT+.11),Vector3(half*s*.48,height+.25,FRONT+.11),.14,OAK)

static func _dormers(b,x:float,height:float,w:float,roof:Color):
	# Pitched dormers overlooking the cart lanes on either side.
	for s in [-1,1]:
		b._space(x+s*(w*.5-.56),MID+.16,s*PI*.5,height+.12)
		b._b(0,.59,-.42,1.72,1.25,1.45,BONE)
		b._roof(Y*1.24-Z*.42,1.72,1.55,1.1,roof)
		b._b(0,.70,.32,1.2,.92,.11,IRON)
		b._b(0,.70,.41,.068,.95,.055,PINE)
		b._b(0,.70,.41,1.25,.078,.049,PINE)
		b._b(0,.22,.35,1.41,.10,.26,OAK)
	b._space(x,MID)

static func _office(b):
	const A=-141.08
	_shell(b,A,7.63,2,BLUE,BONE)
	_dormers(b,A,6.50,7.63,SLATE)
	for s in [-1,1]:
		_pane(b,2.38*s,1.54,1.11,BLUE)
		_pane(b,2.38*s,4.92,1.18,BLUE)
		b._b(s*1.18,3.22,FRONT+.08,.16,6.4,.15,OAK)
		b._lantern(Vector3(s*1.18,2.21,FRONT+.42))
	_door(b,0,1.64,2.68,OXIDE)
	_sign(b,A,3.18,3.76,"Hafenkontor")
	_pane(b,0,4.92,1.01,OXIDE)
	for q in [-1,1]:b._banner(Vector3(q*3.43,5.71,FRONT+.48),.54,2.20,BLUE)
	# A harbour clock with long and short hands above the central bay.
	var p=Vector3(0,7.94,FRONT+.29)
	b._tube(p-Z*.22,p,1.,1.,IRON,20)
	b._tube(p,p+Z*.046,.87,.87,BONE,20)
	b._ring(p+Z*.058,X*.92,Y*.92,.082,BRASS,20)
	for i in 12:
		var u=Y.rotated(Z,i*TAU/12.)
		b._beam(p+.68*u+Z*.085,p+.81*u+Z*.085,.054,COAL)
	b._beam(p+Z*.1,p+Z*.1+Y*.64+X*.20,.066,COAL)
	b._beam(p+Z*.1,p+Z*.1+Y*.17-X*.43,.097,COAL)
	b._b(1.26,9.24,-1.7,.76,2.91,.73,OXIDE)
	for y in [10.47,10.69]:b._b(1.26,y,-1.7,.95,.14,.91,OAK)
	b._done("Westkai · Hafenkontor")

static func _chest(b,p:Vector3,s:float):
	b._box(p,Vector3.ONE*s,PINE)
	for side in [-1,1]:
		b._box(p+X*(s*.45*side),Vector3(.085,s+.05,s+.05),RAIL)
		b._box(p+Y*(s*.45*side),Vector3(s+.03,.09,s+.052),RAIL)
	b._beam(p+Vector3(-.4,-.4,.54)*s,p+Vector3(.4,.4,.54)*s,.079,OAK)
	b._box(p+Z*(.56*s),Vector3(.21,.14,.018),BONE)

static func _cask(b,p:Vector3):
	b._tube(p,p+.47*Y,.335,.39,PINE,10)
	b._tube(p+.47*Y,p+.94*Y,.39,.335,PINE,10)
	for h in [.11,.43,.85]:
		var r=.399 if h==.43 else .363
		b._ring(p+Y*h,X*r,Z*r,.048,IRON,10)

static func _store(b):
	const A=-132.41
	_shell(b,A,6.62,3,OXIDE,Color("d5bd98"))
	_dormers(b,A,9.75,6.62,OXIDE)
	_door(b,0.,2.8,2.71,BLUE)
	_sign(b,A,3.22,3.43,"Speicher")
	for s in [-1,1]:
		b._b(s*1.56,4.9,FRONT+.067,.182,9.71,.19,OAK)
		for i in 3:_pane(b,s*2.35,1.63+i*3.25,.68,OXIDE)
		for i in range(1,3):
			b._b(s*.71,1.58+i*3.25,FRONT+.125,1.36,2.82,.14,RAIL)
			for y in [.51,2.53]:b._b(s*.71,i*3.25+y,FRONT+.22,1.36,.116,.08,OAK)
			b._beam(Vector3(.11*s,3.25*i+.51,FRONT+.22),Vector3(1.3*s,3.25*i+2.53,FRONT+.22),.10,OAK)
	# Loading block with twin sheaves and hanging cargo hook.
	b._b(0,10.92,FRONT+.32,.31,.31,1.39,OAK)
	b._beam(Vector3(0,9.83,FRONT),Vector3(0,10.89,FRONT+.75),.19,OAK)
	var top=Vector3(0,10.77,FRONT+.91)
	b._tube(top-X*.22,top+X*.22,.24,.24,IRON,10)
	for s in [-1,1]:b._beam(top+X*s*.096,top+X*s*.096-Y*4.4,.034,BRASS)
	b._ring(top-Y*4.49,X*.144,Y*.144,.06,IRON,10)
	b._done("Westkai · Speicher")

static func _cart(b):
	b._space(-125.18,-4.75)
	b._block(0,-.55,2.57,5.6)
	for s in [-1,1]:
		b._b(.73*s,.75,0,.175,.21,3.60,OAK)
		b._beam(Vector3(.73*s,.75,-1.77),Vector3(.51*s,.4,-3.32),.136,OAK)
		b._b(.49*s,.45,-3.11,.16,.105,.23,IRON)
		b._tube(Vector3(-1.22,.568,s*1.15),Vector3(1.22,.568,s*1.15),.102,.102,IRON)
		for side in [-1,1]:
			var hub=Vector3(side*1.08,.568,s*1.15)
			var u=X*side
			b._ring(hub,Z*.517,Y*.517,.101,OAK,16)
			b._ring(hub,Z*.557,Y*.557,.056,IRON,16)
			for i in 5:
				var spoke=Y.rotated(X,i*PI/5.)*.50
				b._beam(hub+spoke,hub-spoke,.057,PINE)
			b._tube(hub,hub+u*.181,.159,.119,BRASS)
			b._b(.936*side,1.24,s*1.61,.12,1.08,.12,IRON)
		for j in 3:
			b._b(.904*s,1.06+j*.208,0,.08,.185,3.46,b._tone(RAIL,.15))
			b._b(0,1.06+j*.208,s*1.715,1.73,.186,.078,b._tone(RAIL,.15))
	b._b(0,.87,0,1.91,.189,3.54,PINE)
	b._b(0,1.69,-1.48,1.92,.17,.55,OAK)
	b._lantern(Vector3(1.,1.43,-1.97))
	for i in 2:
		_chest(b,Vector3((i-.5)*.81,1.35,1.19),.708)
		_cask(b,Vector3((i-.5)*.807,.98,.17))
	# Tarpaulin, bands, and two rolls of dyed cloth.
	b._b(0,1.42,-.57,1.46,.84,.59,BLUE)
	for i in 2:
		var end=Vector3(-.68,1.99+i*.219,-.55)
		b._tube(end,end+1.36*X,.121,.121,OXIDE if i==0 else HONEY)
	for s in [-1,1]:b._b(.481*s,2.044,-.55,.064,.60,.28,OAK)
	b._space(-107.286,-3.04)
	b._block(0.,-.38,1.42,2.34)
	_chest(b,Y*.36-X*.328,.71)
	_chest(b,Y*1.109-X*.328,.68)
	_cask(b,X*.37-Z*.78)
	b._done("Westkai · Gespannwagen und Stückgut")

static func _iron_wheel(b):
	var hub=Vector3(0,5.91,FRONT+.51)
	# The outward kink in the top-right spoke is the sign from chapter 245.
	b._tube(hub-Z*.26,hub-Z*.19,1.14,1.14,LIMESTONE,24)
	b._ring(hub,X*1.10,Y*1.10,.137,COAL,28)
	b._ring(hub+Z*.057,X*1.153,Y*1.153,.033,BRASS,28)
	for i in 12:
		var step=Y.rotated(Z,-i*TAU/12.)
		var p=hub+step*1.10
		if i==2:
			var bend=hub+step*.60+Y*.242-X*.113
			b._beam(hub,bend,.096,IRON)
			b._beam(bend,p,.096,IRON)
			b._tube(bend,bend+Z*.075,.086,.057,BRASS)
		else:b._beam(hub,p,.079,IRON)
		b._tube(p+Z*.052,p+Z*.108,.053,.041,BRASS,6)
	b._tube(hub-Z*.37,hub+Z*.13,.243,.243,COAL,12)
	b._tube(hub+Z*.13,hub+Z*.2,.184,.131,BRASS,8)

static func _arch(b):
	for s in [-1,1]:
		var x=WHEEL_X+4.46*s
		_shell(b,x,3.83,2,SLATE,Color("dca46a"))
		_door(b,0,1.48,2.50,RAIL)
		_pane(b,0,4.92,1.41,OXIDE)
		b._lantern(Vector3(-1.37*s,2.46,FRONT+.38))
		b._banner(Vector3(1.34*s,5.88,FRONT+.34),.66,2.64,BLUE)
		b._b(0.,7.14,FRONT+.118,.51,.55,.13,IRON)
	b._space(WHEEL_X,MID)
	# Gate bridge between the two wings. X ±2.4 remains open below the lintel.
	b._b(0,5.49,1.11,5.07,3.22,4.88,BONE)
	for side in [-1,1]:
		var x=2.432*side
		b._b(x,3.51,FRONT,.245,6.99,.362,OAK)
		b._b(x,.5,FRONT,.39,1.,.51,LIMESTONE)
		b._block(x,FRONT,.418,.55)
		b._beam(Vector3(x,2.84,FRONT+.07),Vector3(x-side*.89,3.86,FRONT+.07),.218,OAK)
		b._b(x,5.24,FRONT+.08,.27,3.48,.24,RAIL)
		b._b(x,5.01,-1.34,.235,2.28,.22,OAK)
		b._beam(Vector3(x,6.93,FRONT+.15),Vector3(.74*side,4.04,FRONT+.15),.17,OAK)
		b._b(1.98*side,5.51,FRONT+.06,.127,3.08,.14,RAIL)
	for h in [3.91,7.10]:
		b._b(0,h,1.11,5.36,.23,5.17,OAK)
		b._b(0,h+.153,1.11,5.28,.069,5.10,BRASS)
	b._roof(Vector3(0,7.22,1.11),5.08,4.87,2.88,OXIDE)
	b._tube(Vector3(0,9.91,1.35),Vector3(0,11.86,1.35),.062,.044,OAK)
	b._box(Vector3(.71,11.42,1.35),Vector3(1.40,.61,.038),BLUE)
	b._box(Vector3(1.135,11.42,1.35),Vector3(.094,.62,.055),BRASS)
	b._tube(Vector3(0,11.87,1.35),Vector3(0,12.15,1.35),.106,.013,BRASS)
	b._lantern(Vector3(0,3.53,.81))
	b._lantern(Vector3(0,3.53,2.79))
	_sign(b,WHEEL_X,4.24,4.90,"Fuhrhof am eisernen Rad")
	_iron_wheel(b)
	b._done("Westkai · Das eiserne Rad")
