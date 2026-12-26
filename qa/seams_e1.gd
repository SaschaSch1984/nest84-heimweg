extends SceneTree
# Diagnostic only. Load one actual authored region per pass into an empty world.
# No fixtures, no placeholders, no save changes, and no authority to open a route.
# XDG_DATA_HOME="$(mktemp -d /tmp/heim-test.XXXXXXXX)" godot --headless --path game --script "$PWD/qa/seams_e1.gd"
# Lines beginning SEAM_REPORT contain JSON. A successful run only means the probe
# ran correctly. The "state" on each side describes its coverage, never approval.
const BASE="res://arvenna/"
var errors=0
var report={"areas":{},"links":{}}
func _initialize():call_deferred("run")
func ck(cond,label):
	if not cond:
		errors+=1
		printerr("FAIL ",label)
	return cond
func data(path):
	return JSON.parse_string(FileAccess.get_file_as_string(BASE+path))
func point(xz):
	return Vector2(float(xz[0]),float(xz[1]))
func add_bounds(nodes,bounds):
	if bounds.size.length_squared()>0.0:nodes.append(bounds)
func inventory(instance):
	var found={"mesh":[],"body":[]}
	for node in instance.find_children("*","MeshInstance3D",true,false):
		if node.mesh and node.is_visible_in_tree():add_bounds(found.mesh,node.global_transform*node.get_aabb())
	for node in instance.find_children("*","MultiMeshInstance3D",true,false):
		if node.multimesh and node.is_visible_in_tree():add_bounds(found.mesh,node.global_transform*node.get_aabb())
	for node in instance.find_children("*","CollisionShape3D",true,false):
		if not node.disabled and node.shape and node.get_parent() is PhysicsBody3D and node.get_parent().collision_layer:
			if node.shape is BoxShape3D:
				var sz=node.shape.size
				add_bounds(found.body,node.global_transform*AABB(-sz*.5,sz))
			else:
				add_bounds(found.body,node.global_transform*node.shape.get_debug_mesh().get_aabb())
	return found
func nearest(bounds,pt):
	var dist=INF
	for a in bounds:
		var candidate=Vector2(clampf(pt.x,a.position.x,a.end.x),clampf(pt.y,a.position.z,a.end.z))
		dist=minf(dist,pt.distance_to(candidate))
	# Rounded down. AABB distance is a lower bound in XZ, not a travel distance.
	return floori(dist) if is_finite(dist) else -1
func ray(space,pt,y):
	var query=PhysicsRayQueryParameters3D.create(Vector3(pt.x,y+256.,pt.y),Vector3(pt.x,y-256.,pt.y))
	return space.intersect_ray(query)
func gate_scan(space,row,gate,parts):
	var local=point(gate.xz)
	var world=point(gate.world_m)
	var inward=-point(gate.outward)
	var across=Vector2(absf(inward.y),absf(inward.x))
	var height=float(gate.y)
	ck((local+point(row.origin_m)).distance_to(world)<.01,gate.id+" origin "+row.id)
	ck(gate.width==6 and gate.straight_m==24 and gate.clear_half_width_m==6,gate.id+" shape")
	var mesh=nearest(parts.mesh,world)
	var body=nearest(parts.body,world)
	var hits=0
	var clear_hits=0
	var profile_hits=0
	var aligned=0
	var profile=[]
	# Lexicographically increasing world X/Z across the contact. 32 m on each
	# state's own side, 32 m across. These samples do not certify a whole border.
	for d in range(0,33,4):
		var ys=[]
		for lateral in range(-16,17,4):
			var h=ray(space,world+inward*d+across*lateral,height)
			if not h.is_empty():profile_hits+=1
			ys.append(null if h.is_empty() else snappedf(h.position.y,.001))
		profile.append(ys)
	# Straight lead-in, 6 m road with 3 m clearance each side, at 1 m resolution.
	for d in range(25):
		for lateral in range(-6,7):
			var h=ray(space,world+inward*d+across*lateral,height)
			if h.is_empty():continue
			if absi(lateral)>3:
				clear_hits+=1
			else:
				hits+=1
				if absf(h.position.y-height)<.025:aligned+=1
	var state="absent" if mesh>32 and body>32 and not (profile_hits or hits or clear_hits) else "check_geometry"
	var out={"area":row.id,"to":gate.to,"local_xz":gate.xz,"outward":gate.outward,"mesh_min_m":mesh,"body_min_m":body,"profile_hits":profile_hits,"road_hits":hits,"road_at_y":aligned,"margin_hits":clear_hits,"state":state}
	if profile_hits:out.profile_y=profile
	if not gate.id in report.links:report.links[gate.id]={"world_xz":gate.world_m,"y":gate.y,"sides":[]}
	var link=report.links[gate.id]
	ck(link.y==gate.y and link.world_xz==gate.world_m,"mismatched sides "+gate.id)
	link.sides.append(out)
