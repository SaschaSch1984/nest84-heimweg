extends SceneTree
# Exhaustive talent graph checks and persistent in-game routes.
const Classes=preload("res://classes.gd")
var g
var c
var checks=0
var failures=0
var legal=0
var tested=0

func _initialize():call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		if failures<12:printerr("FAIL ",label)
		failures+=1

# Independent breadth-first oracle over the graph starting from every
# learnt vertex, with a virtual source for an empty tree.
func all_routes():
	var parents=Classes.Book.PARENTS
	var incoming=[]
	var children=[]
	for i in 16:
		children.append([])
		var edges=0
		for j in parents[i]:
			edges|=1<<j
			children[j].append(i)
		incoming.append(edges)
	var staged=c.training(11)
	var saved=staged.masks[3]
	for mask in 65536:
		var valid=true
		for i in range(1,16):
			if mask&(1<<i) and not (mask&incoming[i]):
				valid=false
				break
		if not valid:continue
		legal+=1
		var queue=[]
		var distance=[]
		for i in 16:
			distance.append(0 if mask&(1<<i) else 100)
			if distance[i]==0:queue.append(i)
		if queue.is_empty():
			queue=[0]
			distance[0]=1
		while not queue.is_empty():
			var vertex=queue.pop_front()
			for dest in children[vertex]:
				if distance[dest]>distance[vertex]+1:
					distance[dest]=distance[vertex]+1
					queue.append(dest)
		staged.masks[3]=mask
		for goal in 16:
			tested+=1
			var route=c.talent_route(11,3,goal)
			ck(route.size()==distance[goal],"shortest route")
			var scratch=mask
			for i in route:
				ck(not (scratch&(1<<i)) and (i==0 or scratch&incoming[i]),"incremental route")
				scratch|=1<<i
			ck(scratch&(1<<goal),"route includes goal")
			if mask&(1<<goal):
				var free=true
				for edge in children[goal]:
					if mask&(1<<edge) and not (incoming[edge]&mask&~(1<<goal)):free=false
				ck(free==(c.dependent(11,3,goal)<0),"single refund eligibility")
	staged.masks[3]=saved
	ck(legal>100 and tested==legal*16,"graph coverage")

func study():
	var start=c.state.duplicate(true)
	ck(c.study(0,200)==0 and c.study(16,3)==0 and c.study(-1,1)==0 and c.study(1,0)==0 and c.study(5,-1)==0,"invalid or active study blocked")
	ck(start==c.state,"no failed study side effects")
	var q=g.s.build.duplicate()
	ck(c.study(5,17)==0 and c.training(5).xp==17,"retain partial XP")
	ck(c.study(5,1)==1 and c.training(5).level==2 and c.training(5).xp==0,"level threshold")
	ck(g.s.known[0].has(5) and g.s.known[1].has(c.BOOK[5][4]),"Q components unlocked")
	ck(c.study(5,24)==1 and c.training(5).level==3 and c.left(5)==6,"level three budget")
	ck(c.study(12,10000000)==55 and c.study(12,9)==0 and c.training(12).xp==0,"multiple levels and cap")
	ck(g.s.build==q and c.slot(0)==0 and c.slot(1)==-1 and g.s.rank==0,"do not switch build or classes")
	c.assign(5,1)
	var copy=c.training(5).duplicate(true)
	ck(c.study(5,22)==0 and c.training(5)==copy,"no second-slot duplicate")
	c.award(1)
	ck(c.training(5).remain==1 and c.training(0).xp==1,"main and side XP unaffected")
	c.unpair()
	ck(c.study(5,1)==0 and c.training(5).remain==1 and c.training(5).xp==1,"preserve half XP")

