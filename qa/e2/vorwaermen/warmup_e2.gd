extends RefCounted
# Optional einmal im Ladebild. Kamera muss zu einem zeichnenden Viewport gehören.
# Die aufrufende Stelle blendet dessen Textur für mindestens zwei Bilder aus.
# Leichtgewichtige Materialien weiter halten, am Ende des Viewports mit ihm freigeben.
static func mount(camera: Camera3D, rain_mesh: Mesh = null) -> Node3D:
	if DisplayServer.get_name() == "headless" or not is_instance_valid(camera):
		return null
	var root := Node3D.new()
	root.name = "E2Materialprobe"
	camera.add_child(root)
	var label := Label3D.new()
	label.text = "A"
	label.pixel_size = .007
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(.2,0,-1.)
	root.add_child(label)
	if rain_mesh != null:
		var drops := MultiMesh.new()
		drops.transform_format = MultiMesh.TRANSFORM_3D
		drops.mesh = rain_mesh
		drops.instance_count = 1
		drops.set_instance_transform(0,Transform3D(Basis.IDENTITY, Vector3(0,0,-2.5)))
		var rain := MultiMeshInstance3D.new()
		rain.multimesh = drops
		rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(rain)
	return root
