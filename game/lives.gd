extends RefCounted
const Coins=preload("res://coins810.gd")

## Independent atlas timelines. Progress is explicit, never based on wall time.
## The city, Lina and the Rosen household keep their own chronology.
var g
const Stories=preload("res://lives_stories.gd")
const Family=preload("res://lives_family.gd")
const N=10
const Keepsake=preload("res://lives_home.gd")
var selected=0
var panel=0
var archive_page=0
var focus=-1
var family={}
func path(i):return g.s.lives.paths[i]
func person():return g.s.lives.family
func book(i):return family if i==N else Stories.BOOKS[i]
func scene(i):return book(i).scenes[path(i).chapter]
func target(i):
	return ("lifejob" if path(i).work==1 else "life")+str(i)
func fresh():
	return {"chapter":0,"waiting":false,"done":false,"work":0,"hits":0,"bond":0,"answers":[],"met":[],"items":[],"receipts":[]}
func init_save():
	if not "hatchling" in g.s:g.s.hatchling=false
	if not "lives" in g.s:
		var list=[]
		for j in 11:list.append(fresh())
		var seed_value=absi(hash(g.s.name+"|Westen"))+97
		g.s.lives={"paths":list,"family":Family.birth(seed_value,{},[]),"years":0,"archive":[],"seed":seed_value,"selected":0}
	for st in g.s.lives.paths:
		if not st.has("met"):st.met=[]
	selected=clampi(g.s.lives.selected,0,N)
	family=Family.book(person(),path(N).answers)
	focus=-1
	panel=0
	archive_page=0
func elapsed_years():
	return g.s.get("lives",{}).get("years",0)
func years_in(i):
	return scene(i)[0]-book(i).scenes[0][0]+(person().dob if i==N else 0)
func current_name(i):
	if i==4 and path(i).chapter>=3:return "Mila"
	if i==6 and path(i).chapter>=4:return "Nele"
	if i==1 and path(i).chapter==0:return "Drachenei"
	return book(i).name
func age(i):
	if i==4 and path(i).chapter>=3:return 22
	if i==6 and path(i).chapter>=4:return 21
	return scene(i)[0]
func body(i):
	if i==1:
		if path(i).chapter==0:return ""
		return "hatchling" if path(i).chapter==1 else "drake"
	var a=age(i)
	var group=0 if a<13 else 1 if a<18 else 2 if a<41 else 3 if a<61 else 4
	return [["boy","youth","man","father","grandpa"],["girl","maid","woman","mother","grandma"]][int(book(i).female or current_name(i) in ["Mila","Nele"])][group]
func portrait_height(k):
	if k.begins_with("lifekin"):
		var info=kin(int(k.substr(7)))
		if info.is_empty():return 1.
		return .72 if info[1] in ["boy","girl"] else 1.03
	if not k.begins_with("life") or k.begins_with("lifejob"):return 1.0
	var i=int(k.substr(4))
	if i<0 or i>N:return 1.
	if i==1:return .63 if age(i)<=2 else 1.23
	return .76 if age(i)<13 else .92 if age(i)<18 else 1.06

func choice(i,k):
	var a=path(i).answers
	return a[k] if k>=0 and k<a.size() else -1
func render(i,source):
	var t=source.replace("$NAME",g.s.name)
	for guard in 10:
		var open=t.find("{")
		if open==-1:break
		var close=t.find("}",open)
		if close<0:break
		var parts=t.substr(open+1,close-open-1).split("|")
		var j=clampi(1+choice(i,int(parts[0])),1,parts.size()-1)
		t=t.left(open)+parts[j]+t.substr(close+1)
	return t
func prompt(i):
	var r=scene(i)[3]
	var st=path(i)
	if i==9 and st.chapter==3 and choice(i,1)==1:r=["Patenschaft übernehmen","Ausbildung stiften"]
	return r
func work(i):
	if scene(i).size()<5:return []
	return scene(i)[4]
func waypoint(i):
	var j=work(i)
	if j[0]=="hunt" and g.wild86.safe(j[2]):return Vector2(-85,102)
	return j[5] if j[0]=="cost" else j[2]
func required(i):
	var j=work(i)
	return j[6] if j.size()>6 else 3
func number(i):
	return "%d. Generation"%person().gen if i==N else "Blatt %02d"%(i+1)
func phase(i):
	var st=path(i)
	if st.done:return "Vollendet"
	if st.waiting:return "Brief unterwegs" if delayed(i) else "Neuer Brief"
	if st.work==1:return work(i)[1]
	if st.work==2:return "Zurück zu "+current_name(i)
	return scene(i)[1]
func lifespan(i):
	var b=book(i)
	return "%d Jahre"%int(b.scenes[-1][0]-b.scenes[0][0])
func interval_years(i):
	return book(i).scenes[path(i).chapter+1][0]-scene(i)[0]
func delayed(i):
	return g.clockwork.seconds_left("life"+str(i))>0
func advance_label(i):
	var b=book(i)
	var old=scene(i)[0]
	var to=b.scenes[path(i).chapter+1][0]
	if i==4 and to==61:return "+%d Jahre   ·   Mila, 22"%(to-old)
	if i==6 and to==110:return "+%d Jahre   ·   Nele, 21"%(to-old)
	return "+%d Jahre   ·   Alter %d"%[to-old,to]
