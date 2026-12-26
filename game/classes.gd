extends RefCounted
## Progress is stored independently from the Q recipe, player level and rank.
const Book=preload("res://class_book.gd")
const BOOK=Book.BOOK
const MAX=56
var g
var weights={}
var all_trees=[]
var state={}
var recent=""
var changed_classes=[]
func _init():
	for i in 16:
		for j in 7:all_trees.append(Book.tree(i,j))
func limited(data,key,fallback,lo,hi):
	var n=data.get(key,fallback)
	return clampi(n,lo,hi) if typeof(n)==TYPE_INT else fallback
func init_save(which):
	var new_start=which>=0
	var s=g.s
	var source=s.get("disciplines",{})
	if not source is Dictionary:source={}
	var c=clampi(which if new_start else s.build[0],0,15)
	var primary=limited(source,"main",c,0,15)
	var other=limited(source,"second",-1,-1,15)
	state={"main":primary,"second":other if primary!=other else -1,"list":[]}
	var rows=source.get("list",[])
	if not rows is Array:rows=[]
	for i in 16:
		var old=rows[i] if i<rows.size() and rows[i] is Dictionary else {}
		var level=limited(old,"level",1,1,MAX)
		var data={"level":level,"xp":limited(old,"xp",0,0,need(level)-1),"selected":limited(old,"selected",0,0,6),"masks":[0,0,0,0,0,0,0],"remain":limited(old,"remain",0,0,1)}
		var saved=old.get("masks",[])
		var left=2*level
		for j in 7:
			if not saved is Array or j>=saved.size() or not saved[j] is int:continue
			for n in 16:
				if left>0 and (saved[j] & (1<<n)) and connects(data.masks[j],n):
					data.masks[j]|=1<<n
					left-=1
		state.list.append(data)
	s.disciplines=state
	if new_start:
		var elem=BOOK[c][4]
		s.build=[c,elem,0,0]
		s.known=[[c],[elem],[0],[0]]
		if elem!=0:s.known[1].append(0)
	recent=""
	changed_classes=[]
	recompute()

func need(lv):return 12+lv*6
func training(c):return state.list[c]
func slot(i):return state.main if i==0 else state.second
func active(c):return c>=0 and c in [state.main,state.second]
func tree(c,j):return all_trees[c*7+j]
func count_bits(mask):
	var count=0
	while mask>0:
		count+=1
		mask&=mask-1
	return count
func spent(c):
	var n=0
	for mask in training(c).masks:n+=count_bits(mask)
	return n
func left(c):return training(c).level*2-spent(c)
func is_trained(c,j,n):return (training(c).masks[j]&(1<<n))!=0
func connects(mask,n):
	if n==0:return true
	for p in Book.PARENTS[n]:
		if mask&(1<<p):return true
	return false
func available(c,j,n):return connects(training(c).masks[j],n) and not is_trained(c,j,n)
func selected(c):return training(c).selected
func branch(c):return BOOK[c][5][selected(c)]
func element(c):
	return branch(c)[1] if is_trained(c,selected(c),0) else BOOK[c][4]
func mastered(c):return is_trained(c,selected(c),15)
func label(c):
	if c<0:return "Freie Nebenklasse"
	return branch(c)[0] if is_trained(c,selected(c),0) else BOOK[c][0]

# Both combat training and independent study use the same level thresholds.
# The caller owns the XP split, toasts and save so neither path double counts.
func _advance(c,points):
	var r=training(c)
	var old=r.level
	if old>=MAX or points<=0:return 0
	r.xp+=points
	while r.level<MAX and r.xp>=need(r.level):
		r.xp-=need(r.level)
		r.level+=1
	if r.level==MAX:r.xp=0
	if old<2 and r.level>=2:
		# Q components survive class changes, refunds and changes to the study goal.
		for p in [[0,c],[1,BOOK[c][4]]]:
			if p[1] not in g.s.known[p[0]]:g.s.known[p[0]].append(p[1])
	return r.level-old

func study(c,amount):
	if state.is_empty() or not c is int or c<0 or c>=16 or active(c):return 0
	if not (amount is float or amount is int) or amount<=0 or not is_finite(amount):return 0
	return _advance(c,int(amount))

