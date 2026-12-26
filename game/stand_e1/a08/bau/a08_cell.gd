extends Node3D
@export var sx:int
@export var sz:int
const STONE="747685"
const WOOD="603b2c"
const GOLD="ffbd51"
const FLAG="922d40"
var mats={}
var meshes={}
var ground=Node3D.new()
var houses=Node3D.new()
var props=Node3D.new()
var detail=Node3D.new()
var paths=Node3D.new()
var host:Node3D
var rider:Node3D
var seal:Node3D
var notice:Label3D

func box(x,y,z,w,h,d,c,rot=0.0,kind=0):
	var v=MeshInstance3D.new()
	var key=[w,h,d,kind]
	if not meshes.has(key):
		var m
		if kind:
			m=CylinderMesh.new()
			m.radial_segments=8
			m.bottom_radius=w/2.0
			m.top_radius=0 if kind==2 else w/2.0
			m.height=h
		else:
			m=BoxMesh.new()
			m.size=Vector3(w,h,d)
		meshes[key]=m
	v.mesh=meshes[key]
	if not mats.has(c):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(c)
		mats[c]=mat
	v.material_override=mats[c]
	v.position=Vector3(x,y,z)
	v.rotation.z=rot
	host.add_child(v)
	if host==detail: v.visibility_range_end=48
	elif host==props: v.visibility_range_end=95
	return v

func solid(at,size):
	var body=StaticBody3D.new()
	host.add_child(body)
	body.position=at
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=size
	body.add_child(shape)

func label_at(x,y,z,words):
	var l=Label3D.new()
	host.add_child(l)
	l.position=Vector3(x,y,z)
	l.text=words
	l.pixel_size=.007
	l.font_size=42
	l.modulate=Color("ffedc2")
	return l

func road(a,b,w):
	var u=(a+b)*.5
	var yaw=atan2(b.x-a.x,b.y-a.y)
	var length=a.distance_to(b)
	if abs(b.y)==128:
		var cut=abs(sin(yaw))*w*.5/abs(cos(yaw))
		length-=cut
		u-=(b-a).normalized()*cut*.5
	elif a!=Vector2.ZERO or b.y!=0:
		length+=1.2
	box(u.x,.009,u.y,w,.016,length,"b59871").rotation.y=yaw
	for s in [-1,1]:
		var p=u+Vector2(cos(yaw),-sin(yaw))*s*w*.31
		box(p.x,.021,p.y,.27,.005,length,"a38563").rotation.y=yaw

func _ready():
	for n in [ground,houses,props,paths,detail]:
		add_child(n)
	ground.name="a08_boden"
	houses.name="a08_bauten"
	props.name="a08_objekte"
	paths.name="a08_wege"
	detail.name="a08_details"
	host=ground
	box(sx*64,-.25,sz*64,128,.5,128,"839151")
	solid(Vector3(sx*64,-.25,sz*64),Vector3(128,.5,128))
	host=paths
	var data=JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir()+"/inhalt.json"))
	for p in data.paths:
		for i in range(1,p.points.size()):
			var a=Vector2(p.points[i-1][0]+4608,p.points[i-1][1]-3328)
			var b=Vector2(p.points[i][0]+4608,p.points[i][1]-3328)
			if (a+b).x*sx>=0 and (a+b).y*sz>=0:
				if (a+b).x==0 and sx<0: continue
				road(a,b,p.width)
	host=houses
	for ob in data.blocks:
		var r=ob.rect
		var x=r[0]+4608+r[2]/2
		var z=r[1]-3328+r[3]/2
		if x*sx>0 and z*sz>0:
			var h=1 if ob.id=="a08_tisch" else (2.5 if ob.id in ["a08_pferd","a08_schild"] else 5)
			solid(Vector3(x,h*.5,z),Vector3(r[2],h,r[3]))
	host=ground
	box(sx*5,.02,sz*7,10,.024,14,"baaa90")
	host=detail
	var rng=RandomNumberGenerator.new()
	rng.seed=121+sx+4*sz
	for i in 145:
		box(sx*rng.randf_range(.2,9.8),.038,sz*rng.randf_range(.3,13.7),.38,.006,.18,["ab9c87","c6b69b"][i%2])
	for i in 38:
		var x=sx*rng.randf_range(24,123)
		var z=sz*rng.randf_range(20,123)
		if sz<0 and (abs(x-(abs(z)-28)*.78)<10 or abs(x+26-(z+28)*.3)<10): continue
		if abs(x)>115 or abs(z)>115: continue
		var h=rng.randf_range(5,13)
		box(x,h*.48,z,h*.52,h*.83,1,"36594a",0,2)
		box(x,h*.76,z,h*.4,h*.67,1,"477053",0,2)
	if sz<0: tower()
	if sx>0 and sz>0: office()
	if sx<0 and sz<0: watch()

