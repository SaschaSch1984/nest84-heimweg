extends Node3D
## Aurecanto and its surroundings. Metres, north = -Z. Only the walkable
## footprint is rasterised as obstacles. The scenery uses static mesh batches.
var obstacles: Array[Rect2] = []
var rng := RandomNumberGenerator.new()
var verts := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var material := StandardMaterial3D.new()
var origin := Vector3.ZERO
var orient := Basis.IDENTITY
var gate_leaves: Array[Node3D] = []
var gate_motion: Tween
var gate_state := -1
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

const StreamJob := preload("res://land_stream.gd")
const WindShader := preload("res://land_wind.gdshader")
const WaterShader := preload("res://land_water.gdshader")
const LAKE := Vector2(112.,157.)
const SHORE := Vector2(42.,31.)
var wind := ShaderMaterial.new()
var grass := ShaderMaterial.new()
var _heights := PackedFloat32Array()
var _roads := PackedFloat32Array()
var _old_roads := PackedFloat32Array()
var _tree_template := false
var _terrain_locked := false
var _tree_cells := {}
var _lod := {}
var _loaded := {}
var _jobs := {}
var _pending: Array[Vector2i] = []
var _prototypes: Array[Mesh] = []
var _focus := Vector2.INF
var _horizon:=preload("res://forest810.gd").new()
var _enhanced:Array=[]
var _canopy_materials:Array=[]
var _forest_active:=false
var _weather:Vector2=Vector2(-1.,-1.)
var _memorial: Node3D
var _star_gate: Node3D
var _bench_tea: Node3D
var _mill: Node3D
var _boat: Node3D
var _clock := 0.
var _setting := false
var _surface_base := 0.
var _settlement_origin := Vector2.ZERO

# Outer ring of the Atlas. The first six metres around each waystone
# stay clear so quest characters can move in and out independently.
const SITES={"anvilstead":Vector2(-343,137),"rosefield":Vector2(-358,348),"orchard":Vector2(-44,359),"haven":Vector2(301,325),"spire":Vector2(402,85),"vault":Vector2(367,-247),"wyrm":Vector2(90,-373),"bell":Vector2(-315,-336)}
const SITE_NAMES={"anvilstead":"Schmiededorf","rosefield":"Rosental","orchard":"Apfelhof","haven":"Seenwacht","spire":"Leuchtturm","vault":"Königsruinen","wyrm":"Drachennest","bell":"Glockenkloster"}
const BAYS = [Vector4(370,318,52,43), Vector4(475,115,53,51), Vector4(853,685,43,56)]
var works=preload("res://land_works.gd").new()
const Routes=preload("res://land_routes.gd")
const HALF=1024
const CELLS=HALF
const SIDE=CELLS+1
const MID=CELLS/2
const BRIDGES=[-880,-660,-365,-155,-80,80,155,365,660,880]
const SECTORS=CELLS/32
const EDGE=CELLS-.0001
var _lantern_room:Node3D
var _arms:Array[Node3D]=[]
func _ready() -> void:
	rng.seed = 604832
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.96
	material.albedo_color = Color(.87,.87,.88)
	wind.shader=WindShader
	grass.shader=WindShader
	grass.set_shader_parameter("grass",1.)
	_bake_heightfield()
	_terrain()
	_ground()
	_skyline()
	rng.state=-7709362072314342406
	_bridge()
	_city()
	_roses()
	_ruins()
	_woods()
	_detail()
	_water_and_banks()
	_outposts()
	_borderlands()
	works.make(self)
	_forest()
	_prototype_meshes()
	_terrain_locked=true
	stream(Vector2(0,40))

func _space(x:float=0,z:float=0,rot:float=0,y:float=0) -> void:
	if _setting:
		origin = Vector3(x+_settlement_origin.x,y+_surface_base,z+_settlement_origin.y)
	else:
		origin = Vector3(x,y,z)
	orient = Basis(Y,rot)

func _done(title:String,shadow:bool=true) -> void:
	_space()
	if verts.is_empty(): return
	var mesh := ArrayMesh.new()
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = verts
	a[Mesh.ARRAY_NORMAL] = normals
	a[Mesh.ARRAY_COLOR] = colors
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_material(0,material)
	var model := MeshInstance3D.new()
	model.name = title
	if title in ["Alleen","Wildkraut","Wiesen","Saumpfad","Wald"]:model.set_meta(&"legacy_herbs",true)
	model.mesh = mesh
	if title in ["Alleen","Wald","Lehrbaum"]:model.material_override=wind
	if title in ["Wiesen","Wildkraut","Schilf"]:model.material_override=grass
	if title in ["Wiesen","Wildkraut","Schilf","Saumpfad"]:model.visibility_range_end=132.
	if not shadow: model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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

func _road(a:Vector3,b:Vector3,width:float,c:Color,level:float) -> void:
	var mid:=(a+b)*.5+Y*level
	var v:=(b-a)*.5
	var u:=v.normalized().cross(Y)
	_face(mid,u*(width*.5),v,c)
	for side:int in [-1,1]:
		_face(mid+u*(side*(width*.5+.19)),u*.19,v,c.darkened(.11))
	for i in int(width*v.length()*.9):
		var p := mid+v*_r(-1,1)+u*_r(-.54,.54)*width
		_disc(p+Y*.006,_r(.06,.32),_r(.05,.21),_tone(c,.13),5)

func _ground() -> void:
	_road(Vector3(0,0,26),Vector3(0,0,62),6,Color("ceac72"),.003)
	_road(Vector3(0,0,18),Vector3(0,0,-12),6,Color("debc80"),.005)
	_road(Vector3(-32,0,-4),Vector3(12,0,-4),6,Color("c4ae8a"),.011)
	_road(Vector3(0,0,12),Vector3(45,0,12),4.6,Color("d8b27b"),.012)
	_road(Vector3(30,0,12),Vector3(30,0,-12),5,Color("c7b9a2"),.02)
	_road(Vector3(-22,0,-4),Vector3(-32,0,-30),3.7,Color("b8a074"),.017)
	_road(Vector3(0,0,-12),Vector3(0,0,-38),4,Color("b8a074"),.018)
	_road(Vector3(-1,0,36),Vector3(-25,0,39),2.8,Color("c3a26d"),.014)
	_disc(Vector3(0,.026,-2),12,10,Color("bbaa93"),20)
	_disc(Vector3(0,.032,-2),11.7,9.7,Color("e1caab"),20)
	_disc(Vector3(0,.036,-2),11.2,9.2,Color("cdbda3"),20)
	for i in 360:
		var x := _r(-11,11)
		var z := _r(-9,9)
		if x*x/121+z*z/81<1:
			_face(Vector3(x,.043,z-2),Z*.15,X*.34,_tone(Color("cebea6"),.095))
	_done("Wege",false)

func _skyline() -> void:
	for i in 208:
		var theta := TAU*float(i)/208.
		var radius := _r(1155.,1234.)/maxf(absf(cos(theta)),absf(sin(theta)))
		var p := Vector3(cos(theta)*radius,-6,sin(theta)*radius)
		var height := _r(47,159)
		var w := _r(40,61)
		var base := _tone(Color("6388a8"),.12)
		var apex := p+Vector3(_r(-7,7),height,_r(-7,7))
		var edge := p+Z*w
		var tip := edge.lerp(apex,_r(.68,.87))
		var start := tip
		for j in range(1,10):
			var next := p+Vector3(sin(TAU*j/9)*w,0,cos(TAU*j/9)*w)
			var cut := next.lerp(apex,_r(.64,.89)) if j<9 else start
			_quad(edge,next,cut,tip,_tone(base,.11))
			_tri(tip,cut,apex,_tone(Color("e5f4fa")))
			edge=next
			tip=cut
		_blob(Vector3(cos(theta)*radius*.933,-3,sin(theta)*radius*.933),Vector3(28,_r(16,54),28),_tone(Color("497a67"),.13))
	for island in [Vector3(-26,22,-54),Vector3(58,29,-26),Vector3(-50,18,55),Vector3(50,25,66),Vector3(-97,46,-85),Vector3(176,63,-141),Vector3(148,35,162),Vector3(-173,41,98)]:
		_tube(island-Y*10,island,.7,7,Color("616579"),9)
		_tube(island,island+Y*.8,7.2,7,Color("61954f"),9)
		for j in 6:
			var p:Vector3 = island+Vector3(_r(-4,4),.6,_r(-4,4))
			_tube(p,p+Y*_r(2,5),1.1,0,_tone(Color("417553")),6)
			_blob(p-Vector3(_r(-9,9),_r(5,12),_r(-8,8)),Vector3(.68,1.1,.69),Color("64717e"),4)
		_tube(island,island+Y*6,1.6,1.4,CHALK)
		_tube(island+Y*6,island+Y*11,2,0,SLATE)
		_tube(island+Y*11,island+Y*13,.16,0,GOLD)
	_done("Fernsicht",false)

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

func _lantern(p:Vector3) -> void:
	_box(p,Vector3(.32,.54,.32),Color("ffcd5c"))
	_box(p-Y*.27,Vector3(.43,.11,.43),INK)
	_box(p+Y*.29,Vector3(.46,.13,.46),SLATE)
	_tube(p+Y*.34,p+Y*.61,.32,.045,SLATE,4)
	for sx:int in [-1,1]:
		for sz:int in [-1,1]:
			_box(p+Vector3(sx*.138,0,sz*.138),Vector3(.04,.55,.04),INK)

func _bridge() -> void:
	_b(0,-.35,22,8,.64,9,Color("89796a"))
	for j in 17:
		for i in 8:
			_b(i-3.5,-.05,17.92+j*.51,.993,.116,.502,_tone(Color("c3b096"),.09))
		for s:int in [-1,1]:
			_b(s*3.86,.36,17.92+j*.51,.39,.73,.507,_tone(STONE))
			_b(s*3.86,.785,17.92+j*.51,.50,.13,.506,_tone(CHALK))
	for s:int in [-1,1]:
		_block(3.86*s,22,.45,8.5)
		_b(3.46*s,.02,22,.12,.02,8.4,BRASS)
		for j in [17.6,26.4]:
			var x:=s*3.86
			_block(x,j,.84,.83)
			_b(x,.75,j,.74,1.52,.74,STONE)
			for k in [.14,1.12,1.52]:
				_b(x,k,j,.86,.17,.86,CHALK)
			_lantern(Vector3(x,1.9,j))
			_b(x+s*.36,2.7,j,.095,5.4,.095,BEAM)
			_tube(Vector3(x+s*.36,5.39,j),Vector3(x+s*.36,5.91,j),.17,0,GOLD)
		for j in [16.,27.72]:
			_b(s*4.45,.42,j,.13,.17,2.38,OAK)
			_b(s*4.45,.84,j,.13,.13,2.38,BOARD)
			_block(s*4.45,j,.19,2.4)
			for k in [-1.12,1.12]:
				_b(s*4.45,.57,j+k,.24,1.14,.24,BEAM)
				_b(s*4.45,1.13,j+k,.3,.11,.3,BRASS)
	_done("Steinbruecke")
	# The detailed profile replaces the four cloths as one batch.
	for side:int in [-1,1]:
		for z in [17.6,26.4]:
			_banner(Vector3(side*4.91,5,z),1.31,2.84,Color("1c6082"))
	_done("Brueckentuecher")
	get_child(-1).set_meta(&"legacy_market",true)

func _window(x:float,y:float,z:float,width:float,boxes:bool=false) -> void:
	_b(x,y,z,width+.23,1.64,.145,BEAM)
	_b(x,y,z+.09,width,1.39,.082,Color("335070"))
	_b(x,y+.34,z+.132,width-.06,.64,.035,Color("64889b"))
	_b(x,y,z+.156,.09,1.46,.06,BOARD)
	_b(x,y,z+.154,width,.08,.063,BOARD)
	_b(x,y-.8,z+.146,width+.42,.12,.33,STONE)
	if boxes:
		if not _setting:sills.append(Transform3D(orient,origin+orient*Vector3(x,y-.58,z+.33)))
		_b(x,y-.73,z+.3,width+.4,.28,.32,OAK)
		for j in 4:
			var dx:=(j/3.-.5)*width
			_blob(Vector3(x+dx,y-.53,z+.33),Vector3(.32,.21,.23),_tone(Color("508348")),4)
			_blob(Vector3(x+dx,y-.38,z+.34),Vector3(.1,.13,.11),Color("fd4661"),3)

func _roof(p:Vector3,w:float,d:float,h:float,c:Color,thatch:bool=false) -> void:
	var a:=p-X*w*.5
	var b:=p+X*w*.5
	var peak:=p+Y*h
	for side:int in [-1,1]:
		var offs:=Z*side*d*.5
		if side==1:
			_tri(a+offs,b+offs,peak+offs,CHALK)
		else:
			_tri(b+offs,a+offs,peak+offs,CHALK)
		_beam(a+offs,b+offs,.19,BEAM)
		_beam(p+offs,peak+offs,.155,BEAM)
		for s:int in [-1,1]:
			_beam(peak+offs,p+X*s*w*.5+offs,.2,BEAM)
			_beam(p+X*s*w*.22+offs,p+X*s*w*.22+Y*h*.55+offs,.13,BEAM)
	for s:int in [-1,1]:
		var edge:=p+X*s*(w*.5+.53)-Y*.3
		var pitch:=peak-edge
		var depth:=d+.99
		var axis:=Basis(X,Vector3.UP,Z)
		axis.x= -pitch.normalized()*s
		axis.y = Z.cross(axis.x)
		_box(edge+pitch*.5,Vector3(pitch.length(),.265,depth),c,axis)
		_box(edge,Vector3(.28,.28,depth+.07),BEAM,axis)
		for side:int in [-1,1]:
			_beam(edge+Z*side*depth*.5,peak+Z*side*depth*.5,.31,c.darkened(.29))
		if not thatch:
			for i in range(1,8):
				_box(edge+pitch*i*.125+axis.y*.14,Vector3(.08,.063,depth),c.darkened(.10),axis)
	_box(peak,Vector3(.36,.43,d+1.3),c.darkened(.21))

func _house(x:float,z:float,w:float,d:float,levels:int,roof:Color,rot:float=0,rose:bool=false) -> void:
	_space(x,z,rot)
	_block(0,0,w+.3,d+.42)
	var h:=3.15*levels
	_b(0,h*.5,0,w,h,d,CHALK if not rose else Color("e6dac4"))
	_b(0,.35,0,w+.17,.7,d+.17,STONE)
	for i in levels+1:
		_b(0,i*3.15+.09,0,w+.31,.22,d+.31,BEAM)
	for s:int in [-1,1]:
		for t:int in [-1,1]:
			_b(w*.5*s,h*.5,d*.5*t,.28,h+.14,.28,BEAM)
		for j in range(1,4):
			_b(w*.5*s,h*.5,(j*.25-.5)*d,.17,h,.17,OAK)
		for i in levels:
			var yy:=i*3.15+1.61
			for j in 4:
				var p:=Vector3(.5*w*s,yy,(j*.25-.375)*d)
				if j%2==0:
					_box(p,Vector3(.16,1.56,1.3),BEAM)
					_box(p+X*.082*s,Vector3(.04,1.33,1.09),SLATE)
					_box(p+X*.12*s,Vector3(.05,1.45,.10),BOARD)
				else:
					var v:=Vector3(0,1.52,d*.125*s)
					_beam(p-v,p+v,.13,OAK)
	var bays:=2 if w>=10 else 1
	var spacing:=w/(bays*2+1.)
	for j in range(-bays,bays+1):
		if j!=bays:
			_b((j+.5)*spacing,h*.5,d*.5,.17,h,.2,OAK)
			_b((j+.5)*spacing,h*.5,-d*.5,.17,h,.2,OAK)
		for i in levels:
			var back:=Vector3(j*spacing,1.64+i*3.15,-d*.5)
			_box(back,Vector3(1.43,1.67,.17),BEAM)
			_box(back-Z*.09,Vector3(1.22,1.44,.07),SLATE)
			_box(back-Z*.134,Vector3(1.24,.088,.061),BOARD)
			_box(back-Z*.14,Vector3(.1,1.5,.063),BOARD)
			_box(back-Z*.15-Y*.84,Vector3(1.66,.125,.31),STONE)
			if j==0 and i==0: continue
			_window(j*spacing,1.64+i*3.15,d*.5,clampf(spacing*.51,1.05,1.55),i==1 and j!=0)
	var front:=d*.5
	_b(0,1.33,front,2.22,2.66,.35,BEAM)
	for s:int in [-1,1]:
		_b(s*.45,1.19,front+.18,.84,2.42,.09,OAK)
		_b(s*.17,1.16,front+.254,.13,.2,.13,GOLD)
		for h0 in [.46,2.04]:
			_b(s*.48,h0,front+.24,.8,.104,.09,BRASS)
	_b(0,.095,front+.34,2.4,.19,.68,STONE)
	if rose: _rose(Vector3(0,2.74,front+.27),.4,X)
	_roof(Vector3(0,h,0),w,d,w*.42,roof)
	_b(w*.29,h+w*.168,d*-.22,.79,w*.45,.68,STONE)
	_b(w*.29,h+w*.391,d*-.22,.96,.29,.86,BEAM)
	_done("Fachwerk")