func populate():
	for i in N+1:
		spawn(i)
		if path(i).work==1:spawn_task(i)
func clean(id):
	if id not in g.npcs:return
	var ob=g.npcs[id].ob
	if is_instance_valid(ob):
		g.actor_pool.erase(ob)
		ob.visible=false
		ob.queue_free()
	g.npcs.erase(id)
	if g.near==id:g.near=""
func spawn(i):
	if g.room!="":return
	var k="life"+str(i)
	var p=book(i).point
	var model=body(i)
	var label=current_name(i)
	if model!="":label+="  ·  "+str(age(i))
	g.new_npc(k,p,model,label)
	var ob=g.npcs[k].ob
	if i==1:
		if model=="":
			for marker in ob.get_children():marker.visible=false
			var egg=MeshInstance3D.new()
			var shape=SphereMesh.new()
			shape.radius=.38
			shape.height=1.13
			var mat=StandardMaterial3D.new()
			mat.albedo_color=Color("314a79")
			mat.metallic=.44
			mat.roughness=.27
			shape.material=mat
			egg.mesh=shape
			ob.add_child(egg)
			for j in 8:
				var point=MeshInstance3D.new()
				var spot=SphereMesh.new()
				spot.radius=.075
				spot.height=.19
				spot.material=g.solid(Color("ffce75"))
				point.mesh=spot
				point.position=Vector3(sin(j*.785)*.335,cos(j*3.14)*.09,cos(j*.785)*.335)
				ob.add_child(point)
		elif model=="drake":ob.scale*=minf(1.47,1.+age(i)*.008)
	elif ob.has_method("life_style"):
		ob.life_style((i+person().gen)%16 if i==N else (i+8)%16 if current_name(i) in ["Nele","Mila"] else i)
	decorate(i)
func wave(i):
	return "lives.%d.%d.%d."%[i,path(i).chapter,person().gen if i==N else 0]
func spawn_task(i):
	if g.room!="":return
	var j=work(i)
	var id="lifejob"+str(i)
	var p=g.freepoint(waypoint(i))
	g.new_npc(id,p,"",j[1])
	var root=g.npcs[id].ob
	var m=MeshInstance3D.new()
	var halo=TorusMesh.new()
	halo.outer_radius=.56
	halo.inner_radius=.525
	halo.material=g.solid(g.RED if j[0]=="hunt" else g.ICE if j[0]=="magic" else g.GOLD)
	m.mesh=halo
	m.rotation.x=PI*.5
	root.add_child(m)
	if j[0]=="hunt":
		for f in required(i):
			var code=wave(i)+str(f)
			var pos=g.freepoint(p+Vector2.RIGHT.rotated(f*TAU/required(i))*3.45)
			g.battle.spawn(j[5],pos,code)
func killed(u):
	if not u.code.begins_with("lives."):return
	var i=int(u.code.get_slice(".",1))
	if i<0 or i>N or path(i).work!=1 or not u.code.begins_with(wave(i)):return
	var st=path(i)
	st.hits+=1
	if st.hits>=required(i):
		g.track=target(i)
		g.toast("Der Weg ist frei. Untersuche das Zeichen mit E.")
func magic(_b):
	if g.room!="":return
	for i in N+1:
		if path(i).work!=1 or work(i)[0]!="magic":continue
		if target(i) in g.npcs and g.a.distance_to(g.npcs[target(i)].p)<=5.5:
			finish_task(i,false)
			g.toast("Kunst gewirkt. Kehre zu "+current_name(i)+" zurück.")
			return
func ready(i):
	var st=path(i)
	return not st.done and not st.waiting and (st.work==2 or work(i).is_empty())
func ishere(k):
	return g.room=="" and k in g.npcs and g.a.distance_to(g.npcs[k].p)<=3.4
func settle(i):
	selected=i
	g.s.lives.selected=i
	archive_page=0
	panel=0
func menu(i=-1):
	if i!=-1:settle(i)
	g.show_screen("lives")
func go(i):
	if g.room!="":g.leave()
	g.walk_to(target(i))
func talk(i,title,words,choices):
	focus=i
	var up=path(i).chapter
	var mark="Lebensbuch   /   "+book(i).title+"   /   %d von %d"%[up+1,book(i).scenes.size()]
	g.story.dialog(title,words,choices,mark)
func interact(k):
	if not g.s.theo_found:
		g.trail.hint()
		return true
	if not k.begins_with("life"):return false
	if k.begins_with("lifekin"):
		var idx=int(k.substr(7))
		settle(idx)
		kin_dialog(idx)
		return true
	var job=k.begins_with("lifejob")
	var i=int(k.substr(7 if job else 4))
	if i<0 or i>N:return false
	settle(i)
	var st=path(i)
	if job:
		job_dialog(i)
		return true
	if st.waiting:
		next_dialog(i)
		return true
	if st.done:
		var extra=[["Lebensbuch","v:book"],["Weiter","v:close"]]
		if i==N:extra.push_front(["Nächste Generation","v:heir"])
		talk(i,current_name(i),farewell(i),extra)
		return true
	var j=work(i)
	if not j.is_empty() and st.work!=2:
		var opts=[]
		if st.work==0 and j[0]=="cost":opts.append(["Kaufen · "+str(j[2])+" K","v:buy"])
		opts.append(["Zum Auftrag laufen" if st.work==1 else "Ich helfe","v:start"])
		opts.append(["Später","v:close"])
		var desc=j[3]
		if st.chapter==0:desc=book(i).intro+" "+desc
		talk(i,current_name(i),desc,opts)
		return true
	scene_dialog(i)
	return true
