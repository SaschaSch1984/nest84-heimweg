extends "res://legion_ledger.gd"
const Coins=preload("res://coins810.gd")
## Permanent cohort counts stay in the save. Only the advancing files have
## animated bodies. Their strength is backed by the rest of the formation.
const Body=preload("res://pact_body.gd")
const Soldier=preload("res://actors.gd")
const COMMANDS=["Geleit","Sturm","Schutzring","Hinterhalt"]
const TACTICS=["Die Vorhut schützt dich im Umkreis von 10 m. Sie greift das nächste Ziel gemeinsam an.",
 "Greift schon ab 16 m an. Die Angriffspausen fallen um 20 % kürzer aus.",
 "Bleibt auf 6 m bei dir. Jeder zweite Treffer schirmt dich kurz ab.",
 "Greift nur im laufenden Kampf ein. Der erste Schlag gegen jedes Ziel trifft doppelt."]
const TITLES=["Anfänger","Lehrling","Adept","Meister","Großmeister","Erznekromant","Schattenmonarch","Herr der Toten"]
const CAP=[5,15,50,150,500,1000,5000]
const CLIMB=[1,3,7,12,20,30,40,50]
const OFFICERS=[
 ["Mirael","Schildwall","Schützt nach jedem dritten Treffer",0,"guard"],
 ["Kord","Bluternte","Ein Splitter mehr pro Sieg",8,"ghoul"],
 ["Nym","Nachtfrost","Eure Treffer verlangsamen Gegner",22,"lich"],
 ["Iskar","Rußflügel","Die Vorhut greift 20 % stärker an",60,"knight"]]
const DUTIES=["Vorhut","Geleitschutz","Erzsuche","Seelenwacht","Ausheben"]
const TASKS=["Kämpft persönlich an deiner Seite.","Begleitet Karawanen für Kupfer.","Fördert Erz in der Nordruine.","Sammelt Splitter an den Gräbern.","Hebt täglich neue Untote aus. Braucht Platz und Splitter."]
# Label, mesh, affinity, cost, required rise, commander, on-hit text, interval, attack distance.
const ROSTER=[
 ["Skelett","skeleton",13,1,0,0,"Schild und Schwert halten den Weg frei.",1.8,1.8],
 ["Grabenschütze","archer",5,2,0,0,"Dornenpfeile fesseln entfernte Ziele.",2.45,10.],
 ["Wächterrüstung","guard",10,5,1,0,"Gewährt kurze Zeit einen Schild.",2.3,1.9],
 ["Ghul","ghoul",8,1,0,1,"Seine Krallen vergiften.",1.65,1.8],
 ["Denkender Ghul","reaper",4,4,1,1,"Bricht die Verteidigung des Ziels.",2.1,2.1],
 ["Vampir","queen",7,8,2,1,"Trinkt Blut und heilt dich dabei.",2.4,4.],
 ["Skelettmagier","mage",3,3,0,2,"Ein Blitz springt auf einen Nachbarn.",2.7,9.],
 ["Lich","lich",0,10,2,2,"Verlangsamt und vereist sein Opfer.",2.9,8.],
 ["Erzlich","wraith",6,22,3,2,"Entzieht Zeit und beschleunigt dich.",2.65,9.],
 ["Todesritter","knight",12,7,1,3,"Verwundet Feinde mit einer Kristallklinge.",2.1,2.1],
 ["Totenreiter","spear",11,12,2,3,"Sattelt auf und stößt Gegner zurück.",1.94,2.9],
 ["Knochendrache","dragon",1,35,4,3,"Brennender Atem trifft einen ganzen Trupp.",3.5,7.]]
var army=[]
var beat=0.
var lead=-1
var _refresh=false
func count():
	var n=0
	for x in book.get("ranks",[]):n+=x
	return n
func _necro():return g.classes.training(5).level if g.classes.state.has("list") else 1
func _tier():
	if book.is_empty():return 0
	var lv=_necro()
	var top=0
	for i in 6:
		if lv>=CLIMB[i]:top=i
	if g.academy.unlocked(0):
		top=6
		if lv>=50 and book.captains.count(1)==4 and book.battles>=150:top=7
	return top
func capacity():
	var rise=_tier()
	if rise<7:return CAP[rise]
	return 5000+mini(1000000,book.battles*2+_necro()*10+g.s.lv*10)
