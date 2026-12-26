extends RefCounted
## Gildenmatrikel. Ausschließlich dieser Block besitzt die neuen freien Aufträge.
## Begonnene Expeditionen, Familien, Bürger und der Spielerrang bleiben unberührt.
const Coins=preload("res://coins810.gd")
const NAMES=["Tessa","Merik","Fenja","Rian","Maika","Velin"]
const CALLING=["Fährtenleserin","Wandermagier","Wächterin","Bogenschütze","Alchemistin","Duellant"]
const WEAPON=["Kurzbogen","Runenstab","Streitaxt","Langbogen","Armbrust","Rapier"]
const COMPANY=["Kupferfalken","Fährleute","Distelwacht"]
const KIDS=["Helia","Jonte","Alrik"]
const RANKS=["F","E","D","C","B","A","S"]
const POINTS=[0,24,90,220,490,960,1800]
const MODELS=["woman","man","maid","youth"]
const CONTACTS=["ranger811","wanderer811","sigel8132","sigel8133","sigel8134","sigel8135"]
const SEATS=[Vector2(7.5,4.2),Vector2(-7.5,4.2),Vector2(7.5,8.5),Vector2(-7.5,8.5)]
const CHILD="solenne813"
const JOBS=[
	["Bruch im Zaun","Tessa prüft die Fährten am Südweg. Bring ihr das neue Jagdsiegel.","ranger811",16],
	["Die blaue Laterne","Merik erwartet ein versiegeltes Schreiben über die Grenze.","wanderer811",18],
	["Verband für die Wache","Bringe der Südwache eine Notiz aus dem Kräuterhaus.","patrol811",21],
	["Die Nachtfähre","Falk braucht die neue Liste der Reisenden an der Brücke.","bridge811",14]]
const INK=Color("151722")
const BRASS=Color("9b784b")
var g
var d={}
var selected=0
var step=0.
var road_target=""
var retired_schema=false

func _blank(i):
	return {"i":i,"xp":0,"rank":0,"jobs":0,"cash":7,"weapon":0,"coat":0,"injured":0,"fallen":0,"birth":0,"bond":0,"visit":0,"last":"","day":0,"hunt":0}
func init_save():
	selected=0
	step=0.
	road_target=""
	d={"v":1,"last":g.s.day,"heroes":[],"pairs":[],"number":0,"due":g.s.day+3,"taken":false,"wins":0,"lost":0,"notice":"Heute noch keine Vergabe.","saved":0,"paid":0,"year":0,"years":0,"rescue":0,"end":0,"posted":0,"last_hunt":0}
	var old=g.s.get("guild813",{})
	retired_schema=old is Dictionary and old.get("v",1)!=1
	if retired_schema or not old is Dictionary:old={}
	for k in d:
		if typeof(old.get(k))!=typeof(d[k]):continue
		if d[k] is int:d[k]=clampi(old[k],0,50000000)
		elif d[k] is bool:d[k]=old[k]
		elif d[k] is String:d[k]=old[k].left(132)
	d.last=clampi(d.last,1,g.s.day)
	for i in NAMES.size():
		var a=_blank(i)
		var prev=old.get("heroes",[])
		if prev is Array and prev.size()>i and prev[i] is Dictionary:
			for k in a:
				var val=prev[i].get(k)
				if k=="last" and val is String:a.last=val.left(120)
				elif val is int:a[k]=clampi(val,(-9 if k=="bond" else 0),50000000)
		a.i=i
		a.rank=mini(a.rank,6)
		a.weapon=mini(a.weapon,6)
		a.coat=mini(a.coat,6)
		a.bond=mini(9,a.bond)
		if i<2:a.fallen=0
		if a.birth==0:a.birth=d.last
		d.heroes.append(a)
	for i in 3:
		var pair={"joined":0,"charter":0,"wedding":0,"child":0}
		var prev=old.get("pairs",[])
		if prev is Array and prev.size()>i and prev[i] is Dictionary:
			for k in pair:
				if prev[i].get(k) is int:pair[k]=clampi(prev[i][k],0,d.last)
		d.pairs.append(pair)
	if not retired_schema:g.s.guild813=d
