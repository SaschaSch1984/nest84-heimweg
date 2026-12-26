extends Node3D
## Hand-set floor plans. Combining static vertex colours keeps each room cheap.
## X/Z metres with the party entering from the southern (+Z) door.
var bounds:Rect2
var entry:Vector2
var points:Dictionary={}
var foes:Array[Vector2]=[]
var hx:float
var hz:float
var sky:float
var theme:String
var tier:=0
var accent:=Color("c39148")
var marble:=Color("7d7784")
var stone:=Color("473b49")
var plaster:=Color("caa983")
var glow:=StandardMaterial3D.new()
var pulses:Array[Node3D]=[]
var elapsed:=0.0
const IVORY=Color("f4dcb3")
const LEAF=Color("479165")
const FLAME=Color("ffb03d")
const FUZZ=Color("998075")
const SILVER=Color("94a6b0")
const IRON=Color("383446")
const OXBLOOD=Color("852936")
const BLUE=Color("215882")
const MOSS=Color("46765e")
const PINE=Color("273b36")
const WINE=Color("652c42")
const STEEL=Color("4e5872")
var obstacles: Array[Rect2] = []
var rng := RandomNumberGenerator.new()
var verts := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var material := StandardMaterial3D.new()
var origin := Vector3.ZERO
var orient := Basis.IDENTITY
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const OAK := Color("75402f")
const BEAM := Color("533238")
const BOARD := Color("b47446")
const SLATE := Color("345170")
const GOLD := Color("edae42")
const STONE := Color("a99f92")
const CHALK := Color("edcd96")
const TILE := Color("ce5329")
const INK := Color("181528")
const BRASS := Color("b68553")

func _space(x:float=0,z:float=0,rot:float=0,y:float=0) -> void:
	origin = Vector3(x,y,z)
	orient = Basis(Y,rot)

func _done(title:String,illuminated:bool=false) -> void:
	_space()
	if verts.is_empty(): return
	var mesh := ArrayMesh.new()
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = verts
	a[Mesh.ARRAY_NORMAL] = normals
	a[Mesh.ARRAY_COLOR] = colors
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_material(0,glow if illuminated else material)
	var model := MeshInstance3D.new()
	model.name = title
	model.mesh = mesh
	model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(model)
	verts = PackedVector3Array()
	normals = PackedVector3Array()
	colors = PackedColorArray()

func _block(x:float,z:float,w:float,d:float) -> void:
	var p := origin+orient*Vector3(x,0,z)
	var size := (orient*Vector3(w,0,d)).abs()
	obstacles.append(Rect2(p.x-size.x*0.5,p.z-size.z*0.5,size.x,size.z))

func _r(a:float,b:float) -> float: return rng.randf_range(a,b)
func _tone(c:Color,amount:float=0.07) -> Color:
	var k := _r(1-amount,1+amount)
	return Color(c.r*k,c.g*k,c.b*k)

func _tri(a:Vector3,b:Vector3,c:Vector3,col:Color) -> void:
	var n := orient * (b-a).cross(c-a).normalized()
	verts.append(origin + orient * a)
	verts.append(origin + orient * c)
	verts.append(origin + orient * b)
	normals.append(n)
	normals.append(n)
	normals.append(n)
	colors.append(col)
	colors.append(col)
	colors.append(col)

func _quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color) -> void:
	_tri(a,b,c,col)
	_tri(a,c,d,col)

func _face(p:Vector3,u:Vector3,v:Vector3,c:Color) -> void:
	_quad(p-u-v,p+u-v,p+u+v,p-u+v,c)

func _box(p:Vector3,size:Vector3,color:Color,axis:Basis=Basis.IDENTITY) -> void:
	var x := axis.x*size.x*0.5
	var y := axis.y*size.y*0.5
	var z := axis.z*size.z*0.5
	_face(p+z,x,y,color)
	_face(p-z,y,x,color)
	_face(p+x,y,z,color)
	_face(p-x,z,y,color)
	_face(p+y,z,x,color)
	if p.y-y.length()>0.03: _face(p-y,x,z,color)

func _b(x:float,y:float,z:float,w:float,h:float,d:float,c:Color) -> void:
	_box(Vector3(x,y,z),Vector3(w,h,d),c)

func _beam(a:Vector3,b:Vector3,size:float,c:Color) -> void:
	var axis := (b-a).normalized()
	var v := axis.cross(X if absf(axis.y)>0.98 else Y).normalized()
	_box((a+b)*0.5,Vector3(size,a.distance_to(b),size),c,Basis(v,axis,v.cross(axis)))

func _tube(a:Vector3,b:Vector3,r:float,s:float,c:Color,n:int=8) -> void:
	var dir := (b-a).normalized()
	var u := dir.cross(X if absf(dir.y)>.96 else Y).normalized()
	var v := dir.cross(u)
	var prev := u
	for i in range(1,n+1):
		var angle := TAU*float(i)/n
		var q := u*cos(angle)+v*sin(angle)
		_tri(a+r*prev,a+r*q,b+s*q,c)
		if s>0:
			_tri(a+r*prev,b+s*q,b+s*prev,c)
			_tri(b,b+s*prev,b+s*q,c)
		if a.y>.02: _tri(a,a+r*q,a+r*prev,c)
		prev=q

func _blob(p:Vector3,size:Vector3,c:Color,n:int=6) -> void:
	var top := p+Y*size.y
	var bottom := p-Y*size.y
	var a := p+size*Vector3(.88,.4,0)
	var b := p+size*Vector3(.8,-.4,.28)
	var first_a := a
	var first_b := b
	for i in range(1,n+1):
		var angle:=TAU*float(i)/n
		var v:=p+size*Vector3(.89*cos(angle),_r(.29,.55),-.89*sin(angle))
		var w:=p+size*Vector3(.93*cos(angle-.32),_r(-.61,-.28),-.93*sin(angle-.32))
		if i==n:
			v=first_a
			w=first_b
		_tri(a,v,top,_tone(c.lightened(.06)))
		_tri(a,b,v,_tone(c))
		_tri(v,b,w,_tone(c))
		_tri(w,b,bottom,c.darkened(.13))
		a=v
		b=w

func _disc(p:Vector3,r:float,d:float,c:Color,steps:int=12) -> void:
	var old:=p+X*r
	for i in range(1,steps+1):
		var k:=i*TAU/steps
		var next:=p+Vector3(cos(k)*r,0,-sin(k)*d)
		_tri(p,old,next,c)
		old=next

func _banner(p:Vector3,w:float,h:float,col:Color) -> void:
	_box(p,Vector3(w*1.25,.1,.11),BRASS)
	_box(p-Y*h*.41,Vector3(w,.82*h,.07),col)
	for side:int in [-1,1]:
		var corner := p+X*side*w*.5
		_box(corner-Y*h*.405,Vector3(.055,.81*h,.082),GOLD)
		var a:=p-Y*h*.82
		_tri(a+X*w*.5*side,a-X*w*.5*side,p-Y*h,col)
		var center:=p-Y*h*.39+Z*side*.043
		_box(center,Vector3(w*.42,w*.42,.023),GOLD,Basis(Z,PI/4))
		_box(center+Z*.013*side,Vector3(w*.24,w*.24,.022),col,Basis(Z,PI/4))

func _rose(p:Vector3,r:float,horizontal:Vector3) -> void:
	var u:=horizontal
	var v:=Y
	var n:=u.cross(v)
	var mid:=p+Y*r*.21
	var line:=Color("8f98a2")
	for k in 6:
		var theta:=TAU*k/6.
		var dir:=u*cos(theta)+v*sin(theta)
		var prev:=dir.cross(n)
		var a:=mid+dir*.435*r
		_tube(a,a+n*.035*r,.356*r,.344*r,line,7)
		_tube(a+n*.036*r,a+n*.047*r,.28*r,.275*r,INK,7)
		var b:=mid+dir*.26*r+prev*r*.15+n*r*.05
		_tube(b,b+n*.015*r,.17*r,.169*r,INK,5)
	_tube(mid+n*r*.063,mid+n*r*.087,.27*r,.236*r,line,7)
	_tube(mid+n*r*.088,mid+n*r*.099,.203*r,.196*r,INK,6)
	_beam(mid-Y*.21*r,p-Y*.98*r,r*.098,INK)
	for s:int in [-1,1]:
		var stem:=p-Y*r*.83
		var tip:=p+u*s*r*.57-Y*.51*r
		var b:=stem+u*s*r*.34
		var a:=stem+u*s*.18*r+Y*.25*r
		if s==1: _quad(stem,b,tip,a,INK)
		else: _quad(stem,a,tip,b,INK)

var luminous:Array=[]
var fire:Array=[]
var lights:Array=[]
const LAVA=Color("f46220")
const RGOLD=Color("d9b469")

func _begin_room(id:String) -> void:
	theme=id
	rng.seed=29104+absi(id.hash())
	for mat in [material,glow]:
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.roughness=.94
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED

var eddy:=Vector2.ZERO
var mineral:=Vector2.ZERO
var shift_cycle:=0
func build(id:String,_cycle:int=0) -> void:
	shift_cycle=_cycle
	_begin_room(id)
	match theme:
		"karst","quell":preload("res://change_shapes.gd").new().build(self,shift_cycle)
		"rosen": _manor()
		"gilde": _guildhouse()
		"aula": _academy()
		"echo": _memory()
		"schmiede": _smith()
		"taverne": _inn()
		"haus": _home()
		"wagen": _coach()
		_: 
			tier=clampi(id.substr(1).to_int(),1,10)
			_dungeon()
	_finish_room()

func _finish_room() -> void:
	_done("Ausstattung")
	for o in luminous:
		match o[0]:
			0: _box(o[1],o[2],o[3],o[4])
			1: _tube(o[1],o[2],o[3],o[4],o[5],o[6])
			2: _blob(o[1],o[2],o[3],5)
	_done("Licht",true)
	luminous.clear()
	_add_flares()
	_bake_auras()
	set_process(not pulses.is_empty() or not lights.is_empty() or not moving_parts.is_empty())
	
func _process(delta:float) -> void:
	elapsed+=delta
	for part in moving_parts:
		match part[2]:
			"clock":part[0].rotation.z=.39*sin(elapsed*part[1])
			"gear":part[0].rotation.z=elapsed*part[1]
			"ring":part[0].rotation.y=elapsed*part[1]
	for i in pulses.size():
		var pulse:Node3D=pulses[i]
		var phase:=elapsed*7+i*2.7
		pulse.scale.y=1+.13*sin(phase)+.1*sin(3*phase)
		pulse.rotation.z=.09*cos(phase*1.6)
	for i in lights.size():
		var info:Array=lights[i]
		var t:=elapsed*6.+i*2.75
		info[0].light_energy=info[1]*(1.+.037*sin(t)+.024*sin(2.7*t))

func _abs(p:Vector3)->Vector3:
	return origin+orient*p
func _lit(p:Vector3,size:Vector3,c:Color,rot:=Basis.IDENTITY)->void:
	luminous.append([0,_abs(p),size,c,orient*rot])
func _tube_lit(a:Vector3,b:Vector3,r:float,s:float,c:Color,n:=8)->void:
	luminous.append([1,_abs(a),_abs(b),r,s,c,n])
func _torch(p:Vector3,r:=.25)->void:
	_aura(p+Y*r,r*5.8,Color("ff872d"),.75)
	_tube(p-Y*.93,p,.045,.098,OAK)
	_tube(p-Y*.16,p,.1,.18,INK)
	_tube(p-Y*.05,p+.01*Y,.18,.18,BRASS)
	fire.append([_abs(p),r])
func _add_flares()->void:
	if fire.is_empty():return
	for i in 6:
		var a:=TAU*i/6
		var b:=TAU*(i+1)/6
		var p:=Vector3(.58*cos(a),.24,.58*sin(a))
		var q:=Vector3(.58*cos(b),.24,.58*sin(b))
		_tri(p,Y*2.2+X*.21,q,Color("ffb12b") if i%2 else Color("ff8820"))
		_tri(Vector3.ZERO,p,q,Color("fff3a5"))
	_tube(Y*.15,Y*1.57-X*.6,.38,.01,Color("ffe678"),5)
	_done("Flamme",true)
	var first:=get_child(-1) as MeshInstance3D
	for i in fire.size():
		var f:=first if i==0 else first.duplicate() as MeshInstance3D
		if i!=0:add_child(f)
		var parent:=Node3D.new()
		add_child(parent)
		remove_child(f)
		parent.add_child(f)
		f.scale=Vector3.ONE*fire[i][1]
		parent.position=fire[i][0]
		pulses.append(parent)
	fire.clear()
func _light(p:Vector3,c:Color,power:float,reach:float,fluctuate:=false)->void:
	var l:=OmniLight3D.new()
	l.omni_range=reach
	l.light_color=c
	l.light_energy=power
	l.omni_attenuation=1.03
	l.position=_abs(p)
	l.light_specular=.0
	l.shadow_enabled=false
	add_child(l)
	if fluctuate: lights.append([l,power])

