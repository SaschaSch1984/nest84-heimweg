extends SubViewport
## A small independent camera for the currently selected bond or army file.
var globe
var model
var mount
var root
var lens
var yaw=.57
var age=0.
func setup(game):
	globe=game
	own_world_3d=true
	transparent_bg=true
	size=Vector2i(610,484)
	msaa_3d=Viewport.MSAA_2X
	render_target_update_mode=SubViewport.UPDATE_ALWAYS
	globe.hud.add_child(self)
	lens=Camera3D.new()
	add_child(lens)
	lens.current=true
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dfdfff")
	env.ambient_light_energy=.39
	lens.environment=env
	for light in [[Vector3(-32.,25.,0.),"ffeacf",.85],[Vector3(-20.,155.,0.),"b9dfff",.8],[Vector3(-15.,-48.,0.),"aca3ff",.37]]:
		var lum=DirectionalLight3D.new()
		add_child(lum)
		lum.rotation_degrees=light[0]
		lum.light_color=Color(light[1])
		lum.light_energy=light[2]
func show_oath(ledger,pet,unit,leader,evo):
	if is_instance_valid(root):
		root.hide()
		root.queue_free()
	root=Node3D.new()
	add_child(root)
	mount=null
	if unit>=0:
		model=ledger._model(unit,root,leader)
		if unit==10:
			mount=ledger._steed(root)
			model.position.y=.595
			ledger._seat(model,false)
	else:
		var id=pet.id if pet!=null else 105
		var tpl=globe.pacts._data(id)
		var k=id%15 if id>0 else 13
		var tier=3 if k==14 else (2 if k>=12 else (1 if k>=10 else 0))
		model=ledger.Body.new()
		root.add_child(model)
		model.create(tpl[1],id,globe.battle.COLORS[tpl[3]],tier,false,null,evo if evo>=0 else (pet.form if pet!=null else 0),pet.kit if pet!=null else 0,globe.codex.evo.active(id) if pet!=null else 0)
	age=.6
	root.rotation.y=PI+yaw
	# Frame rotated meshes in camera space, including high antlers and wings.
	model.animate(.0,false,.0,.6,1.)
	var bounds=null
	for actor in [model,mount]:
		if not is_instance_valid(actor):continue
		for ob in actor.rig.values():
			if ob is MeshInstance3D and ob.mesh!=null:
				var region=ob.global_transform*ob.mesh.get_aabb()
				bounds=region if bounds==null else bounds.merge(region)
	var center=bounds.get_center()
	var height=maxf(bounds.size.x*.853,maxf(bounds.size.y,bounds.size.z*.56))
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.size=height*1.25+.12
	lens.position=center+Vector3(0.,1.4,8.)
	lens.look_at(center)
func _process(d):
	if not is_instance_valid(globe) or globe.menu!="legion":
		queue_free()
		return
	if is_instance_valid(model):
		age+=d
		root.rotation.y=PI+yaw+.09*sin(age)
		model.animate(minf(d,.06),false,0.,age,1.)
		if mount!=null:
			globe.legion._seat(model,false)
			mount.pose(d,false,.0)