func _news(day,title,words):
	g.press813.report(day,"Gilde",title,words)
func _roll(day,i,salt):
	return posmod(hash([g.s.wild_seed,"g813",i,day,salt]),100)
func _able(a,day):
	return a.fallen==0 and a.injured<=day
func _earn(a,n,day,reason):
	a.jobs+=1
	a.xp=mini(50000,a.xp+n)
	a.cash=mini(99999,a.cash+3+n)
	a.last=reason
	a.day=day
	if a.rank<6 and a.xp>=POINTS[a.rank+1]:
		a.rank+=1
		_news(day,NAMES[a.i]+" erreicht Rang "+RANKS[a.rank],"%s hat %d Aufträge bestanden. Die neue Marke trägt das Siegel von Aurecanto."%[NAMES[a.i],a.jobs])
	var slot="weapon" if a.weapon<=a.coat else "coat"
	var price=22+a[slot]*28
	if a[slot]<6 and a.cash>=price+6:
		a.cash-=price
		a[slot]+=1
		a.last+=("   ·   "+WEAPON[a.i] if slot=="weapon" else "   ·   Rüstung")+" +%d gekauft"%a[slot]
func _career(a,day):
	if not _able(a,day):return
	var i=a.i
	var t=day-a.birth
	# Tessa und Merik behalten ihre Rollen im Straßenverkehr.
	if i>=2 and t>51*365 and _roll(day,i,"age")==0:
		a.fallen=day
		_news(day,"Abschied von "+NAMES[i],"Die Gilde trauert um %s. %d Aufträge stehen im Ehrenbuch."%[NAMES[i],a.jobs])
		return
	if (day+i)%4!=0:return
	var pair=d.pairs[i/2]
	var group=pair.joined>0 and _able(d.heroes[i^1],day)
	var danger=clampi(14+a.rank-a.coat*2-4*int(group)-int(pair.charter>0),2,18)
	if _roll(day,i,"road")<danger:
		a.injured=day+3+_roll(day,i,"rest")%6
		a.last="Verletzt auf dem Heimweg"
		a.cash=maxi(0,a.cash-4)
		a.day=day
		if i>=2 and t>365 and _roll(day,i,"fatal")==0:
			a.fallen=day
			_news(day,"Ein leerer Stuhl","Die Südwache bringt die Ausrüstung von %s zurück. Im Gildenhaus bleibt ein Platz leer."%NAMES[i])
		return
	var pay=2+int(group)+a.weapon/2+_roll(day,i,"pay")%4
	_earn(a,pay,day,["Bergpfad gesichert","Karawane begleitet","Kräuter geliefert","Fährte gelesen","Boten geleitet","Wache abgelöst"][_roll(day,i,"job")%6])
func _pair(i,day):
	var a=d.heroes[i*2]
	var b=d.heroes[i*2+1]
	if not _able(a,day) or not _able(b,day):return
	var p=d.pairs[i]
	var names=NAMES[i*2]+" und "+NAMES[i*2+1]
	if not p.joined and mini(a.jobs,b.jobs)>=4 and _roll(day,i,"group")<18:
		p.joined=day
		_news(day,"Ein neuer Trupp",names+" ziehen fortan gemeinsam los und halten sich auf dem Südweg den Rücken frei.")
	if not p.joined:return
	if not p.charter and mini(a.rank,b.rank)>=3 and mini(a.cash,b.cash)>=80:
		p.charter=day
		a.cash-=80
		b.cash-=80
		_news(day,"Gründung der Gilde „"+COMPANY[i]+"“",names+" haben 160 Kupfer für einen eigenen Gildenbrief bezahlt.")
	if p.wedding==0 and day-p.joined>365 and _roll(day,i,"love")<2:
		p.wedding=day
		_news(day,"Hochzeit in Aurecanto",names+" feiern in der Laterne. Die Wache übernimmt heute ihren Dienst.")
	if p.wedding>0 and p.child==0 and day-p.wedding>=300 and _roll(day,i,"family")<2:
		p.child=day
		_news(day,"Ein neuer Name im Familienbuch",names+" nennen ihr Kind "+KIDS[i]+".")
