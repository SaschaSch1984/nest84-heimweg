extends RefCounted
## A single wet basin stitched into the river at both ends. Dry quays are
## separate from the launch cradle, the moving ferry and the ship's fittings.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const INK=Color("2a3340")
const WOOD=Color("744633")
const GOLD=Color("e9b55e")
const TEAL=Color("167575")
const RED=Color("b84534")
const ROPE=Color("edc685")
const ROCK=Color("726961")
const TILES=[Color("ad9374"),Color("aa8d70"),Color("bfa482"),Color("aa937d"),Color("9e896b")]
static func build(b):
	var old=b.rng.seed
	var state=b.rng.state
	b.rng.seed=245249
	b._space()
	b._block(-123,24,46,40)
	b._b(-123,-5.95,24,46,.30,40,Color("193c42"))
	# No walls on the two open channels at 18..26 m.
	wall(b,Vector3(-146,0,4),X,-Z,46)
	wall(b,Vector3(-146,0,44),X,Z,46)
	for x in [-146,-100]:
		var d=X*signf(x+123)
		wall(b,Vector3(x,0,4),Z,d,14)
		wall(b,Vector3(x,0,26),Z,d,18)
	b._done("Westkai_Basalt")
	# Flagstones. Keep the two banks level across the entire landing width.
	pave(b,-149, -99,-11,4)
	pave(b,-149, -99,44,58)
	pave(b,-149,-146,4,18)
	pave(b,-149,-146,26,44)
	pave(b,-100,-97,4,18)
	pave(b,-100,-97,26,44)
	b._done("Westkai_Pflaster",false)
	for end in [0,1]:
		var z=4.+40.*end
		var d=1.-end*2.
		for i in 12:
			b._b(-104+(i-5.5)*.331,.012,z-d*1.35,.312,.035,2.7,b._tone(Color("b98152"),.12))
		for s in [-1,1]:
			var p=Vector3(-104.+2.34*s,0.,z-.42*d)
			b._block(p.x,p.z,.26,.26)
			b._tube(p-Y*1.75,p+Y*3.47,.15,.115,WOOD)
			for y in [.18,.76,2.87,3.39]:
				b._tube(p+Y*y,p+Y*(y+.075),.17,.17,INK)
			b._tube(p+Y*3.47,p+Y*3.89,.23,.012,GOLD,6)
			b._lantern(p+Vector3(-.39*s,2.21,0))
			b._beam(p+Y*2.85,p+Vector3(-.63*s,2.85,0),.09,WOOD)
			var col=TEAL if end==0 else RED
			b._banner(p+Vector3(.32*s,3.17,0),.55,1.43,col)
			b._b(p.x,.011,z-1.42*d,.3,.04,2.84,INK)
			for k in 6:b._b(p.x,.042,z-(k*.47+.2)*d,.29,.03,.19,GOLD)
		for k in 3:
			var p=Vector3(-104.,.054,z-d*(1.+.47*k))
			for s in [-1.,1.]:b._beam(p,p+Vector3(s*.36,0,-.22*d),.043,ROPE)
	b._done("Westkai_Faehrzeichen")
	# Two rub rails and mooring eyes on each waterfront, away from the berths.
	for x in [-146.,-100.]:
		for z in [6.,11.,16.,28.,33.,38.,42.]:
			var dir=signf(x+123.)
			var p=Vector3(x+.26*dir,0,z)
			b._tube(p-Y*1.95,p+Y*.64,.21,.17,WOOD)
			b._tube(p+Y*.55,p+Y*.68,.205,.21,INK)
			b._tube(p+Y*.38,p+Y*.49,.197,.197,GOLD)
			b._ring(p+X*.17*dir+Y*.17,Z*.154,Y*.15,.028,INK,9)
			b._block(p.x,p.z,.31,.31)
			if z==6. or z==42.:
				b._tube(p+Y*.65,p+Y*2.5,.11,.08,WOOD)
				b._lantern(p+Y*2.74)
	b._done("Westkai_Dalben")
	for x in [-111.2,-136.9]:
		for i in 3:
			var p=Vector3(x+i*.61,0.,3.18)
			b._tube(p,p+Y*.54,.266,.29,WOOD)
			for h in [.06,.43]:b._tube(p+Y*h,p+Y*(h+.055),.3,.3,INK)
			for n in 3:b._ring(p+Y*(.6+n*.043),X*.24,Z*.23,.042,ROPE,11)
		b._block(x+.61,3.18,1.78,.53)
	b._done("Westkai_Tauwerk")
	# Small brass-legged escapees from the apprentice's lobster pot.
	for i in 4:
		var p=Vector3(-109.45+i*.36,.075,2.62+sin(i*4.)*.29)
		b._blob(p,Vector3(.116,.083,.086),RED,6)
		for side in [-1,1]:
			for j in 3:
				b._beam(p+X*(side*.068),p+Vector3(side*.16,-.059,(j-1)*.075),.023,RED)
			b._blob(p+Vector3(side*.116,.05,-.087),Vector3(.052,.048,.045),Color("e45f2d"),5)
			b._blob(p+Vector3(.045*side,.071,-.042),Vector3.ONE*.021,INK,4)
	b._done("Westkai_Ausreisser",false)
	b.get_child(-1).visibility_range_end=32.
	b.rng.seed=old
	b.rng.state=state

