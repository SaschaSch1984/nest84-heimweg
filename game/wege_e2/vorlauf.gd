extends RefCounted
## Private E2. World-grid loader derived from the E1 Wegeprobe. No region.tscn is loaded.
const MAX_IO=5
const MAX_CELLS=32
const RADIUS=137.
const HOLD=245.
const STEP_US=1800
const BASE="res://arvenna/"
var all=[]
var wanted=[]
var adjust:Callable
var loaded={}
var pending={}
var failures=[]
# Immutable lookup maps are cached per district, never live nodes or visibility.
static var districts={}
var maps=[]
var last_plan=Vector2.INF
var last_target=Vector2.INF
var quiet=false
var builds=0
var reused=0
var parent:Node3D
var peak=0
var completed=0
var unloaded=0
var max_jobs=0
var elapsed_us=0
var last_us=0
var ready_at={}
var total_created=0
var total_freed=0
var queued=0
var slices=0
var prefetch=Vector2.ZERO
var part_count=0
var over=0

var groups={}
var scope=[]
var data
var active_hour=9
static var catalogue=null
static func index_area(district,record):
	if districts.has(district):return districts[district]
	var hits={}
	var list=[]
	var team={}
	var o=Vector2(record.origin[0],record.origin[1])
	for item in record.cells:
		var gid=Vector2i(item[0],item[1])
		var key=str(item[2])
		var shift=Vector2(-3884,-896) if key=="a01_bucht" else Vector2.ZERO
		var c={"area":district,"key":key,"rect":Rect2(Vector2(gid)*256.,Vector2(256,256)),"center":o+shift,"parts":[district+"/bau/cells/"+key+".tscn"]}
		if not gid in hits:hits[gid]=[]
		hits[gid].append(c)
		if key in record.paired:team[key]=c
		list.append(c)
	districts[district]={"cells":list,"grid":hits,"team":team}
	return districts[district]
func _init(host,areas=[]):
	parent=host
	scope=areas.duplicate()
	if catalogue==null:catalogue={}
	if scope.is_empty():
		for n in range(1,13):scope.append("a%02d"%n)
	data={}
	for district in scope:
		if not catalogue.has(district):
			var record=JSON.parse_string(FileAccess.get_file_as_string("res://wege_e2/"+district+".json"))
			if not record is Dictionary or not record.has("cells"):
				failures.append("missing index "+district)
				continue
			catalogue[district]=record
		data[district]=catalogue[district]
		var index=index_area(district,data[district])
		maps.append(index.grid)
		groups.merge(index.team)
		all.append_array(index.cells)
func at_grid(cell:Vector2i):
	var found=null
	for map in maps:
		if not map.has(cell):continue
		if found==null:found=map[cell]
		else:found=found+map[cell]
	return [] if found==null else found
func time_sample(h):
	active_hour=h
	if loaded.has("a05_8_6"):
		var m=loaded["a05_8_6"].node.get_node_or_null("Strand")
		if m!=null:m.a05_hour(h)
func wake(c,item):
	if c.key!="a05_8_6":return item
	# A05's local controller must see this child at _ready; never instantiate the full district.
	var holder=Node3D.new()
	holder.name="Strand"
	holder.set_script(preload("res://arvenna/a05/bau/a05_region.gd"))
	holder.add_child(item)
	return holder
func drained():
	return pending.is_empty() and loaded.is_empty()
func coverage(p):
	for c in near(p,Vector2.ZERO):
		if not ready(c.key):return false
	return ready_here(p)
func distance(p:Vector2,r:Rect2):
	return p.distance_to(p.clamp(r.position,r.end))
func near(p:Vector2,vel:Vector2):
	prefetch=p+(vel*3.).limit_length(190.)
	var r=Rect2(p,Vector2.ZERO).expand(prefetch).grow(RADIUS+1)
	var first=Vector2i((r.position/256.).floor())
	var last=Vector2i((r.end/256.).floor())
	var order={}
	var candidates=[]
	for i in range(first.x,last.x+1):
		for j in range(first.y,last.y+1):
			for c in at_grid(Vector2i(i,j)):
				if c.key in order:continue
				var d=distance(p,c.rect)
				var prediction=distance(prefetch,c.rect)
				if minf(d,prediction)<=RADIUS:
					order[c.key]=minf(d,prediction+32.)
					candidates.append(c)
	if candidates.any(func(c):return groups.has(c.key)):
		for c in groups.values():
			if order.has(c.key):continue
			order[c.key]=distance(p,c.rect)
			candidates.append(c)
	candidates.sort_custom(func(a,b):return order[a.key]<order[b.key] if order[a.key]!=order[b.key] else a.key<b.key)
	if candidates.size()>MAX_CELLS:
		failures.append("density exceeds window")
		candidates.resize(MAX_CELLS)
	return candidates
func mark(active):
	wanted=active
	for s in loaded.values():s.keep=false
	for c in active:
		if c.key in loaded:loaded[c.key].keep=true
func ensure(c):
	if c.key in loaded:return true
	if loaded.size()>=MAX_CELLS:return false
	var node=Node3D.new()
	node.name=c.key
	node.position=Vector3(c.center.x,0,c.center.y)
	node.visible=false
	parent.add_child(node)
	loaded[c.key]={"node":node,"record":c,"next":0,"keep":true,"next_file":0,"dead":false}
	peak=maxi(peak,loaded.size())
	return true
