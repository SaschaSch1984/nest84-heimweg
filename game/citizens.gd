extends RefCounted
const Coins=preload("res://coins810.gd")
## Daily decisions use the previous morning's snapshot. A person's outcome
## must not depend on whether their friend was processed first.
var w
var g
var folk=[]
var focus=0
var paths={}
var stops=[]
var connected={}
var clock=0.
var index=0
var stage=-1
var scheduled_day=-1
const PEOPLE=[
 ["Anni","Ried","Bäckerin","woman",32,0,1,"einen Steinofen für das Viertel","Vor Sonnenaufgang hört man den Teig atmen."],
 ["Peer","Ried","Müller","man",34,0,0,"einen zweiten Mahlstein","Das alte Rad schafft noch einen Winter."],
 ["Marten","Falk","Nachtwächter","father",42,1,3,"eine Glocke am Südtor","Zähl die Lichter, wenn du heimgehst. Eins fehlt immer."],
 ["Sanne","Falk","Heilerin","mother",41,2,2,"eine freie Krankenstube","Tee, Ruhe und ein bisschen Gesellschaft. Oft reicht das."],
 ["Ylvie","Auen","Botin","maid",21,5,8,"eine Postlinie ins Umland","Briefe tragen mehr als ein Sack voll Erz."],
 ["Ove","Dorn","Zimmermann","grandpa",60,4,6,"einen überdachten Marktstand","Ein Balken soll sich biegen dürfen."],
 ["Lotte","Dorn","Glaserin","woman",28,4,5,"farbige Fenster für die Schule","In jedem Stück Glas steckt noch etwas Feuer."],
 ["Ivo","Bruch","Schreiber","youth",19,3,14,"ein Buch über die Unterstadt","Heute schreibe ich die kleinen Geschichten auf."],
 ["Jette","Lenz","Fischerin","woman",35,0,4,"einen Kahn für die Post","Das Wasser erzählt mir, wo es gestern geregnet hat."],
 ["Enno","Lenz","Laternenwart","man",38,1,8,"Licht auf dem ganzen Südweg","Die letzte Lampe lasse ich länger brennen."],
 ["Finja","Ulme","Kräuterfrau","grandma",62,2,11,"einen Heilgarten","Diese Blätter helfen sogar einem störrischen Dackel."],
 ["Thilo","Ulme","Lehrer","father",40,3,10,"einen Lesesaal für alle","Bei der letzten Prüfung habe ich selbst etwas gelernt."],
 ["Ari","Saal","Händler","man",26,5,13,"ein festes Kontor","Das Wertvollste am Handel sind die Neuigkeiten."],
 ["Ida","Saal","Köchin","mother",45,0,12,"eine Suppenküche","Ein Topf für acht reicht auch für neun."],
 ["Reno","Bruch","Steinmetz","man",29,4,7,"ein Denkmal am Fluss","Wenn du mir einen Namen gibst, schlage ich ihn in Stein."],
 ["Nel","Teich","Waldläuferin","maid",25,1,16,"eine sichere Furt","Der Wind trägt Stimmen aus den Höhlen."],
 ["Kira","Holm","Weberin","woman",31,5,15,"einen Webstuhl mit Fußantrieb","Ich webe die Wege der Stadt in einen Teppich."]]