func _job():return JOBS[d.number%JOBS.size()]
func _rotate(day):
	d.number+=1
	# A courier can earn at most one reward per day, even by setting up
	# successive deliveries right beside the moving recipients.
	d.posted=day+int(d.taken)
	d.taken=false
	d.due=d.posted+3
func dawn(day:int):
	if retired_schema or day<=d.last:return
	d.last=day
	for a in d.heroes:_career(a,day)
	for i in 3:_pair(i,day)
	if not d.taken and day>=d.due:
		var start=d.number
		for rival in d.heroes:
			if rival.bond<0 and _able(rival,day) and _roll(day,rival.i,"race")<min(90,45-rival.bond*5):
				start=rival.i
				break
		for n in NAMES.size():
			var i=(start+n)%NAMES.size()
			var a=d.heroes[i]
			if not _able(a,day):continue
			d.notice="Tag %d   ·   %s erledigte „%s“."%[day,NAMES[i],_job()[0]]
			_earn(a,6,day,_job()[0])
			d.lost+=1
			_rotate(day)
			break
	_study(day)
func patrol813(day:int)->String:
	if retired_schema or day<=d.last_hunt:return ""
	for n in 6:
		var i=(day+n)%6
		var a=d.heroes[i]
		if _able(a,day) and a.jobs>=2:return NAMES[i]
	return ""
func success813(day:int,who:String):
	if who=="" or who!=patrol813(day):return
	d.last_hunt=day
	var a=d.heroes[NAMES.find(who)]
	a.hunt+=1
	_earn(a,10,day,"Lager aufgelöst")

func _student_model():
	return "woman" if d.years>=9 else ("maid" if d.years>=4 else "girl")
func _student():
	if g.room!="gilde":return
	var style=_student_model()
	var role="Heilerin" if d.years>=15 else ("Lehrling" if d.paid else "Am Fenster")
	if CHILD in g.npcs and g.npcs[CHILD].get("model813","")==style:
		# Graduation changes the title without resetting the existing pose.
		g.npcs[CHILD].title="Solenne   ·   "+role
		return
	g.new_npc(CHILD,Vector2(7.7,.5),style,"Solenne   ·   "+role)
	g.npcs[CHILD].model813=style
	g.npcs[CHILD].ob.life_style(12)
func spawn():
	if retired_schema:return
	# Keep roaming actors in charge of their own movements. Only the four
	# new seats plus Solenne are instantiated here, all inside the guild.
	if g.room!="gilde":return
	_student()
	for i in range(2,6):
		var a=d.heroes[i]
		var key=CONTACTS[i]
		if a.fallen or key in g.npcs:continue
		g.new_npc(key,SEATS[i-2],MODELS[i-2],NAMES[i]+"   ·   "+RANKS[a.rank])
		g.npcs[key].ob.life_style(i+2)
func _near(id):
	return id in g.npcs and g.a.distance_squared_to(g.npcs[id].p)<=3.15*3.15
func _travel(id):
	if id in ["ranger811","wanderer811"] and (g.s.hour<6. or g.s.hour>=21.):
		g.toast("Unterwegs von 6 bis 21 Uhr. Der Auftrag bleibt dir erhalten.")
		return
	if id==CHILD or id in CONTACTS.slice(2):
		if g.room!="gilde":
			g.walk_to("gilde")
			g.toast("Tritt ein und suche "+("Solenne" if id==CHILD else NAMES[CONTACTS.find(id)])+" im Gildenhaus.")
			return
	g.walk_to(id)
	road_target=id if id in g.roadfolk.ROSTER and not g.route.is_empty() else ""