func release_piece(p,force=false):
	var best=null
	var far=-1.
	for a in loaded.values():
		if a.keep:continue
		var d=distance(p,a.record.rect)
		if d>far and (d>HOLD or force or a.dead):
			far=d
			best=a
	if best==null:return false
	var k=best.record.key
	if not best.dead:
		ready_at.erase(k)
		best.node.visible=false
		best.dead=true
	if best.next>0:
		best.node.get_child(best.next-1).free()
		best.next-=1
		total_freed+=1
	if best.next==0:
		best.node.free()
		loaded.erase(k)
		unloaded+=1
	return true

func fail_cell(a,msg):
	failures.append(a.record.key+" "+msg)
	a.dead=true
	a.keep=false
	ready_at.erase(a.record.key)
func pump_io():
	# For stale operations, drain the finished resource without ever spawning it.
	for file in pending.keys():
		var op=pending[file]
		var status=ResourceLoader.load_threaded_get_status(file)
		if status==ResourceLoader.THREAD_LOAD_IN_PROGRESS:continue
		var a=loaded.get(op.key)
		var fresh=a!=null and a.node.get_instance_id()==op.serial and not a.dead
		if status!=ResourceLoader.THREAD_LOAD_LOADED:
			pending.erase(file)
			if fresh:fail_cell(a,"read failed "+file)
			continue
		if fresh and a.keep and a.next<op.index:continue
		var sc=ResourceLoader.load_threaded_get(file)
		pending.erase(file)
		if not fresh or a.next>op.index:continue
		if not a.keep:
			a.next_file=mini(a.next_file,op.index)
			continue
		if not sc is PackedScene:
			fail_cell(a,"invalid type "+file)
			continue
		var item=sc.instantiate()
		if not item is Node3D:
			if item!=null:item.free()
			fail_cell(a,"invalid root")
			continue
		if adjust.is_valid() and not adjust.call(op.key,item):
			item.free()
			fail_cell(a,"unsafe gate")
			continue
		var active=wake(a.record,item)
		a.node.add_child(active)
		if a.record.key=="a05_8_6":active.a05_hour(active_hour)
		a.next+=1
		total_created+=1
		if a.next==a.record.parts.size():
			ready_at[op.key]=Engine.get_physics_frames()+2
			a.node.visible=true
			completed+=1
		return true
	return false
func request_next():
	var missing=false
	for c in wanted:
		if not ensure(c):
			missing=true
			break
		var a=loaded[c.key]
		if a.dead:
			# A turn back during incremental retirement preserves the remaining prefix.
			if not failures.is_empty():continue
			a.dead=false
			a.next_file=a.next
		a.next_file=a.next
		while a.next_file<c.parts.size() and (BASE+c.parts[a.next_file]) in pending:
			a.next_file+=1
		if a.next_file>=c.parts.size():continue
		var path=BASE+c.parts[a.next_file]
		if ResourceLoader.load_threaded_request(path,"PackedScene",false,ResourceLoader.CACHE_MODE_REUSE)!=OK:
			fail_cell(a,"request failed")
			continue
		pending[path]={"key":c.key,"index":a.next_file,"serial":a.node.get_instance_id()}
		a.next_file+=1
		queued+=1
		max_jobs=maxi(max_jobs,pending.size())
		return true
	if missing:return release_piece(caret,true)
	return false
var caret=Vector2.ZERO
func finish_tick(begin,n):
	part_count=n
	slices+=1
	last_us=Time.get_ticks_usec()-begin
	elapsed_us+=last_us
	if last_us>STEP_US:over+=1
func tick(p:Vector2,vel:Vector2,chosen=null,drain=false):
	var begin=Time.get_ticks_usec()
	caret=p
	# Replan after at most two metres, immediately on a turn, an explicit
	# selection or a flush. Coverage & the next physical step still have guards.
	var target=p+(vel*3.).limit_length(190.)
	if chosen==null and not drain and last_plan.distance_squared_to(p)<4. and last_target.distance_squared_to(target)<4.:
		reused+=1
		if quiet:
			finish_tick(begin,0)
			return
	else:
		last_plan=p if chosen==null and not drain else Vector2.INF
		last_target=target
		quiet=false
		builds+=1
		mark(near(p,vel) if chosen==null else chosen)
	var n=0
	var freed_at_start=total_freed
	for k in range(32):
		if total_freed-freed_at_start>=1:break
		if not failures.is_empty():break
		if k>0 and Time.get_ticks_usec()-begin>=STEP_US:break
		if k==0 and release_piece(p,drain):continue
		if pending.size()<MAX_IO and request_next():continue
		if pump_io():
			n+=1
			if n>=1:break
			continue
		if release_piece(p,drain):continue
		break
	if n==0 and pending.is_empty() and total_freed==freed_at_start and failures.is_empty() and chosen==null and not drain:
		quiet=true
		for c in wanted:
			if not ready_at.has(c.key):
				quiet=false
				break
		if quiet:
			for a in loaded.values():
				if not a.keep and (a.dead or distance(p,a.record.rect)>HOLD):
					quiet=false
					break
	finish_tick(begin,n)
func ready(key):
	return ready_at.has(key) and Engine.get_physics_frames()>=ready_at[key]
func ready_here(p):
	# A loaded rectangle is not a floor test or a gate permission.
	var found=false
	for c in at_grid(Vector2i((p/256.).floor())):
		if distance(p,c.rect)<=.01:
			if not ready(c.key):return false
			found=true
	return found
func shutdown():
	for file in pending:
		# Only on app shutdown can the last request block.
		ResourceLoader.load_threaded_get(file)
	pending.clear()
	for a in loaded.values():a.node.free()
	loaded.clear()
	ready_at.clear()