func _tower(x:float,z:float,h:float,w:float,shade:Color,old_cloth:bool=false) -> void:
	_space(x,z)
	_block(0,0,w,w)
	_b(0,h*.5,0,w,h,w,Color("ccbca1"))
	for k in [0.14,.6,1.]:
		_b(0,h*k,0,w+.39,.34,w+.39,STONE)
	_b(0,h+w*.26,0,w*.94,w*.54,w*.94,SLATE)
	for s:int in [-1,1]:
		for t:int in [-1,1]:
			_b(w*.43*s,h+w*.26,w*.43*t,.34,w*.6,.34,CHALK)
		_b(w*.5*s,h*.76,0,.11,w*.65,w*.18,SLATE)
		_b(0,h*.76,w*.5*s,w*.18,w*.65,.11,SLATE)
	_b(0,h+w*.54,0,w+.22,.31,w+.22,BEAM)
	var p:=Vector3(0,h+w*.55,0)
	_tube(p,p+Y*w*.9,w*.81,w*.34,shade,8)
	_tube(p+Y*w*.9,p+Y*w*1.85,w*.42,.04,shade,8)
	_tube(p+Y*w*1.85,p+Y*w*2.35,.098,0,GOLD)
	_blob(p+Y*w*1.85,Vector3(.27,.29,.27),GOLD)
	_tri(p+Y*w*2.26,p+Y*w*1.99,p+Y*w*2.06+X*2,Color("c6373b"))
	_tri(p+Y*w*1.99,p+Y*w*2.26,p+Y*w*2.06+X*2,Color("c6373b"))
	if h>8. and not old_cloth:
		_banner(Vector3(0,h*.59,w*.5+.12),w*.54,h*.46,Color("15627a"))
	_done("Turm")
	if old_cloth:
		_space(x,z)
		_banner(Vector3(0,h*.59,w*.5+.12),w*.54,h*.46,Color("15627a"))
		_done("Turmtuch")
		get_child(-1).set_meta(&"legacy_market",true)

func _booth(x:float,z:float,c:Color,rot:float) -> void:
	_space(x,z,rot)
	_block(0,0,4,.9)
	_b(0,.54,0,4,1.08,.88,OAK)
	_b(0,1.11,0,4.22,.13,1.14,BOARD)
	for s:int in [-1,1]:
		_b(s*1.89,1.28,0,.161,2.6,.18,BEAM)
	for j in 9:
		var col:=c if j%2==0 else Color("ffedc5")
		_box(Vector3((j-4)*.5,2.81,0),Vector3(.503,.1,2.8),col,Basis(X,.24))
		_b((j-4)*.5,2.32,1.35,.501,.34,.09,col)
		for k in 2:
			_blob(Vector3((j-4)*.41,1.28,k*.36-.18),Vector3(.19,.168,.17),Color("de4133") if j<5 else GOLD,4)
	_done("Markt")

func _city() -> void:
	_house(-22,-14.5,12,8.2,3,TILE)
	_tower(-14,-14,12,4,SLATE,true)
	_tower(-26.5,-18.4,15,4,SLATE,true)
	_house(-7.8,-16.2,7,6,2,TILE)
	_house(8,-16.5,8,7,3,TILE.darkened(.15))
	_tower(12.4,-12,9.3,3.8,SLATE,true)
	_house(-16,6.4,8.4,6.4,2,TILE,PI)
	_house(-30,7.3,10,7,2,SLATE,PI)
	_house(-44,-1,8,9,2,TILE,PI*.5)
	_house(9.4,4.3,6.1,5.4,2,TILE,-PI*.5)
	_house(47,-48,8.3,8.2,2,SLATE)
	_tower(51,-53,13,5.2,SLATE)
	_booth(3.9,-7.2,Color("cb4938"),0)
	get_child(-1).set_meta(&"legacy_market",true)
	_booth(-7,1.5,Color("298777"),PI*.5)
	get_child(-1).set_meta(&"legacy_market",true)
	_space(-22,-10.03)
	for s:int in [-1,1]:
		_banner(Vector3(s*2.32,5.78,.11),1.34,4.4,Color("17677d"))
	_done("Gildentuecher")
	get_child(-1).set_meta(&"legacy_market",true)
	_space(-22,-10.03)
	for s:int in [-1,1]:
		_lantern(Vector3(s*1.35,2.35,.2))
	for j in 11:
		var t:=j*.1
		var p := Vector3(-7+t*16,6.-sin(t*PI)*1.8,12)
		var v := p+Vector3(1.61,-.58*cos(t*PI),0)
		_beam(p,v,.04,BEAM)
		var col:Color=[Color("ce4337"),Color("e9c24c"),Color("25849a")][j%3]
		_tri(p,v,(p+v)*.5-Y*.92,col)
		_tri(v,p,(p+v)*.5-Y*.92,col)
	for xx in [-7,10.6]:
		_b(xx,3.21,12,.21,6.42,.21,BOARD)
		_block(xx,12,.24,.24)
	_done("Gildenzeichen")

## The iron roses are real bas-reliefs, even at grazing angles.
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

func _wall(x:float,z:float,length:float,rotation:float,flowers:int,lights:int) -> void:
	_space(x,z,rotation)
	_block(0,0,length,.76)
	_b(0,1.66,0,length,3.32,.68,Color("c3bab0"))
	_b(0,3.404,0,length+.13,.192,.86,Color("6d7080"))
	_b(0,.325,0,length,.64,.78,Color("85828a"))
	for i in flowers:
		var xx:=(float(i+.5)/flowers-.5)*length
		_rose(Vector3(xx,1.96,.419),.73,X)
	for i in lights:
		var xx:=(float(i+.5)/lights-.5)*length
		_b(xx,1.65,0,.61,3.3,.81,Color("9e9998"))
		_lantern(Vector3(xx,3.85,0))
	for k in int(length*1.35):
		var xx:=_r(-length*.46,length*.46)
		_b(xx,_r(.47,3.16),0,_r(.21,.85),_r(.15,.32),.69,_tone(Color("b1aba6")))
	_done("Rosenmauer")

func _gate(x:float,z:float,closed:bool) -> void:
	_space(x,z,PI if closed else 0.)
	var masonry:=Color("cfbc9d")
	for side:int in [-1,1]:
		var xx:=side*3.
		_block(xx,0,1.08,1.45)
		_b(xx,2.36,0,1.04,4.7,1.42,masonry)
		for height in [.21,3.55,4.61]:
			_b(xx,height,0,1.25,.25,1.63,SLATE)
		_b(xx,4.97,0,.88,.65,.95,STONE)
		_tube(Vector3(xx,5.25,0),Vector3(xx,6.35,0),.9,.05,SLATE,4)
		_tube(Vector3(xx,6.33,0),Vector3(xx,6.85,0),.11,.02,GOLD)
		_lantern(Vector3(xx,2.78,.85))
		_b(xx,2.99,.71,.24,.08,.51,INK)
		_rose(Vector3(xx,1.65,.72),.52,X)
	_b(0,4.17,0,5.5,.9,1.17,masonry)
	_b(0,4.75,0,5.32,.27,1.49,SLATE)
	_b(0,4.31,.605,1.54,1.59,.18,SLATE)
	_b(0,4.31,.72,1.41,1.45,.12,Color("d4d7da"))
	_rose(Vector3(0,4.31,.79),.67,X)
	if closed:
		_block(0,0,5,.36)
		for j in 18:
			_b((j-8.5)*.274,1.91,0,.266,3.78,.29,_tone(OAK))
		for y in [.35,1.79,3.31]:
			_b(0,y,0,5,.18,.4,INK)
	_done("Tor")

func _coach(z:float,long:bool) -> void:
	_space(43,z)
	var d:=9.6 if long else 5.2
	var w:=3.28 if long else 3.
	var cap:=3.57 if long else 3.15
	var body:=Color("1d2232")
	var edge:=Color("555867")
	var hub:=Color("adb1b3")
	_block(0,0,w+.79,d+.21)
	_b(0,1,0,w,.63,d,INK)
	_b(0,(cap+1.)*.5,0,w-.21,cap-1.,d-.23,body)
	_b(0,cap,0,w+.15,.23,d+.15,edge)
	_b(0,cap+.13,0,w-.15,.08,d-.15,body)
	for h in [1.32,2.39]:
		_b(0,h,0,w+.04,.079,d+.02,edge)
	for side:int in [-1,1]:
		var u:=X*side
		var f:=Z*side
		for i in [1,-1]:
			_b((w*.5-.07)*side,(cap+1.)*.5,(d*.5-.06)*i,.26,cap-1.,.26,edge)
		var stations:=[-3.54,-1.62,1.62,3.54] if long else [-1.6,1.6]
		for ax:float in stations:
			var p:=u*(w*.5-.15)+Y*.79+Z*ax
			_tube(p,p+u*.53,.78,.785,INK,14)
			_tube(p+u*.535,p+u*.575,.61,.59,edge,14)
			_tube(p+u*.578,p+u*.59,.49,.48,body,12)
			for k in 4:
				var v:=Vector3(0,cos(k*PI/4.),sin(k*PI/4.))*.44
				var hub_center:=p+u*.62
				_beam(hub_center+v,hub_center-v,.075,edge)
			_tube(p+u*.62,p+u*.74,.21,.15,BRASS,8)
			_b((w*.5-.035)*side,2.,ax, .13,.89,1.7,INK)
			_b((w*.5+.036)*side,2.,ax, .12,.74,1.48,edge)
			_b((w*.5+.12)*side,2.,ax, .07,.29,1.12,Color("141932"))
			_b((w*.5+.13)*side,2.32,ax, .11,.06,1.32,hub)
		var p_side:=u*(w*.5+.015)+Y*(2.24 if long else 2.12)
		_box(p_side,Vector3(.17,1.5,1.47),edge)
		_box(p_side+u*.09,Vector3(.06,1.35,1.31),hub)
		_rose(p_side+u*.128,.63,-Z*side)
		var mark:=Y*1.97+f*(d*.5+.02)
		_box(mark,Vector3(1.13,1.16,.14),edge)
		_box(mark+f*.08,Vector3(1.,1.02,.08),hub)
		_rose(mark+f*.14,.49,side*X)
		_b(0,cap-.48,side*d*.5,2.47,.38,.13,INK)
		_b(0,cap-.49,side*(d*.5+.076),2.21,.2,.04,Color("345875"))
		_lantern(Vector3((w*.5-.33)*side,1.89,d*.5+.19))
	if long:
		for j in [-3.,0.,3.]:
			var p:=Vector3(0,cap+.13,j)
			_tube(p,p+Y*.66,.9,.95,edge,10)
			_tube(p+Y*.665,p+Y*.69,.79,.78,INK,10)
			for k in 6:
				var theta:=k*TAU/6.
				var pos:=p+Vector3(sin(theta)*.82,.81,cos(theta)*.82)
				_box(pos,Vector3(.58,.36,.19),body,Basis(Y,theta))
	else:
		_beam(Vector3(0,.82,d*.5),Vector3(0,.82,d*.5+1.15),.19,edge)
	_done("Manawagen" if long else "Kutschenanhaenger")

func _roses() -> void:
	_wall(21,8,12,0,2,2)
	_wall(40.5,8,15,0,2,2)
	_wall(28,-22,26,PI,5,4)
	_wall(47,-22,2,PI,1,0)
	_wall(48,-7,30,PI*.5,5,5)
	_wall(15,-7,30,-PI*.5,5,5)
	_gate(30,8,false)
	_gate_leaves()
	_gate(43.5,-22,true)
	_house(29.8,-15.6,16.3,9.7,3,SLATE,0,true)
	_space(29.8,-10.52)
	_rose(Vector3(0,12.25,.13),1.42,X)
	for s:int in [-1,1]:
		_lantern(Vector3(s*1.42,2.43,.1))
		_b(s*3.1,2.65,.15,1.75,2.91,.1,Color("b1b8c2"))
		_rose(Vector3(s*3.1,2.95,.22),.78,X)
	_done("Rosenhaus")
	_space(43,-7.7)
	_b(0,4.92,0,7,.2,24,BEAM)
	for s:int in [-1,1]:
		_box(Vector3(s*1.76,5.18,0),Vector3(3.75,.24,24.3),SLATE,Basis(Z,-s*.117))
		for t in [-11.6,-7.2,.0,7.2,11.6]:
			_b(s*3.14,2.45,t,.31,4.91,.31,OAK)
			_b(s*3.14,.29,t,.54,.58,.54,STONE)
			_block(s*3.14,t,.54,.54)
			_beam(Vector3(s*3.14,3.9,t),Vector3(s*2.39,4.9,t),.21,BEAM)
		_b(s*3.14,4.72,0,.31,.32,24,OAK)
	_done("Unterstand")
	_coach(-2.51,true)
	_coach(-12.2,false)
	_space(36,5.45)
	for s:int in [-1,1]:
		for t:int in [-1,1]:
			_b(s*1.25,2.8,t*1.25,.29,5.6,.29,OAK)
		_b(s*1.25,4.46,0,.15,.86,2.56,BOARD)
		_b(0,4.46,s*1.25,2.56,.86,.15,BOARD)
	_b(0,3.96,0,3.16,.17,3.16,BEAM)
	_block(0,0,2.84,2.84)
	_tube(Y*5.61,Y*7.26,2.48,0,SLATE,8)
	_b(0,5.53,0,3.3,.16,3.3,BEAM)
	_b(-.96,5.1,1.31,.18,.78,.18,INK)
	_lantern(Vector3(1.,5.03,1.27))
	_done("Wachturm")
	_space(21,.2)
	_b(0,.55,0,2.67,.17,.62,BOARD)
	_b(0,.99,-.35,2.67,.47,.13,OAK)
	for s:int in [-1,1]:
		_b(s,.52,0,.14,1.04,.59,BEAM)
	_block(0,0,2.7,.76)
	_done("Gartenbank")
	_tree(19.2,-2.5,5.7,false,true)
	for j in 8:
		_blob(Vector3(17.2,.57,-8-j*1.5),Vector3(.72,.74,.87),_tone(Color("56844c")))
	_done("Wirtschaftshof")

func _crystal(p:Vector3,h:float,col:Color) -> void:
	var v:=Vector3(-.2,.72,.07)*h
	_tube(p,p+v,h*.15,h*.215,col,5)
	_tube(p+v,p+v*1.41,h*.216,0,col.lightened(.23),5)
	v=Vector3(.34,.5,-.09)*h
	_tube(p,p+v,h*.08,h*.13,col,5)
	_tube(p+v,p+v*1.32,h*.135,0,col.lightened(.13),5)

