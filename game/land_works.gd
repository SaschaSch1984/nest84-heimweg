extends RefCounted

## Permanent buildings have exactly the same footprint under both art
## profiles. Moving sails, bells and astronomical instruments stay overhead.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const DARK=Color("4a3031")
const WOOD=Color("98603e")
const BLUE=Color("245c77")
const TERRA=Color("b54731")
const INK=Color("344254")
const STONE=Color("a99d89")
const IVORY=Color("f9dea2")
const GOLD=Color("edb451")
const COPPER=Color("ad6746")
const GREEN=Color("218272")
const SKY=Color("84dcea")
const PURPLE=Color("733e78")
const BROWN=Color("b17740")
const SUN=Color("ffb448")
var b
var motion=[]
var trophies={}

func make(land):
	b=land
	b.rng.seed=820866
	_districts()
	for idx in b.CLEARINGS.size():
		var p:Vector2=b.CLEARINGS[idx]
		b._settle(p.x,p.y)
		_plaza([SKY,BLUE,PURPLE,GREEN,IVORY,GOLD,COPPER,TERRA][idx])
		match idx:
			0:_ice_chimes()
			1:_curtain()
			2:_astrolabe()
			3:_pass()
			4:_salt()
			5:_apiary()
			6:_amber()
			7:_kiln()
		b._leave()
	_rest_stops()
	b=null

func animate(t:float):
	for part in motion:
		match part[1]:
			0:part[0].rotation.z=t*part[2]
			1:part[0].rotation.z=sin(t*1.49+part[2])*.27
			2:part[0].rotation.y=t*part[2]
			3:part[0].position.y=part[2]+.055*sin(t*1.58)

func _plaza(accent:Color):
	b._disc(Y*.025,7.15,7.15,STONE,36)
	b._disc(Y*.032,6.83,6.83,IVORY.darkened(.13),36)
	b._disc(Y*.039,6.51,6.51,Color("c2b39e"),36)
	b._ring(Y*.055,X*5.36,Z*5.36,.06,accent,40)
	b._ring(Y*.052,X*2.08,Z*2.08,.06,INK)
	for j in 16:
		var arm:=X.rotated(Y,j*TAU/16.)
		var tangent:=Y.cross(arm)
		b._face(Y*.061+arm*6.,arm*.24,-tangent*.24,accent)
		var long:=arm*(1.9 if j%2==0 else 1.34)
		b._tri(Y*.064,arm*.91-tangent*.28+Y*.064,long+Y*.064,GOLD)
		b._tri(Y*.064,long+Y*.064,arm*.91+tangent*.28+Y*.064,accent)
	b._disc(Y*.07,.7,.7,INK)
	b._disc(Y*.075,.56,.56,GOLD)
	b._done("Windrose",false)

func _street(start:Vector2,end:Vector2,width:float,h:float):
	var a:=Vector3(start.x,0,start.y)
	var v:=Vector3(end.x,0,end.y)-a
	var side:=v.normalized().cross(Y)
	b._face(a+v*.5+Y*h,side*width*.5,v*.5,Color("bea47e"))
	for s:int in [-1,1]:
		var steps:=ceili(v.length()/.83)
		for j in steps:
			var p:=a+v*(j+.5)/steps+side*(width*.5*s)+Y*(h+.012)
			b._face(p,side*.18,v*.482/steps,b._tone(STONE,.105))

func _lamp(x:float,z:float,dir:float,c:Color):
	b._space(x,z,dir)
	b._block(0,0,.39,.39)
	b._tube(Vector3.ZERO,Y*.68,.32,.24,STONE)
	b._tube(Y*.52,Y*4.68,.145,.092,DARK)
	b._tube(Y*4.64,Y*5.22,.19,0,GOLD)
	b._beam(Y*4.48-X*.25,Y*4.48+X*1.76,.126,WOOD)
	b._beam(Y*3.55,Y*4.48+X*.69,.113,WOOD)
	b._banner(Vector3(.81,4.39,0),.85,1.98,c)
	b._lantern(Vector3(1.59,4.05,0))
	b._lantern(Vector3(0,2.4,.28))