func route_ui():
	var school=g.hud.school
	var hud=g.hud
	hud.action("classes")
	hud.action("cl:pick:1")
	hud.action("cl:tree:2")
	hud.action("cl:node:15")
	var steps=c.talent_route(1,2,15)
	ck(steps.size()==6 and c.route_level(1,2,15)==3,"full route preview")
	hud.action("cl:route")
	hud.action("cl:route")
	ck(not c.learn_route(1,2,15,steps) and c.left(1)==2 and c.spent(1)==0,"shortfall blocks route without partial purchase")
	hud.action("cl:pick:5")
	hud.action("cl:tree:3")
	hud.action("cl:node:15")
	hud.action("cl:route")
	ck(c.spent(5)==0 and school.confirming("route"),"preview before first purchase")
	hud.back()
	ck(school.deep and not school.confirming("route") and c.spent(5)==0,"Esc cancels")
	hud.action("cl:route")
	hud.action("cl:node:14")
	hud.action("cl:route")
	ck(c.spent(5)==0 and school.confirming("route"),"another target needs confirmation")
	hud.action("cl:node:15")
	hud.action("cl:route")
	hud.action("cl:route")
	ck(c.spent(5)==6 and c.mastered(5) and c.selected(5)==3 and c.slot(1)==-1,"commit and auto-select only first specialization")
	ck(not c.learn_route(5,3,15,steps) and c.spent(5)==6,"no duplicate")
	var before=c.training(5).masks[3]
	ck(not c.unlearn(5,3,0) and c.training(5).masks[3]==before,"root blocker")
	hud.action("cl:undo")
	ck(c.spent(5)==6 and school.confirming("undo"),"undo confirmation")
	hud.action("cl:undo")
	ck(c.spent(5)==5 and c.left(5)==1 and not c.mastered(5),"single rollback")
	hud.action("cl:learn")
	ck(c.mastered(5),"single learn compatible")
	hud.action("cl:refund")
	ck(c.spent(5)==6,"branch refund confirmation")
	hud.action("cl:refund")
	ck(c.spent(5)==0,"branch refund")
	# Preserve a fork if the other parent still connects it.
	for n in [0,1,2,5]:ck(c.learn(5,3,n),"fork")
	ck(c.unlearn(5,3,1) and not c.unlearn(5,3,2) and c.is_trained(5,3,5),"alternate predecessor")
	var opt=c.talent_route(5,3,15)
	ck(opt.size()==3 and c.route_level(5,3,15)==3,"reuse learnt anchor")
	ck(not c.learn_route(5,3,15,steps) and c.left(5)==3,"stale path refused")
	ck(c.learn_route(5,3,15,opt) and c.mastered(5),"reused path committed")
	ck(c.learn_route(12,0,15,c.talent_route(12,0,15)) and c.learn_route(12,1,15,c.talent_route(12,1,15)) and c.selected(12)==0,"preserve existing specialization")
	for args in [[0,0,16],[0,7,0],[-1,0,0],[16,0,1],[9,1,-1]]:
		ck(c.talent_route(args[0],args[1],args[2]).is_empty() and not c.unlearn(args[0],args[1],args[2]),"invalid coordinate")
	c.assign(5,1)
	ck(c.mastered(5) and c.weights.size()>0,"recomputed effects")

func run():
	var temp=OS.get_environment("XDG_DATA_HOME").simplify_path()
	if not temp.begins_with("/tmp/") or not OS.get_user_data_dir().begins_with(temp+"/"):
		quit(3)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if not g.slots_empty():
		quit(3)
		return
	await g.begin(0)
	g.set_process(false)
	g.show_screen("")
	g.optsound=false
	c=g.classes
	all_routes()
	study()
	route_ui()
	var saved=c.state.duplicate(true)
	var weights=c.weights.duplicate(true)
	var skills=g.s.known.duplicate(true)
	g.save_game()
	g.to_title()
	await g.begin(-1)
	ck(saved==c.state and c.weights==weights and skills==g.s.known,"save roundtrip")
	print("Routes88 valid masks ",legal," targets ",tested," checks ",checks," failures ",failures)
	for player in g.soundbanks:player.stop()
	await create_timer(.2).timeout
	g.queue_free()
	await process_frame
	quit(1 if failures>0 else 0)