const HOMES=[Vector2(-8,13),Vector2(-15,6),Vector2(7,11),Vector2(7,29),Vector2(-26,9),Vector2(-34,4),Vector2(-6,37),Vector2(12,34),Vector2(10,-6),Vector2(-3,4)]
const SHOPS=[Vector2(-8.8,11.8),Vector2(5.1,39),Vector2(-14.8,35.2),Vector2(18,35.6),Vector2(-33,-12.9),Vector2(-46.9,6.6)]
const LABELS=["Brothaus","Südwache","Kräuterhaus","Sternenschule","Zimmerei","Handelshof"]
const DO=["Schicht","Rast","Einkauf","Besuch","Bauhilfe","Unterricht","Ernte","Pflege"]
const TASKS=["Ich gehe zur Arbeit.","Heute brauche ich eine Pause.","Wenn ich Brot finde, kaufe ich gleich für zwei.","Ich möchte heute Zeit mit %s verbringen.","Im Viertel gibt es noch einiges zu reparieren.","Ich lerne an der Sternenschule.","Heute helfe ich am Brothaus mit.","%s geht es schlecht. Ich bleibe dort."]
const REL=["Geschwister","Geschwister","Verheiratet","Verheiratet","Befreundet","Vater von","Tochter von","Brüder","Befreundet","Bruder von","Mutter von","Sohn von","Sohn von","Mutter von","Brüder","Befreundet","Befreundet"]
const WOMEN=["Sida","Enna","Vera","Lilou","Nela","Maike","Freda","Edda","Salome","Wenke","Tilda"]
const MEN=["Taro","Kuno","Jann","Faro","Ansel","Otis","Bela","Leif","Rowan","Cedric","Ole"]
# Die Tagesarbeit bleibt langfristig, kleine Besorgungen ändern sich stundenweise.
# Für alle Nachbarn wird erst entschieden und dann gemeinsam abgerechnet.
const PLACES86=[Vector2(-7,28),Vector2(-80,7),Vector2(80,7),Vector2(0,-68),Vector2(-57,52)]
const NAMES86=["Poststeg","Westkai","Seidenmarkt","Nordtor","Gärtnerhof"]
const WARE86=["Roggenbrote","Mehlsäcke","Fackeln","Teesalben","Briefbögen","Eichenbretter","Fensterglas","Urkunden","Räucherfische","Ölkannen","Salbeibündel","Lesefibeln","Gewürze","Eintöpfe","Mühlsteine","Felle","Wolldecken"]
const GOODS86=["Backschieber","Mühlrad","Wachschlüssel","Arztkoffer","Ledertasche","Ziehmesser","Blasrohr","Federkiel","Fischernetz","Zündstahl","Sichel","Schiefertafel","Feinwaage","Kupferkessel","Meißel","Jagdbogen","Spindel"]
const ROUTES86=[4,4,3,4,0,1,2,2,0,3,4,2,1,1,1,3,2]
const TEMPERS86=["Fürsorglich","Sparsam","Pflichtbewusst","Fürsorglich","Neugierig","Sparsam","Neugierig","Gesellig","Pflichtbewusst","Gesellig","Fürsorglich","Neugierig","Sparsam","Gesellig","Pflichtbewusst","Neugierig","Fürsorglich"]
func household(i):
	return {"production":2+i%3,"task":"","aim86":-1,"motive":"","private_letter":"","ear":"","heard":-1,"source":-1,"customer":-1,"sales":0,"deal":-1,"pay":0,"news_type":0,"today":[]}
func relay(i,detail,kind=0):
	var r=folk[i]
	r.ear=detail
	r.heard=g.s.day
	r.source=i
	r.news_type=kind
func remark(i):
	var r=folk[i]
	if r.source>=0 and r.heard>=g.s.day-3:
		if r.source==i:return r.ear
		return "Von "+folk[r.source].name+" habe ich das hier gehört. "+r.ear
	if w.d.bread<13:return "Am Brothaus sind gerade noch "+str(w.d.bread)+" Rationen übrig."
	if r.food<35:return "Heute muss ich früh zum Brothaus. Ich habe beinahe nichts mehr."
	if folk[r.friend].health<50:return folk[r.friend].name+" geht es schlecht. Ich werde mal nachsehen."
	return PEOPLE[i][8]
func arrange(hour,weather):
	for i in folk.size():
		var r=folk[i]
		r.task=""
		r.aim86=-1
		r.customer=-1
		r.motive=""
		if hour==6:r.today.clear()
	if hour<6 or hour>=22:return
	for i in folk.size():
		var r=folk[i]
		var peer=folk[r.friend]
		var work=PEOPLE[i][5]
		var place=ROUTES86[i]
		var pref=TEMPERS86[i]
		var stock=r.production
		var scores=[
			51+int(pref=="Pflichtbewusst")*10+int(stock<2)*24,
			95-r.energy+maxi(0,45-r.health)+int(r.plan==1)*32,
			85-r.food+int(r.plan==2)*16,
			69-r.bond/2+int(pref=="Gesellig")*13+int(r.plan==3)*28,
			70-peer.health+int(pref=="Fürsorglich")*10+int(r.plan==7)*44,
			32+stock*6+int(pref=="Sparsam")*10+int(r.cash<8)*17,
			36+int(pref=="Neugierig")*12+int(hour==18)*19+int(r.heard==g.s.day)*7]
		if hour in [6,14]:
			scores[0]+=10
			scores[5]+=9
		elif hour==11:
			scores[2]+=29
			scores[6]+=17
		else:
			scores[3]+=34
			scores[1]+=18
		if weather==3:
			scores[1]+=16
			scores[5]-=90
			scores[6]+=19
		if stock==0:scores[5]=-999
		if peer.health<33:scores[4]+=49
		if r.energy<21 or r.health<32:scores[1]+=100
		if r.food<24:scores[2]+=92
		var chosen=0
		var highest=-1000
		for option in scores.size():
			var rating=scores[option]+w.dice(8137+hour*1229+i*13+option,19)
			if rating>highest:
				chosen=option
				highest=rating
		var motive=""
		var task=""
		var target=-1
		match chosen:
			0:
				if hour==11:continue
				if r.plan in [0,1,3,7]:
					target=work
					task="Werkstatt" if work==4 else "Dienst"
					motive="Ich kümmere mich um den Nachschub." if stock<2 else "Ich will noch etwas zurücklegen."
			1:
				target=6
				task="Ruhe"
				motive="Ich bleibe zu Hause, bis ich wieder bei Kräften bin."
			2:
				target=9 if weather!=3 else 0
				task="Mahlzeit"
				motive="Ich versuche, etwas Warmes zu bekommen."
			3,4:
				target=7
				task="Pflege" if chosen==4 else "Besuch"
				motive=("Ich kümmere mich um "+peer.name+".") if chosen==4 else ("Ich schaue bei "+peer.name+" vorbei.")
				r.customer=r.friend
			5:
				target=10+place
				task="Verkauf"
				motive="Ich biete dort "+WARE86[i]+" an."
			6:
				target=8 if hour>=18 or weather==3 else 9
				task="Neuigkeiten"
				motive="Ich möchte hören, was es Neues gibt."
		if task!="":
			r.aim86=target
			r.task=task
			r.motive=motive
	stage=-1
