extends "res://interiors.gd"
## Landgut und Taschendimension. Die Möbelpunkte behalten ihre Reihenfolge
## beim Ausbau. Alle Wege und Interaktionspunkte liegen auf derselben Höhe.
var squares:Array[Vector2]=[
	Vector2(-5,-6),Vector2(-2,-6),Vector2(2,-6),Vector2(5,-6),
	Vector2(-5,1),Vector2(-2,1),Vector2(2,1),Vector2(5,1)]
const AETHER=Color("69e5ff")
const VIOLET=Color("a98afe")
const INDIGO=Color("282055")
const ROSE=Color("e94063")
const WHITECAP=Color("f8efdc")
const GRASS=Color("80a742")
var floating:Array[Node3D]=[]
var chicken:Array[Node3D]=[]

func setup(g,id:String)->void:
	_begin_room(id)
	if id=="hof":_farm(clampi(int(g.s.crop),0,3),bool(g.s.animals))
	elif g.domain.estate():_kingdom(g)
	else:_sanctuary(g.s.box_lv>=100)
	var layout:Dictionary=g.s.furniture.get(id,{})
	for i in squares.size():
		var p:=squares[i]
		var item:=int(layout.get(i,layout.get(str(i),0)))
		_place(p.x,p.y,item)
	_finish_room()
	if not floating.is_empty() or not chicken.is_empty():set_process(true)

func _process(delta:float)->void:
	super(delta)
	for i in floating.size():
		var n:Node3D=floating[i]
		n.position.y=n.get_meta("base_y")+.71*sin(elapsed*.44+i*4.77)
		n.rotation.y=elapsed*(.073+.002*i)
	for i in chicken.size():
		var n:Node3D=chicken[i]
		var t:=elapsed*1.6+i*3.1
		n.position.y=.075*absf(sin(t*4.))*maxf(0.,cos(t))
		n.rotation.x=.58*maxf(0.,sin(t*3.))*maxf(0.,-cos(t))
		n.rotation.y=sin(t*.72)*1.3+.49*i

func _place(x:float,z:float,item:int)->void:
	_space()
	_platform(x,z,2.52,1.58,.011,BRASS)
	_platform(x,z,2.4,1.46,.014,BOARD if theme=="hof" else INDIGO)
	for s:int in [-1,1]:
		for t:int in [-1,1]:
			_box(Vector3(x+s*1.1,.017,z+t*.62),Vector3(.1,.003,.1),GOLD,Basis(Y,.7854))
	match item:
		1:_table(x,z,2.23,1.2,"desk")
		2:_shelf(x,z,0.,"books",2.18)
		3:_box_loot(x,z,1.78,BLUE)
		4:_rack(x,z)
		5:_plant(x,z)
		6:
			_space(x,z)
			_block(0,0,2.12,.84)
			for s:int in [-1,1]:
				_b(.91*s,.53,-.34,.14,1.06,.14,OAK)
				_b(.91*s,.27,.25,.14,.53,.14,OAK)
				_b(.91*s,.72,0,.16,.09,.86,BOARD)
			_b(0,.52,0,2.16,.11,.73,BOARD)
			_b(0,.88,-.34,2.12,.13,.08,BOARD)
			_b(0,1.08,-.34,2.12,.14,.08,BOARD)
			_b(0,.615,0,1.68,.084,.66,OXBLOOD)
	_space()

func _rack(x:float,z:float)->void:
	_space(x,z)
	_block(0,0,2.,.75)
	for s:int in [-1,1]:
		_b(.89*s,.82,0,.14,1.64,.14,OAK)
		_b(.89*s,.11,0,.27,.22,.71,BEAM)
		_b(.89*s,1.69,0,.17,.13,.17,BRASS)
	_b(0,.24,.14,2.,.23,.38,OAK)
	_b(0,1.26,0,2.,.18,.23,BOARD)
	for i in 4:
		var px:=(i-1.5)*.436
		var h:=1.54+.15*(i%2)
		_b(px,h*.5+.123,.18,.16,h-.25,.083,SILVER)
		_b(px,h*.5+.14,.226,.049,h-.22,.014,STEEL)
		_b(px,h,.18,.36,.069,.17,BRASS)
		_b(px,h+.172,.18,.073,.29,.12,INK)
		_blob(Vector3(px,h+.34,.18),Vector3.ONE*.083,ROSE if i%2 else AETHER)
	_space()

func _cottage(x:float,z:float,w:float,d:float,h:float,roof:Color,closed:bool=true)->void:
	_space(x,z)
	var a:=w*.5
	var b:=d*.5
	var rise:=w*.32
	if closed:
		_block(0,0,w,d)
		_b(0,h*.5,0,w,h,d,CHALK)
		_b(0,.32,0,w+.12,.64,d+.12,STONE)
		for s:int in [-1,1]:
			_b(s*(a-.13),h*.5,0,.24,h,d+.18,BEAM)
			var zz:=s*(b+.01)
			for j in 3:
				_b((j-1)*a*.6,h/2.,zz,.16,h,.13,OAK)
			_b(0,h,zz,w+.14,.23,.26,OAK)
			_b(0,.79,zz,w,.14,.19,OAK)
			_tri(Vector3(-a*s,h,zz),Vector3(a*s,h,zz),Vector3(0,h+rise,zz),IVORY)
			_b(0,h+rise*.46,zz,.2,rise,.18,OAK)
			_beam(Vector3(0,h,zz),Vector3(a*.52,h+rise*.46,zz),.16,OAK)
			_beam(Vector3(0,h,zz),Vector3(-a*.52,h+rise*.46,zz),.16,OAK)
			var wx:=s*a*.48
			_b(wx,h*.55,b+.115,w*.177,h*.42,.14,BEAM)
			_lit(Vector3(wx,h*.55,b+.193),Vector3(w*.149,h*.352,.012),Color("ffc26d"))
			_b(wx,h*.55,b+.221,.091,h*.41,.08,BEAM)
			_b(wx,h*.55,b+.221,w*.15,.099,.08,BEAM)
			_b(wx,h*.326,b+.25,w*.22,.16,.48,BOARD)
		_b(0,1.15,b+.12,1.68,2.3,.19,BEAM)
		_b(0,1.10,b+.236,1.4,2.2,.08,BOARD)
		for j in 3:_b(0,.31+.82*j,b+.29,1.4,.109,.066,OAK)
		_blob(Vector3(.46,1.06,b+.37),Vector3.ONE*.107,GOLD)
		_b(.56*a,h+rise*.39,-.31*b,.76,rise*1.46,.82,STONE)
		_b(.56*a,h+rise*1.12,-.31*b,.97,.27,1.,TILE)
	else:
		for s:int in [-1,1]:
			for t:int in [-1,1]:
				_block(s*a,b*t,.29,.29)
				_b(s*a,h*.5,b*t,.25,h,.25,BEAM)
				_b(s*a,.25,b*t,.39,.5,.39,STONE)
				_beam(Vector3(s*a,h-1.1,b*t),Vector3(s*(a-1.14),h,b*t),.17,OAK)
			_b(0,h,b*s,w+.33,.26,.27,OAK)
	for s:int in [-1,1]:
		var edge:=Vector3(s*(a+.59),h-.29,0)
		var top:=Y*(h+rise)
		var slope:=top-edge
		var axis:=Basis(Z,atan2(slope.y,slope.x))
		_box((top+edge)*.5,Vector3(slope.length(),.27,d+1.),roof,axis)
		for j in 6:
			var p:=top.lerp(edge,j/5.)+Y*.13
			_box(p,Vector3(.152,.091,d+1.08),roof.lightened(.14),axis)
		for t:int in [-1,1]:
			_beam(edge+Z*t*(b+.55),top+Z*t*(b+.55),.26,BEAM)
	_b(0,h+rise+.12,0,.38,.26,d+1.46,roof.lightened(.13))
	_space()