func _lamp(p:Vector3)->void:
	_aura(p,1.69,Color("ffb64e"),.44)
	_lit(p,Vector3(.31,.52,.31),Color("ffde89"))
	_box(p-Y*.32,Vector3(.42,.12,.42),INK)
	_box(p+Y*.29,Vector3(.43,.11,.43),INK)
	_tube(p+Y*.34,p+Y*.59,.31,.05,BRASS,4)
	for sx:int in [-1,1]:
		for sz:int in [-1,1]:
			_box(p+Vector3(sx*.145,0,sz*.145),Vector3(.038,.56,.038),BRASS)

func _crown(x:float,z:float,r:float,drop:float)->void:
	_space(x,z)
	var p:=Y*(sky-drop)
	var top:=Y*(sky-.10)
	_tube(top,p+.14*Y,.075,.075,INK)
	for j in 8:
		var a:=p+X.rotated(Y,PI*j/4)*r
		var b:=p+X.rotated(Y,PI*(j+1)/4)*r
		_beam(a,b,.12,BRASS)
		if j%2==0:
			_beam(a,top,.046,IRON)
			_beam(a,p,.05,BRASS)
		_tube(a,a+.29*Y,.07,.07,IVORY)
		_tube_lit(a+.30*Y,a+.57*Y,.067,.002,Color("fff096"),6)
	_lamp(p-.45*Y)
	_light(p-Y,Color("ffc175"),1.24,10,true)
	_space()

func _floor_shadow(x:float,z:float,w:float,d:float)->void:
	_face(Vector3(x,.026,z),Z*(d+.1)*.5,X*(w+.1)*.5,Color("302738"))
func _platform(x:float,z:float,w:float,d:float,level:float,c:Color)->void:
	_face(Vector3(x,level,z),Z*d*.5,X*w*.5,c)
func _carpet(x:float,z:float,w:float,d:float,c:Color)->void:
	_space(x,z)
	_platform(0,0,w,d,.009,c.darkened(.44))
	_platform(0,0,w-.11,d-.11,.012,RGOLD)
	_platform(0,0,w-.2,d-.2,.015,c)
	for s:int in [-1,1]:
		_platform(s*(w*.5-.25),0,.05,d-.4,.019,RGOLD)
		_platform(0,s*(d*.5-.25),w-.4,.05,.019,RGOLD)
	for i in maxi(1,int(d/2)):
		_box(Vector3(0,.019,(i+.5)*d/maxi(1,int(d/2))-d/2.),Vector3(.82,.004,.82),c.lightened(.11),Basis(Y,PI*.25))
		_box(Vector3(0,.022,(i+.5)*d/maxi(1,int(d/2))-d/2.),Vector3(.67,.004,.67),c,Basis(Y,PI*.25))
	_space()

func _shell(x:float,z:float,h:float,colour:Color,brick:=false)->void:
	hx=x
	hz=z
	sky=h
	accent=colour
	bounds=Rect2(-x,-z,2*x,2*z)
	entry=Vector2(0,z-(6. if tier else 5.))
	_space()
	# The ceiling and floor are one-sided, so cameras near lintels stay usable.
	_face(Y*sky,X*(hx+.4),Z*(hz+.4),stone.darkened(.53) if tier else BEAM.darkened(.37))
	_platform(0,0,hx*2+.1,hz*2+.1,-.034,stone.darkened(.4) if brick else BEAM)
	var wd:=1.52 if brick else 3.21
	var zd:=1.31 if brick else .54
	var colour0:=stone if brick else (Color("675548") if theme=="wagen" else Color("995f3e"))
	var z0:=-hz
	while z0<hz-.001:
		var x0:=-hx
		var d:=minf(zd,hz-z0)
		var count:=0
		while x0<hx-.001:
			var w:=minf(wd*_r(.31,.81) if not count else wd,hx-x0)
			_platform(x0+w/2.,z0+d/2.,maxf(.001,w-.017),maxf(.001,d-.016),0,_tone(colour0,.18))
			x0+=w
			count+=1
		z0+=d
	_done("Grund")
	for j in 4:
		var center:Vector3=[-Z*hz,-X*hx,Z*hz,X*hx][j]
		var length:float=2*(hx if j%2==0 else hz)
		_space(center.x,center.z,j*PI*.5)
		_block(0,-.12,length+.25,.32)
		if tier>0:
			_stone_wall(length)
			continue
		var hull:=theme=="wagen"
		_b(0,h/2.,-.10,length,h,.2,IRON if hull else plaster)
		_b(0,.52,0,length,1.04,.17,IRON if hull else BEAM)
		_b(0,.1,.05,length,.17,.22,INK if hull else OAK)
		_b(0,1.04,.09,length,.14,.12,BRASS if hull else BOARD)
		_b(0,h-.23,.08,length,.43,.27,BEAM)
		_b(0,h-.51,.08,length,.11,.26,BRASS)
		var bays:=maxi(1,roundi(length/(3. if hull else 4.5)))
		var space:=length/bays
		for i in bays:
			var xx:float=-length*.5+space*i
			var cc:=xx+space*.5
			_b(xx,h/2.,.09,.205,h,.235,STEEL if hull else BEAM)
			if not hull and j%2:
				_beam(Vector3(xx,h-1.6,.12),Vector3(xx+1.15,h-.46,.12),.205,BEAM)
				_beam(Vector3(xx+space,h-1.6,.12),Vector3(xx+space-1.15,h-.46,.12),.205,BEAM)
			if j%2 and (hull or i%2==0):
				_window(cc,1.85 if hull else 2.45,1.52 if hull else 1.79,1.04 if hull else 2.42)
			elif j==0 and not hull and absf(cc)>3.3 and i%2==0:
				_window(cc,3.8,1.63,2.4)
			elif not hull and absf(cc)>2.35:
				_lamp(Vector3(cc,2.58,.29))
		if j==2:_door(0,0,hull)
	_space()
	var n:=maxi(1,int(hz*.38))
	for i in n:
		var zz:=(i+.5)*2*hz/n-hz
		_b(0,h-.27,zz,2*hx,.36,.33,IRON if tier else BEAM)
		if not tier and theme!="wagen":
			for s:int in [-1,1]:
				_beam(Vector3(s*hx,h-2.4,zz),Vector3(s*(hx-2.55),h-.33,zz),.27,BEAM)
	_done("Gewölbe")
func _door(x:float,z:float,hull:bool)->void:
	_block(x,z+.20,3.54,.56)
	var p:=Vector3(x,0,z)
	_box(p+Y*1.74+Z*.13,Vector3(3.35,3.53,.32),INK)
	for i in 10:
		var a:=p+X*((i-4.5)*.284)+Z*.33
		_box(a+Y*1.65,Vector3(.265,3.3,.1),STEEL if hull else _tone(OAK))
	for s:int in [-1,1]:
		_box(p+Vector3(.74*s,.4,.415),Vector3(1.38,.13,.09),BRASS)
		_box(p+Vector3(.74*s,2.72,.415),Vector3(1.38,.12,.09),BRASS)
		_blob(p+Vector3(.19*s,1.4,.51),Vector3(.09,.09,.09),GOLD)
		_lamp(p+Vector3(2.*s,2.48,.29))
	_lit(p+Vector3(0,3.69,.2),Vector3(.33,.33,.13),GOLD,Basis(Z,.25*PI))

func _window(x:float,y:float,w:float,h:float)->void:
	var middle:=Vector3(x,y,.10)
	_box(middle,Vector3(w+.24,h+.24,.21),BEAM)
	_lit(middle+.115*Z,Vector3(w,h,.026),Color("a7d6e2") if theme!="taverne" else Color("ffd083"))
	for i in [-1,0,1]:
		_box(middle+Z*.15+X*i*w*.48,Vector3(.067,h,.061),OAK)
		_box(middle+Z*.15+Y*i*h*.48,Vector3(w,.067,.061),OAK)
	_box(middle+Z*.18-Y*(h*.5+.083),Vector3(w+.41,.13,.52),BOARD)
	if h>1.3:
		for s:int in [-1,1]:
			_beam(middle+Z*.19,middle+Z*.19+Vector3(w*.48*s,h*.48,0),.049,BRASS)
			_box(middle+.19*Z+X*s*(w*.5+.20),Vector3(.32,h+.43,.29),accent)
			_box(middle+.24*Z+X*s*(w*.5+.20)-Y*h*.2,Vector3(.34,.14,.32),GOLD)

func _divide(x:float,z:float,length:float,rot:float,gap:=4.6)->void:
	_space(x,z,rot)
	var side:=(length-gap)*.5
	for s:int in [-1,1]:
		var at:=s*(gap+side)*.5
		_block(at,0,side,.36)
		_b(at,sky*.5,0,side,sky,.31,plaster)
		_b(at,.55,0,side,1.1,.42,OAK)
		_b(at,1.1,0,side,.11,.55,BOARD)
		_b(s*gap*.5,sky*.5,0,.36,sky,.51,BEAM)
		_beam(Vector3(s*gap*.5,3.15,0),Vector3(s*(gap*.5-1.0),4.09,0),.3,BEAM)
		_b(s*gap*.5,.75,0,.42,.3,.53,BRASS)
	_b(0,(4.+sky)*.5,0,gap,sky-4.,.29,plaster)
	_b(0,4.,0,gap,.29,.45,BEAM)
	_b(0,4.24,0,length,.13,.38,BOARD)
	_space()

# A single additive draw call softens the candle and crystal highlights in
# Compatibility mode. Depth testing keeps lights behind solid walls hidden.
var aura_parts:Array=[]
func _aura(p:Vector3,radius:float,c:Color,power:float)->void:
	aura_parts.append([_abs(p),radius,Color(c,power)])

func _bake_auras()->void:
	if aura_parts.is_empty():return
	var gradient:=Gradient.new()
	gradient.offsets=PackedFloat32Array([0.,.26,.62,1.])
	gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.48),Color(1,1,1,.082),Color(1,1,1,0)])
	var texture:=GradientTexture2D.new()
	texture.gradient=gradient
	texture.width=64
	texture.height=64
	texture.fill=GradientTexture2D.FILL_RADIAL
	texture.fill_from=Vector2(.5,.5)
	texture.fill_to=Vector2(1.,.5)
	var soft:=StandardMaterial3D.new()
	soft.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	soft.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	soft.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	soft.vertex_color_use_as_albedo=true
	soft.vertex_color_is_srgb=true
	soft.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	soft.billboard_keep_scale=true
	soft.albedo_texture=texture
	var quad:=QuadMesh.new()
	quad.size=Vector2(2.,2.)
	quad.material=soft
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=quad
	batch.use_colors=true
	batch.instance_count=aura_parts.size()
	for i in aura_parts.size():
		var a:Array=aura_parts[i]
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*a[1]),a[0]))
		batch.set_instance_color(i,a[2])
	var v:=MultiMeshInstance3D.new()
	v.name="Lichtschein"
	v.multimesh=batch
	v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(v)
	aura_parts.clear()
func _shelf(x:float,z:float,rot:float,kind:String,w:=3.6)->void:
	_space(x,z,rot)
	_block(0,0,w,.69)
	_b(0,1.62,-.3,w,3.24,.11,BEAM)
	_floor_shadow(0,0,w,.88)
	for s:int in [-1,1]:
		_b(w*.5*s,1.66,0,.13,3.32,.68,OAK)
		_b(w*.5*s,3.05,.34,.18,.27,.11,BRASS)
	_b(0,3.34,0,w+.34,.16,.9,BOARD)
	for row in 5:
		var y:=.19+row*.63
		_b(0,y,0,w,.11,.73,BOARD)
		if kind=="books":
			for j in int((w-.13)/.18):
				var u:=_r(.33,.56)
				var px:=.19-w*.5+.18*j
				var c:Color=[WINE,SLATE,INK,LEAF,OAK,BLUE,OXBLOOD,BRASS][rng.randi()%8]
				_b(px,y+u*.5+.05,0,.168,u,.41,c)
				_b(px,y+.11,.207,.16,.035,.02,BRASS)
				if j%3:_b(px,y+.30,.207,.13,.06,.02,IVORY)
		elif kind=="pantry":
			for j in int((w-.2)/.36):
				var xx:=.24-w*.5+j*.36
				_bottle(Vector3(xx,y+.05,.05),[MOSS,WINE,Color("417790"),BRASS][(row+j/3)%4],_r(.72,1.13))
		else:
			for j in 3:
				_box(Vector3((j-1)*w*.30,y+.26,0),Vector3(w*.24,.41,.42),_tone(FUZZ))
				_b((j-1)*w*.30,y+.27,.22,.33,.13,.022,IVORY)
	_space()

func _bottle(p:Vector3,c:Color,r:float)->void:
	_tube(p,p+.31*Y*r,.12*r,.105*r,c,6)
	_tube(p+.31*Y*r,p+.37*Y*r,.105*r,.049*r,c,6)
	_tube(p+.37*Y*r,p+.49*Y*r,.048*r,.048*r,c,6)
	_tube(p+.49*Y*r,p+.52*Y*r,.056*r,.056*r,BRASS,6)