func _streamers(a:Vector3,v:Vector3,c:Color):
	var p:=a
	for i in range(1,21):
		var q:=a.lerp(v,i*.05)-Y*sin(PI*i*.05)*1.45
		b._beam(p,q,.038,DARK)
		var shade:Color=[c,IVORY,GOLD,c,TERRA][i%5]
		var tip:=(p+q)*.5-Y*.81+Z*(sin(i*.7)*.21)
		b._tri(p,q,tip,shade)
		b._tri(q,p,tip,shade)
		if i%6==2:b._lantern(tip-Y*.31)
		p=q

func _districts():
	b._space()
	_street(Vector2(-35,13),Vector2(-80,13),3.7,.009)
	_street(Vector2(45,12),Vector2(80,8),4.3,.011)
	_street(Vector2(-26,39),Vector2(-80,39),3.4,.010)
	_street(Vector2(-57,39),Vector2(-57,53),3.6,.015)
	for x in [-80,80]:
		_street(Vector2(x,-28),Vector2(x,18),4.95,.017)
		_street(Vector2(x,26),Vector2(x,41),4.95,.018)
	b._done("Kaistraßen",false)
	# Four active district centres. Two decorative trophies grow out of
	# each trade route recovered by the player. They do not block access.
	var ids=["westkai","ostmarkt","nordtor","garten"]
	for idx in ids.size():
		var pos:Vector2=[Vector2(-80,7),Vector2(80,7),Vector2(0,-68),Vector2(-57,52)][idx]
		var shade:Color=[BLUE,PURPLE,TERRA,GREEN][idx]
		b._settle(pos.x,pos.y)
		_plaza(shade)
		for s:int in [-1,1]:
			b._space(s*6.66,-4.55)
			b._block(0,0,.42,.42)
			b._tube(Vector3.ZERO,Y*6.35,.17,.1,DARK)
			b._tube(Y*6.35,Y*6.9,.26,0,GOLD)
			b._lantern(Y*3.03+Z*.19)
			b._done("Festmast")
			b._space(s*6.66,-4.55)
			b._banner(X*s*.97+Y*6.08,1.84,3.54,shade)
			b._done("Zunftwappen")
			var item=b.get_child(-1)
			item.visible=false
			trophies[[["salt","kiln"],["wind","amber"],["carillon","veil"],["honey","lens"]][idx][0 if s<0 else 1]]=item
		b._space()
		_streamers(Vector3(-6.66,6.32,-4.55),Vector3(6.66,6.32,-4.55),shade)
		b._done("Festgirlande")
		b._leave()
	# The former ruined arch remains visible from the southern bridge.
	# Its northern sightline now leads to a defended processional road.
	for s:int in [-1,1]:
		b._tower(s*8.6,-77.,15.4,6.6,BLUE)
		b._house(s*18.,-72.,10.,8.,3,TERRA if s<0 else GREEN,PI*.5 if s<0 else -PI*.5)
		b._house(s*13.7,-60.,8.,7.,2,BLUE if s<0 else TERRA,-s*PI*.5)
		b._space(s*8.6,-77.)
		b._banner(Vector3(0,13.4,3.55),2.8,5.1,TERRA)
		b._lantern(Vector3(-3.55*s,3.5,2.52))
		b._done("Torwache")
	b._space(0,-77.)
	b._b(0,10.38,0,11.1,2.04,4.9,STONE)
	b._b(0,9.42,0,11.4,.33,5.13,DARK)
	b._b(0,11.4,0,11.4,.33,5.13,IVORY)
	for i in range(-4,5):b._b(i*1.24,12.07,0,.84,1.04,4.82,STONE)
	for j in 12:
		var v:=X.rotated(Z,j*PI/12.)
		var u:=X.rotated(Z,(j+1)*PI/12.)
		for s:int in [-1,1]:
			var p:=Y*4.38+Z*2.4*s
			b._beam(p+v*5.27,p+u*5.27,.64,IVORY if j%2 else STONE)
	b._ring(Y*10.67+Z*2.61,X*1.04,Y*1.04,.18,GOLD)
	b._done("Nordtor")
	for s:int in [-1,1]:
		b._house(s*92.,5.,9.2,8.,3,TERRA,-s*PI*.5)
		b._house(s*91.,-7.,11.,8.,2,BLUE,-s*PI*.5)
		b._house(s*69.,-10.5,9.,8.,2,BLUE if s>0 else TERRA,s*PI*.5)
		b._house(s*61.,-16.5,7.,7.,3,GREEN)
		b._tower(s*94.,-21.,11.,5.,GREEN)
		b._house(s*91.,32.,8.,6.,2,GREEN,PI)
		_lamp(s*83.7,15.,0. if s<0 else PI,BLUE)
		_lamp(s*76.3,29.,PI if s<0 else 0.,BLUE)
		_lamp(s*75.7,-11.,PI if s<0 else 0.,GREEN)
		b._done("Hafenlaternen")
	_quay()
	_textiles()
	_garden()