static func wall(b,p,u,v,n):
	var center=p+u*(n*.5)+v*.255
	b._b(center.x,-3.04,center.z,n*u.x+.48*absf(v.x),5.92,n*u.z+.48*absf(v.z),Color("49454a"))
	for row in 4:
		for i in n:
			var k=p+u*(i+.5)+v*.195-Y*(row*.332+.19)
			var tint=Color("484d45") if row>=2 else ROCK
			var size=u*.988+Y*.319+v.abs()*.384
			b._box(k,size,b._tone(tint,.16))
	for i in n:
		b._box(p+u*(i+.5)+v*.225-Y*.06,u*.986+Y*.16+v.abs()*.45,b._tone(Color("d4b68b"),.13))
static func pave(b,x0,x1,z0,z1):
	var cx=(x1+x0)*.5
	var cz=(z0+z1)*.5
	b._face(Vector3(cx,-.003,cz),Z*((z1-z0)*.5),X*((x1-x0)*.5),ROCK)
	for j in (z1-z0)*2:
		var x=float(x0)
		while x<x1:
			var w=minf(x1-x,.56 if j%2==0 and x==x0 else 1.12)
			if w>.035:b._face(Vector3(x+w*.5,.002,z0+.25+j*.5),Z*.242,X*(w*.5-.011),TILES[b.rng.randi_range(0,4)])
			x+=w

# Local props follow the animated torso. No edits to 03's shared meshes or materials.
static func costume(land,actor,key):
	if not actor.rig.has("trunk"):return
	var b=land.get_script().new()
	b.material=land.material
	b._space()
	var mid=Vector3(0,.27,.25)
	if key=="kai816_master":
		b._tube(Y*.52,Y*.604,.208,.153,Color("ba2820"),14)
		b._tube(Y*.54,Y*.569,.22,.21,Color("eb4331"),14)
		b._beam(Vector3(.1,.55,-.17),Vector3(-.094,.33,-.209),.082,RED)
		b._beam(Vector3(.1,.55,-.17),Vector3(.14,.37,-.203),.064,Color("d03318"))
	elif key=="kai816_wood":
		for i in 4:
			var p=mid+Y*(i*.096-.11)
			var extent=.38+.04*(i%3)
			b._tube(p-X*extent,p+X*extent,.059,.054,WOOD,8)
			for side in [-1,1]:
				b._tube(p+X*extent*side,p+X*(extent+.006)*side,.045,.045,ROPE,7)
		for s in [-1.,1.]:b._ring(mid+X*.21*s+Y*.037,Z*.082,Y*.24,.022,ROPE,9)
	else:
		b._tube(mid-Y*.23,mid+Y*.09,.109,.176,Color("a46630"),12)
		for i in 7:b._ring(mid+Y*(i*.046-.205),X*(.117+i*.01),Z*(.117+i*.01),.02,ROPE,12)
		for i in 10:
			var end=mid+(Y*(.22+.04*(i%3))+X.rotated(Y,2.4*i)*.19)
			b._tube(mid,end,.023,.04,Color("527741"),5)
			b._blob(end,Vector3(.049,.064,.052),Color("a184bb") if i%2 else Color("f5edbd"),5)
	b._done("Hafen_Tracht",false)
	var prop=b.get_child(0)
	b.remove_child(prop)
	b.free()
	prop.visibility_range_end=30.
	actor.rig.trunk.add_child(prop)