func visitors(hour):
	# Besuchende gehen zum Ziel der anderen Person. Bei gegenseitigen
	# Besuchen treffen sich beide bei der zuerst genannten Familie.
	for i in folk.size():
		var r=folk[i]
		if r.customer<0:continue
		var peer=folk[r.customer]
		if peer.customer==i:
			r.aim86=6 if i<r.customer else 7
		else:
			var dest=location_for(r.customer,hour)
			r.aim86=dest if not dest in [6,7] else 7
	stage=-1
func location_for(i,hour):
	if folk[i].aim86>=0 and hour>=6 and hour<22:return folk[i].aim86
	return routine_location(i,hour)
func spot_name(i,place):
	if place>=10:return NAMES86[place-10]
	if place==7:return "Bei "+folk[folk[i].friend].name
	return (LABELS+["Daheim","Besuch","Zur Laterne","Markt"])[place]
func headline(i):
	var r=folk[i]
	return r.task if r.task!="" else DO[r.plan]
func log_turn(hour,subset=[]):
	for i in folk.size():
		if not subset.is_empty() and not i in subset:continue
		var r=folk[i]
		r.today.append("%02d Uhr    ·    %s    /    %s"%[hour,spot_name(i,location_for(i,hour)),headline(i)])
		if r.today.size()>5:r.today.pop_front()
func settle(hour):
	var talks=[]
	for i in folk.size():
		var r=folk[i]
		var v=location_for(i,hour)
		var unit=folk[r.friend]
		var destination=r.customer
		match r.task:
			"Dienst","Werkstatt":
				r.production=mini(6,r.production+1)
				r.energy=maxi(0,r.energy-2)
			"Ruhe":r.energy=mini(100,r.energy+6)
			"Mahlzeit":
				if r.food<55 and r.cash>=1 and w.d.bread>0:
					r.food=mini(100,r.food+12)
					w.d.bread-=1
					r.cash-=1
			"Pflege","Besuch":
				if r.task=="Pflege":unit.health=mini(100,unit.health+4)
				r.bond=mini(100,r.bond+2)
				unit.bond=mini(100,unit.bond+1)
			"Verkauf":
				if r.production>0:
					r.production-=1
					r.cash+=2
					r.sales+=1
					if i in [0,1,8,13] and w.d.bread<18:w.d.bread+=1
		# Nur persönlich geteilte Nachrichten wandern weiter, ein Kontakt pro Schicht.
		var best=-1
		for j in folk.size():
			if i==j:continue
			var peer=folk[j]
			if peer.heard<=r.heard or peer.heard<g.s.day-3:continue
			if destination!=j and peer.customer!=i and (v in [6,7] or location_for(j,hour)!=v):continue
			if best<0 or peer.heard>folk[best].heard:best=j
		if best>=0:
			var source=folk[best]
			talks.append([i,source.heard,best,source.ear,source.news_type])
	for news in talks:
		var r=folk[news[0]]
		r.heard=news[1]
		r.source=news[2]
		r.ear=news[3]
		r.news_type=news[4]

func fresh(i):
	var r=PEOPLE[i]
	var base={"name":r[0],"job":r[2],"born":1-r[4]*365-i*11,"home":[0,0,1,1,2,4,4,6,7,7,8,8,5,5,6,3,9][i],"friend":r[6],"bond":41+i%6*5,"health":92-(i*11)%25,"energy":71+i%7*4,"food":52+(i*7)%41,"cash":8+i%6*4,"hope":0,"wish":0,"level":1,"trust":0,"work":0,"plan":0,"reason":"Erste Schicht","memory":[],"talk":0,"paid":0,"gen":0,"contract":0,"due":0,"renown":0,"guided":-1,"day":0,"credit":0}
	base.merge(household(i))
	return base
