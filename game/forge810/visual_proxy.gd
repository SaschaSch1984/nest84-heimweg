extends RefCounted
## Compact silhouette for long shots. Built lazily at most once per binding.
const Weapon=preload("res://forge810/visual_weapon.gd")
const Models=preload("res://arsenal/models.gd")
var tool:=SurfaceTool.new()
var frame:Basis

func _rod(a:Vector2,b:Vector2,r:float,end:float,col:Color,depth:float=1.)->void:
	var u:=(b-a).normalized().orthogonal()
	var v:=Vector3(u.x,u.y,0.)
	var w:=Vector3.BACK*depth
	var p:=Vector3(a.x,a.y,0.)
	var q:=Vector3(b.x,b.y,0.)
	var ring:=[v,-w,-v,w]
	tool.set_color(col)
	for i in 4:
		var s:Vector3=ring[i-1]
		var t:Vector3=ring[i]
		var normal:Vector3=(s+t).normalized()
		var points:=[p+s*r,q+s*end,q+t*end,p+t*r]
		var facing:Vector3=(points[1]-points[0]).cross(points[2]-points[0])
		tool.set_normal(frame*normal)
		var winding:=[0,1,2,2,3,0] if facing.dot(normal)<0. else [0,3,2,2,1,0]
		for k in winding:tool.add_vertex(frame*points[k])

func build(row:Dictionary)->ArrayMesh:
	var kind:String=row.kind
	frame=Weapon.grip_frame(kind)
	var metal:=Models.aged(Color(row.metal),row.wear)
	var trim:=Models.aged(Color(row.trim),row.wear)
	var wrap:=Models.aged(Color(row.cloth),row.wear)
	var stem:=Models.aged(Color("914d2c"),row.wear)
	var gem:=Models.aged(Color(row.gem),row.wear)
	for c in row.forge810.coats:
		if c.mask&4:stem=Models.aged(Color(c.tint),row.wear)
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind in Weapon.SLEEVES:
		var span:float=Weapon.SLEEVES[kind]*(.58 if row.wear==3 else 1.)
		var width:=.1 if kind=="greatsword" else .067
		var bend:=.245 if kind=="saber" else 0.
		_rod(Vector2(0,-.18),Vector2(0,.15),.041,.033,wrap)
		_rod(Vector2(-.18,.15),Vector2(.18,.15),.04,.04,trim)
		_rod(Vector2(0,.15),Vector2(.28*bend,.15+span*.71),width,width*.74,metal,.56)
		_rod(Vector2(.28*bend,.15+span*.71),Vector2(bend,.15+span),width*.74,.002,metal,.56)
		if kind=="twin":_rod(Vector2(0,-.15),Vector2(0,-.15-span),width,.004,metal,.56)
	elif kind in ["bow","longbow"]:
		var size:=.77 if kind=="longbow" else .58
		for side:int in [-1,1]:
			var tip:=Vector2(-.24,size*side)
			var elbow:=Vector2(-.08,size*.58*side)
			_rod(Vector2.ZERO,elbow,.043,.039,stem)
			_rod(elbow,tip,.039,.006,metal)
	elif kind in ["crossbow","repeater"]:
		_rod(Vector2(0,-.3),Vector2(0,.56),.087,.052,stem)
		for side:int in [-1,1]:_rod(Vector2(0,.5),Vector2(.41*side,.23),.059,.012,metal)
	elif kind=="tome":
		_rod(Vector2(0,-.065),Vector2(0,.27),.31,.31,wrap,.26)
		_rod(Vector2(0,.04),Vector2(0,.19),.08,.08,gem,1.26)
	else:
		var head:=.88 if kind in ["hammer","greataxe"] else .64
		var bottom:=-.23
		if kind in ["spear","halberd","scythe","staff"]:
			head=1.02
			bottom=-.705
		elif kind=="wand":head=.45
		_rod(Vector2(0,bottom),Vector2(0,head),.043,.038,stem)
		var p:=Vector2(0,head)
		var reach:=.58 if row.wear==3 else 1.
		match kind:
			"scythe":
				_rod(p,p-Vector2(.56,.05)*reach,.108,.061,metal,.32)
				_rod(p-Vector2(.56,.05)*reach,p-Vector2(.82,.36)*reach,.061,.001,metal,.32)
			"hammer":_rod(p-Vector2(.27,0),p+Vector2(.27,0),.21,.21,metal)
			"axe","greataxe","halberd":
				_rod(p,p+Vector2(.28,0),.069,.23,metal,.29)
				if kind=="greataxe":_rod(p,p-Vector2(.28,0),.069,.23,metal,.29)
			"spear":_rod(p,p+Vector2(0,.46)*reach,.13,.002,metal,.4)
			_:
				var radius:=.116 if kind=="wand" else .19
				_rod(p-Vector2(0,radius),p,.029,radius,trim)
				_rod(p,p+Vector2(0,radius),radius,.023,gem if kind!="mace" else metal)
	return tool.commit()