func _porch()->void:
	_platform(0,-2.5,15,12,.003,BEAM)
	for j in 24:_platform(0,-8.25+j*.5,14.95,.475,.006,_tone(BOARD,.17))
	for i in [-1,1]:
		for z in [-8.,3.]:
			_block(i*7.,z,.44,.44)
			_b(i*7.,1.92,z,.27,3.84,.27,OAK)
			_b(i*7.,.25,z,.53,.5,.53,STONE)
			_b(i*7.,3.68,z,.45,.28,.45,BRASS)
			_beam(Vector3(i*7.,2.46,z),Vector3(i*6.,3.77,z),.2,BEAM)
			_lamp(Vector3(i*6.7,2.99,z))
		_b(7.*i,3.81,-2.5,.28,.27,12.,BEAM)
	for j in 13:
		var zz:=j-8.5
		_b(0.,3.93,zz,15.4,.18,.22,BOARD)
		if j%2==0:
			for i in [-1,1]:
				for k in 6:
					var v:=Vector3(i*_r(4.4,7.36),4.09,zz+_r(-.36,.38))
					_blob(v,Vector3(1.,.51,.85),_tone(LEAF,.24),5)
					_blob(v-.41*Y,Vector3(.19,.42,.18),ROSE if k%2 else IVORY,5)

func _fence(x:float,z:float,heading:float,width:float,n:int,solid:bool=false)->void:
	_space(x,z,heading)
	if solid:_block(0,0,width,.19)
	for j in n+1:
		var px:=(j/float(n)-.5)*width
		_b(px,.64,0,.197,1.28,.197,OAK)
		_tube(Vector3(px,1.28,0),Vector3(px,1.52,0),.167,0.,BOARD,4)
	for h in [.49,.99]:_b(0,h,0,width,.141,.129,BOARD)
	_space()

func _garden(stage:int)->void:
	for j in 3:
		_space(15,1+j*3.1)
		_block(0,0,8.4,2.)
		_b(0,.134,0,8.34,.268,1.92,BEAM)
		for s:int in [-1,1]:
			_b(0,.127,s,8.56,.34,.11,BOARD)
			_b(s*4.18,.127,0,.16,.34,1.98,OAK)
			for k in 10:
				var p:=Vector3(k*.81-3.66,.25,.43*s)
				_blob(p,Vector3(.34,.14,.38),_tone(OAK))
				if stage==0:continue
				var size:=.119*stage
				var v:=p+Y*size
				for m in 4:
					var v2:=v+X.rotated(Y,PI*m*.5)*size*.63
					_blob(v2,Vector3(.66,1.03,.86)*size,_tone(LEAF if m%2 else GRASS,.15))
				if stage==3:
					var c:Color=[Color("f8942e"),ROSE,Color("d9eb7e")][j]
					_blob(v+.18*Y,Vector3(.26,.26,.29),_tone(c,.1),8)
					_tube(v+.39*Y,v+.5*Y-.039*X,.038,.023,MOSS)
	_space()

func _henhouse(animals:bool)->void:
	_cottage(-15,-14,5.3,4.,2.78,TILE)
	_fence(-15,-3.,0.,9.,5,true)
	_fence(-19.5,-7.5,PI*.5,9.,5,true)
	_fence(-10.5,-7.5,PI*.5,9.,5,true)
	_block(-15,-7.5,9,9)
	_box(Vector3(-15,.31,-10.8),Vector3(1.46,.11,2.7),BOARD,Basis(X,.232))
	for i in 6:_b(-15,.13+i*.097,-9.76-i*.4,1.42,.09,.11,OAK)
	if not animals:return
	_done("Hühnerstall")
	for i in 8:
		var c:Color=[WHITECAP,INK,Color("cb6f30")][i%3]
		for s:int in [-1,1]:
			_b(.095*s,.135,0,.049,.26,.051,GOLD)
			_b(.095*s,.04,.05,.077,.077,.16,GOLD)
			_blob(Vector3(s*.23,.36,.025),Vector3(.132,.167,.261),c.darkened(.17))
			_blob(Vector3(s*.136,.659,.316),Vector3.ONE*.037,INK)
		_blob(Y*.42,Vector3(.305,.288,.39),c)
		_blob(Vector3(0,.62,.244),Vector3(.192,.224,.198),c)
		_blob(Vector3(0,.833,.24),Vector3(.061,.112,.166),ROSE)
		_tube(Vector3(0,.625,.371),Vector3(0,.576,.546),.081,.0,GOLD)
		_tube(Vector3(0,.39,-.248),Vector3(0,.712,-.47),.152,.06,c)
		_done("Huhn")
		var n:Node3D=get_child(-1)
		n.position=Vector3(-18+i%4*1.89,0,-8.7+floorf(i*.25)*3.+_r(-.6,.6))
		chicken.append(n)

func _tree(x:float,z:float,h:float,fruit:bool)->void:
	_space(x,z)
	if bounds.has_point(Vector2(x,z)):_block(0,0,1.18,1.18)
	_tube(Vector3.ZERO,Y*h*.72,h*.094,h*.032,BEAM)
	var c:=GRASS if fruit else Color("467843")
	for j in 5:
		var offset:=X.rotated(Y,j*2.519)*h*.219
		var b:=Y*h*_r(.67,.92)+offset
		_tube(Y*.39*h,b,h*.049,h*.021,OAK)
		_blob(b,Vector3(.34,.348,.31)*h,_tone(c,.21))
		if fruit:
			for i in 6:
				var p:=b+offset*_r(.72,1.28)+Vector3(_r(-.52,.52),-.143*h,_r(-.52,.52))
				_blob(p,Vector3.ONE*.157,ROSE)
	_space()

func _countryside()->void:
	_space()
	_platform(0,0,265.,265.,-.032,GRASS)
	for i in 76:
		var farp:=X.rotated(Y,i*TAU/76.)*_r(64.,104.)
		var h:=_r(14.,42.)
		var c:=_tone(Color("7790a3"))
		_tube(farp-4.*Y,farp+h*.7*Y,26.,6.,c,7)
		_tube(farp+h*.7*Y,farp+h*Y,6.12,0.,WHITECAP,7)
	for i in 92:
		var p:=Vector2.from_angle(i*2.394)*_r(33.,63.)
		_tree(p.x,p.y,_r(5.,14.),false)
	for j in 360:
		var x:=_r(-28.,28.)
		var z:=_r(-27.,27.)
		if absf(x)<19. and absf(z)<20.:continue
		var v:=Vector3(x,.41,z)
		_blob(v,Vector3(.77,.7,.74),_tone(LEAF,.24))
		for k in 3:
			var p:=v+Vector3(_r(-.37,.37),_r(.38,.66),_r(-.37,.37))
			_blob(p,Vector3.ONE*.155,IVORY if j%2 else ROSE,5)
	_done("Obsthaine")