func _ruins() -> void:
	_space(0,-45)
	var c:=Color("615c75")
	var purple:=Color("9e59c6")
	_disc(Y*.028,10.6,10.6,Color("827b81"),28)
	_disc(Y*.033,9.7,9.7,Color("a7a097"),28)
	for i in 28:
		var u:=Vector3(cos(i*TAU/28),0,sin(i*TAU/28))
		var v:=Y.cross(u)
		_face(u*8.6+Y*.037,u*.69,v*.89,_tone(Color("8e8890")))
		if i%2==0:
			_face(u*7.1+Y*.039,(u+v)*.27,(v-u)*.27,purple)
	for i in 16:
		var theta:=i*TAU/16.
		if i in [3,4,5,11,12,13]: continue
		var p:=Vector3(cos(theta)*10.15,0,sin(theta)*10.15)
		var h:=_r(1.7,5.9)
		_block(p.x,p.z,1.46,1.46)
		_box(p+Y*.3,Vector3(1.8,.6,1.8),c)
		_tube(p+Y*.59,p+Y*h,.81,.65,Color("817887"),7)
		_box(p+Y*h,Vector3(1.6,.41,1.6),c)
		if i%3==0: _crystal(p+Y*h,1.6,purple)
	for s:int in [-1,1]:
		var x:=4.4*s
		_block(x,-7.2,2.,2.)
		for i in 7:
			_b(x,.5+i,-7.2,1.86,.97,1.97,_tone(c))
		for y in [.34,5.8,7.]:
			_b(x,y,-7.2,2.4,.51,2.45,Color("464355"))
		_b(x,3.8,-6.18,.16,3.84,.12,purple.lightened(.24))
		_crystal(Vector3(x,7.,-7.2),2.,purple)
		_beam(Vector3(x,7.,-7.2),Vector3(0,9.,-7.2),1.31,c)
		_beam(Vector3(x,7.,-6.46),Vector3(0,9.,-6.46),.16,purple)
		_crystal(Vector3(s*4.2,0,9.1),2.6,purple)
		_block(s*4.2,9.1,1.44,.94)
	_b(0,8.8,-7.2,1.81,2.3,1.85,Color("45405b"))
	_box(Vector3(0,8.9,-6.21),Vector3(1.,1.,.22),purple,Basis(Z,PI/4))
	_box(Vector3(0,8.9,-6.02),Vector3(.66,.66,.23),Color("efabff"),Basis(Z,PI/4))
	_done("Vergessene Halle")
	for s:int in [-1,1]:
		_space(28+s*9.5,-49,-s*.12)
		_block_tent()
		for q:int in [-1,1]:
			var p:=Vector3(q*1.54,1.35,0)
			_box(p,Vector3(4.41,.11,5.6),Color("8c4537"),Basis(Z,-q*.74))
			for j in [-2.9,2.9]:
				_beam(Vector3(q*3.1,-.12,j),Vector3(q*.05,2.94,j),.17,BEAM)
		_b(0,2.72,0,.24,.18,6.54,BEAM)
		_tri(Vector3(0,2.74,-2.74),Vector3(3,0,-2.74),Vector3(-3,0,-2.74),Color("754333"))
		_tri(Vector3(0,2.74,-2.74),Vector3(-3,0,-2.74),Vector3(3,0,-2.74),OAK)
	_done("Zeltlager")
	_space(28,-46)
	_disc(Y*.007,2.2,2.,Color("856854"))
	for i in 9:
		var p:=Vector3(cos(i*TAU/9),.21,sin(i*TAU/9))
		_blob(p,Vector3(.4,.36,.37),_tone(Color("72686a")),4)
		_tube(p*.48,p*.36+Y*_r(.57,1.35),.32,0,_tone(Color("ff9031")),5)
	_tube(Y*.14,Y*1.55,.47,.02,GOLD)
	_done("Feuerstelle")

func _block_tent() -> void:
	var old:=orient
	orient=Basis.IDENTITY
	_block(0,0,6.75,6.36)
	orient=old

func _tree(x:float,z:float,h:float,pine:bool=false,fruit:bool=false) -> void:
	_space(x,z)
	var size:=clampf(h*.078,.36,.91)
	if not _tree_template and absf(x)<57 and absf(z)<61:
		_block(0,0,size,size)
		_disc(Y*.009,h*.23,h*.21,Color("688848"),8)
		_disc(Y*.014,h*.13,h*.11,Color("56713d"),7)
	var p:=Y*h*.57
	_tube(Vector3.ZERO,p,h*.069,h*.028,Color("744c3c"),6)
	if pine:
		var tint:=_tone(Color("296150"),.18)
		for j in 3:
			var height:=h*(.23+.194*j)
			_tube(Y*height,Y*(height+h*(.48-.041*j)),h*(.264-j*.05),0,tint.lightened(j*.047),7)
		return
	var leaves:=_tone(Color("5d9c3d") if rng.randf()>.22 or fruit else Color("cc692e"),.14)
	for j in 4:
		var u:=Vector3(cos(1.571*j),0,sin(1.571*j))
		var base:=h*u*_r(.18,.27)+Y*_r(.52,.67)*h
		_tube(Y*h*.33,base,h*.038,h*.014,OAK,5)
		_blob(base,Vector3(.247,.216,.247)*h,_tone(leaves),6)
		if fruit:
			for i in 5:
				_blob(base+u*.161*h+Vector3(_r(-.54,.54),_r(-.79,.16),_r(-.54,.54)),Vector3(.135,.142,.135),Color("d53232"),4)
	_blob(Y*h*.793,Vector3(.355,.27,.325)*h,leaves.lightened(.11),7)

func _tuft(p:Vector3,h:float,c:Color,flower:bool) -> void:
	for j in 3:
		var v:=Vector3(cos(j*2.1),0,sin(j*2.1))
		var u:=v.cross(Y)*h*.21
		var top:=p+v*h*.66+Y*h*_r(.6,1.19)
		_tri(p+u,p-u,top,c)
		_tri(p-u,p+u,top,c)
	if flower:
		var color:=Color("faf3d5")
		if rng.randf()>.49: color=Color("f7b621") if rng.randf()>.4 else Color("c74e6a")
		var mid:=p+Y*h*1.11
		_tri(p-X*.024,p+X*.024,mid,c)
		_tri(p+X*.024,p-X*.024,mid,c)
		var r:=h*.29
		_tri(mid-X*r,mid+Z*r,mid+Y*r,color)
		_tri(mid+Z*r,mid+X*r,mid+Y*r,color)
		_tri(mid+X*r,mid-Z*r,mid+Y*r,color)
		_tri(mid-Z*r,mid-X*r,mid+Y*r,color)

var wilds:=[]
var town_woods:=[]
var sills:=[]
const AVENUE:=[[-8.8,31,9.2],[11.,35,10.5],[-5.7,46.6,7.],[6.3,45.,8.],[-7.,13.,6.1],[12.8,15.2,7.1],[-25.8,13.7,9.],[-15.,14.,7.],[-35.,12.,6.],[48.,14.1,8.3],[-37.,-10.,7.2],[-38.,3.,5.2],[-12.,-25.,8.7],[10.,-26.,7.1],[52,2,7.7],[-26.,-23.,6.9],[-7.,-28.,6.4],[9.1,31.,6.7]]
func _woods() -> void:
	for loc in AVENUE:
		_tree(loc[0],loc[1],loc[2])
	_done("Alleen")
	rng.state=6329815056136575060
	for cluster in [[-51,-44],[-30,-53],[-19,-35],[17,-57],[47,-32],[-50,35],[-38,53],[-14,50],[24,42],[45,48],[-49,-17]]:
		for i in 8:
			var x:float=cluster[0]+_r(-7.,7.)
			var z:float=cluster[1]+_r(-6.,6.)
			if Vector2(x,z).distance_to(Vector2(-24,-41))<2.6: z+=3.8
			if x>40. and z< -40.: z+=6.
			var h:=_r(4.3,11.3)
			if absf(x)<25 and z< -48:continue
			if x< -45 and z>28.:continue
			town_woods.append(Vector4(x,z,h,float(i%4!=3)))
			_tree(x,z,h,i%4!=3)
		_done("Wald")
	for j in 4:
		_space()
		for i in 350:
			var x:=_r(-56,56)
			var z:=_r(-60,60)
			if absf(x)<3.6: continue
			if z>17.9 and z<26.: continue
			if x>13 and x<49 and z>-23 and z<14.8: continue
			if x>-44 and x<14 and z>-21 and z<12: continue
			if x>-12 and x<12 and z<-33: continue
			if int(x>0)+2*int(z>0)!=j: continue
			var p:=Vector3(x,0,z)
			wilds.append(p)
			for k in 5:
				_tuft(p+Vector3(_r(-1,1),0,_r(-1,1)),_r(.17,.48),_tone(Color("4a8039"),.27),k==1)
		_done("Wildkraut",false)
	for s:int in [-1,1]:
		_space()
		for j in 120:
			var z:=_r(27.,53.)
			var x:=s*_r(3.21,6.64)
			var pos:=Vector3(x,0,z)
			_tuft(pos,_r(.17,.48),_tone(Color("508635"),.24),j%3!=0)
			if j%4==0:
				_disc(Vector3(_r(2.85,3.43)*s,.022,z),_r(.11,.29),_r(.13,.33),Color("95b84e"),6)
		for j in 80:
			var pos:=Vector3(s*_r(5.,45.),0,_r(15.5,17.92))
			_tuft(pos,_r(.23,.66),_tone(Color("4a8039"),.21),j%2==0)
			pos.z=_r(26.,27.93)
			_tuft(pos,_r(.25,.68),_tone(Color("4a8039"),.19),j%4==0)
		_done("Wiesen",false)

func _detail() -> void:
	# Two worn wheel tracks with irregularly set cobbles, overlaid grass margins.
	_space()
	for s:int in [-1,1]:
		for i in 83:
			var p:=Vector3(s*_r(1.11,1.71),.017,26.72+.333*i)
			_face(p,X*_r(.21,.47),-Z*_r(.06,.167),_tone(Color("c6a066"),.084))
		for i in 86:
			var p:=Vector3(s*_r(1.86,3.21),.024,_r(26.56,58.))
			var size:=_r(.045,.157)
			_disc(p,size,size*.74,_tone(Color("debf89"),.15),6)
		for j in 6:
			var z:=_r(28,45)
			if s<0 and z>34 and z<39: continue
			var x:=s*_r(5.,7.6)
			var p:=Vector3(x,.23,z)
			for k in 4:
				_blob(p+Vector3(_r(-.6,.6),_r(-.19,.24),_r(-.72,.72)),Vector3(.63,.57,.62),_tone(Color("549341"),.18),5)
			for k in 9:
				_tuft(p+Vector3(_r(-1,1),-.23,_r(-1,1)),_r(.26,.65),_tone(Color("558136"),.2),k%2==0)
	_done("Saumpfad",false)
	# Cottage garden, orchard and rose borders.
	for s:int in [-1,1]:
		for j in 8:
			var p:=Vector3(29.8+s*_r(5.5,7.7),.24,_r(-10.,-9.62))
			_blob(p,Vector3(.43,.42,.34),_tone(Color("367346")),4)
			for k in 3:
				_blob(p+Vector3(_r(-.31,.31),_r(.19,.42),_r(-.21,.21)),Vector3(.08,.094,.1),_tone(Color("ab1844")),4)
	for j in 14:
		var p:=Vector3(16.26,.14,4.9-j*.73)
		_blob(p,Vector3(.56,.41,.69),_tone(Color("33834a")),5)
		for k in 2:
			_blob(p+Vector3(_r(-.32,.32),_r(.2,.48),_r(-.3,.3)),Vector3(.08,.096,.095),_tone(Color("d83650")),5)
	for j in 44:
		var p:=Vector3(_r(17.,21.84),0,_r(-6.43,3.45))
		_tuft(p,_r(.14,.37),_tone(Color("468134"),.17),j%2==0)
	_disc(Vector3(29.8,.029,-6.8),3.7,3.2,Color("968e89"))
	_disc(Vector3(29.8,.032,-6.8),3.42,2.95,Color("cbb799"))
	_disc(Vector3(29.8,.035,-6.8),2.75,2.36,Color("aaa197"))
	_done("Rosengarten")
	# Alternating barrels and timber crates in the small market.
	for point in [Vector2(-9.5,1.4),Vector2(-4.3,-10.2),Vector2(12.,8.46),Vector2(-26.,-8.74)]:
		_space(point.x,point.y)
		_block(0,0,2.28,1.03)
		for j in 2:
			var p:=X*(j*1.12-.56)
			_tube(p,p+Y*.64,.405,.512,BOARD,9)
			_tube(p+Y*.64,p+Y*1.26,.512,.41,BOARD,9)
			for k in [.21,.66,1.09]:
				var w:=.535 if k==.66 else .46
				_tube(p+Y*k,p+Y*(k+.064),w,w,SLATE,9)
	_done("Faesser")
	_space()
	for j in range(18):
		var x:=_r(-55,55)
		if absf(x)<7: continue
		var p:=Vector3(x,0,26.19 if j%2==0 else 17.82)
		for k in 5:
			var a:=p+X*_r(-1,1)
			var b:=a+Vector3(.16,_r(.35,.91),.1)
			_tube(a,b,.023,.021,Color("809245"),3)
			_tube(b,b+Y*.22,.062,.047,Color("a96231"),5)
	_done("Schilf",false)

## Navigation is separately controlled by the player's relationship to the house.
## First call synchronises a loaded save, subsequent calls animate both leaves.
func _gate_leaves() -> void:
	for side:int in [-1,1]:
		var oak := Color("754434")
		var metal := Color("373448")
		var trim := Color("cda86d")
		for i in 8:
			var x:= -side*(.157+.302*i)
			_b(x,1.9,0,.293,3.54,.169,oak.darkened(.08*(i%3)))
		var center:=-side*1.22
		for x in [.12,2.34]:
			_b(-side*x,1.9,0,.17,3.62,.237,metal)
		for y in [.27,1.28,3.53]:
			_b(center,y,0,2.446,.18,.264,metal)
			for k in 5:
				var p:=Vector3(-side*(.21+k*.507),y,.128)
				_tube(p,p+Z*.057,.058,.048,trim,6)
		for y in [.39,3.405]:
			_b(center,y,0,2.37,.043,.195,trim)
		var shield:=Vector3(center,2.38,.118)
		_tube(shield,shield+Z*.088,.844,.815,metal,8)
		_tube(shield+Z*.089,shield+Z*.131,.742,.722,trim,8)
		_tube(shield+Z*.132,shield+Z*.148,.664,.654,Color("d4d7da"),8)
		_rose(shield+Z*.156,.585,X)
		var grip:=Vector3(-side*2.07,1.62,.143)
		_tube(grip,grip+Z*.093,.143,.111,metal,8)
		_tube(grip+Z*.095,grip+Z*.184,.08,.08,BRASS,8)
		var ring:=grip-Y*.106+Z*.186
		for k in 8:
			var a:=k*PI/4
			var b:=a+PI/4
			_beam(ring+Vector3(cos(a),sin(a),0)*.142,ring+Vector3(cos(b),sin(b),0)*.142,.044,trim)
		_beam(Vector3(side*-.15,.32,-.13),Vector3(side*-2.29,3.51,-.13),.139,BEAM)
		_done("Torfluegel")
		var leaf:Node3D=get_child(-1)
		leaf.position=Vector3(30+side*2.469,0,8.)
		leaf.rotation.y= -side*PI*.54
		gate_leaves.append(leaf)

func set_gate(open:bool) -> void:
	if gate_state==int(open) or gate_leaves.is_empty(): return
	if gate_motion and gate_motion.is_valid(): gate_motion.kill()
	var angle:=PI*.54 if open else 0.
	if gate_state<0 or not is_inside_tree():
		gate_leaves[0].rotation.y=angle
		gate_leaves[1].rotation.y=-angle
	else:
		gate_motion=create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		gate_motion.tween_property(gate_leaves[0],"rotation:y",angle,.85)
		gate_motion.tween_property(gate_leaves[1],"rotation:y",-angle,.85)
	gate_state=int(open)