func _follow():
	# Update the last stretch to moving recipients, respecting manual
	# cancellation, blocked routes and a change of destination or room.
	if road_target=="":return
	if g.track!=road_target or g.room!="" or road_target not in g.npcs or g.route.is_empty():
		road_target=""
		return
	var pos=g.npcs[road_target].p
	if g.a.distance_squared_to(pos)<2.3*2.3:
		g.route.clear()
		g.toast("Ziel erreicht")
		road_target=""
		return
	if pos.distance_squared_to(g.dest)<.85:return
	var start=Vector2i(g.freepoint(g.a).round())
	var finish=Vector2i(g.freepoint(pos).round())
	var path=g.grid.get_id_path(start,finish)
	if path.size()<2:return
	g.dest=pos
	g.route.clear()
	for j in range(1,path.size()):g.route.append(Vector2(path[j]))
func interact(k):
	if retired_schema:return false
	if k in ["ranger811","wanderer811"]:
		if _near(k):selected=CONTACTS.find(k)
		return false
	if k!=CHILD and k not in CONTACTS.slice(2):return false
	if not _near(k):return true
	selected=6 if k==CHILD else CONTACTS.find(k)
	g.press813.open(2)
	return true

func _study(day):
	if d.paid==0:return
	var lessons=(g.clockwork.STUDY_WAIT-g.clockwork.seconds_left("solenne"))/g.clockwork.STORY_SECOND
	var age=mini(lessons,maxi((day-d.paid)/365,g.clockwork.experienced()-d.year))
	if age<=d.years:return
	var letters={1:"Der erste Verband|„Die erste Naht war schief. Die zweite auch. Aber beim dritten Versuch hat der Meister genickt.“",
		5:"Post aus der Lehrstube|„Eine Fuhrfrau läuft wieder. Heute durfte ich ihr selbst die Schiene abnehmen.“",
		9:"Nachtschicht am Südweg|„Wir waren bis zum Morgen bei den Verletzten. Ich habe das blaue Band von damals noch.“",
		15:"Ein alter Auftrag erwacht|Solenne trägt das Heilersiegel. Ihr nächster Dienst führt sie in den Turm von Aurecanto."}
	for n in letters:
		if d.years<n and n<=age:
			var parts=letters[n].split("|")
			_news(day,parts[0],parts[1])
	d.years=age
	if age>=15:g.clockwork.close_chapter("solenne")
	if g.room=="gilde":_student()
func rescue()->bool:
	if retired_schema or not g.dungeon() or g.s.hp>0 or not d.paid or d.rescue:return false
	_study(g.s.day)
	if d.years<15:return false
	d.rescue=g.s.day
	g.s.hp=ceilf(g.maxhp()*.60)
	g.s.mp=maxf(g.s.mp,g.maxmp()*.5)
	g.battle.shield=maxf(4.,g.battle.shield)
	g.pulse(g.a,g.GREEN,2.,.84)
	g.toast("Solenne rettet dich!   ·   Sprich mit ihr in der Abenteurergilde.")
	_news(g.s.day,"Das blaue Band   ·   Wiedersehen","„Du erinnerst dich vielleicht nicht an mich. Du hast mir damals gesagt, dass auch ein armes Mädchen Heilerin werden kann.“ Solenne erwartet dich in der Gilde.")
	g.save_game()
	return true

func tick(dt):
	if retired_schema or g.menu!="":return
	step-=dt
	if step>0.:return
	step=.28
	_follow()
	if d.paid and d.years<15:_study(g.s.day)
	if g.room=="":
		for i in 2:
			if CONTACTS[i] in g.npcs:
				var a=d.heroes[i]
				var actor=g.npcs[CONTACTS[i]]
				if actor.get("tag813",-1)!=a.rank:
					actor.tag813=a.rank
					actor.title=NAMES[i]+" · "+CALLING[i]+" · "+RANKS[a.rank]
	if g.room=="gilde":
		for i in range(2,6):
			var id=CONTACTS[i]
			if id not in g.npcs:continue
			var actor=d.heroes[i]
			if actor.fallen:
				var body=g.npcs[id].ob
				g.npcs.erase(id)
				g.actor_pool.erase(body)
				body.queue_free()
				if g.near==id:g.near=""
			elif g.npcs[id].get("tag813",-1)!=actor.rank:
				g.npcs[id].tag813=actor.rank
				g.npcs[id].title=NAMES[i]+"   ·   "+RANKS[actor.rank]
	if not d.taken:return
	var job=_job()
	if not _near(job[2]):return
	var ix=CONTACTS.find(job[2])
	if ix>=0:
		var hero=d.heroes[ix]
		if hero.bond>=0:hero.bond=mini(9,hero.bond+1)
	if road_target==job[2]:
		road_target=""
		g.route.clear()
	d.wins+=1
	d.notice="Tag %d   ·   Du hast „%s“ zugestellt."%[g.s.day,job[0]]
	_rotate(g.s.day)
	g.gain(18,job[3])
	g.toast("„%s“ erledigt   ·   18 EP   ·   %s"%[job[0],Coins.short(job[3])])
	g.save_game()

