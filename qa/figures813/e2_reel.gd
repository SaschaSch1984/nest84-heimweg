extends SceneTree
# Controlled animation study on Mirror.stage. Render both trees with --fixed-fps 24.
# Requires a disposable /tmp/heim-test.* profile and an empty output folder.
const Actor=preload("res://actors.gd")
const Mirror=preload("res://mirror.gd")
const Cart=preload("res://roadcart811.gd")
const Driver=preload("res://figures813/motion.gd")
const Identity=preload("res://identity.gd")
const DT=1./24.
var hero
var room=""
var a=Vector2.ZERO
var menu=""
var near=""
var npcs={}
var s={"outdoor_detail":true,"hour":9.14,"weather":0,"day":1}
var polish={"environment":{"wetness":0.0}}
var stage
var cam
var path=""
var altered:=false
var frame:=0
var log_file

func _initialize():call_deferred("run")

func roll(index:int):
	var id=["hero","bridge811","tailor814","smith","travelling811"][index]
	var actor
	if index==0:
		actor=hero
		actor.outfit(Identity.starter([1,7,7,1],Identity.preset(1)))
	else:
		var kind=["hero","man","woman","smith","man"][index]
		actor=Actor.new()
		stage.add_child(actor)
		if altered:actor.call("setup",kind,["hero","falk","elske","person","person"][index])
		else:actor.setup(kind)
		if index==1:
			actor.life_style(5)
			var cart=Cart.new()
			stage.add_child(cart)
			cart.kit(actor,true)
		if index==4:actor.life_style(11)
	actor.clock=.492
	actor.rotation.y=PI
	actor.figures813=Driver.new()
	actor.figures813.attach(self,actor)
	actor.figures813.tag(id,actor.kind)
	actor.pose(0.,false,0.)
	menu=""
	near=""
	var distance=0.
	for j in 72:
		var t=j/71.
		var speed=0.
		var y=.943
		var z=3.63
		var yaw=.35
		cam.fov=33.
		match index:
			0:
				speed=1.53+1.6*smoothstep(.43,.64,t)
				yaw=2.91-1.42*smoothstep(.0,1.,t)
				actor.locomotion(DT,Vector2.DOWN*speed*DT,PI,Vector2.ZERO)
			1:
				speed=1.42*(1.-smoothstep(.285,.431,t))
				yaw=.78-.43*smoothstep(.19,.97,t)
				if t>.405:
					menu="dialog"
					near=id
			2:
				y=1.49
				z=2.43
				cam.fov=19.
				yaw=.48-.55*smoothstep(.0,.95,t)
				menu="dialog"
				near=id
			3:
				y=1.22
				z=2.64
				yaw=-.73+.39*t
			4:
				y=1.22
				z=2.73
				yaw=.65-.63*t
		distance+=speed*DT
		actor.position.z=distance
		if index!=0:hero.position=actor.position+Vector3(.51*sin(4.*t),0.,1.61)
		actor.pose(DT,speed>0.,0.)
		cam.position=actor.position+Vector3(z*sin(yaw),y+.235,z*cos(yaw))
		cam.look_at(actor.position+Vector3.UP*y)
		stage.render_target_update_mode=SubViewport.UPDATE_ONCE
		await process_frame
		await RenderingServer.frame_post_draw
		var img=stage.get_texture().get_image()
		if img==null or img.save_jpg(path.path_join("%04d.jpg"%frame),.966)!=OK:
			push_error("Missing movie frame")
			quit(1)
			return
		log_file.store_line(JSON.stringify([frame,id,str(actor.position),str(cam.global_transform),cam.fov,actor.step,menu,near]))
		frame+=1
	actor.figures813.release()
	if index==0:actor.visible=false
	else:actor.free()

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	path=OS.get_environment("E2_REEL")
	if not temp.begins_with("/tmp/heim-test.") or not OS.get_user_data_dir().begins_with(temp+"/") or DisplayServer.get_name()=="headless" or path=="" or DirAccess.dir_exists_absolute(path):
		quit(3)
		return
	DirAccess.make_dir_recursive_absolute(path)
	log_file=FileAccess.open(path.path_join("frames.jsonl"),FileAccess.WRITE)
	seed(1681603)
	altered=FileAccess.file_exists("res://figures813/e1_model.gd")
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var mirror=Mirror.new()
	mirror.h=root
	stage=mirror.stage(Vector2i(640,640))
	stage.msaa_3d=Viewport.MSAA_2X
	stage.transparent_bg=false
	cam=stage.get_node("Lens")
	cam.environment.background_color=Color("213541")
	mirror.lights(stage,0)
	hero=stage.get_node("Model")
	for i in 5:await roll(i)
	print("REEL ",RenderingServer.get_video_adapter_name()," frames=",frame)
	log_file.close()
	stage.free()
	quit(0 if frame==360 else 1)