func _quay():
	# Cranes with suspended cargo, capstans and ropes straddle a flat quay.
	for x in [-93.,-69.]:
		b._space(x,16.)
		b._block(0,0,2.2,2.2)
		b._b(0,.39,0,2.65,.78,2.65,STONE)
		b._b(0,4.02,0,.48,7.87,.48,DARK)
		b._beam(Y*4.9-Z*2.4,Y*7.26+Z*5.6,.41,WOOD)
		b._beam(Y*2.3,Y*6.6+Z*3.51,.34,WOOD)
		b._beam(Y*7.9,Y*7.26+Z*5.6,.055,INK)
		b._beam(Y*7.9,Y*4.9-Z*2.4,.055,INK)
		b._tube(Y*7.8,Y*8.29,.34,.07,GOLD)
		b._ring(Y*2.1+X*.38,Y*1.03,Z*1.03,.22,WOOD)
		for j in 4:
			var r:=Y.rotated(X,j*PI/4.)
			b._beam(Y*2.1+X*.38+r,Y*2.1+X*.38-r,.098,DARK)
		b._beam(Y*7.26+Z*5.6,Y*3.9+Z*5.6,.06,DARK)
		for s:int in [-1,1]:
			b._beam(Y*3.9+Z*5.6,Vector3(s*.64,2.83,5.6),.065,WOOD)
			b._b(s*.46,2.29,5.6,.15,1.28,1.41,DARK)
		b._b(0,2.29,5.6,1.33,1.21,1.37,WOOD)
		b._done("Lastenkran")
		b._space(x,22.)
		for i in 12:b._b(i*.77-4.24,-.58,0,.76,.44,2.59,b._tone(WOOD,.08))
		for s:int in [-1,1]:
			b._b(0,-.08,s*1.33,9.38,.88,.17,DARK)
			b._b(0,.37,s*1.33,9.5,.12,.17,GOLD)
			b._b(s*4.64,-.08,0,.16,.89,2.75,DARK)
		for i in 5:
			var p:=X*(i*.82-2.85)-Y*.33
			b._tube(p,p+Y*1.08,.42,.39,WOOD)
			for h in [.18,.87]:b._tube(p+Y*h,p+Y*(h+.096),.44,.44,INK)
		b._done("Lastkahn")
		motion.append([b.get_child(-1),3,0.])

func _textiles():
	for j in 3:
		var c:Color=[PURPLE,GREEN,TERRA][j]
		b._booth(59.+j*5.7,5.1,c,0)
		b._space(59.+j*5.7,5.1)
		for k in 6:
			var p:=X*(k*.55-1.42)+Y*1.31
			var dye:Color=[c,IVORY,GREEN,GOLD][k%4]
			b._tube(p-Z*.6,p+Z*.68,.205,.205,dye)
			b._tube(p+Z*.69,p+Z*.73,.126,.126,WOOD)
		b._done("Seide")
	for s:int in [-1,1]:
		b._space(80+s*6.5,-11.)
		b._block(0,0,1.18,5.72)
		b._b(0,.41,0,1.18,.82,5.72,WOOD)
		for k in 8:
			var dye:Color=[TERRA,IVORY,GREEN,GOLD,PURPLE,BLUE][k%6]
			var p:=Z*(k*.68-2.34)
			b._tube(p-.45*X+Y*1.08,p+.45*X+Y*1.08,.32,.32,dye,12)
		b._done("Stoffballen")
	for j in 3:
		b._space()
		_streamers(Vector3(85.,5.8,-7.+j*3.8),Vector3(74.,5.75,-7.+j*3.8),PURPLE if j%2 else GREEN)
		b._done("Bänder")