func scene_dialog(i):
	var choices=[]
	for j in prompt(i).size():choices.append([prompt(i)[j],"v:choose:"+str(j)])
	if choices.size()<3:choices.append(["Später","v:close"])
	var header=current_name(i)+("   ·   %d Jahre"%age(i) if age(i)>0 else "")
	talk(i,header,render(i,scene(i)[2]),choices)
func job_dialog(i):
	var j=work(i)
	if path(i).work!=1:return
	if j[0]=="magic":
		talk(i,j[1],j[3],[["Mit Q zaubern","v:close"]])
		return
	if j[0]=="hunt" and path(i).hits<required(i):
		talk(i,j[1],j[3]+"   %d / %d"%[path(i).hits,required(i)],[["Zum Kampf","v:close"]])
		return
	finish_task(i,true)
func start_task(i):
	var st=path(i)
	if st.work==1:
		go(i)
		return
	st.work=1
	st.hits=0
	spawn_task(i)
	g.save_game()
	go(i)
func finish_task(i,show):
	var st=path(i)
	clean("lifejob"+str(i))
	st.work=2
	g.track=target(i)
	g.save_game()
	g.snd("loot")
	if show:talk(i,work(i)[1],work(i)[4],[["Zurück zu "+current_name(i),"v:go"],["Später","v:close"]])
func next_dialog(i,note=""):
	if not path(i).waiting:return
	if delayed(i):
		var pending=g.clockwork.chapter_hint("life"+str(i))+" Unter H findest du den Brief, sobald er ankommt."
		talk(i,"Brief unterwegs",(note+" "+pending).strip_edges(),[["Weiterziehen","v:close"],["Lebensbuch","v:book"]])
		return
	var help="Nur dieses Blatt rückt vor. In Aurecanto läuft die Uhr normal weiter."
	if note!="":help=note+" "+help
	talk(i,"Ein Brief aus der Zukunft",help,[[advance_label(i),"v:jump"],["Jetzt noch nicht","v:close"],["Lebensbuch","v:book"]])
func jump(i):
	var st=path(i)
	if not st.waiting or st.done:return
	if delayed(i):
		g.toast(g.clockwork.chapter_hint("life"+str(i)))
		return
	g.clockwork.close_chapter("life"+str(i))
	if g.room!="":g.leave()
	g.show_screen("")
	g.near=""
	st.chapter+=1
	st.waiting=false
	st.work=0
	st.hits=0
	g.s.lives.years=maxi(g.s.lives.years,years_in(i))
	spawn(i)
	g.track=target(i)
	g.save_game()
	g.snd("level")
	if ishere(target(i)):
		g.near=target(i)
		interact(target(i))
	else:go(i)


func loot(i,id):
	if id<0:return ""
	if g.inv.award(id):
		var item=g.inv.label(id)
		path(i).items.append(item)
		if g.inv.qty(id)<1:return item+" wurde sicher eingelagert."
		return "Erhalten · "+item+"."
	g.s.coins+=45
	return "Du besitzt dieses Stück bereits. +45 Kupfer."
func drake_friend():
	if g.s.hatchling:return ""
	g.s.hatchling=true
	return "Ein junger Drache kann dich jetzt begleiten."
func consequence(i):
	var st=path(i)
	var ch=st.chapter
	match i:
		0:
			if ch==2:
				g.s.metal+=3
				return "Emil schenkt dir drei Stück Erz."
			if ch==4:
				var item=loot(i,5)
				if choice(i,1)==1:
					g.s.metal+=3
					item+=" Dazu drei Stück Erz für die Werkbank."
				return item
			if ch==6:return loot(i,18)
		1:
			if ch==0 and choice(i,0)==2:
				g.s.coins+=100
				st.bond=maxi(0,st.bond-5)
				return "Der Händler überreicht dir 1 Silber."
			if ch==1 and choice(i,0)==0:return drake_friend()
			if ch==4:
				var txt=loot(i,13)
				if choice(i,2)==1 or choice(i,3)==0 or choice(i,0)==1:
					txt+=" "+drake_friend()
				return txt
		2:
			if ch==2:
				if choice(i,2)==0:
					g.s.pots+=4
					return "Vier Flaschen Heiltrank vom Bäcker."
				g.s.coins+=50
				return "Die Bäckerei zahlt dir 50 Kupfer."
			if ch==4:return loot(i,g.inv.find("cloak",4) if choice(i,0)==0 else g.inv.find("offhand",2))
		3:
			if ch==3:return loot(i,14)
		4:
			if ch==0:return loot(i,11)
			if ch==3:return loot(i,12)
		5:
			if ch==3:return loot(i,g.inv.find("necklace",7 if choice(i,1)==0 else 6))
		6:
			if ch==4:
				g.s.pots+=5
				return "Fünf Flaschen Apfelsud für unterwegs. Sie heilen wie ein Trank."
		7:
			if ch==3:
				if g.s.box_lv>0:g.inv.train(35)
				return loot(i,16)
		8:
			if ch==3:return loot(i,g.inv.find("offhand",4 if choice(i,1)==0 else 7))
		9:
			if ch==2 and choice(i,1)==0 and choice(i,2)==0:return loot(i,17)
			if ch==3 and choice(i,3)==1:
				g.s.lp+=1
				return "Ein Lernpunkt für eure gemeinsame Arbeit."
			if ch==5:return loot(i,g.inv.find("cloak",7))
		10:
			if ch==3 and choice(i,2)==1:
				g.s.pots+=2
				return "Zwei Heiltränke aus der Nachbarschaft."
			if ch==4:
				var craft=Family.trade_index(person(),st.answers)
				return loot(i,g.inv.ringstart+6*((person().gen+craft)%10)+(craft+choice(i,4))%6)
	return ""