func feuerprobe(space,region,parts):
	var marker=region.get_node("a05_feuertiegel").global_position
	var xz=Vector2(marker.x,marker.z)
	var scan={"xyz":[marker.x,marker.y,marker.z],"mesh_min_m":nearest(parts.mesh,xz),"body_min_m":nearest(parts.body,xz),"samples":[]}
	for d in [0.,.6,2.,4.,8.,12.,16.,20.,24.,28.,32.]:
		var h=ray(space,xz-Vector2(d,0.),marker.y)
		var sample={"offset_west":d}
		if not h.is_empty():
			sample.top_y=snappedf(h.position.y,.001)
			sample.path=str(region.get_path_to(h.collider.get_parent()))
		scan.samples.append(sample)
	var gate_ray=PhysicsRayQueryParameters3D.create(marker+Vector3(-8.,1.,0.),marker+Vector3(1.,1.,0.))
	var stop=space.intersect_ray(gate_ray)
	if not stop.is_empty():
		scan.stopper=str(region.get_path_to(stop.collider.get_parent()))
		scan.stops_x=snappedf(stop.position.x,.001)
	return scan

func run():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/"):
		printerr("Use a separate XDG_DATA_HOME under /tmp/heim-test.*")
		quit(2)
		return
	var index=data("index.json")
	ck(index.id=="HW-ARV-01" and index.districts.size()==12,"plan")
	for r in index.districts:
		var id=r.id
		var row=data(id+"/region.json")
		ck(FileAccess.get_sha256(BASE+id+"/region.json")==r.sha256 and row.id==id,id+" contract digest")
		var base=Node3D.new()
		base.position=Vector3(row.origin_m[0],0.,row.origin_m[1])
		root.add_child(base)
		var src=load(BASE+id+"/bau/region.tscn")
		if not ck(src is PackedScene,id+" scene load"):
			base.free()
			continue
		var region=src.instantiate()
		if not ck(region is Node3D,id+" scene root"):
			base.free()
			continue
		ck(region.transform.is_equal_approx(Transform3D.IDENTITY),id+" root transform")
		base.add_child(region)
		await physics_frame
		await physics_frame
		var space=base.get_world_3d().direct_space_state
		var parts=inventory(region)
		var positive=false
		for a in parts.body:
			var c=a.get_center()
			var hit=ray(space,Vector2(c.x,c.z),c.y)
			if not hit.is_empty() and region.is_ancestor_of(hit.collider):
				positive=true
				break
		ck(positive and parts.mesh.size()>0,id+" collision and render positive controls")
		var summary={"mesh":parts.mesh.size(),"body":parts.body.size(),"origin_m":row.origin_m,"control":positive}
		if id=="a05" and region.has_node("a05_feuertiegel"):
			summary.feuertiegel=feuerprobe(space,region,parts)
		report.areas[id]=summary
		for gate in row.gates:gate_scan(space,row,gate,parts)
		base.free()
		await physics_frame
	ck(report.links.size()==20,"twenty links")
	var empty=0
	for k in report.links:
		var pair=report.links[k].sides
		if not ck(pair.size()==2,k+" sides"):continue
		ck(pair[0].to==pair[1].area and pair[1].to==pair[0].area and point(pair[0].outward)==-point(pair[1].outward),k+" inverse")
		for side in pair:
			if side.state=="absent":empty+=1
	print("E1 areas ",report.areas.size()," links ",report.links.size()," absent sides ",empty," failures ",errors)
	print("SEAM_REPORT ",JSON.stringify(report))
	quit(0 if errors==0 else 1)
