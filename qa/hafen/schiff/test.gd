extends SceneTree
# Originalszene und echter Anbau, ohne Stadt, Prüfkai oder zweites Wasser.
const Port = preload("res://hafen/heimkehr.gd")
const Land = preload("res://land.gd")
var errors := 0
var checks := 0
var samples := 0
var space:PhysicsDirectSpaceState3D
var query := PhysicsShapeQueryParameters3D.new()

func _initialize():
	call_deferred("_test")

func _check(ok:bool, why:String):
	checks += 1
	if ok:return
	if errors < 8:push_error(why)
	errors += 1

func _test():
	var land = Land.new()
	var ship = Port.build(land)
	_check(land.get_child_count()==2 and land.obstacles.size()==2, "Anzahl Schiffe, Anleger oder Poller")
	_check(FileAccess.get_sha256("res://vehicles/heimkehr.scn")=="658064c37192b2c7df1330e1a44ec0429836b485d90a9ddb522f3790a0ab0363","Originalszene geändert")
	for item in land.get_children():
		land.remove_child(item)
		root.add_child(item)
	land.free()
	await physics_frame
	await physics_frame
	var dock = root.get_node("HeimkehrAnleger")
	_check(ship.get_node("Bord").get_child_count()==145 and dock.get_child_count()==6,"Bord / drei Landgangboxen / zwei Poller / Mesh")
	_check((ship.to_global(Vector3(0,0,-12))-Vector3(-137,-.8,9.5)).length()<.001, "Bug")
	var bounds := AABB(ship.global_position, Vector3.ZERO)
	for part in ship.get_children():
		if part is MeshInstance3D:
			bounds = bounds.merge(part.global_transform * part.get_aabb())
	var detail = dock.get_node("LandgangUndFestmacher")
	var dock_box:AABB = detail.global_transform * detail.get_aabb()
	print("Schiff ",bounds," Anbau ",dock_box)
	_check(bounds.position.x>=-140 and bounds.end.x<=-110 and bounds.position.z>=5.25 and bounds.end.z<=13.75,"Liegefenster")
	_check(bounds.position.y > -5.8,"Unterkielfreiheit")
	_check(dock_box.end.x < -105.7 and dock_box.end.z<11,"Anbau im Fährkorridor oder Wendekreis")
	# Erst Leinen und Landgang einholen. Die Hülle des gleichen Schiffes läuft quer aus.
	# Eckpunkte der realen AABB begrenzen auch alle Zwischenwinkel.
	var r := 0.
	for i in 8:
		var delta:Vector3 = bounds.get_endpoint(i)-ship.global_position
		r=maxf(r,Vector2(delta.x,delta.z).length())
	_check(r<=14,"Wendekreis")
	_check(-125-r >= -146 and -125+r <= -105.7 and 25-r >=4 and 25+r <40, "Wenden, Fähre oder Slip")
	_check(bounds.position.x>=-146 and bounds.end.x<=-105.7 and bounds.position.z>4 and bounds.end.z+15.5<40,"Verschub")
	print("Kielabstand %.3f m, konservativer Drehradius %.3f m, freier Radius bis 14 m %.3f m" % [bounds.position.y+5.8,r,14-r])
	space=root.world_3d.direct_space_state
	query.shape=CapsuleShape3D.new()
	query.shape.radius=.32
	query.shape.height=1.8
	for p in [[-125,3.015,-125,12.12,.56],[-131.86,9.5,-114.04,9.5,.33],[-121.67,7.74,-121.67,11.03,.14],[-118.27,9.5,-118.27,11.26,.28]]:
		_strip(Vector2(p[0],p[1]),Vector2(p[2],p[3]),p[4])
	for z in [3.25,4.64,6.12]:
		for side in [-1,1]:
			var foot := _foot(Vector2(-125+side*.81,z))
			query.transform=Transform3D(Basis.IDENTITY,foot+Vector3.UP*.94)
			_check(not space.intersect_shape(query,1).is_empty(),"Seitenschutz fehlt")
	await _walk()
	print("Gehproben ",samples," Prüfungen ",checks," Fehler ",errors)
	quit(1 if errors else 0)

func _foot(p:Vector2)->Vector3:
	return Vector3(p.x,clampf((p.y-3.)*.75/3.35,0,.75),p.y)

func _strip(start:Vector2, end:Vector2, half_width:float):
	var tangent := start.direction_to(end).orthogonal()
	var steps := ceili(start.distance_to(end)/.05)
	for i in steps+1:
		for side in [-1,-.5,0,.5,1]:
			var foot := _foot(start.lerp(end,float(i)/steps)+tangent*half_width*side)
			query.transform=Transform3D(Basis.IDENTITY,foot+Vector3.UP*.94)
			var floor_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(foot+Vector3.UP*.36,foot-Vector3.UP*.12))
			_check(not floor_hit.is_empty() and absf(floor_hit.position.y-foot.y)<.024,"Fußboden %s"%foot)
			_check(space.intersect_shape(query,1).is_empty(),"Kapsel %s"%foot)
			samples+=1

# Ein einfaches Prüfobjekt mit Bodenhaftung, ohne Spielfigur oder Hilfsflächen.
func _walk():
	var actor := CharacterBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = query.shape
	actor.floor_snap_length = .13
	actor.add_child(shape)
	actor.position = _foot(Vector2(-125,3.18))+Vector3.UP*.94
	root.add_child(actor)
	var route := [Vector2(-125,9.5),Vector2(-131.86,9.5),Vector2(-114.04,9.5),Vector2(-125,9.5),Vector2(-125,3.18)]
	var frames := 0
	for goal in route:
		for i in 560:
			await physics_frame
			var here := Vector2(actor.position.x,actor.position.z)
			if here.distance_to(goal) < .045:break
			var v := here.direction_to(goal)
			actor.velocity = Vector3(v.x*3,-1.7,v.y*3)
			actor.move_and_slide()
			frames+=1
			if not actor.is_on_floor():break
		var distance := actor.position.distance_to(_foot(goal)+Vector3.UP*.9)
		_check(distance<.08 and actor.is_on_floor(),"Gehprobe verfehlt %s bei %s"%[goal,actor.position])
		if distance>=.08:break
	print("Kontinuierliche Bewegung in ",frames," Physikschritten")
	actor.free()
