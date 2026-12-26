extends SceneTree
var count:=0
func _initialize():call_deferred("run")
func run():
	var actor=load("res://actors.gd")
	var identity=load("res://identity.gd")
	var b=actor.new()
	root.add_child(b)
	b.setup("hero")
	for i in 8:
		for j in 3:
			var p=identity.preset(j)
			p.haircut=(i+j)%6
			p.sex=(i+j)%2
			p.folk=(i+j)%8
			p.aspect=j
			p.height=(i+j)%5
			p.shoulder=(i*2+j)%5
			var data=identity.starter([i,i,i,j],p)
			for k in actor.CLOTHING:
				data[k]=i if k!='pouch' else mini(i,6)
			data.armor=(i+j)%5
			data.weapon=(i+j)%6
			b.outfit(data)
			b.saddle(true)
			for l in range(5):b.pose(.04,true,.2*l)
			b.saddle(false)
			for l in range(5):b.pose(.04,true,.2*l)
			print('kit ',i,' profile ',j,' vertices ',validate(b))
			await process_frame
	for id in ["mira","jorin"]:
		b=actor.new()
		root.add_child(b)
		b.setup(id)
		for j in 100:b.pose(.1,j>50,0.)
		print(id, ' vertices ',validate(b))
	print('valid parts=',count)
	quit()
func validate(actor):
	var total=0
	for part in actor.rig.values():
		if not (part is MeshInstance3D):continue
		assert(part.global_transform.is_finite())
		var arrays=part.mesh.surface_get_arrays(0)
		total+=arrays[Mesh.ARRAY_VERTEX].size()
		for p in arrays[Mesh.ARRAY_VERTEX]:assert(p.is_finite())
		for n in arrays[Mesh.ARRAY_NORMAL]:assert(n.is_finite() and n.length()>.91)
		count+=1
	return total