func init():
	g=w.g
	focus=0
	folk=w.d.people
	if folk.size()!=PEOPLE.size():
		folk.clear()
		for i in PEOPLE.size():folk.append(fresh(i))
		for i in PEOPLE.size():decide(i)
	for i in folk.size():folk[i].merge(fresh(i))
func nm(i):return folk[i].name+" "+PEOPLE[i][1]
func age(i):return maxi(18,(g.s.day-folk[i].born)/365)
func memory(i,s):
	var m=folk[i].memory
	m.push_front("Tag "+str(g.s.day)+"   ·   "+s)
	m.resize(mini(4,m.size()))
func decide(i):
	var r=folk[i]
	var other=folk[r.friend]
	var low=w.d.bread<13
	var job=PEOPLE[i][5]
	var scores=[58+(26 if r.cash<=7 else 0)+r.level*2,111-r.energy,105-r.food,74-r.bond/2,104-g.city.prosperity(),43-r.level,99 if low else 24,(116-other.health if other.health<54 or other.energy<16 else 0)]
	# Specialist crews respond first. Stagger the rest by household to
	# keep a shortage from pulling every single worker off their regular job.
	if low and job!=0:scores[6]=73+maxi(0,10-w.d.bread)*2+int((i+g.s.day)%4==0)*10
	if low and job!=4:scores[4]=mini(scores[4],60)
	if job!=4:scores[4]-=8
	if r.food<28:scores[2]+=57
	if r.energy<21 or r.health<37:scores[1]+=56
	if other.energy<16:scores[7]+=54
	if g.s.weather==3:scores[4]+=22
	if job==2:scores[7]+=15
	if job==0:scores[6]+=17
	if r.cash>22:
		scores[5]+=14
		scores[0]-=mini(12,(r.cash-22)/3)
	if g.s.weather==3 and job==4:scores[4]=maxi(71,scores[4])
	if r.guided>=0:scores[r.guided]+=46
	if r.bond<=22:scores[3]+=33
	var best=-1
	for j in scores.size():
		var roll=w.dice(i*311+j*37,35)
		if scores[j]+roll>best:
			best=scores[j]+roll
			r.plan=j
	r.reason=["Für mein Vorhaben fehlt noch Geld.","Meine Kräfte sind fast aufgebraucht.","Meine Vorräte gehen zur Neige.","Wir haben uns lange nicht gesehen.","Die Stadt braucht helfende Hände.","Ich möchte mein Handwerk verbessern.","Das Kornlager muss gefüllt werden.","Mein Lieblingsmensch braucht Hilfe."][r.plan]
	if r.plan==r.guided:r.reason="Ich habe mir deinen Rat zu Herzen genommen."
	r.guided=-1
func aim(i):
	var r=folk[i]
	return PEOPLE[i][7] if r.wish==0 else ["Werkzeug für einen Lehrling","Vorräte für den Winter","ein Stipendium für die Nachbarschaft"][(r.wish-1)%3]
func need(i):return 42+mini(38,folk[i].wish*6)
func plan_text(i):
	var r=folk[i]
	if r.motive!="":return r.motive
	var t=TASKS[r.plan]
	return t%folk[r.friend].name if "%s" in t else t