## The playable square is sampled every two metres. Each cell has the same
## diagonal for rendered terrain, walkers, creatures and streamed ground cover.
const PLATEAUS = [
	# centre x, z, inner radius, elevation
	Vector4(0,-115,12,10),Vector4(63,71,11,0), Vector4(72,83,10,0),
	Vector4(-108,-111,27,9), Vector4(-110,80,18,4),
	Vector4(0,-159,15,12), Vector4(152,-118,20,19),
	Vector4(-194,-180,20,25), Vector4(191,75,15,10),
	Vector4(-166,170,16,8),Vector4(-30,172,18,5),
	Vector4(15,220,10,8),Vector4(-153,-46,14,7),
	Vector4(-343,137,32,14),Vector4(-358,348,34,8),
	Vector4(-44,359,32,11),Vector4(301,325,31,5),
	Vector4(402,85,25,5),Vector4(367,-247,36,23),
	Vector4(90,-373,34,49),Vector4(-315,-336,36,35)
]
# Only used to reproduce the original RNG sequence while generating the
# central trees of existing saves. The atlas and live terrain share TRAILS.
const LEGACY_TRAILS=[
	[Vector2(0,58),Vector2(-25,69),Vector2(-70,73),Vector2(-88,87),Vector2(-110,85),Vector2(-151,71),Vector2(-155,40),Vector2(-155,0),Vector2(-153,-46),Vector2(-140,-75),Vector2(-108,-102)],
	[Vector2(0,57),Vector2(26,62),Vector2(63,71),Vector2(72,83),Vector2(89,86),Vector2(155,57),Vector2(155,5),Vector2(122,-32),Vector2(143,-83),Vector2(152,-118)],
	[Vector2(72,83),Vector2(65,112),Vector2(59,134),Vector2(66,157),Vector2(76,157)],
	[Vector2(66,157),Vector2(45,180),Vector2(16,190),Vector2(-30,172),Vector2(-104,162),Vector2(-166,170),Vector2(-164,121),Vector2(-110,85)],
	[Vector2(-30,172),Vector2(-6,204),Vector2(15,220),Vector2(96,212),Vector2(163,188),Vector2(184,143),Vector2(191,75),Vector2(155,57)],
	[Vector2(45,12),Vector2(72,9),Vector2(129,6),Vector2(155,5),Vector2(203,-6),Vector2(190,-49),Vector2(152,-118)],
	[Vector2(-32,-4),Vector2(-40,10),Vector2(-86,2),Vector2(-155,0)],
	[Vector2(-32,-30),Vector2(-34,-43),Vector2(-70,-58),Vector2(-93,-90),Vector2(-108,-102),Vector2(-126,-137),Vector2(-149,-153),Vector2(-194,-180)],
	[Vector2(0,-54),Vector2(0,-76),Vector2(15,-108),Vector2(0,-135),Vector2(0,-156)],
	[Vector2(-108,-102),Vector2(-79,-117),Vector2(-32,-136),Vector2(0,-135),Vector2(58,-119),Vector2(115,-106),Vector2(152,-118)],
	[Vector2(29,-40),Vector2(62,-55),Vector2(112,-62),Vector2(143,-83)],
	[Vector2(-26,39),Vector2(-55,39),Vector2(-98,50),Vector2(-151,71)],
]
# Route the current roads around the new basin and behind the shipyard.
# Keep LEGACY_TRAILS unchanged for deterministic woodland placement.
const TRAILS=[
	[Vector2(0,58),Vector2(-25,69),Vector2(-70,73),Vector2(-88,87),Vector2(-110,85),Vector2(-125,84),Vector2(-151,71),Vector2(-155,40),Vector2(-155,0),Vector2(-153,-46),Vector2(-140,-75),Vector2(-108,-102)],
	[Vector2(0,57),Vector2(17,64),Vector2(24,63),Vector2(26,62),Vector2(50,70),Vector2(55,74),Vector2(63,71),Vector2(69,85),Vector2(72,83),Vector2(69,90),Vector2(72,91),Vector2(85,88),Vector2(89,86),Vector2(155,57),Vector2(155,5),Vector2(122,-32),Vector2(143,-83),Vector2(152,-118)],
	[Vector2(72,83),Vector2(67,95),Vector2(65,112),Vector2(59,134),Vector2(66,157),Vector2(76,157)],
	[Vector2(66,157),Vector2(45,180),Vector2(16,190),Vector2(-30,172),Vector2(-104,162),Vector2(-166,170),Vector2(-164,121),Vector2(-110,85)],
	[Vector2(-30,172),Vector2(-6,204),Vector2(15,220),Vector2(31,218),Vector2(50,219),Vector2(96,212),Vector2(163,188),Vector2(184,143),Vector2(191,75),Vector2(155,57)],
	[Vector2(45,12),Vector2(80,7),Vector2(89,14),Vector2(106,12),Vector2(129,6),Vector2(155,5),Vector2(203,-6),Vector2(190,-49),Vector2(152,-118)],
	[Vector2(-32,-4),Vector2(-37,3),Vector2(-40,10),Vector2(-52,14),Vector2(-60,14),Vector2(-61,13),Vector2(-80,7),Vector2(-88,13),Vector2(-94,13),Vector2(-98,11),Vector2(-98,1),Vector2(-105,0),Vector2(-155,0)],
	[Vector2(-32,-30),Vector2(-34,-43),Vector2(-49,-54),Vector2(-70,-58),Vector2(-93,-90),Vector2(-108,-102),Vector2(-115,-101),Vector2(-131,-109),Vector2(-129,-127),Vector2(-126,-137),Vector2(-149,-153),Vector2(-194,-180)],
	[Vector2(0,-54),Vector2(0,-76),Vector2(5,-87),Vector2(0,-115),Vector2(0,-135),Vector2(0,-156)],
	[Vector2(-108,-102),Vector2(-101,-101),Vector2(-84,-110),Vector2(-79,-117),Vector2(-32,-136),Vector2(0,-135),Vector2(58,-119),Vector2(115,-106),Vector2(122,-109),Vector2(145,-110),Vector2(152,-118)],
	[Vector2(29,-40),Vector2(47,-40),Vector2(54,-41),Vector2(62,-55),Vector2(112,-62),Vector2(143,-83)],
	[Vector2(-26,39),Vector2(-57,39),Vector2(-80,39),Vector2(-98,50),Vector2(-104,58),Vector2(-111,60),Vector2(-151,71)],
	[Vector2(-151,71),Vector2(-247,111),Vector2(-281,108),Vector2(-302,128),Vector2(-320,140),Vector2(-330,140),Vector2(-334,137),Vector2(-343,137),Vector2(-339,228),Vector2(-362,257),Vector2(-378,274),Vector2(-381,333),Vector2(-369,341),Vector2(-363,341),Vector2(-358,348)],
	[Vector2(-166,170),Vector2(-191,225),Vector2(-239,272),Vector2(-270,344),Vector2(-351,341),Vector2(-358,348)],
	[Vector2(-108,-102),Vector2(-115,-101),Vector2(-201,-121),Vector2(-307,-108),Vector2(-365,-44),Vector2(-365,58),Vector2(-370,139),Vector2(-363,140),Vector2(-356,140),Vector2(-352,137),Vector2(-343,137)],
	[Vector2(-194,-180),Vector2(-211,-268),Vector2(-269,-290),Vector2(-306,-320),Vector2(-315,-336),Vector2(-327,-317),Vector2(-372,-269),Vector2(-355,-201),Vector2(-307,-108)],
	[Vector2(-315,-336),Vector2(-305,-319),Vector2(-296,-316),Vector2(-287,-318),Vector2(-274,-340),Vector2(-242,-368),Vector2(-228,-389),Vector2(-115,-371),Vector2(-18,-347),Vector2(39,-377),Vector2(71,-376),Vector2(90,-373)],
	[Vector2(0,-156),Vector2(-4,-153),Vector2(-9,-153),Vector2(-14,-161),Vector2(-21,-188),Vector2(-21,-227),Vector2(-23,-231),Vector2(-4,-303),Vector2(39,-377)],
	[Vector2(90,-373),Vector2(95,-353),Vector2(106,-347),Vector2(182,-329),Vector2(227,-340),Vector2(320,-309),Vector2(355,-255),Vector2(359,-255),Vector2(367,-247)],
	[Vector2(152,-118),Vector2(161,-110),Vector2(164,-110),Vector2(177,-122),Vector2(185,-124),Vector2(212,-151),Vector2(239,-163),Vector2(284,-222),Vector2(326,-223),Vector2(360,-227),Vector2(367,-247)],
	[Vector2(367,-247),Vector2(349,-186),Vector2(385,-130),Vector2(365,-36),Vector2(365,57),Vector2(397,71),Vector2(402,85)],
	[Vector2(203,-6),Vector2(268,-45),Vector2(332,-34),Vector2(365,-36)],
	[Vector2(191,75),Vector2(217,107),Vector2(281,126),Vector2(365,57)],
	[Vector2(402,85),Vector2(383,138),Vector2(328,182),Vector2(330,226),Vector2(298,275),Vector2(305,311),Vector2(303,314),Vector2(301,325)],
	[Vector2(163,188),Vector2(169,191),Vector2(230,203),Vector2(238,207),Vector2(257,270),Vector2(289,313),Vector2(289,316),Vector2(301,325)],
	[Vector2(15,220),Vector2(12,284),Vector2(-29,321),Vector2(-20,345),Vector2(-21,355),Vector2(-25,358),Vector2(-42,358),Vector2(-44,359)],
	[Vector2(-358,348),Vector2(-358,360),Vector2(-350,366),Vector2(-267,372),Vector2(-259,376),Vector2(-172,381),Vector2(-146,357),Vector2(-44,359),Vector2(-27,358),Vector2(18,363),Vector2(35,377),Vector2(71,387),Vector2(180,349),Vector2(230,366),Vector2(284,346),Vector2(298,345),Vector2(300,334),Vector2(301,325)]
]

func _height_raw(x:float,z:float) -> float:
	var edge:=maxf(absf(x),absf(z))
	if edge<=64 or absf(z-22.)<=11.:return 0.
	if edge>=553.:
		var elevation:=Routes.height(x,z,edge)
		if x>770. and absf(z-685.)<100.:
			var r:=Vector2((x-853.)/43.,(z-685.)/56.).length()
			if r<1.01:return -2.+7.*smoothstep(.77,1.005,r)
			if r<1.58:return lerpf(5.,elevation,smoothstep(1.13,1.58,r))
		return elevation
	var p:=Vector2(x,z)
	var shore_r:=((p-LAKE)/SHORE).length()
	if shore_r<1.02:
		return -3.1+5.9*smoothstep(.78,.993,shore_r)
	var n:=sin(.051*x+.01*z)*.53+sin(.019*x-.053*z)*.25+cos(.071*x+.047*z)*.22
	var h:=6.3+6.6*n+3.03*cos(z*.043)+1.2*sin(x*.102-z*.113)+.7*cos(z*.182+x*.02)
	var ridge:=clampf(1.-absf(sin(.012*x+.001*z+1.6)+.28*sin(.031*z)),0.,1.)
	h+=30.*ridge*ridge*smoothstep(56.,184.,edge)
	h+=smoothstep(169.,276.,edge)*(17.+11.*sin(.057*x+.031*z)+16.*cos(.062*z))
	h+=55.*(1.-smoothstep(0.,74.,p.distance_to(Vector2(51,-206))))
	h+=43.*(1.-smoothstep(0.,66.,p.distance_to(Vector2(-206,-121))))
	h+=35.*(1.-smoothstep(0.,65.,p.distance_to(Vector2(217,202))))
	h*=smoothstep(64.,113.,edge)*smoothstep(11.,54.,absf(z-22.))
	if edge>256.:
		var outer:=smoothstep(256.,321.,edge)
		var conifers:=1.-smoothstep(-339.,-21.,z)
		var rolls:=12.5+conifers*13.+n*9.+cos(z*.045)*6.+7.*sin(x*.012-z*.067)
		rolls+=29.*ridge*ridge+6.*sin(x*.031+z*.029)
		if z< -270.:
			rolls+=48.*smoothstep(270.,476.,-z)*(.51+.49*sin(x*.057+z*.024))
			rolls+=46.*(1.-smoothstep(8.,74.,p.distance_to(Vector2(43,-428))))
		if x>212 and z>30:rolls*=.53
		rolls+=smoothstep(428.,505.,edge)*(1.-smoothstep(505.,553.,edge))*(7.+4.*n)
		h=lerpf(h,rolls*smoothstep(11.,62.,absf(z-22.)),outer)
	for plateau:Vector4 in PLATEAUS:
		var ds:=p.distance_squared_to(Vector2(plateau.x,plateau.y))
		var radius:=plateau.z
		if ds<(radius+26.)*(radius+26.):
			h=lerpf(plateau.w,h,smoothstep(radius,radius+26.,sqrt(ds)))
	if x>=270 and z>=34:
		for bay:Vector4 in BAYS:
			var r:=((p-Vector2(bay.x,bay.y))/Vector2(bay.z,bay.w)).length()
			if r<1.01:return -2.+7.*smoothstep(.77,1.005,r)
			if r<1.71:h=lerpf(5.,h,smoothstep(1.17,1.71,r))
	if shore_r<1.68:
		h=lerpf(2.8,h,smoothstep(1.29,1.68,shore_r))
	if edge>440.:
		var join_at:=440.+93.*smoothstep(432.,466.,x)*(1.-smoothstep(56.,95.,absf(z-115.)))
		if edge>join_at:h=lerpf(h,Routes.height(x,z,edge),smoothstep(join_at,553.,edge))
	elif edge<124.:
		# Flatten just the new city blocks. The academy and the old mill
		# retain their original elevations.
		var quay:=maxf(absf(x)-99.,absf(z+3.)-33.)
		var gate:=maxf(absf(x)-31.,absf(z+56.)-24.)
		var farm:=maxf(absf(x+66.)-23.,absf(z-45.)-17.)
		h*=smoothstep(0.,14.,minf(quay,minf(gate,farm)))
	return h

func _bake_heightfield() -> void:
	_heights.resize(SIDE*SIDE)
	_roads.resize(SIDE*SIDE)
	var network:=LEGACY_TRAILS+TRAILS+Routes.TRAILS+Routes.WINDPASS_VERGES
	for ix in network.size():
		if ix==LEGACY_TRAILS.size():
			_old_roads=_roads.duplicate()
			_roads.fill(0.)
		var trail:Array=network[ix]
		for j in range(1,trail.size()):
			var a:Vector2=trail[j-1]
			var b:Vector2=trail[j]
			var f:=(a-b).length_squared()
			for i in range(floori(minf(a.x,b.x)/2.)-2,ceili(maxf(a.x,b.x)/2.)+3):
				for k in range(floori(minf(a.y,b.y)/2.)-2,ceili(maxf(a.y,b.y)/2.)+3):
					var p:=Vector2(2*i,2*k)
					var proj:=clampf((p-a).dot(b-a)/f,0.,1.)
					var d:=p.distance_to(a.lerp(b,proj))
					var index:=(k+MID)*SIDE+i+MID
					_roads[index]=maxf(_roads[index],1.-smoothstep(1.05,3.55,d))
	for j in SIDE:
		for i in SIDE:
			_heights[j*SIDE+i]=_height_raw(i*2.-HALF,j*2.-HALF)
	# North and south aprons share the same datum as the old crane quay.
	for j in range(MID-12,MID+36):
		for i in range(MID-82,MID-42):
			var x:=i*2-HALF
			var z:=j*2-HALF
			var edge:=maxi(maxi(-150-x,x+98),maxi(-12-z,z-58))
			_heights[j*SIDE+i]*=smoothstep(0.,11.,edge)