func rank_hint():
	var t=_tier()
	if t==7:return "Jeder Sieg mit Vorhut erhöht die Seelenkraft und den Platz um zwei."
	if t==6:return "Nekromant %d/50, %d/4 Generäle und %d/150 Siege mit Vorhut."%[_necro(),book.captains.count(1),mini(150,book.battles)]
	if t==5:return "Für 5.000 Plätze schließe die Legende Schattenmonarch in der Akademie ab."
	return "Nekromant %d   ·   Ab Stufe %d passen %d Einheiten ins Heer."%[_necro(),CLIMB[t+1],CAP[t+1]]
func _group(j):
	var n=0
	for k in range(j*3,j*3+3):n+=book.ranks[k]
	return n
func _on_duty(j):return book.captains[j] and book.tasks[j]>0
func _present(j):return not _on_duty(j) and _group(j)>0
func _total_here():
	var n=0
	for j in 4:
		if _present(j):n+=_group(j)
	return n
func _barracks():return g.domain.has_method("barracks") and g.domain.barracks()
func _known():
	for id in g.codex.state.known:
		if id>=525 and id<630:return true
	return false
func _raise(k,n):
	if not _known():return "Lerne unter F6 zuerst einen Ruf der Nekromanten, etwa die Knochenrotte."
	if k<0 or k>=12 or n<1:return "Keine Einheit ausgewählt."
	var unit=ROSTER[k]
	if _tier()<unit[4]:return "Für diese Einheit brauchst du Nekromant auf Stufe %d."%CLIMB[unit[4]]
	var qty=mini(mini(n,capacity()-count()),book.souls/unit[3])
	if count()>=capacity():return "Das Heer ist voll. "+rank_hint()
	if qty<1:return "Seelensplitter fehlen. Besiege Gegner außerhalb der Schule."
	book.souls-=qty*unit[3]
	book.ranks[k]+=qty
	_refresh=true
	return "%s   ·   %d neue Einheiten"%[unit[0],qty]
func _dismiss(k,n):
	var qty=mini(book.ranks[k],n)
	if qty<1:return "In dieser Gruppe dient dir noch niemand."
	book.ranks[k]-=qty
	book.freed+=qty
	var refund=int(qty*ROSTER[k][3]*.75)
	offer(refund)
	_refresh=true
	return "Freigelassen   ·   %d Einheiten   ·   %d Splitter zurück"%[qty,refund]
func _captain(i):
	if book.captains[i]:return "Dieser General steht bereits in deinen Diensten."
	if _group(i)<1:return "Hebe zuerst einen Trupp dieses Generals aus."
	var cost=OFFICERS[i][3]
	if book.souls<cost:return "Es fehlen %d Splitter."%(cost-book.souls)
	book.souls-=cost
	book.captains[i]=1
	book.tasks[i]=0
	book.head=i
	_refresh=true
	return OFFICERS[i][0]+" übernimmt das Kommando. Mit jedem Auftrag wächst die Erfahrung."
func _exp(i):return mini(20,1+book.xp[i]/5)
func _duty(i,k):
	if not book.captains[i]:return "Berufe zuerst deinen General."
	if _group(i)<1:return "Hebe zuerst eine Einheit dieses Generals aus."
	book.tasks[i]=k
	_refresh=true
	return OFFICERS[i][0]+"   ·   "+DUTIES[k]+". "+("Wieder da." if k==0 else "Abrechnung täglich bei Tageswechsel.")
func _logistics(j):
	return 1+floori(sqrt(float(_group(j))))+_exp(j)
func _orders(j):
	if not _on_duty(j):return TASKS[0]
	var n=_logistics(j)
	match book.tasks[j]:
		1:return "%s je Tag"%Coins.full(n*2)
		2:return "%d Erz je Tag"%maxi(1,n/3)
		3:return "%d Splitter je Tag"%n
		4:return "Bis zu %d neue Einheiten je Tag. Kostet Splitter."%n
	return ""
