extends RefCounted
## Small local batches share the town's oak, roughcast and wet slate material.
## Each generated object is cached by trade and build stage, never by day.
const Batch=preload("res://land.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const OAK=Color("894932")
const LIGHT=Color("b8784e")
const DARK=Color("4e3333")
const IRON=Color("352e36")
const BRASS=Color("f4b354")
const BRONZE=Color("bc7943")
const ROCK=Color("a4998a")
const WHITE=Color("ffebc1")
const BLUE=Color("304b6a")
const GLASS=Color("345170")
const AMBER=Color("ffb448")
var b
var mats={}
var cache={}
var w
var z
var trim
var level
var trade
var roof
var sign_height
var wheel_y

func _foundation():
	b._b(0,.01,0,2*w+.42,.41,2*z+.36,ROCK.darkened(.29))
	for s in [-1,1]:
		for i in 7:
			b._b((i-3)*(2*w+.29)/7.,.269,(z+.04)*s,(2*w+.29)/7.-.025,.39,.29,b._tone(ROCK,.12))
			b._b((w+.04)*s,.251,(i-3)*(2*z+.29)/7.,.29,.35,(2*z+.29)/7.-.025,b._tone(ROCK,.14))
	b._b(0,.084,z+.395,1.98,.17,.48,ROCK)
	b._b(0,.17,z+.236,1.79,.22,.38,ROCK.lightened(.11))
func _ruin():
	# Jagged masonry, broken rafters, fallen blocks and the surviving fireplace.
	for side in [-1,1]:
		for i in 7:
			var n=(6-i if side<0 else i)/2+b.rng.randi_range(0,2)
			for j in n:
				var p=Vector3((i-3)*2.*w/7.,.62+j*.33,z*side)
				b._box(p,Vector3(2.*w/7.-.042,.305,.315),b._tone(ROCK,.18))
				b._box(Vector3(w*side,p.y,(i-3)*2.*z/7.),Vector3(.34,.302,2*z/7.-.052),b._tone(ROCK,.18))
		for q in [-1,1]:
			var a=Vector3(w*side,.25,z*q)
			var h=b._r(.65,3.8)
			b._beam(a,a+Y*h,.22,DARK)
			b._beam(a+Y*h,a+Y*(h-.26)-X*side*b._r(.36,1.3),.15,OAK)
	var at=Vector3(-w*.54,0,-z*.62)
	b._box(at+Y*1.95,Vector3(.89,3.72,.91),ROCK.darkened(.29))
	for j in 3:
		b._box(at+Vector3((j-1)*.31,3.92,-.22),Vector3(.29,b._r(.3,.57),.48),ROCK)
	b._beam(at+Y*3.47,Vector3(w*.67,.51,z*.36),.26,DARK)
	for i in 19:
		var p=Vector3(b._r(-w*.86,w*.86),b._r(.22,.6),b._r(-z*.84,z*.84))
		b._box(p,Vector3(.54,.32,.49),b._tone(ROCK,.18),Basis(Y,b._r(0,PI))*Basis(X,b._r(-.8,.8)))
	for j in 9:
		var p=Vector3(b._r(.2,w*.91),b._r(.54,1.22),z+.23)
		b._blob(p,Vector3(.34,.39,.32),b._tone(Color("648340")),5)
		b._blob(p+Y*.29,Vector3(.13,.13,.12),Color("bc76bb"),4)
func _frame():
	for side in [-1,1]:
		for i in 5:
			var x=(i-2)*w*.5
			var h=2.9 if i%2 else 3.42
			b._b(x,h*.5+.29,z*side,.16,h,.16,OAK)
			if (side==-1 or i==0) and i<4:
				for j in b.rng.randi_range(4,9):
					b._b(x+w*.25,.55+j*.22,z*side,w*.5,.204,.13,b._tone(LIGHT,.11))
		b._b(0,3.18,z*side,2.*w+.26,.25,.23,OAK)
		for y in [1.73,3.18]:
			b._b(w*side,y,0,.24,.21,2.*z+.25,LIGHT)
		for i in 3:
			var p=Vector3(w*side,.32,z*(i-1))
			b._beam(p,p+Y*3.52,.095,LIGHT)
			if i==2:continue
			b._beam(p,p+Z*z+Y*2.9,.13,OAK)
		for j in [0,1,2]:
			var base=Vector3(w*side,3.39,z*(j-1))
			if not (side==1 and j==2):b._beam(base,base-X*side*w+Y*1.63,.18,LIGHT)
	b._b(0,5.015,0,.2,.17,z*2.+.4,OAK)
	for j in 6:b._b(w*.41,2.38,z+.35-j*.247,w,.11,.239,b._tone(LIGHT))
	for i in 5:b._b(-w*.49,.47+i*.188,z-.4,1.76,.175,.42,b._tone(LIGHT,.15))
	a_ladder(Vector3(w*.55,.18,z+.59),2.7)
	for side in [-1,1]:
		b._b((w+.025)*side,1.59,z+.475,.097,3.1,.097,OAK)
		b._beam(Vector3(side*w,.44,z+.5),Vector3(0,2.83,z+.5),.084,LIGHT)
	b._b(0,2.89,z+.468,2*w,.09,.09,LIGHT)
	for i in 7:b._b(-w*.74+i*.24,2.68,z+.465,.23,.36,.069,WHITE if i%2 else trim)
func a_ladder(p,h):
	for s in [-1,1]:b._beam(p+X*s*.29,p+X*s*.29+Y*h-Z*.48,.065,LIGHT)
	for i in int(h/.265):
		var mid=p+(Y*h-Z*.48)*(i+.35)*.265/h
		b._beam(mid-X*.316,mid+X*.316,.059,OAK)
func _pane(p,span,flower):
	b._box(p,Vector3(span+.21,1.58,.13),DARK)
	b._box(p+Z*.09,Vector3(span,1.38,.075),GLASS)
	b._box(p+Z*.127+Y*.38,Vector3(span-.05,.58,.04),Color("64889b"))
	b._box(p+Z*.161,Vector3(.067,1.41,.054),OAK)
	b._box(p+Z*.161,Vector3(span,.072,.054),OAK)
	b._box(p-Y*.83+Z*.047,Vector3(span+.34,.13,.33),ROCK)
	b._box(p+Y*.834+Z*.031,Vector3(span+.32,.1,.21),LIGHT)
	for side in [-1,1]:
		for j in 3:
			b._box(p+X*(span*.5+.152+.086*j)*side+Z*.065,Vector3(.08,1.38,.076),b._tone(trim,.12))
		for j in [-1,1]:
			b._box(p+X*(span*.5+.24)*side+Z*.139+Y*.43*j,Vector3(.26,.061,.041),DARK)
	if flower:
		b._box(p-Y*.735+Z*.289,Vector3(span+.34,.226,.286),OAK)
		for j in 5:
			var at=p+X*(j-2)*.24-Y*.596+Z*.32
			b._blob(at,Vector3(.197,.141,.184),b._tone(Color("4a8244")),4)
			for k in 2:
				b._blob(at+Vector3(k*.141-.07,.122,.043),Vector3(.096,.096,.096),[Color("f27878"),WHITE,BRASS][(k+j)%3],3)
func _lantern(p):
	b._box(p+Y*.36-Z*.2,Vector3(.079,.067,.53),IRON)
	b._box(p,Vector3(.26,.377,.26),AMBER)
	for s in [-1,1]:
		for q in [-1,1]:
			b._box(p+X*s*.124+Z*q*.124,Vector3(.031,.37,.031),IRON)
	b._box(p-Y*.204,Vector3(.3,.055,.3),IRON)
	b._box(p+Y*.22,Vector3(.34,.074,.34),IRON)
	b._tube(p+Y*.25,p+Y*.38,.213,.057,BRONZE,4)
func _door():
	b._b(0,1.432,z,1.52,2.34,.24,DARK)
	for i in 7:
		b._b((i-3)*.188,1.37,z+.161,.176,2.17,.094,b._tone(trim.darkened(.24)))
	for y in [.72,2.11]:
		b._b(0,y,z+.23,1.34,.104,.074,IRON)
		for side in [-1,1]:b._b(.52*side,y,z+.29,.048,.048,.045,BRASS)
	b._b(.43,1.285,z+.276,.162,.213,.102,BRASS)
	for i in 9:
		var angle=(i-4)*PI/11
		var p=Vector3(sin(angle)*.84,2.05+cos(angle)*.69,z+.157)
		b._box(p,Vector3(.229,.284,.19),b._tone(ROCK),Basis(Z,-angle))
	for s in [-1,1]:
		var x=s*.86
		b._b(x,1.275,z+.076,.19,2.19,.25,OAK)
		for y in [.46,2.22]:b._b(x,y,z+.092,.29,.16,.29,ROCK)
		if trade not in [0,5] or w>3:_lantern(Vector3(x,1.879,z+.47))
	if trade==0 and w<3:_lantern(Vector3(-.86,1.88,z+.47))
func _storeys(n):
	for k in n:
		var y=k*3.15
		var shade=ROCK if trade==1 and k==0 else [Color("ffe1aa"),Color("eae4cd"),Color("f3dfa9"),Color("eee3cf"),Color("e9ca9e"),Color("fedca8")][trade]
		b._b(0,y+1.605,0,2*w,3.164,2*z,shade)
		for s in [-1,1]:
			for t in [-1,1]:
				b._b(s*w,y+1.607,t*z,.235,3.16,.22,DARK)
				b._b(s*w,y+.428,t*z,.316,.189,.29,OAK)
			for t in [-1,1]:
				var p=Vector3(s*w,y+1.72,.48*t*z)
				b._box(p,Vector3(.199,1.65,1.123),DARK)
				b._box(p+X*.105*s,Vector3(.067,1.46,.958),GLASS)
				b._box(p+X*.15*s,Vector3(.035,1.463,.071),OAK)
				b._box(p+X*.15*s,Vector3(.037,.074,1.071),OAK)
				b._box(p+X*.1*s-Y*.82,Vector3(.36,.091,1.37),ROCK)
				for m in [-1,1]:
					b._beam(p+Z*t*.678+X*s*.064+Y*m*1.36,p+Z*t*(z*.446)+X*s*.064,.1,OAK)
			b._b(s*w,y+1.56,0,.185,3.14,.186,OAK)
			b._b(w*.34*s,y+1.56,z,.182,3.11,.16,DARK)
			b._beam(Vector3(s*w, y+.15,z+.019),Vector3(s*w*.34,y+.81,z+.018),.115,OAK)
			b._beam(Vector3(s*w,y+3.01,z+.018),Vector3(s*w*.34,y+2.53,z+.02),.12,OAK)
			_pane(Vector3(s*w*.677,y+1.662,z+.028),clampf(w*.313,.65,1.14),trade==2 or (k>0 and trade!=1))
			# Rear elevations are visible from the river.
			var rp=Vector3(w*.54*s,y+1.688,-z)
			b._box(rp,Vector3(1.38,1.64,.147),DARK)
			b._box(rp-Z*.085,Vector3(1.205,1.49,.075),Color("64889b"))
			b._box(rp-Z*.136,Vector3(1.254,.075,.05),OAK)
			b._box(rp-Z*.14,Vector3(.074,1.59,.05),OAK)
			b._beam(Vector3(0,y+.224,-z-.01),Vector3(s*w*.29,y+2.8,-z-.01),.132,OAK)
		if k>0:_pane(Vector3(0,y+1.668,z+.028),1.05,trade in [0,2])
		b._b(0,y+1.564,-z,.17,3.13,.14,OAK)
		b._b(0,y+3.08,0,2*w+.33,.226,2*z+.33,DARK)
		b._b(0,y+2.94,0,2*w+.29,.061,2*z+.29,LIGHT)
		for j in 9:
			var x=(j-4)*.217*w
			b._b(x,y+3.02,z+.19,.14,.27,.189,OAK)
	_door()
func _striped():
	for j in 11:
		var p=Vector3(w*(j-5)*.177,2.795,z+.61)
		var cloth=WHITE if j%2 else trim
		b._box(p,Vector3(.18*w,.075,1.15),cloth,Basis(X,.307))
		b._box(p+Z*.53-Y*.254,Vector3(.179*w,.216,.074),cloth)
		for s in [-1,1]:
			b._tri(p+Z*.56-Y*.314+X*.088*w*s,p+Z*.56-Y*.314-X*.088*w*s,p+Z*.56-Y*.49,cloth)
	# Tilted baskets sit flush against the front.
	for s in [-1,1]:
		var p=Vector3(w*.69*s,.6,z+.28)
		b._box(p,Vector3(w*.5,.65,.52),DARK)
		for j in 7:
			var top=p+X*(j-3)*w*.067+Y*.37
			if trade==0:
				b._blob(top,Vector3(.081,.09,.21),b._tone(Color("df9c50")),6)
			else:
				b._tube(top,top+Y*b._r(.12,.34),.091,.066,b._tone([BRASS,trim,WHITE][j%3]),6)
func _belfry(y):
	var p=Vector3(0,y+.17,0)
	b._box(p,Vector3(1.51,.19,1.49),DARK)
	for side in [-1,1]:
		for sign_i in [-1,1]:b._box(p+Vector3(.57*side,.61,.57*sign_i),Vector3(.13,1.26,.13),LIGHT)
	b._tube(p+Y*.22,p+Y*1.03,.448,.167,BRASS,10)
	b._tube(p+Y*.24,p+Y*.32,.456,.463,BRONZE,10)
	b._box(p+Y*1.21,Vector3(1.55,.18,1.55),OAK)
	b._tube(p+Y*1.29,p+Y*2.71,1.164,.036,BLUE,4)
	b._tube(p+Y*2.68,p+Y*3.23,.071,.016,BRASS,6)
func _lookout(y):
	b._b(0,y+.093,0,2*w+.91,.336,2*z+.88,ROCK)
	for side in [-1,1]:
		for j in 6:
			b._b((j-2.5)*w*.392,y+.609,z*side,.533,.761,.42,ROCK)
			b._b(w*side,y+.609,(j-2.5)*z*.392,.39,.761,.54,ROCK)
			if j%2==0:
				b._beam(Vector3(w*side,y-.95,(j-2.43)*z*.372),Vector3((w+.373)*side,y-.029,(j-2.43)*z*.372),.17,DARK)
	var p=Vector3(0,y+.121,0)
	if level>=3:
		b._tube(p,p+Y*1.92,w*.694,w*.696,ROCK,8)
		for i in 8:
			var ang=i*PI/4
			var pos=p+Vector3(sin(ang),0,cos(ang))*w*.695+Y*.944
			b._box(pos,Vector3(.227,1.,.165),GLASS,Basis(Y,ang))
		for i in 3:
			b._tube(p+Y*(1.9+i*.6),p+Y*(2.5+i*.6),w*(.856-i*.23),w*(.56-i*.22),BLUE,8)
		b._tube(p+Y*3.7,p+Y*4.4,w*.157,.043,BLUE,8)
		b._tube(p+Y*4.3,p+Y*4.66,.092,.127,BRASS,8)
		p+=Y*4.48
	b._tube(p,p+Y*1.74,.044,.034,OAK,6)
	b._tri(p+Y*1.73,p+Y*.94,p+Y*1.29+X*1.77,trim)
	b._tri(p+Y*.94,p+Y*1.73,p+Y*1.29+X*1.77,trim)
	if level>=3:
		for s in [-1,1]:b._banner(Vector3(s*w*.66,y-.21,z+.273),.853,2.52,trim)
func _observatory(y):
	var p=Vector3(0,y+.08,0)
	b._b(0,y+.17,0,2*w+.69,.21,2*z+.71,DARK)
	var r=z*.91
	var gem_color=Color("4a9a97")
	for i in 7:
		var u=i*PI/14.
		var v=(i+1)*PI/14.
		b._tube(p+Y*(.16+r*sin(u)),p+Y*(.16+r*sin(v)),r*cos(u),maxf(.021,r*cos(v)),gem_color,24)
		for j in 12:
			var rad=X.rotated(Y,PI*j/6)
			b._beam(p+Y*(.16+r*sin(u))+rad*(r*cos(u)+.04),p+Y*(.16+r*sin(v))+rad*(r*cos(v)+.04),.054,BRASS)
	for q in [1,-1]:b._banner(Vector3(w*.667*q,y-.13,z+.261),.864,2.7,trim)
	wheel_y=y+r+1.09
	b._tube(p+Y*r,p+Y*(r+.48),.25,.25,BRASS,8)
func _sawmill(y):
	for i in 5:
		var p=Vector3(-w-.092,.55+.23*i,-.41)
		b._tube(p-Z*1.59,p+Z*1.59,.161,.156,DARK,8)
		b._tube(p+Z*1.59,p+Z*1.601,.132,.132,LIGHT,8)
	if level<3:return
	var p=Vector3(w*.8,0,z+.189)
	b._box(p+Y*(y*.5),Vector3(.233,y+.35,.228),OAK)
	b._box(p+Y*y+Z*.76,Vector3(.274,.215,2.495),LIGHT)
	b._beam(p+Y*(y-1.09),p+Y*y+Z*1.46,.154,DARK)
	b._beam(p+Y*y+Z*1.81,p+Y*3.75+Z*1.81,.031,IRON)
	b._box(p+Y*3.74+Z*1.81,Vector3(.693,.498,.53),OAK)
	for s in [-1,1]:b._box(p+Y*3.74+Z*1.81+X*.232*s,Vector3(.049,.504,.569),IRON)
func _roofline(y):
	if trade==1:
		_lookout(y)
		return
	if trade==3 and level>2:
		_observatory(y)
		return
	var ridge=w*.862
	b._roof(Y*y,w*2.,z*2.,ridge,roof)
	if trade==0 and level==4:_belfry(y+ridge)
	if trade==2 or trade in [0,4]:
		var chimney=Vector3(-w*.46,y+ridge*.741,-z*.49)
		b._box(chimney,Vector3(.57,ridge*.97,.55),ROCK)
		b._box(chimney+Y*ridge*.5,Vector3(.732,.213,.728),BRONZE)
	if trade==4:_sawmill(y)
	if trade==5 and level>=3:
		for s in [-1,1]:
			b._banner(Vector3(w*.841*s,y-.39,z+.429),.76,2.71,trim)
			b._tube(Vector3(s*w*.83,y-.01,z+.38),Vector3(s*w*.83,y+1.636,z+.38),.044,.039,BRONZE,8)
	if level>=3:
		var p=Vector3(0,y+ridge*.452,z+.179)
		b._tube(p,p+Z*.165,.478,.472,BRASS,14)
		b._tube(p+Z*.167,p+Z*.176,.411,.409,BLUE,14)
		for j in 4:
			b._box(p+Z*.19,Vector3(.066,.636,.039),BRASS,Basis(Z,PI*j/4.))
func _batch(i,stage,dims,c):
	b=Batch.new()
	b.rng.seed=4012239+i
	level=stage
	trim=c
	trade=i
	w=dims.x*.5
	z=dims.y*.5
	wheel_y=0
	sign_height=0.
	roof=[Color("ce552f"),BLUE,Color("3b6974"),BLUE,Color("b4472c"),Color("c55029")][i]
	_foundation()
	if level==0:_ruin()
	elif level==1:_frame()
	else:
		var n=level-1
		_storeys(n)
		_roofline(n*3.15)
		if trade in [0,5]:_striped()
		sign_height=3.19
		if trade==2 or level>=3:
			for side in [-1,1]:
				var p=Vector3(side*w,.35,z+.101)
				b._tube(p,p+Y*.44,.214,.294,BRONZE,8)
				for j in 6:
					var f=p+Y*b._r(.51,1.43)+X*b._r(-.23,.23)
					b._beam(p+Y*.34,f,.022,Color("365432"))
					b._blob(f,Vector3(.098,.143,.098),BRASS if j%2 else WHITE,4)
		# The nameboard has its own dark inset and raised gold frame.
		b._b(0,sign_height,z+.342,2.354,.537,.098,BRASS)
		b._b(0,sign_height,z+.405,2.312,.469,.056,Color("33282a"))
	b._done("Zimmerwerk")
	var mesh=b.get_child(0).mesh
	b.free()
	b=null
	return [mesh,sign_height,wheel_y]
func _orrery():
	if cache.has(-1):return cache[-1]
	b=Batch.new()
	b.rng.seed=12789
	b._blob(Vector3.ZERO,Vector3.ONE*.245,AMBER,9)
	for t in 3:
		var basis=Basis(X,.33+t*.91)*Basis(Z,.27+t*.94)
		for i in 24:
			var r=.474+t*.116
			var a=basis*X.rotated(Y,TAU*i/24.)*r
			var end=basis*X.rotated(Y,TAU*(i+1)/24.)*r
			b._beam(a,end,.043,BRASS)
			if i%6==0:b._blob(a,Vector3.ONE*.082,WHITE,4)
	b._done("Sternenkugel")
	cache[-1]=b.get_child(0).mesh
	b.free()
	b=null
	return cache[-1]
func house(i,stage,dims,c,title):
	if mats.is_empty():
		var shader=ShaderMaterial.new()
		shader.shader=preload("res://study.gdshader")
		mats.detail=shader
	var root=Node3D.new()
	var key=i*5+stage
	if not cache.has(key):cache[key]=_batch(i,stage,dims,c)
	var elements=cache[key]
	var m=MeshInstance3D.new()
	m.mesh=elements[0]
	m.name="Mauerwerk"
	root.add_child(m)
	var front=dims.y*.5
	if elements[1]>0.:
		var l=Label3D.new()
		l.text=title
		l.font=preload("res://Lora_700Bold.ttf")
		l.font_size=42
		l.pixel_size=.0073
		l.modulate=Color("ffe3a5")
		l.double_sided=false
		l.outline_size=4
		l.outline_modulate=Color("231619")
		l.position=Vector3(0,elements[1],front+.442)
		l.visibility_range_end=31.
		root.add_child(l)
		var lamp=OmniLight3D.new()
		lamp.name="Licht"
		lamp.position=Vector3(-.41,2.15,front+1.19)
		lamp.omni_range=6.
		lamp.light_color=Color("ffbe70")
		lamp.visible=false
		root.add_child(lamp)
	if elements[2]>0.:
		var ball=MeshInstance3D.new()
		ball.name="Kugel"
		ball.position=Y*elements[2]
		ball.mesh=_orrery()
		root.add_child(ball)
	return root
func light(g,roots):
	var dusk=1.-smoothstep(.01,.29,sin((g.s.hour-6.)*PI/12.))
	var enhanced=g.s.outdoor_detail
	var mat=mats.detail if enhanced else g.landscape.material
	mats.detail.set_shader_parameter("dusk",dusk)
	mats.detail.set_shader_parameter("rain",1. if g.s.weather in [1,3] else 0.)
	for i in roots:
		var obj=roots[i]
		obj.get_node("Mauerwerk").material_override=mat
		var marker=obj.get_node_or_null("Stadtzeichen")
		if marker!=null:marker.material_override=mat
		var lamp=obj.get_node_or_null("Licht")
		if lamp!=null:
			lamp.visible=dusk>.05 and obj.position.distance_squared_to(g.hero.position)<1600.
			lamp.light_energy=dusk*(1.21+.068*cos(g.age*4.4+i))
		var ball=obj.get_node_or_null("Kugel")
		if ball!=null:
			ball.material_override=mat
			ball.rotation.y=g.s.hour*PI/3.

# Council decorations share the house shader. One reusable batch per event,
# placed beside the threshold so doors and navigation remain unchanged.
func civic(roots,c,day):
	for i in [1,2,5]:
		var active=day<c.blocked if i==1 else c.guests>0 if i==2 else day<c.fair
		var m=roots[i].get_node_or_null("Stadtzeichen")
		if m==null and active:
			var key=100+i
			if not cache.has(key):
				b=Batch.new()
				b.rng.seed=820+i
				if i==1:_warning()
				elif i==2:_shelter()
				else:_fair()
				b._done("Stadtzeichen")
				cache[key]=b.get_child(0).mesh
				b.free()
				b=null
			m=MeshInstance3D.new()
			m.mesh=cache[key]
			m.name="Stadtzeichen"
			m.visibility_range_end=57.
			roots[i].add_child(m)
		if m!=null:m.visible=active

func _warning():
	for side in [-1,1]:
		var pole=X*side*2.39+Z*3.48
		b._tube(pole,pole+Y*4.23,.071,.052,DARK)
		b._tube(pole+Y*4.11,pole+Y*4.53,.129,0.,BRASS,6)
		var bar=pole+Y*3.98
		b._beam(bar+X*side*.17,bar-X*side*1.35,.085,BRONZE)
		var center=bar-X*side*.72
		var red=Color("ae2532")
		b._box(center-Y*.78,Vector3(1.,1.62,.061),red)
		for s in [-1,1]:
			var p=center+X*s*.46
			b._beam(p+Y*.018,p-Y*1.59,.07,BRASS)
			b._beam(center-X*s*.27-Y*.43+Z*.057,center+X*s*.27-Y*1.16+Z*.057,.072,WHITE)
		var f=center-Y*1.59+Z*.029
		b._tri(f-X*.5,f-Y*.32,f+X*.5,red)
		b._blob(center-Y*.806+Z*.105,Vector3(.158,.159,.079),BRASS)
		for j in 6:
			var post=X*side*(1.15+j*.29)+Z*3.64
			var h=b._r(.88,1.12)
			b._tube(post,post+Y*h,.15,.13,b._tone(OAK,.28),7)
			b._tube(post+Y*h,post+Y*(h+.26),.132,0.,LIGHT,7)
		for h in [.22,.74]:
			b._b(side*1.91,h,3.8,1.85,.137,.112,DARK)
			for k in [1.18,1.91,2.64]:b._b(side*k,h,3.863,.074,.071,.039,BRONZE)

func _shelter():
	var teal=Color("136560")
	var canvas=Color("f7dfb3")
	var ridge=Vector3(2.22,2.37,3.01)
	for x in [1.12,3.32]:
		b._b(x,.94,4.36,.091,1.88,.091,OAK)
		b._blob(Vector3(x,1.9,4.36),Vector3.ONE*.115,BRASS)
		b._beam(Vector3(x,1.78,4.32),ridge+Z*1.44,.075,OAK)
	for s in [-1,1]:
		var eave=ridge+X*1.21*s-Y*.54
		b._beam(eave,eave+Z*1.52,.092,teal)
		for j in 6:
			var p=ridge+Z*j*.25
			var q=eave+Z*j*.25
			var col=canvas if j%3 else teal
			b._quad(p,q,q+Z*.25,p+Z*.25,col)
			b._quad(p,p+Z*.25,q+Z*.25,q,col)
		var f=ridge+Z*1.51
		var q=f+X*1.21*s-Y*.54
		b._tri(f,q,f-Y*.54,teal)
		b._tri(f,f-Y*.54,q,teal)
		b._beam(q,f,.054,canvas)
	b._beam(ridge,ridge+Z*1.62,.102,DARK)
	b._b(2.22,2.03,4.545,.486,.075,.05,canvas)
	b._b(2.22,2.03,4.548,.076,.416,.05,canvas)
	b._b(2.22,.16,3.68,2.29,.31,1.4,DARK)
	for j in 4:
		b._b(2.22,.346,3.19+j*.316,2.23,.089,.302,LIGHT)
	for j in 3:
		var x=1.55+j*.64
		b._b(x,.478,3.709,.61,.154,1.24,canvas)
		b._b(x,.574,3.536,.575,.077,.79,teal if j!=1 else BLUE)
		b._tube(Vector3(x-.29,.631,4.1),Vector3(x+.29,.631,4.1),.126,.126,WHITE)
		for s in [-1,1]:
			var p=Vector3(x+s*.205,.631,4.1)
			b._tube(p-X*.019,p+X*.019,.134,.134,BRONZE)
	for j in 2:
		var p=Vector3(-1.68-j*.68,0,3.47)
		b._tube(p,p+Y*.52,.24,.31,BRONZE,10)
		for k in 6:
			b._blob(p+Y*b._r(.45,.65)+X*b._r(-.15,.15)+Z*b._r(-.13,.13),Vector3(.18,.13,.115),BRASS if j else WHITE)

func _fair():
	for s in [-1,1]:
		var pole=X*3.53*s+Z*4.48
		b._tube(pole,pole+Y*3.56,.075,.053,DARK)
		b._blob(pole+Y*3.59,Vector3.ONE*.152,BRASS)
		for j in 7:
			var p=Vector3(j*.504*s,2.55+j*j*.018,4.48)
			var q=Vector3((j+1)*.504*s,2.55+(j+1)*(j+1)*.018,4.48)
			b._beam(p,q,.038,BRONZE)
			var end=(p+q)*.5-Y*.48
			var col=[BRASS,Color("d15343"),Color("268974"),WHITE][j%4]
			b._tri(p,end,q,col)
			b._tri(q,end,p,col)