func _assist(cmd):
	if not _near(CHILD):return
	var day=g.s.day
	if cmd=="band" and d.saved==0:
		if g.s.pots<1:
			g.toast("Du brauchst einen Heiltrank.")
			return
		g.s.pots-=1
		d.saved=day
		_news(day,"Die Kleine im Gildenhaus","Du hast Solenne am Fenster versorgt. Sie bindet dir ein blaues Band um das Handgelenk und fragt nach einem Platz in der Lehrstube.")
	elif cmd=="teach" and d.saved>0 and d.paid==0:
		if not Coins.debit(g.s,40):
			g.toast("Das Lehrgeld beträgt 40 Kupfer.")
			return
		d.paid=day
		d.year=g.clockwork.experienced()
		g.clockwork.chapter_deadlines["solenne"]=g.playtime+g.clockwork.STUDY_WAIT
		g.npcs[CHILD].title="Solenne   ·   Lehrling"
		_news(day,"Das blaue Band   ·   Erster Abschluss","Du hast Solennes Ausbildung bezahlt. Der Meister hat sie aufgenommen. Mit jedem erlebten Jahr wächst ihre Erfahrung.")
	elif cmd in ["apprentice","remember"] and d.rescue>0 and d.end==0:
		d.end=1 if cmd=="apprentice" else 2
		if d.end==1:
			g.gain(25,0,1)
			_news(day,"Ein zweites blaues Band","Solenne hat ihren ersten eigenen Lehrling aufgenommen. Was du für sie getan hast, gibt sie weiter.")
		else:
			g.s.pots+=4
			_news(day,"Das blaue Band kehrt zurück","Solenne begleitet den nächsten Handelszug. Vier Heiltränke hat sie dir für den Weg mitgegeben.")
	else:return
	g.save_game()
func _friend(a,cmd):
	var i=a.i
	if a.fallen or not _near(CONTACTS[i]) or a.visit==g.s.day:return
	if cmd=="meal":
		if not Coins.debit(g.s,4):
			g.toast("Ein gemeinsames Essen kostet 4 Kupfer.")
			return
		a.bond=mini(9,a.bond+2)
		a.injured=maxi(0,a.injured-2)
		a.last="Ein Teller Suppe mit "+g.s.name
	elif cmd=="contest":
		if a.bond>=0:_news(g.s.day,"Ein Handschlag am Brett",NAMES[i]+" nimmt deine Herausforderung an. Bei offenen Kurierdiensten versucht dein Rivale künftig, dir zuvorzukommen.")
		a.bond=maxi(-9,mini(-1,a.bond-1))
		_earn(a,4,g.s.day,"Wettkampf mit "+g.s.name)
	elif cmd=="ask" and a.bond>=3 and a.cash>=12 and _able(a,g.s.day):
		a.cash-=12
		g.s.pots+=1
		a.bond-=1
		a.last="Ein Trank für "+g.s.name
		g.toast(NAMES[i]+" gibt dir einen Heiltrank.")
	else:return
	a.visit=g.s.day
	a.day=g.s.day
	g.save_game()
func courier_action():
	if d.taken:return "guild813:job"
	if g.s.day<d.posted:return ""
	if not g.realms.at_desk():return "realms:desk"
	return "guild813:take:"+str(d.number)