func day():
	var d=w.d
	var workers=0
	var produced=5+g.city.bonus("food")
	var event=(g.s.day+w.d.seed)%19
	var repair=0
	var care=0
	var trend=0
	var priority=[]
	for i in folk.size():
		var r=folk[i]
		var j=PEOPLE[i][5]
		var other=folk[r.friend]
		r.bond=maxi(0,r.bond-2)
		r.food-=14+w.dice(i,6)
		var strain=13
		match r.plan:
			0:
				workers+=1
				r.work+=1
				r.cash+=4+r.level+g.city.bonus("trade")
				if j==0:produced+=4
				if j==4:repair+=1
				if j==2:care+=1
			1:strain=-64
			2:r.food+=26
			3,7:
				other.health+=13
				other.energy+=16
				r.bond=mini(100,r.bond+25)
				other.bond=mini(100,other.bond+19)
				if r.cash>7 and other.cash<6:
					r.cash-=4
					other.cash+=4
				if r.plan==7:
					memory(r.friend,r.name+" hat mich gepflegt.")
					memory(i,"Bei "+other.name+" geblieben.")
					if trend==0:w.record("Zeit füreinander",r.name+" übernimmt die Pflege von "+other.name+". Im Viertel fehlt eine Schicht.")
					trend+=1
				strain=-20 if r.plan==3 else 3
			4:
				workers+=1
				repair+=3
				r.cash+=3
				strain=17
			5:
				workers+=1
				r.work+=3+g.city.bonus("study")
			6:
				workers+=1
				produced+=5
				r.cash+=3
				strain=19
		if w.guild_member(i):
			r.cash+=1
			r.bond=mini(100,r.bond+2)
		if r.plan in [0,4,6] and r.cash>=9:
			var share=mini(5,r.cash-8)
			r.cash-=share
			r.hope+=share
		if r.hope>=need(i) and not (i in [4,8] and r.wish==0 and not g.life86.running()):
			r.hope-=need(i)
			var done=aim(i)
			r.wish+=1
			d.projects+=1
			repair+=6
			memory(i,"Geschafft! "+done.capitalize()+".")
			w.record(nm(i)+" erfüllt sich einen Wunsch",done.capitalize()+" ist finanziert. Die Nachbarn erhalten Baumaterial.")
		# Living expenses rise with savings. Crafters can still fund their next project.
		if r.cash>32:r.cash-=(r.cash-30)/5
		r.energy-=strain
		if r.work>=8+r.level*4+r.level*r.level and r.level<9:
			r.level+=1
			r.work=0
			memory(i,"Handwerk auf Stufe "+str(r.level)+" gebracht.")
		if r.contract>0 and r.due<g.s.day:
			r.cash+=r.pay
			r.pay=0
			r.contract=0
			r.trust=maxi(-20,r.trust-4)
			memory(i,"Du hast unsere Verabredung verpasst.")
			relay(i,g.s.name+" hat meine Sendung vergessen.",-1)
			w.record("Verpasst",nm(i)+" hat vergeblich auf deine Lieferung gewartet.")
		priority.append(i)
	if event in [2,3,4,5] or g.s.weather==3:
		produced=produced/2
		if event==2:w.record("Das Korn wird knapp","Nasse Garben verderben. Die Ernte fällt für vier Tage kleiner aus.")
	if event==12:
		produced+=16
		w.record("Erntedank","Sechzehn zusätzliche Rationen kommen auf den Markt.")
	if event==8:
		var hurt=w.dice(221,17)
		folk[hurt].health-=60
		memory(hurt,"Beim Aufräumen am Kai verletzt.")
		w.record("Ein Unfall am Kai",nm(hurt)+" muss sich erholen. Wer übernimmt die Pflege?")
	d.bread=mini(58,d.bread+produced)
	priority.sort_custom(func(i,j):return folk[i].food<folk[j].food)
	for i in priority:
		var r=folk[i]
		if r.food<80 and d.bread>0:
			d.bread-=1
			r.food+=16
			r.cash=maxi(0,r.cash-1)
		if r.plan==2 and d.bread>0 and r.cash>=3:
			d.bread-=1
			r.cash-=3
			r.food+=14
		r.energy=clampi(r.energy,0,100)
		r.food=clampi(r.food,0,100)
		r.health=clampi(r.health+(-11 if r.food<20 or r.energy<12 else 1)+care+g.city.bonus("health")+(15 if r.plan==1 else 0),8,100)
		if age(i)>=72 and i==(g.s.day/365)%17 and g.s.day%365==1:
			var old=nm(i)
			var gen=r.gen+1
			var carried=r.trust/2
			var heritage=r.cash/2
			r=fresh(i)
			folk[i]=r
			r.gen=gen
			if i in [4,8] and g.life86.running():r.wish=1
			r.trust=carried
			r.cash+=heritage
			r.born=g.s.day-(19+i%7)*365
			var names=WOMEN if _female(i) else MEN
			r.name=names[(i+gen*3)%names.size()]
			memory(i,old+" hat mir vom alten Viertel erzählt.")
			w.record("Generationswechsel",old+" zieht sich zurück. "+nm(i)+" übernimmt die Arbeit.")
	d.workers=workers
	d.supply=clampi(d.bread/4,0,12)
	if repair>=3:g.city.gift(mini(8,repair/3),"Nachbarschaft")
	for i in folk.size():decide(i)
	stage=-1
func key(i):return "citizen"+str(i)
func idx(k):return int(k.substr(7))
func shift():
	return shift_at(g.s.hour)
func shift_at(h):
	return 0 if h<6. or h>=22. else (1 if h<11. else 2 if h<14. else 3 if h<18. else 4)
func location(i):return location_for(i,g.s.hour)
func routine_location(i,hour):
	var r=folk[i]
	var j=PEOPLE[i][5]
	var current=shift_at(hour)
	if current==0:return 1 if j==1 and r.plan==0 else 6
	if r.plan==1:return 6
	if current==4:return 8 if r.bond>28 else 6
	if current==2:return 9
	if r.plan==0:return j
	return [j,6,9,7,4,3,0,7][r.plan]