func award(amount):
	if amount<=0 or state.is_empty():return
	changed_classes=[]
	for i in 2:
		var c=slot(i)
		if c<0:continue
		var r=training(c)
		if r.level==MAX:continue
		var xp=int(amount)
		if i==1:
			var total=xp+r.remain
			xp=total>>1
			r.remain=total%2
		if _advance(c,xp)>0:changed_classes.append(BOOK[c][0]+" "+str(r.level))
	if not changed_classes.is_empty():
		recent="   ·   ".join(changed_classes)
		g.toast(recent+"    ·    Talente [X]")

func recompute():
	weights.clear()
	for i in 2:
		var c=slot(i)
		if c<0:continue
		var j=selected(c)
		for n in range(1,15):
			if not is_trained(c,j,n):continue
			var key=tree(c,j)[n]
			weights[key]=amount(key)+1
func amount(key):return weights.get(key,0)

func save():
	recompute()
	g.save_game()

func assign(c,i):
	if c<0 or c>15 or i not in [0,1]:return false
	if slot(i)==c:return false
	if i==0:
		if state.second==c:state.second=state.main
		state.main=c
	elif c==state.main:
		if state.second<0:return false
		state.main=state.second
		state.second=c
	else:state.second=c
	reset_chain()
	save()
	return true
func unpair():
	state.second=-1
	reset_chain()
	save()
func activate(c,j):
	if c<0 or c>15 or j<0 or j>=7:return false
	training(c).selected=j
	save()
	return true
func learn(c,j,n):
	if c<0 or c>15 or j<0 or j>6 or n<0 or n>15:return false
	if left(c)<1 or not available(c,j,n):return false
	training(c).masks[j]|=1<<n
	if n==0 and not is_trained(c,selected(c),0):training(c).selected=j
	save()
	return true
# A single predecessor is enough. Parents are sorted topologically, so
# taking the cheapest predecessor is optimal. A tie favors the left path.
func _valid_node(c,j,n):
	return not state.is_empty() and c is int and j is int and n is int and c>=0 and c<16 and j>=0 and j<7 and n>=0 and n<16
func talent_route(c,j,n):
	if not _valid_node(c,j,n):return []
	var mask=training(c).masks[j]
	if mask&(1<<n):return []
	var costs=[]
	var from_node=[]
	for k in n+1:
		var previous=-1
		if (mask&(1<<k))==0:
			for pred in Book.PARENTS[k]:
				if previous<0 or costs[pred]<costs[previous]:previous=pred
		from_node.append(previous)
		costs.append(0 if mask&(1<<k) else (1 if previous<0 else costs[previous]+1))
	var missing=[]
	var step=n
	while step>=0 and costs[step]>0:
		missing.push_front(step)
		step=from_node[step]
	return missing
func route_level(c,j,n):
	if not _valid_node(c,j,n):return -1
	var shortage=maxi(0,talent_route(c,j,n).size()-left(c))
	return training(c).level+int((shortage+1)/2)
func learn_route(c,j,n,confirmed_steps):
	var steps=talent_route(c,j,n)
	if steps.is_empty() or steps!=confirmed_steps or left(c)<steps.size():return false
	# Validate against a scratch mask first, then commit exactly once.
	var data=training(c)
	var mask=data.masks[j]
	for step in steps:
		if not connects(mask,step):return false
		mask|=1<<step
	var first=steps[0]==0 and not is_trained(c,selected(c),0)
	data.masks[j]=mask
	if first:data.selected=j
	save()
	return true
func dependent(c,j,n):
	if not _valid_node(c,j,n) or not is_trained(c,j,n):return -1
	var after=training(c).masks[j]&~(1<<n)
	for k in range(n+1,16):
		if (after&(1<<k)) and not connects(after,k):return k
	return -1
func unlearn(c,j,n):
	if not _valid_node(c,j,n) or not is_trained(c,j,n) or dependent(c,j,n)>=0:return false
	training(c).masks[j]&=~(1<<n)
	save()
	return true
func refund(c,j):
	if c<0 or c>15 or j<0 or j>6:return false
	var slots=training(c).masks
	var count=count_bits(slots[j])
	slots[j]=0
	save()
	return count
func reset_chain():
	if g.battle is Object and "link_time" in g.battle:
		g.battle.link_time=0.
		g.battle.link_source=-1

func chain_for(c):
	var b=g.battle
	return c>=0 and active(c) and b.link_time>0 and b.link_source>=0 and b.link_source!=c and active(b.link_source)