func act(id):
	if retired_schema or g.menu!="press813":return
	var cmd=id.get_slice(":",1)
	match cmd:
		"pick":selected=clampi(int(id.get_slice(":",2)),0,6)
		"find":_travel(CHILD if selected==6 else CONTACTS[selected])
		"take":
			if g.press813.tab!=2 or id!=courier_action():return
			d.taken=true
			d.notice="Reserviert bis zur Übergabe. Erreiche das Ziel auf drei Meter."
			g.save_game()
		"job":
			if d.taken:_travel(_job()[2])
		"band","teach","apprentice","remember":
			if selected==6:_assist(cmd)
		"ask","contest","meal":
			if selected<6:_friend(d.heroes[selected],cmd)

func _status(a):
	if a.fallen:return "† Tag %d"%a.fallen
	if a.injured>g.s.day:return "Verletzt bis Tag %d"%a.injured
	if a.bond<0:return "Rivalität %d"%(-a.bond)
	if a.bond>=3:return "Freundschaft %d"%a.bond
	return "Vertrauen %d"%a.bond
func draw(h,x,y,w,height):
	if retired_schema:
		h.text(x+20,y+65,"Dieses Gildenbuch stammt aus einer neueren Version.",20,h.gold)
		return
	h.box(x,y,296,height,INK,h.edge,5)
	h.text(x+17,y+14,"Mitgliederbuch",23,h.gold,h.serif)
	h.line(x+16,y+50,264,BRASS)
	for i in 6:
		var a=d.heroes[i]
		var by=y+61+58*i
		var hot=h.keyrect(x+9,by,278,53,"guild813:pick:"+str(i))
		h.box(x+9,by,278,53,h.tint if hot or selected==i else h.dark,BRASS if selected==i else h.edge,4)
		var hue=h.red if a.fallen or a.injured>g.s.day else h.green if a.bond>=3 else h.gold
		h.draw_circle(Vector2(x+37,by+26),17,Color("282536"))
		h.draw_arc(Vector2(x+37,by+26),17,0.,TAU,32,hue,1.3,true)
		h.text(x+37,by+13,RANKS[a.rank],20,hue,h.serif,true)
		h.text(x+68,by+5,NAMES[i],18,h.white,h.bold)
		h.text(x+68,by+28,CALLING[i],14,h.sub,h.body,false,179)
		h.text(x+238,by+16,"%d Taten"%a.jobs,13,h.muted,h.bold,true,77)
	h.btn(x+9,y+417,278,46,"Solenne   ·   Das blaue Band","guild813:pick:6",1 if selected==6 else 3,16)
	h.text(x+148,y+472,"Vermächtnis   ·   %d von 15 Jahren"%d.years,14,h.sub,h.bold,true,268)
	var ox=x+308
	var width=w-308
	h.box(ox,y,width,321,INK,h.edge,5)
	if selected==6:_student_view(h,ox+20,y+15,width-40)
	else:_hero_view(h,ox+20,y+14,width-40,d.heroes[selected])
	var job=_job()
	var ready=g.s.day>=d.posted
	var by=y+333
	h.box(ox,by,width,height-333,Color("12202b"),h.edge,5)
	h.text(ox+20,by+13,"KURIERDIENST   /   "+("FÜR DICH RESERVIERT" if d.taken else "OFFEN BIS TAG %d"%(d.due-1) if ready else "VORSCHAU"),14,h.gold,h.bold)
	h.text(ox+20,by+38,job[0],23,h.white,h.serif,false,width-300)
	h.text(ox+20,by+73,job[1],16,h.sub,h.body,false,width-40)
	h.text(ox+width-133,by+15,"18 EP   ·   "+Coins.short(job[3]),15,h.green,h.bold,true)
	var command=courier_action()
	var label="Zur Übergabe" if d.taken else "Auftrag annehmen"
	if command=="realms:desk":label="Zu Mira" if g.room=="gilde" else "Abholung in der Gilde"
	if command=="":h.text(ox+width-133,by+46,"Ab morgen",16,h.sub,h.bold,true)
	else:h.btn(ox+width-248,by+39,230,33,label,command,1,16)
	h.line(ox+20,by+104,width-40)
	h.text(ox+20,by+114,d.notice,15,h.cyan,h.bold,false,width-40)
	h.text(ox+20,by+139,"Deine Zustellungen %d    ·    Andere %d    ·    Offene Aufträge übernehmen die anderen nach drei Tagen."%[d.wins,d.lost],14,h.sub,h.body,false,width-40)