func _garden():
	b._house(-69.,57.,10.,7.,2,GREEN,PI*.5)
	b._house(-46.,49.,8.,7.,1,TERRA,-PI*.5)
	b._house(-70.,32.,9.,6.,2,TERRA)
	for i in 3:
		b._space(-67.-i*3.5,43.7)
		b._block(0,0,2.41,4.55)
		b._b(0,.22,0,2.41,.44,4.55,WOOD)
		b._b(0,.48,0,2.22,.11,4.33,DARK)
		for j in 6:
			for k in 3:
				var p:=Vector3((k-1)*.66,.61,(j-2.5)*.67)
				b._blob(p,Vector3(.34,.32,.33),b._tone(Color("4a8041"),.19),5)
				b._blob(p+Y*.264,Vector3(.17,.18,.17),[PURPLE,IVORY,TERRA][i],4)
	b._done("Kräuterbeete")
	for x in [-81.,-76.,-71.,-66.]:
		b._tree(x,60.,6.1,false,true)
		b._block(0,0,.67,.67)
	b._done("Obstbäume")

## Each destination has a recognisable silhouette on approach, a plaza,
## a sheltered workshop and a local material echoed by its trade story.
func _moving_piece(offset:Vector3):
	var anchor:Vector3=b.origin+offset
	b.origin=Vector3.ZERO
	b.orient=Basis.IDENTITY
	return anchor

func _finish_moving(label:String,at:Vector3,how:int,speed:float):
	b._done(label)
	var part=b.get_child(-1)
	part.position=at
	motion.append([part,how,speed])

func _ice_chimes():
	b._house(-15.,-3.,8.,8.,2,BLUE,PI*.5)
	for i in 5:
		var x:=(i-2)*5.35
		var h:=12.5-absf(i-2)*1.59
		var pos:=Vector3(x,0,-12.)
		for s:int in [-1,1]:
			var p:=pos+X*(2.43*s)
			b._block(p.x,p.z,.8,1.42)
			b._box(p+Y*h*.5,Vector3(.44,h,1.08),STONE)
			b._crystal(p+Y*(h-.17),2.+h*.11,SKY)
			b._box(p+Y*.42,Vector3(.76,.84,1.44),IVORY)
		b._box(pos+Y*h,Vector3(5.81,.59,1.31),BLUE)
		b._box(pos+Y*(h+.33),Vector3(5.95,.15,1.33),IVORY)
		b._done("Glockenstuhl")
		var at:Vector3=_moving_piece(pos+Y*(h-.22))
		var size:=.77+.1*i
		b._tube(Vector3.ZERO,-Y*size,.25,.25,INK)
		b._tube(-Y*size,-Y*size*3.1,.68*size,1.24*size,COPPER,18)
		b._tube(-Y*size*3.08,-Y*size*3.41,1.24*size,1.59*size,GOLD,18)
		b._tube(-Y*size*3.42,-Y*size*3.47,1.36*size,1.36*size,DARK,18)
		b._blob(-Y*size*3.58,Vector3.ONE*.32*size,INK)
		_finish_moving("Eisglocke",at,1,i*.81)
	for s:int in [-1,1]:
		for i in 7:
			var p:=Vector3(s*(10.+i*1.07),0.,6.+i*2.35)
			b._crystal(p,b._r(2.,6.5),SKY)
			b._block(p.x,p.z,1.7,1.7)
	b._done("Gletschersplitter")