func mana(c):
	var charged=chain_for(c) and BOOK[g.battle.link_source][3]==2
	return maxi(3,Book.MANA[c]-2*amount("cost")-(8 if charged else 0))
func cooldown(c):
	var charged=chain_for(c) and BOOK[g.battle.link_source][3]==1
	return Book.CD[c]*(1.-amount("haste")*.10)*(.65 if charged else 1.)
func damage_factor(u):
	if weights.is_empty():return 1.
	var bonus=0.
	if amount("near") or amount("far"):
		var d=u.p.distance_squared_to(g.a)
		if d<=16.:bonus+=amount("near")*.09
		if d>=49.:bonus+=amount("far")*.13
	if u.hp<u.maxhp*.30:bonus+=amount("finish")*.14
	if u.hp>u.maxhp*.8:bonus+=amount("fresh")*.14
	if u.id in g.battle.MAJOR:bonus+=amount("giant")*.10
	if u.ice>0. or u.rooted>0. or u.slow>0.:bonus+=amount("mark")*.13
	return 1.+bonus
func kill_bonus():
	if amount("leech"):g.battle._heal(g.maxhp()*.04*amount("leech"))
	if amount("spark"):g.s.mp=minf(g.maxmp(),g.s.mp+amount("spark")*5.)
func protection(heavy):
	var n=.06*amount("ward")
	if g.s.hp<.35*g.maxhp():n+=amount("last")*.14
	if heavy:n+=amount("armor")*.12
	return maxf(.36,1.-n)
func recharge_arts(dt,b):
	b.link_time=maxf(0.,b.link_time-dt)
	for i in 2:b.art_cd[i]=maxf(0.,b.art_cd[i]-dt)