func height_at(p:Vector2) -> float:
	if absf(p.x)<=64 and absf(p.y)<=64:return 0.
	if p.x>=65. and p.x<=81. and absf(p.y-157.)<=2.51:return 2.8
	if _heights.is_empty():return _height_raw(p.x,p.y)
	var x:=clampf(p.x*.5+MID,0.,EDGE)
	var z:=clampf(p.y*.5+MID,0.,EDGE)
	var index:=int(z)*SIDE+int(x)
	x-=floorf(x)
	z-=floorf(z)
	if x+z<=1.:
		return _heights[index]*(1.-x-z)+_heights[index+1]*x+_heights[index+SIDE]*z
	return _heights[index+SIDE+1]*(x+z-1.)+_heights[index+1]*(1.-z)+_heights[index+SIDE]*(1.-x)

func _palette(x:float,z:float,h:float,road:float) -> Color:
	var edge:=maxf(absf(x),absf(z))
	if edge>=553.:return _tone(Routes.color(x,z,h,road),.043)
	var green:=.48+.165*sin(x*.12+z*.08)+.11*sin(z*.138+x*.17)+.14*sin(z*.05+x*.032)
	var c:=Color("528948").lerp(Color("accc53"),green)
	if x< -60:
		if z<0:c=c.lerp(Color("386f5f"),smoothstep(64.,135.,-x)*.74)
		else:c=c.lerp(Color("c8bf57"),smoothstep(68.,144.,-x)*.66)
	elif x>58:c=c.lerp(Color("92883d"),smoothstep(65.,160.,x)*.35)
	if h>16:c=c.lerp(Color("767784"),smoothstep(16.,33.,h))
	if h>32:c=c.lerp(Color("e5eef5"),smoothstep(32.,43.,h+sin(x*.6)*1.6))
	if absf(x-112.)<56 and absf(z-157.)<39:
		var d:=((Vector2(x,z)-LAKE)/SHORE).length()
		if d<1.18:c=c.lerp(Color("deb582"),1.-smoothstep(1.,1.17,d))
	if x< -283. and z>240. and h<24.:
		c=c.lerp(Color("b09270"),smoothstep(240.,379.,z)*.59)
	if z>271 and h<20.:
		c=c.lerp(Color("71a75a"),smoothstep(271.,375.,z)*.62)
	if x>270 and z>34:
		for bay:Vector4 in BAYS:
			var r:=((Vector2(x,z)-Vector2(bay.x,bay.y))/Vector2(bay.z,bay.w)).length()
			if r<1.27:c=c.lerp(Color("ebca8b"),1.-smoothstep(1.,1.27,r))
	if maxf(absf(x),absf(z))>30:c=c.lerp(Color("d9b477"),road)
	if edge>465.:c=c.lerp(Routes.color(x,z,h,road),smoothstep(465.,553.,edge))
	return _tone(c,.052)

func _terrain() -> void:
	_space()
	var shades:=PackedColorArray()
	shades.resize(SIDE*SIDE)
	for j in SIDE:
		for i in SIDE:
			var idx:=j*SIDE+i
			shades[idx]=_palette(i*2.-HALF,j*2.-HALF,_heights[idx],_roads[idx])
	# Use an indexed 33 x 33 lattice per sector. Neighbouring sectors
	# use identical heights, tangent estimates and colours at the seam.
	var field_normals:=PackedVector3Array()
	field_normals.resize(SIDE*SIDE)
	for j in SIDE:
		for i in SIDE:
			var index:=j*SIDE+i
			var w:=_heights[index-1] if i>0 else _heights[index]
			var e:=_heights[index+1] if i<CELLS else _heights[index]
			var n:=_heights[index-SIDE] if j>0 else _heights[index]
			var s:=_heights[index+SIDE] if j<CELLS else _heights[index]
			field_normals[index]=Vector3(w-e,4,n-s).normalized()
	for tz in SECTORS:
		var indices:=PackedInt32Array()
		for j in 32:
			var z:=(32*tz+j)*2-HALF
			if z>=18 and z<26:continue
			for i in 32:
				var k:=j*33+i
				indices.append(k)
				indices.append(k+1)
				indices.append(k+33)
				indices.append(k+34)
				indices.append(k+33)
				indices.append(k+1)
		for tx in SECTORS:
			var tile:=PackedVector3Array()
			var ns:=PackedVector3Array()
			var cs:=PackedColorArray()
			for j in range(32*tz,32*tz+33):
				for i in range(32*tx,32*tx+33):
					var idx:=j*SIDE+i
					tile.append(Vector3(i*2.-HALF,_heights[idx]-.014,j*2.-HALF))
					ns.append(field_normals[idx])
					cs.append(shades[idx])
			var surface:=[]
			surface.resize(Mesh.ARRAY_MAX)
			surface[Mesh.ARRAY_VERTEX]=tile
			surface[Mesh.ARRAY_NORMAL]=ns
			surface[Mesh.ARRAY_COLOR]=cs
			surface[Mesh.ARRAY_INDEX]=indices
			if tz==MID/32 and tx in [(MID-73)/32,(MID-50)/32]:
				var cut:=PackedInt32Array()
				for t in range(0,indices.size(),6):
					var corner:=tile[indices[t]]
					if corner.x>=-146 and corner.x< -100 and corner.z>=4 and corner.z<44:continue
					for q in 6:cut.append(indices[t+q])
				surface[Mesh.ARRAY_INDEX]=cut
			var mesh:=ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surface)
			mesh.surface_set_material(0,material)
			var instance:=MeshInstance3D.new()
			instance.mesh=mesh
			instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			instance.name="Land_%d_%d"%[tx,tz]
			add_child(instance)
	# The visual apron is outside the playable border.
	for side:int in [-1,1]:
		for i in range(-HALF,HALF,2):
			var x0:=Vector3(i,height_at(Vector2(i,HALF*side))-.014,HALF*side)
			var x1:=Vector3(i+2,height_at(Vector2(i+2,HALF*side))-.014,HALF*side)
			var z0:=Vector3(HALF*side,height_at(Vector2(HALF*side,i))-.014,i)
			var z1:=Vector3(HALF*side,height_at(Vector2(HALF*side,i+2))-.014,i+2)
			var u:=x0*Vector3(1.45,.31,1.45)
			var v:=x1*Vector3(1.45,.31,1.45)
			var w:=z0*Vector3(1.45,.31,1.45)
			var t:=z1*Vector3(1.45,.31,1.45)
			if side>0:
				_quad(x0,u,v,x1,Color("748577"))
				_quad(z0,z1,t,w,Color("738572"))
			else:
				_quad(x1,v,u,x0,Color("748577"))
				_quad(z1,z0,w,t,Color("738572"))
	_done("Gebirgsrand",false)

func _water_plane(p:Vector3,w:int,d:int,river:bool,shore:Vector2=SHORE) -> void:
	_space()
	for j in range(-d,d,2):
		for i in range(-w,w,2):
			if river and w>100 and i>=-146 and i< -100:continue
			_face(p+Vector3(i+1,0,j+1),Z,X,Color.WHITE)
	_done("Fluss" if river else "See",false)
	var water:=ShaderMaterial.new()
	water.shader=WaterShader
	water.set_shader_parameter("lake",Vector2(p.x,p.z))
	water.set_shader_parameter("shore",shore)
	water.set_shader_parameter("running",1. if river else 0.)
	var plane:MeshInstance3D=get_child(-1)
	plane.material_override=water

func _water_and_banks() -> void:
	_water_plane(Vector3(0,-.8,22),HALF+2,5,true)
	_water_plane(Vector3(-123,-.8,24),23,20,true)
	_water_plane(Vector3(112,2.25,157),44,33,false)
	for bay:Vector4 in BAYS:
		_water_plane(Vector3(bay.x,4.52,bay.y),int(bay.z+2),int(bay.w+2),false,Vector2(bay.z,bay.w))
		for row in range(-int(bay.w),int(bay.w)):
			var half_width:=bay.z*sqrt(maxf(0.,1.-pow((row+.5)/bay.w,2.)))
			_block(bay.x,bay.y+row+.5,half_width*2.,1.01)
	for bank:int in [18,26]:
		for i in range(-HALF,HALF,2):
			var keep:=verts.size()
			_b(i,-.84,bank+(-.34 if bank==18 else .34),2.02,1.63,.66,_tone(Color("817361"),.16))
			var clear:=absi(i)<6
			for dx:int in BRIDGES:
				if absi(i-dx)<6:clear=true;break
			if clear:continue
			_blob(Vector3(i,-.72,bank),Vector3(_r(.7,1.5),_r(.5,.91),.95),_tone(Color("838276")),5)
			if i> -146 and i< -100:
				# Consume the original bank RNG. No changes to the rest of the island.
				verts.resize(keep)
				normals.resize(keep)
				colors.resize(keep)
			if i%64==0:_done("Ufer",false)
	_done("Ufer",false)
	for xx in BRIDGES:
		_space(xx,22)
		for j in 19:
			_b(0,-.106,(j-9)*.51,7.86,.224,.49,_tone(BOARD,.18))
		for s:int in [-1,1]:
			_block(s*3.79,0,.33,9.74)
			_b(s*3.79,.94,0,.2,.17,9.76,OAK)
			_b(s*3.79,-.29,0,.37,.31,9.84,BEAM)
			for j in [-4.6,-2.3,0.,2.3,4.6]:
				_b(s*3.79,-.38,j,.31,3.15,.31,BEAM)
				_b(s*3.79,1.17,j,.37,.13,.37,BRASS)
				if absf(j)>4:
					_lantern(Vector3(s*3.79,1.57,j))
				if j<4:
					_beam(Vector3(s*3.79,0,j),Vector3(s*3.79,.94,j+2.3),.12,OAK)
		_done("Fichtensteg")
	# The jetty cuts a gap out of lake collision; collision is present before
	# any nearby grass or tree batches have streamed in.
	for row in range(-31,31):
		var h:=42.*sqrt(maxf(0.,1.-pow((row+.5)/31.,2.)))
		var left:=112.-h
		if row>=-3 and row<3:left=81.
		_block((left+112.+h)*.5,157.5+row,112.+h-left,1.012)
	_space(73,157,0,2.8)
	for i in 30:
		_b(-7.48+i*.525,-.118,0,.511,.24,5.04,_tone(BOARD,.12))
	for j in [-2.32,2.32]:
		_b(0,-.32,j,15.92,.31,.29,OAK)
		for i in [-6,-2,2,6]:
			_b(i,-.77,j,.285,2.85,.29,BEAM)
			_b(i,.65,j,.355,.13,.36,BRASS)
			if i in [-6,6]:_lantern(Vector3(i,.99,j))
	_done("Anlegestelle")
	# Open little skiff, benches and a pair of oars. Local coordinates let
	# the whole boat gently move on the surface.
	for i in 10:
		var z:=i*.59-2.65
		var w:=maxf(.62,2.46-z*z*.229)
		_b(0,.15,z,w,.23,.615,_tone(OAK))
		for s:int in [-1,1]:
			_b(s*w*.5,.405,z,.206,.49,.61,OAK)
			_b(s*w*.5,.67,z,.24,.1,.61,CHALK)
		if i in [3,6]:_b(0,.51,z,w,.14,.41,BOARD)
	for s:int in [-1,1]:
		_beam(Vector3(.5*s,.86,-.8),Vector3(1.55*s,.2,2.),.087,BOARD)
		_box(Vector3(1.51*s,.245,1.93),Vector3(.32,.08,.84),BOARD,Basis(Y,s*.3))
	_done("Ruderboot")
	_boat=get_child(-1)
	_boat.position=Vector3(82.65,2.27,157.)

## Two vegetation representations per sector. Trunks and obstruction rectangles
## are fixed at world generation. Workers only place detail instances. A worker
## never reads a live node, and the main thread commits one result per frame.
const CLEARINGS=[Vector2(-760,-674),Vector2(18,-844),Vector2(747,-719),Vector2(828,-147),Vector2(788,676),Vector2(56,840),Vector2(-729,734),Vector2(-821,148)]
const WAYPOINTS=[Vector2(30,126),Vector2(-122,-22),Vector2(-122,158),Vector2(16,218),Vector2(-190,66),Vector2(196,68),Vector2(162,158),Vector2(-210,-20),Vector2(50,-212),Vector2(220,-102),Vector2(-216,-116),Vector2(-198,-194)]
func _in_bay(p:Vector2,radius:float,index:int=0) -> bool:
	var bay:Vector4=BAYS[index]
	return ((p-Vector2(bay.x,bay.y))/Vector2(bay.z,bay.w)).length_squared()<radius*radius

func _forest() -> void:
	rng.seed=87341051
	var legacy_state:=rng.state
	for zcell in range(-SECTORS,SECTORS):
		for xcell in range(-SECTORS,SECTORS):
			var legacy:=zcell>=-8 and zcell<8 and xcell>=-8 and xcell<8
			if legacy:rng.state=legacy_state
			else:rng.seed=820334+29*zcell+1207*xcell
			var cell:=Vector2i(xcell,zcell)
			var records := []
			var remote:=absi(xcell)>=17 or absi(zcell)>=17 or xcell==16 or zcell==16
			for j in 5:
				for i in 5:
					if remote and (j+i)%2==1:continue
					var x:=xcell*32.+(i+.5)*6.4+_r(-1.93,1.93)
					var z:=zcell*32.+(j+.5)*6.4+_r(-1.93,1.93)
					if absf(x)<65 and absf(z)<65:continue
					if absf(z-22)<6:continue
					var p:=Vector2(x,z)
					if ((p-LAKE)/SHORE).length()<1.15:continue
					if x>265 and z>34 and (_in_bay(p,1.15) or _in_bay(p,1.15,1) or _in_bay(p,1.15,2)):continue
					var shade:=.266+.22*sin(.065*x-.021*z)+.187*cos(.092*z-.027*x)
					if rng.randf()>shade:continue
					var idx:=(roundi(.5*z)+MID)*SIDE+roundi(.5*x)+MID
					if _old_roads[idx]>.05:continue
					var kept:=true
					for q:Vector4 in PLATEAUS:
						if p.distance_to(Vector2(q.x,q.y))<q.z+3.:
							kept=false
							break
					if not kept:continue
					var ground:=height_at(p)
					if ground>37 and rng.randf()<.82:continue
					var kind:=0
					if ground>28:kind=3
					elif rng.randf()>.45:kind=2 if z>87 and x<0. else 1
					var h:=_r(5.4,11.8) if kind==0 or kind==3 else _r(4.6,8.83)
					var scaled:=h/8.
					var angle:=_r(-PI,PI)
					# Preserve old tree placement for imported saves. A trail built
					# over a legacy tree removes that tree only.
					var remove:=_roads[idx]>.05
					if (absf(z+3.)<33. and absf(x)<99.) or (absf(x)<32. and z> -82. and z<0.) or (x>=-89. and x< -40. and z>26. and z<63.):remove=true
					if x> -152. and x< -97. and z> -13. and z<59.:remove=true
					if not legacy and (absf(x)>500. or absf(z)>500.):
						if x>545. and z>361. and rng.randf()<.92:remove=true
						if x< -545. and z>350.:kind=2
						for q:Vector2 in CLEARINGS:
							if q.distance_squared_to(p)<35.*35.:remove=true;break
					if legacy:
						for destination:Vector2 in WAYPOINTS:
							if p.distance_squared_to(destination)<23.:remove=true;break
					if remove:
						if kind==1 or kind==2:
							for discard in 25:rng.randf()
						continue
					var xf:=Transform3D(Basis(Y,angle).scaled(Vector3.ONE*scaled),Vector3(x,ground,z))
					records.append([kind,xf])
					_space(x,z,angle,ground)
					_block(0,0,.108*h,.108*h)
					# The old distant deciduous crown advanced the RNG 25 times.
					if kind==1 or kind==2:
						for discard in 25:rng.randf()
			if legacy:legacy_state=rng.state
			if not records.is_empty():
				var distant:=_horizon.cluster(records)
				add_child(distant)
				_lod[cell]=distant
				_tree_cells[cell]=records
	_space()

