extends SceneTree
const DIR = "res://arvenna/a11/bau/"
var fails := 0
var region
var count := 0
var margin := 0.0
func _initialize():
 call_deferred("run")

func require(ok,why):
 if not ok:
  if fails<60:
   print("FAIL ",why)
  fails+=1

func ray(x,z,top=80.0):
 return root.world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,top,z),Vector3(x,-30,z)))

func run():
 region = load(DIR+"region.tscn").instantiate()
 root.add_child(region)
 await physics_frame
 await physics_frame
 var data = region.a11_data
 var seen = {}
 var refs = {}
 for spec in data.cells:
  var cell = region.get_node(spec.id)
  var grid = Vector2(spec.grid[0]-106,spec.grid[1]-44)
  require(not seen.has(grid) and cell.transform==Transform3D.IDENTITY,spec.id)
  seen[grid]=cell
  for node in cell.find_children("*","CollisionShape3D",true,false):
   count+=1
   var shape = node.shape
   var pts = []
   if shape is BoxShape3D:
    var key = str(node.global_transform,shape.size)
    require(not refs.has(key),key)
    refs[key]=true
    var box = AABB(-shape.size*.5,shape.size)
    for i in 8:
     pts.append(box.get_endpoint(i))
   else:
    pts=shape.get_faces()
   for pt in pts:
    var q = node.global_transform*pt
    margin=max(margin,abs(q.x-grid.x*256-128)-128,abs(q.z-grid.y*256-128)-128)
 require(margin<.002,margin)
 print("cells=",seen.size()," shapes=",count," max_overhang_m=",margin)
 var file = FileAccess.open(DIR+"nachweis/a11_proben.csv",FileAccess.READ)
 var out = FileAccess.open("user://a11_e3_profil.csv",FileAccess.WRITE)
 out.store_line(file.get_line())
 var rows=0
 var missed=0
 var gates=0
 var inset=0
 while not file.eof_reached():
  var row=file.get_line().split(";")
  if row.size()<14: continue
  var x = float(row[6])
  var z = float(row[7])
  var hit = ray(x,z)
  var gate = row[0].begins_with("P")
  var note="Nachbar offen"
  if not gate and hit.is_empty() and row[2]=="0":
   var v=row[13].split(",")
   hit=ray(x+.01*float(v[0]),z+.01*float(v[1]))
   if not hit.is_empty():
    note+=" / 1 cm innen"
    inset+=1
  if not hit.is_empty():
   row[10]="%.4f" % hit.position.y
   row[11]="Rohboden" if hit.collider.name=="a11_land" else "Baufläche"
  else:
   missed+=1
  if gate:
   gates+=1
   require(not hit.is_empty() and abs(float(row[10])-float(row[8]))<.002,row)
   row[11]=("Kies" if row[0]=="P09" else "Kalkweg") if abs(float(row[3]))<=3 else "Grasbankett"
  row[12]="kein lokales Wasser"
  row[13]=note
  out.store_line(";".join(row))
  rows+=1
 out.close()
 print("profiles=",rows," gates=",gates," empty=",missed," inset=",inset)
 for g in data.approaches:
  var n = Vector2(g.outward[0],g.outward[1])
  for d in 33:
   for j in range(-6,7):
    var pos = Vector2(g.xz[0],g.xz[1])-n*d+Vector2(n.y,n.x)*j
    var res=ray(pos.x,pos.y)
    require(not res.is_empty() and abs(res.position.y-g.y)<.002,pos)
 for q in [[1596,5780,5.33],[1628,5760,5.0],[1654,5754,9],[1654,5752,10.1],[-894,7688,1]]:
  var res=ray(q[0],q[1],q[2]+1)
  require(not res.is_empty() and abs(res.position.y-q[2])<.2,q)
 var space=root.world_3d.direct_space_state
 var upper=ray(1596,5780,8)
 var lower=ray(1596,5780,4)
 var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(1596,2,5780),Vector3(1596,2,5777)))
 var light=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-896,26.65,-1152),Vector3(1664,31,5770)))
 print("Ramp top / beneath ",upper.get("position")," ",lower.get("position")," support ",support.get("position")," sight obstacle ",light.get("position"))
 require(not upper.is_empty() and not lower.is_empty() and upper.position.y-lower.position.y>2,"layers")
 require(not support.is_empty() and abs(support.position.z-5778.3)<.02,"support")
 for t in [8,21]:
  region.a11_hour(t)
  for i in 2:
   require(region.a11_use(Vector3(1654,9,5754))!="" and region.a11_use(region.a11_mira.position)!="","use")
 region.free()
 await physics_frame
 require(ray(1646,5760).is_empty(),"unload")
 var holder=Node3D.new()
 root.add_child(holder)
 var live={}
 var loads=0
 var drops=0
 var visited={}
 for path in data.paths:
  var pts=path.xyz.duplicate()
  for way in 2:
   for idx in range(1,pts.size()):
    var a = Vector3(pts[idx-1][0],pts[idx-1][1],pts[idx-1][2])
    var b = Vector3(pts[idx][0],pts[idx][1],pts[idx][2])
    var steps = ceil(a.distance_to(b)/2)
    for i in range(steps+1):
     var pos=a.lerp(b,i/float(steps))
     var grid=Vector2(floor(pos.x/256),floor(pos.z/256))
     if not live.has(grid):
      for old in live.keys():
       live[old].free()
       live.erase(old)
       drops+=1
      var name="a11_%d_%d" % [grid.x+106,grid.y+44]
      var node=load(DIR+"cells/"+name+".tscn").instantiate()
      holder.add_child(node)
      live[grid]=node
      visited[grid]=true
      loads+=1
      await physics_frame
     var res=ray(pos.x,pos.z,pos.y+.6)
     require(not res.is_empty() and abs(res.position.y-pos.y)<.38,[path.id,pos,res.get("position")])
   pts.reverse()
 print("stream unique=",visited.size()," loads=",loads," unloads=",drops)
 holder.free()
 region=load(DIR+"region.tscn").instantiate()
 root.add_child(region)
 await physics_frame
 require(region.a11_use(Vector3(1654,9,5754))!="","reload")
 print("failures=",fails)
 quit(int(fails>0))