func tower():
	host=houses
	var x=6*sx
	box(x,5,-18,5,10,5,STONE)
	box(11*sx,2.4,-18,5,4.8,1.3,STONE)
	for i in 5: box((9+i)*sx,5,-18,.6,.8,1.3,"99979b")
	for y in [.5,4,9.7]: box(x,y,-18,5.25,.4,5.25,"aba699")
	box(x,12.6,-18,7.6,5.4,1,"34465e",0,2)
	box(x,15.7,-18,.1,2,.1,WOOD)
	box(x+1,16,-18,2,.82,.08,FLAG)
	for y in [2,6,8]:
		box(x,y,-15.47,.38,1.16,.1,"252833")
	host=detail
	for i in 18:
		box(x+(i%3-1)*1.5,1.2+i*.45,-15.49,1.34,.35,.04,"80818a")
	host=houses
	box(x-sx*1.6,6,-15.35,1.25,4,.09,FLAG)
	for r in [-.7,.7]: box(x-sx*1.6,6,-15.27,.15,1.25,.09,GOLD,r)
	if sx<0: return
	box(0,7,-18,7,3,4,STONE)
	box(0,8.5,-18,7.2,.36,4.2,"afa891")
	box(0,7,-15.92,6,.86,.14,WOOD)
	label_at(0,7,-15.82,"G R A U S T E I N")
	seal=box(0,6,-15.9,1.1,1.05,.15,FLAG)
	for s in [-1,0,1]: box(s*.25,6,-15.8,.14,.5,.1,GOLD,-s*.35)
	host=props
	box(4,1.4,-9,.24,2.8,.24,WOOD)
	box(4,2.5,-8.81,3.2,.68,.18,"40302b")
	label_at(4,2.5,-8.69,"Dornwacht  ↑")

func office():
	host=houses
	box(14,2,2.2,9.2,4,.4,"e1bd85")
	for s in [-1,1]:
		box(14+s*4.8,2,7,.4,4,10,"e1bd85")
		box(14+s*3.25,2,11.8,3.5,4,.4,"e1bd85")
		for i in [1.56,4.8]: box(14+s*i,2,12,.27,4,.25,WOOD)
		box(14+s*3.25,2,12,2,.19,.3,WOOD,s*.86)
		box(14+s*3.25,2,12,2,.19,.3,WOOD,-s*.86)
		box(14+s*2.7,5.35,7,6.1,.38,11,"903e30",-s*.46)
	box(14,4,7,10.6,.24,10.6,WOOD)
	for i in 10: box(14,4.15+i*.24,11.95,10-i,.25,.15,"c39567")
	box(14,3.52,12.2,3.52,.68,.18,WOOD)
	notice=label_at(14,3.52,12.31,"Kanzlei")
	host=props
	box(14,.5,8,4,1,1,WOOD)
	box(14,1.03,8,.75,.05,.54,"fff4cc")
	box(14,1.08,8,.1,.06,.35,GOLD)
	box(14,2.2,2.48,4,1,.1,FLAG)
	label_at(14,2.2,2.56,"Briefe der Krone")

func watch():
	host=props
	for s in [-1,1]:
		for t in [-1,1]: box(-9+s*.33,.56,-3+t*.84,.2,1.12,.24,"432d29")
	box(-9,1.3,-3,1,1,2.25,"8e5136")
	box(-9,1.55,-3,1.09,.75,1,FLAG)
	box(-9,1.98,-3,.88,.17,.98,WOOD)
	box(-9,1.94,-2,.65,1.3,.67,"935139").rotation.x=.36
	box(-9,2.38,-1.58,.6,.53,1.03,"a35c41").rotation.x=.35
	box(-9,1,-4.23,.25,1.4,.28,"36292a")
	for s in [-1,1]:
		box(-9+s*.21,2.82,-1.89,.13,.4,.15,"55332b",-.15*s)
		box(-9+s*.3,2.48,-1.57,.08,.09,.09,"211c22")
	rider=Node3D.new()
	props.add_child(rider)
	rider.name="a08_ilda"
	rider.position=Vector3(-7,0,-3)
	host=rider
	for s in [-1,1]:
		box(s*.14,.38,0,.2,.76,.26,"33282a")
		box(s*.34,1.13,0,.17,.69,.22,STONE,s*.12)
	box(0,1.06,0,.55,.8,.36,FLAG)
	box(0,1,0,.58,.1,.39,GOLD)
	box(0,1.65,0,.39,.45,.39,"c78860")
	box(0,1.88,0,.55,.31,.55,"3c485b",0,1)
	box(.53,1.32,0,.06,2.64,.06,WOOD)
	box(.53,2.7,0,.22,.46,.22,GOLD,0,2)
