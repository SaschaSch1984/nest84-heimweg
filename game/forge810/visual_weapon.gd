extends "res://arsenal/models.gd"
## Extension of the original 20 weapon families. Keep the 0.8.9 grip, rig labels,
## nock and attack behaviour. Give melee weapons their own movable grip as well.
const View=preload("res://forge810/appearance.gd")
const SLEEVES={"greatsword":1.075,"sword":.83,"dagger":.422,"rapier":.907,"saber":.857,"twin":.546}
const HAND=["sword","greatsword","dagger","saber","rapier","twin","hammer","axe","greataxe","mace"]
var row:Dictionary
var badge:Dictionary
var spirit:Color
var ready:=false

static func socket(kind:String)->String:
	match kind:
		"bow","longbow","crossbow","repeater":return "ranged"
		"staff","spear","halberd","scythe":return "lance"
		"tome":return "folio"
		"wand":return "wand"
		_:return "forge_hand"

static func axes(shaft:Vector3,side:Vector3)->Basis:
	var dy:=shaft.normalized()
	var dz:=side.cross(dy).normalized()
	return Basis(dy.cross(dz),dy,dz)

## Original builders work in grip space instead of aligning all arms to local Y.
static func grip_frame(kind:String)->Basis:
	match kind:
		"bow","longbow":return axes(Y,-Z)
		"crossbow","repeater":return axes(-Z,X)
		"staff":return axes(Vector3(.118,.916,-.426),X)
		"wand":return axes(Vector3(.187,.302,-.907),X)
		"spear","halberd","scythe":return axes(Vector3(.113,.84,-.537),Vector3(.83,-.27,-.773))
		"tome":return axes(Vector3(.096,.287,-.929),Vector3(.932,.14,.12))
		"twin":return axes(Vector3(-.122,-.305,-.914),Vector3(.112,.91,-.45))
		_:return axes(Vector3(.468,-.36,-.818),Vector3(.06,.91,-.463))

static func holster_frame(kind:String)->Basis:
	match kind:
		"sword","rapier","dagger","saber","wand":return axes(Vector3(-.11,-.68,.74),Vector3(0.,-.74,-.68))
		"greatsword":return axes(Vector3(-.63,-.78,0.),Vector3(.78,-.63,0.))
		"tome":return axes(Y,X)
		_:return axes(Vector3(.55,.835,0.),Vector3(.835,-.55,0.))

static func anchor(actor,kind:String)->Vector3:
	var z:=.37
	if actor._item("quiver")>0:z=.49
	if actor._item("pack")>0:z=.68
	match kind:
		"sword","rapier","dagger","saber","wand":return Vector3(-.325,1.036,-.104)
		"greatsword":return Vector3(.38,1.533,z)
		"axe","greataxe","mace","hammer":return Vector3(-.205,.83,z+.064)
		"tome":return Vector3(0.,1.055,z+.08)
		_:return Vector3(-.07,1.045,z)

func build(actor,hand:Vector3,r:Dictionary)->void:
	if not r.has("forge810"):
		super(actor,hand,r)
		return
	row=r
	badge=r.forge810
	var col:String=r.rune_color
	if col=="" and badge.path>=0:col=View.PATH[badge.path]
	if col=="" or r.enchant>=0:col=View.MAGIC[r.enchant] if r.enchant>=0 else r.gem
	spirit=Color(Color(col),.08)
	ready=false
	_make_holster(actor)
	if r.kind in HAND:actor._part("forge_hand",hand,"rarm")
	super(actor,hand,r)