func _hero_view(h,x,y,w,a):
	var i=a.i
	var partner=d.heroes[i^1]
	var p=d.pairs[i/2]
	h.text(x,y,"Rang %s   ·   %s"%[RANKS[a.rank],NAMES[i]],26,h.white,h.serif)
	h.text(x+w-100,y+5,_status(a),17,h.gold,h.bold,true,200)
	var target=POINTS[mini(6,a.rank+1)]
	var floor_xp=POINTS[a.rank]
	h.bar(x,y+43,w-214,9,1. if a.rank==6 else (a.xp-floor_xp)/float(maxi(1,target-floor_xp)),h.cyan)
	h.text(x+w-100,y+35,"%d / %d Ruf"%[a.xp,target] if a.rank<6 else "Spitzenrang S",15,h.cyan,h.bold,true,200)
	h.text(x,y+66,"%s +%d   ·   Rüstung +%d   ·   Börse %s   ·   %d Lager geräumt"%[WEAPON[i],a.weapon,a.coat,Coins.short(a.cash),a.hunt],17,h.gold,h.bold,false,w)
	h.text(x,y+101,("Tag %d   ·   "%a.day+a.last) if a.last!="" else "Heute das erste Mal im Gildenbuch.",16,h.sub,h.body,false,w)
	h.line(x,y+132,w,BRASS)
	var team="Ist auf eigene Faust unterwegs."
	if p.joined:
		team="Trupp mit "+NAMES[partner.i]+("  †" if partner.fallen else "")
		if p.charter:team+="   ·   Gilde „"+COMPANY[i/2]+"“"
	h.text(x,y+146,team,18,h.white,h.bold,false,w)
	var life="Noch keine Familie gegründet."
	if p.wedding:life="Hochzeit an Tag %d"%p.wedding
	if p.child:life+="    ·    Kind %s, %d Jahre"%[KIDS[i/2],maxi(0,(g.s.day-p.child)/365)]
	h.text(x,y+174,life,16,h.sub,h.body,false,w)
	if a.fallen:
		h.para(x,y+214,"Das Siegel wurde an Tag %d niedergelegt. Dieser Eintrag bleibt als Erinnerung im Ehrenbuch."%a.fallen,w,16,h.gold,24)
		return
	var near=_near(CONTACTS[i])
	var can=near and g.s.day!=a.visit
	var line="Unterwegs von 6 bis 21 Uhr. Komm zum Reden näher." if i<2 else "In der Gildenhalle am Speisetisch. Komm zum Reden näher."
	if near:line="Suppe stärkt und heilt. Rivalen gewinnen Ruf und sichern sich häufiger offene Aufträge." if can else "Ihr habt euch heute schon ausgetauscht."
	h.text(x,y+212,line,15,h.cyan,h.body,false,w)
	h.btn(x,y+245,164,41,"Aufsuchen","guild813:find",3,16)
	h.btn(x+175,y+245,192,41,"Suppe teilen  ·  4 K","guild813:meal" if can else "",1 if can else 0,16)
	h.btn(x+378,y+245,165,41,"Herausfordern","guild813:contest" if can else "",2,16)
	h.btn(x+554,y+245,w-554,41,"Trank erbitten  ·  3 Vertrauen","guild813:ask" if can and a.bond>=3 and a.cash>=12 and _able(a,g.s.day) else "",3,15)