func _seat(p:Vector3,back:float,c:Color)->void:
	for s:int in [-1,1]:
		_box(p+Y*.23+X*s*.28+Z*back*.26,Vector3(.085,.46,.085),BEAM)
		_box(p+Y*.23+X*s*.28-Z*back*.26,Vector3(.085,.46,.085),BEAM)
	_box(p+Y*.49,Vector3(.73,.15,.68),OAK)
	_box(p+Y*.59,Vector3(.65,.095,.64),c)
	_box(p+Y*.91+Z*back*.33,Vector3(.72,.91,.12),OAK)
	_box(p+Y*1.03+Z*back*.26,Vector3(.56,.54,.07),c)
	_box(p+Y*1.345+Z*back*.33,Vector3(.77,.073,.15),BRASS)
func _paper(p:Vector3,rot:float=0.)->void:
	var r:=Basis(Y,rot)
	_box(p+Y*.013,Vector3(.49,.019,.7),IVORY,r)
	for i in 5:
		_box(p+Y*.026+r*Z*(i*.071-.22),Vector3(_r(.22,.38),.006,.013),OAK,r)
	_tube(p+Y*.035+r*(X*.11+Z*.19),p+Y*.052+r*(X*.11+Z*.19),.062,.062,OXBLOOD)
func _candle(p:Vector3)->void:
	_tube(p,p+.07*Y,.14,.12,BRASS)
	_tube(p+.07*Y,p+.34*Y,.082,.08,IVORY)
	_tube_lit(p+.34*Y,p+.56*Y,.063,.0,Color("ffde82"))
func _table(x:float,z:float,w:float,d:float,style:String,rot:=0.)->void:
	_space(x,z,rot)
	var seats:=style in ["meal","beer"]
	_block(0,0,w,d+1.53 if seats else d)
	_floor_shadow(0,0,w,d)
	for s:int in [-1,1]:
		for t:int in [-1,1]:
			_b((w*.5-.18)*s,.42,(d*.5-.17)*t,.19,.85,.19,BEAM)
	_b(0,.84,0,w,.16,d,OAK)
	_b(0,.93,0,w+.03,.07,d+.03,BOARD)
	if style=="map":
		_b(0,.98,0,w*.85,.025,d*.74,IVORY)
		for j in 8:
			var v:=Vector3(_r(-w*.32,w*.32),1.01,_r(-d*.26,d*.26))
			_disc(v,.29,.26,_tone(LEAF),5)
			_tube(v,v+.25*Y,.041,.045,OAK)
			_box(v+Y*.24+X*.09,Vector3(.23,.12,.02),OXBLOOD)
	elif style=="desk":
		_paper(Vector3(.21,.97,.07),.19)
		_paper(Vector3(-.6,.97,-.06),-.11)
		_candle(Vector3(w*.5-.27,.97,.055))
		for j in 3:_b(.78,1.025+j*.11,-.23,.46,.1,.59,_tone(SLATE))
	elif style=="meal" or style=="beer":
		var n:=maxi(1,floori(w/1.14))
		var fabric:=accent if style=="meal" else OAK
		for i in n:
			var xx:=(i+.5)*w/n-w*.5
			for s:int in [-1,1]:
				_seat(Vector3(xx,0,(d*.5+.47)*s),s,fabric)
				var p:=Vector3(xx,.97,(d*.5-.36)*s)
				if style=="meal":
					_tube(p,p+.031*Y,.24,.264,IVORY,12)
					_blob(p+Y*.102,Vector3(.14,.085,.134),_tone(TILE),5)
					_tube(p+X*.34,p+X*.34+Y*.22,.071,.089,SILVER,6)
				else:
					_tube(p,p+Y*.23,.109,.108,BEAM)
					_tube(p+Y*.21,p+Y*.24,.11,.11,BRASS)
					_tube(p+Y*.25,p+Y*.265,.101,.101,IVORY)
			if i%2==0:_candle(Vector3(xx,.97,0))
			else:_bottle(Vector3(xx,.97,0),MOSS,1.2)
	elif style=="cook":
		for j in 8:
			var p:=Vector3(_r(-w*.41,w*.41),1.106,_r(-d*.33,d*.33))
			_blob(p,Vector3(.21,.15,.23),_tone(Color("d38639")) if j%2 else _tone(Color("c83522")))
	_space()
func _barrel(x:float,z:float,r:=.61)->void:
	_space(x,z)
	_block(0,0,r*1.86,r*1.86)
	_tube(Vector3.ZERO,Y*r,.86*r,r,BOARD,12)
	_tube(Y*r,Y*r*2.08,r,.86*r,OAK,12)
	for t in [.14,1.,1.76]:
		var radius:float=(1.03-.11*absf(1.-t))*r
		_tube(Y*r*t,Y*r*(t+.14),radius,radius,IRON,12)
	_space()
func _bed(x:float,z:float,rot:float,c:Color,bunk:=false)->void:
	_space(x,z,rot)
	var k:=1.13 if bunk else 1.65
	var d:=2.42 if bunk else 2.8
	_block(0,0,k,d)
	_floor_shadow(0,0,k,d)
	for s:int in [-1,1]:
		for t:int in [-1,1]:
			var h:=.51 if bunk else 1.04
			_b(s*(k*.5-.068),h*.5,t*(d*.5-.068),.12,h,.12,OAK)
			_blob(Vector3(s*(k*.5-.068),h,t*(d*.5-.068)),Vector3(.105,.118,.105),BRASS)
	_b(0,.49,0,k,.23,d,BEAM)
	_b(0,.70,0,k-.1,.22,d-.11,IVORY)
	_b(0,.85,.37,k-.03,.13,d-.96,c)
	_b(0,.92,-.27,k,.06,.21,c.lightened(.47))
	_b(0,.92,.87,k,.052,.086,RGOLD)
	_b(0,.854,-d*.29,k*.74,.173,.56,CHALK)
	if not bunk:_b(0,.88,-d*.48,k,1.54,.12,BEAM)
	_space()
func _hearth(x:float,z:float,rot:float,big:=false)->void:
	_space(x,z,rot)
	_block(0,0,4.2,1.6)
	var col:=STEEL if big else STONE
	_b(0,sky*.5,-.35,2.4,sky,.76,stone)
	_b(0,1.,0,3.9,2.,.76,INK)
	_b(0,.08,.23,4.5,.16,1.27,col)
	for s:int in [-1,1]:
		for i in 5:
			_b(1.69*s,.26+i*.46,.24,.69,.43,1.16,_tone(col))
	_b(0,2.36,.21,4.23,.39,1.14,col)
	_b(0,2.60,.26,4.52,.14,1.26,OAK if not big else IRON)
	_b(0,2.77,.15,3.55,.18,.86,col)
	for j in 7:
		var p:=Vector3((j-3)*.33,.23,.54)
		_tube(p-X*.26,p+X*.29+Y*_r(.05,.27),.133,.118,BEAM,6)
		fire.append([_abs(p+Y*.13),_r(.26,.65)])
	_lit(Vector3(0,.20,.54),Vector3(2.07,.08,.56),LAVA)
	_aura(Vector3(0.,.88,.94),2.72,Color("ff832b"),.65)
	_light(Vector3(0,1.18,1.53),Color("ff8437"),2.4 if big else 1.86,8.,true)
	_space()

func _plant(x:float,z:float)->void:
	_space(x,z)
	_block(0,0,.8,.8)
	_tube(Vector3.ZERO,Y*.68,.28,.45,TILE)
	_tube(Y*.57,Y*.66,.46,.46,BRASS)
	for j in 9:
		var v:=Vector3(_r(-.41,.41),_r(1.,1.7),_r(-.42,.42))
		_tube(Y*.61,v,.024,.016,MOSS,4)
		_blob(v,Vector3(.19,.27,.21),_tone(LEAF if j%4 else OXBLOOD),5)
	_space()
func _box_loot(x:float,z:float,w:float,c:Color)->void:
	_space(x,z)
	_block(0,0,w+.14,1.)
	_floor_shadow(0.,0.,w,1.)
	_b(0,.35,0,w,.68,.91,BEAM)
	_b(0,.45,0,w+.02,.53,.96,c)
	_b(0,.85,0,w,.31,.89,OAK)
	for s:int in [-1,1]:_b(s*w*.34,.57,0,.154,1.,.992,BRASS)
	_b(0,.71,0,w+.07,.11,1.,GOLD)
	_b(0,.58,.52,.33,.43,.09,BRASS)
	_lit(Vector3(0,.64,.576),Vector3(.136,.136,.046),GOLD,Basis(Z,.25*PI))
	_space()
func _rocking_horse(x:float,z:float)->void:
	_space(x,z)
	_block(0,0,1.77,.8)
	for s:int in [-1,1]:
		for t:int in [-1,1]:
			_beam(Vector3(.5*s,.085,t*.24),Vector3(.34*s,.62,t*.16),.097,INK)
			_beam(Vector3(.49*s,.085,t*.24),Vector3(.87*s,.23,t*.24),.108,OAK)
		_b(0,.085,.24*s,1.12,.10,.118,OAK)
	_blob(Vector3(0,.68,0),Vector3(.70,.27,.25),INK)
	_box(Vector3(.41,.89,0),Vector3(.26,.64,.29),INK,Basis(Z,-.31))
	_box(Vector3(.61,1.21,0),Vector3(.48,.22,.21),INK,Basis(Z,-.26))
	_b(-.092,.894,0,.47,.085,.50,OXBLOOD)
	for s:int in [-1,1]:
		_blob(Vector3(.587,1.25,s*.11),Vector3(.041,.041,.045),BRASS,4)
		_tube(Vector3(.462,1.26,.071*s),Vector3(.42,1.45,.09*s),.052,.008,INK,4)
	_beam(Vector3(-.44,.72,0),Vector3(-.73,.42,0),.128,INK)
	_space()

func _manor()->void:
	_shell(21,15,7.6,OXBLOOD)
	points={"elian":Vector2(12,-10),"alva":Vector2(17,-10),"mareva":Vector2(-12,10),"rike":Vector2(-13,-6),"elin":Vector2(-17,-8),"hasko":Vector2(-3,6),"elou":Vector2(15,9),"sabela":Vector2(12,5),"kuno":Vector2(15,-5),"birk":Vector2(4,7),"mats":Vector2(0,-9),"hannes":Vector2(-17,5),"archive":Vector2(-16,10),"kitchen":Vector2(-12,-11),"library":Vector2(18,4)}
	# Two traversable side wings with a dining hall between them.
	for s:int in [-1,1]:
		_divide(14*s,0,14,0.)
		for t:int in [-1,1]:_divide(7*s,t*7.5,15,PI*.5)
	_carpet(0,0,3.8,26,OXBLOOD)
	_crown(0,-4,1.67,2.4)
	_crown(0,7,1.67,2.4)
	_hearth(0,-14,0.)
	_b(0,4.59,-13.68,3.03,3.34,.19,BRASS)
	_b(0,4.59,-13.54,2.87,3.2,.19,Color("c4cbd0"))
	_rose(Vector3(0,4.57,-13.39),1.41,X)
	for s:int in [-1,1]:
		_plant(5*s,-12)
		_space(4.37*s,-14.53)
		_banner(Y*6.4,1.92,4.54,Color("a7aebe"))
		_rose(Y*4.54+Z*.09,.75,X)
		_table(4.6*s,-4,8.35,1.77,"meal",PI*.5)
		_space(5.77*s,11)
		_b(0,sky*.5,0,.51,sky,.51,BEAM)
		_b(0,.42,0,.67,.87,.67,OAK)
		_b(0,.99,0,.72,.24,.72,BRASS)
		_block(0,0,.72,.72)
		_lamp(Vector3(-.43*s,2.95,0))
	_done("Rosensaal")
	# Wardrobe: coat pegs with hanging travel cloaks and numbered tokens.
	_carpet(-14,7,8.,11.,WINE)
	_table(-14,12,5.,1.24,"desk")
	_shelf(-18.27,1.08,0.,"archive",3.42)
	for t:int in [-1,1]:
		_space(-20.36,5.+5.*(t+1)/2.,PI*.5)
		_block(0,0,4.,.77)
		_b(0,2.48,0,4.45,.19,.38,OAK)
		for j in 5:
			var xx:=(j-2.)*.79
			var col:Color=[SLATE,INK,MOSS,WINE,STEEL][(j+2+t)%5]
			_b(xx,2.43,.2,.08,.28,.37,BRASS)
			_box(Vector3(xx,1.47,.15),Vector3(.71,1.69,.13),col,Basis(X,-.12))
			_blob(Vector3(xx,2.2,.21),Vector3(.37,.32,.28),col.lightened(.11))
			_b(xx,2.17,.49,.108,.13,.06,GOLD)
	_crown(-14,7,1.12,3.61)
	_done("Garderobe")
	# Kitchen and larder. Brass pans on the cooking wall, bread and apples.
	_carpet(-14,-7.5,3.,10.,Color("48765f"))
	_hearth(-13,-14,0.)
	_table(-10,-8.5,5.25,1.47,"cook",PI*.5)
	_shelf(-18,-14,0.,"pantry",4.1)
	_shelf(-20.4,-5.7,PI*.5,"pantry",4.9)
	_table(-18,-11,3.3,1.31,"cook")
	for xx in [-19.,-18.,-17.]:
		_barrel(xx,-1.34,.47)
	_space(-10,-8.5,PI*.5)
	_b(0,3.64,0,3.67,.08,.08,BRASS)
	for i in 5:
		var pp:=X*((i-2)*.61)+Y*3.54
		_beam(pp,pp-Y*.48,.049,IRON)
		_tube(pp-Y*.67,pp-Y*.67+Z*.11,.23,.27,BRASS,12)
		_tube(pp-Y*.67+Z*.12,pp-Y*.67+Z*.14,.21,.21,OAK,12)
	_light(Vector3(1.,4.,.7),Color("ffb473"),1.45,7.)
	_done("Küche")
	_carpet(14,-7,8.9,10.6,SLATE)
	_bed(9,-12.,0.,MOSS)
	_bed(19,-12.,0.,SLATE)
	_rocking_horse(10.3,-4.2)
	_rocking_horse(19.,-4.2)
	_table(18.,-1.6,3.7,1.07,"desk")
	_shelf(11.,-1.,PI,"books",3.8)
	for s:int in [-1,1]:
		_space(14.5+s*2.52,-14.21)
		_b(0,2.56,0,2.37,2.12,.141,BRASS)
		_b(0,2.56,.09,2.25,2.,.09,Color("92b3c2"))
		_blob(Vector3(.59,3.05,.17),Vector3(.27,.27,.08),GOLD)
		for j in 4:
			_blob(Vector3((j-1.5)*.49,2.034,.137),Vector3(.461,.46+_r(-.21,.20),.09),_tone(LEAF))
	_crown(14,-7,1.19,3.23)
	_done("Wiegenstube")
	_carpet(14,7,8.,11.,Color("22605a"))
	for xx in [9.6,14.,18.43]:
		_shelf(xx,1.,0.,"books",3.85)
		_shelf(xx,14.,PI,"books",3.91)
	_shelf(20.39,7.8,-PI*.5,"books",6.32)
	_table(11.,10.79,4.,1.62,"desk")
	_table(18.,9.2,3.34,1.42,"map",PI*.5)
	_crown(14.,6.,1.34,3.52)
	_plant(8.15,3.2)
	_done("Bibliothek")