func _store_prototype(mat:Material) -> void:
	_done("Vorlage",false)
	var holder:MeshInstance3D=get_child(-1)
	var mesh:=holder.mesh
	mesh.surface_set_material(0,mat)
	_prototypes.append(mesh)
	holder.free()

func _prototype_meshes() -> void:
	_tree_template=true
	for i in 4:
		_space()
		_tube(-.57*Y,Y*4.85,.49,.21,Color("664131"),7)
		if i==0 or i==3:
			for j in 4:
				var p:=Y*(1.71+1.23*j)
				var col:=Color("2b6149").lightened(.061*j)
				if i==3:col=Color("24706a").lightened(.055*j)
				var radius:=2.17-j*.392
				_tube(p,p+Y*(3.46-.18*j),radius,.08,col,9)
				if i==3:_tube(p+Y*.44,p+Y*(3.42-.16*j),radius*.91,.06,Color("d4e4ee"),9)
		else:
			var leaf:=Color("4b8d35") if i==1 else Color("be5721")
			for j in 6:
				var u:=Vector3(sin(TAU*j/6),0,cos(TAU*j/6))
				var top:=u*_r(1.42,2.1)+Y*_r(4.44,5.25)
				_tube(Y*2.85,top,.26,.127,OAK,5)
				_blob(top,Vector3(1.76,1.68,1.61),_tone(leaf,.18),6)
				_blob(top+Y*.74+u*.36,Vector3(1.12,1.,1.24),_tone(leaf.lightened(.11),.09),5)
			_blob(Y*6.41,Vector3(2.6,2.,2.77),leaf.lightened(.14),7)
		_store_prototype(wind)
	_tree_template=false
	_space()
	for i in 2:
		for j in 7:
			var p:=Vector3(_r(-.76,.76),-.024,_r(-.54,.54))
			_tuft(p,_r(.19,.57),_tone(Color("498831"),.23),i==1 and j%2==0)
		_store_prototype(grass)
	for i in 4:
		_blob(Vector3(_r(-.47,.47),.215,_r(-.47,.47)),Vector3(.563,.413,.48),_tone(Color("508635"),.15),5)
	_store_prototype(wind)

# The optional profile reuses all transforms. Switching quality never
# restarts a worker or touches persistent landscape and collision data.
func set_canopy(grove:Node3D,meshes:Array,materials:Array) -> void:
	_enhanced=meshes
	_canopy_materials=materials
	grove.visibility_changed.connect(_toggle_forest.bind(grove))
	visibility_changed.connect(_toggle_forest.bind(grove))
	_toggle_forest(grove)

func _toggle_forest(grove:Node3D) -> void:
	if not grove.is_inside_tree() or not is_visible_in_tree() or _forest_active==grove.visible:return
	_forest_active=grove.visible
	_weather=Vector2(-1.,-1.)
	if not _forest_active:forest_weather(0.,0.)
	for group in _loaded.values():
		for node in group.get_children():_style_batch(node)

func _style_batch(node:MultiMeshInstance3D) -> void:
	var kind:int=node.get_meta(&"forest_kind")
	if kind>=_prototypes.size():
		node.visible=_forest_active
		if not _forest_active:return
	node.multimesh.mesh=_enhanced[kind] if _forest_active else _prototypes[kind]
	if kind>=4:
		node.visibility_range_end=48. if _forest_active else 66.
		node.visibility_range_end_margin=6.

func forest_weather(snow:float,wet:float) -> void:
	if _weather==Vector2(snow,wet):return
	_weather=Vector2(snow,wet)
	_horizon.mat.set_shader_parameter("winter",snow)
	for m:ShaderMaterial in _canopy_materials:
		m.set_shader_parameter("winter",snow)
		m.set_shader_parameter("wet",wet)

func _cell_center(cell:Vector2i) -> Vector2:
	return Vector2(cell)*32.+Vector2(16,16)

func stream(p:Vector2) -> void:
	if not _terrain_locked or not p.is_finite():return
	if _focus.is_finite() and _focus.distance_squared_to(p)<9.:return
	_focus=p
	for c:Vector2i in _loaded.keys():
		if _cell_center(c).distance_squared_to(p)>111.*111.:
			if _lod.has(c):_lod[c].visible=true
			_loaded[c].queue_free()
			_loaded.erase(c)
	_pending.clear()
	var center:=Vector2i((p/32.).floor())
	for z in range(maxi(-SECTORS,center.y-3),mini(SECTORS,center.y+4)):
		for x in range(maxi(-SECTORS,center.x-3),mini(SECTORS,center.x+4)):
			var cell:=Vector2i(x,z)
			if _loaded.has(cell) or _jobs.has(cell):continue
			if _cell_center(cell).distance_squared_to(p)<84.*84.:
				_pending.append(cell)
	_pending.sort_custom(func(a:Vector2i,b:Vector2i):return _cell_center(a).distance_squared_to(p)<_cell_center(b).distance_squared_to(p))

func _commit_job(job:StreamJob) -> void:
	if _loaded.has(job.cell) or _cell_center(job.cell).distance_squared_to(_focus)>111.*111.:return
	var group:=Node3D.new()
	group.name="Nahbereich"
	for i in job.batches.size():
		var batch:Array=job.batches[i]
		if batch.is_empty():continue
		var m:=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.instance_count=batch.size()
		for j in batch.size():m.set_instance_transform(j,batch[j])
		var node:=MultiMeshInstance3D.new()
		node.multimesh=m
		node.set_meta(&"forest_kind",i)
		_style_batch(node)
		if i>=4:
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		group.add_child(node)
	add_child(group)
	_loaded[job.cell]=group
	if _lod.has(job.cell):_lod[job.cell].visible=false

func _process(delta:float) -> void:
	if not is_visible_in_tree():return
	_clock+=delta
	works.animate(_clock)
	if _lantern_room:_lantern_room.rotation.y=_clock*.54
	for i in _arms.size():_arms[i].rotation.z=sin(_clock*1.35-i*.72)*.44
	if _mill:_mill.rotation.z=fposmod(_clock*.49+.5,TAU)
	if _boat:
		_boat.position.y=2.27+.063*sin(_clock*1.6)
		_boat.rotation.z=.038*sin(_clock*1.17)
		_boat.rotation.x=.021*sin(_clock*2.04)
	for cell:Vector2i in _jobs.keys():
		var job:StreamJob=_jobs[cell]
		if WorkerThreadPool.is_task_completed(job.task):
			WorkerThreadPool.wait_for_task_completion(job.task)
			_jobs.erase(cell)
			_commit_job(job)
			break
	while _jobs.size()<2 and not _pending.is_empty():
		var cell:Vector2i=_pending.pop_front()
		if _jobs.has(cell) or _loaded.has(cell):continue
		var job:=StreamJob.new()
		job.cell=cell
		job.elevation=_heights
		job.paths=_roads
		job.forest=_tree_cells.get(cell,[])
		job.task=WorkerThreadPool.add_task(job.bake,false,"Heimweg terrain details")
		_jobs[cell]=job

func _exit_tree() -> void:
	for job:StreamJob in _jobs.values():
		WorkerThreadPool.wait_for_task_completion(job.task)
	_jobs.clear()

func _settle(x:float,z:float) -> void:
	_setting=true
	_settlement_origin=Vector2(x,z)
	_surface_base=height_at(_settlement_origin)
	_space()

func _leave() -> void:
	_setting=false
	_space()

func _ring(p:Vector3,u:Vector3,v:Vector3,r:float,c:Color,segments:int=32) -> void:
	var a:=p+u
	for j in range(1,segments+1):
		var angle:=j*TAU/segments
		var b:=p+u*cos(angle)+v*sin(angle)
		_beam(a,b,r,c)
		a=b

func _academy() -> void:
	var azure:=Color("2773ad")
	_settle(-108,-111)
	_house(0,-1,16,12,3,azure)
	for s:int in [-1,1]:
		_tower(s*9.7,1.,13.,4.7,azure)
		_house(s*14.8,-4,8.,9.,2,Color("328495"))
		_b(4.5*s,1.3,6,.86,2.6,.86,STONE)
		for y0:float in [.19,2.6]:
			_b(4.5*s,y0,6,1.25,.32,1.25,CHALK)
		_crystal(Vector3(4.5*s,2.75,6),1.25,Color("22b8d5"))
		_banner(Vector3(2.*s,8.85,5.58),1.14,4.4,azure)
		_block(4.5*s,6,1.18,1.18)
		for y0:float in [3.05,9.43]:
			_b(4.1*s,y0,5.22,8.45,.14,.12,GOLD)
	var p:=Vector3(0,11.63,5.85)
	_tube(p-Z*.68,p,1.64,1.64,SLATE,16)
	_ring(p,X*1.6,Y*1.6,.14,GOLD)
	for i in 8:
		var axis:=Basis(Z,i*TAU/8.)
		_box(p+Z*.13+axis*Y*.71,Vector3(.34,.34,.078),CHALK if i%2 else GOLD,axis*Basis(Z,PI*.25))
		_beam(p+Z*.12,p+axis*Y*(1.4 if i%2==0 else .92)+Z*.12,.08,GOLD)
	_blob(p+Z*.23,Vector3(.43,.43,.25),Color("6fe2fa"))
	_done("Sternenschule")
	_leave()

func _dungeon() -> void:
	_settle(0,-159)
	var basalt:=Color("413950")
	var amethyst:=Color("ab5de8")
	_block(0,-.8,9.6,3.1)
	for s:int in [-1,1]:
		for i in 12:
			var x:=s*_r(1.6,9.7)
			var z:=_r(-6.1,-1.7)
			var h:=_r(3.,7.)+(10.-absf(x))*.56
			_blob(Vector3(x,h*.29,z),Vector3(_r(1.7,3.4),h*.67,_r(1.5,2.8)),_tone(basalt,.22),8)
		for x:float in [3.9,7.]:
			var h:=10. if x<5 else 6.
			var p:=Vector3(s*x,0,1.5 if x>5. else .66)
			_tube(p,p+Y*h,1.25,.6,basalt,6)
			for k:float in [.08,.66,.82,.97]:
				_tube(p+Y*k*h,p+Y*(k*h+.25),1.5-.59*k,1.5-.59*k,BRASS,6)
			_crystal(p+Y*h,1.69,amethyst)
			_block(p.x,p.z,2.4,2.4)
			for i in 3:
				_crystal(p+Vector3(_r(-.6,.6),0.,_r(.92,1.42)),_r(.71,1.8),amethyst)
		_block(6.6*s,-3.6,6.8,6.9)
	_block(0,-4.8,10.,6.)
	var center:=Vector3(0,3.85,1.02)
	for i in 22:
		var a:=TAU*i/22.
		var dir:=X*cos(a)+Y*sin(a)
		var rot:=Basis(Z,atan2(sin(a)*2.9,cos(a)*4.26))
		var p:=center+dir*Vector3(2.95,4.31,1.)
		_box(p-Z*.28,Vector3(1.15,1.23,1.18),_tone(Color("695972"),.12),rot)
		_box(p+Z*.33,Vector3(.48,.48,.12),GOLD,rot*Basis(Z,PI*.25))
		_box(p+Z*.4,Vector3(.28,.28,.1),amethyst,rot*Basis(Z,PI*.25))
	_ring(center+Z*.33,X*2.52,Y*3.86,.13,GOLD)
	_crystal(Vector3(0,8.42,1.32),1.75,amethyst)
	_done("Schattenklamm")
	for i in 56:
		var a:=TAU*i/56.
		var b:=a+TAU/56.
		_tri(center,center+X*2.56*cos(a)+Y*3.95*sin(a),center+X*2.56*cos(b)+Y*3.95*sin(b),INK)
	_done("Riss",false)
	var veil:=ShaderMaterial.new()
	veil.shader=preload("res://land_gateway.gdshader")
	veil.set_shader_parameter("center",origin+center)
	get_child(-1).material_override=veil
	_leave()

func _orrery() -> void:
	_settle(152,-118)
	var copper:=Color("55aaa4")
	for i in range(-5,6):
		var ang:=.39*i
		var p:=Vector3(sin(ang),0,-cos(ang))*11.
		var h:=_r(2.,6.) if abs(i)>1 else 8.6
		_block(p.x,p.z,2.,2.)
		_tube(p,p+Y*h,.85,.67,_tone(STONE),10)
		for k in [0.,h-.7]:
			_tube(p+Y*k,p+Y*(k+.64),1.16,1.16,CHALK,10)
			_tube(p+Y*(k+.27),p+Y*(k+.39),1.18,1.18,copper,10)
		if abs(i)<=1:
			_box(p+Y*8.98,Vector3(4.47,.73,1.82),STONE,Basis(Y,-ang))
			_crystal(p+Y*9.3,.99,Color("6de8cf"))
	var c:=Vector3(0,7.,-4.9)
	_tube(c-Y*7,c-Y*6.3,2.66,2.,SLATE)
	_tube(c-Y*6.3,c-Y*4.42,1.8,.58,copper)
	_block(0,-4.9,4.7,4.7)
	for i in 4:
		var axis:=Basis(Z,.84*i)*Basis(X,.24+i*.39)
		_ring(c,axis.x*(4.4-.34*i),axis.y*(4.4-.34*i),.161,copper if i%2 else GOLD,40)
		_blob(c+axis.x*(4.4-.34*i),Vector3.ONE*.4,CHALK)
	_tube(c+Vector3(-1,-5,0),c+Vector3(1.,5.,0),.14,.11,GOLD,8)
	_blob(c,Vector3.ONE*1.27,GOLD,12)
	_ring(c,X*1.62,Y*1.62,.078,CHALK)
	for i in 14:
		var r:=Basis(Z,i*TAU/14.)
		_tube(c+r.y*1.4,c+r.y*2.51,.19,.015,CHALK if i%2 else GOLD,4)
	_done("Sternwarte")
	_leave()

func _outposts() -> void:
	_academy()
	_dungeon()
	_orrery()
	_millfield()
	_goblins()
	_mentor_tree()
	_story_props()
	_reedbeds()