func choose(i,j):
	if not ready(i) or not ishere("life"+str(i)):return
	if j<0 or j>=prompt(i).size():return
	var st=path(i)
	st.answers.append(j)
	st.bond=mini(100,st.bond+int(100./book(i).scenes.size())+int(j==0)*3)
	st.done=st.chapter+1>=book(i).scenes.size()
	st.waiting=not st.done
	if st.waiting:g.clockwork.start_chapter("life"+str(i),interval_years(i))
	if i==9 and st.chapter==3:decorate(i)
	if i==N:
		family=Family.book(person(),st.answers)
		if st.done:g.s.lives.archive.append(Family.estate(person(),st.answers))
	var xp=35+st.chapter*10
	var coins=18+st.chapter*4
	g.gain(xp,coins,1 if st.done else 0)
	var prize=consequence(i)
	var note=("%d EP, %s. "%[xp,Coins.full(coins)])+prize
	st.receipts.append(note.strip_edges())
	g.track=target(i)
	g.snd("level" if st.done else "loot")
	g.save_game()
	if st.done:
		note=book(i).after+" "+prize
		var acts=[["Ins Lebensbuch","v:book"],["Weiter","v:close"]]
		if i==N:acts.push_front(["Nächste Generation","v:heir"])
		talk(i,"Abgeschlossen   ·   "+book(i).title,note,acts)
		return
	next_dialog(i,note)

func heir_prompt():
	if not path(N).done:return
	var p=person()
	talk(N,"Ein Blatt für "+p.child,"Mit neun Jahren tritt "+p.child+" in die nächste Geschichte. Es vergeht keine zusätzliche Stadtzeit. Der Stammbaum bewahrt "+p.first+" und die bisherigen Generationen auf.",[["Generation %d beginnen"%(p.gen+1),"v:inherit"],["Später","v:book"]])
func inherit_page():
	if not path(N).done:return
	var state=g.s.lives
	var prev=person()
	# A past generation has no respawnable opponents. Keep the kill list short.
	var prefix="lives.%d."%N
	for code in g.s.defeated.duplicate():
		if code.begins_with(prefix):g.s.defeated.erase(code)
	state.family=Family.birth(state.seed+7919*prev.gen,prev,path(N).answers)
	state.paths[N]=fresh()
	state.paths[N].bond=person().base
	family=Family.book(person(),[])
	if g.room=="":
		g.show_screen("")
		g.near=""
		spawn(N)
		g.track=target(N)
	g.save_game()
	menu(N)

func act(id):
	if not id.begins_with("v:"):return
	g.hud.queue_redraw()
	var op=id.get_slice(":",1)
	var j=int(id.get_slice(":",2))
	var i=selected
	match op:
		"pick":
			if j>=0 and j<=N:menu(j)
		"close":g.show_screen("")
		"book":menu()
		"tab":
			panel=clampi(j,0,2)
			archive_page=0
		"move":
			var count=g.s.lives.archive.size()+int(not path(N).done) if panel==2 else path(i).answers.size()
			archive_page=clampi(archive_page+j,0,maxi(0,count-1))
		"go":go(i)
		"jump":jump(i)
		"heir":heir_prompt()
		"inherit":inherit_page()
		"choose":
			if focus==i:choose(i,j)
		"buy","start":
			if focus!=i or not ishere("life"+str(i)) or path(i).done or path(i).waiting or path(i).work==2 or work(i).is_empty():return
			if op=="start":start_task(i)
			elif work(i)[0]=="cost" and path(i).work==0:
				if g.s.coins<work(i)[2]:
					talk(i,"Es fehlt noch Kupfer","„Der Gerber hat meinen Riemen noch. Holst du ihn ab, können wir uns den Boten sparen.“",[["Zum Gerber","v:start"],["Später","v:close"]])
				else:
					g.s.coins-=work(i)[2]
					path(i).work=2
					scene_dialog(i)