func _orders(x:float,z:float,rot:float)->void:
	_space(x,z,rot)
	_block(0.,0.,4.51,.64)
	_b(0,2.12,0,4.51,2.52,.27,BEAM)
	_b(0,2.15,.12,4.21,2.29,.12,OAK)
	for s:int in [-1,1]:
		_b(s*2.17,1.91,.05,.22,3.82,.33,BOARD)
		_blob(Vector3(s*2.17,3.89,.05),Vector3(.18,.18,.18),GOLD)
	_b(0,3.43,.13,4.86,.24,.49,BRASS)
	for j in 12:
		var pos:=Vector3((j%6-2.5)*.666,1.65+floorf(j/6.)*1.03,.22)
		var rotz:=Basis(Z,_r(-.097,.097))
		_box(pos,Vector3(.55,.834,.053),_tone(IVORY),rotz)
		for s in 5:
			_box(pos+Y*(.25-s*.085)+Z*.035,Vector3(_r(.21,.41),.018,.024),BEAM,rotz)
		_tube(pos-Y*.27+Z*.04,pos-Y*.27+Z*.06,.086,.091,OXBLOOD,9)
	_space()
func _guildhouse()->void:
	_shell(14,13,8.25,Color("186780"))
	points={"clerk":Vector2(0,-7),"board":Vector2(-10,1),"maptable":Vector2(9,-4)}
	_carpet(0,1,4.32,21.,accent)
	_table(0,-9.6,8.4,1.71,"desk")
	_orders(-12.2,1.,PI*.5)
	_table(9,-7,5.54,2.37,"map")
	_table(-8,-7,4.17,1.7,"desk")
	_shelf(9,-12.,0.,"books",5.2)
	_shelf(-9,-12.,0.,"archive",5.2)
	_shelf(13,0,-PI*.5,"archive",5.1)
	_table(9.,6.28,5.8,1.76,"meal")
	_table(-9.,6.28,5.8,1.76,"meal")
	for xx in [-4.,4.,0.]:
		_space(xx,-12.49)
		_banner(Y*7.23,2.43,5.7,accent)
		for s:int in [-1,1]:
			_beam(Vector3(0,4.,.21),Vector3(s*.61,4.91,.21),.085,IVORY)
	for s:int in [-1,1]:
		for zz in [-5.,3.,9.66]:
			_space(4.95*s,zz)
			_block(0,0,1.2,1.2)
			_tube(Vector3.ZERO,Y*sky,.42,.42,CHALK,10)
			for yy in [.43,6.42]:
				_b(0,yy,0,1.02,.92,1.02,STONE)
				_b(0,yy+.55,0,1.25,.17,1.25,BRASS)
			_lamp(Vector3(-s*.54,2.73,0))
	_plant(-12,-10)
	_plant(12,-10)
	_crown(0.,-5.,1.74,2.67)
	_crown(0.,6.,1.74,2.67)
	_light(Vector3(-9.,3.,1.),Color("ffcf8a"),1.1,7.)
	_light(Vector3(9.,3.,-5.),Color("a7deff"),1.12,7.)
	_done("Abenteurergilde")

func _inn()->void:
	_shell(14,12,6.65,WINE)
	points={"innkeeper":Vector2(-3,-6),"bed":Vector2(9,-6),"hearth":Vector2(-10,2)}
	_carpet(0,3,3.46,15.,WINE)
	_divide(5.,-6.,12.,PI*.5)
	_divide(9.5,0,9.,0.)
	_bed(11.,-9,0.,OXBLOOD)
	_bed(7.5,-9,0.,SLATE)
	_table(11.9,-2.16,2.4,1.18,"desk")
	_box_loot(7.,-1.48,1.36,WINE)
	_carpet(9.5,-4.06,5.2,3.72,WINE)
	_hearth(-13,2.,PI*.5)
	_shelf(-2.,-11.,0.,"pantry",7.88)
	_shelf(-9.,-11.,0.,"pantry",5.11)
	_table(-3.,-8.5,10.,1.63,"beer")
	for j in 6:_barrel(-12.+(j%3)*1.3,-8.+1.4*floorf(j/3.))
	for q in [Vector2(-5.4,1.5),Vector2(-7.8,7.18),Vector2(7.4,4.75),Vector2(9.62,9.21)]:
		_table(q.x,q.y,5.27,1.67,"beer")
	_crown(0.,2.15,1.54,2.06)
	_crown(-5.,-6.,1.2,2.)
	_light(Vector3(10.,3.,-4.),Color("ffb950"),1.25,8.,true)
	_space(-3,-8.)
	for j in 5:_lamp(Vector3((j-2)*1.96,3.91,0))
	_done("Schankraum")
func _home()->void:
	_shell(9.,10.,6.,MOSS)
	points={"bed":Vector2(5,-5),"chest":Vector2(-6,4),"desk":Vector2(-3,-5),"stove":Vector2(-5,0)}
	_divide(2.,-5.,10.,PI*.5)
	_divide(5.5,0,7.,0.,3.45)
	_bed(5.5,-8.,0.,MOSS)
	_shelf(8.13,-4.4,-PI*.5,"books",3.25)
	_plant(3.21,-1.45)
	_table(-3.3,-7.75,4.43,1.54,"desk")
	_carpet(-2.,-4.,4.91,4.02,SLATE)
	_shelf(-6.9,-9.,0.,"books",3.37)
	_hearth(-8.,0.,PI*.5)
	_box_loot(-6.,6.33,1.86,MOSS)
	_table(5.,5.3,4.62,1.61,"meal")
	_carpet(0.,4.1,3.07,8.02,MOSS)
	_crown(0.,3.7,1.29,1.78)
	_crown(5.,-5.,.97,1.79)
	_plant(7.46,8.68)
	_done("Wohnstube")

func _smith()->void:
	plaster=Color("796868")
	stone=Color("705661")
	_shell(11.,11.,7.,Color("784141"),true)
	points={"smith":Vector2(-3,-5),"anvil":Vector2(2,-1),"rack":Vector2(8,3)}
	_hearth(-3.,-10.,0.,true)
	_space(2.,-3.)
	_block(0,0,1.65,1.36)
	_tube(Vector3.ZERO,Y*.68,.591,.566,BOARD,12)
	_tube(Y*.33,Y*.50,.61,.61,IRON,12)
	_b(0,.77,0,1.,.22,.75,IRON)
	_b(0,.96,0,.63,.36,.53,STEEL)
	_b(0,1.19,0,1.43,.22,.67,SILVER)
	_tube(X*.71+Y*1.20,X*1.21+Y*1.22,.213,.04,STEEL)
	_lit(Y*1.333,Vector3(1.11,.056,.115),LAVA)
	_beam(Vector3(-.32,1.52,0),Vector3(-.73,1.67,-.41),.08,OAK)
	_b(-.32,1.393,0,.31,.16,.17,IRON)
	_light(Vector3(0,2.,.46),Color("ffa057"),1.11,4.3,true)
	_space(10.,3.,-PI*.5)
	_block(0,0,5.24,.8)
	_b(0,1.36,0,5.21,2.74,.22,OAK)
	for j in 6:
		var p:=X*((j-2.5)*.78)+Y*.47+Z*.19
		_box(p+.25*Y,Vector3(.11,.56,.11),BEAM)
		_box(p+.52*Y,Vector3(.54,.13,.15),BRASS)
		_box(p+Y*1.14,Vector3(.17,1.18,.08),SILVER)
		_tube(p+Y*1.72,p+Y*2.07,.123,.0,SILVER,4)
		_blob(p,Vector3(.1,.1,.1),GOLD)
	_light(Vector3(0.,2.,1.94),Color("86ccff"),.95,6.)
	_table(-8.,-5.,4.8,1.42,"desk",PI*.5)
	_shelf(6.,-10.,0.,"archive",6.6)
	for s:int in [-1,1]:
		_space(-7,1.+s*1.6)
		_block(0,0,2.7,2.14)
		for i in 7:
			for j in 3:
				_tube(Vector3(-1.35,.17+i*.26,(j-1)*.52),Vector3(1.35,.17+i*.26,(j-1)*.52),.198,.198,_tone(OAK if i%2 else BOARD))
	_space()
	for j in 4:_barrel(4+j*1.42,8.7,.67)
	_carpet(0,5.,4.2,8.,Color("5a3642"))
	for x in [-5.,5.]:_crown(x,4.,1.24,2.92)
	_done("Schmiede")
func _phone(x:float,z:float,rot:float)->void:
	_space(x,z,rot)
	_block(0,0,.81,.76)
	_b(0,.82,0,.41,1.58,.33,IRON)
	_b(0,1.55,0,.74,.47,.45,BRASS)
	_tube(Y*1.50+Z*.24,Y*1.5+Z*.31,.198,.21,BOARD,12)
	_tube(Y*1.50+Z*.32,Y*1.5+Z*.34,.165,.169,INK,12)
	_tube(Y*1.7,Y*2.08,.085,.089,BRASS)
	_tube(Y*2.08,Y*2.22+Z*.34,.087,.29,BOARD,12)
	_tube(Y*2.22+Z*.34,Y*2.22+Z*.36,.3,.28,GOLD,12)
	_tube(Y*2.22+Z*.37,Y*2.22+Z*.39,.251,.26,INK,12)
	_space()
func _coach()->void:
	_shell(4.,15.,5.4,SLATE)
	entry=Vector2(0,10)
	points={"driver":Vector2(0,-11),"phone":Vector2(-1,1),"bunk":Vector2(1,7),"gauge":Vector2(1,-7)}
	_carpet(0,0.,2.15,27.,Color("34455a"))
	# 2 x 11 passenger seats, one driver's seat, six separate bunks.
	for s:int in [-1,1]:
		for j in 11:
			var zz:=2.68-j*1.143
			var xx:=2.05*s
			_seat(Vector3(xx,0,zz),1.,Color("4e6d7c"))
			_block(xx,zz,.78,.87)
		for j in 3:
			_bed(2.61*s,5.51+j*3.,0.,Color("42546f"),true)
		_space()
		_b(3.21*s,3.54,0,.88,.12,27.,STEEL)
		_b(2.79*s,3.74,0,.11,.44,27.,BRASS)
		for k in 6:_b(3.24*s,3.79,k*3.-10,.7,.5,2.38,_tone(OAK if k%2 else IRON))
		_tube(Vector3(1.47*s,3.06,-10.),Vector3(1.47*s,3.06,12.),.051,.051,BRASS)
		_b(2.88*s,3.15,-11.32,1.29,1.76,.14,Color("abb2ba"))
		_rose(Vector3(2.88*s,3.21,-11.17),.64,X)
	_space()
	_block(0.,-13.,.90,1.)
	_seat(Vector3(0,0,-13.),1,OXBLOOD)
	_b(0,1.,-14.4,6.42,1.71,.75,IRON)
	_block(0,-14.4,6.42,.84)
	_lit(Vector3(0,2.68,-14.71),Vector3(4.61,1.45,.12),Color("95cbdd"))
	for j in [-1,1]:
		_b(.95*j,2.68,-14.59,.138,1.72,.143,INK)
		_b(.94*j,1.78,-14.02,1.57,.14,.12,BRASS)
		for k in 4:
			_lit(Vector3(.34*j+k*.35*j,1.59,-13.98),Vector3(.138,.124,.09),cyan_or_golden(k))
	for z in [-10.,0.,8.]:
		_space(0,z)
		_lamp(Y*4.32)
		_tube(Y*4.82,Y*sky,.04,.04,IRON)
		_light(Y*3.13,Color("ffcf8e"),1.1,7.)
	_phone(-2.87,.6,PI*.5)
	_phone(-1.97,-13.32,0.)
	_space(3.28,-6.8,-PI*.5)
	_b(0,1.37,0,1.54,1.03,.22,INK)
	_block(0,0,1.5,.4)
	for i in 6:
		_lit(Vector3(-.6+i*.24,1.28,.17),Vector3(.16,.27+i*.105,.12),Color("72ebfa"))
	_light(Vector3(0,1.63,.66),Color("30b6ff"),1.,4.)
	_done("Manawagen")

