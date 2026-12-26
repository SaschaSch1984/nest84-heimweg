extends "res://moped_model.gd"
## Reuse the vertex-colour primitive builder. One static draw surface per site,
## cached by silhouette, no imported textures, physics objects or extra lights.
const STONE=Color("72695e")
const HEMP=Color("d8b27b")
const BURNT=Color("463128")

func _pole(a,h):
	rod(a-.65*Y,a+h*Y,.14,WOOD,7,.11)
	rod(a+h*Y,a+(h+.28)*Y,.11,HEMP,7,.008)
	for offset in [.18,.27]:rod(a+(h-offset)*Y,a+(h-offset+.055)*Y,.125,BURNT,7)

func _awning(pos,c):
	var l=pos-X*1.72
	var r=pos+X*1.72
	for d in [-1,1]:
		var apex=pos+Z*d*1.28+Y*2.17
		rod(apex-Y*2.55,apex+Y*.23,.085,WOOD,6)
		for edge in [l,r]:
			var end=edge+Z*d*1.28
			rod(apex,end,.04,HEMP,5)
			rod(end-.25*Y,end+.45*Y,.08,WOOD,6)
			var flap=end.lerp(pos+Z*d*1.28,.68 if d==1 else 1.)
			_tri(end-Y*.34,flap-Y*.34,apex,c.darkened(.22),pos+Y)
	for edge in [l,r]:
		var p=edge-1.28*Z
		var q=edge+1.28*Z
		var u=pos+2.17*Y
		quad(p-Y*.29,q-Y*.29,u+1.3*Z,u-1.3*Z,c,pos+Y)
	rod(pos+2.17*Y-1.51*Z,pos+2.17*Y+1.51*Z,.09,BURNT)

func _rampart(a,b):
	var count=ceili(a.distance_to(b)/.29)
	for i in count:
		var p=a.lerp(b,float(i)/float(count))
		var h=2.1+.08*sin(i*1.2)
		rod(p-Y*.7,p+h*Y,.17,WOOD.lightened(.035*(i%3)),6,.14)
		rod(p+h*Y,p+(h+.35)*Y,.14,HEMP,6,.01)
	for offset in [.65,1.63]:beam(a+Y*offset,b+Y*offset,.32,BURNT)

func _banner(p,c):
	_pole(p,4.35)
	var a=p+Y*3.89
	beam(a-X*.19,a+X*1.65,.085,BURNT)
	var b=a+X*.21
	var f=a+X*1.47
	var m=a+X*.84
	quad(b,f,f-Y*1.45,b-Y*1.45,c,a-Z)
	_tri(b-Y*1.45,f-Y*1.45,m-Y*1.87,c,a-Z)
	for i in [-1,1]:
		var o=m-Y*.84+Z*.018*i
		quad(o+Y*.56,o-X*.4,o-Y*.56,o+X*.4,HEMP,a-Z*i)
		quad(o+Y*.41+Z*.008*i,o-X*.26+Z*.008*i,o-Y*.41+Z*.008*i,o+X*.26+Z*.008*i,c,a-Z*i)
		rod(o,o+Z*.06*i,.09,GOLD)

func _watch(p,c):
	for i in [-1,1]:
		for j in [-1,1]:
			var foot=p+X*i*1.13+Z*j*1.13
			_pole(foot,4.35)
			beam(foot+Y*.12,foot-X*i*2.26+Y*2.85,.13,WOOD)
			beam(foot+Y*3.93,foot-Z*j*2.26+Y*3.93,.11,WOOD)
			beam(foot+Y*3.93,foot-X*i*2.26+Y*3.93,.11,WOOD)
			_tri(p+Y*4.29+X*i*1.56+Z*j*1.56,p+Y*4.29+X*j*1.56-Z*i*1.56,p+Y*5.79,c,p)
			rod(p+Y*4.29+X*i*1.56+Z*j*1.56,p+Y*5.79,.055,HEMP,5)
	box(p+Y*2.8,2.95,.28,2.95,BURNT)
	rod(p+Y*5.65,p+Y*6.02,.08,GOLD)
	for i in 7:beam(p+Z*1.14-X*.61+Y*.39*i,p+Z*1.14+X*.61+Y*.39*i,.09,HEMP)