func sentence(t):
	return t.left(1).to_upper()+t.substr(1)
func profile():
	var p=person()
	var st=path(N)
	var age_now=age(N)
	var profession=Family.vocation(p,st.answers)
	var prefix="Freunde mit "+p.buddy if choice(N,1)!=1 else "Versöhnung mit "+p.foe
	var record=[
		["Familie",p.parents+"   ·   Geschwisterkind "+p.sibling],
		["Geburtsjahr","Jahr %d   ·   %d Jahre   ·   %s"%[p.dob+1,age_now,p.town]],
		["Begabung",sentence(p.gift)],
		["Traum",sentence(Family.PROFS[p.calling][1])],
		["Ausbildung",profession[0] if not st.answers.is_empty() else "Die Wahl liegt bei dir"],
		["Menschen",prefix+"   ·   "+sentence(p.place)],
		["Erbstück",sentence(p.inherited)],
		["Besitz",sentence(p.land)+"   ·   "+("Schulden" if p.owed else "Schuldenfrei")],
		["Haushalt",p.mate+" und Kind "+p.child if age_now>=34 else "Bei den Eltern"],
		["Erinnerung",sentence(p.time)] ]
	return record
func relationship():
	var a=path(9).answers
	if a.size()<2:return "Bekanntschaft"
	var title="Freundschaft" if a[1]==1 else "Partnerschaft"
	if a.size()>2 and a[1]==0 and a[2]==0:title="Verheiratet"
	if a.size()>2 and a[1]==1 and a[2]==0:title="Gemeinsame Kartenschule"
	if a.size()>3:title+="   ·   "+("Stipendium für Alin" if a[3] else "Patenschaft für Alin" if a[1]==1 else "Alin adoptiert")
	return title
func personal(i):
	var a=path(i).answers
	var where=book(i).town
	if i==N:return "Generation %d   ·   Jahr %d   ·   %s"%( [person().gen,person().dob+age(i)+1,person().town] )
	if i==9:return relationship()
	if a.size()>0:
		match i:
			0:
				if a.size()>1:return "Werkzeugschmied" if a[1] else "Waffenschmied"
			1:
				if g.s.hatchling:return "Drachenfreund   ·   Jungdrache als Gefährte verfügbar"
				return ["Ein eigenes Nest","Schützling im Institut","Zirkusflüchtling","Gerettet trotz Schalenschaden"][a[0]]
			2:
				if a.size()>2:return "Im Dienst der Handelsgesellschaft" if a[0]==0 else "Verbündete der Diebesgilde"
			3:return "Strafdienst an der Brücke" if a.size()<3 and a[0] else "Eine zweite Chance"
			4:return "Nikos Familie   ·   "+("Drei blaue Kreuze" if a[0]==0 else "Eine Dackelpfote")
			5:return "Ruf der Laterne   ·   "+("Drei kurze Signale" if a[0]==0 else "Ein langer Lichtschein")
			6:return "Der rote Apfel" if a[0]==0 else "Theos Obstgarten"
			7:return "Die dreizehnte Stunde" if a[0]==0 else "Das lose Zahnrad"
			8:return "Gebärden im Turm"
	return "Aufenthaltsort   ·   "+where
func directions(i):
	var st=path(i)
	if st.done:
		if i==N:return person().child+" hat das Erbe angetreten. Du kannst diese Familie so viele Generationen begleiten, wie du möchtest."
		return book(i).after
	if st.waiting:
		var j=book(i).scenes[st.chapter+1]
		if delayed(i):return "„"+j[1]+"“ ist unterwegs. "+g.clockwork.chapter_hint("life"+str(i))+" Wandere weiter oder hilf inzwischen jemand anderem."
		return "„"+j[1]+"“ ist angekommen. Nur diese Geschichte schreitet beim Lesen voran."
	if st.work==2:return "Das ist geschafft. Kehre zu "+current_name(i)+" zurück und sprich mit E."
	if st.work==1:
		var j=work(i)
		var desc=j[3] if j[0]!="cost" else "Hol den Riemen beim Gerber ab und spar dir die Kupfermünzen."
		if j[0]=="hunt":desc+="   %d / %d besiegt."%[st.hits,required(i)]
		return desc
	if st.chapter==0:return book(i).intro
	return "Sprich mit "+current_name(i)+" in "+book(i).town+". Nimm Theo mit. Mit E beginnt die Begegnung."
