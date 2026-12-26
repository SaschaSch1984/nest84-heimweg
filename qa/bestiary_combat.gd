extends SceneTree
var g
var world:Node3D
var h=preload("res://fight.gd").new()
var s={"hp":1000,"lina":0,"build":[0,0,0,0],"rose":0}
var a=Vector2(4,0)
var blocks={}
var wild86=preload("res://wild86.gd").new()
var room="arena"
var classes
var inv
var route=[]
var codex
var GOLD=Color.GOLD
var RED=Color.RED
var GREEN=Color.GREEN
var units=[]
var failures=0
var checks=0
func _initialize():
	g=self
	h.g=self
	inv=self
	codex=self
	classes=self
	world=Node3D.new()
	root.add_child(world)
	call_deferred("run")
func v3(p,y=0.):return Vector3(p.x,y,p.y)
func angle(p):return -p.angle()-PI*.5
func amount(_k):return 0
func defense():return 1.
func protection(_a):return 1.
func wear(_a,_b):pass
func solid(col):
	var m=StandardMaterial3D.new()
	m.albedo_color=col
	return m
func maxhp():return 1000
func event(_a):pass
func snd(_a):pass
func pulse(_p,_b,_c,_d=.4):pass
func beam(_p,_b,_c):pass
func key_at(_p):return 0
func passable(p):
	for b in blocks.get(0,[]):
		if b.has_point(p):return false
	return true
func dungeon():return false
func make_actor(id,p,scale0):
	var ob=h.Beasts.actor(id)
	world.add_child(ob)
	ob.setup(id)
	ob.scale=Vector3.ONE*scale0
	ob.position=v3(p)
	return ob
func check(cond,label):
	checks+=1
	if not cond:
		failures+=1
		print("FAIL ",label)
func spawn(kind):
	s.hp=1000
	h.hurts=0.
	h.hidden=0.
	h.roll=0.
	var key="hw001"
	for i in 100:
		var k=h.Beasts.id(i)
		if h.Beasts.row(k)[4]==kind:key=k;break
	h.spawn(key,Vector2.ZERO)
	var u=units.back()
	u.hp-=20
	u.anger=true
	a=Vector2(h.combat_stats[key][3]*.87,0.)
	h._warn(u)
	return u
func run():
	for kind in h.BestiaryHits.WINDOWS:
		var u=spawn(kind)
		check(u.warning.visible and u.wind>0.,kind+" warns")
		check(h.BestiaryHits.contains(u,a),kind+" hits origin")
		check(not h.BestiaryHits.contains(u,Vector2(10,10)),kind+" does not hit outside")
		for j in 160:
			h.hurts=maxf(0,h.hurts-.01)
			h._ai(u,.01)
			if u.wind<=0.:break
		check(s.hp<1000,kind+" damage")
		check(not u.warning.visible,kind+" clears warning")
		if kind=="drain":check(u.hp>u.maxhp-20,"drain life regained")
		if kind=="twin":check(u.repeat_move and h.blows_taken>1,"twin repeat")
		if kind=="ring":check(not h.BestiaryHits.contains(u,Vector2(.6,0)),"safe center")
		if kind=="rain":check(h.BestiaryHits.contains(u,u.stars[1]),"rain overlap")
		if kind=="fan":check(not h.BestiaryHits.contains(u,Vector2(.1,2.1)),"fan outside")
		if kind=="charge" or kind=="leap":check(u.p.distance_to(u.aim)<.001,kind+" arrived")
		u=spawn(kind)
		h.roll=.2
		h._strike(u)
		check(s.hp==1000,kind+" roll")
		u=spawn(kind)
		h.hidden=.6
		h._strike(u)
		check(s.hp==1000,kind+" hidden")
		u=spawn(kind)
		u.ice=1.
		var rem=u.wind
		h._ai(u,.1)
		check(u.wind==rem and u.p==Vector2.ZERO,kind+" frozen")
		h._cancel(u)
		check(not u.warning.visible and u.wind==0.,kind+" cancel")
	for kind in ["leap","charge"]:
		blocks[0]=[Rect2(1.05,-2,.015,4)]
		var u=spawn(kind)
		h._strike(u)
		check(u.p.x<1.05 and s.hp==1000,kind+" blocked")
		blocks.clear()
		u=spawn(kind)
		u.rooted=.4
		h._ai(u,.02)
		check(u.wind==0 and not u.warning.visible,kind+" rooted")
		u=spawn(kind)
		room=""
		h._ai(u,.1)
		check(u.wind==0 and not u.anger and u.p==u.home,kind+" city")
		room="arena"
	for i in 100:
		var k=h.Beasts.id(i)
		h.spawn(k,Vector2(24,16))
		var u=units.back()
		u.turn=2
		u.hp=roundi(u.maxhp*.27)
		u.anger=true
		var kind=u.species[4]
		var count=h.blows_taken
		a=u.p+Vector2.RIGHT*h.combat_stats[k][3]*.87
		h.hurts=0.
		s.hp=1000.
		h._warn(u)
		check(u.warning.global_position.is_zero_approx(),k+" global location")
		check(abs(u.duration-h.BestiaryHits.WINDOWS[kind][1]*(.85 if k in h.MAJOR else 1.))<.001,k+" timing")
		for j in 290:
			h.hurts=maxf(0,h.hurts-.01)
			h._ai(u,.01)
			if u.wind<=0.:break
		check(s.hp<1000,k+" took damage")
		check(not u.warning.visible and u.wind<=0,k+" warning done")
		check(h.blows_taken-count==(2 if k in h.MAJOR or kind=="twin" else 1),k+" strikes")
	print(checks," checks done, ",failures," failures")
	quit(failures)
