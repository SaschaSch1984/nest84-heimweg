extends SceneTree
const Gate=preload("res://ost/osttor.gd")
class Loader extends "res://wege_e2/vorlauf.gd":
	func wake(c,item):
		Gate.unlock(item)
		return super.wake(c,item)
const Axis=preload("res://ost/achse.gd")
var stage
var work
var route=Axis.new(true)
func _initialize():call_deferred("run")
func loaded(p):
	for t in range(500):
		work.tick(p,Vector2.ZERO)
		await physics_frame
		if work.coverage(p):return true
	return false
func ray(p):
	return stage.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.48,p-Vector3.UP*.48))
func run():
	var filename=OS.get_cmdline_user_args()[0]+"/rays.csv"
	var out=FileAccess.open(filename,FileAccess.WRITE)
	stage=Node3D.new()
	root.add_child(stage)
	work=Loader.new(stage,["a05","a06"])
	var d=196.
	var previous=9.2571
	var loaded_at=-100.
	var missed=0
	var samples=0
	while d<=Axis.LENGTH:
		var base=route.xz(d)
		if d-loaded_at>60. or not work.ready_here(base):
			if not await loaded(base):printerr("load fail ",d," ",base);quit(2);return
			loaded_at=d
		var ys=[d]
		for frac in [0.,-1.,1.,-.5,.5]:
			var xz=route.xz(d,frac*route.width(d))
			var p=Vector3(xz.x,previous,xz.y)
			var h=ray(p)
			if h.is_empty():
				missed+=1
				printerr("missing ",d," ",p)
				var probes=[]
				for i in [-1,1]:
					for j in [-1,1]:
						h=ray(p+Vector3(i*.01,0,j*.01))
						if not h.is_empty():probes.append(h.position.y)
				if probes.is_empty():quit(2);return
				ys.append(snappedf(probes.reduce(func(x,y):return x+y,0.)/probes.size(),.00001))
			else:ys.append(snappedf(h.position.y,.00001))
			if frac==0.:previous=ys[1]
		out.store_csv_line(PackedStringArray(ys))
		samples+=1
		if d==Axis.LENGTH:break
		d=minf(Axis.LENGTH,d+(.0625 if d<240. or d>=15775. else 1.))
	out.close()
	print("AXIS samples=",samples," raycasts=",samples*5," missing=",missed," cells=",work.total_created," max_active=",work.peak)
	work.shutdown()
	quit()