func draw():
	var h=g.hud
	var i=selected
	var s=path(i)
	var b=book(i)
	var complete=0
	for k in N:
		if path(k).done:complete+=1
	var p=h.pane("Das Lebensbuch","%d von 10 Lebensgeschichten   /   Die Familie Wester wächst über Generationen. Theo bleibt für immer bei dir."%complete)
	for k in N+1:
		var row=path(k)
		var y=p.y+k*44.
		var on=h.keyrect(p.x,y,385,40,"v:pick:"+str(k))
		var active=k==i
		var col=h.green if row.done else (h.gold if row.waiting else h.cyan if row.chapter>0 or row.work>0 else h.muted)
		var label="Familie Wester   ·   %d"%person().gen if k==N else book(k).title
		h.box(p.x,y,385,40,h.tint if active or on else h.panel,h.gold if active else Color.TRANSPARENT,8)
		h.gem(p.x+19,y+20,7,col)
		h.text(p.x+36,y+8,label,17,h.white if active else h.sub,h.bold,false,281)
		h.text(p.x+347,y+9,str(row.answers.size())+"/"+str(book(k).scenes.size()),16,col,h.bold,true)
	var x=p.x+412
	var y=p.y
	var tabs=["Geschichte","Erinnerungen","Stammbaum" if i==N else "Beziehung"]
	for j in 3:h.btn(x+218*j,y,210,46,tabs[j],"v:tab:"+str(j),1 if j==panel else 0,17)
	if panel==1:draw_album(i,x,y)
	elif panel==2:draw_file(i,x,y)
	else:draw_path(i,x,y)

func draw_path(i,x,y):
	var h=g.hud
	var b=book(i)
	var st=path(i)
	h.text(x,y+64,b.title,31,h.white,h.serif,false,635)
	var words=number(i)+"   /   "+current_name(i)
	if age(i)>0:words+="   ·   %d Jahre"%age(i)
	words+="   /   "+b.town
	h.text(x,y+110,words,17,h.gold,h.bold,false,640)
	var count=b.scenes.size()
	var segment=561./float(count-1)
	var my= y+167
	h.draw_line(Vector2(x+34,my),Vector2(x+595,my),h.edge,3,true)
	if st.chapter>0:h.draw_line(Vector2(x+34,my),Vector2(x+34+segment*st.chapter,my),h.green,3,true)
	for j in count:
		var xx=x+34+segment*j
		var color=h.gold if st.chapter==j else h.green if j<st.chapter else h.muted
		h.draw_circle(Vector2(xx,my),13,h.ink)
		h.draw_arc(Vector2(xx,my),10.,0.,TAU,32,color,1.8,true)
		if j<=st.chapter:h.gem(xx,my,7,color)
		var tag=str(b.scenes[j][0])
		if i==6 and j==4:tag="Nele"
		if i==4 and j==3:tag="Mila"
		h.text(xx,my+16,tag,16,color,h.bold,true)
	h.text(x,y+223,phase(i),24,h.gold,h.bold,false,640)
	h.para(x,y+268,directions(i),635,20,h.white,26)
	var footer=personal(i)
	if st.waiting:footer="Zeit auf diesem Blatt   ·   "+advance_label(i)
	h.text(x,y+371,footer,17,h.sub,h.bold,false,635)
	var label="Wiedersehen" if st.done else "Zum Ziel laufen"
	if st.waiting:label="Brief öffnen   ·   "+advance_label(i)
	if i==N and st.done:label="Zur nächsten Generation"
	var action="v:jump" if st.waiting else "v:heir" if i==N and st.done else "v:go"
	if st.waiting and delayed(i):
		h.bar(x,y+441,415,10,1.-float(g.clockwork.seconds_left("life"+str(i)))/g.clockwork.wait_length(interval_years(i)),h.gold)
	else:h.btn(x,y+419,427,59,label,action,1,18)
	h.btn(x+439,y+419,208,59,"Zurück","v:close",3,18)
func draw_album(i,x,y):
	var h=g.hud
	var a=path(i).answers
	if a.is_empty():
		h.text(x,y+82,"Die erste Seite ist leer.",27,h.gold,h.serif)
		h.para(x,y+153,"Einmal erlebte Szenen und Entscheidungen kannst du hier wieder nachlesen. Das erneute Lesen verändert die Zeit nicht.",612,21,h.white,30)
		h.btn(x,y+418,645,59,"Zur Geschichte","v:tab:0",1)
		return
	var j=a.size()-1-clampi(archive_page,0,a.size()-1)
	var row=book(i).scenes[j]
	h.text(x,y+70,row[1],28,h.white,h.serif,false,640)
	h.text(x,y+113,"Erinnerung   %d / %d   ·   %s"%[j+1,a.size(),book(i).title],17,h.gold,h.bold,false,632)
	h.para(x,y+158,render(i,row[2]),630,19,h.white,26)
	h.line(x,y+303,639)
	var label=row[3][a[j]]
	if i==9 and j==3 and choice(i,1)==1 and a[j]==0:label="Patenschaft übernehmen"
	h.text(x,y+321,"Du   ·   "+label,19,h.cyan,h.bold,false,630)
	h.text(x,y+360,path(i).receipts[j],17,h.sub,h.body,false,630)
	h.btn(x,y+418,314,59,"‹  Älter","v:move:1" if j>0 else "",0)
	h.btn(x+326,y+418,318,59,"Neuer  ›","v:move:-1" if archive_page>0 else "",0)
