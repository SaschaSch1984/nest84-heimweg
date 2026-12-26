extends RefCounted
## Am Westkai vertäute Heimkehr. Ein fester Liegeplatz, keine Fahrt.
## Die Originalszene enthält bereits das Bordinnere und dessen Kollisionen.
const VESSEL = preload("res://vehicles/heimkehr.scn")
const ANCHOR = Vector3(-125, -.8, 9.5)
const DECK = .75
const START = Vector3(-125, 0, 3)
const END = Vector3(-125, DECK, 6.35)
const OAK = Color("5b3929")
const PLANK = [Color("c68a59"), Color("a96e46"), Color("b77b4a"), Color("b47749")]
const IRON = Color("273039")
const BRASS = Color("c09557")
const LINE = Color("bc9264")
const TAR = Color("59443a")
const IVORY = Color("f5dea2")
const WINE = Color("8c2830")
const X = Vector3.RIGHT
const Y = Vector3.UP
const Z = Vector3.BACK

static func build(land:Node3D) -> Node3D:
	var ship:Node3D = VESSEL.instantiate()
	ship.transform = Transform3D(Basis(Y, PI/2), ANCHOR)
	land.add_child(ship)
	# Die laufende Kaigeometrie, ihr Koordinatenraum und ihr Zufall bleiben unangetastet.
	var work = land.get_script().new()
	work.material = land.material
	work._space()
	var dock := StaticBody3D.new()
	dock.name = "HeimkehrAnleger"
	_gangway(work, dock)
	for sign_x in [-1, 1]:
		var post := Vector3(ANCHOR.x+13*sign_x, 0, 3.45)
		_hawser(work, dock, post, sign_x)
		land.obstacles.append(Rect2(post.x-.245,post.z-.245,.49,.49))
	# Bordseitige Hängefender. Längsposition und halbe Breite aus dem Spantenriss.
	for frame in [Vector2(-7, 3), Vector2(-2.9, 3.25), Vector2(6.2, 3.19), Vector2(9, 2.98)]:
		_fender(work, ANCHOR+X*frame.x-Z*frame.y)
	work._done("LandgangUndFestmacher")
	var detail:MeshInstance3D = work.get_child(0)
	work.remove_child(detail)
	work.free()
	detail.visibility_range_end = 98
	dock.add_child(detail)
	land.add_child(dock)
	return ship

static func _shape(body:StaticBody3D, at:Vector3, size:Vector3, axis:Basis = Basis.IDENTITY) -> void:
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	collider.transform = Transform3D(axis, at)
	body.add_child(collider)

static func _gangway(m, body:StaticBody3D) -> void:
	var axis := Basis(X,-atan2(END.y-START.y, END.z-START.z))
	var mid := (START+END)*.5
	var length := START.distance_to(END)
	_shape(body, mid-axis.y*.065, Vector3(2,.13,length), axis)
	m._box(mid-axis.y*.085, Vector3(1.99,.09,length), OAK, axis)
	for i in 18:
		var step := START.lerp(END, (i+.5)/18.)
		m._box(step-axis.y*.021, Vector3(1.99,.042,length/18-.004), PLANK[i%4], axis)
		# Querleisten sind nur fünf Millimeter hoch. Die Kollision bleibt durchgehend glatt.
		m._box(step, Vector3(1.81,.01,.025), BRASS if i in [0,17] else OAK, axis)
	for side in [-1,1]:
		var offset:Vector3 = X*.955*side
		_shape(body, mid+offset+Y*.494, Vector3(.085,1.02,length), axis)
		for y in [.11,.96]:
			m._box(mid+offset+Y*y, Vector3(.087,.077,length), OAK, axis)
		m._box(mid+offset+Y, Vector3(.09,.016,length), BRASS, axis)
		for i in 5:
			var foot := START.lerp(END, i*.25)+offset
			m._b(foot.x,foot.y+.46,foot.z,.088,.98,.088,IRON)
			m._b(foot.x,foot.y+.856,foot.z,.09,.056,.09,BRASS)
			m._b(foot.x,foot.y+.808,foot.z,.09,.04,.09,WINE)
			if i == 4:continue
			for h in [.39,.67]:
				_rope(m, foot+Y*h, foot+(END-START)*.25+Y*h, .052, .017, 5)

static func _rope(m, a:Vector3, b:Vector3, sag:float, radius:float, n:int) -> void:
	var last := a
	for i in range(1,n+1):
		var t := float(i)/n
		var point := a.lerp(b,t)-Y*4*sag*t*(1-t)
		m._tube(last,point,radius,radius,LINE,6)
		last = point

static func _hawser(m, body:StaticBody3D, post:Vector3, side:int) -> void:
	# Festmacher über eine Führung oberhalb der Reling zum Poller am Kai.
	var cleat := ANCHOR+X*(9*side)-Z*2.12
	var fairlead := ANCHOR+X*(9*side)-Z*(2.4 if side < 0 else 2.98)+Y*2.585
	m._tube(cleat+Y*1.55,cleat+Y*2,.115,.115,IRON,10)
	m._tube(cleat+Y*1.94-X*.22,cleat+Y*1.94+X*.22,.061,.061,BRASS,8)
	m._tube(fairlead-Y*.26,fairlead,.071,.071,IRON)
	m._tube(fairlead-X*.12,fairlead+X*.12,.063,.063,BRASS)
	_rope(m,cleat+Y*1.88,fairlead+Y*.08,.016,.046,4)
	_rope(m,fairlead+Y*.08,post+Y*.35,.27,.046,14)
	_shape(body,post+Y*.275, Vector3(.49,.55,.49))
	m._box(post+Y*.035,Vector3(.49,.07,.49),IRON)
	m._tube(post+Y*.07,post+Y*.46,.165,.161,IRON,12)
	m._tube(post+Y*.46,post+Y*.55,.215,.215,BRASS,12)
	m._tube(post+Y*.55,post+Y*.565,.164,.164,IRON,12)
	for k in 2:
		var circle := post+Y*(.34-k*.085)
		m._ring(circle,X*.179,Z*.179,.042,LINE,12)

static func _fender(m, edge:Vector3) -> void:
	var foot := edge-Z*.19+Y*.49
	var top := foot+Y*.88
	m._tube(foot,top,.18,.18,TAR,12)
	for h in [.11,.69]:
		m._tube(foot+Y*h,foot+Y*(h+.085),.187,.187,IVORY,12)
	_rope(m,edge+Z*.02+Y*2.47,top,.025,.024,4)