func title(i):return spot_name(i,location(i))
# Reserve reachable, distinct positions for a whole shift, even when the
# market is crowded. A free grid square can still be in a sealed courtyard.
func _reserve():
	scheduled_day=g.s.day
	stops.clear()
	var taken={}
	for k in g.npcs:
		if not k.begins_with("citizen"):taken[Vector2i(g.npcs[k].p.round())]=true
	for i in folk.size():
		var r=folk[i]
		var v=location(i)
		var goal=SHOPS[v] if v<6 else ([HOMES[r.home],HOMES[folk[r.friend].home],Vector2(-15,3),Vector2(-4,-2)]+PLACES86)[v-6]
		var offset=Vector2.RIGHT.rotated(i*2.39)*(1.43+.72*(i%4))
		var spot_at=_pick(goal+offset,taken)
		taken[spot_at]=true
		stops.append(Vector2(spot_at))
func _pick(p,taken):
	for ring in 11:
		var count=maxi(1,ring*8)
		for j in count:
			var cell=Vector2i((p+Vector2.RIGHT.rotated(TAU*j/count)*ring).round())
			if taken.has(cell) or g.grid.is_point_solid(cell):continue
			if not connected.has(cell):
				connected[cell]=not g.grid.get_id_path(cell,Vector2i(g.START)).is_empty()
			if connected[cell]:return cell
	return Vector2i(g.freepoint(p).round())
func spot(i):return stops[i]
func _female(i):return PEOPLE[i][3] in ["maid","woman","mother","grandma"]
func _model(i):
	var years=age(i)
	if years>56:return "grandma" if _female(i) else "grandpa"
	if years<25:return "maid" if _female(i) else "youth"
	if years>=38:return "mother" if _female(i) else "father"
	return "woman" if _female(i) else "man"
func _actor(i,pos):
	var k=key(i)
	g.new_npc(k,pos,_model(i),folk[i].name+"  ·  "+folk[i].job)
	g.npcs[k].ob.life_style(i+2+folk[i].gen*3)
	g.npcs[k].ob.rotation.y=i*2.39
	g.npcs[k].generation=folk[i].gen
func spawn():
	if g.room!="":return
	stage=shift()
	connected.clear()
	_reserve()
	for i in folk.size():_actor(i,spot(i))
	reset_routes()
func reset_routes():
	for i in paths:
		if key(i) in g.npcs:g.npcs[key(i)].moving=false
	paths.clear()
	index=0
	clock=0.
func tick(dt):
	if g.room!="" or not g.npcs.has("citizen0"):return
	if stage!=shift() or scheduled_day!=g.s.day:
		stage=shift()
		_reserve()
		reset_routes()
	clock-=dt
	if index<folk.size() and clock<=0.:
		var i=index
		var n=g.npcs[key(i)]
		if n.generation!=folk[i].gen or n.ob.kind!=_model(i):
			_actor(i,n.p)
			n=g.npcs[key(i)]
		var point=spot(i)
		n.title=folk[i].name+"  ·  "+folk[i].job
		if point.distance_to(n.p)>.10:
			var route=g.grid.get_id_path(Vector2i(n.p.round()),Vector2i(point.round()))
			if route.size()>0:paths[i]={"pts":route,"j":1 if route.size()>1 else 0}
		clock=.095
		index+=1
	for i in paths.keys():
		var k=key(i)
		if not g.npcs.has(k):continue
		var n=g.npcs[k]
		var p=paths[i]
		n.moving=false
		if p.j>=p.pts.size():
			paths.erase(i)
			continue
		if (g.track==k and not g.route.is_empty()) or (k in [g.near,g.track] and n.p.distance_squared_to(g.a)<8.6):continue
		var v=Vector2(p.pts[p.j])-n.p
		if v.length()<.10:
			n.p=Vector2(p.pts[p.j])
			n.ob.position=g.v3(n.p)
			p.j+=1
			continue
		n.p=g.shift(n.p,v.limit_length(dt*1.72))
		n.ob.position=g.v3(n.p)
		n.ob.rotation.y=g.angle(v)
		n.moving=true
func is_here(i):
	return g.room=="" and key(i) in g.npcs and g.npcs[key(i)].p.distance_to(g.a)<3.15