func draw_file(i,x,y):
	var h=g.hud
	var s=path(i)
	var arc=g.s.lives.archive
	if i==N:
		var old=archive_page>0 and not arc.is_empty()
		var rows=[]
		var count=arc.size()-int(s.done)
		var title=""
		if old:
			var r=arc[count-archive_page]
			title="%d   ·   %s Wester"%( [r.gen,r.name] )
			rows=[["Geburt","Jahr %d   /   %s"%[r.born+1,r.home]],["Beruf",r.job],["Begabung",sentence(r.gift)],["Familie",r.relation+" und Kind "+r.child],["Geschwister",r.sibling],["Nachbarn",r.help],["Rivale",r.foe],["Besitz",r.place],["Vererbt",r.item],["Erinnerung",r.mem]]
		else:
			title="%d   ·   %s Wester"%( [person().gen,person().first] )
			rows=profile()
		h.text(x,y+58,title,26,h.white,h.serif,false,638)
		for j in rows.size():
			var yy=y+101+j*30
			h.text(x,yy,rows[j][0],16,h.gold,h.bold)
			h.text(x+165,yy,rows[j][1],17,h.white,h.body,false,465)
		h.btn(x,y+419,314,59,"‹  Vorfahren","v:move:1" if archive_page<count else "",0,18)
		h.btn(x+326,y+419,318,59,"Nachkommen  ›","v:move:-1" if archive_page>0 else "",0,18)
		return
	h.text(x,y+72,current_name(i),30,h.white,h.serif)
	h.text(x,y+128,personal(i),20,h.gold,h.bold,false,630)
	h.text(x,y+175,"Vertrauen   ·   %d / 100"%s.bond,18,h.cyan,h.bold)
	h.bar(x,y+210,638,10,float(s.bond)/100.,h.cyan)
	h.text(x,y+250,"Andenken",21,h.gold,h.bold)
	var gifts="Noch kein Geschenk erhalten." if s.items.is_empty() else "   /   ".join(s.items)
	h.para(x,y+285,gifts,630,19,h.white,26)
	if not s.met.is_empty():h.text(x,y+326,"Getroffen   ·   "+", ".join(s.met),17,h.green,h.bold,false,625)
	h.text(x,y+357,"Seit der ersten Begegnung   ·   "+str(years_in(i))+" von "+lifespan(i),17,h.sub,h.bold)
	h.btn(x,y+419,644,59,"Zur Geschichte","v:tab:0",1,19)


## Relatives join later chapters. They have their own scene location, portrait,
## reactions to the player's decisions and a one-time entry in the relationship tab.
func kin(i):
	var age_page=path(i).chapter
	match i:
		0:
			if age_page>=5:
				return ["Jette","maid" if age_page==5 else "woman","Emils Tochter","„Als ich klein war, hat Papa manchmal dreimal an meine Zimmertür geklopft. Seit heute weiß ich, woher er das hatte.“" if age_page==5 else ("„Ein einziger Funke. Ich habe ihn aufgehoben und das erste Werkzeug damit geschmiedet.“" if choice(i,5)==0 else "„Ein Schlag pro Atemzug. An schlechten Tagen brauche ich zwei. Papa hat sich meinen Takt abgeschaut.“")]
		1:
			if age_page>=3:return ["Achata","drake","Funkels Gefährtin","Drei Eier liegen im Reisig. Die Drachin schiebt dir das wärmste ganz dicht an die Hand." if age_page==3 else "Die Kinder sind flügge. Achata legt ihren Kopf in den leeren Horst. Hoch oben schiebt sich ein Schwarm winziger Schatten über die Sonne."]
		2:
			if age_page>=1:return ["Ben",["","boy","youth","man","father"][age_page],"Runas Bruder","„Sie hat mir immer die größere Hälfte gegeben. Also, wenn ich dran war, hab ich meine Hälfte zuerst angebissen. Dann konnte sie nicht mehr tauschen.“"]
		3:
			if age_page>=2:return ["Eren","youth" if age_page==2 else "man","Jareks Sohn","„Ein echter Ritter, mein Vater. Er hat mir die ganze Geschichte erzählt. Auch den Teil, in dem er im Graben lag.“"]
		4:
			if age_page==2:return ["Mila","girl","Nikos Enkelin","„Opa lässt mich den Faden einfädeln. Wenn er nicht hinsieht, mache ich zwei Knoten rein. Dann hält es doppelt.“"]
		6:
			if age_page==3:return ["Marta","girl","Ennos Enkelin","„Ich habe Theo eine Pfote in den Ton gedrückt. Die ist genau so groß wie die auf dem alten Abdruck.“"]
		9:
			if choice(i,3)>=0:return ["Alin","girl" if age_page==3 else ("woman" if age_page==4 else "mother"),"Adoptivkind" if choice(i,1)==0 and choice(i,3)==0 else ("Patenkind" if choice(i,3)==0 else "Stipendiatin"),"„Ich zeichne immer erst den Weg zum Zuhause ein. Wenn ich mich dann im Rest verliere, weiß ich wenigstens, wie ich wieder zurückkomme.“" if age_page<5 else "„Hier fängt jede meiner Karten an.“ Alin tippt auf das Fenster nach Westen. „Und hier schläft immer noch derselbe Dackel.“"]
		10:
			var p=person()
			if age_page==4:return [p.child,"boy" if p.child_sex==0 else "girl","Nächste Generation","„Mama und Papa haben von dir erzählt. Stimmt es, dass Theo jede Geschichte kennt, aber nicht eine davon weitererzählt?“"]
			if age_page==3:return [p.mate,"woman" if p.sex==0 else "man","Familie Wester","„Wenn du das Kleine einmal in den Schlaf geschaukelt hast, bloß nicht stehen bleiben. Verrätst du uns, wie du das damals bei "+p.first+" gemacht hast?“"]
			if age_page==0 and p.gen>1:
				var prior=g.s.lives.archive[-1]
				return [prior.name,"father" if prior.get("male",false) else "mother","Generation "+str(prior.gen),"„Das ist also mein Kind. Genauso neugierig wie ich damals.“ Der Blick wandert zu dem alten Erbstück. „Und du warst bei uns beiden dabei.“"]
	return []