func _student_view(h,x,y,w):
	var title="Solenne   ·   Das blaue Band"
	var chapter="I   /   Ein Sturz am Fenster"
	var story="Ein Mädchen sitzt unter dem Fenster der Gildenhalle. Blut sickert durch ein blaues Band an ihrem Arm. „Ich wollte nur sehen, wie eine Heilerin arbeitet.“"
	var hint="Das Band allein hält die Blutung nicht auf. Ein Heiltrank würde helfen." if _near(CHILD) else "Besuche Solenne in der Abenteurergilde rechts am Fenster."
	var option="Versorgen   ·   1 Heiltrank"
	var action="band"
	if d.saved:
		chapter="II   /   Ein Platz in der Lehrstube"
		story="„Schreiben und zählen kann ich. Aber der Meister braucht vierzig Kupfer für Bücher und Verbände. So viel haben wir im ganzen Winter nicht übrig.“"
		option="Lehrgeld bezahlen   ·   40 K"
		if _near(CHILD):hint="Der Meister wartet auf deine Entscheidung."
		action="teach"
	if d.paid:
		chapter="III   /   Das Versprechen"
		story="„Auch ein armes Mädchen kann Heilerin werden.“ Deine Worte begleiten Solenne. In ihrem Brief berichtet sie von den ersten Patienten. Die Gilde hat den alten Auftrag abgeschlossen."
		var need=maxi(0,g.clockwork.seconds_left("solenne")-(14-d.years)*g.clockwork.STORY_SECOND)
		var enough=maxi((g.s.day-d.paid)/365,g.clockwork.experienced()-d.year)>d.years
		hint="Jahr %d   ·   "%(d.years+1)
		if not enough:hint+="Erlebe Jahr %d einer Chronik oder erreiche Tag %d. "%[d.year+d.years+1,d.paid+(d.years+1)*365]
		if need>0:hint+="Noch "+g.clockwork.duration(need)+" Spielzeit außerhalb der Menüs."
		action=""
	if d.years>=15:
		chapter="IV   /   Ein alter Auftrag erwacht"
		story="Solenne hat das Heilersiegel erhalten. Zum ersten Mal leistet sie bei der Turmgarde Dienst. Sie hat das kleine blaue Band noch immer bei sich."
		hint="Bei tödlicher Gefahr im Turm kann Solenne dich einmalig retten. Dein Phönixamulett hat Vorrang."
	if d.rescue:
		chapter="V   /   Der Kreis schließt sich"
		story="„Du erinnerst dich vielleicht nicht an mich. Aber du hast mir damals gesagt, dass auch ein armes Mädchen Heilerin werden kann. Heute konnte ich dir endlich etwas zurückgeben.“"
		hint="Sprich in der Gilde mit Solenne. Ein neuer Lehrling bringt dir einen Lernpunkt und 25 EP."
		option="Einen Lehrling aufnehmen"
		action="apprentice"
	if d.end:
		chapter="VI   /   Ein neues Band"
		story="Solenne bildet inzwischen selbst einen Lehrling aus. Um dessen Handgelenk liegt ein neues blaues Band." if d.end==1 else "Solenne ist zurück von ihrer ersten Reise mit der Karawane. Ihre vier Heiltränke hast du erhalten."
		hint="Abgeschlossen an zwei Wendepunkten deines Lebens."
		action=""
	h.text(x,y,title,26,h.white,h.serif)
	h.text(x,y+42,chapter,18,h.gold,h.bold)
	h.para(x,y+80,story,w,18,h.white,26)
	h.bar(x,y+166,w-205,9,d.years/15.,h.cyan)
	h.text(x+w-92,y+159,"%d / 15 Jahre"%d.years,16,h.cyan,h.bold,true)
	h.para(x,y+190,hint,w,15,h.sub,21)
	h.btn(x,y+244,190,41,"Solenne suchen","guild813:find",3,16)
	if action!="":
		var near=_near(CHILD)
		h.btn(x+202,y+244,276,41,option,"guild813:"+action if near else "",1 if near else 0,16)
		if d.rescue:h.btn(x+490,y+244,w-490,41,"Reiseapotheke   ·   4 Tränke","guild813:remember" if near else "",3,16)