func meet(i):
	focus=i
	var r=folk[i]
	var response=PEOPLE[i][8]
	if r.talk and not r.memory.is_empty():response=r.memory[0].get_slice("   ·   ",1)
	if r.plan==7:response="Bitte, ich muss zu "+folk[r.friend].name+"."
	if r.food<30:response="Seit gestern habe ich kaum etwas gegessen."
	if r.talk!=g.s.day:
		r.talk=g.s.day
		r.trust=mini(100,r.trust+2)
	var opts=[["Lebensweg","worldbook:folk"],["Helfen","worldbook:people:help"],["Neuigkeiten","worldbook:people:rumor"],["Weiter","close"]]
	if g.life86.addressed(i):
		opts[1]=["Paket abgeben","life86:deliver"]
	elif i in [4,8]:
		opts[1]=["Postlinie","life86:post"]
	else:
		opts[1]=["Tageslauf","life86:person"]
	g.story.dialog(nm(i),"„"+response+" "+plan_text(i)+"“",opts,r.job+"    /    "+title(i)+"    /    Vertrauen %+d"%r.trust)
func negotiate(i):
	var r=folk[i]
	if r.contract!=0:return "Du hast den Lohn schon vereinbart."
	if r.day==g.s.day:return "Für heute ist die Sache erledigt."
	if r.deal==g.s.day:return "Mein letztes Angebot gilt bis heute Abend."
	r.deal=g.s.day
	var heard=r.news_type if g.s.day-r.heard<=3 else 0
	var bonus=clampi(1+heard+int(r.trust>=8)+int(r.trust>=20)+int(r.food<40)-int(TEMPERS86[i]=="Sparsam"),0,4)
	r.pay=mini(bonus,maxi(0,r.cash-4))
	if r.trust<0 or heard<0 or r.health<27:r.pay=0
	if r.pay==0:
		memory(i,"Über den üblichen Lohn sind wir nicht hinausgekommen.")
		return "Mehr als die neun Kupfer der Gilde kann ich gerade nicht anbieten."
	memory(i,"Für deine Hilfe lege ich "+str(r.pay)+" Kupfer drauf.")
	return "Vierzehn sind zu viel. Ich biete dir "+str(9+r.pay)+" Kupfer, wenn du heute zusagst."
func reward(i):
	var r=folk[i]
	return 9+(r.pay if r.contract>0 or r.deal==g.s.day else 0)
func act(id):
	var r=folk[focus]
	var k=id.get_slice(":",0)
	var j=int(id.get_slice(":",1))
	match k:
		"show":
			focus=posmod(j,folk.size())
			w.open("folk")
		"visit":g.walk_to(key(focus))
		"friend":
			focus=r.friend
			w.open("folk")
		"rumor":
			g.story.dialog(nm(focus),"„"+remark(focus)+"“",[["Dein Alltag","life86:person"],["Poststeg","life86:post"],["Danke","close"]],"Am Markt")
		"help","guide","errand":
			if not is_here(focus):
				g.walk_to(key(focus))
				return
			w.open("folk")
			if k=="help":
				if r.paid==g.s.day:w.note="Heute hast du schon geholfen."
				elif g.s.coins<3:w.note="Ein warmes Essen kostet drei Kupfer."
				else:
					g.s.coins-=3
					r.paid=g.s.day
					r.trust=mini(100,r.trust+6)
					r.food=mini(100,r.food+42)
					r.health=mini(100,r.health+18)
					r.energy=mini(100,r.energy+15)
					memory(focus,"Du hast mir warmes Essen gebracht.")
					relay(focus,g.s.name+" hat für mich ein Essen bezahlt.",1)
					w.note="Geteiltes Essen   ·   +6 Vertrauen"
			elif k=="guide":
				r.guided=posmod(r.guided+1,8)
				w.note="Morgen entscheidet "+r.name+", ob dein Rat passt."
			elif r.contract==0 and r.day==g.s.day:w.note="Heute hast du bereits geliefert."
			elif r.contract==0:
				r.contract=1 if r.food<40 or PEOPLE[focus][5]==0 else 2
				if r.deal!=g.s.day:r.pay=0
				r.cash-=r.pay
				r.due=g.s.day+3
				memory(focus,"Du hast Hilfe zugesagt.")
				w.note="Lieferung zugesagt. Noch drei Tage Zeit."
			else:
				if r.day==g.s.day:w.note="Erst morgen ist wieder eine Lieferung nötig."
				elif r.contract==1 and g.s.pots<1:w.note="Du brauchst einen Heiltrank."
				elif r.contract==2 and g.s.metal<2:w.note="Du brauchst zwei Erz."
				else:
					if r.contract==1:g.s.pots-=1
					else:g.s.metal-=2
					memory(focus,"Du hast Wort gehalten. Das vergesse ich nicht.")
					relay(focus,g.s.name+" liefert pünktlich. Darauf ist Verlass.",1)
					r.trust=mini(100,r.trust+12)
					r.hope+=8
					r.day=g.s.day
					r.contract=0
					var wage=9+r.pay
					r.pay=0
					g.gain(18,wage)
					g.city.gift(2,"Lieferung für "+r.name)
					w.record("Zusage gehalten",nm(focus)+" erhält deine Lieferung. Das Viertel erhält zwei Baustoffe.")
					w.note="Lieferung erfüllt   ·   +12 Vertrauen und +"+str(wage)+" Kupfer"