func reserved(p):
	# A relative may have spawned before a later quest marker or another family.
	for anchor in Family.HOMES:
		if p.distance_to(g.freepoint(anchor[1]))<3.35 or p.distance_to(g.freepoint(anchor[2]))<3.35:return true
	for tale in Stories.BOOKS:
		if p.distance_to(g.freepoint(tale.point))<3.35:return true
		for row in tale.scenes:
			if row.size()<5:continue
			var job=row[4]
			if p.distance_to(g.freepoint(job[5] if job[0]=="cost" else job[2]))<3.35:return true
	return false
func nearby_free(i):
	var home=g.npcs["life"+str(i)].p
	for offset in [Vector2(4,0),Vector2(3,-3),Vector2(4,2),Vector2(0,-5),Vector2(-2,4),Vector2(-5,-3),Vector2(0,6),Vector2(5,-3),Vector2(-3,6),Vector2(-5,3),Vector2(5,5)]:
		var p=home+offset
		if not g.passable(p) or g.grid.is_point_solid(Vector2i(p.round())):continue
		var ok=true
		for k in g.npcs:
			if g.npcs[k].p.distance_to(p)<3.35:
				ok=false
				break
		if ok and not reserved(p):return p
	return null
func decorate(i):
	if g.room!="":return
	var p=g.npcs["life"+str(i)].p
	if i in [1,2,5,6,7]:
		var ob=g.npcs["life"+str(i)].ob
		var stage=path(i).chapter
		if i!=1 or stage>=3:
			var piece=Keepsake.new().build(i,stage,choice(i,0))
			var loc=p+{1:Vector2(2,-4),2:Vector2(-1,-1),5:Vector2(1.7,-1.7),6:Vector2(1.8,-3.9),7:Vector2(1.5,-1.75)}[i]
			if piece!=null:
				ob.add_child(piece)
				piece.top_level=true
				piece.global_position=g.v3(loc)
				piece.global_rotation=Vector3.ZERO
				piece.scale=Vector3.ONE
	var id="lifekin"+str(i)
	clean(id)
	var relation=kin(i)
	if relation.is_empty():return
	var where=nearby_free(i)
	if where==null:return
	g.new_npc(id,where,relation[1],relation[0])
	var m=g.npcs[id].ob
	m.life_style((i+11)%16 if i!=10 else (i+person().gen+(1 if path(i).chapter==4 else -1))%16)
func kin_dialog(i):
	var item=kin(i)
	if item.is_empty():return
	var st=path(i)
	var bonus=""
	if item[0] not in st.met:
		st.met.append(item[0])
		st.bond=mini(100,st.bond+5)
		g.gain(20,0)
		g.save_game()
		bonus="   +20 EP"
	talk(i,item[0]+"   ·   "+item[2],item[3]+bonus,[["Lebensbuch","v:book"],["Weiter","v:close"]])
func farewell(i):
	var original=book(i).after
	if i==0 and g.inv.have(18)>0:return "Emil streicht über die Gravur. „Du hast ihn noch.“ Beim ersten Schlag schweigt die ganze Schmiede. Beim zweiten summt Jette leise mit. Der dritte gehört dir."
	if i==1 and g.inv.worn(13)>0:return "Der Ring wird ganz warm. Achata beantwortet jeden Herzschlag mit einem einzigen, tiefen Ton. Funkel antwortet aus dem Tal."
	if i==2 and g.inv.worn(g.inv.find("cloak",4))>0:return "„Den Saum hätte ich höher setzen sollen.“ Runa zupft an deinem Mantel. „Meine Schneiderin ist eine Handbreit kleiner als du. Seit dreißig Jahren versuche ich ihr das zu erklären.“"
	if i==3 and g.inv.worn(14)>0:return "„Halt, Rekrut!“ Jarek unterdrückt mühsam ein Lachen. „Den Helm würde ich unter tausend erkennen. Aber dir steht er wirklich besser.“"
	if i==4 and g.inv.worn(12)>0:return "„Du trägst ihn ja!“ Mila zählt jeden Faden an deinen Schultern. „Und was ist das hier?“ Theo hat den Rucksack schon wieder mit einer Pfote signiert."
	if i==9 and choice(i,2)==0 and choice(i,1)==0 and g.inv.worn(17)>0:return "Maris nimmt deine Hand und dreht den Ring mit dem Finger eine halbe Runde weiter. Dann legt sie den eigenen daneben. Erst zusammen ergeben die beiden Gravuren ein kleines Haus."
	return original

