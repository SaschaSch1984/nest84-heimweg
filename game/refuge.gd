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
