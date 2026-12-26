extends Node3D
@onready var gast = $a03_Gast
@onready var ort = $a03_Ort
@onready var auge = $a03_Gast/a03_Auge
var tag := 12
var nacht := false
var abend := false
var brief_ort := ""
var voll := true
var brief := ""
var regen := MultiMeshInstance3D.new()
var ziel := Vector2.ZERO
var auto := false
var luft := Environment.new()

func _ready():
	auge.environment = luft
	auge.far = 8500
	var feuer := Marker3D.new()
	feuer.name = "a03_Fernzeichen"
	feuer.position = Vector3(2699,209,-2694)
	add_child(feuer)
	luft.background_mode = Environment.BG_COLOR
	luft.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	luft.ambient_light_color = Color("c2d6ff")
	regen.multimesh = MultiMesh.new()
	regen.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	regen.multimesh.mesh = BoxMesh.new()
	regen.multimesh.mesh.size = Vector3(.012,.28,.012)
	regen.multimesh.instance_count = 400
	add_child(regen)
	regen.visible = false
	wechsel()
	if DisplayServer.get_name() != "headless": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func wechsel():
	luft.background_color = Color("172944") if nacht else Color("94bfd9")
	luft.ambient_light_energy = .32 if nacht else .68
	$a03_Sonne.light_energy = .15 if nacht else 1.1
	if abend:
		luft.background_color = Color("90677a")
		luft.ambient_light_energy = .45
		$a03_Sonne.light_energy = .38
	$a03_Sonne.light_color = Color("ffae78") if abend else Color.WHITE
	$a03_Sonne.rotation.x = -.18 if abend else -.88
	ort.a03_schicht(19 if abend else (22 if nacht else 10))
	ort.a03_details(voll)
	brief = ""

func _input(e):
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		gast.rotate_y(-e.relative.x*.003)
		auge.rotation.x = clampf(auge.rotation.x-e.relative.y*.003,-1.35,1.35)
	if e is InputEventMouseButton: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_N:
				abend = false
				nacht = not nacht
			KEY_B:
				nacht = false
				abend = not abend
			KEY_R: regen.visible = not regen.visible
			KEY_L: voll = not voll
			KEY_T: tag = 25-tag
			KEY_E:
				brief_ort = ort.a03_punkt(gast.global_position)
				brief = ort.a03_abholen(gast.global_position,tag)
				if brief.is_empty():brief = ort.a03_beobachten(gast.global_position)
				return
			KEY_HOME:
				gast.position = Vector3(0,56.04,-239)
				gast.rotation = Vector3.ZERO
				auge.rotation = Vector3.ZERO
		wechsel_wenn_noetig(e.keycode)

func wechsel_wenn_noetig(k):
	if k in [KEY_B,KEY_N,KEY_R,KEY_L,KEY_T,KEY_HOME]: wechsel()

func _physics_process(dt):
	var v := Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
	var dir:Vector3 = gast.basis*Vector3(v.x,0,v.y).normalized()
	if auto: dir = Vector3(ziel.x,0,ziel.y)
	gast.velocity = Vector3(dir.x*6,gast.velocity.y-20*dt,dir.z*6)
	gast.move_and_slide()
	var p:Vector3 = gast.position
	if p.y<0:
		gast.position = Vector3(0,56.04,-239)
	if regen.visible:
		regen.position = p
		for i in 400:
			regen.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(sin(i*47.)*8,fposmod(i*.76-Time.get_ticks_msec()*.013,9),cos(i*13.)*8)))
	var punkt:String = ort.a03_punkt(gast.global_position)
	if punkt != brief_ort: brief = ""
	$a03_Hilfe.text = "GRAUWEHR    ·    WASD / Maus    ·    B Abend   N Nacht    R Regen    L Details    T Folgetag    Pos1 Start\n"
	if not punkt.is_empty(): $a03_Hilfe.text += "E   "+ort.a03_texte[punkt+"_hinweis"]+"\n"+brief
	elif p.y>59.9 and p.distance_to(Vector3(0,60,-268))<21:
		var azimut := fposmod(-rad_to_deg(gast.rotation.y),360.0)
		$a03_Hilfe.text += "Nordwacht   ·   Nordost   ·   048°      Blick   %03d°" % roundi(azimut)