func _farm(stage:int,animals:bool)->void:
	bounds=Rect2(-22,-23,44,46)
	entry=Vector2(0,17)
	points={"stockpile":Vector2(-7,-12),"garden":Vector2(9,3),"stable":Vector2(-14,-1),"work":Vector2(12,-7),"decor":Vector2(0,5)}
	_countryside()
	for s:int in [-1,1]:
		_fence(s*22,0,PI*.5,46.,23)
		_fence(0,s*23,0,44.,22)
		for k in 3:_tree(s*(9.+k*4.9),15.+sin(k*3.9)*3.,_r(4.7,6.36),true)
	for i in 29:
		var z:=i*1.5-21.
		for j in 29:
			var x:=j*1.5-21.
			var path:=absf(x)<1.9 or absf(z-6.)<2. and absf(x)<10. or absf(z+10.5)<2. and absf(x)<15.
			var meadow:=GRASS.lerp(Color("5b9b48"),.41+.34*sin(x*.32)+.237*cos(z*.53+x*.29))
			var c:=Color("c9a570") if path else meadow
			_platform(x,z,1.501,1.501,-.015,_tone(c,.024))
			if path:
				for k in 6:
					var v:=Vector3(x+_r(-.6,.6),-.011,z+_r(-.6,.6))
					_disc(v,_r(.03,.17),_r(.046,.131),_tone(c,.15),5)
			elif absf(x)>7.51 or z>7.5:
				for k in 4:
					var v:=Vector3(x+_r(-.71,.71),-.012,z+_r(-.71,.71))
					var h:=_r(.12,.31)
					for t in 3:
						var edge:=X.rotated(Y,2.1*t)*.103
						_tri(v-edge,v+edge,v+Y*h+edge.cross(Y),_tone(LEAF,.07))
					if rng.randf()<.091:
						_blob(v+Y*h,Vector3(.103,.078,.107),IVORY if j%2 else ROSE,5)
	_done("Blumenwiese")
	_cottage(0,-18.7,10.,6.4,4.46,TILE)
	_cottage(13,-15.,7.6,6.2,3.8,SLATE,false)
	_table(13,-9.,4.7,1.18,"map")
	_rack(13,-12.)
	sky=6.9
	_hearth(13,-17.,0.)
	_barrel(9.3,-10.)
	_barrel(17.,-11.)
	_box_loot(-7,-14,2.6,BLUE)
	_barrel(-6.9,-16.2)
	_barrel(-9.,-15.5)
	for j in 3:
		var p:=Vector3(-10.+2.34*j,.72,8.)
		_block(p.x,p.z,2.04,1.58)
		for k:int in [0,1] if j==0 else [0]:
			var q:=p+Y*1.43*k
			for stripe in 11:
				_box(q+(stripe-5)*.127*Y,Vector3(_r(2.06,2.12),.132,_r(1.59,1.64)),_tone(GOLD,.131))
			for s in [-1,1]:_box(q+X*.679*s,Vector3(.09,1.43,1.652),BOARD)
	_garden(stage)
	_porch()
	_plant(-6.1,3.06)
	_plant(6.1,3.06)
	_plant(-3.9,-14.5)
	_plant(3.9,-14.5)
	_light(Vector3(0,3,-2),Color("ffbf70"),.51,10.)
	_light(Vector3(0,3,-12),Color("ffae59"),.63,9.)
	_henhouse(animals)
	_done("Landgut")

func _constellations()->void:
	# Two nested shells make the parallax of the nearer islands visible.
	_space()
	for i in 52:
		var low:=-Y*100.
		var a:=X.rotated(Y,TAU*i/52.)*100.
		var b:=X.rotated(Y,TAU*(i+1)/52.)*100.
		var horizon_a:=Color("2d2058").lerp(Color("162849"),.5+.5*cos(i*TAU/13.))
		var horizon_b:=Color("2d2058").lerp(Color("162849"),.5+.5*cos((i+1)*TAU/13.))
		var upper:=Color("100e26")
		var lower:=Color("130f2c")
		_quad(a+low,a,b,b+low,lower)
		colors[-5]=horizon_b
		colors[-4]=horizon_a
		colors[-1]=horizon_b
		_quad(a,a-low,b-low,b,upper)
		colors[-6]=horizon_a
		colors[-3]=horizon_a
		colors[-2]=horizon_b
		_tri(-low,b-low,a-low,upper)
		_tri(low,a+low,b+low,lower)
	_done("Firmament",true)
	for i in 1620:
		var p:=X.rotated(Y,_r(0,TAU))*_r(53.,94.)+Y*_r(-45.,72.)
		var r:=_r(.019,.126)
		var c:Color=[AETHER,WHITECAP,VIOLET,IVORY][i%4]
		_blob(p,Vector3.ONE*r,c,4)
		if i%13==0:
			_box(p,Vector3(r,r*8.,r),c)
			_box(p,Vector3(r*6.,r,r),c)
			_aura(p,2.4,c,.52)
	_blob(Vector3(-32,18,-61),Vector3.ONE*6.86,Color("d4f3ff"),14)
	_aura(Vector3(-32,18,-61),19.,AETHER,.33)
	_done("Gestirne",true)
	for j in 28:
		var w:=_r(1.71,5.6)
		var at:=X.rotated(Y,j*2.39)*_r(36.,57.)+Y*_r(-11.,13.)
		_tube(-Y*w*1.36,Vector3.ZERO,w*.074,w,INDIGO,7)
		_tube(-Y*w*.13,.18*Y,w*1.02,w*.99,SLATE,7)
		for k in 6:
			var p:=X.rotated(Y,k*TAU/6.)*w*.36
			_tube(p,p*1.83+Y*w*_r(.31,1.34),.211*w,.041,AETHER if k%2 else VIOLET,5)
		_done("Sternenschollen")
		var n:Node3D=get_child(-1)
		n.position=at
		n.set_meta("base_y",at.y)
		floating.append(n)

func _portal(x:float,z:float,heading:float,c:Color)->void:
	_space(x,z,heading)
	var at:=Y*2.46
	for i in 42:
		var p:=i*TAU/42.
		var dir:=X.rotated(Z,p)
		var rot:=Basis(Z,p)
		_box(at+dir*2.31,Vector3(.32,.33,.41),SLATE,rot)
		_lit(at+dir*2.09,Vector3(.085,.317,.14),c,rot)
		if i%3==0:
			_lit(at+dir*2.68,Vector3(.24,.24,.14),GOLD,rot*Basis(Z,.785))
			_box(at+dir*2.38+.211*Z,Vector3(.22,.22,.07),BRASS,rot)
		_tri(at,at+dir*2.1,at+X.rotated(Z,p+TAU/42.)*2.1,INDIGO)
	for i in 66:
		var phi:=i*.168
		var point:=at+X.rotated(Z,phi)*(.38+.023*i)+.1*Z
		_lit(point,Vector3(.083,.137,.04),c,Basis(Z,phi))
	_block(0,0,4.76,.46)
	_aura(at+Z*.19,3.54,c,.46)
	_light(at+Z*1.4,c,1.67,9.)
	_space()