func cyan_or_golden(i:int)->Color:
	return Color("52deeb") if i%2 else Color("ffc771")
func _stone_wall(w:float)->void:
	_b(0,sky*.5,-.13,w,sky,.18,stone.darkened(.41))
	var steps:=maxi(1,int(sky/1.26))
	var h:=sky/steps
	for y in steps:
		var n:=maxi(1,int(w/2.63)+y%2)
		for j in n:
			var xx:=(j+.5)*w/n-w*.5
			_b(xx,y*h+h*.5,-.07,w/n-.023,h-.018,_r(.18,.32),_tone(stone.lightened(.047),.16))
	_b(0,.16,.12,w,.32,.54,marble)
	_b(0,.47,.12,w,.154,.42,stone.darkened(.29))
	_b(0,sky-1.11,.16,w,.63,.81,marble)
	_b(0,sky-1.49,.16,w,.15,.68,stone.darkened(.32))
	var n:=maxi(2,int(w/6.4))
	for i in n:
		var xx:=(i+.5)*w/n-w*.5
		_b(xx,sky*.5,.204,.93,sky,.48,stone.darkened(.22))
		_b(xx,2.24,.311,1.26,.27,.39,marble)
		_b(xx,6.,.32,1.26,.43,.39,marble)
		if tier in [2,3]:
			_b(xx,4.71,.49,.42,2.31,.11,INK)
			_lit(Vector3(xx,4.71,.55),Vector3(.14,1.65,.046),accent)
		elif tier==4:
			for k in 3:
				_tube(Vector3(xx+.19*k,sky,.43),Vector3(xx+_r(-.71,.71),_r(1.47,6.32),.58),.16,.01,MOSS,5)
		else:
			_lit(Vector3(xx,4.23,.46),Vector3(.54,.54,.104),accent,Basis(Z,.25*PI))
			_box(Vector3(xx,4.23,.53),Vector3(.41,.41,.054),stone,Basis(Z,.25*PI))

func _pillar(x:float,z:float,h:float,torches:=false)->void:
	_space(x,z)
	_block(0,0,2.12,2.12)
	_b(0,.21,0,2.04,.42,2.04,marble)
	_b(0,.61,0,1.80,.43,1.8,stone.darkened(.32))
	_b(0,.87,0,1.74,.19,1.74,marble)
	var n:=maxi(1,int((h-1.)/.98))
	for j in n:
		var lo:float=1.+j*(h-1)/n
		_tube(Y*lo,Y*(lo+(h-1)/n-.023),.88,.84,_tone(stone.lightened(.08)),8)
	_b(0,h-.6,0,1.94,.39,1.94,marble)
	_b(0,h-.21,0,2.23,.32,2.23,stone)
	_lit(Y*1.21,Vector3(1.58,.092,1.58),accent)
	if torches:
		_torch(Vector3(0,2.95,1.12),.37)
		_beam(Y*2.34+Z*.71,Y*2.46+Z*1.14,.11,IRON)
		_light(Vector3(0,3.31,1.74),accent,1.49,8.,true)
	_space()

func _arch(x:float,z:float,r:float,h:float,rot:float,c:Color)->void:
	_space(x,z,rot)
	for j in 15:
		var a:=j*PI/15.0
		var b:=(j+1)*PI/15.0
		var mid:=(a+b)*.5
		var at:=Vector3(cos(mid)*r,h+sin(mid)*r,0)
		var rotz:=Basis(Z,mid)
		_box(at,Vector3(.87 if j!=7 else 1.15,r*2.*sin(PI/30.)*1.018,1.36),_tone(c,.16),rotz)
		var az:=Vector3(cos(mid)*(r-.09),h+sin(mid)*(r-.09),.689)
		_lit(az,Vector3(.109,r*2.*sin(PI/30.)*.87,.033),accent,rotz)
	for s:int in [-1,1]:
		_b(r*s,h*.5,0,.86,h,1.23,c)
		_b(r*s,h,0,1.23,.23,1.51,marble)
		_b(r*s,.31,0,1.22,.62,1.53,marble)
		_block(r*s,0,1.23,1.52)
	_space()

func _crystals(x:float,z:float,r:float)->void:
	_space(x,z)
	_block(0.,0.,r*1.47,r*1.47)
	_aura(Y*r*1.76,r*1.58,accent,.65)
	for i in 6:
		var radial:=Vector3(cos(i),0,sin(i))
		var p:=radial*r*(.0 if i==0 else .44)
		var high:float=r*(1.97 if i==0 else _r(.78,1.45))
		var dir:=Vector3.UP if i==0 else (Vector3.UP+radial*.37).normalized()
		var p1:=p+dir*high*.78
		var p2:=p+dir*high
		var col:=accent.darkened(.1+float(i)*.055)
		var prev:=dir.cross(Z).normalized()
		for j in range(1,7):
			var next:=prev.rotated(dir,TAU/6.)
			var radius:=r*(.33 if i==0 else .21)
			var col0:=col.darkened(.12) if j%2 else col
			_quad(p+next*radius,p+prev*radius,p1+prev*radius,p1+next*radius,col0)
			_tri(p1+next*radius,p1+prev*radius,p2,col0.lightened(.15))
			if i==0 and j%2==0:
				_tube_lit(p+prev*radius,p1+prev*radius,.021,.024,accent,5)
			prev=next
		_tube_lit(p1,p2,r*.18,.01,accent.lightened(.25),6)
	_space()

func _runes(x:float,z:float,r:float,steps:int,pattern:=0)->void:
	_space(x,z)
	for j in steps:
		var phase:=j*TAU/steps
		var normal:=X.rotated(Y,phase)
		var rot:=Basis(Y,phase)
		var length:=PI*r*2./steps
		_lit(Y*.026+normal*r,Vector3(.063,.012,length*.995),accent,rot)
		if pattern:
			_lit(Y*.026+normal*(r-.87),Vector3(.052,.012,length*.84),accent,rot)
			if not j%3:
				_lit(Y*.031+normal*(r-.45),Vector3(.39,.012,.39),accent,rot*Basis(Y,PI*.25))
				_box(Y*.042+normal*(r-.45),Vector3(.31,.012,.31),INK,rot*Basis(Y,PI*.25))
			else:
				var fig:=Y*.031+normal*(r-.47)
				_lit(fig,Vector3(.46,.018,.052),accent,rot)
				_lit(fig+.14*normal,Vector3(.041,.018,.24),accent,rot)
			if j%4==0:_box(Y*.028+normal*(r+.46),Vector3(.64,.013,.21),marble,rot)
	_space()
func _altar(x:float,z:float)->void:
	_space(x,z-2.)
	_block(0,0,1.9,1.9)
	_tube(Vector3.ZERO,Y*.36,1.14,.77,stone.darkened(.4))
	_tube(Y*.36,Y*1.09,.77,.41,marble,8)
	_tube_lit(Y*.72,Y*.82,.64,.59,accent,8)
	_tube(Y*1.,Y*1.19,.53,.81,BRASS)
	_lit(Y*1.97,Vector3(.81,.81,.76),accent,Basis(Z,PI*.25)*Basis(X,PI*.25))
	_light(Y*2.14,accent,1.99,7.)
	_aura(Y*1.97,2.4,accent,.82)
	_space()
	_runes(x,z-2.,1.61,28)
func _doorway(x:float,z:float)->void:
	_arch(x,z-1.56,2.48,3.3,0.,marble)
	_space(x,z-1.66)
	_b(0,1.51,0,4.23,3.05,.41,INK)
	_tube(Y*3.,Y*3.+Z*.26,2.10,2.10,INK,24)
	for i in 19:
		var phase:=i*PI/18.
		var dir:=Vector3(cos(phase),sin(phase),0)
		_lit(Y*3.+dir*1.88+Z*.32,Vector3(.14,.34,.06),accent,Basis(Z,phase))
	for s:int in [-1,1]:
		_lit(Y*1.5+X*1.88*s+Z*.32,Vector3(.14,3.,.06),accent)
	for i in 6:
		_b(0,i*.197,1.29-i*.174,4.04,.18,.36,_tone(marble))
		_lit(Vector3(0,i*.197+.07,1.466-i*.174),Vector3(3.54,.02,.031),accent)
	_block(0,.08,4.36,1.9)
	_light(Vector3(0,3.1,1.78),accent,1.92,9.)
	_aura(Vector3(0,1.5,1.31),3.88,accent,.25)
	_space()
func _sarcophagus(x:float,z:float,rot:float)->void:
	_space(x,z,rot)
	_block(0,0,1.93,3.54)
	_b(0,.15,0,1.93,.31,3.54,stone)
	_b(0,.61,0,1.64,.74,3.22,marble)
	_b(0,1.03,0,1.79,.15,3.38,INK)
	_b(0,1.15,0,1.88,.18,3.46,_tone(marble))
	_b(0,1.33,0,1.46,.21,2.95,stone)
	_b(0,1.47,0,.13,.071,2.53,BRASS)
	_b(0,1.47,-.55,1.18,.071,.11,BRASS)
	for s:int in [-1,1]:
		_lit(Vector3(0,.64,s*1.63),Vector3(.34,.34,.044),accent,Basis(Z,.25*PI))
		_b(.67*s,.64,0,.16,.68,3.23,stone)
	_space()

func _crypt()->void:
	stone=Color("534857")
	marble=Color("99836d")
	_shell(20.,27.,11.,Color("ffb454"),true)
	foes=[Vector2(0,11),Vector2(-13,6),Vector2(12,5),Vector2(-3,-8),Vector2(9,-17)]
	points={"stairs":Vector2(0,-23),"seal":Vector2(14,-11),"chest":Vector2(-15,-18)}
	_carpet(0,0,5.92,44.,Color("62243e"))
	for s:int in [-1,1]:
		for z in [-17.,-6.,6.,17.]:
			_pillar(s*5.,z,sky,z!=6.)
			_space(5.*s,z)
			_banner(Vector3(0,8.9,1.084),1.81,4.87,WINE)
			_space()
		for zz in [-8.,0.,12.]:
			_sarcophagus(s*11.,zz,PI/2.)
			_sarcophagus(s*16.,zz,PI/2.)
		for zz in [-19.,-3.,9.,20.]:
			_space(18.9*s,zz,-s*PI/2.)
			_banner(Vector3(0,7.23,0),2.44,4.55,WINE)
		_space()
		_pillar(10.*s,-23.,sky)
	_arch(0.,-.56,3.32,4.71,0.,marble)
	_done("Gruft")

func _pool(x:float,z:float,w:float,d:float,hot:=false)->void:
	_space(x,z)
	_block(0,0,w,d)
	var c:=Color("d73b18") if hot else Color("145772")
	_lit(Y*.049,Vector3(w,.044,d),c)
	for s:int in [-1,1]:
		_b((w*.5-.125)*s,.133,0,.28,.266,d,INK if hot else marble)
		_b(0,.133,(d*.5-.125)*s,w-.25,.266,.28,INK if hot else marble)
	for i in int(.86*w*d):
		var p:=Vector3(_r(-w*.5+.71,w*.5-.71),.079+_r(.002,.021),_r(-d*.5+.71,d*.5-.71))
		if hot:
			_box(p,Vector3(_r(.42,.91),.075,_r(.41,.89)),_tone(INK,.32),Basis(Y,_r(0,PI)))
			if i%6==0:
				_lit(p+Y*_r(.31,2.59),Vector3(.065,.065,.065),FLAME,Basis(Z,.78))
		else:
			_lit(p,Vector3(_r(.41,1.42),.012,.076),_tone(Color("237d98") if i%4 else Color("51d1cf"),.21))
	for i in int(w*d*.08):
		var p:=Vector3(_r(-w*.5+.54,w*.5-.54),.117,_r(-d*.5+.38,d*.5-.38))
		_lit(p,Vector3(.56,.023,.12),Color("ffad33") if hot else Color("aefff5"))
	_space()