func _curtain():
	b._tower(14.,11.,14.,5.,BLUE)
	for s:int in [-1,1]:
		var p:=Vector3(s*9.3,0,-14.)
		b._block(p.x,p.z,4.,4.)
		b._tube(p,p+Y*22.,2.3,.77,INK,7)
		for h in [1.2,2.,18.,20.,21.9]:
			b._tube(p+Y*h,p+Y*(h+.39),2.52-h*.063,2.52-h*.063,GOLD)
		b._crystal(p+Y*22.,4.7,SKY)
		b._beam(p+Y*18.,Y*24.-Z*14.,1.43,STONE)
		b._banner(p+Z*2.+Y*16.,2.89,8.,BLUE)
	b._beam(Vector3(-9.3,18.,-14.),Vector3(9.3,18.,-14.),.52,GOLD)
	for i in range(-10,11):
		var h:=6.34+2.49*sin(i*.5)
		b._banner(Vector3(i*.681,17.92,-14.),.68,h,GREEN if i%2 else BLUE)
	b._done("Schleierwarte")
	var at:Vector3=_moving_piece(Vector3(0,8.52,-14.))
	for k in 3:
		var axis:=X.rotated(Y,PI*k/3.)
		b._ring(Vector3.ZERO,axis*3.04,Y*3.04,.142,GOLD)
	b._blob(Vector3.ZERO,Vector3(1.47,2.44,1.47),SKY,9)
	_finish_moving("Schleierauge",at,2,.48)

func _astrolabe():
	b._house(15.,10.,11.,9.,2,PURPLE,-PI*.5)
	var p:=Vector3(0.,0.,-13.)
	b._block(p.x,p.z,9.3,9.3)
	b._tube(p,p+Y*.85,5.4,5.3,INK,16)
	b._tube(p+Y*.86,p+Y*1.14,5.2,5.2,GOLD,16)
	b._tube(p+Y*1.14,p+Y*4.4,4.52,2.25,STONE,16)
	b._tube(p+Y*4.4,p+Y*4.88,2.38,2.38,GOLD,16)
	for s:int in [-1,1]:
		b._beam(p+X*3.3*s+Y,p+X*6.66*s+Y*10.,.79,INK)
		b._blob(p+X*6.66*s+Y*10.,Vector3.ONE*.82,GOLD)
	b._done("Sternwarte")
	for i in 3:
		var radius:=6.45-i*1.26
		var at:Vector3=_moving_piece(p+Y*10.)
		var axis:=Y.rotated(X,.22+i*.68)
		b._ring(Vector3.ZERO,X*radius,axis*radius,.24,GOLD if i!=1 else COPPER,44)
		for k in 12:
			var dir:=X*cos(k*TAU/12.)+axis*sin(k*TAU/12.)
			b._blob(dir*radius,Vector3.ONE*(.45 if k%3==0 else .22),IVORY,5)
		if i==2:b._blob(Vector3.ZERO,Vector3(2.07,2.07,2.07),SKY,15)
		_finish_moving("Sternenlinse",at,2,[.23,-.33,.79][i])

func _windmill(x:float,z:float,r:float,h:float,cloth:Color):
	var p:=Vector3(x,0.,z)
	b._block(x,z,r*1.16,r*1.16)
	b._tube(p,p+Y*h,r*.63,r*.38,IVORY,12)
	for k in 4:
		var d:=r*(.64-.065*k)
		b._tube(p+Y*h*k*.25,p+Y*(h*k*.25+.29),d,d,DARK,12)
	b._tube(p+Y*h,p+Y*(h+.92*r),.64*r,0.,cloth,12)
	b._tube(p+Y*.81*h,p+Y*.81*h+Z*.74*r,.38,.38,DARK)
	b._box(p+Y*1.37+Z*.61*r,Vector3(1.73,2.74,.34),DARK)
	b._done("Mühlenturm")
	var at:Vector3=_moving_piece(p+Y*h*.81+Z*r*.77)
	for j in 4:
		var axis:=X.rotated(Z,j*PI*.5)
		var u:=Z.cross(axis)
		b._beam(Vector3.ZERO,axis*r,.24,WOOD)
		b._box(axis*r*.64+u*r*.091,Vector3(r*.68,.184*r,.097),IVORY,Basis(Z,j*PI*.5))
		for q in 7:
			var end:=axis*r*(.31+q*.111)
			b._beam(end+Z*.102,end+u*r*.186+Z*.102,.083,cloth)
	b._tube(-Z*.24,Z*.35,.49,.42,GOLD)
	_finish_moving("Segelrad",at,0,3.8/r)

