extends SceneTree
# CPU time of the streaming controller only, identical 60 Hz trajectory with no renderer.
const Loader=preload("res://wege_e2/vorlauf.gd")
func _initialize():call_deferred("run")
func report(name,s):
	s.sort()
	var count=s.size()
	print(name," n=",count," mean_us=",snappedf(float(s.reduce(func(a,b):return a+b,0))/count,.001)," p50_us=",s[count/2]," p95_us=",s[ceili(.95*count)-1]," max_us=",s[-1])
func run():
	var host=Node3D.new()
	root.add_child(host)
	var init=[]
	var w
	for i in 16:
		var t=Time.get_ticks_usec()
		w=Loader.new(host,["a05","a09"])
		var step=Time.get_ticks_usec()-t
		if i==0:print("cold_us=",step)
		else:init.append(step)
		if i<15:w.shutdown()
	report("open",init)
	var axis=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("AXIS"))).P14
	var pts=PackedVector2Array()
	for row in axis:pts.append(Vector2(row[0],row[2]))
	var p=pts[0]
	for k in 1600:
		w.tick(p,Vector2.ZERO)
		await physics_frame
		if w.coverage(p):break
	if not w.coverage(p):quit(2);return
	var idle=[]
	for i in 3600:
		w.tick(p,Vector2.ZERO)
		idle.append(w.last_us)
	report("idle",idle)
	for lap in 2:
		var ticks=[]
		var delta=[]
		var blocked=0
		var prev=p
		var add=w.total_created
		var sub=w.total_freed
		for i in range(9001):
			var d=600.-absf(600.-i/7.5)
			var j=mini(599,floori(d))
			p=pts[j].lerp(pts[j+1],d-j)
			var before=w.total_created+w.total_freed
			w.tick(p,(p-prev)*60.)
			prev=p
			ticks.append(w.last_us)
			if w.total_created+w.total_freed!=before:delta.append(w.last_us)
			if not w.ready_here(p):blocked+=1
			if i%4==0:await physics_frame
		print("lap=",lap," blocked=",blocked," add=",w.total_created-add," sub=",w.total_freed-sub," peak=",w.peak," jobs=",w.max_jobs)
		if blocked or not w.failures.is_empty() or w.peak>32 or w.max_jobs>5:quit(3);return
		report("tick",ticks)
		report("change",delta)
	w.shutdown()
	host.free()
	quit()
