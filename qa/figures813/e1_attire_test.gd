extends SceneTree
# Isolated test of the actual wardrobe, including cached instances and a rebuild.
const Actor=preload("res://actors.gd")
const Cloth=preload("res://figures813/e1_attire.gd")
const Cart=preload("res://roadcart811.gd")
const Identity=preload("res://identity.gd")
var failures:=0
var checks:=0
var high:=0

func _initialize():call_deferred("run")

func ck(value:bool,label:String):
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL "+label)

func make(kind:String,role:String):
	var a=Actor.new()
	root.add_child(a)
	a.setup(kind,role)
	if role=="falk":a.life_style(5)
	return a

func inspect_mesh(obj):
	var mesh:ArrayMesh=obj.mesh
	var arr:=mesh.surface_get_arrays(0)
	var pos:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
	var norm:PackedVector3Array=arr[Mesh.ARRAY_NORMAL]
	var idx:PackedInt32Array=arr[Mesh.ARRAY_INDEX]
	high=maxi(high,idx.size()/3)
	ck(mesh.get_surface_count()==1 and mesh.surface_get_material(0)==null,"no global material")
	ck(idx.size()%3==0 and idx.size()>0 and pos.size()==norm.size(),"consistent mesh")
	var valid:=true
	for i in pos.size():
		if not pos[i].is_finite() or not norm[i].is_normalized() or pos[i].length()>1.4:
			valid=false
			break
	ck(valid,"finite normals and positions")
	for j in idx:
		if j<0 or j>=pos.size():
			valid=false
			break
	ck(valid,"index bounds")

func trim(a):return a.rig.trunk.get_node("E1Kragen")

func pair(kind:String,role:String):
	var a=make(kind,role)
	var b=make(kind,role)
	var old=make(kind,"")
	ck(old.rig.trunk.get_node_or_null("E1Kragen")==null and old.e1_model==null,"opt in")
	if role=="hero":
		var outfit=Identity.starter([0,0,0,0],Identity.clean_profile({},0))
		a.outfit(outfit)
		b.outfit(outfit)
	ck(trim(a).mesh==trim(b).mesh,"shared garment cut")
	ck(trim(a).material_override!=trim(b).material_override,"local garment material")
	inspect_mesh(trim(a))
	var wardrobe=a.e1_model.clothes
	ck(wardrobe._cloth!=b.e1_model.clothes._cloth,"local sleeve material")
	var known=trim(a)
	wardrobe.fit(a)
	ck(known==trim(a) and a.rig.trunk.find_children("E1Kragen","MeshInstance3D",false,false).size()==1,"fit once")
	var coat=known.material_override
	wardrobe.animate(a,.125,1.,true)
	ck(not coat.get_shader_parameter("fine") and coat.get_shader_parameter("wet")==1.,"reduced and rain")
	ck(trim(b).material_override.get_shader_parameter("wet")==0. and trim(b).material_override.get_shader_parameter("fine"),"dry sibling")
	var t=coat.get_shader_parameter("wind")
	wardrobe.animate(a,0.,1.,true)
	ck(coat.get_shader_parameter("wind")==t,"pause")
	wardrobe.animate(a,.125,0.,false)
	ck(coat.get_shader_parameter("fine") and coat.get_shader_parameter("wet")==0.,"back to daylight")
	if role=="falk":
		var cart=Cart.new()
		root.add_child(cart)
		cart.kit(a,true)
		var shield=a.rig.larm.get_child(-1)
		var spear=a.rig.rarm.get_child(-1)
		var start=[shield.transform,spear.transform,shield.material_override,spear.material_override]
		for i in 12:a.pose(.05,true,.3)
		ck(start==[shield.transform,spear.transform,shield.material_override,spear.material_override],"kit left intact")
		cart.free()
	if role=="hero":
		for mode in 8:
			var cfg=Identity.starter([0,0,mode,0],Identity.clean_profile({},mode%2))
			cfg.cloak=mode
			cfg.pack=mode
			cfg.head=mode
			var before=cfg.duplicate(true)
			a.outfit(cfg)
			inspect_mesh(trim(a))
			ck(a.e1_model.clothes._tail==(mode==1),"travel cloth only")
			ck(cfg==before and a.outfit_data.cloak==mode and a.outfit_data.pack==mode,"no equipment changes")
			ck(a.rig.trunk.material_override==null,"hero mount priority")
			for k in 6:a.pose(.025,k>2,.22)
			ck(trim(b).mesh!=null and trim(b).material_override.get_shader_parameter("wet")==0.,"retained sibling")
			await process_frame
	a.free()
	b.free()
	old.free()

func run():
	for row in [["man","falk"],["woman","elske"],["hero","hero"]]:
		await pair(row[0],row[1])
	ck(Cloth._patterns.size()<=16,"pattern cache limit")
	print("E2 clothing checks=",checks," failures=",failures," peak extra triangles=",high)
	quit(1 if failures>0 else 0)