func _cistern()->void:
	stone=Color("35465b")
	marble=Color("63788b")
	_shell(22.,30.,12.,Color("49e3f0"),true)
	foes=[Vector2(-9,20),Vector2(17,10),Vector2(-16,3),Vector2(0,-4),Vector2(17,-14)]
	points={"stairs":Vector2(0,-26),"seal":Vector2(-16,-17),"chest":Vector2(16,-20)}
	for s:int in [-1,1]:
		for zz in [-12.,10.]:
			_pool(9.*s,zz,11.,14.)
			_pillar(9.*s,zz,sky)
			_space(9.*s,zz+1.23)
			_tube(Y*5.49,Y*5.49+Z*.46,.64,.53,stone)
			_tube(Y*5.49+Z*.46,Y*5.49+Z*.55,.39,.39,INK)
			for k in 6:
				_tube_lit(Vector3(-.25+.1*k,5.52,.47),Vector3(-.27+.11*k,.12,1.04),.084,.119,accent.darkened(_r(.05,.46)))
				_lit(Vector3(_r(-.61,.61),_r(.17,.56),_r(.73,1.42)),Vector3(.11,.18,.11),IVORY)
			_light(Vector3(0,2.54,1.62),accent,2.5,11.)
			_aura(Vector3(0,.37,1.12),2.76,accent,.58)
			_space()
		for zz in [-19.,-5.,3.,17.]:
			_crystals(s*3.94,zz,_r(1.05,1.6))
		_arch(9.*s,-1.,3.,5.73,PI*.5,marble)
		_crystals(17.*s,25.,2.)
		_crystals(11.*s,-25.,2.46)
	# Dry crossings link both outer galleries to the raised central walkway.
	for i in 46:
		_b(0,.026,-21.+i*.93,6.1,.044,.889,_tone(Color("67595a"),.24))
		for s:int in [-1,1]:
			_b(s*2.88,.061,-21.+i*.93,.22,.076,.892,BRASS)
	_done("Zisterne")

func _chain(p:Vector3,q:Vector3,slack:float)->void:
	var last:=p
	for i in range(1,20):
		var k:=i/19.
		var at:=p.lerp(q,k)-Y*sin(PI*k)*slack
		_tube(last,at,.097,.097,IRON,5)
		_box((last+at)*.5,Vector3(.38,.34,.38),INK if i%2 else STEEL,Basis(Y,.82*i))
		last=at

func _caldera()->void:
	stone=Color("50404a")
	marble=Color("985f4d")
	_shell(25.,28.,14.,Color("ff6c30"),true)
	points={"stairs":Vector2(-6,-24),"seal":Vector2(18,-18),"chest":Vector2(-19,-20)}
	foes=[Vector2(0,13),Vector2(-16,6),Vector2(16,6),Vector2(7,-7),Vector2(-12,-16)]
	_pool(0,1.,19.,8.,true)
	_pool(0,-10.,6.,6.,true)
	for s:int in [-1,1]:
		_pool(s*17.,14.,14.,7.,true)
		_pool(s*17.,-10.,14.,6.,true)
		for zz in [14.,-10.,1.]:
			var px:float=(7. if zz==1. else 17.)*s
			_space(px,zz)
			for i in 8:
				var p:=Vector3(_r(-1.26,1.26),.12,_r(-1.28,1.28))
				var top:=Y*_r(.92,4.14)+p*1.55
				_tube(p,top,.49,.28,_tone(IRON,.44),6)
				_tube_lit(top-Y*.21,top,.3,.28,FLAME,6)
			_light(Y*2.81,LAVA,3.48,12.2,true)
			_aura(Y*1.09,4.27,LAVA,.62)
			_space()
		for z in [-16.,9.]:
			_pillar(s*7.,z,sky)
			_space(7.*s,z)
			for h in [3.,7.,9.76]:
				_b(0.,h,0.,1.91,.54,1.91,INK)
				_lit(Y*h,Vector3(1.93,.108,1.93),accent)
			_space()
		_chain(Vector3(7.*s,11.,9.),Vector3(7.*s,11.,-16.),4.34)
		_chain(Vector3(7.*s,12.,9.),Vector3(24.*s,7.,17.),3.04)
		_crystals(s*17.,23.,1.76)
	_chain(Vector3(-7.,11.,9.),Vector3(7.,11.,9.),3.71)
	_done("Schlacke")
func _toadstool(p:Vector3,s:float)->void:
	var stem:=p+Y*s
	_tube(p,stem,.118*s,.074*s,Color("d4d7b6"),6)
	_tube_lit(stem-.1*s*Y,stem+.02*s*Y,.44*s,.32*s,accent,7)
	_tube(stem,stem+Y*s*.37,.51*s,.12*s,_tone(Color("388067"),.34),7)
	for i in 4:
		var dotpos:=stem+(Y*.213+X.rotated(Y,PI*.53*i)*.247)*s
		_lit(dotpos,Vector3(.132,.126,.122)*s,accent.lightened(.44))

func _root(x:float,z:float,h:float)->void:
	_space(x,z,_r(0,TAU))
	var bark:=Color("453042")
	var knee:=Vector3(.63,h*.29,.44)
	var fork:=Vector3(-.32,h*.53,.16)
	_tube(Vector3.ZERO,knee,1.58,.82,bark,8)
	_tube(knee*.88,fork,.94,.76,_tone(bark,.25),7)
	_tube(fork*.91,Y*h,.81,.41,bark,7)
	_disc(Y*.023,2.38,2.42,PINE,10)
	for i in 7:
		var radial:=X.rotated(Y,TAU*i/7.)
		_tube(knee*.52,radial*2.52-Y*.19,.66,.23,_tone(bark,.23),5)
		_toadstool(radial*_r(1.34,2.13),_r(.31,1.14))
		if i%2==0:_aura(radial*1.89+Y*.88,1.4,accent,.32)
		var limb:=fork+radial*_r(1.4,2.1)+Y*_r(.26,2.49)
		var up:=limb+radial*_r(.81,1.44)+Y*_r(.96,2.93)
		_tube(fork,limb,.54,.32,_tone(bark,.21),6)
		_tube(limb,up,.39,.072,bark,6)
		_blob(up,Vector3(2.07,1.29,1.75),_tone(PINE,.36),7)
		for j in 3:
			var start:=up+Y*.1+radial*_r(-.6,.96)+Z*_r(-1.,1.)
			var end:=start-Y*_r(1.46,4.14)
			_tube(start,end,.11,.015,MOSS,4)
			if not j%2:
				_tube_lit(end,end-.23*Y,.012,.095,accent,5)
				_tube_lit(end-.22*Y,end-.41*Y,.095,.01,accent,5)
		for j in 2:
			var p:=radial*_r(2.21,3.8)+Y*_r(.43,3.6)
			_lit(p,Vector3(.072,.072,.072),accent.lightened(.64),Basis(Z,.78))
	_space(x,z)
	_block(0,0,4.15,4.15)
	_space()

func _thicket()->void:
	stone=Color("38544f")
	marble=Color("698275")
	_shell(27.,26.,13.,Color("81ffb5"),true)
	foes=[Vector2(0,11),Vector2(-13,10),Vector2(14,9),Vector2(18,-7),Vector2(-15,-12),Vector2(0,-13)]
	points={"stairs":Vector2(0,-22),"seal":Vector2(-20,-18),"chest":Vector2(21,-16)}
	for i in 111:
		_disc(Vector3(_r(-26.,26.),.006+i*.000091,_r(-25.,25.)),_r(.4,2.37),_r(.43,2.39),_tone(Color("384e42"),.34),7)
	for s:int in [-1,1]:
		_root(6.*s,15.+s,sky)
		_root(21.*s,14.-s,sky)
		_root(12.*s,1.+s*2.,sky)
		_root(22.*s,-3.,sky)
		_root(6.*s,-9.+s,sky)
		_root(13.*s,-20.,sky)
		_crystals(3.*s,2.,1.35)
		for z in [-11.,2.,14.]:
			_light(Vector3(6.*s,2.61,z),accent,1.73,10.,true)
	_arch(0,-15.8,4.4,4.,0.,marble)
	_runes(0,-3.,3.78,36,1)
	_done("Wurzelkammer")

func _monolith(x:float,z:float,rot:float,h:float)->void:
	_space(x,z)
	_block(0,0,3.23,3.23)
	_space(x,z,rot)
	_tube(Vector3.ZERO,Y*.44,1.91,1.66,marble,8)
	_tube(Y*.44,Y*.91,1.66,1.37,INK,8)
	_tube_lit(Y*.81,Y*.93,1.46,1.45,accent)
	_tube(Y*.91,Y*h,1.34,.83,Color("312743"),5)
	_tube(Y*h,Y*(h+1.6),.82,.012,IRON,5)
	_tube_lit(Y*(h-.46),Y*(h-.23),.94,.94,accent,5)
	_tube(Y*(h-.68),Y*(h-.46),1.01,1.01,BRASS,5)
	for k in 5:
		var a:=k*TAU/5.
		var side:=Z.rotated(Y,a)
		_tube_lit(Y*1.1+side*1.34,Y*(h-.52)+side*.84,.034,.034,accent,5)
	_lit(Y*(h+2.35),Vector3(.72,.72,.72),accent,Basis(Z,.25*PI)*Basis(X,.25*PI))
	_aura(Y*(h+2.35),2.3,accent,.72)
	_space()

func _stars()->void:
	stone=Color("38304d")
	marble=Color("7d6a92")
	_shell(27.,32.,17.,Color("c282ff"),true)
	points={"stairs":Vector2(0,-28),"seal":Vector2(20,-19),"chest":Vector2(-20,-21)}
	foes=[Vector2(1,15),Vector2(-14,8),Vector2(14,8),Vector2(-18,-9),Vector2(18,-9),Vector2(0,-8)]
	_disc(Vector3(0,.015,-5.),12.,12.,Color("392f50"),72)
	_runes(0,-5.,12.56,84,1)
	_runes(0,-5.,9.85,72)
	_runes(0,-5.,4.22,48,1)
	for i in 6:
		var u:=X.rotated(Y,i*PI/3.)
		var v:=X.rotated(Y,(i+2)*PI/3.)
		_tube_lit(u*9.85+Y*.033-Z*5.,v*9.85+Y*.033-Z*5.,.04,.04,accent,4)
		_light(u*10.-Z*5.+Y*2.01,accent,1.89,12.)
	for i in 8:
		var angle:=(i+.5)*TAU/8.
		var loc:=X.rotated(Y,angle)*15.41
		_monolith(loc.x,loc.z-5.,angle-PI*.5,9.33 if i%2 else 6.61)
	for s:int in [-1,1]:
		_crystals(8.*s,19.,3.48)
		_crystals(22.*s,6.,2.11)
		_crystals(10.*s,-26.,2.86)
		_arch(20.*s,0.,4.11,4.72,PI*.5,IRON)
		_monolith(4.64*s,20.,0.,6.67)
		_space(7.*s,-31.37)
		_banner(Y*13.,4.33,9.34,Color("6b3791"))
		_space()
	# Suspended ring and a star field over the arena.
	for i in 84:
		var dir:=X.rotated(Y,i*TAU/84.)
		var rot:=Basis(Y,i*TAU/84.)
		_box(dir*9.8+Y*13.-Z*5.,Vector3(.44,.49,.79),marble,rot)
		_lit(dir*9.8+Y*12.69-Z*5.,Vector3(.21,.14,.67),accent,rot)
		if i%7==0:
			_tube_lit(dir*9.8+Y*12.59-Z*5.,dir*9.8+Y*10.38-Z*5.,.23,.014,accent,6)
		for j in 3:
			var p:=dir*_r(2.,24.)+Y*_r(4.,15.)
			var radius:=_r(.04,.19)
			_lit(p,Vector3(radius*.4,radius,radius*.42),IVORY,Basis(Z,.64))
	_done("Sternenkreis")

func _dungeon()->void:
	if shift_cycle%4!=0:
		preload("res://change_shapes.gd").new().build(self,shift_cycle)
	else:
		_traditional()
	_doors()

func _traditional()->void:
	match tier:
		1:_crypt()
		2:_cistern()
		3:_caldera()
		4:_thicket()
		5:_stars()
		6:_clocks()
		7:_glass()
		8:_ash()
		9:_orchids()
		10:_eternity()

func _doors()->void:
	var portal:Vector2=points.stairs
	var seal:Vector2=points.seal
	var chest:Vector2=points.chest
	_doorway(portal.x,portal.y)
	_altar(seal.x,seal.y)
	_box_loot(chest.x,chest.y-2.,1.88,OXBLOOD)
	_runes(chest.x,chest.y-2.,1.64,28)
	_arch(entry.x,hz-.91,2.43,3.4,PI,marble)
	_space(entry.x,hz-.53,PI)
	_door(0.,0.,false)
	_space()


# Dynamic scenery is built as one surface per animated part. The low edge of
# each pendulum stays above head height, so it cannot hide a floor hazard.
var moving_parts:Array=[]
func _part_at(label:String,at:Vector3,speed:float,axis:String,lit:=false)->void:
	_done(label,lit)
	var n:Node3D=get_child(-1)
	n.position=at
	moving_parts.append([n,speed,axis])

