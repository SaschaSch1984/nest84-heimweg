extends SceneTree
# Isolated call of the unmodified 0.8.16 location visitor. Never load a campaign.
class A06Host extends Node:
	var s = {"hour":9,"day":1,"outdoor_detail":true,"shadow":false}
	var hud = {"size":Vector2i(800,480)}
	var world = {"visible":true}

var site = preload("res://ort_e1.gd").new()
var info: Dictionary
var step := 0
var route := []
var frames := 0
var cells := {}
var previous := Vector2i.ZERO
var changes := 0
var checks := 0
var fatal := false
var space: PhysicsDirectSpaceState3D
const BASE = "res://arvenna/a06/bau/"
func _initialize():
	call_deferred("begin")
func begin():
	var host = A06Host.new()
	root.add_child(host)
	info = JSON.parse_string(FileAccess.get_file_as_string(BASE+"inhalt.json"))
	if not site.start(host,JSON.parse_string(FileAccess.get_file_as_string("res://arvenna/a06/region.json")),info):
		fail("ort_e1.start")
		return
	await physics_frame
	await physics_frame
	space = site.feet.get_world_3d().direct_space_state
	print("ort_e1.start OK, cells ",info.cells.size())
	if OS.get_cmdline_user_args().has("a06_profile"):
		measure()
		return
	for y in [23.99,27.0]:
		var h = ground(-649,-1518,y+1.0,y-1.0)
		print("Y ",h," ",site.read_at(Vector3(-649,y,-1518)))
		if absf(h-y)>.002:
			fail("level")
			return
	var roads = {}
	for r in info.paths:
		roads[r.id] = r.points.duplicate(true)
	var west = roads.a06_road_01.slice(0,8)
	var east = roads.a06_road_01.slice(7)
	var north = roads.a06_road_02
	var south = roads.a06_road_03
	west[0][0]+=0.6
	east[-1][0]-=0.6
	north[-1][1]+=0.6
	south[-1][1]-=0.6
	west.reverse()
	route = [[-640,-1499],[-640,-1518],[-649,-1518,"a06_zimmer"],[-640,-1518],[-640,-1499],[-650,-1499],[-650,-1519,"a06_laden"],[-650,-1499],[-630,-1499],[-630,-1519,"a06_web"],[-630,-1499],[-640,-1499]]
	route += west
	west.reverse()
	var tour = [[-2716,512],[-2716,493],[-2716,512],[-2688,512],[-2688,505,"a06_aushang"],[-2688,512],[-2678,512],[-2678,520,"a06_anzeigen"],[-2678,512],[-2662,512],[-2662,490],[-2662,512]]
	west = west.slice(0,4)+tour+west.slice(5)
	route += west
	route += route.slice(1,5)
	route += north
	north.reverse()
	route += north
	route += east.slice(0,3)
	route += [[1628,1408],[1628,1387],[1628,1408],[1664,1408],[1664,1385,"a06_muehle"],[1664,1408],[1698,1408],[1698,1384],[1698,1408],[1664,1408]]
	route += south
	south.reverse()
	route += south
	route += east.slice(3)
	east.reverse()
	route += east
	while not fatal and step<route.size():
		await physics_frame
		for i in 180:
			if fatal or step>=route.size():break
			walk()
	if not fatal:
		print("A06 PASS checkpoints ",step," changes ",changes," distinct ",cells.size()," move calls ",checks)
		quit()
func ground(x,z,top=100.,bottom=-5.) -> float:
	var q = PhysicsRayQueryParameters3D.create(Vector3(x,top,z),Vector3(x,bottom,z))
	q.exclude = [site.feet.get_rid()]
	var hit = space.intersect_ray(q)
	return -999.0 if hit.is_empty() else hit.position.y
func measure():
	var source = FileAccess.open(OS.get_cmdline_user_args()[-1],FileAccess.READ)
	var f = FileAccess.open("user://a06_rays.txt",FileAccess.WRITE)
	source.get_line()
	var misses = 0
	var n = 0
	while source.get_position()<source.get_length():
		var a = source.get_line().split(";")
		if a.size()<9:continue
		var x = float(a[6])
		var z = float(a[7])
		var h = ground(x,z)
		if h<0:
			for alt in [65.,80.,56.,50.,42.,40.5,39.,70.,90.,101.]:
				h = ground(x,z,alt,0.)
				if h>0:break
		if h<0:
			misses+=1
			var inside = ground(x-(.002 if a[0]=="E" else 0.),z-(.002 if a[0]=="S" else 0.))
			if inside<0:print("Interior gap ",a)
		f.store_line("%.5f"%h)
		n+=1
	f.close()
	print(n," profile samples, misses ",misses)
	quit()
func fail(msg):
	printerr("FAIL ",msg," step ",step," pos ",site.feet.position if site.feet else null)
	fatal=true
	quit(1)
func walk():
	var target = route[step]
	var p = site.feet.position
	var v = Vector2(target[0]-p.x,target[1]-p.z)
	var grid = Vector2i(floori((14848+p.x)/256),floori(p.z/256))
	if grid!=previous:
		changes+=1
		cells[grid]=true
		previous=grid
	if v.length()<.085 and site.feet.is_on_floor():
		var id = site.scene.a06_near(p)
		print(step," ",p," ",id)
		if target.size()>2 and (id!=target[2] or site.read_at(p).is_empty()):
			fail("interaction")
		step+=1
		frames=0
		return
	frames+=1
	checks+=1
	var precision = (absf(p.x+640)<35 and absf(p.z+1518)<42) or (absf(p.x+2688)<45 and absf(p.z-512)<45) or (absf(p.x-1664)<45 and absf(p.z-1408)<45)
	site.move(1./60.,v.normalized(),minf(v.length()*60.,5. if precision else 72.))
	if frames>13000 or site.message!="" or site.feet.position.y<14:
		fail(str(target))
