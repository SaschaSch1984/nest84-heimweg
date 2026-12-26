extends SceneTree
# Extract the exact road centreline and interrogate the E2 collider below each metre.
const Loader=preload("res://wege_e2/vorlauf.gd")
const routes={"P14":["a05_road_03","a09_e2_weg_0",8.],"P04":["a05_road_02","a06_road_01",16.],"P20":["a05_road_05","a09_e2_weg_1",14.]}
var stage
var work
var misses=0
func _initialize():call_deferred("run")
func arc(name):
	var a=name.left(3)
	var b=JSON.parse_string(FileAccess.get_file_as_string("res://arvenna/"+a+"/bau/inhalt.json"))
	var path=Curve3D.new()
	for p in b.paths:
		if p.id==name:
			var pts=p.points.duplicate()
			if a=="a05":pts.reverse()
			for q in pts:path.add_point(Vector3(q[0]+b.origin_m[0],0,q[1]+b.origin_m[1]))
	return path
func at(curve,m):
	var d=float(m)
	for i in range(1,curve.point_count):
		var a=curve.get_point_position(i-1)
		var b=curve.get_point_position(i)
		var n=a.distance_to(b)
		if d<=n:return a.lerp(b,d/n)
		d-=n
	return Vector3.ZERO
func loaded(p):
	for t in range(500):
		work.tick(p,Vector2.ZERO)
		await physics_frame
		if work.coverage(p):return true
	return false
func ray(p):
	return stage.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*2.,p-Vector3.UP*2.))
func run():
	var rows={}
	stage=Node3D.new()
	root.add_child(stage)
	for route in routes:
		var r=routes[route]
		var y=r[2]
		var prev=y
		var out=[]
		var delta=0.
		var low=INF
		var high=-INF
		var max_at=0
		var arcs=[arc(r[0]),arc(r[1])]
		work=Loader.new(stage,["a05",r[1].left(3)])
		for d in range(-300,301):
			var p=at(arcs[0 if d<0 else 1],absi(d))
			var xz=Vector2(p.x,p.z)
			if d%10==0 or not work.ready_here(xz):
				if not await loaded(xz):
					printerr("No load ",route,d)
					quit(3)
					return
			p.y=prev
			var h=ray(p)
			if h.is_empty():
				print("Missing Y ",route," ",d," ",p)
				misses+=1
				for sign_x in [-1,1]:
					for sign_z in [-1,1]:
						h=ray(p+Vector3(sign_x*.015,0,sign_z*.015))
						if not h.is_empty():break
					if not h.is_empty():break
			if h.is_empty():quit(2);return
			p.y=h.position.y
			if d>-300 and abs(p.y-prev)>delta:
				max_at=d
				delta=abs(p.y-prev)
			low=minf(p.y,low)
			high=maxf(p.y,high)
			out.append([snapped(p.x,.00001),snapped(p.y,.00001),snapped(p.z,.00001)])
			prev=p.y
		rows[route]=out
		print(route," ",out[0]," — ",out[300]," — ",out[600]," y min ",low," max ",high," max step ",delta," at ",max_at," created ",work.total_created," missing ",misses)
		work.shutdown()
	var writer=FileAccess.open(OS.get_cmdline_user_args()[0]+"/achsen.json",FileAccess.WRITE)
	writer.store_string(JSON.stringify(rows,"",true))
	writer.close()
	quit()