func draw(h,x,y):
	var r=folk[focus]
	var j=r.friend
	w.title(h,x,y,"Menschen in Aurecanto","Schicht und Wege folgen der Stadtzeit. Wer Hilfe braucht, kann andere Pläne machen.")
	for i in 6:
		var q=posmod(focus+i,17)
		var f=folk[q]
		var by=y+86+i*62
		h.btn(x,by,265,54,"","worldbook:people:show:"+str(q),1 if q==focus else 0)
		h.text(x+13,by+5,nm(q),17,h.ink if q==focus else h.white,h.bold,false,240)
		h.text(x+13,by+28,f.job+"   ·   "+title(q),14,h.ink if q==focus else h.sub,h.body,false,240)
	h.btn(x,y+460,66,42,"‹","worldbook:people:show:"+str(focus-1),3,24)
	h.text(x+132,y+471,"%d / 17"%(focus+1),16,h.sub,h.bold,true)
	h.btn(x+199,y+460,66,42,"›","worldbook:people:show:"+str(focus+1),3,24)
	var a=x+285
	h.box(a,y+86,685,419,h.panel,w.EDGE,12)
	a+=20
	h.text(a,y+100,nm(focus)+"   ·   "+str(age(focus))+" Jahre",24,h.white,h.serif,false,400)
	h.btn(a+447,y+99,196,38,"Zu "+r.name,"worldbook:people:visit",1,16)
	h.text(a,y+139,"%s  ·  Stufe %d   /   %s   /   Vertrauen %+d"%[r.job,r.level,Coins.short(r.cash),r.trust],15,h.gold,h.bold)
	for i in 3:
		var ox=a+i*218
		var amount=[r.food,r.energy,r.health][i]
		h.text(ox,y+174,["Sättigung","Kraft","Gesundheit"][i]+"   "+str(amount),15,h.sub,h.bold)
		h.bar(ox,y+198,201,7,amount/100.,[h.gold,h.cyan,h.green][i])
	h.text(a,y+219,"Jetzt   ·   "+headline(focus)+"     /     "+(r.reason if r.motive=="" else r.motive),16,h.white,h.bold,false,639)
	if focus in [4,8] and not g.life86.running():
		h.text(a,y+248,"Gemeinsamer Kahn   ·   %d / %d Kupfer   ·   %s"%[g.life86.d.capital,g.life86.COST,g.life86.status()],16,h.sub,h.body,false,630)
	else:
		h.text(a,y+248,"Spart für "+aim(focus)+"   ·   %d / %d"%( [r.hope,need(focus)] ),16,h.sub,h.body,false,630)
	var relation=REL[focus] if r.gen==0 and folk[j].gen==0 else "Verbunden"
	h.btn(a,y+283,310,37,relation+"  ·  "+folk[j].name+"  ·  "+str(r.bond)+" %","worldbook:people:friend",3,15)
	h.btn(a+322,y+283,310,37,"Familiengeschichte   ·   "+str(w.tree.rows[focus].phase)+" / 5","worldbook:tree:show",3,15)
	h.text(a,y+335,r.memory[0] if r.memory.size() else "„"+PEOPLE[focus][8]+"“",16,h.white,h.body,false,636)
	h.text(a,y+363,("Erbeten bis Tag "+str(r.due)+"   ·   "+("ein Heiltrank" if r.contract==1 else "zwei Erz")) if r.contract else ("Du kannst hier am Markt einen Auftrag annehmen." if is_here(focus) else "Beginne ein Gespräch in der Nähe, um direkt zu helfen."),15,h.cyan,h.bold,false,640)
	for i in 3:
		h.btn(a+i*216,y+397,208,42,["Essen   ·   3 Kupfer","Rat   ·   "+(DO[r.guided] if r.guided>=0 else "wählen"),"Liefern" if r.contract else "Hilfe zusagen"][i],"worldbook:people:"+["help","guide","errand"][i] if is_here(focus) else "",3,15)
	h.btn(a,y+451,311,40,"Tageslauf & Handel","life86:person",0,16)
	h.btn(a+322,y+451,310,40,"Paket abgeben" if g.life86.addressed(focus) else "Auen & Lenz","life86:deliver" if g.life86.addressed(focus) else "life86:post",0,16)
