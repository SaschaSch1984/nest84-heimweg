extends SceneTree
const DIR = "res://arvenna/a11/bau/"
var stage
var errors = 0
var steps = 0
var file
var run_id = 0

func _initialize():
 call_deferred("run")

func trace(a,b):
 return root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b))

func record(id,ok,value):
 if not ok:
  errors+=1
  print("FAIL ",id," ",value)
 file.store_line("%d;%s;%s;%s" % [run_id,id,str(ok),str(value)])

func press(code):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=true
 stage._input(e)

func traverse(id,pts):
 for way in 2:
  var body=stage.actor
  body.position=pts[0]+Vector3.UP*.045
  body.velocity=Vector3.ZERO
  for k in 12:
   body.velocity.y-=22./60
   body.move_and_slide()
  var ok=true
  var missed=0
  for dest in pts:
   var length=body.position.distance_to(dest)
   for i in range(ceil(length*20)+20):
    var delta=(dest-body.position)*Vector3(1,0,1)
    if delta.length()<.055: break
    body.velocity=delta.normalized()*4+Vector3.UP*(min(body.velocity.y,0)-22./60)
    body.move_and_slide()
    steps+=1
    if not body.is_on_floor(): missed+=1
   if body.position.distance_to(dest)>.2:
    ok=false
    break
  record(id+"_"+str(way),ok and missed==0,[body.position,missed])
  pts.reverse()

func run():
 file=FileAccess.open("user://a11_e3_test.csv",FileAccess.WRITE)
 file.store_line("cycle;test;pass;result")
 for cycle in 2:
  run_id=cycle
  stage=load(DIR+"test.tscn").instantiate()
  root.add_child(stage)
  stage.set_physics_process(false)
  stage.actor.get_child(0).shape.radius=.33
  await physics_frame
  await physics_frame
  press(KEY_T)
  if cycle:
   press(KEY_L)
   press(KEY_R)
  record("dusk",stage.dusk and is_equal_approx(stage.sun.light_energy,.38) and stage.region.a11_mira.position.y==9,stage.cam.environment.background_color)
  for place in stage.region.a11_data.places:
   var p=Vector3(place.xz[0],0,place.xz[1])
   var count=0
   for x in [-8.,-4.,-.25,0.,.25,4.,8.]:
    for z in [-8.,-4.,-.25,0.,.25,4.,8.]:
     if not trace(p+Vector3(x,70,z),p+Vector3(x,-30,z)).is_empty():count+=1
   var axis=trace(p+Vector3.UP*70,p-Vector3.UP*30)
   var height={"a11_leuchtfeuer":9,"a11_suedkai":1,"a11_kalkdorf":25,"a11_muschelstrand":6}[place.id]
   record(place.id,count==49 and abs(axis.position.y-height)<.01,[count,axis.position])
  traverse("treppe",[Vector3(1646,9,5760),Vector3(1614,1,5760)])
  traverse("rampe",[Vector3(1646,9,5780),Vector3(1541,1,5780)])
  traverse("strand",[Vector3(-2944,6,5626),Vector3(-2944,.15,5678),Vector3(-2944,.15,5680),Vector3(-2904,.15,5680),Vector3(-2904,.04,5722)])
  traverse("kai",[Vector3(-768,1,7680),Vector3(-894,1,7680),Vector3(-894,.35,7729),Vector3(-932,.35,7729)])
  traverse("stube",[Vector3(1672,9,5768),Vector3(1681.6,9,5768)])
  traverse("p09",[Vector3(3468,26,-256),Vector3(3511.7,26,-256)])
  for side in [-1,1]:
   var hit=trace(Vector3(1596,2,5780+side*1.2),Vector3(1596,2,5780+side*3))
   record("support"+str(side),not hit.is_empty() and abs(hit.position.z-5780-side*1.7)<.02,hit.get("position"))
   var road=stage.region.get_node("a11_119_"+str(42 if side<0 else 43)+"/a11_terrain/a11_0")
   record("P09_gravel"+str(side),road.mesh.material.albedo_color.to_html(false)=="d6b780",road.mesh.material.albedo_color)
  for pt in [Vector3(-755,1.4,7676),Vector3(1682.8,9.4,5768)]:
   var hit=trace(pt-Vector3.RIGHT*1.6,pt)
   record("block",not hit.is_empty(),hit.get("position"))
  for point in stage.region.a11_data.hooks:
   if point.get("proposal",false):
    var v=point.xyz
    stage.actor.position=Vector3(v[0],v[1],v[2])
    var answer=stage.region.a11_use(stage.actor.position)
    press(KEY_E)
    record(point.id,not answer.is_empty() and answer==stage.hud.text,answer)
  stage.free()
  await physics_frame
  record("removed",trace(Vector3(1664,16,5760),Vector3(1664,0,5760)).is_empty(),"")
 file.close()
 print("steps=",steps," errors=",errors)
 quit(int(errors>0))
