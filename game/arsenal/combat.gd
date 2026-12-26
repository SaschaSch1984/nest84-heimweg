extends RefCounted
## Grundangriffe der Waffenkammer. Kampfzeit, Trefferfolgen und Effekte
## bleiben im bestehenden Kampfsystem. Geschosse pausieren mit dem Menü.

# Halber Öffnungswinkel in Grad. Die sichtbare Spur hat denselben Winkel.
const ANGLES={
	"sword":82.0, "greatsword":103.0, "saber":94.0, "rapier":23.0,
	"dagger":47.0, "twin":76.0, "axe":65.0, "greataxe":97.0,
	"mace":58.0, "hammer":73.0, "spear":19.0, "halberd":86.0, "scythe":122.0
}
const SPEED={"bow":28.0,"longbow":35.0,"crossbow":43.0,"repeater":38.0,
	"staff":25.0,"wand":33.0,"tome":22.0}
const MAGIC=["staff","wand","tome"]
const PIERCE=["longbow","crossbow"]
# Reichweitenzuschlag wie beim Grundschlag, auch für die acht Bestiariumsbosse.
static func _body(b,u)->float:
	return 1.03 if u.id=="titan" else .75 if u.id=="dragon" else .55 if u.id in b.MAJOR else 0.0

# Die Kollision benutzt dieselben Blockrechtecke und dasselbe Tor wie
# main.passable(). Segmenttests erfassen auch dünne Ecken bei großen dt.
static func _cut(a:Vector2,z:Vector2,wall:Rect2)->Vector2:
	# Rect2.has_point schließt die Endkante aus. Dort darf die Spielfigur
	# stehen und sich von der Wand wegdrehen.
	wall=wall.grow(-.0001)
	var box:=AABB(Vector3(wall.position.x,wall.position.y,-1.0),Vector3(wall.size.x,wall.size.y,2.0))
	var hit=box.intersects_segment(Vector3(a.x,a.y,0),Vector3(z.x,z.y,0))
	return z if hit==null else Vector2(hit.x,hit.y)

static func _clip(g,a:Vector2,z:Vector2)->Vector2:
	var lo:Vector2i=g.key_at(a.min(z))
	var hi:Vector2i=g.key_at(a.max(z))
	if g.room=="":
		# In 0.8.6 reichen die sicheren Bereiche über die Tore hinaus.
		# Auch ein Schuss von außen darf keine Stadtecke schneiden.
		z=_cut(a,z,g.wild86.CITY)
		z=_cut(a,z,g.wild86.WEST)
	for x in range(lo.x,hi.x+1):
		for y in range(lo.y,hi.y+1):
			for wall in g.blocks.get(Vector2i(x,y),[]):
				if not Rect2(a,z-a).abs().intersects(wall,true):continue
				z=_cut(a,z,wall)
	return z

static func _clear(g,a:Vector2,z:Vector2)->bool:
	return _clip(g,a,z)==z

static func _target(b,w):
	var g=b.g
	var best=null
	var best_dist:float=INF
	for u in g.units:
		if not b._hostile(u):continue
		var d:float=g.a.distance_to(u.p)
		if d>=best_dist or d>w.reach+_body(b,u):continue
		if not _clear(g,g.a,u.p):continue
		best_dist=d
		best=u
	return best

static func attack(b,w:Dictionary):
	var g=b.g
	if g.room=="" and g.wild86.safe(g.a):return
	var target=_target(b,w)
	if target!=null and g.a.distance_squared_to(target.p)>.0025:
		g.face=g.a.direction_to(target.p)
	if g.face.is_zero_approx():g.face=Vector2.UP
	b.blade_cd=w.delay*(.31/.46 if b.haste>0.0 else 1.0)*(1.0-g.classes.amount("tempo")*.07)
	b.swing=.30
	b.swing_speed=1.
	var color:=Color(w.gem).lightened(.16)
	var id:int=g.s.worn.weapon
	var rune:String=g.hero.outfit_data.get("arsenal",{}).get("weapon",{}).get("rune_color","")
	if rune!="":color=Color(rune)
	if id in g.s.enchanted:
		var spell:Color=[Color("ff863d"),Color("7bdcff"),Color("86ffac")][g.s.enchanted[id]]
		color=spell if rune=="" else spell.lerp(color,.42)
	if w.kind in SPEED:
		g.snd("spell" if w.kind in MAGIC else "swipe")
		_launch(b,w,id,color,target)
	else:
		b._begin_swing(w,color)

static func _strike(b,w,color:Color):
	var g=b.g
	var crit:bool=b.hits%3==2
	if crit:color=g.GOLD
	var angle:=deg_to_rad(ANGLES.get(w.kind,82.0))
	_sweep(g,w.reach,angle,color,false,w.kind)
	if w.kind=="twin":
		_sweep(g,w.reach*.89,angle,color.lightened(.42),true,w.kind)
	var connected=false
	var damage:float=b._weapon_power(crit)*w.power
	for u in g.units:
		if not b._hostile(u):continue
		var d:float=g.a.distance_to(u.p)
		if d>w.reach+_body(b,u):continue
		if d>.65 and g.face.dot(g.a.direction_to(u.p))<cos(angle):continue
		if not _clear(g,g.a,u.p):continue
		b._damage(u,damage,color)
		b._melee_feedback(u,color,not connected)
		if w.get("legacy",-1)==g.inv.ritter+1 and u.hp>0:
			u.fire=3
			u.burn_cd=.65
		connected=true
	if connected:b._weapon_contact()