func _trophies()->void:
	_block(0,-11.,5.6,1.8)
	for i in range(-1,2):
		var p:=Vector3(1.93*i,0,-11.)
		var h:=1.36 if i else 1.81
		_tube(p,p+.26*Y,.81,.76,BRASS)
		_tube(p+.23*Y,p+h*Y,.56,.47,SLATE)
		_tube(p+Y*h,p+Y*(h+.17),.64,.72,GOLD)
		var v:=p+Y*(h+.17)
		if i==0:
			_tube(v,v+.45*Y,.41,.178,BRASS)
			_tube(v+.45*Y,v+1.01*Y,.179,.69,GOLD,12)
			for j in 8:
				var off:=X.rotated(Y,j*TAU/8.)*.61
				_tube(v+Y+off,v+Y*1.53+off*1.11,.16,.01,GOLD,5)
				_lit(v+off*1.11+Y*1.54,Vector3.ONE*.15,AETHER,Basis(Z,.785))
		else:
			var c:=AETHER if i<0 else VIOLET
			for j in 5:
				var off:=X.rotated(Y,j*2.512)*.313
				_tube_lit(v+off*.41,v+off*1.52+Y*_r(.78,1.45),.164,.012,c,5)
			_aura(v+Y*.69,1.67,c,.46)

func _sanctuary(expanded:bool)->void:
	accent=AETHER
	stone=Color("343053")
	points={"stockpile":Vector2(-9,-1),"work":Vector2(9,-1),"decor":Vector2(0,5),"relic":Vector2(0,-9)}
	if expanded:
		_constellations()
		bounds=Rect2(-21,-24,42,48)
		entry=Vector2(0,18)
		_platform(0,0,42.,48.,-.042,INK)
		for j in 24:
			for i in 21:
				_platform(2.*i-20.,2.*j-23.,1.98,1.98,0.,_tone(stone,.18))
		for s:int in [-1,1]:
			_lit(Vector3(0,.026,23.85*s),Vector3(41.8,.051,.21),AETHER)
			_lit(Vector3(20.85*s,.026,0),Vector3(.21,.051,47.8),VIOLET)
			for j in 9:
				var p:=Vector3(20.48*s,0.,5.13*(j-4))
				_tube(p,p+.67*Y,.51,.36,SLATE,6)
				_tube_lit(p+.71*Y,p+Y*1.43,.25,.0,VIOLET,5)
				_block(p.x,p.z,.8,.8)
			_portal(15.*s,-13.,-.33*s,AETHER if s==1 else VIOLET)
			_portal(15.*s,13.,PI+.33*s,GOLD if s==1 else AETHER)
			_shelf(12.*s,5.,-.5*PI*s,"books",4.1)
		_cottage(0,-19.7,10.,6.5,4.46,INDIGO)
		_light(Vector3(0,4,-13.),Color("ffbb68"),1.7,11.)
		_portal(0,22.,PI,AETHER)
		_runes(0,-2.,12.43,96,1)
		_runes(0,-2.,9.85,72)
	else:
		_shell(13.,15.,9.,AETHER,true)
		for s:int in [-1,1]:
			for j in 5:
				_shelf(12.*s,4.28*(j-2),-PI*.5*s,"books" if j%2 else "pantry",3.9)
			_shelf(6.*s,-14.,0.,"books",4.)
		_runes(0,-2.,8.,52,1)
		for i in 124:
			_lit(Vector3(_r(-12.,12.),_r(5.,8.),_r(-14.,14.)),Vector3.ONE*_r(.036,.103),IVORY)
	_runes(0,-2.,2.8,28,1)
	_box_loot(-9,-3.,2.56,BLUE)
	_table(9,-3.,2.78,1.1,"map")
	_trophies()
	_light(Vector3(-6,3,-2),AETHER,1.63,10.)
	_light(Vector3(6,3,-2),VIOLET,1.72,10.)
	_light(Vector3(0,3,-8),Color("ffcc8f"),1.56,8.)
	_light(Vector3(0,3,6),Color("ffbb67"),1.57,10.)
	_done("Sternensaal")
	for j in 3:
		for i in 48:
			var phi:=i*TAU/48
			var d:=3.6+j*.61
			var v:=X.rotated(Y,phi)*d+Y*sin(phi*4.)*.23
			_box(v,Vector3(.091,.11,.44),[VIOLET,GOLD,AETHER][j],Basis(Y,phi))
			if i%4==0:_blob(v,Vector3.ONE*.176,IVORY)
		_part_at("Himmelsring",Vector3(0,6.+j*.87,-3.),.19 if j%2 else -.23,"ring",true)


# THE POCKET KINGDOM. The furniture in the raised court uses exactly the
# same positions as the old sanctuary. Only the landscape around it grows.
var dome_material:ShaderMaterial
var water_material:ShaderMaterial
var sprouts:Node3D
var banner_color=Color("116679")
const DOM_PINE=Color("18554c")
const DOM_STONE=Color("8b8da9")
const DOM_WHITE=Color("ded8bb")

func domain_sun(strength:float,solar_hour:float)->void:
	if dome_material:
		dome_material.set_shader_parameter("daylight",strength)
		dome_material.set_shader_parameter("orbit",solar_hour)
	if water_material:water_material.set_shader_parameter("daylight",strength)