func dawn():
	if book.is_empty():return
	var coins=0
	var ore=0
	var souls=10 if _barracks() else 0
	var raised=0
	for j in 4:
		if not _on_duty(j) or _group(j)==0:continue
		var n=_logistics(j)
		match book.tasks[j]:
			1:coins+=n*2
			2:ore+=maxi(1,n/3)
			3:souls+=n
		book.xp[j]=mini(999999,book.xp[j]+2)
	if souls>0:offer(souls)
	g.s.coins+=coins
	g.s.metal+=ore
	for j in 4:
		if _on_duty(j) and book.tasks[j]==4 and _group(j)>0:
			var before=count()
			_raise(j*3,_logistics(j))
			raised+=count()-before
	if coins+ore+souls+raised>0:
		book.report="Tag %d   ·   +%s   ·   +%d Erz   ·   +%d Splitter   ·   %d ausgehoben"%[g.s.day,Coins.full(coins),ore,souls,raised]
func kill(u):
	if book.is_empty() or u.get("dummy",false) or g.codex.trial():return
	_win(u)
	if army.is_empty():return
	book.battles+=1
	for j in 4:
		if not book.captains[j] or not _present(j):continue
		book.xp[j]=mini(999999,book.xp[j]+1)
		if j==1:offer(1)
func _release():
	for m in army:
		if is_instance_valid(m.ob):
			m.ob.visible=false
			m.ob.queue_free()
		if is_instance_valid(m.horse):
			m.horse.visible=false
			m.horse.queue_free()
	army=[]
	lead=-1
	beat=0.
	_refresh=false
func _model(i,stage,leader=false):
	var unit=ROSTER[i]
	var ob=Body.new()
	stage.add_child(ob)
	ob.create(unit[1],880+i+(12 if leader else 0),g.battle.COLORS[unit[2]],1 if leader else 0,false,g.soft_shadow if stage==g.world else null,6 if leader else 0,1 if leader else 0)
	return ob
func _steed(stage):
	var horse=Soldier.new()
	stage.add_child(horse)
	horse.setup("horse")
	if stage==g.world:
		horse.figures813=preload("res://figures813/motion.gd").new()
		horse.figures813.attach(g,horse)
	return horse
func _seat(ob,move):
	for side in [-1,1]:
		var suffix=str(side)
		if ob.rig.has("leg"+suffix):
			var leg=ob.rig["leg"+suffix]
			leg.rotation.x=1.36
			leg.rotation.z=side*.51
			if ob.rig.has("shin"+suffix):ob.rig["shin"+suffix].rotation.x=-1.52
	ob.body.rotation.x+=.04*float(move)
func _offset(i,k):
	var sign=1 if i%2==0 else -1
	var lane=i/2
	var far=ROSTER[k][8]>3.
	var dir=g.face
	var side=dir.orthogonal()
	match book.order:
		1:return side*sign*(1.15+1.23*lane)+dir*(2.45-.49*lane)
		2:
			var a=sign*(.73+1.01*lane)
			return dir.rotated(a)*(2.03+lane*.06)
		3:return side*sign*(.96+.96*lane)-dir*(1.35+.4*lane)
	return side*sign*(2.60+.89*lane)+dir*((-.52 if far else 1.57)-lane*.21)
func _deploy():
	_release()
	if not book.get("enabled",0) or not (g.room=="" or g.dungeon() or g.room in ["hof","pocket"]):return
	var slots=[]
	var total=_total_here()
	if total==0:return
	var max_scene=mini(8,mini(total,3+_tier()))
	var queue=book.ranks.duplicate()
	# At least one representative of each present corps before a second file.
	for turn in max_scene:
		var j=posmod(turn+book.head,4)
		if _on_duty(j):continue
		for offset in 3:
			var idx=j*3+posmod(2-offset-turn/4,3)
			if queue[idx]>0:
				slots.append(idx)
				queue[idx]-=1
				break
	for turn in max_scene:
		if slots.size()>=max_scene:break
		for idx in range(11,-1,-1):
			if queue[idx]>0 and not _on_duty(idx/3):
				slots.append(idx)
				queue[idx]-=1
				break
	for i in slots.size():
		var k=slots[i]
		var j=k/3
		var leader=book.captains[j] and lead<0 and (j==book.head or not _present(book.head))
		if leader:lead=j
		var p=g.freepoint(g.a+_offset(i,k))
		var ob=_model(k,g.world,leader)
		var horse=_steed(g.world) if k==10 else null
		var m={"i":k,"index":i,"p":p,"ob":ob,"horse":horse,"age":0.,"wait":.42+.14*i,
			"strike":0.,"target":null,"last":null,"hits":0,"general":leader}
		ob.position=g.v3(p,.595 if k==10 else 0.)
		ob.rotation.y=g.angle(g.face)
		if horse!=null:
			horse.position=g.v3(p)
			horse.rotation.y=ob.rotation.y
		army.append(m)