func _cog(at:Vector3,r:float,count:int,speed:float)->void:
	_space()
	_tube(-Z*.24,Z*.24,r,r,BRASS,24)
	_tube(Z*.25,Z*.32,r*.85,r*.85,IRON,24)
	_tube(Z*.33,Z*.41,r*.69,r*.69,stone,24)
	for i in count:
		var phi:float=i*TAU/count
		var b:=Basis(Z,phi)
		var d:=b*X
		_box(d*r,Vector3(r*.29,r*PI/count,.44),RGOLD,b)
		if i%2==0:
			_box(d*.49*r+Z*.38,Vector3(.58*r,r*.12,.19),BRASS,b)
			_box(d*.89*r+Z*.3,Vector3(.11*r,.11*r,.13),IVORY,b)
	_tube(Z*.34,Z*.62,r*.29,r*.21,BRASS,12)
	_tube(Z*.62,Z*.68,r*.16,r*.16,IVORY,12)
	_part_at("Zahnrad",at,speed,"gear")

func _clocks()->void:
	stone=Color("4e4143")
	marble=Color("a07852")
	_shell(27.,33.,16.,Color("ffd059"),true)
	points={"stairs":Vector2(0,-29),"seal":Vector2(-20,-20),"chest":Vector2(20,-19)}
	foes=[Vector2(1,15),Vector2(-16,10),Vector2(15,9),Vector2(0,-4),Vector2(16,-11),Vector2(-16,-11)]
	for s:int in [-1,1]:
		for z in [-17,-4,9,20]:_pillar(s*9,z,sky,true)
		_arch(14.*s,1.,3.91,5.,.5*PI,marble)
		_pool(s*22.,3.,5.46,21.,true)
		_runes(s*14.,10.,2.8,27)
		_crystals(s*19.,23.,2.32)
	_crown(0.,-13.,3.4,6.1)
	_runes(0,0,6.7,64,1)
	_space()
	for i in 12:
		var b:=Basis(Y,TAU*i/12.)
		var d:=b*X
		_lit(d*4.85+Y*.031,Vector3(1.,.026,.156 if i%3==0 else .088),accent,b)
	_box(Vector3(0,.05,-2.36),Vector3(.19,.035,4.76),GOLD)
	_box(Vector3(1.33,.05,1.33),Vector3(3.82,.043,.19),BRASS,Basis(Y,-.785))
	_done("Zifferblatt")
	for s:int in [-1,1]:
		for z in [8,-5,-18]:
			_space()
			_tube(Vector3.ZERO,Y*-9.6,.126,.22,BRASS,8)
			_tube(-Y*10.-Z*.35,-Y*10.+Z*.35,1.39,1.39,RGOLD,18)
			_tube(-Y*10.+Z*.36,-Y*10.+Z*.48,1.17,1.1,IRON,18)
			_box(-Y*10.+Z*.54,Vector3(1.12,1.12,.15),GOLD,Basis(Z,.25*PI))
			_part_at("Pendel",Vector3(s*5.1,sky-.1,z),1.2*s,"clock")
		_cog(Vector3(s*12.63,9.3,-30.),5.33,24,-.26*s)
		_cog(Vector3(s*20.74,7.2,-30.),2.77,14,.5*s)
	_cog(Vector3(0.,11.37,-29.97),3.49,18,.24)

func _glass()->void:
	stone=Color("324565")
	marble=Color("8da8c6")
	_shell(30.,33.,17.,Color("82eeff"),true)
	points={"stairs":Vector2(0,-29),"seal":Vector2(21,-22),"chest":Vector2(-21,-22)}
	foes=[Vector2(-2,17),Vector2(18,15),Vector2(-18,10),Vector2(0,0),Vector2(17,-10),Vector2(-18,-14),Vector2(0,-21)]
	_runes(0,0,7.2,64,1)
	_runes(0,0,3.8,31)
	for s:int in [-1,1]:
		for z in [-17,16]:
			_pool(s*9,z,6.8,13.3)
			_light(Vector3(s*9.,2.4,z),accent,1.63,11.)
		for z in [-22,-13,-4,5,14,23]:
			_crystals(26.5*s,z,_r(1.55,3.32))
		for z in [-7,6]:
			_arch(16.8*s,z,4.32,4.4,0.,marble)
			_crystals(8.7*s,z,2.34)
		for j in 9:
			var phi:=j*PI*.25
			var p:=Vector3(s*13.4,sky-.37,j*5.-19.)
			_tube(p,p-Y*_r(2.4,7.9),1.21,.025,_tone(marble),6)
			if not j%2:_tube_lit(p,p-Y*_r(3.1,9.1),.59,.04,accent,5)
		_space(s*18.,0.,-.5*PI*s)
		_block(0.,0.,7.75,1.16)
		_b(0.,4.51,0.,7.69,9.,.77,IRON)
		_b(0.,4.43,.41,7.16,8.52,.11,BLUE)
		for j in 12:
			var x:=(j-5.5)*.57
			var p:=Vector3(x,4.49,.47)
			_lit(p,Vector3(.57,8.48,.065),Color("3c6b9b").lerp(Color("65abc3"),.17+absf(x)*.21))
			_box(p+Y*.27*x+Z*.071,Vector3(.56,1.4,.034),Color("95c8db"))
			_lit(p+Y*(.27*x+.94)+Z*.078,Vector3(.56,.19,.037),IVORY)
		for signum in [-1.,1.]:
			_b(3.72*signum,4.52,.42,.43,9.22,.64,marble)
			_lit(Vector3(3.72*signum,4.52,.78),Vector3(.08,8.99,.09),accent)
		_aura(Y*4.2+Z*.91,7.,accent,.54)
		_space()
	_done("Spiegelsaal")
	for i in 14:
		var a:=TAU*i/14.
		var p:=Vector3(cos(a)*5.4,0,sin(a)*5.4)
		_tube(p+Y*sky,p+Y*10.54,.031,.031,IRON,4)
		_tube(p+Y*10.71,p+Y*9.31,.08,.55,marble,6)
		_tube(p+Y*9.31,p+Y*7.82,.55,.033,BLUE,6)
	_part_at("Eiskrone",Vector3.ZERO,.21,"ring")

func _ash()->void:
	stone=Color("654144")
	marble=Color("ba7457")
	_shell(27.,35.,14.,Color("ff7152"),true)
	points={"stairs":Vector2(0,-31),"seal":Vector2(-19,-24),"chest":Vector2(19,-23)}
	foes=[Vector2(2,17),Vector2(-16,14),Vector2(17,11),Vector2(-13,0),Vector2(16,-5),Vector2(0,-12),Vector2(-2,-24)]
	_carpet(0,0,6.,54.,OXBLOOD)
	for s:int in [-1,1]:
		for i in 4:
			_shelf(8.4*s,17.4-i*11.,-s*PI/2.,"books",6.)
			_shelf(8.4*s,17.4-i*11.,s*PI/2.,"archive",5.34)
			_pillar(s*22.,17.-i*11.,sky,true)
		for i in 3:
			_space(16.*s,8.-i*11.)
			var x:=s*16.
			_block(0.,0.,3.5,2.5)
			_b(0.,.39,0.,3.5,.78,2.5,IRON)
			_b(0.,.78,0.,3.16,.22,2.23,BRASS)
			_torch(Y*.94,1.06)
			for j in 39:_lit(Vector3(_r(-1.6,1.6),_r(1.01,8.27),_r(-1.14,1.14)),Vector3(.088,.09,.18),FLAME,Basis(X,.81))
			_light(Y*2.7,FLAME,2.36,9.8,true)
			_space()
		_pool(23.62*s,1.45,3.5,25.,true)
		_arch(s*12.62,-9.41,3.42,5.24,PI*.5,marble)
	for z in [-20.,0.,20.]:_crown(0,z,2.61,4.77)
	_done("Aschenarchiv")
	for j in 152:
		var phi:=j*TAU/72.
		var p:=Vector3(cos(phi)*_r(3.,7.),6.+j*.041,sin(phi)*_r(3.,7.))
		var b:=Basis(Y,-phi)*Basis(Z,_r(-.88,.5))*Basis(X,.61)
		_box(p,Vector3(.41,.037,.66),_tone(IVORY),b)
		for i in 4:_box(p+b*Vector3(0.,.022,.114*i-.19),Vector3(.34,.011,.036),WINE,b)
	_part_at("Blätterwirbel",Vector3.ZERO,-.18,"ring")

func _orchids()->void:
	stone=Color("4f3c63")
	marble=Color("a77396")
	_shell(31.,36.,17.,Color("f599c4"),true)
	points={"stairs":Vector2(0,-32),"seal":Vector2(21,-24),"chest":Vector2(-22,-24)}
	foes=[Vector2(-3,19),Vector2(17,16),Vector2(-17,11),Vector2(-21,-4),Vector2(19,-7),Vector2(0,-10),Vector2(13,-22),Vector2(-13,-22)]
	for s:int in [-1,1]:
		_pool(s*9.1,0.,6.15,21.)
		for z in [-26.,-14.,14.,25.]:
			_root(s*9.5,z,10.6)
		for z in [-22,-12,-2,8,18]:
			_space(s*26.36,z)
			_block(0,0,2.16,2.16)
			var crown:=Y*_r(7.7,11.8)
			_tube(Vector3.ZERO,crown,1.11,.61,OAK,7)
			for j in 8:
				var p:=crown+X.rotated(Y,j*PI*.25)*_r(2.1,3.9)+Y*_r(-1.41,.67)
				_tube(crown*.56,p,.41,.13,BEAM,6)
				_blob(p,Vector3(2.6,1.77,2.22),_tone(Color("b95186"),.19),7)
				_blob(p+Y*1.17,Vector3(1.9,1.73,2.04),_tone(Color("f495c6"),.17),6)
				if j%2:_lamp(p-Y*2.71)
			_space()
		_light(Vector3(s*10.,3.1,0.),Color("4fcbb3"),2.72,12.)
		for i in 2:
			_space(0.,(i-.5)*24.1)
			_b(s*3.48,3.2,0.,.51,6.4,.51,OXBLOOD)
			_b(s*3.48,.58,0.,.71,1.16,.71,INK)
			_block(s*3.48,0.,.74,.74)
			_lamp(Vector3(s*2.64,4.52,0.))
			if s==1:
				_b(0,5.46,0.,9.2,.35,.37,OXBLOOD)
				_b(0,6.47,0.,10.8,.52,.73,OXBLOOD)
				_b(0,6.79,0.,11.2,.26,.81,INK)
				_b(0,5.9,0.,1.2,1.44,.44,BRASS)
			_space()
	_runes(0.,0.,4.85,54,1)
	_light(Y*3.5,accent,2.15,10.)
	_done("Traumblüten")
	for i in 245:
		var p:=Vector3(_r(-21.,21.),_r(1.51,14.),_r(-21.,21.))
		_box(p,Vector3(.11,.072,.178),_tone(accent),Basis(Y,i)*Basis(Z,i*.87))
	_part_at("Blütenflug",Vector3.ZERO,.075,"ring",true)

func _eternity()->void:
	stone=Color("293153")
	marble=Color("62789a")
	_shell(32.,39.,23.,Color("99eadd"),true)
	points={"stairs":Vector2(0,-35),"seal":Vector2(24,-28),"chest":Vector2(-24,-28)}
	foes=[Vector2(-2,22),Vector2(-18,18),Vector2(18,16),Vector2(-20,5),Vector2(19,1),Vector2(-19,-19),Vector2(19,-19),Vector2(0,-9)]
	_disc(-Z*6.+Y*.013,16.9,16.9,Color("28213f"),72)
	_runes(0,-6,16.47,90,1)
	_runes(0,-6,13.21,96)
	_runes(0,-6,5.84,48,1)
	for i in 12:
		var dir:=X.rotated(Y,i*PI/6)
		var p:=-Z*6.+dir*10.64+Y*.044
		_lit(p,Vector3(3.34,.04,.125),Color("ffe399"),Basis(Y,i*PI/6))
		if i%3==0:_lit(p+dir*.8,Vector3(.81,.054,.81),IVORY,Basis(Y,.25*PI))
	for s:int in [-1,1]:
		for z in [-28.,-16.,-4.,8.,20.,30.]:
			_pillar(28.*s,z,sky)
			_light(Vector3(25.1*s,4.61,z),accent,2.83,13.)
			_banner(Vector3(27.13*s,17.44,z),2.88,11.74,WINE)
		for z in [-25.,16.,31.]:
			_crystals(10.*s,z,2.73)
	_crown(0.,-21.,2.47,9.6)
	_crown(0.,9.,2.47,9.6)
	_light(Vector3(0.,5.,-7.),Color("ffe498"),2.36,16.)
	_done("Ewigkeit")
	for layer in 3:
		var r:=7.4+layer*2.
		var basis:=Basis(X,[-.37,.19,.51][layer])
		for i in 78:
			var b:=basis*Basis(Y,TAU*i/78.)
			_box(b*X*r,Vector3(.22,.15,TAU*r/78.),accent if i%3 else GOLD,b)
			if not i%6:
				_box(b*X*(r+.63),Vector3(.78,.32,.78),IVORY,b*Basis(Y,PI*.25))
				_tube(b*(X*r-Y*.24),b*(X*r-Y*_r(1.6,3.01)),.19,.015,accent,6)
		_part_at("Sternenbahn",Vector3(0.,14.6,-6.),.19*(1.-layer*1.4),"ring",true)
	# The hourglass floats above the final encounter.
	for s:int in [-1,1]:
		_tube(Y*s*4.39,Y*s*4.84,3.17,3.17,RGOLD,14)
		_tube(Y*s*4.39,Y*s*.37,2.63,.18,Color("4cafa8"),14)
		for j in 9:
			var b:=Basis(Y,j*TAU/9.)
			_beam(Y*4.27*s+b*X*2.67,Y*.28*s+b*X*.24,.12,IVORY)
			_beam(Y*4.38*s+b*X*3.,b*X*3.,.18,BRASS)
	_tube(-Y*.54,Y*.54,.117,.117,GOLD,8)
	_part_at("Stundenglas",Vector3(0,13.76,-6.),.19,"ring",true)