func _pass():
	_windmill(-12.,-13.,8.7,13.4,GREEN)
	_windmill(17.,8.,5.4,9.,BLUE)
	b._house(12.,-18.,9.,8.,1,TERRA)
	for i in 6:
		b._space(-22.+i*3.,9.)
		b._block(0.,0.,.42,.42)
		var h:=4.6+sin(i*.79)
		b._tube(Vector3.ZERO,Y*h,.144,.082,WOOD)
		b._banner(X+Y*h,1.92,1.55,GREEN if i%2 else GOLD)
	b._done("Windfahnen")

func _salt():
	b._house(-13.,-11.,12.,8.,2,BLUE)
	b._tower(16.,-15.,11.,4.5,STONE)
	for i in 3:
		var p:=Vector3(11.+i*2.7,0.,7.+i*1.88)
		b._block(p.x,p.z,3.51,3.51)
		b._tube(p,p+Y*(3.47-i*.77),2.54,.35,Color("f7f1df"),9)
	var p:=Vector3(29.,-.42,5.)
	for i in 15:
		var z:=i*.59-4.1
		var w:=maxf(.61,3.72-z*z*.18)
		b._box(p+Z*z,Vector3(w,.35,.64),WOOD)
		for s:int in [-1,1]:
			b._box(p+Z*z+X*w*.5*s+Y*.35,Vector3(.21,.83,.66),BLUE)
			b._box(p+Z*z+X*w*.5*s+Y*.83,Vector3(.24,.17,.66),GOLD)
	b._tube(p,p+Y*10.,.16,.093,WOOD)
	for s:int in [-1,1]:
		b._tri(p+Y*9.6,p+Y*2.1,p+Y*2.2+Z*3.63*s,IVORY if s<0 else BLUE)
		b._tri(p+Y*9.6,p+Y*2.2+Z*3.63*s,p+Y*2.1,IVORY if s<0 else BLUE)
	b._done("Salzhafen")

func _apiary():
	_windmill(14.,-12.,7.,11.,TERRA)
	b._house(-12.,-13.,9.,8.,2,TERRA)
	for s:int in [-1,1]:
		for i in 4:
			var p:=Vector3(s*(8.4+i*3.25),0.,6.4)
			b._block(p.x,p.z,1.84,1.84)
			b._box(p+Y*.39,Vector3(1.96,.79,1.96),DARK)
			for k in 8:
				var radius:=1.-k*k*.012
				b._tube(p+Y*(.77+k*.21),p+Y*(.98+k*.21),radius,radius-.07,GOLD if k%2 else BROWN,12)
			b._box(p+Y*1.17+Z*.95,Vector3(.62,.27,.12),DARK)
		for k in 110:
			var p:=Vector3(s*b._r(5.,20.),0.,b._r(8.,13.))
			var tip:Vector3=p+Y*b._r(.65,1.47)
			b._tube(p,tip,.042,.032,GREEN,4)
			b._blob(tip,Vector3(.25,.113,.242),GOLD if k%2 else IVORY,5)
	b._done("Korbimkerei")

func _amber():
	var p:=Vector3(-10.,0.,-11.)
	b._block(p.x,p.z,5.84,5.84)
	b._tube(p,p+Y*13.,3.18,1.41,DARK,10)
	for i in 10:
		var d:=X.rotated(Y,i*TAU/10.)
		var top:Vector3=p+Y*b._r(12.,18.)+d*b._r(6.7,10.)
		b._tube(p+Y*6.,top,1.32,.42,WOOD,7)
		b._tube(p+Y*2.21,p+d*4.2,1.23,.26,DARK,7)
		b._blob(top,Vector3(5.34,4.36,5.84),b._tone(TERRA,.27),9)
		b._blob(top+Y*2.9,Vector3(4.64,3.98,5.),b._tone(GOLD,.18),9)
		var bottom:Vector3=top-Y*b._r(6.,9.)
		b._beam(top,bottom,.052,DARK)
		b._blob(bottom,Vector3(.45,.87,.45),SUN,7)
	b._done("Bernsteineiche")
	b._house(11.,8.,7.,6.,2,GREEN,PI)
	for s:int in [-1,1]:
		b._space(s*9.3,0.)
		b._block(0,0,2.68,2.68)
		b._crystal(Vector3.ZERO,4.,GOLD)
	b._done("Baumharz")