func _battle_power(m):
	var unit=ROSTER[m.i]
	var j=m.i/3
	var support=log(1.+float(maxi(0,_group(j)-1)))/log(2.)
	var strength=3.+g.s.lv*.85+_tier()*.9+unit[4]*1.3
	if book.captains[j]:strength*=1.+_exp(j)*.027
	if m.general:strength*=1.24
	if book.captains[3] and _present(3):strength*=1.20
	if _barracks():strength*=1.15
	return strength*(1.+support*.104)
func _swing(m,u):
	var b=g.battle
	var k=m.i
	var row=ROSTER[k]
	var col=b.COLORS[row[2]]
	var damage=_battle_power(m)
	if book.order==3 and m.last!=u:damage*=2.
	m.last=u
	m.hits+=1
	m.strike=.47
	m.wait=row[7]*(.8 if book.order==1 else 1.)
	if k==4:u.fragile=maxf(u.fragile,2.2)
	if k==2:b.shield=maxf(.6,b.shield)
	if k==8:b.haste=maxf(.93,b.haste)
	if book.order==2 and m.hits%2==0:b.shield=maxf(b.shield,.62)
	if book.captains[0] and _present(0) and m.hits%3==0:b.shield=maxf(b.shield,.72)
	if book.captains[2] and _present(2):u.slow=maxf(.95,u.slow)
	g.beam(m.p,u.p,col)
	if k==11:
		g.pulse(u.p,col,2.85,.58)
		for other in g.units:
			if other!=u and b._hostile(other) and other.p.distance_squared_to(u.p)<8.1:b._magic(other,[5,1,0,1],damage*.55)
	if k in [0,2,4,9]:b._damage(u,damage,col)
	else:b._magic(u,[5,row[2],0,1],damage)
func tick(dt):
	if _refresh:_deploy()
	if army.is_empty():return
	beat-=dt
	if beat<=0.:
		beat=.19
		var foe=g.battle._nearest(g.a,[10.,16.,6.,11.][book.order])
		if book.order==3 and g.battle.calm>=3.:foe=null
		for m in army:m.target=foe
	for m in army:
		var ob=m.ob
		if not is_instance_valid(ob):continue
		var k=m.i
		m.wait=maxf(0.,m.wait-dt)
		m.strike=maxf(0.,m.strike-dt)
		m.age+=dt
		var u=m.target
		if u!=null and not g.battle._hostile(u):
			m.target=null
			u=null
		var at=g.a+_offset(m.index,k)
		var reach=ROSTER[k][8]
		if u!=null:
			var angle=(m.index/2+.63)*.69*(1 if m.index%2==0 else -1)
			var pos=u.p.direction_to(g.a).rotated(angle)
			if pos.is_zero_approx():pos=Vector2.UP.rotated(angle)
			at=u.p+pos*reach*.75
		if not g.passable(at):at=g.shift(g.a,(at-g.a).limit_length(2.))
		if m.p.distance_squared_to(g.a)>27.*27.:m.p=at
		var moving=m.p.distance_squared_to(at)>.115
		if moving:m.p=m.p.move_toward(at,dt*(16. if k==10 or g.company.riding else 10.))
		var heading=m.p.direction_to(u.p) if u!=null else (m.p.direction_to(at) if moving else g.face)
		if heading.length_squared()>.01:ob.rotation.y=lerp_angle(ob.rotation.y,g.angle(heading),1.-exp(-dt*11.))
		if u!=null and m.wait<=0. and m.p.distance_to(u.p)<reach+.36:_swing(m,u)
		ob.position=g.v3(m.p,.595 if k==10 else 0.)
		ob.animate(dt,moving,m.strike/.47,m.age,1.)
		if is_instance_valid(m.horse):
			_seat(ob,moving)
			m.horse.position=g.v3(m.p)
			m.horse.rotation.y=ob.rotation.y
			m.horse.pose(dt,moving,m.strike/.47)
