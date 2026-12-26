extends SceneTree
# Geometry unit test. The complete actor, wearables, expressions and mirror
# are exercised independently. Constant colours here expose shape collisions.
const Actor=preload("res://actors.gd")
const Portrait=preload("res://figures813/e1_portrait.gd")
var checks:=0
var failures:=0
var builds:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		if failures<=10:printerr("FAIL ",label)

func head(kind:String,n:int,tone:=Color("eeb081"))->Array:
	var a=Actor.new()
	a.kind=kind
	a.heritage=n
	a.e1_role="person"
	var p=Portrait.new()
	var female:=Actor.VILLAGERS.find(kind)>=5
	p.make(a,Vector3.UP*.229,Color("346982"),tone,Color("613d28"),female)
	var label:=kind+" "+str(n)
	check(a.a.size()>0 and a.a.size()%3==0 and a.a.size()==a.cs.size() and a.a.size()==a.ns.size() and a.a.size()==a.portrait_uv.size(),label+" complete channels")
	check(p.shape==n%4,label+" family")
	var stage:=Actor.VILLAGERS.find(kind)%5
	var age:float=[1.,1.,1.09,1.09,1.25][stage]
	var sides:=[0,0]
	var skin:=0
	var valid:=true
	for i in a.portrait_uv.size():
		var uv:Vector2=a.portrait_uv[i]
		var point:Vector3=a.a[i]
		if not point.is_finite() or not uv.is_finite() or not a.ns[i].is_finite():
			valid=false
			break
		if uv.x>.5 and uv.x<1.5:
			if not is_equal_approx(uv.x,age) or not is_equal_approx(uv.y,.229):valid=false
			skin+=1
		elif uv.x>5.5:
			if absf(uv.x-6.)>.048:valid=false
			sides[int(point.x>0)]+=1
	check(valid and skin>0,label+" age/position")
	check(sides[0]>300 and sides[0]==sides[1],label+" eyelids")
	var result:=[hash(a.a),hash(a.cs),hash(a.portrait_uv)]
	a.free()
	builds+=1
	return result

func _initialize():
	Portrait.prepare()
	Portrait.prepare()
	var first:=head("girl",3)
	for id:String in Actor.VILLAGERS:
		var seen:=[]
		for heritage in Actor.LIFE_PALETTE.size():
			var token:=head(id,heritage)
			check(token[0] not in seen,id+" distinct shape "+str(heritage))
			seen.append(token[0])
	var pigment:=head("girl",3,Color("784436"))
	check(first[0]==pigment[0] and first[1]!=pigment[1] and first[2]==pigment[2],"pigment independent")
	check(first==head("girl",3),"rebuild after the other families")
	check(Portrait._sockets.size()<=48 and Portrait._study_heads.is_empty(),"cache bounds and hero isolation")
	print("E2 heads builds=",builds," checks=",checks," failures=",failures)
	quit(1 if failures>0 else 0)
