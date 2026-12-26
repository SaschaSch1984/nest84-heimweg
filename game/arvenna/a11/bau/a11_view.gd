extends SceneTree
# CPU-Projektion der tatsächlichen BoxMesh-Dreiecke für Godot ohne Display
const W = 1440
const H = 840
var pic := Image.create(W,H,false,Image.FORMAT_RGB8)
var depth := PackedFloat32Array()
var center := Vector3(1617,5,5769)
var front := Vector3(-.44,.68,1).normalized()
var right := Vector3.UP.cross(front).normalized()
var up := front.cross(right)
func _initialize():
 call_deferred("draw_scene")

func project(p):
 var v = p-center
 return Vector3(W*.5+right.dot(v)*9,H*.54-up.dot(v)*9,front.dot(v))

func draw_scene():
 var scene = load(get_script().resource_path.get_base_dir().path_join("region.tscn")).instantiate()
 root.add_child(scene)
 await process_frame
 depth.resize(W*H)
 depth.fill(-10000)
 for y in H:
  pic.fill_rect(Rect2i(0,y,W,1),Color("185160").lerp(Color("53a6a4"),float(y)/H))
 for mesh in scene.find_children("*","MeshInstance3D",true,false):
  if mesh.global_position.distance_to(center)>112:
   continue
  var faces = mesh.mesh.get_faces()
  for i in range(0,faces.size(),3):
   var a = mesh.global_transform*faces[i]
   var b = mesh.global_transform*faces[i+1]
   var c = mesh.global_transform*faces[i+2]
   var n = (c-a).cross(b-a).normalized()
   if n.dot(front)<=0:
    continue
   var col = mesh.mesh.material.albedo_color*(.62+.44*max(0,n.dot(Vector3(-.55,.8,.25).normalized())))
   tri(project(a),project(b),project(c),col)
 pic.resize(1200,700,Image.INTERPOLATE_LANCZOS)
 print("PNG ",pic.save_png(get_script().resource_path.get_base_dir().path_join("a11_ansicht.png")))
 quit()

func tri(a,b,c,col):
 var u = b-a
 var v = c-a
 var det = u.x*v.y-u.y*v.x
 if abs(det)<.001:
  return
 for y in range(max(0,floor(min(a.y,b.y,c.y))),min(H,ceil(max(a.y,b.y,c.y))+1)):
  for x in range(max(0,floor(min(a.x,b.x,c.x))),min(W,ceil(max(a.x,b.x,c.x))+1)):
   var s = ((x-a.x)*v.y-(y-a.y)*v.x)/det
   var t = (u.x*(y-a.y)-u.y*(x-a.x))/det
   if s>=0 and t>=0 and s+t<=1:
    var z = a.z+s*u.z+t*v.z
    if z>depth[y*W+x]:
     depth[y*W+x] = z
     pic.set_pixel(x,y,col)