func _millfield() -> void:
	_settle(-110,78)
	_tube(-Y*.24,Y*9.36,3.54,2.38,CHALK,16)
	_block(0,0,6.64,6.64)
	for band in [[0.,.85,3.65,STONE],[2.99,3.29,3.33,OAK],[5.3,5.67,3.03,BOARD],[9.1,9.52,2.79,BEAM]]:
		_tube(Y*band[0],Y*band[1],band[2],band[2],band[3],16)
	_tube(Y*9.41,Y*13.4,3.29,.17,TILE,12)
	_tube(Y*11.01,Y*13.6,2.24,.15,Color("d6542a"),12)
	_tube(Y*13.32,Y*14.23,.145,.12,BRASS)
	_blob(Y*13.82,Vector3.ONE*.32,GOLD)
	for i in 12:
		var dir:=Basis(Y,TAU*i/12.)*Z
		_beam(dir*2.39+Y*9.26,dir*3.48,.152,BEAM)
		if i%2==1:
			_box(dir*2.75+Y*6.86,Vector3(.93,1.52,.23),SLATE,Basis(Y,TAU*i/12.))
			_box(dir*2.86+Y*6.86,Vector3(.094,1.59,.07),BOARD,Basis(Y,TAU*i/12.))
			_box(dir*2.91+Y*6.86,Vector3(.95,.12,.08),BOARD,Basis(Y,TAU*i/12.))
	_b(0,1.3,3.36,1.94,2.61,.43,BEAM)
	_b(0,1.2,3.57,1.69,2.39,.11,OAK)
	_b(.47,1.2,3.71,.19,.19,.21,GOLD)
	for s:int in [-1,1]:
		_lantern(Vector3(1.47*s,2.39,3.14))
	_tube(Vector3(0,7.85,2.31),Vector3(0,7.85,4.27),.58,.44,BEAM,10)
	for s:int in [-1,1]:
		for i in 5:
			var p:=Vector3(s*_r(6.7,11.3),0,_r(-3.84,.85))
			var h:=_r(1.6,2.85)
			_tube(p,p+Y*h,1.38,1.21,_tone(Color("d9942b")),9)
			_tube(p+Y*h,p+Y*(h+.62),1.25,0,Color("f7c343"),9)
			_tube(p+Y*(h*.54),p+Y*(h*.55+.08),1.33,1.33,OAK,9)
			_block(p.x,p.z,2.49,2.49)
		for j in 5:
			_b(s*(5.+2.*j),.57,3.,.18,1.16,.19,OAK)
			if j:
				for h0 in [.46,.91]:_b(s*(4.+2.*j),h0,3.,1.95,.162,.13,BOARD)
		_block(9.*s,3.,8.17,.23)
	_done("Windmuehle")
	for i in 620:
		var a:=_r(-9.8,9.8)
		var b:=_r(-13.,-5.)
		var h:=_r(.61,1.36)
		var p:=Vector3(a,0,b)
		var v:=Vector3(_r(-.12,.12),h,_r(-.12,.12))
		_tri(p-.069*X,p+.069*X,p+v,Color("bc7e29"))
		_tri(p-.067*Z,p+.067*Z,p+v,Color("d89b2e"))
		_tri(p+.67*v-X*.072,p+.67*v+X*.072,p+v*1.12,_tone(Color("ffca4d")))
	_done("Aehren",false)
	get_child(-1).material_override=grass
	get_child(-1).visibility_range_end=120.
	_leave()
	for i in 4:
		var axis:=Basis(Z,i*TAU/4.)
		var u:=axis.x
		var v:=axis.y
		_beam(v*.21,v*5.87,.2,BEAM)
		_beam(v*1.36+u*1.13,v*5.8+u*1.13,.124,BOARD)
		_box(v*3.55+u*.58-Z*.047,Vector3(1.12,4.39,.081),Color("fff0c8"),axis)
		_box(v*5.14+u*.58,Vector3(1.12,.39,.11),Color("bb3f29"),axis)
		for j in 7:
			_beam(v*(1.4+j*.72)-u*.14,v*(1.4+j*.72)+u*1.24,.091,OAK)
	_tube(-Z*.26,Z*.46,.47,.47,BRASS,10)
	_blob(Z*.52,Vector3.ONE*.32,GOLD)
	_done("Muehlenfluegel")
	_mill=get_child(-1)
	_mill.position=Vector3(-110,11.85,82.16)

func _goblins() -> void:
	_settle(63,71)
	for site in [Vector2(-4.4,-5.7),Vector2(4.5,-5.44),Vector2(7.7,.84)]:
		var p:=Vector3(site.x,0,site.y)
		_block(p.x,p.z,4.36,4.2)
		for i in 10:
			var a:=TAU*i/10.-TAU*.05
			var b:=a+TAU/10.
			var u:=X*sin(a)+Z*cos(a)
			var v:=X*sin(b)+Z*cos(b)
			var h:=3.14
			var cloth:=Color("8f3726") if i%2 else Color("ad663d")
			if i==0:cloth=INK
			_quad(p+u*2.31,p+v*2.31,p+v*.39+Y*h,p+u*.39+Y*h,_tone(cloth))
			_beam(p+u*2.31,p-u*.21+Y*4.12,.105,BEAM)
			if i%2==0:_beam(p+u*1.05+Y*2.19,p+v*1.05+Y*2.19,.115,CHALK)
		_tube(p+Y*3.09,p+Y*3.69,.55,.062,TILE,8)
	var p:=Vector3(.1,0.,-4.25)
	_disc(p+Y*.018,1.86,1.68,Color("86634e"))
	for i in 10:
		var dir:=X*cos(i*TAU/10.)+Z*sin(i*TAU/10.)
		_blob(p+dir+Y*.19,Vector3(.41,.32,.38),_tone(STONE,.23),5)
		_tube(p+dir*.42,p+dir*.29+Y*_r(.74,1.32),.34,0,_tone(Color("fd8633")),5)
	_tube(p,p+Y*1.76,.48,.03,GOLD,6)
	_block(.1,-4.25,2.2,2.2)
	for x in [-8.45,8.35]:
		var f:=Vector3(x,0,-1.89)
		_beam(f,f+Y*3.5,.18,BEAM)
		_banner(f+Y*3.22,1.21,2.55,Color("881f19"))
		for j in 4:
			var z:=f+Vector3(j%2*.63,.0,floorf(j*.5)*.8)
			var h:=_r(1.21,2.55)
			_tube(z,z+Y*h,.227,.268,OAK,6)
			_tube(z+Y*h,z+Y*(h+.52),.268,0.,CHALK,6)
		_block(x+.3,-1.48,1.,1.33)
	_done("Lichtung")
	_leave()

func _mentor_tree() -> void:
	_settle(76,85)
	var bark:=Color("5b392e")
	var jade:=Color("218461")
	var crown:=Color("5bb34f")
	_block(0,0,2.86,2.86)
	_tube(-Y*.18,Y*3.7-X*.41,1.72,.92,bark,10)
	_tube(Y*3.7-X*.41,Y*9.52+X*.33,.92,.55,bark,10)
	for i in 12:
		var a:=TAU*i/12.
		var dir:=X*sin(a)+Z*cos(a)
		_tube(dir*.69+Y*2.51,dir*_r(2.28,3.48)-Y*.14,.541,.09,_tone(bark),6)
		var bend:=dir*_r(2.06,3.03)+Y*_r(4.37,6.85)
		var peak:=dir*_r(4.7,7.63)+Y*_r(7.31,9.85)
		_tube(Y*_r(2.9,5.)-X*.3,bend,.55,.31,_tone(bark),6)
		_tube(bend,peak,.35,.137,_tone(bark),6)
		_blob(peak,Vector3(3.35,2.26,3.45),_tone(jade,.13),9)
		_blob(peak+Y*1.44+dir*.76,Vector3(3.08,1.91,2.88),_tone(crown,.11),8)
		var q:=bend.lerp(peak,.52)
		var lamp:=q+Y*(_r(2.93,4.98)-q.y)
		_beam(q,lamp,.031,BEAM)
		_lantern(lamp)
		for j in 3:
			var sprig:=peak+Vector3(_r(-2.,2.),-.72,_r(-2.,2.))
			var stem:=sprig-Y*_r(1.5,3.4)
			var tint:=Color("ffb188") if j==0 else Color("60a743")
			_tube(sprig,stem,.39,.055,_tone(tint),5)
			_blob(stem,Vector3(.191,.46,.181),tint,5)
	for j in 8:
		var axis:=Basis(Y,j*TAU/8.)
		_blob(axis.z*3.29+Y*_r(10.03,12.85),Vector3(3.83,2.82,3.81),_tone(crown),8)
	_blob(Y*13.61,Vector3(4.68,3.26,4.73),Color("91c751"),10)
	_done("Lehrbaum")
	# Low bough with a two-rope seat. Keep the teaching spot to its north clear.
	var b:=Vector3(-3.86,.68,2.24)
	_tube(Y*4.21,b+Y*4.72-X*1.47,.38,.161,bark,7)
	for s:int in [-1,1]:
		var hang:=b+X*.95*s
		_beam(hang,hang+Y*4.64,.048,CHALK)
		_blob(hang+Y*4.6,Vector3.ONE*.14,OAK,5)
	_box(b,Vector3(2.16,.16,.71),BOARD)
	_block(b.x,b.z,2.12,.7)
	for i in 122:
		var p:=Vector3(_r(-6.9,6.9),.012,_r(-6.91,6.91))
		if p.length()<=7.62:
			_tuft(p,_r(.15,.42),_tone(Color("718d36"),.17),i%2==0)
	_done("Schaukel")
	_leave()

func chapter(stage:int,ending:int=0) -> void:
	if _memorial:_memorial.visible=ending==1
	if _bench_tea:_bench_tea.visible=stage>=14
	if _star_gate:_star_gate.visible=stage==12 or ending==2

func _story_props() -> void:
	# Two-wheeled cart in the first clearing and the strip of red cloth.
	_settle(61.5,68.93)
	_block(0,0,2.4,1.42)
	_b(0,.82,0,2.41,.2,1.44,BEAM)
	for s:int in [-1,1]:
		for i in 3:
			_b(0,1.04+i*.212,.71*s,2.48,.19,.11,_tone(BOARD))
			_b(1.16*s,1.04+i*.212,0,.13,.19,1.37,_tone(BOARD))
		for q:int in [-1,1]:_b(1.08*s,1.16,.83*q,.115,.9,.13,OAK)
		var axle:=Vector3(-.2,.64,s*.88)
		_ring(axle,X*.61,Y*.61,.13,BEAM,12)
		for j in 8:
			_beam(axle,axle+Basis(Z,j*TAU/8.)*Y*.59,.086,BOARD)
		_tube(axle-Z*.17,axle+Z*.17,.14,.14,BRASS,8)
		_beam(Vector3(1,.82,.59*s),Vector3(2.42,.09,.59*s),.114,OAK)
	_b(.56,1.28,.82,.39,.61,.06,Color("d93934"))
	_b(.56,1.568,.71,.39,.06,.36,Color("d93934"))
	_done("Handkarren")
	_leave()
	# Teaching bench beside the old tree. The table setting changes in the epilogue.
	_settle(71,81.)
	_block(0,0,2.65,.83)
	for s:int in [-1,1]:
		_b(1.11*s,.31,0,.17,.62,.65,BEAM)
		_b(1.11*s,.63,-.31,.17,1.26,.14,BEAM)
	for i in 3:
		_b(0,.61,-.24+.24*i,2.74,.087,.217,BOARD)
		_b(0,.76+.18*i,-.37,2.74,.151,.093,OAK)
	_done("Holzbank")
	for s:int in [-1,1]:
		var p:=X*.39*s+Y*.658
		_tube(p,p+.21*Y,.108,.13,Color("f7ead3"),9)
		_tube(p+.21*Y,p+.222*Y,.114,.113,BEAM,9)
		_ring(p+Y*.12+X*.119*s,X*.074,Y*.063,.025,CHALK,10)
	_b(.843,.703,.01,.42,.091,.53,Color("d43338"))
	_b(.816,.758,-.053,.39,.051,.37,Color("e4433c"))
	_done("Tee")
	_bench_tea=get_child(-1)
	_leave()
	# Sun dial and sword by the school's left-hand pillar.
	_settle(-112.5,-105)
	_b(0,1.44,.455,.54,1.16,.091,SLATE)
	_box(Vector3(0,1.47,.52),Vector3(.32,.32,.053),GOLD,Basis(Z,.25*PI))
	_tube(Vector3(0,3.54,0),Vector3(0,4.78,0),.34,.06,GOLD,6)
	_ring(Vector3(0,4.56,0),X*.83,Y*.83,.139,GOLD)
	for i in 8:
		var dir:=Basis(Z,i*TAU/8.)*Y
		_tube(Y*4.56+dir*.82,Y*4.56+dir*1.17,.146,0,GOLD,5)
	_done("Sonnendenkmal")
	_memorial=get_child(-1)
	_leave()
	_settle(152,-121.)
	var center:=Y*3.1
	for i in 48:
		var a:=TAU*i/48.
		var b:=TAU*(i+1)/48.
		_tri(center,center+X*2.08*cos(a)+Y*3.13*sin(a),center+X*2.08*cos(b)+Y*3.13*sin(b),Color.WHITE)
	_done("Sternentor",false)
	_star_gate=get_child(-1)
	var veil:=ShaderMaterial.new()
	veil.shader=preload("res://land_gateway.gdshader")
	veil.set_shader_parameter("center",origin+center)
	veil.set_shader_parameter("size",Vector2(2.07,3.12))
	veil.set_shader_parameter("star",1.)
	_star_gate.material_override=veil
	_leave()
	chapter(0)


func _reedbeds() -> void:
	# Leave either side of the jetty clear for the little rowing boat.
	for i in 44:
		var az:=TAU*i/44.+_r(-.047,.047)
		var u:=Vector3(42.*cos(az),0,31.*sin(az))
		if u.x<0. and absf(u.z)<4.8:continue
		var point:=Vector3(112,2.25,157)+u*_r(.955,.976)
		_blob(point,Vector3(_r(.46,1.77),_r(.36,.8),_r(.54,1.57)),_tone(Color("7f8280"),.17),6)
		for j in 3:
			var pad:=point-u*_r(.06,.13)+Vector3(_r(-1,1),.072,_r(-1,1))
			_disc(pad,.34,.29,_tone(Color("538849"),.24),8)
			if not j:_blob(pad+Y*.078,Vector3(.138,.13,.138),Color("ffc1d8"),5)
	_done("Seerosen",false)
	for i in 30:
		var az:=TAU*i/30.
		if absf(az-PI)<.15:continue
		var v:=Vector3(42.*cos(az),0,31.*sin(az))
		var spot:=Vector3(112,2.,157)+v*.975
		for j in 19:
			var p:=spot+Vector3(_r(-1.32,1.32),0,_r(-1.32,1.32))
			var tip:=p+Vector3(_r(-.32,.32),_r(1.02,1.9),_r(-.32,.32))
			_tri(p-X*.11,p+X*.11,tip,_tone(Color("618c44")))
			_tri(p-Z*.092,p+Z*.092,tip,_tone(Color("769451")))
			if j%4==0:_tube(tip,tip+Y*.33,.061,.048,OAK,4)
	_done("Schilf",false)

func _borderlands() -> void:
	rng.seed=186592
	for id:String in SITES:
		var pos:Vector2=SITES[id]
		_settle(pos.x,pos.y)
		# A hollow sun on each waystone marks the connection to Aurecanto.
		_disc(Y*.027,6.21,6.21,Color("89726e"),24)
		_disc(Y*.036,5.92,5.92,Color("b49774"),24)
		_disc(Y*.043,5.57,5.57,Color("b9a280"),24)
		_ring(Y*.063,X*1.52,Z*1.52,.092,GOLD)
		_ring(Y*.065,X*1.24,Z*1.24,.05,BRASS)
		for j in 12:
			var dir:=X.rotated(Y,TAU*j/12.)
			_box(Y*.068+dir*1.77,Vector3(.32,.021,.34),CHALK,Basis(Y,j*TAU/12.+PI*.25))
			_beam(Y*.064+dir*2.08,Y*.064+dir*(5.48 if j%3==0 else 2.45),.039,STONE)
		for s:int in [-1,1]:
			var p:=X*6.28*s+Z*3.97
			_tube(p,p+Y*3.94,.104,.081,BEAM)
			_tube(p,p+Y*.64,.277,.203,STONE)
			_tube(p+Y*3.94,p+Y*4.4,.136,.01,GOLD)
			_banner(p+Y*3.74+X*.71*s,1.31,2.24,Color("1a6c76"))
			_beam(p+Y*3.82-X*.18*s,p+Y*3.82+X*1.6*s,.123,BOARD)
			_lantern(p+Y*3.28+X*1.56*s)
			_block(p.x,p.z,.47,.47)
		_done("Wegsonne")
		match id:
			"anvilstead":_forges()
			"rosefield":_arbour()
			"orchard":_orchard()
			"haven":_marina()
			"spire":_beacon()
			"vault":_king()
			"wyrm":_nest()
			"bell":_abbey()
		_leave()
	# Reed clusters break up the edge of the two outer lakes.
	for bay:Vector4 in BAYS:
		for j in 86:
			var angle:=j*TAU/86.
			var location:Vector2=Vector2(bay.x,bay.y)+Vector2(cos(angle)*bay.z,sin(angle)*bay.w)*_r(.987,1.035)
			if location.x>HALF-1:continue
			_space(location.x,location.y,0.,4.47)
			for k in 6:
				var p:=X*_r(-1.41,1.41)+Z*_r(-1.,1.)
				var end:=p+Vector3(_r(-.31,.31),_r(1.05,1.97),_r(-.26,.26))
				_tube(p-Y*.6,end,.044,.032,_tone(Color("748844")),4)
				_tube(end,end+Y*.32,.075,.062,OAK,5)
		_done("Schilf",false)
		get_child(-1).set_meta(&"legacy_herbs",true)