func _kingdom(g)->void:
	var m=g.domain
	var d:Dictionary=m.d
	var level:int=d.stage
	var radius:int=m.SIZE[level]
	bounds=Rect2(-radius,-radius,2*radius,2*radius)
	entry=Vector2(0,radius-6)
	banner_color=g.inv.DYE[g.s.banner] if g.s.clan!="" else Color("235987")
	points={"stockpile":Vector2(-9,-1),"work":Vector2(9,-1),"decor":Vector2(0,5),"relic":Vector2(4,-9)}
	accent=AETHER
	stone=DOM_STONE
	sky=6.4
	_realm_sky(radius)
	_realm_ground(radius,level)
	_realm_court(radius)
	_orchard(radius,level)
	if level>=2:_lake(m.present(6))
	if level>=3:_village(level)
	if level>=4:_castle()
	if m.present(0):_acre(m.crop())
	if m.present(1):_forge_hall()
	if m.present(2):_coop()
	if m.present(3):_inn_hall()
	if m.present(4):_elixir()
	if m.present(5):_armory()
	if m.present(7):_tent()
	if m.present(8):_barracks()
	if m.present(9):
		_barn(d.cart)
		_space()
		if d.bike:_block(27.,3.,1.95,.75)
	for i in m.SITES.size():
		if m.SITES[i][1]>level or m.present(i):continue
		var p:Vector2=m.SITES[i][4]
		_space(p.x,p.y-2)
		for s:int in [-1,1]:
			for t:int in [-1,1]:
				_b(2*s,.29,t,.11,.58,.11,BEAM)
				_lit(Vector3(2*s,.64,t),Vector3(.16,.18,.16),VIOLET if i in d.folded else AETHER)
	_space()
	_done("Bauplätze")
	# Static props cast across the court. Keep background and small details
	# out of the shadow pass so that the distant mountains never darken it.
	for child in get_children():
		if child is MeshInstance3D and (child.name.begins_with("Hort") or child.name.begins_with("Morgenrot")):
			child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _realm_sky(r:int)->void:
	var dome:=MeshInstance3D.new()
	var globe:=SphereMesh.new()
	globe.height=452.
	globe.radius=226.
	globe.rings=18
	globe.radial_segments=40
	dome.mesh=globe
	dome_material=ShaderMaterial.new()
	dome_material.shader=preload("res://domain_sky.gdshader")
	dome.material_override=dome_material
	dome.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dome)
	_space()
	for i in 93:
		var theta:=i*TAU/93
		var foot:=X.rotated(Y,theta)*_r(112.,169.)-Y*13.
		var h:=_r(23.,58.)+5.*sin(theta*13)
		var upper:=foot+Y*h
		var base:=_r(21.,35.)
		var offset:=X.rotated(Y,_r(0,TAU))*base*.24
		var c:=_tone(Color("79879f") if i%3==0 else Color("718598"),.10)
		var before:=foot+X*base
		var top_before:=before.lerp(upper,.66)
		for j in range(1,10):
			var edge:=foot+X.rotated(Y,j*TAU/9.)*base
			var middle:=edge.lerp(upper,.65 if j==9 else _r(.57,.81))
			_quad(before,top_before,middle,edge,_tone(c,.10))
			_tri(top_before,upper+offset,middle,_tone(Color("daddea"),.06))
			before=edge
			top_before=middle
	_done("Kristallgebirge")
	for i in 14:
		var w:=_r(1.7,5.8)
		var pt:=X.rotated(Y,i*2.39)*_r(r*1.46+10.,r*1.49+26.)+Y*_r(8.,23.)
		_tube(-Y*w*1.51,Vector3.ZERO,w*.08,w,SLATE,8)
		_tube(-Y*w*.13,.09*Y,w*1.02,w*.99,MOSS,8)
		for j in 6:
			var p:=X.rotated(Y,j*TAU/6.)*w*.36
			_tube(p,p*1.83+Y*w*_r(.31,1.34),.211*w,.041,AETHER if j%2 else VIOLET,5)
		_done("Himmelsinsel")
		var n:Node3D=get_child(-1)
		n.position=pt
		n.set_meta("base_y",pt.y)
		floating.append(n)

func _pathway(x:float,z:float,stage:int)->bool:
	if absf(x)<=1.79:return true
	if absf(z-8)<1.9 and absf(x)<18.:return true
	if absf(z+4)<1.9 and absf(x)<18.:return true
	if stage>=2:
		if absf(z+18.)<1.6 and absf(x)<19.:return true
		if absf(z-20.)<2.1 and absf(x)<21.:return true
		if absf(absf(x)-9.)<1.9 and z<21 and z> -19:return true
	if stage>=3 and (absf(z+4)<1.9 and x<0 and x> -32 or absf(z-8)<1.9 and x>0 and x<32):return true
	return false

func _realm_ground(r:int,lv:int)->void:
	_space()
	_platform(0,0,320.,320.,-.089,Color("3d6652"))
	for i in range(-r+1,r,2):
		for j in range(-r+1,r,2):
			var path:=_pathway(i,j,lv)
			var hue:=Color("558454").lerp(Color("8bad5a"),.43+.28*cos(i*.43)+.22*sin(j*.36))
			if path:hue=Color("ba9466")
			_platform(i,j,2.002,2.002,-.045,_tone(hue,.053))
			if path:
				for n in 9:
					_disc(Vector3(_r(i-.89,i+.89),-.021+n*.001,_r(j-.89,j+.89)),_r(.058,.258),_r(.047,.145),_tone(hue,.21),6)
			elif absf(i)>9. or absf(j)>9.:
				if lv>=4 and j<=-24 and absf(i)<18.:continue
				if lv>=2 and Vector2(i,j).distance_squared_to(Vector2(-26,12))<77:continue
				for n in 3:
					var v:=Vector3(_r(i-.92,i+.92),-.035,_r(j-.92,j+.92))
					var h:=_r(.2,.41)
					for k in 3:
						var edge:=X.rotated(Y,k*2.1)*.117
						_tri(v-edge,v+edge,v+h*Y+edge.cross(Y),_tone(LEAF,.24))
					if rng.randf()<.19:
						var petal:Color=[IVORY,ROSE,VIOLET,GOLD][rng.randi()%4]
						_blob(v+Y*h,Vector3(.093,.08,.102),petal,4)
	_done("Anger")
	# Small pilasters trace the edge of the current tier.
	for j in 4:
		_space(0,0,j*PI*.5)
		for n in r+1:
			var x:=n*2-r
			var post:=Vector3(x,.66,r+.3)
			_box(post,Vector3(.21,1.32,.21),BOARD)
			_box(post+.66*Y,Vector3(.29,.12,.29),BRASS)
			if n%5==0:_lit(post+.92*Y,Vector3(.19,.42,.19),AETHER)
		for top in [.51,1.03]:_b(0,top,r+.3,2*r,.122,.11,BEAM)
	_done("Zaun")
	for i in 132:
		var theta:=i*TAU/132.
		var offset:=X.rotated(Y,theta)
		var p:=offset*(float(r)/maxf(absf(offset.x),absf(offset.z))+_r(5.,30.))
		_fir(p.x,p.z,_r(4.,15.),false)
	_done("Fichtenmeer")

func _fir(x:float,z:float,h:float,hit:=true)->void:
	_space(x,z)
	if hit:_block(0,0,.92,.92)
	_tube(Vector3.ZERO,Y*h*.72,h*.034,h*.012,OAK)
	for k in 5:
		var top:=h*(.56+.119*k)
		var rad:=h*(.25-.037*k)
		var mid:=Y*top
		var c:=_tone(DOM_PINE.lerp(LEAF,.07*k),.22)
		for j in 10:
			var a:=X.rotated(Y,TAU*j/10.)
			var b:=X.rotated(Y,TAU*(j+1)/10.)
			var edge:=mid-h*.34*Y
			var tip:=edge+((a+b)*.56-Y*.38)*rad
			_tri(mid,tip,edge+rad*a,_tone(c,.12))
			_tri(mid,edge+rad*b,tip,_tone(c,.09))
	_space()

