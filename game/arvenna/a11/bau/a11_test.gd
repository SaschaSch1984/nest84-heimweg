extends Node3D
@onready var region = $a11_region
var actor := CharacterBody3D.new()
var cam := Camera3D.new()
var sun := DirectionalLight3D.new()
var hud := Label.new()
var rain := CPUParticles3D.new()
var home := Vector3(1646,9.1,5760)
var night := false
var dusk := false
var low := false
var check := OS.get_cmdline_user_args().has("--a11-check")
var errors := 0

func _ready():
 add_child(actor)
 var shape := CollisionShape3D.new()
 shape.shape = CapsuleShape3D.new()
 shape.shape.radius = 0.32
 shape.shape.height = 1.8
 shape.position.y = .9
 actor.add_child(shape)
 actor.floor_snap_length = .45
 actor.position = home
 actor.add_child(cam)
 cam.position.y = 1.65
 cam.rotation.y = PI/2
 cam.far = 8500
 cam.environment = Environment.new()
 cam.environment.background_mode = Environment.BG_COLOR
 cam.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 cam.environment.ambient_light_color = Color.WHITE
 add_child(sun)
 sun.rotation_degrees = Vector3(-48,-34,0)
 sun.shadow_enabled = true
 actor.add_child(rain)
 rain.amount = 1400
 rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
 rain.emission_box_extents = Vector3(9,.1,9)
 rain.position.y = 8
 rain.gravity = Vector3(1,-22,0)
 rain.mesh = BoxMesh.new()
 rain.mesh.size = Vector3(.012,.22,.012)
 rain.color = Color(.67,.83,.94)
 rain.emitting = false
 add_child(hud)
 hud.position = Vector2(18,18)
 hud.add_theme_color_override("font_shadow_color",Color.BLACK)
 var water := MeshInstance3D.new()
 water.mesh = BoxMesh.new()
 water.mesh.size = Vector3(9000,.1,9000)
 water.position = Vector3(0,-.05,6000)
 water.mesh.material = StandardMaterial3D.new()
 water.mesh.material.albedo_color = Color("287e87")
 add_child(water)
 mode()
 if not check:
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func mode():
 region.a11_hour(22 if night else 9)
 sun.light_energy = .12 if night else 1.0
 cam.environment.background_color = Color("142538" if night else "9cd3de")
 cam.environment.ambient_light_energy = .35 if night else .75
 if dusk:
  region.a11_hour(19)
  sun.light_energy = .38
  cam.environment.background_color = Color("c67b68")
  cam.environment.ambient_light_energy = .49
 sun.rotation_degrees.x = -8 if dusk else -48
 for mesh in region.find_children("*","MeshInstance3D",true,false):
  if mesh.has_meta("a11_detail"):
   mesh.visible = not low
 hud.text = "WASD · Maus · Shift laufen · E Übergabe/Gespräch · T Dämmerung · N Nacht · R Regen · L Details · 1 Feuer  2 Kai  3 Strand  4 Kalkdorf · Esc Maus frei"

func _input(e):
 if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
  actor.rotate_y(-e.relative.x*.003)
  cam.rotation.x = clamp(cam.rotation.x-e.relative.y*.003,-1.45,1.45)
 if e is InputEventMouseButton:
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
 if e is InputEventKey and e.pressed and not e.echo:
  match e.keycode:
   KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
   KEY_E:
    hud.text = region.a11_use(actor.position)
    if hud.text.is_empty():
     hud.text = "Zum goldenen Kreuz am offenen Arbeitstisch gehen."
    return
   KEY_T:
    dusk = not dusk
    night = false
   KEY_N:
    night = not night
    dusk = false
   KEY_R: rain.emitting = not rain.emitting
   KEY_L: low = not low
   KEY_1: home = Vector3(1646,9.1,5760)
   KEY_2: home = Vector3(-768,1.1,7680)
   KEY_4: home = Vector3(-896,25.1,-1152)
   KEY_3: home = Vector3(-2944,6.1,5626)
   _: return
  if e.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:
   actor.position = home
   actor.rotation.y = (PI + .355 if e.keycode == KEY_4 else PI if e.keycode == KEY_3 else PI/2)
  mode()

func walk(dir,speed):
 actor.velocity = dir*speed + Vector3.DOWN*2
 actor.move_and_slide()

func _physics_process(_dt):
 if check:
  set_physics_process(false)
  audit()
  return
 var d := Vector3(Input.get_axis("ui_left","ui_right"),0,Input.get_axis("ui_up","ui_down"))
 d.x += int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
 d.z += int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))
 walk(actor.basis*d.normalized(),10 if Input.is_key_pressed(KEY_SHIFT) else 4)
 if actor.position.y < -2:
  actor.position = home

func route(points):
 actor.position = points.front()+Vector3.UP*.05
 for k in 6:
  walk(Vector3.ZERO,0)
 for target in points:
  var dir = (target-actor.position)*Vector3(1,0,1)
  for i in range(ceil(dir.length()*(1.1 if dir.length()>200 else 10))+40):
   var diff = (target-actor.position)*Vector3(1,0,1)
   if diff.length()<.14:
    break
   walk(diff.normalized(),60 if dir.length()>200 and diff.length()>2 else 9)
  if actor.position.distance_to(target)>.32:
   print("FAIL ",target," at ",actor.position)
   errors += 1
   return

func audit():
 var trip = []
 for a in [[-896,25,-1152],[-896,8,3584],[-2944,8,3584],[-2944,6,5616],[-2944,6,5632],[-2944,.15,5672],[-2944,6,5632],[-2944,6,5616],[-2816,6,5616],[-2688,1,5616],[-1024,1,5616],[-1024,1,5248],[-750,1,5248],[-750,1,5760],[-750,1,7680],[-768,1,7680],[-894,1,7680],[-750,1,7680],[-750,1,5760],[1616,1,5760],[1640,9,5760],[1664,9,5760]]:
  trip.append(Vector3(a[0],a[1],a[2]))
 route(trip)
 trip.reverse()
 route(trip)
 print("Kalkdorf Strand Kai Feuer retour Fehler kumuliert ",errors)
 for i in range(4):
  night = i==1
  rain.emitting = i==2
  low = i==3
  mode()
  for path in region.a11_data.paths:
   var pts = []
   for a in path.xyz:
    pts.append(Vector3(a[0],a[1],a[2]))
   route(pts)
   pts.reverse()
   route(pts)
  route([Vector3(1646,9,5760),Vector3(1654,9,5760),Vector3(1654,9,5754)])
  if region.a11_use(actor.position)=="" or region.a11_use(region.a11_mira.position)=="" or region.a11_use(home)!="":
   errors += 1
  for j in 35:
   walk(Vector3.FORWARD,6)
  if actor.position.z < 5752.95 or actor.position.z > 5753.2:
   errors += 1
   print("FAIL Tisch ",actor.position)
  print("Modus ",i," Fehler kumuliert ",errors)
 get_tree().quit(int(errors>0))