# The leading edge is bright. Each gesture leaves a different transparent
# falloff behind it, without changing reach, angle or occlusion.
static func _sweep(g,reach:float,angle:float,tint:Color,reverse:bool,kind:String):
	var point:=kind in ["spear","dagger","rapier"]
	var over:=kind in ["hammer","greataxe","axe","mace"]
	var strip:=ImmediateMesh.new()
	strip.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 29:
		var t:=i/28.0
		var a:=lerpf(-angle,angle,t)
		var d:=Vector3(sin(a),0,-cos(a))
		var y:float=lerpf(.72,1.36,t if reverse else 1.0-t)
		var alpha:=sin(PI*t)
		var width:=.345*alpha
		if point:
			y=1.04-.23*(t-.5)
			width=.94*alpha*alpha
		elif over:
			y=1.24-.57*alpha
			width=.465*alpha
		var radius:float=g.a.distance_to(_clip(g,g.a,g.a+g.face.rotated(a)*reach))
		var p:=d*radius+Vector3.UP*y
		strip.surface_set_color(Color(tint.lightened(.64),sqrt(maxf(0.,alpha))))
		strip.surface_add_vertex(p)
		strip.surface_set_color(Color(tint,0.))
		strip.surface_add_vertex(p-d*minf(width,radius*.48)+Vector3.UP*((.43 if over else .095)*alpha))
	strip.surface_end()
	var arc:=MeshInstance3D.new()
	arc.mesh=strip
	arc.material_override=g.solid(Color(1.,1.,1.,.98))
	arc.material_override.vertex_color_use_as_albedo=true
	arc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.world.add_child(arc)
	arc.position=g.v3(g.a)
	arc.rotation.y=g.angle(g.face)
	arc.scale=Vector3(.87,.98,.87) if not point else Vector3(.69,1.,.69)
	var tween:=arc.create_tween().set_parallel(true)
	tween.tween_property(arc,"scale",Vector3.ONE,.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(arc.material_override,"albedo_color:a",0.0,.13).set_delay(.055)
	tween.chain().tween_callback(arc.queue_free)

static func _part(root:Node3D,mesh:PrimitiveMesh,material:Material,z:float)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	mesh.material=material
	part.mesh=mesh
	part.position.z=z
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(part)
	return part

static func _spindle(root:Node3D,material:Material,tip:float,base:float,length:float,z:float):
	var section:=CylinderMesh.new()
	section.radial_segments=7
	section.rings=1
	section.top_radius=tip
	section.bottom_radius=base
	section.height=length
	_part(root,section,material,z).rotation.x=-PI*.5

static func _visual(g,kind:String,color:Color)->Node3D:
	var root:=Node3D.new()
	var hot=g.solid(color.lightened(.68))
	var bright=g.solid(color)
	var glow=g.solid(Color(color,.35))
	if kind in MAGIC:
		var radius:float={"wand":.105,"staff":.16,"tome":.20}[kind]
		var core:=SphereMesh.new()
		core.radial_segments=10
		core.rings=5
		core.radius=radius
		core.height=radius*2.0
		_part(root,core,hot,0)
		_spindle(root,glow,radius,0.0,1.36,.68)
		for i in (3 if kind=="tome" else 2):
			var halo:=TorusMesh.new()
			halo.ring_segments=5
			halo.rings=14
			halo.outer_radius=radius*(1.55+i*.21)
			halo.inner_radius=halo.outer_radius-.035
			var orbit:=_part(root,halo,bright,.04+i*.11)
			orbit.rotation.x=.8
			orbit.rotation.z=PI*i/2.5
	else:
		var bolt:=kind in ["crossbow","repeater"]
		var length:=.55 if bolt else .84
		_spindle(root,hot,0.0,.091 if bolt else .072,.205,.1025)
		_spindle(root,g.solid(Color("d79255")),.027,.027,length,length*.5+.15)
		for i in 2:
			var feather:=BoxMesh.new()
			feather.size=Vector3(.145,.026,.22)
			_part(root,feather,bright,length+.09).rotation.z=i*PI*.5+.48
		_spindle(root,glow,.064,0.0,1.4,length+.77)
	return root

static func _launch(b,w,id:int,color:Color,target):
	var g=b.g
	var marker:=_visual(g,w.kind,color)
	marker.visible=false
	g.world.add_child(marker)
	g.actor_pool.append(marker)
	# Die ersten 100 ms gehören dem Anlegen der Waffe. Ab dem Abschuss
	# bleibt die Flugbahn gerade, das Ziel kann seitlich ausweichen.
	b.jobs.append({"kind":"arsenal_shot","marker":marker,"item":id,
		"weapon":w,"wait":.10,"dir":g.face,"target":target,"color":color,
		"distance":0.0,"damage":0.0,"first":null})

static func _burst(b,u,amount:float,color:Color):
	var g=b.g
	g.pulse(u.p,color,1.8,.31,.54)
	for other in g.units:
		if other.ob==u.ob or not b._hostile(other):continue
		if other.p.distance_squared_to(u.p)>1.8*1.8:continue
		if _clear(g,u.p,other.p):b._damage(other,amount*.35,color)

# Ein Geschoss darf auch bei niedriger Bildrate keinen Gegner überspringen.
# Treffer werden in Flugrichtung sortiert. Ein Waffenwechsel bricht den
# Schuss ab, damit Bindung, Segen und Verschleiß bei der Quelle bleiben.
static func advance(b,j,dt:float)->bool:
	var g=b.g
	if g.room=="" and g.wild86.safe(g.a):return true
	var w:Dictionary=j.weapon
	if g.s.worn.get("weapon",-1)!=j.item:return true
	if j.first==null and g.s.tough.get(j.item,100)<=0:return true
	if j.wait>0.0:
		j.wait-=dt
		if j.wait>0.0:return false
		dt=-j.wait
		j.origin=g.a
		if j.target!=null and j.target in g.units and b._hostile(j.target) and j.origin.distance_squared_to(j.target.p)>.0025:
			j.dir=j.origin.direction_to(j.target.p)
		j.marker.visible=true
		j.marker.rotation.y=g.angle(j.dir)
		j.marker.position=g.v3(j.origin,1.2)
		if dt<=0.0:return false
	var a:Vector2=j.origin+j.dir*j.distance
	var step:float=minf(w.reach-j.distance,dt*SPEED[w.kind])
	var end:Vector2=a+j.dir*step
	var z:=_clip(g,a,end)
	var contacts=[]
	for u in g.units:
		if not b._hostile(u) or u.ob==j.first:continue
		var body:float=_body(b,u)
		if j.origin.distance_to(u.p)>w.reach+body:continue
		if j.dir.dot(u.p-j.origin)<-.05:continue
		var near:=Geometry2D.get_closest_point_to_segment(u.p,a,z)
		if near.distance_to(u.p)>.49+body:continue
		if not _clear(g,near,u.p):continue
		contacts.append({"unit":u,"at":a.distance_squared_to(near)})
	contacts.sort_custom(func(x,y):return x.at<y.at)
	for hit in contacts:
		var u=hit.unit
		if not b._hostile(u):continue
		if j.first!=null:
			b._damage(u,j.damage*.5,j.color)
			return true
		var crit:bool=b.hits%3==2
		if crit:j.color=g.GOLD
		j.damage=b._weapon_power(crit)*w.power
		if w.kind in MAGIC:j.damage*=1.0+minf(.25,g.inv.total.magic*.005)
		j.first=u.ob
		b._damage(u,j.damage,j.color)
		if w.kind=="tome":_burst(b,u,j.damage,j.color)
		b._weapon_contact()
		if w.kind not in PIERCE:return true
	j.distance+=step
	if z!=end or not g.bound.has_point(z) or j.distance>=w.reach-.0001:
		g.pulse(z,j.color,.26,.16,.9)
		return true
	var t:float=j.distance/w.reach
	var arch:float=0.25*sin(PI*t) if w.kind in ["bow","longbow"] else 0.0
	j.marker.position=g.v3(z,1.2-.20*t+arch)
	if w.kind in MAGIC:j.marker.rotation.z+=dt*8.0
	return false

# One radial fan per contact. Camera-facing slivers are double-sided and
# share one material. No physics particles, RNG consumption or loot actors.
static func sparks(g,u,tint:Color):
	var fan:=ImmediateMesh.new()
	fan.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var az:=2.39996*i
		var d:=Vector3(cos(az),.79*sin(az)+.34,.40*sin(az*2.7)).normalized()
		var n:=d.cross(Vector3.BACK).normalized()*.016
		var tip:=d*(.32+.34*fmod(.38197*i,1.))
		fan.surface_add_vertex(d*.13-n)
		fan.surface_add_vertex(d*.13+n)
		fan.surface_add_vertex(tip)
	fan.surface_end()
	var shards:=MeshInstance3D.new()
	shards.mesh=fan
	var mat:=StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.albedo_color=tint.lightened(.57)
	shards.material_override=mat
	shards.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.world.add_child(shards)
	shards.position=g.v3(u.p,u.get("hop",0.)+clampf(u.get("tag_y",1.56)*.49,.34,1.27))
	shards.rotation.y=g.angle(g.face)
	shards.scale=Vector3.ONE*.28
	var tween:=shards.create_tween().set_parallel(true)
	tween.tween_property(shards,"scale",Vector3.ONE,.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(shards,"position:y",shards.position.y-.28,.19).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(mat,"albedo_color:a",0.,.16).set_delay(.03)
	tween.chain().tween_callback(shards.queue_free)