func _realm_court(r:int)->void:
	_space()
	_platform(0,-2.,20.5,16.3,-.03,SLATE)
	for i in range(-8,9):
		for j in range(-8,5):
			var x:=i*1.2
			var z:=j*1.23
			_platform(x,z,1.178,1.215,-.006,_tone(Color("796e7e"),.125))
	_runes(0,-3.,2.,36)
	_space(0.,-3.)
	for j in 5:
		var edge:=X.rotated(Y,j*TAU/5.)
		_tube(edge*1.47,edge*1.47+Y*.24,.34,.3,GOLD,6)
		_tube_lit(edge*1.47+Y*.23,edge*1.47+Y*.68,.16,0.,AETHER)
	_space()
	_portal(0.,float(r)-1.4,PI,AETHER)
	_box_loot(-9,-3.,2.56,BLUE)
	_table(9,-3.,2.78,1.1,"map")
	for side:int in [-1,1]:
		_cottage(side*9,-3.3,4.2,3.8,3.4,SLATE,false)
		_space()
		for j in range(11,r-5,6):
			var p:=Vector3(3.1*side,0,j)
			_tube(p,p+Y*2.81,.16,.10,BEAM)
			_tube(p,p+Y*.59,.25,.19,BRASS)
			_tube(p+Y*2.65,p+Y*3.13,.11,.03,GOLD)
			_beam(p+Y*2.74,p+Y*2.74-X*side,.10,BRASS)
			_lamp(p+Y*2.13-X*side)
			if j==11:_light(p+Y*2.-X*side,FLAME,1.2,8.)
		_space(side*5.,-11.)
		_block(0,0,.38,.38)
		_b(0,2.5,0,.14,5.,.14,OAK)
		_banner(Vector3(0,4.75,.12),1.38,2.6,banner_color)
	_space()
	_box_loot(4,-11.,1.5,banner_color)
	_light(Vector3(0,3,-2.),AETHER,.95,9.)
	_done("Hort • Marktplatz")
	for j in 2:
		for i in 36:
			var phi:=i*TAU/36
			var q:=(X*cos(phi)+Y*sin(phi))*(1.15+j*.32)
			_box(q,Vector3(.10,.10,.10),AETHER if i%3 else GOLD,Basis(Z,phi))
		_part_at("Sternenkern",Vector3(0,4.4,-3.),.33 if j%2 else -.29,"ring",true)

func _orchard(r:int,level:int)->void:
	for side:int in [-1,1]:
		for i in 4:
			var px:float=side*(4.68+i*4.83)
			_tree(px,12.7+sin(i*2.13),_r(3.75,6.2),true)
	for i in 12:
		var xx:=_r(-19.,19.)
		if absf(xx)<4.:continue
		if level==1:_fir(xx,_r(-21.,-15.),_r(4.,9.))
	if level>=2:
		for i in 13:
			var x:float=(1 if i%2 else -1)*_r(4.,24.)
			_fir(x,_r(23.,30.),_r(4.5,10.))
	if level>=3:
		for j in 18:
			var x:=_r(34.,r-2)
			var z:=_r(-25.,31.)
			_fir(x,z,_r(4.,11.))
			if z<1:_fir(-x,z,_r(5.,10.))
	_done("Hort • Obstwald")

func _lake(steg:bool)->void:
	_space()
	var center:=Vector3(-26.,.017,12.)
	var water:=MeshInstance3D.new()
	var bed:=PlaneMesh.new()
	bed.size=Vector2(15.,13.2)
	water.mesh=bed
	water_material=ShaderMaterial.new()
	water_material.shader=preload("res://domain_lake.gdshader")
	water.material_override=water_material
	water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.position=center
	add_child(water)
	for j in range(-6,7):
		var half:=7.5*sqrt(1.-pow(float(j)/6.6,2.))
		if steg and j>=3 and j<=5:half-=2.2
		_block(-26.-(1.1 if steg and j>=3 and j<=5 else 0.),12.+j,half*2.,1.)
	for k in 32:
		var a:=k*TAU/32.
		var p:=center+Vector3(sin(a)*7.58,.05,cos(a)*6.73)
		if p.x> -22. and p.z>=14.5:continue
		_blob(p,Vector3(_r(.29,.78),_r(.18,.48),_r(.32,.68)),_tone(STONE))
		for j in 6:
			var stalk:=p+Vector3(_r(-.36,.42),0,_r(-.36,.32))
			var tip:=stalk+Y*_r(.58,1.15)+X*_r(-.21,.2)
			_tube(stalk,tip,.037,.021,LEAF,4)
			_tube(tip-Y*.12,tip,.063,.056,BOARD,5)
	if steg:
		for i in 17:
			_b(-18.-i*.39,.046,16.,.37,.056,2.5,_tone(BOARD,.16))
		for i in 4:
			for side:int in [-1,1]:
				var p:=Vector3(-18.-i*2.,0,16.+side*1.19)
				_tube(p,p+Y*.66,.12,.11,OAK)
		_barrel(-18.5,14.)
		_barrel(-17.,14.,.43)
		_lamp(Vector3(-24,.99,14.86))
	_done("Hort • Sichelsee")

func _village(level:int)->void:
	for side:int in [-1,1]:
		for j in 3:
			var xx:=side*(8.+j*10.)
			var tile:Color=[SLATE,TILE,Color("36796c")][posmod(j*side+level,3)]
			_cottage(xx,35.,8.,5.6,4.+j*.49,tile)
			_plant(xx+2,38.5)
			_lamp(Vector3(xx-1.6,2.47,38.3))
		for j in 2:
			var zz:=-30.+j*10.
			_cottage(28.*side,zz,8.5,7.,4.6,SLATE if j==0 else TILE)
			_barrel(28.*side+2.,zz+4.4)
	if level==3:
		for side:int in [-1,1]:
			for i in 4:_fir(side*(4.+4.4*i),-34.+_r(-4.,3.),_r(6.,11.))
	_done("Hort • Laternenstadt")

func _tower(x:float,z:float,h:float,roof:bool)->void:
	_space(x,z)
	_block(0.,0.,6.,6.)
	_tube(Vector3.ZERO,Y*h,3.1,2.8,DOM_STONE,16)
	_tube(Vector3.ZERO,Y*.82,3.3,3.11,SLATE,16)
	for f in [h*.45,h*.91,h]:
		_tube(Y*f,Y*(f+.22),3.22,3.21,DOM_WHITE,16)
	for i in 16:
		var theta:=i*TAU/16.
		var rot:=Basis(Y,theta)
		var radius:=rot*Z
		_box(radius*3.+Y*(h+.52),Vector3(.72,.99,.59),DOM_WHITE,rot)
		if i%2==0:
			for floor_height in [.26,.64]:
				var window:Vector3=radius*(3.14-.3*floor_height)+h*floor_height*Y
				_box(window,Vector3(.51,1.56,.12),SLATE,rot)
				_lit(window+radius*.084,Vector3(.26,1.23,.06),Color("ffcd75"),rot)
	if roof:
		_tube(Y*(h+.19),Y*(h+6.25),3.44,.14,banner_color,16)
		for j in 5:
			var r:=3.52-.58*j
			_tube(Y*(h+.24+j),Y*(h+.32+j),r,r,BRASS,16)
		_tube(Y*(h+6.),Y*(h+9.),.09,.05,BRASS)
		for k in 6:
			var a:=Vector3(k*.44,h+8.64,sin(k*1.54)*.28)
			var b:=Vector3((k+1)*.44,h+8.64,sin((k+1)*1.54)*.28)
			_quad(a,a-Y*1.23,b-Y*1.23,b,banner_color if k%3!=1 else GOLD)
			_quad(b,b-Y*1.23,a-Y*1.23,a,banner_color if k%3!=1 else GOLD)
	else:
		_tube(Y*(h+.1),Y*(h+1.52),.28,.27,STEEL)
		_tube_lit(Y*(h+1.51),Y*(h+3.99),.65,.03,AETHER,6)
		_aura(Y*(h+2.7),3.,AETHER,.56)
	_space()