func _firepit(p,alive):
	for j in 10:
		var o=p+X.rotated(Y,TAU*j/10.)*.83
		box(o,.48,.56,.4,STONE.lightened((j%3)*.07),Basis(Y,-TAU*j/10.))
	for i in 4:
		var v=X.rotated(Y,PI*i*.25)
		rod(p+v*.74+Y*(.08*i),p-v*.74+Y*(.08*i),.08,BURNT)
	if alive:
		for i in 6:
			var v=X.rotated(Y,TAU*i/6.)
			rod(p+v*.38+Y*.24,p+v*.19+Y*(.84+.18*(i%3)),.19,AMBER if i%2==0 else GOLD,5,.008)
		for i in [-1,1]:rod(p+X*i-Y*.42,p+X*i+Y*1.57,.065,BURNT)
		rod(p-X*1.11+Y*1.44,p+X*1.11+Y*1.44,.05,HEMP)
		rod(p+Y*.94,p+Y*1.25,.25,BLACK,10,.39)

func _chest(p):
	box(p,.93,.67,.68,WOOD)
	for level in [-.29,0.,.29]:
		box(p+Y*level,.96,.046,.74,BURNT)
	for side in [-1,1]:
		box(p+X*side*.27,.078,.72,.72,ALLOY)
		for y in [-.24,.24]:
			var pin=p+X*side*.27+Y*y+Z*.36
			rod(pin,pin+Z*.024,.022,HEMP,6)
	box(p+Z*.38,.15,.22,.07,GOLD)
	box(p+Z*.42,.042,.09,.03,BLACK)

func _barricade(side,c):
	for edge in [1.32,4.18]:_pole(Vector3(side*edge,0,3.54),1.53)
	var center=Vector3(side*2.75,0,3.68)
	for k in 6:
		var st=center+X*(k-2.5)*.49
		var point=st+Y*(1.12+.09*sin(k*2))+Z*.34
		rod(st-Y*.4-Z*.42,point,.104,WOOD,6,.086)
		rod(point,point+Y*.25+Z*.14,.086,HEMP,6,.005)
	for level in [.59,1.08]:
		box(center+Y*level,3.10,.19,.15,BURNT)
		for offset in [-1.4,1.4,-.54,.54]:
			var pin=center+X*offset+Y*level+Z*.07
			rod(pin,pin+Z*.05,.046,ALLOY,6)
	# Paint the colours of the current occupants on a battered heater shield.
	var o=center+Z*.44+Y*.94
	var a=o-X*.41+Y*.44
	var b=o+X*.41+Y*.44
	var u=a-Y*.58
	var v=b-Y*.58
	var f=o-Y*.56
	quad(a,b,v,u,c,o-Z)
	_tri(u,v,f,c,o-Z)
	for seg in [[a,b],[a,u],[b,v],[u,f],[f,v]]:
		rod(seg[0],seg[1],.035,BURNT,6)
	quad(o+Y*.34+Z*.01,o-X*.22+Z*.01,o-Y*.31+Z*.01,o+X*.22+Z*.01,HEMP,o-Z)
	rod(o,o+Z*.105,.101,ALLOY,8,.069)
	rod(o+Z*.105,o+Z*.123,.052,GOLD,8)

func build(sig,owner,power,road,wolves):
	var tag="frontier."+sig
	if not cache.has(tag):
		var c={"Banditen":Color("982f2b"),"Goblins":Color("55653a"),"Sippe":Color("6c4769"),"Schleime":TARP}[owner]
		# Traces of a collapsed stone croft remain throughout every occupation.
		for k in 3:
			for j in range(6-k):
				box(Vector3(-3.9+.9*j+.25*k,.37*k-.09,-3.39),.87,.48,.72,STONE.lightened(.06*((k+j)%3)))
			for j in range(4-k):
				box(Vector3(-3.9,.37*k-.09,-2.61+.84*j+.3*k),.72,.48,.8,STONE.darkened(.06*((k+j)%3)))
		_firepit(Vector3(2.45,0,1.35),power>0)
		if power>0:_banner(Vector3(-3.48,0,2.07),c)
		if power>1:
			_awning(Vector3(-1.26,0,-1.62),c)
			_chest(Vector3(-2.51,.32,.4))
		if power>=3:
			_awning(Vector3(2.75,0,-1.84),HEMP)
			_rampart(Vector3(-4.3,0,-4),Vector3(-4.3,0,1.6))
			_rampart(Vector3(4.44,0,-4),Vector3(4.44,0,1.6))
		if power>=4:
			_rampart(Vector3(-4.3,0,-4),Vector3(4.44,0,-4))
			_watch(Vector3(-3.21,0,-3.24),c)
		if road:
			for i in [-1,1]:_barricade(i,c)
		if wolves:
			for j in 4:
				var p=Vector3(-2.87+.42*j,.13,.8+.64*sin(j))
				var q=p+X*.31+Z*.42
				rod(p,q,.055,WHITE,6)
				for end in [p,q]:rod(end-X*.09,end+X*.09,.085,HEMP,6)
		done(tag)
	var instance=_mesh(tag,O)
	instance.visibility_range_end=90.
	instance.visibility_range_end_margin=5.