# The star school. Its armillary sphere echoes the clock over the outdoor door.
const SCHOLAR_BLUE=Color("17395e")
const SCHOLAR_CYAN=Color("92e6f4")
const SCHOLAR_RUBY=Color("8a3743")
const SCHOLAR_GOLD=Color("efca84")
const SCHOOL_DUMMIES=[Vector2(-4,-14),Vector2(0,-16),Vector2(4,-14)]

func _academy()->void:
	stone=Color("4a5362")
	marble=Color("ceb897")
	plaster=Color("d6c499")
	_shell(24.,24.,10.,SCHOLAR_BLUE,true)
	entry=Vector2(0,19)
	# Hall open toward the north. No dead ends between lecture wing and library.
	for side:int in [-1,1]:
		for z in [-12.,12.]:
			_divide(side*8.6,z,24.,PI/2,6.65)
			_arch(side*8.6,z,3.12,3.67,-PI*.5*side,marble)
		_divide(side*16.35,0,15.3,0.,5.4)
		_arch(side*16.35,0,2.52,3.5,0.,marble)
		# Clerestory and gallery.
		for zz in [-20.,-5.,3.,19.]:
			_space(side*8.32,zz,-PI*.5*side)
			_banner(Vector3(0,7.44,.19),1.85,4.42,SCHOLAR_BLUE if side==-1 else Color("28626e"))
			_lamp(Vector3(0,2.48,.49))
			_plant(side*7.42,zz)
		_space()
		_b(side*7.35,7.75,0,2.47,.38,48.,BEAM)
		_b(side*6.11,7.84,0,.2,.24,48.,BRASS)
		_b(side*6.21,8.85,0,.12,.17,48.,BOARD)
		for slat in 69:_b(side*6.21,8.39,slat*.69-23.62,.085,.99,.085,BRASS if slat%4==0 else BEAM)
		for zz in [-6.,4.,17.]:
			_pillar(side*5.87,zz,7.67)
			_space(side*5.87,zz)
			_banner(Y*6.91+Z*.87,1.52,3.81,SCHOLAR_BLUE)
			_lamp(Vector3(0.,2.27,1.03))
			_lamp(Vector3(0.,2.27,-1.03))
			_space()
		_table(side*5.14,9.3,3.48,1.29,"map" if side==1 else "desk",PI*.5)
		_shelf(side*5.37,23.4,PI,"books",4.45)
		_crystals(side*3.93,20.78,.85)
	_carpet(0,16,5.38,15.32,SCHOLAR_BLUE)
	_carpet(0,5.5,5.38,5.52,SCHOLAR_BLUE)
	_carpet(0,-.8,5.38,6.56,SCHOLAR_BLUE)
	_carpet(-5.9,12,6.18,3.41,SCHOLAR_BLUE)
	_carpet(5.9,12,6.18,3.41,Color("28626e"))
	_crown(0.,17.49,1.71,3.88)
	_school_rose(0.,6.15,3.72)
	_school_armillary(Vector3(0.,5.39,6.15))
	_school_wings()
	_school_arena()
	points={"rektor":Vector2(-2,10),"meister":Vector2(-16,7),"pakt":Vector2(16,-12),
		"archivarin":Vector2(-16,-9),"lehrbuch":Vector2(-20,-17),"protokoll":Vector2(5,-9),
		"falknerin":Vector2(16,7),"lehrpult":Vector2(-16,17),"nachtschrift":Vector2(-11,-17)}
	_space()
	_done("Schule der sieben Bögen")

func _school_rose(x:float,z:float,r:float)->void:
	_space(x,z)
	_disc(Y*.032,r,r,BRASS,64)
	_disc(Y*.036,r-.11,r-.11,SCHOLAR_BLUE,64)
	_disc(Y*.039,r-.46,r-.46,Color("112539"),64)
	for i in 16:
		var b:=Basis(Y,TAU*i/16.)
		var u:=b*X
		var v:=b*Z
		var p:=Y*.045
		var tip:=p+u*r*(.84 if i%2==0 else .63)
		var q:=p+u*.88
		_tri(p,tip,q-v*.31,IVORY)
		_tri(tip,p,q+v*.31,BRASS)
		_box(p+u*(r-.288),Vector3(.17,.015,.17),SCHOLAR_GOLD,b*Basis(Y,PI*.25))
	_disc(Y*.053,.71,.71,RGOLD,24)
	_disc(Y*.054,.49,.49,SCHOLAR_BLUE,24)
	_space()

func _school_armillary(p:Vector3)->void:
	_space()
	_tube(p+Y*1.94,p+Y*4.44,.074,.079,BRASS)
	_light(p-Y*.76,SCHOLAR_CYAN,1.66,10,true)
	_aura(p,3.58,SCHOLAR_CYAN,.5)
	_blob(p,Vector3.ONE*.62,SCHOLAR_CYAN,12)
	_tube_lit(p-Y*.63,p+Y*.64,.21,.21,Color("fffac8"),10)
	_done("Himmelskugel")
	for j in 3:
		var rad:=1.36+.36*j
		var tilt:=Basis(X,[.3,1.24,-1.14][j])
		for i in 44:
			var a:=tilt*(X*rad).rotated(Y,TAU*i/44)
			var b:=tilt*(X*rad).rotated(Y,TAU*(i+1)/44)
			_beam(a,b,.076,RGOLD if j!=0 else SCHOLAR_CYAN)
			if i%4==0:_box(a,Vector3.ONE*.14,IVORY,Basis(Y,PI*.25))
			if i==j*12:_blob(a,Vector3.ONE*.26,[TILE,SCHOLAR_CYAN,SCHOLAR_GOLD][j],11)
		_part_at("Astrolabium",p,[.48,-.32,.21][j],"ring",true)

func _school_wings()->void:
	# Quiet western lecture hall.
	_carpet(-16.,10.,4.2,17.42,SCHOLAR_BLUE)
	_table(-16.,4.46,6.32,1.49,"desk")
	_orders(-12.,1.24,0.)
	_shelf(-20.,.87,0.,"books",4.42)
	for side:int in [-1,1]:
		for zz in [10.,15.]:
			var x:=float(-16+side*4)
			_table(x,zz,3.45,1.36,"desk")
			_space(x,zz)
			_seat(-X*.91+Z*1.42,1.,SCHOLAR_BLUE)
			_seat(X*.91+Z*1.42,1.,SCHOLAR_BLUE)
			_block(0.,1.42,3.28,.77)
	_shelf(-21.18,23.11,PI,"books",4.16)
	_shelf(-15.91,23.11,PI,"books",5.23)
	_shelf(-11.48,23.11,PI,"books",2.63)
	_crown(-16.,11.,2.18,4.52)
	_light(Vector3(-16.,3.,6.),Color("ffcca3"),1.23,11.)
	_plant(-22.7,2.2)
	# North-west stacks, carpet, reading tables and a hollow shelf.
	_carpet(-16.,-11.,4.26,20.56,Color("255041"))
	for x in [-21.,-16.,-11.]:
		_shelf(x,-23.25,0.,"books",4.36)
		for zz in [-19.96,-8.46,-3.45]:
			if x!=-21.:continue
			_shelf(-23.19,zz,PI/2.,"books",4.38)
	_shelf(-9.36,-18.68,-PI*.5,"archive",5.94)
	_shelf(-9.36,-5.7,-PI*.5,"books",6.13)
	_table(-16.,-13.7,4.51,1.44,"desk")
	_table(-20.67,-14.53,2.6,1.32,"desk")
	_crown(-16.,-13.,2.26,4.2)
	_light(Vector3(-12.,2.61,-18.),Color("8ba1ef"),1.51,7.,true)
	# North-east pact room. A binding circle and four lecterns.
	_carpet(16.,-4.81,4.32,8.21,Color("256067"))
	_shelf(12.,-23.,0.,"bottles",5.1)
	_shelf(20.,-23.,0.,"bottles",5.1)
	for side:int in [-1,1]:
		for z in [-19.,-6.]:
			_crystals(16+side*5.19,z,1.16)
	_school_rose(16.,-13.,5.74)
	accent=SCHOLAR_CYAN
	_runes(16.,-13.,6.14,60)
	_crown(16.,-13.,2.2,4.26)
	_light(Vector3(16.,2.88,-13.),Color("769cff"),1.3,9.)
	_light(Vector3(16.,2.88,-4.),Color("caafff"),.71,8.)
	# East study. Dragon medicine on the desk.
	_carpet(16.,9.2,5.61,18.,SCHOLAR_RUBY)
	_table(16.,4.5,6.53,1.7,"desk")
	_shelf(23.,5.56,-PI*.5,"bottles",6.11)
	_shelf(23.,13.,-PI*.5,"books",5.81)
	_shelf(10.24,4.17,PI*.5,"archive",4.61)
	_table(12.,18.,4.95,2.46,"map")
	_hearth(20.24,23.27,PI,true)
	_crown(16.,10.,1.87,4.51)
	_light(Vector3(17.,3.,8.),Color("ffbf78"),1.43,11.)
	_space()
	_done("Lesezimmer, Hörsaal und Paktkammer")

func _school_arena()->void:
	accent=Color("ebbf66")
	_space(0,-13.)
	_disc(Y*.007,7.,7.,SCHOLAR_BLUE,72)
	_disc(Y*.014,6.45,6.45,Color("3b444a"),72)
	_runes(0.,-13.,6.51,60,1)
	for x in [-4.7,0.,4.7]:
		_space(x,-23.34)
		_banner(Y*8.17,2.76,6.59,SCHOLAR_BLUE if x!=0 else SCHOLAR_RUBY)
	_crown(0.,-13.32,3.11,3.19)
	_light(Vector3(0.,3.12,-14.),Color("ffd89f"),1.35,12.)
	_plant(-5.2,-22.3)
	_plant(5.2,-22.3)
	for i in SCHOOL_DUMMIES.size():
		var p:Vector2=SCHOOL_DUMMIES[i]
		_space(p.x,p.y)
		# Wooden targets with padded crosspiece, stitched cuirass and bull's eye.
		_tube(Y*.022,Y*.22,.56,.47,OAK,14)
		_tube(Y*.18,Y*2.39,.14,.12,BOARD,12)
		_box(Y*1.41,Vector3(1.68,.22,.21),BOARD)
		_tube(Y*.85,Y*1.64,.32,.49,OXBLOOD if i==1 else SLATE,12)
		_tube(Y*1.64,Y*1.72,.49,.18,BOARD,12)
		_tube(Y*1.67,Y*1.81,.15,.15,BRASS,10)
		_tube(Y*1.81,Y*2.19,.25,.25,CHALK,10)
		_tube(Y*2.19,Y*2.35,.27,.11,STEEL,10)
		_tube(Y*2.17,Y*2.22,.31,.31,INK,10)
		for side:int in [-1,1]:
			_tube(Y*1.41+X*.57*side,Y*1.41+X*.84*side,.167,.19,BRASS,8)
			_box(Y*1.97+X*side*.084+Z*.232,Vector3(.052,.073,.02),INK)
		var mid:=Y*1.34+Z*.44
		for k in 5:
			var r:=.354-.071*k
			_tube(mid+Z*(.017*k),mid+Z*(.017*k+.018),r,r,SCHOLAR_RUBY if not k%2 else IVORY,22)
		_space()
	_done("Lehrkreis und Puppen")

func _memory()->void:
	_shell(7.,8.,5.6,SLATE,true)
	points={"scentkey":Vector2(0,-3.)}
	_carpet(0.,-.5,3.8,9.,OXBLOOD)
	_box_loot(0.,-5.,1.8,MOSS)
	for sign in [-1,1]:
		_plant(4.6*sign,-6.)
		_shelf(6.*sign,-1.2,-sign*PI*.5,"books",4.)
		_light(Vector3(3.1*sign,2.4,-5.),Color("ffc16b"),1.3,8.,true)
		_space(2.2*sign,-6.8)
		_lamp(Vector3(0.,2.2,0.))
	_crown(0.,1.2,1.2,1.7)
	_done("Erinnerung")
