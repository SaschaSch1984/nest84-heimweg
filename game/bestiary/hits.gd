extends RefCounted
## Warnfläche und Treffer benutzen dieselben einmal festgelegten Weltkoordinaten.
## Die Flächen werden ans Gelände angelegt und bleiben bei Bewegung der Figur stehen.
const WINDOWS={
	"bite":[2.15,.55], "slam":[3.20,.90], "charge":[1.,.92],
	"bolt":[1.35,.79], "rain":[1.70,1.26], "ring":[5.25,1.04],
	"fan":[5.35,.90], "twin":[2.20,.53], "leap":[1.95,1.03], "drain":[1.50,.88]
}
const INNER=1.65
const HALF=35.*PI/180.
const RED=Color("ff523a")

# Freie Strecke abtasten. Zusätzlich jedes Rechteck im betroffenen Raster prüfen,
# damit auch die Ecken schmaler Wände und geschlossene Tore ein Hindernis bleiben.
static func _until(g,from:Vector2,to:Vector2)->Vector2:
	var n=maxi(1,ceili(from.distance_to(to)/.12))
	var last=from
	for j in range(1,n+1):
		var p=from.lerp(to,float(j)/n)
		if not g.passable(p) or (g.room=="" and g.wild86.safe(p)):break
		var cell=g.key_at(p)
		var prev=g.key_at(last)
		var step=Rect2(last,p-last).abs().grow(.0001)
		for wall in g.blocks.get(cell,[]):
			if wall.intersects(step):return last
		if cell!=prev:
			for wall in g.blocks.get(prev,[]):
				if wall.intersects(step):return last
		last=p
	return last

static func warn(f,u,kind:String,follow:=false):
	var g=f.g
	u.move_name=kind
	u.repeat_move=follow
	u.r=WINDOWS[kind][0]
	u.duration=.46 if follow and kind=="twin" else WINDOWS[kind][1]
	if u.id in f.MAJOR and u.hp<u.maxhp*.45:u.duration*=.85
	u.wind=u.duration
	u.heavy=kind in ["slam","rain","ring"]
	if u.heavy:f._trigger(12)
	u.cast_from=u.p
	u.cast_last=u.p
	u.cast_dir=u.p.direction_to(g.a)
	if u.cast_dir.length_squared()<.01:u.cast_dir=Vector2.UP.rotated(-u.ob.rotation.y)
	u.ob.rotation.y=g.angle(u.cast_dir)
	u.hop=0.
	u.aim=u.p
	u.stars.clear()
	match kind:
		"bolt","drain","rain":
			u.aim=g.a
			if kind=="rain":
				for d in [-1,1]:u.stars.append(u.aim+u.cast_dir.orthogonal()*d*3.1+u.cast_dir*1.1)
		"charge","leap":
			var to=g.a+u.cast_dir*.76 if kind=="charge" else g.a
			u.aim=_until(g,u.p,to)
	if u.warning==null:
		var marker=MeshInstance3D.new()
		marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		marker.top_level=true
		marker.mesh=ImmediateMesh.new()
		u.ob.add_child(marker)
		u.warning=marker
		u.tint=g.solid(Color(1.,.12,.025,.13))
		u.border=g.solid(RED)
	u.warning.visible=true
	var mesh=u.warning.mesh
	mesh.clear_surfaces()
	u.tint.albedo_color=Color(1.,.12,.025,.13)
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,u.tint)
	_draw(g,mesh,u,false)
	mesh.surface_end()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,u.border)
	_draw(g,mesh,u,true)
	mesh.surface_end()
	if u.aim.distance_to(u.p)>.2 and kind not in ["leap","charge"]:
		g.beam(u.p,u.aim,RED)

static func _quad(g,mesh,p,q,r,s,y):
	var a=g.v3(p,y)
	var b=g.v3(q,y)
	var c=g.v3(r,y)
	var d=g.v3(s,y)
	for v in [a,b,c,a,c,d]:mesh.surface_add_vertex(v)

static func _strip(g,mesh,p,q,half,y):
	var n=maxi(1,ceili(p.distance_to(q)/.63))
	for j in n:
		var a=p.lerp(q,float(j)/n)
		var b=p.lerp(q,float(j+1)/n)
		_quad(g,mesh,a-half,a+half,b+half,b-half,y)