func _kiln():
	b._house(8.,-13.,11.,9.,2,TERRA)
	for j in 3:
		var p:=Vector3(-15.+1.9*j,0.,j*7.96-3.)
		var h:=13.35-2.51*j
		b._block(p.x,p.z,5.9,5.9)
		b._tube(p,p+Y*h,3.34,1.63,TERRA,12)
		for k in 7:
			var level:=h*k*.16
			var radius:=3.51-k*.272
			b._tube(p+Y*level,p+Y*(level+.32),radius,radius,INK if k%2 else BROWN,12)
		b._box(p+X*3.02+Y*1.61,Vector3(.67,3.25,3.02),INK)
		b._box(p+X*3.35+Y*1.43,Vector3(.33,2.67,2.41),SUN)
		for k in range(-2,3):b._box(p+X*3.58+Y*1.47+Z*(k*.44),Vector3(.14,2.96,.12),INK)
		b._crystal(p+Y*h,h*.4,SUN)
	b._done("Schmelzöfen")

func _rest_stops():
	# A broken gate silhouettes the guardian at the end of the north road.
	b._settle(0,-115.)
	for s:int in [-1,1]:
		var p:=Vector3(s*6.89,0,-7.)
		var h:=10. if s<0 else 6.
		b._block(p.x,p.z,2.8,2.8)
		for k in int(h):
			b._box(p+Y*(.5+k),Vector3(2.62,.965,2.52),b._tone(INK,.19))
		b._box(p+Y*h,Vector3(3.21,.65,3.22),STONE)
		b._crystal(p+Y*(h+.22),3.24,PURPLE)
		b._beam(p+Y*h,p-X*3.75*s+Y*(h+2.3),1.73,INK)
		b._banner(p+Y*(h-.57)+Z*1.41,1.72,4.88,PURPLE)
		b._crystal(Vector3(s*7.77,0.,6.54),3.87,PURPLE)
		b._block(7.77*s,6.54,2.27,2.27)
	b._done("Gebrochenes Tor")
	b._leave()
	# Landmarks along the long sections make travelling between stops readable.
	for j in 18:
		var trail:Array=b.Routes.TRAILS[j]
		for k in range(1,trail.size()-1):
			var q:Vector2=trail[k]
			if maxf(absf(q.x),absf(q.y))<476. or absf(q.y-22.)<22.:continue
			var lateral:Vector2=(trail[k+1]-trail[k-1]).normalized().orthogonal()
			var point:=q+lateral*(5.2 if k%2 else -5.2)
			# Keep side-road junctions and settlement entrances clear.
			var ix:int=(roundi(.5*point.y)+b.MID)*b.SIDE+roundi(.5*point.x)+b.MID
			if b._roads[ix]>.015:continue
			var near_town=false
			for c:Vector2 in b.CLEARINGS:
				if point.distance_squared_to(c)<35.*35.:near_town=true;break
			if near_town:continue
			b._settle(point.x,point.y)
			var color:Color=[BLUE,GREEN,TERRA,PURPLE][j%4]
			b._tube(-Y*2.,Y*.65,.51,.36,STONE)
			b._tube(Y*.46,Y*4.11,.185,.089,WOOD)
			b._tube(Y*4.08,Y*4.79,.25,0,GOLD)
			b._lantern(Y*3.51+Z*.28)
			b._banner(X*.76+Y*4.08,1.32,2.16,color)
			b._block(0,0,.63,.63)
			b._done("Wegeleuchte")
			b._leave()