func _forges() -> void:
	_house(0,-17,13,9,2,Color("712d28"))
	for s:int in [-1,1]:
		_house(13.*s,-15,9.,8.,1,TILE)
		_house(19.*s,-4,11.,7.,2,SLATE,-s*PI/2.)
		_house(19.*s,10,9.,8.,1,Color("8b4e24"),-s*PI/2.)
		_booth(11.45*s,7.23,Color("9d283c"),-s*PI/2.)
		_tower(10.*s,18.,7.24,3.8,SLATE)
		_space(s*6.21,-10.51)
		for j in 13:
			var t:=float(j)/13.
			_tube(Y*j*.54,Y*(j*.54+.52),1.9-1.11*t,1.81-1.11*t,_tone(Color("78564d")),10)
			if j%3==0:_tube(Y*j*.54,Y*(j*.54+.17),1.95-1.11*t,1.90-1.11*t,IRONWORK,10)
		_b(0,1.13,1.57,1.59,2.12,.33,INK)
		_b(0,.61,1.76,1.35,.91,.08,Color("ff782a"))
		for j in 5:_tube(Vector3(j*.22-.44,.55,1.83),Vector3(j*.22-.52,_r(1.22,1.78),1.85),.21,0,GOLD,5)
		for j in 8:
			var p:=Vector3(.29*sin(j*.92)+j*.16*s,7.1+j*.74,0.)
			_blob(p,Vector3.ONE*(.64+j*.066),_tone(Color("887776")),6)
		_block(0,0,3.64,3.64)
		_done("Hochofen")
	_space(0,-8)
	_tube(Vector3.ZERO,Y*.81,.82,.59,BEAM)
	_b(0,.99,0,2.02,.37,.85,IRONWORK)
	_b(0,1.27,0,1.12,.32,.49,SLATE)
	_b(0,1.53,0,2.04,.26,.88,IRONWORK)
	_tube(Y*1.51+X*.85,Y*1.6+X*2.,.38,.053,SLATE)
	_beam(Vector3(-.84,1.71,-.25),Vector3(.11,1.75,.65),.14,BOARD)
	_box(Vector3(-.83,1.81,-.31),Vector3(.32,.33,.74),STONE,Basis(Y,-.69))
	_block(0,0,2.24,1.28)
	_done("Amboss")
const IRONWORK:=Color("42373e")

func _arbour() -> void:
	_house(0,-19,11,8,2,Color("a8324b"))
	for s:int in [-1,1]:
		_house(14*s,-19.,10.,8.,1,Color("b34560"))
		for j in 4:
			_space(9.2*s,11.4-j*7.37)
			_b(0,.31,0,3.4,.62,5.37,STONE)
			_block(0,0,3.42,5.41)
			for row in 9:
				var p:=Vector3(_r(-.81,.81),1.,(row-4)*.5)
				_blob(p,Vector3(.89,.76,.79),_tone(Color("29743c")),6)
				for k in 4:
					var petal:=p+Vector3(_r(-.88,.88),_r(.34,.87),_r(-.26,.26))
					_blob(petal,Vector3(.25,.234,.26),_tone([Color("b30e3a"),Color("e6647f"),Color("fcdbb7")][(row+k+j)%3]),6)
			_done("Rosenbogen")
		for j in 4:
			_tree(17.2*s,j*7.29-8.29,8.)
		_done("Alleen")
	for j in [-1,1]:
		_space(0,10.6*j)
		for s:int in [-1,1]:
			_tube(X*3.52*s,X*3.52*s+Y*3.02,.33,.27,CHALK)
			_block(3.52*s,0,.7,.72)
		for i in 26:
			var a:=PI*i/26.
			var b:=PI*(i+1)/26.
			var p:=Vector3(cos(a)*3.52,3.+sin(a)*2.59,0)
			var q:=Vector3(cos(b)*3.52,3.+sin(b)*2.59,0)
			_beam(p,q,.38,CHALK)
			_blob(p,Vector3(.46,.51,.53),_tone(Color("348440")),6)
			for s:int in [-1,1]:
				_blob(p+Z*.51*s,Vector3.ONE*_r(.154,.296),_tone(Color("dc214f")),6)
		_done("Rosentor")

func _orchard() -> void:
	_house(0,-15,14,9,2,TILE)
	_house(16,-11,11,8,1,Color("a06726"),-PI*.5)
	_booth(9.42,-7.42,Color("3c8735"),0.)
	for s:int in [-1,1]:
		for i in 3:
			for j in 4:_tree((9.6+i*5.61)*s,2.7+j*5.14,_r(4.5,6.27),false,true)
		_done("Alleen")
	for j in 16:
		_space(-12.+_r(-4.,2.),-11.+_r(-3.,3.))
		_tube(Vector3.ZERO,Y*.76,.49,.59,BOARD,9)
		for y0 in [.12,.76]:_tube(Y*y0,Y*(y0+.085),.54+.12*y0,.54+.12*y0,BEAM,9)
		for k in 11:
			var angle:=k*2.32
			var r:=_r(.12,.45)
			_blob(Vector3(sin(angle)*r,_r(.79,.94),cos(angle)*r),Vector3.ONE*.121,_tone(Color("eb3641")),5)
		_block(0,0,1.,1.)
	_done("Körbe")

func _marina() -> void:
	_house(-5,-14,10,7,2,Color("28627c"))
	_house(-18,-6,9,7,1,SLATE,PI*.5)
	_house(-18,8,10,8,2,Color("287070"),PI*.5)
	_tower(-8,14.,8.,4.6,Color("194569"))
	_booth(6.,-9.,Color("358197"),0.)
	_space()
	# Fishing racks and paddles, before the waterline.
	for s:int in [-1,1]:
		var z:=s*5.62
		_b(12.2,1.98,z,6.27,.15,.13,BEAM)
		for i in [-1,1]:
			_b(12.2+i*2.9,1.,z,.195,2.22,.195,OAK)
		for k in 9:
			var p:=Vector3(k*.57+10.,1.4,z)
			_beam(p,p+Y*.61,.025,CHALK)
			_blob(p,Vector3(.171,.397,.106),_tone(Color("9ba2b0")),6)
			_tri(p-Y*.25,p-Y*.59-X*.17,p-Y*.59+X*.17,Color("bd755a"))
		_block(12.2,z,6.27,.26)
	_done("Fischernetz")
	_space(22.,-7.)
	_tube(-Y*1.1,Y*8.46,.13,.084,BEAM)
	for j in 13:
		var z:float=(j-6)*.68
		var width:=3.79-z*z*.164
		_b(0,.019,z,width,.22,.71,OAK)
		for s:int in [-1,1]:
			_b(width*.5*s,.21,z,.24,.71,.71,BOARD)
			_b(width*.5*s,.61,z,.27,.11,.73,CHALK)
	for s:int in [-1,1]:
		var p:=Y*7.77+X*.19*s
		var q:=Y*1.69+X*.19*s
		var r:=Y*1.12+X*4.1*s
		_beam(q,r,.104,BOARD)
		var cen:=(p+q+r)/3.+Z*1.32
		var c:=CHALK if s==-1 else Color("235c85")
		for pair in [[p,q],[q,r],[r,p]]:
			_tri(pair[0],pair[1],cen,c)
			_tri(pair[1],pair[0],cen,c)
		_banner(Y*8.5+X*.54,1.,.51,Color("ec493f"))
	_done("Segel")
	_space(13,-6.8)
	for i in 17:_b(i*.545-4.17,.064,0,.529,.11,3.62,_tone(BOARD))
	_done("Landungssteg")


func _beacon() -> void:
	_house(-13,-7,11,7,1,TILE,PI*.5)
	_space(8,0)
	_block(0,0,5.75,5.75)
	for j in 17:
		var w:=3.2-.078*j
		_tube(Y*j*1.17,Y*(j+1)*1.17,w,w-.078,CHALK if (j/3)%2==0 else Color("af2532"),14)
		if j%4==0:
			for i in 8:
				var p:=X.rotated(Y,TAU*i/8.)
				_box(p*w+Y*(j*1.17+.59),Vector3(.34,.72,.44),SLATE,Basis(Y,TAU*i/8.))
	_tube(Y*19.89,Y*20.39,3.98,3.98,SLATE,16)
	_ring(Y*21.35,X*3.86,Z*3.86,.124,OAK)
	for i in 18:
		var d:=X.rotated(Y,TAU*i/18.)
		_beam(Y*20.39+d*3.86,Y*21.35+d*3.86,.081,SLATE)
		if i%2==0:_beam(Y*20.39+d*2.7,Y*24.48+d*2.7,.16,OAK)
	_tube(Y*24.48,Y*27.,3.36,.62,Color("be3027"),14)
	_tube(Y*27,Y*29,.19,.015,GOLD)
	_done("Leuchtturm")
	_leave()
	_blob(Vector3.ZERO,Vector3.ONE*1.42,Color("ffea92"),10)
	for s:int in [-1,1]:
		_tube(Vector3.ZERO,X*s*2.34,.33,1.56,Color("fdc339"),14)
		_tube(X*s*2.34,X*s*2.42,1.46,1.46,Color("fffade"),14)
	_done("Drehfeuer",false)
	_lantern_room=get_child(-1)
	_lantern_room.position=Vector3(410,27.38,85)
	var bright:=StandardMaterial3D.new()
	bright.vertex_color_use_as_albedo=true
	bright.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_lantern_room.material_override=bright
	_settle(402,85)
	for j in 13:
		var p:=Vector3(17.+sin(j*.8),.05,-14.+j*2.4)
		_blob(p,Vector3(_r(1.,2.23),_r(.6,1.32),_r(1.6,2.4)),_tone(STONE),7)
		_block(p.x,p.z,2.58,2.58)
	_done("Klippen")

func _king() -> void:
	_tower(16.,-16.,17.,5.6,Color("394979"))
	_space()
	# Broken rings around an empty throne.
	for s:int in [-1,1]:
		for i in 7:
			var p:=Vector3(10.85*s,0.,i*5.31-16.)
			var h:=_r(2.,11.)
			_tube(p,p+Y*.88,1.44,.9,SLATE)
			_tube(p+Y*.88,p+Y*h,.9,.74,_tone(STONE))
			_tube(p+Y*h,p+Y*(h+.35),1.1,1.21,CHALK)
			_block(p.x,p.z,2.73,2.73)
			for k in 6:_blob(p+Vector3(_r(-1.3,1.3),.4,_r(-1.3,1.3)),Vector3(.63,.61,.66),_tone(STONE),6)
	for i in 7:_b(0,i*.16,-14.,12.5-i*.92,.17,9.3-i*.84,STONE)
	_block(0,-14.,12.5,9.3)
	_b(0,1.78,-14.,2.46,1.38,2.,SLATE)
	_b(0,3.39,-14.79,2.55,4.68,.64,STONE)
	for s:int in [-1,1]:
		_b(1.24*s,2.32,-14.,.43,1.66,2.14,STONE)
		_b(1.24*s,2.58,-12.88,.16,1.23,.12,BRASS)
		_crystal(Vector3(2.42*s,1.11,-14.),4.,Color("3586b4"))
		_banner(Vector3(3.21*s,10.64,-20.),3.42,8.52,Color("5d3381"))
		_b(3.21*s,5.34,-20.3,5.84,10.68,1.43,STONE)
		_block(3.21*s,-20.3,5.84,1.43)
	for j in 5:_tube(Vector3((j-2)*.49,5.,-14.77),Vector3((j-2)*.61,6.1+(.84 if j%2==0 else .19),-14.77),.31,0,GOLD)
	_done("Thronsaal")

func _nest() -> void:
	_space()
	# Obsidian flakes and ribs cast a shadow over the nursery.
	var basalt:=Color("423951")
	for j in 22:
		var angle:=j*TAU/22.
		var dir:=Vector3(cos(angle),0,sin(angle))
		if absf(dir.x)<.49 and dir.z>0:continue
		var p:=dir*_r(21.,26.)
		var h:=_r(4.,15.)
		_tube(p-Y*.22,p+Y*h+dir*1.24,3.14,1.35,_tone(basalt),6)
		_tube(p+Y*h+dir*1.24,p+Y*(h+.62)+dir*1.35,1.44,1.42,CHALK,6)
		_block(p.x,p.z,4.42,4.42)
		_crystal(p*.88,_r(1.64,4.),Color("f24336"))
	var center:=-Z*12.23
	_disc(center+Y*.18,6.11,5.32,basalt)
	_block(0,-12.23,11.67,9.87)
	for j in 48:
		var angle:=TAU*j/48.
		var p:=center+X*cos(angle)*5.8+Z*sin(angle)*5.44+Y*_r(.31,.82)
		_beam(p,p+Vector3(-sin(angle),0,cos(angle))*4.2,_r(.57,.98),_tone(OAK))
	for i in 3:
		var p:=center+Vector3(2.72*(i-1),2.1,-1.62 if i==1 else 1.21)
		var hue:Color=[Color("3bc9c5"),Color("e27b58"),Color("d89b28")][i]
		_blob(p,Vector3(1.64,2.4,1.64),hue,14)
		for j in 18:
			var phase:=TAU*j/18.
			var dir:=Vector3(cos(phase),0,sin(phase))
			var q:=p+dir*1.47+Y*.28
			_blob(q,Vector3(.153,.31,.158),GOLD if j%2 else CHALK,5)
	for s:int in [-1,1]:
		for j in 5:
			var p:=Vector3(s*8.,0.,5.+j*2.87)
			_block(p.x,p.z,1.04,1.04)
			var q:=p+Y*6.-X*1.14*s
			_tube(p,q,.61,.37,CHALK)
			_tube(q,q+Y*2.21-X*4.75*s,.41,.01,CHALK)
	_done("Drachenei")

func _abbey() -> void:
	var ivory:=Color("e0c596")
	_house(0,-22.,18.,11.,3,Color("23485b"))
	for side:int in [-1,1]:
		_tower(11.*side,-22.,16.,6.,SLATE)
		_house(20.*side,-10.,16.,9.,2,Color("386176"),-side*PI*.5)
		_house(20.*side,8.,16.,9.,2,Color("386176"),-side*PI*.5)
		for j in range(3):_tree(12.*side,6.*j,8.,true)
		_done("Alleen")
	_space(0,-11)
	for side:int in [-1,1]:
		_b(3.81*side,5.,0,.47,10.,.57,BEAM)
		_b(3.81*side,.36,0,1.,.72,1.2,STONE)
		_block(3.81*side,0,1.,1.16)
	_b(0,9.52,0,8.69,.55,.72,BEAM)
	_roof(Y*9.99,9.62,4.42,3.28,SLATE)
	_b(0,1.68,0,2.5,3.36,2.5,STONE)
	_block(0,0,3.03,3.03)
	_tube(Y*3.36,Y*3.95,1.66,1.46,ivory)
	_tube(Y*3.95,Y*5.16,1.34,.28,ivory)
	_done("Glockenstuhl")
	_leave()
	_tube(Vector3.ZERO,-Y*.99,.14,.12,IRONWORK)
	_tube(-Y*.72,-Y*1.25,.78,1.17,BRASS,16)
	_tube(-Y*1.25,-Y*2.47,1.17,1.41,BRASS,16)
	_tube(-Y*2.47,-Y*3.,1.41,1.83,GOLD,16)
	_tube(-Y*3.,-Y*3.41,.18,.22,SLATE)
	_blob(-Y*3.43,Vector3.ONE*.28,INK)
	_ring(-Y*1.52,X*1.26,Z*1.26,.117,GOLD)
	_ring(-Y*2.33,X*1.41,Z*1.41,.166,GOLD)
	_done("Glocke")
	var arm:Node3D=get_child(-1)
	arm.position=Vector3(-315,44.31,-347)
	_arms.append(arm)

