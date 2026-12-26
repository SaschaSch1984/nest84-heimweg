extends SceneTree
class Mock:
	var world=Node3D.new()
	var light=DirectionalLight3D.new()
	var skyenv=Environment.new()
	var hero=Node3D.new()
	var cam=Camera3D.new()
	var room=""
	var a=Vector2.ZERO
	var s={"tempo":60,"weather_epoch":0.0,"hour":9.0,"day":1,"weather":1,"shadow":false}
	var worldbook
	var life86
	var polish
	var enabled=true
	var snow=false
	var thunder=0
	var sky
	func _init(cls):
		worldbook=self
		life86=self
		polish=self
		world.add_child(hero)
		world.add_child(cam)
		world.add_child(light)
		skyenv.sky=Sky.new()
		skyenv.sky.sky_material=ProceduralSkyMaterial.new()
		sky=cls.new()
		sky.g=self
		sky.setup()
		sky.apply()
	func clear():
		sky.g=null
		sky=null
		worldbook=null
		life86=null
		polish=null
		world.free()
	func depart(_h):pass
	func arrive():pass
	func apply():pass
	func winter():return snow
	func dungeon():return false
	func snd(_key):thunder+=1
	func v3(p,y):return Vector3(p.x,y,p.y)
	func flat(p):return Vector2(p.x,p.z)
	func solid(c):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=c
		return mat
	func mode(idx):
		snow=idx==1
		s.weather=[1,1,3,1,0,1][idx]
		room=["","","","hof","","tavern"][idx]
		sky.apply()
func _initialize():call_deferred("run")
func run():
	var a=Mock.new(preload("res://sky_check.gd"))
	var b=Mock.new(preload("res://neu_check.gd"))
	var checked=0
	var diffs=0
	for k in 6:
		for m in [a,b]:m.mode(k)
		for i in 240:
			var dt=[1./60.,1./35.,.025,0.,.04,.15,.062][i%7]
			for m in [a,b]:
				m.sky.capture.clear()
				m.sky.tick(dt)
			checked+=a.sky.capture.size()
			if var_to_bytes(a.sky.capture)!=var_to_bytes(b.sky.capture) or var_to_bytes(a.sky.drops)!=var_to_bytes(b.sky.drops):
				diffs+=1
			for key in ["winter","wind","sunlight"]:
				if a.sky.mist.get_shader_parameter(key)!=b.sky.mist.get_shader_parameter(key):diffs+=1
			if (a.sky.rain.multimesh.mesh==a.sky.fine_drop)!=(b.sky.rain.multimesh.mesh==b.sky.fine_drop):diffs+=1
			if diffs or a.sky.rng.state!=b.sky.rng.state or a.sky.rain.visible!=b.sky.rain.visible or a.s!=b.s or a.thunder!=b.thunder or a.sky.lightning!=b.sky.lightning or a.sky.wait!=b.sky.wait:
				print("FAIL ",k," ",i)
				quit(3)
				return
	if checked!=748800:
		print("FAIL count")
		quit(6)
		return
	print("EQUAL ",checked," transforms, ",a.thunder," thunder, ",a.sky.rng.state," RNG, 1440 steps")
	a.clear()
	b.clear()
	a=Mock.new(preload("res://sky.gd"))
	b=Mock.new(preload("res://neu.gd"))
	for k in 3:
		for m in [a,b]:
			m.mode(k)
			for i in 70:m.sky.tick(1./60.)
		var t=[[],[]]
		for group in 20:
			for order in 2:
				var slot=(order+group)%2
				var m=[a,b][slot]
				var start=Time.get_ticks_usec()
				for i in 75:m.sky.tick(1./60.)
				t[slot].append((Time.get_ticks_usec()-start)/75.)
		for i in 2:
			print(k," ",i," ",t[i])
			t[i].sort()
			print("microseconds ",["rain","snow","storm"][k]," ",["before","after"][i]," median ",(t[i][9]+t[i][10])/2," p95batch ",t[i][18])
		if a.sky.drops!=b.sky.drops or a.sky.rng.state!=b.sky.rng.state:
			print("FAIL benchmark")
			quit(4)
			return
	a.clear()
	b.clear()
	quit()
