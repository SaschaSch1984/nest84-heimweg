extends SceneTree
const Axis=preload("res://ost/achse.gd")
func _initialize():
	var route=Axis.new()
	var fail=0
	for name in Axis.ORTE:
		var s=Axis.ORTE[name]
		print(name," ",s," ",route.pos(s)," width ",route.width(s)," tangent ",route.tangent(s))
	var err=0.
	var at=0.
	var count=0
	var stations=PackedFloat64Array()
	for i in range(15812):stations.append(i)
	for place in Axis.TRACK:
		for j in range(-256,257):
			var d=place[0]+j/32.
			if d>=0. and d<=route.length():stations.append(d)
	var yaw=0.
	for i in stations:
		var tangent=route.tangent(i)
		var heading=route.tangent(i+.05)
		yaw=maxf(yaw,absf(rad_to_deg(tangent.angle_to(heading))))
		if absf(tangent.length()-1.)>.00001 or route.width(i)<.49 or route.width(i)>2.:fail+=1
		for dir in [-1,0,1]:
			var p=route.pos(i,route.width(i)*dir)
			var n=route.nearest(Vector2(p.x,p.z))
			count+=1
			if absf(n-i)>err:err=absf(n-i);at=i
	if route.pos(-5.)!=route.pos(0.) or route.pos(route.length()+5.)!=route.pos(route.length()):fail+=1
	for marker in [["osttor",828,21,-147],["rand",1024,9.2571,-147],["p04",9730.7778,16,128],["markthalle",12160,23.99,512],["wohnung",14199,27,-1518]]:
		if route.pos(Axis.ORTE[marker[0]]).distance_to(Vector3(marker[1],marker[2],marker[3]))>.003:fail+=1
	if err>.005 or yaw>1.5:fail+=1
	print("MAP count=",count," max_error_m=",err," at=",at," max_turn_deg_per_5cm=",yaw," failures=",fail)
	quit(0 if fail==0 else 1)
