extends SceneTree
# Isolated previews exercise the in-game meshes directly. No save or gameplay state.
const Actor=preload("res://actors.gd")
const Identity=preload("res://identity.gd")
const Cart=preload("res://roadcart811.gd")
var cart
var checks:=0
var failures:=0
var cam:Camera3D
var display:Node3D
var profiles=[{"portrait":Identity.preset(0),"hair":4,"skin":0,"style":0,"cloak":1,"pack":1,"shirt":1,"legs":1,"boots":1},{"portrait":Identity.preset(3),"hair":7,"skin":1,"style":1,"shirt":1,"cloak":1,"armor":1,"belt":1,"boots":1,"legs":1,"cape_color":1}]
func _initialize():call_deferred("run")
func ck(b,what):
	checks+=1
	if not b:
		failures+=1
		printerr("FAIL ",what)
func light(dir:Vector3,colour:Color,value:float):
	var lamp=DirectionalLight3D.new()
	root.add_child(lamp)
	lamp.look_at(dir)
	lamp.light_color=colour
	lamp.light_energy=value
func actor(id:String,look:int=0):
	var model=Actor.new()
	display.add_child(model)
	model.setup(id)
	if id=="hero":model.outfit(profiles[look])
	elif look>0:model.life_style(look)
	model.clock=3.0
	model.pose(0.,false,0.)
	return model
func line(label:String,models:Array,height:float,heading:float=0.):
	var width=height*16./9.
	var i=0
	for data in models:
		var model=actor(data[0],data[1])
		if data.size()>3:
			var before=model.rig.trunk.get_child_count()
			if data[3]=="trade":cart.guild_chain(model)
			else:cart.kit(model,data[3]=="watch")
			if data[3]=="watch":
				for part in ["head","rarm","larm"]:
					ck(model.rig[part].get_child_count()==1,"guard "+part)
			else:ck(model.rig.trunk.get_child_count()==before+1,"travel pack or trade seal")
		probe(model)
		var text=""
		var count=0
		for k in model.rig:
			if not model.rig[k] is MeshInstance3D:continue
			var n=model.rig[k].mesh.surface_get_array_len(0)
			count+=n
			if k in ["trunk","head"]:text+=k+" "+str(n)+" "
		print(model.mesh_key.left(12)," ",count," vertices ",text)
		model.rotation.y=heading+data[2]
		model.position.x=width*(.5-(i+.5)/models.size())
		if height<1.6:
			var p=model.rig.head.global_position.y+.22*model.rig.head.global_basis.y.length()
			model.position.y=-p+height*.09
		elif height<2.1:model.position.y=-1.
		else:model.position.y=-.945
		i+=1
	cam.size=height
	var dir=OS.get_environment("SHOTS")
	if DisplayServer.get_name()!="headless" and dir!="":
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var path=dir.path_join(OS.get_environment("PORTRAIT_PREFIX")+label+".png")
		ck(root.get_texture().get_image().save_png(path)==OK,label)
	for child in display.get_children():child.free()
func probe(model):
	var head=model.rig.head.mesh
	var id=model.kind
	ck(head.get_surface_count()==1,id+" single head mesh")
	ck(head.surface_get_material(0)==Actor.portrait812,id+" shared material")
	ck(model.rig.trunk.mesh.surface_get_material(0)==Actor.tailoring812,id+" woven cloth")
	var data=head.surface_get_arrays(0)
	var markers=data[Mesh.ARRAY_TEX_UV]
	ck(markers!=null,id+" details present")
	if markers==null:return
	ck(markers.size()==data[Mesh.ARRAY_VERTEX].size(),id+" aligned contour")
	var eye=[0,0]
	var hair=0
	var skin=0
	for i in markers.size():
		var marker=markers[i]
		if not marker.is_finite():ck(false,id+" invalid UV")
		if marker.x>5.5:
			eye[0 if data[Mesh.ARRAY_VERTEX][i].x<0. else 1]+=1
			if absf(marker.x-6.)>.048:ck(false,id+" excessive blink")
		elif marker.x>1.5:hair+=1
		elif marker.x>.5:skin+=1
	ck(eye[0]>300 and eye[0]==eye[1],id+" eyelids")
	ck(hair>500 and skin>500,id+" fibers and skin")
	var before=hash(markers)
	model.pose(.15,true,.4)
	ck(hash(head.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV])==before,id+" no mesh mutation")
	model.clock=3.
	model.pose(0.,false,0.)

func run():
	seed(812)
	cart=Cart.new()
	root.add_child(cart)
	root.msaa_3d=Viewport.MSAA_4X
	cam=Camera3D.new()
	root.add_child(cam)
	cam.position=Vector3(0,.01,-3.)
	cam.look_at(Vector3.ZERO)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.current=true
	var sky=Environment.new()
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("21313e")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("b8cbdf")
	sky.ambient_light_energy=.61
	cam.environment=sky
	light(Vector3(-.69,-.61,1.),Color("ffebd4"),1.28)
	light(Vector3(.5,-.35,-1.),Color("b7d5ff"),1.62)
	display=Node3D.new()
	root.add_child(display)
	await line("Gesichter",[["hero",0,.26],["mira",0,-.08],["hero",1,-.38]],.85)
	await line("Menschen",[["man",5,-.22],["woman",8,.13],["grandpa",3,.35]],.84)
	await line("Abenteurer",[["hero",0,.28],["ally2",0,.16],["hero",1,-.24],["ally1",0,-.45]],2.12)
	await line("Marktvolk",[["father",8,.32],["man",5,.15],["woman",6,-.07],["grandma",3,-.24]],2.12)
	await line("Reisende",[["hero",0,.45],["hero",1,-.25]],2.12,PI)
	await line("Weggefaehrten",[["man",5,-.87,"watch"],["woman",6,.21,"trade"],["father",8,.13,"watch"],["ally2",0,2.77,"pack"]],2.42)
	ck(checks>100,"all portraits inspected")
	print("PEOPLE812 checks=",checks," failures=",failures)
	quit(1 if failures>0 else 0)