func _castle()->void:
	_space()
	_platform(0,-37.,34.,24.,-.017,SLATE)
	for i in range(-8,9):
		for j in range(12):
			_platform(2.*i,-26.-j*2.,1.98,1.98,.001,_tone(DOM_STONE,.098))
	_carpet(0,-33.,4.,18.,banner_color)
	_space()
	for s:int in [-1,1]:
		_tower(6.*s,-27,10.7,true)
		_tower(17.*s,-27,9.5,false)
		_tower(14.*s,-45,15.,true)
		_space()
		_block(11.5*s,-27.,10.,1.3)
		_b(11.5*s,3.,-27.,10.,6.,1.3,DOM_STONE)
		_b(11.5*s,5.93,-27.,10.,.52,1.61,DOM_WHITE)
		_block(17.*s,-35.,1.16,16.)
		_b(17.*s,3.,-35.,1.16,6.,16.,DOM_STONE)
		_b(17.*s,5.93,-35.,1.52,.52,16.,DOM_WHITE)
		for i in 10:
			_b(17.*s,6.53,-28.-i*1.52,.83,.94,.78,DOM_WHITE)
			if i<6:_b((7.+i*1.65)*s,6.53,-27.,.82,.94,.78,DOM_WHITE)
		_banner(Vector3(11.48*s,5.89,-26.2),2.,4.7,banner_color)
		_banner(Vector3(6.*s,9.7,-23.8),2.13,5.,banner_color)
		_lamp(Vector3(3.3*s,2.3,-24.95))
		_light(Vector3(3.2*s,2.35,-24.7),FLAME,1.54,8.5)
		_plant(4.*s,-32.)
		_plant(4.*s,-39.)
		_cottage(10.*s,-38.,7.,6.4,6.7,banner_color)
		_space()
		_banner(Vector3(3.1*s,8.2,-44.3),2.,6.2,banner_color)
		for zz in [-33.,-37.,-41.]:
			_space(5.5*s,zz)
			_block(0,0,.98,.98)
			_tube(Vector3.ZERO,Y*8.,.44,.32,DOM_WHITE,12)
			_tube(Y*7.9,Y*8.46,.52,.71,GOLD)
			_lamp(Vector3(-.48*s,2.36,0))
	_space()
	_block(0,-46.,30.,2.)
	_b(0.,6.,-46.,30.,12.,2.,DOM_STONE)
	_b(0.,11.19,-46.,30.,.52,2.53,DOM_WHITE)
	_b(0.,8.8,-37.,11.87,.52,17.,DOM_WHITE)
	for s:int in [-1,1]:
		_beam(Vector3(6.78*s,8.9,-28.),Vector3(0,13.16,-28.),.55,GOLD)
		var angle:float=s*atan2(4.21,6.78)
		_box(Vector3(3.39*s,11.02,-37.),Vector3(8.13,.37,17.92),banner_color,Basis(Z,-angle))
	for j in 9:
		var rot:=Basis(Z,(j-4)*PI/9.)
		_box(Vector3(0,4.35,-27.)+rot*Y*3.1,Vector3(1.09,.55,2.01),DOM_WHITE,rot)
	_b(0,7.53,-27,8.,1.,1.86,DOM_WHITE)
	_box(Vector3(0,7.7,-25.9),Vector3(1.53,1.53,.21),GOLD,Basis(Z,PI/4))
	_lit(Vector3(0,7.7,-25.76),Vector3(.84,.84,.13),AETHER,Basis(Z,PI/4))
	_block(0.,-43.,2.8,2.)
	_b(0.,.26,-43.,3.7,.52,3.02,DOM_WHITE)
	_b(0.,.57,-43.,2.88,.18,2.3,BRASS)
	_b(0.,1.0,-43.,1.9,.86,1.69,OXBLOOD)
	_b(0.,1.93,-43.78,1.92,2.91,.24,OXBLOOD)
	for s:int in [-1,1]:
		_b(1.*s,1.22,-43.,.22,1.48,1.77,GOLD)
		_tube(Vector3(s,1.1,-43.78),Vector3(s,4.58,-43.78),.2,.04,GOLD)
	for i in 7:
		var p:=Vector3((i-3)*.28,3.3,-43.72)
		_tube(p,p+Y*(1.9-.33*absi(i-3)),.19,.02,BRASS)
		_lit(p+Y*(1.9-.33*absi(i-3)),Vector3(.11,.2,.11),AETHER)
	_light(Vector3(0,3,-41),FLAME,1.48,9.)
	_done("Morgenrot")

func _acre(level:int)->void:
	_space()
	for j in 3:
		_space(-15.,.41+j*2.35)
		_block(0.,0.,7.4,1.7)
		_b(0,.134,0,7.34,.268,1.67,BEAM)
		for s:int in [-1,1]:
			_b(0,.127,s*.88,7.56,.34,.11,BOARD)
			_b(s*3.69,.127,0,.13,.34,1.69,BOARD)
	_space()
	_done("Hort • Beete")
	update_sprouts(level)

func update_sprouts(level:int)->void:
	if is_instance_valid(sprouts):
		sprouts.visible=false
		sprouts.queue_free()
		sprouts=null
	if level<=0:return
	var seed_before:=rng.state
	rng.seed=66507
	for j in 3:
		_space(-15.,.41+j*2.35)
		for i in 16:
			for k:int in [-1,1]:
				var p:=Vector3((i-7.5)*.436,.25,k*.36)
				var h:=level*.23*_r(.74,1.2)
				var c:=GRASS if level<3 else GOLD
				if j==2:
					for side:int in [-1,1]:
						_blob(p+Y*h*.51+X*.07*side,Vector3(.162,h*.51,.17),_tone(LEAF,.13),4)
					if level==3:_blob(p+.75*Y,Vector3(.155,.137,.16),VIOLET,6)
				else:
					for side:int in [-1,1]:
						var stem:=p+X*side*.096
						var tip:=stem+Y*h+X*_r(-.08,.12)
						_tube(stem,tip,.027,.02,c,4)
						if level>=2:_blob(tip,Vector3(.081,.158,.09),_tone(c,.16),4)
	_done("Ernte")
	sprouts=get_child(-1)
	rng.state=seed_before