func cast(i):
	if i not in [0,1] or g.menu!="" or not g.started:return false
	var b=g.battle
	var c=slot(i)
	if c<0:
		g.toast("Wähle mit X eine Nebenklasse.")
		return false
	if b.art_cd[i]>0.:
		g.toast("%s   ·   %.1f s"%[BOOK[c][1],b.art_cd[i]])
		return false
	var mp=mana(c)
	if g.s.mp<mp:
		g.toast("Es fehlen %d Mana."%ceili(mp-g.s.mp))
		return false
	var joined=chain_for(c)
	var from=BOOK[b.link_source][3] if joined else -1
	g.s.mp-=mp
	b.art_cd[i]=cooldown(c)
	var mult=1.+amount("art")*.12+minf(.30,(training(c).level-1)*.006)
	if joined:
		mult+=amount("duo")*.20
		if from==0:mult+=.35
		if from==3:b._heal(g.maxhp()*.10)
	var e=element(c)
	var col=b.COLORS[e]
	var recipe=[c,e,0,1]
	var n=(31.+g.s.lv*3.6+g.s.power*4.)*g.inv.factor(recipe)*mult
	var foe=b._nearest(g.a,15.)
	var dir=g.face
	if foe!=null and foe.p.distance_to(g.a)>.05:dir=g.a.direction_to(foe.p)
	var at=foe.p if foe!=null else g.a+dir*4.5
	g.face=dir
	g.pulse(g.a,col,1.58,.4)
	g.snd("spell")
	b._label(g.a,("Kombo · " if joined else "")+BOOK[c][1],col)
	g.codex.event(10)
	b.link_source=c
	b.link_time=5.+2.*amount("chain") if state.second>=0 else 0.
	match c:
		0:
			b._slash(g.a,dir,col)
			b._slash(g.a,-dir,col)
			b._zone(g.a,4.5,recipe,n*.73)
			b.jobs.append({"kind":"circle","wait":.34,"build":recipe,"p":g.a,"n":n,"radius":4.5})
		1:
			for side in [-1,1]:
				b._summon(recipe,9.,side)
				b.spirits.back().amplify=mult
		2:
			for j in [-1,0,1]:b._lance(g.a,g.a+dir.rotated(.23*j)*15.,recipe,n*.80)
		3:
			b.shield=maxf(5.,b.shield)
			b._heal(g.maxhp()*.12)
			b._zone(g.a,5.,recipe,n*.91)
		4:
			for j in range(-4,5):g.beam(g.a,g.a+dir.rotated(j*.16)*10.,col)
			for u in g.units:
				if b._hostile(u) and u.p.distance_to(g.a)<=10. and dir.dot(g.a.direction_to(u.p))>.78:b._magic(u,recipe,n*1.76)
			b.haste=maxf(b.haste,3.)
		5:
			var seen=[]
			for j in 3:
				var u=b._nearest(g.a,13.,seen)
				if u==null:break
				seen.append(u)
				u.rooted=maxf(u.rooted,1.1 if u.id in b.MAJOR else 2.4)
				g.beam(g.a,u.p,col)
				b._magic(u,recipe,n*1.13)
				b._heal(4.+g.s.lv*.4)
		6:
			b._heal(g.maxhp()*.24)
			b._zone(g.a,6.,recipe,n*.77)
		7:
			b.hidden=maxf(b.hidden,1.4)
			var seen=[]
			for j in 5:
				var u=b._nearest(g.a,14.,seen)
				if u==null:break
				g.beam(g.a,u.p,col)
				seen.append(u)
				b._magic(u,recipe,n*1.38)
		8:
			b._lance(g.a,g.a+dir*17.,recipe,n*1.02)
			b._zone(at,2.4,recipe,n*.8)
		9:
			g.beam(g.a,at,col)
			for u in g.units:
				if b._hostile(u) and u.p.distance_to(at)<=4.:u.fragile=maxf(u.fragile,3.)
			b._zone(at,4.,recipe,n*.55)
			b.jobs.append({"kind":"circle","build":recipe,"p":at,"wait":.62,"n":n*.90,"radius":4.})
		10:
			var marker=b._mark(at,5.,col)
			var orb=MeshInstance3D.new()
			var sphere=SphereMesh.new()
			sphere.material=g.solid(col)
			sphere.radius=.92
			sphere.height=1.84
			orb.mesh=sphere
			marker.add_child(orb)
			orb.position=Vector3(0,8.,0)
			b.jobs.append({"kind":"meteor","wait":1.,"p":at,"build":recipe,"n":n*2.33,"radius":5.,"marker":marker,"orb":orb})
		11:
			for j in 4:b.jobs.append({"kind":"spin","wait":.025+.32*j,"build":recipe,"n":n*.47,"radius":3.8})
			b.dashcd=0.
		12:
			for j in 6:b.jobs.append({"kind":"dart","wait":.04+.26*j,"build":recipe,"n":n*.34})
			b.restore_mp=maxf(b.restore_mp,4.)
		13:
			for u in g.units:
				if b._hostile(u) and u.p.distance_to(at)<=5.:u.rooted=maxf(u.rooted,1.15 if u.id in b.MAJOR else 3.)
			for j in 3:
				b.jobs.append({"kind":"circle","wait":.05+j*.90,"p":at,"build":recipe,"n":n*.49,"radius":5.})
				b.jobs.append({"kind":"heal","wait":.05+j*.9})
		14:
			b._summon(recipe,7.)
			b.spirits.back().amplify=mult
			if foe!=null:foe.fragile=maxf(4.,foe.fragile)
			var tip=g.a+dir*12.
			b._lance(g.a,tip,recipe,n*.61)
			b.jobs.append({"kind":"return","wait":.84,"p":tip,"build":recipe,"n":n*.61})
		15:
			b.hidden=maxf(b.hidden,1.2)
			for j in 3:
				var point=at+dir.rotated(j*TAU/3.)*1.27
				b.jobs.append({"kind":"rune","wait":.21+.42*j,"p":point,"build":recipe,"n":n*.64,"marker":b._mark(point,2.75,col)})
	if mastered(c):
		match branch(c)[2]:
			0:b.blessings=3
			1:
				b.haste=maxf(b.haste,5.)
				b.dashcd=0.
			2:b.jobs.append({"kind":"circle","wait":1.7 if c==10 else .7,"build":recipe,"n":n*.78,"p":at,"radius":4.2})
			3:
				g.s.mp=minf(g.maxmp(),g.s.mp+12.)
				b.restore_mp=maxf(b.restore_mp,4.)
			4:
				b.shield=maxf(b.shield,4.)
				b.mirror=maxf(b.mirror,3.)
			5:b._heal(g.maxhp()*.14)
			6:
				b._summon(recipe,6.)
				b.spirits.back().amplify=mult
	return true