func _make_holster(actor)->void:
	h=actor
	mode=row.kind
	family=int(row.school)
	wear=int(row.wear)
	grip=anchor(actor,mode)
	axis=holster_frame(mode)
	h._part("forge_hook",grip,"trunk")
	var cover:Dictionary=badge.sheath
	var hide_color:=_surface(aged(Color("693b2c"),wear),{"family":"leather"})
	if not cover.is_empty():hide_color=_surface(aged(Color(cover.tint),wear),cover)
	var brass:=_surface(aged(Color(row.trim),wear),{"family":"metal"})
	var size:=.077
	if mode=="greatsword":size=.146
	elif mode=="rapier":size=.059
	elif mode in SLEEVES:size=.104
	elif mode in ["tome","crossbow","repeater"]:size=.11
	var y:=.238 if mode in SLEEVES else .056
	var mount:=_p(0,y)
	var back:=mount.z>.25
	var pad:=mount-Z*(mount.z-.17) if back else mount+X*.167
	if back and h._item("pack")>0:pad=mount-Z*.198
	h._rod(pad,mount,.062,.047,hide_color,6)
	# Curved fitted shell follows the same cubic used for the sabre grind.
	if not cover.is_empty() and mode in SLEEVES:
		var reach:float=SLEEVES[mode]*1.075
		var rings:=[]
		for j in 10:
			var t:=j/9.
			var turn:=.245*t*t*t if mode=="saber" else 0.
			rings.append([.212+reach*t,size*(1.13-.4*t),.057-.021*t,.0,turn])
		h._form(grip,rings,hide_color,8,axis)
		for index in [0,1,7,9]:
			var r:Array=rings[index]
			h._form(grip,[[r[0]-.009,r[1]*1.06,r[2]+.006,0.,r[4]],[r[0]+.013,r[1]*1.06,r[2]+.006,0.,r[4]]],brass,8,axis)
		# The second point of a twin blade needs its own short pocket.
		if mode=="twin":
			h._form(grip,[[-.764,.043,.028],[-.65,.079,.04],[-.215,.125,.061]],hide_color,8,axis)
	for off:float in [-.034,.034]:
		var radius:=size*1.28
		h._form(grip,[[y+off-.016,radius,.069],[y+off+.016,radius,.069]],hide_color,8,axis)
		_bar(-size,y+off,size,y+off,.01,.01,brass,.067)
	_cut_gem(0,y,.072,.036,.052,.016,brass)
	_cut_gem(0,y,.086,.021,.036,.011,spirit if badge.stage>0 and wear<3 else aged(Color(row.gem),wear))
	if badge.mark!="":
		# Stable punch pattern. The literal maker's mark stays in the workbench.
		var stamp:=hash(badge.mark)
		for j in 5:
			var x:=(j-2)*.018
			var tilt:=.009 if stamp&(1<<j) else -.009
			_bar(x-.005,y+.055-tilt,x+.005,y+.055+tilt,.003,.003,brass,.052,4)

## _frame is the last setup call in the inherited builder before any geometry.
func _frame(shaft:Vector3,side:Vector3)->void:
	super(shaft,side)
	if ready or row.is_empty():return
	ready=true
	rank=maxi(rank,int(badge.stage)-1)
	for p in badge.coats:
		var tint:=_surface(aged(Color(p.tint),wear),p)
		if p.mask&Finish.METAL:
			metal=_surface(aged(h.outfit_data.get("dyes",{}).get("weapon",Color(p.tint)),wear),p)
			if edge.a>.96:edge=metal.lightened(.42)
		if p.mask&Finish.WRAP:wrap=tint
		if p.mask&Finish.TRIM:gild=tint
		if p.mask&Finish.WOOD:
			if p.surface=="wrap" and mode in ["crossbow","repeater"]:
				wrap=tint
				cross_grip=true
			elif mode!="tome":wood=tint
		if p.mask&Finish.STRING:cord=tint
		if p.mask&Finish.JEWEL:
			gem_pommel=p.part=="Knaufstein"
			gem=tint
	if wear<3 and (row.enchant>=0 or row.rune_color!="" or badge.stage>=3):
		edge=spirit

func _handle(start:float,end:float,thick:float)->void:
	super(start,end,thick)
	if row.is_empty() or wear==3:return
	for i in badge.stage:
		var t:float=-.083+i*.039
		_bar(0.,t,0.,t+.009,thick*1.32,thick*1.33,spirit,0.,7)

func _blade(start:float,length:float,breadth:float,bend:float)->void:
	super(start,length,breadth,bend)
	if row.is_empty() or wear==3:return
	# Binding stars are placed on both sides of the raised ridge.
	var span:=length*(.952+.015*rank+.014*(family%4))
	for j:int in badge.stage:
		var t:=.48+j*.074
		var y:=start+t*span
		var x:=bend*t*t*t
		var depth:=minf(.033,breadth*.48)*(1.-.273*t)+.002
		for side:int in [-1,1]:
			_cut_gem(x,y,depth*side,minf(.012,breadth*.28),minf(.025,length*.032),.006,spirit)

func _book()->void:
	super()
	if row.is_empty() or wear==3:return
	var lit:bool=row.get("rune_color","")!="" or row.get("enchant",-1)>=0
	var count:=maxi(int(badge.stage),int(lit))
	for j in count:
		var y:float=.022+j*.047
		_bar(-.014,y,.0,y+.021,.003,.004,spirit,.039,4)
		_bar(.0,y+.021,.014,y,.004,.003,spirit,.039,4)