func _forge_hall()->void:
	_cottage(15,3.,7.4,6.2,3.8,SLATE,false)
	_hearth(15,1.,0.)
	_rack(12.4,3.3)
	_table(17.,5.,2.8,1.14,"map")
	_space()
	_block(14,5,1.55,1.)
	_b(14,.46,5.,.85,.94,.73,OAK)
	_b(14,1.,5.,1.37,.28,.7,IRON)
	_tube(Vector3(13.45,1.05,5.),Vector3(12.73,1.05,5.),.21,.021,IRON,6)
	_done("Hort • Glutschmiede")

func _coop()->void:
	_cottage(-15,-14,5.3,4.,2.78,TILE)
	_fence(-15,-6.7,0.,8.,5,true)
	_fence(-19,-9.6,PI*.5,6.,5,true)
	_fence(-11,-9.6,PI*.5,6.,5,true)
	_block(-15,-9.6,8.,6.)
	_done("Hort • Hühnerhof")
	for i in 4:
		var c:Color=[WHITECAP,INK,Color("cb6f30")][i%3]
		for s:int in [-1,1]:
			_b(.095*s,.135,0,.049,.26,.051,GOLD)
			_blob(Vector3(s*.23,.36,.025),Vector3(.132,.167,.261),c.darkened(.17))
			_blob(Vector3(s*.136,.659,.316),Vector3.ONE*.037,INK)
		_blob(Y*.42,Vector3(.305,.288,.39),c)
		_blob(Vector3(0,.62,.244),Vector3(.192,.224,.198),c)
		_blob(Vector3(0,.833,.24),Vector3(.061,.112,.166),ROSE)
		_tube(Vector3(0,.625,.371),Vector3(0,.576,.546),.081,.0,GOLD)
		_tube(Vector3(0,.39,-.248),Vector3(0,.712,-.47),.152,.06,c)
		_done("Huhn")
		var n:Node3D=get_child(-1)
		n.position=Vector3(-17.47+i*1.7,0,-8.7+_r(-.6,.6))
		chicken.append(n)

func _inn_hall()->void:
	_cottage(15,-13,8.,5.8,3.7,TILE,false)
	_bed(13.,-14.,0.,BLUE)
	_bed(15.,-14.,0.,WINE)
	_table(17.,-11.2,2.4,1.14,"desk")
	_crown(15.,-11.9,.72,3.34)
	_plant(11.,-8.8)
	_plant(19.,-8.8)
	_carpet(15.,-10.14,4.,2.45,banner_color)
	_done("Hort • Gästehaus")

func _elixir()->void:
	_cottage(16,-23.,8.,6.,3.8,INDIGO,false)
	_shelf(16.,-25.,0.,"pantry",5.2)
	_table(16.,-21.,4.3,1.4,"desk")
	_barrel(13.5,-21.7)
	_barrel(18.5,-21.7)
	_space()
	for i in 6:_bottle(Vector3(14.55+.58*i,1.23,-21.34),[VIOLET,LEAF,ROSE][i%3],.19)
	_light(Vector3(16.,2.25,-21.),VIOLET,2.01,8.,true)
	_done("Hort • Alchemie")

func _armory()->void:
	_cottage(-16.,-23.,8.,6.,3.8,BLUE,false)
	_rack(-18,-24)
	_rack(-15,-24)
	_rack(-13,-22)
	_box_loot(-16,-21.,3.,BLUE)
	_box_loot(-19.,-21.,1.8,banner_color)
	_banner(Vector3(-16,3.52,-19.8),1.6,1.14,banner_color)
	_done("Hort • Arsenal")

func _tent()->void:
	_space(15,17)
	for s:int in [-1,1]:
		for t:int in [-1,1]:
			_block(3.6*s,1.8*t,.21,.21)
			_b(3.6*s,1.88,1.8*t,.18,3.76,.18,OAK)
		_b(0,3.65,1.8*s,7.46,.2,.18,OAK)
	for i in 13:
		var c:=OXBLOOD if not i%2 else IVORY
		_box(Vector3((i-6)*.61,3.8,0),Vector3(.613,.13,4.69),c,Basis(X,.15))
		_b((i-6)*.61,3.28,2.3,.61,.52,.08,c)
	_space()
	_table(15.,18.,6.4,1.34,"map")
	for i in 5:
		for j in 4:
			var fruit:=Vector3(13.+i,.99+.17*float(j==3),17.68+j%3*.31)
			_blob(fruit,Vector3.ONE*.206,[GOLD,ROSE,LEAF,VIOLET,BOARD][i])
	_barrel(11.,17.)
	_barrel(19.,17.)
	_done("Hort • Basar")

func _barracks()->void:
	_cottage(-29.,-11.,8.,7.,4.1,SLATE,false)
	for i in 4:_bed(-32.+i*1.9,-12.,0.,banner_color,true)
	_rack(-31.5,-8.75)
	_rack(-26.5,-8.75)
	_crown(-29.,-9.,.63,3.3)
	_banner(Vector3(-29,4.12,-7.41),1.31,1.77,banner_color)
	for i in 3:
		_space(-31.+i*2.7,-1.)
		_block(0.,0.,.59,.47)
		_b(0.,1.17,0,.17,2.34,.18,BOARD)
		_b(0.,1.64,0,1.68,.17,.22,OAK)
		_blob(Y*1.92,Vector3(.326,.42,.336),GOLD)
		_tube(Y*1.21,Y*1.61,.26,.434,LEATHER_COLOR)
	_done("Hort • Kaserne")
const LEATHER_COLOR=Color("763c28")

func _barn(cart:bool)->void:
	_cottage(29,2.5,9.,5.9,4.3,SLATE,false)
	_table(26.75,.71,2.77,1.13,"desk")
	_shelf(31.,.31,0.,"pantry",4.25)
	_space()
	_lamp(Vector3(29.,3.89,5.4))
	_light(Vector3(29.,2.96,2.84),FLAME,1.26,9.)
	if cart:_coach_cart(31.3,2.81)
	_done("Hort • Sternenremise")

func _coach_cart(x:float,z:float)->void:
	_space(x,z)
	_block(0.,0.,2.53,3.16)
	_b(0.,.71,0.,2.34,.21,3.5,BEAM)
	_b(0.,1.15,-.34,2.12,.84,2.43,_tone(BOARD))
	_b(0.,1.48,1.09,2.,.18,.74,OXBLOOD)
	_b(0.,1.68,.86,2.,.623,.19,LEATHER_COLOR)
	_b(0.,2.79,-.26,2.46,.18,3.22,SLATE)
	for s:int in [-1,1]:
		for t:int in [-1,1]:
			_b(.94*s,2.05,t-.31,.14,1.34,.14,BRASS)
			var axle:=Vector3(1.24*s,.61,1.08*t)
			_tube(axle-.16*X,axle+.16*X,.13,.13,IRON)
			for i in 16:
				var spoke:=Y.rotated(X,i*TAU/16.)
				_beam(axle+.61*spoke,axle+.61*spoke.rotated(X,TAU/16.),.094,IRON)
				if i%2==0:_beam(axle,axle+spoke*.59,.06,BOARD)
		_b(1.14*s,2.07,-.32,.08,1.064,2.42,banner_color)
		_lamp(Vector3(1.06*s,2.05,1.514))
	_space()