static func _arc(g,mesh,p,dir,angle,r0,r1,y):
	var n=16 if angle<PI else 44
	for j in n:
		var a=dir.rotated(angle*(2.*j/n-1.))
		var b=dir.rotated(angle*(2.*(j+1)/n-1.))
		_quad(g,mesh,p+a*r0,p+b*r0,p+b*r1,p+a*r1,y)

static func _draw(g,mesh,u,edge):
	var kind=u.move_name
	var y=.145 if edge else .13
	var dir=u.cast_dir
	var r=u.r
	if kind=="charge":
		var side=dir.orthogonal()
		if edge:
			for d in [-1,1]:
				var offset=side*d*(r-.04)
				_strip(g,mesh,u.cast_from+offset,u.aim+offset,side*.04,y)
			for p in [u.cast_from,u.aim]:
				_strip(g,mesh,p-side*r,p+side*r,dir*.04,y)
		else:_strip(g,mesh,u.cast_from,u.aim,side*r,y)
		return
	var angle=HALF if kind=="fan" else PI
	var start=INNER if kind=="ring" else 0.
	for p in [u.aim]+u.stars:
		if edge:
			_arc(g,mesh,p,dir,angle,r-.083,r,y)
			if kind=="ring":_arc(g,mesh,p,dir,angle,start,start+.083,y)
			if kind=="fan":
				for d in [-1,1]:
					var v=dir.rotated(d*angle)
					_strip(g,mesh,p,p+v*r,v.orthogonal()*.039,y)
		else:
			var n=maxi(1,ceili((r-start)/.86))
			for j in n:_arc(g,mesh,p,dir,angle,lerpf(start,r,float(j)/n),lerpf(start,r,float(j+1)/n),y)

# Erst am Ende der Vorwarnung wird die Strecke tatsächlich durchlaufen.
# Festhalten oder Zurückstoßen brechen den Anlauf ab. Frost pausiert die KI.
static func advance(g,u,progress:float)->bool:
	u.tint.albedo_color=Color(1.,.12,.025,.12+.38*progress)
	if u.move_name not in ["charge","leap"]:return true
	if u.rooted>0. or not u.p.is_equal_approx(u.cast_last):return false
	var leap=u.move_name=="leap"
	var part=.34 if leap else .26
	var f=clampf((progress-1.+part)/part,0.,1.)
	if f<=0.:return true
	var dest=u.cast_from.lerp(u.aim,f)
	if not _until(g,u.p,dest).is_equal_approx(dest):return false
	u.p=dest
	u.cast_last=dest
	u.hop=sin(f*PI)*1.12 if leap else 0.
	return true

static func contains(u,p:Vector2)->bool:
	var delta=p-u.aim
	match u.move_name:
		"ring":return delta.length()>=INNER and delta.length()<=u.r
		"fan":return delta.length()<=u.r and (delta.is_zero_approx() or absf(u.cast_dir.angle_to(delta))<=HALF)
		"charge":
			var along=(p-u.cast_from).dot(u.cast_dir)
			var length=u.cast_from.distance_to(u.aim)
			return length>.001 and along>=0. and along<=length and absf(delta.dot(u.cast_dir.orthogonal()))<=u.r
		"rain":
			for q in u.stars:
				if q.distance_to(p)<=u.r:return true
	return delta.length()<=u.r

static func impact(f,u):
	var g=f.g
	match u.move_name:
		"fan":
			for j in range(-3,4):g.beam(u.p,u.p+u.cast_dir.rotated(j*HALF/3.)*u.r,Color("ffb24c"))
		"charge":
			g.beam(u.cast_from,u.aim,Color("ffc86f"))
			g.pulse(u.aim,Color("ffd08c"),.57,.14)
		"ring":
			for j in 18:
				var v=Vector2.UP.rotated(j*TAU/18.)
				g.beam(u.aim+v*INNER,u.aim+v*u.r,Color("ffa658"))
		"bite","twin":
			f._slash(u.p,u.cast_dir,Color("ffddad") if not u.repeat_move else Color("ffaa54"))
		_:
			for p in [u.aim]+u.stars:
				g.pulse(p,RED,u.r,.23)
				if u.move_name in ["drain","rain","bolt"]:g.beam(u.p,p,Color("fc77cc") if u.move_name=="drain" else Color("ffce66"))
