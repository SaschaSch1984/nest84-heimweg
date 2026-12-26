extends RefCounted
## Guide the existing free-walk controller. All legs use the live city grid.
const Roads=preload("res://land_routes.gd")
const Land=preload("res://land.gd")
const GATE=Vector2(828,-147)

static func _stops(p:Vector2) -> Array:
	var road=Land.TRAILS[1].slice(0,14)
	road.append_array(Land.TRAILS[22])
	road.append(Vector2(397,71))
	road.append_array(Roads.TRAILS[3])
	var best=INF
	var first=0
	for i in road.size()-1:
		var q=Geometry2D.get_closest_point_to_segment(p,road[i],road[i+1])
		var near=p.distance_squared_to(q)
		if near<best:
			best=near
			first=i if q==road[i] else i+1
	return road.slice(first)

static func guide(g,target:Vector2) -> bool:
	g.route.clear()
	if g.room!="" or not target.is_finite() or not g.passable(target) or not g.passable(g.a):return false
	var stops=[]
	if target.distance_to(GATE)<8.:
		stops=_stops(g.a)
	elif g.a.distance_to(GATE)<8.:
		stops=_stops(target)
		stops.reverse()
	stops.append(target)
	var start:=Vector2i(g.freepoint(g.a).round())
	if g.a.distance_to(Vector2(start))>1.5:return false
	var route=[]
	if g.a.distance_to(Vector2(start))>.35:route.append(Vector2(start))
	for point in stops:
		var finish:=Vector2i(g.freepoint(point).round())
		if point.distance_to(Vector2(finish))>4.:
			if point==target:return false
			continue
		if start==finish:continue
		var ids: Array[Vector2i]=g.grid.get_id_path(start,finish)
		if ids.is_empty():return false
		for i in range(1,ids.size()):
			var q:=Vector2(ids[i])
			if not g.passable(q) or not g.passable((q+Vector2(ids[i-1]))*.5):return false
			route.append(q)
		start=finish
	if Vector2(start).distance_to(target)>1.5:return false
	if Vector2(start)!=target:route.append(target)
	g.dest=target
	g.path_interval=0.
	g.nav_tween=0.
	g.route.assign(route)
	return not route.is_empty() or g.a.distance_to(target)<1.65
