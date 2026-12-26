extends RefCounted
var g
var s={}
var cur=0
var warning=""
var choice=0
var now=0.
const FIRST=["Emil","Fenn","Jorik","Nils","Ari","Finn","Ben","Jaro","Tim","Kay","Rami","Tom","Alois","Mio","Jan","Silas","Justus","Leon","Marik","Keno"]
const SECOND=["Winter","Rotfeder","Mühlbach","Kiesel","Dorn","Leinen","Schiefer","Sturm","Regen","Goldbach","Ehrlich","Falk"]
const GIRLS=["Runa","Lotta","Elise","Maja","Mara","Helene","Antje","Fina","Lotte","Ida","Sina","Pia"]
const YEARS=[1,2,5,8,12,17,25]
const TITLE=["Das Holzschwert","Eine erste Lektion","Vor der Gilde","Die erste Gruppe","Die Heimkehr","Die Wahl","Zwei Generationen"]
const JOBS=["Schwertmeister","Heiler","Händler","Nekromant","Beschwörer","Schmied"]
const OBJECT=["ein Holzschwert","eine zu große Heilerkappe","ein leeres Kassenbuch","eine Laterne aus Knochen","einen Tonvogel","einen kleinen Hammer"]
const LESSON=["„Beim letzten Mal habe ich das Schwert gezückt, bevor ich wusste, wen ich beschützen will. Jetzt weiß ich es.“","„Die erste Naht war schief. Der Patient lacht heute noch, wenn er mir die Narbe zeigt.“","„Ich habe gelernt, dass der letzte Laib Brot dem gehört, der ihn braucht.“","„Der Tote hat mich gebeten, seiner Tochter den Ring zurückzugeben. Ich habe ihn selbst hingebracht.“","„Keine Kette. Kein Käfig. Ich öffne das Fenster und am nächsten Morgen kommt der Vogel von selbst zurück.“","„Mein erstes Messer war stumpf. Die Wirtin hat damit trotzdem fünfundzwanzig Äpfel geschält.“"]
const COMPANY=["Die blauen Schilde","Morgenlicht","Sieben Münzen","Nachtgeleit","Die Wilden","Hammerflug"]
const HELP=["5 % mehr Schaden","Im Kampf alle 10 s Heilung","10 Kupfer pro Tag","Extra Seelensplitter im Kampf","Zusätzlicher Geisterwolf im Kampf","Ein Erz pro Tag"]
const TRAITS=["beharrlich","vorlaut","gutmütig","wissbegierig","eigensinnig","behutsam","ungeduldig","mutig"]
const TOKEN=["die geschnitzte Klinge","die weiße Mütze","das Kassenbuch","die Laterne","der Tonvogel","der Hammer"]
const CONFESS=["„Ich habe die Brücke allein gehalten. Ich hätte euch um Hilfe bitten sollen.“","„Ich bin dreimal zurückgelaufen. Beim vierten Mal haben mich die anderen getragen.“","„Für das Geld hätten wir einen Wagen kaufen können. Wir haben die Gefangenen freigekauft.“","„Ich konnte alle Toten hören. So viele Namen. Ich habe jeden aufgeschrieben.“","„Meine Gefährten haben die Kinder hinausgetragen. Das Küken war als Letztes draußen.“","„Das Gewölbe hat gehalten. Das war mein Stahl da oben. Und deine Technik.“"]
const LOCS=[Vector2(-21,94),Vector2(-31,11),Vector2(7,14),Vector2(51,-19),Vector2(-31,49),Vector2(-11,12),Vector2(9,8)]
func init_save():
	g.s.saga.merge({"pupils":{"all":{},"slot":0,"crew":-1,"families":0,"last":g.s.day}})
	s=g.s.saga.pupils
	cur=s.slot
	warning=""
	choice=0
func clear():now=0.
func person(i):
	if not i in s.all:
		s.all[i]={"n":0,"job":-1,"year":1,"due":0,"safe":false,"bond":0,"gift":-1,"trait":(i*7+1)%8,"honour":0,"branch":0,"heir":0}
	return s.all[i]
func who(i):return FIRST[i%20]+" "+SECOND[int(i/20)%12]+("  ·  Haus "+str(1+int(i/240)) if i>=240 else "")
func label(i):return GIRLS[i%12]+" "+SECOND[int(i/20)%12]
func loc(i):
	var r=person(i)
	var off=Vector2.UP.rotated(i*.79)*(i%5)*1.21
	return g.freepoint(LOCS[mini(6,r.n)]+off)
func populate():
	if g.room!="":return
	var r=person(cur)
	var model="lina1" if r.n>=6 else ("ally0" if r.n<2 else ["ally0","mira","jorin","oskar","ally1","smith"][maxi(0,r.job)])
	g.new_npc("pupil",loc(cur),model,label(cur) if r.n>=6 else who(cur))
	var ob=g.npcs.pupil.ob
	if r.n<2:ob.scale*=.68 if r.n==0 else .76
	if r.n==2:ob.scale*=.86
	if r.n==0 and not r.safe:
		g.battle.spawn("slime",g.freepoint(loc(cur)+Vector2(2.6,.8)),"pupil-"+str(cur))
func spawn():
	if person(cur).n>0:populate()
func kill(u):
	if s.is_empty():return
	if u.code.begins_with("pupil-"):
		var i=int(u.code.substr(6))
		person(i).safe=true
		g.toast(who(i)+" ist in Sicherheit. Rede mit ihm.")
	if benefit()==3:g.legion.offer(2)
func benefit():
	if s.is_empty() or s.crew<0:return -1
	return person(s.crew).job
func factor():
	return 1.05 if benefit()==0 else 1.
func dawn():
	if s.is_empty() or g.s.day<=s.last:return
	s.last=g.s.day
	if benefit()==2:g.s.coins+=10
	if benefit()==5:g.s.metal+=1
func tick(dt):
	now-=dt
	if now>0.:return
	now=1.
	if benefit() not in [1,4] or g.academy.trial() or g.battle.calm>=3.:return
	now=10.
	if benefit()==1:g.battle._heal(g.maxhp()*.08)
	elif g.battle.spirits.size()<8:g.battle._summon([1,0,0,1],7.)
func delayed():return g.clockwork.seconds_left("pupil"+str(cur))>0
func waiting(r):return r.n<7 and r.n>0 and r.year<YEARS[r.n] and (r.due>g.s.day or delayed())
func visit():
	var r=person(cur)
	if g.room!="":g.leave()
	populate()
	g.walk_to("pupil")
	g.save_game()
func speak(t,body,options):
	g.story.dialog(t,body,options,"Meister & Schüler   /   "+who(cur)+"    ·    Jahr "+str(person(cur).year))
func interact(k):
	if k!="pupil":return false
	var r=person(cur)
	var pupil=who(cur)
	if waiting(r):
		if delayed():
			speak("Bis zum Wiedersehen",g.clockwork.chapter_hint("pupil"+str(cur))+" Komm später zurück oder lies den Brief unter Abenteuer.",[["Weiterziehen","close"]])
		else:speak("Ein Brief aus Jahr "+str(YEARS[r.n]),"Das Siegel ist unversehrt. Die Geschichte ist bereit. In Aurecanto bleibt heute alles beim Alten.",[["Brief jetzt lesen","saga:pupil:later"],["Später","close"]])
		return true
	if r.n<7:
		r.year=YEARS[r.n]
		g.clockwork.close_chapter("pupil"+str(cur))
	var job=maxi(0,r.job)
	match r.n:
		0:
			if not r.safe:speak(pupil,"Ein Schleim versperrt den Rückweg. Der Junge hält "+OBJECT[cur%6]+" so fest umklammert, dass die Knöchel weiß werden.",[["Ihm helfen","close"]])
			else:speak(pupil,"„Du hast mich gerettet! Ich will das auch können.“ Er hebt "+OBJECT[cur%6]+". „Darf ich morgen wiederkommen? Ich würde sogar ganz früh aufstehen.“",[["Du darfst.","saga:pupil:step:0"],["Später","close"]])
		1:speak(pupil,"Dein Schüler wartet seit Sonnenaufgang. Er hat sechs kleine Kreise in den Sand gezeichnet. „Wenn ich selbst wählen dürfte … aber was würdest du mir beibringen?“",[["Eine Lehre wählen","saga:pupil:teach"],["Später","close"]])
		2:speak(pupil,LESSON[job]+" Heute erhält dein Schüler die erste Gildenkarte. Die Hand, die damals zitterte, führt die Feder ganz ruhig.",[["Bürgschaft übernehmen","saga:pupil:step:1"],["Selbst unterschreiben lassen","saga:pupil:step:0"]])
		3:speak(COMPANY[job],"Vier neue Gesichter an seinem Tisch. Dein Schüler hat eine eigene Gruppe gegründet. „Wir könnten die Straße für die Bauern sichern. Oder wir nehmen den großen Auftrag in Sternentief.“",[["Bauern schützen","saga:pupil:step:0"],["Sternentief","saga:pupil:step:1"]])
		4:speak(pupil,CONFESS[job]+(" Über seinem Bett hängt das Banner der Bauern." if r.branch==0 else " In seiner Faust steckt ein splitternder Sternenkristall.")+" Er braucht Hilfe.",[["Trank geben","saga:pupil:aid:1"],["Wache halten  ·  8 h","saga:pupil:aid:0"],["Später","close"]])
		5:speak("Die Wahl",("Heute wird "+pupil+" zum Gildenmeister gewählt. " if r.honour>0 else "Der Rat bietet deinem Schüler die Leitung der Gilde an. ")+"„Ich habe deinen alten Platz am Fenster frei gehalten. Was meinst du, soll ich bleiben?“",[["Die Gilde braucht dich","saga:pupil:step:1"],["Zieh wieder los","saga:pupil:step:0"]])
		6:speak(label(cur),"„Papa sagt, du hast ihn mal gerettet.“ Vor dir steht ein Mädchen. In ihren Händen liegt das erste Geschenk ihres Vaters. „Ich darf mir von dir etwas wünschen. Wirst du mein Lehrer?“",[["Willkommen!","saga:pupil:step:1"],["Ich zeige dir den Weg","saga:pupil:step:0"]])
		_:speak(label(cur),"„Mein Vater ist "+("Gildenmeister" if r.gift==1 else "wieder unterwegs")+". Aber "+TOKEN[cur%6]+" ist bei mir geblieben.“ Sie hält dir eine winzige Gildenkarte hin.",[["Familienbuch","saga:page:4"],["Bis bald","close"]])
	return true
func finish(v):
	var r=person(cur)
	if waiting(r) or r.n>=7 or r.year!=YEARS[r.n]:return
	match r.n:
		0:
			if not r.safe:return
		1:
			if v not in range(6):return
			r.job=v
		2:r.honour=v
		3:r.branch=v
		4:r.honour+=1
		5:
			r.gift=v
			s.crew=cur
		6:
			r.heir=1+v
			s.families+=1
			g.s.coins+=90+10*r.bond
			g.s.lp+=2
		_:return
	r.bond+=1+int(v==1)
	r.n+=1
	g.s.saga.years=maxi(g.s.saga.years,r.year-1)
	if g.s.rank==0:g.s.saga.rank_years=maxi(g.s.saga.rank_years,r.year-1)
	if r.n<7:
		r.due=g.s.day+365*(YEARS[r.n]-r.year)
		g.clockwork.start_chapter("pupil"+str(cur),YEARS[r.n]-r.year)
	g.show_screen("")
	populate()
	choice=0
	g.saga.open(4)
	g.saga.note="Dein Schüler schreibt dir. "+g.clockwork.chapter_hint("pupil"+str(cur)) if r.n<7 else "Zwei Generationen verbunden   ·   Kupfer und zwei Lernpunkte erhalten."
	g.snd("level")
func act(id):
	var cmd=id.get_slice(":",2)
	var i=int(id.get_slice(":",3))
	var r=person(cur)
	match cmd:
		"visit":visit()
		"later":
			if delayed():
				g.saga.note=g.clockwork.chapter_hint("pupil"+str(cur))
				return
			if waiting(r):
				g.clockwork.close_chapter("pupil"+str(cur))
				r.due=g.s.day
				r.year=YEARS[r.n]
				if g.room=="" and "pupil" in g.npcs and g.a.distance_to(g.npcs.pupil.p)<3.15:interact("pupil")
				else:visit()
		"teach":
			if r.n!=1 or waiting(r):return
			choice=1
			g.saga.open(4)
		"step","aid","job":
			if r.n>=7 or waiting(r) or r.year!=YEARS[r.n]:return
			if cmd!=("aid" if r.n==4 else "job" if r.n==1 else "step"):return
			if g.room!="" or not "pupil" in g.npcs or g.a.distance_to(g.npcs.pupil.p)>3.15:return
			if r.n==4:
				if i==1:
					if g.s.pots==0:
						speak("Die Flasche ist leer","Kein Trank im Gepäck. Du kannst bei ihm bleiben und die Nacht übernehmen.",[["Wache halten  ·  8 h","saga:pupil:aid:0"],["Später","close"]])
						return
					g.s.pots-=1
				else:g.clockwork.rest(8.)
			if not waiting(r):finish(i)
		"select":
			cur=clampi(cur+i,0,s.families)
			s.slot=cur
			choice=0
			populate()
		"help":
			if r.n>=6:
				s.crew=cur
				g.saga.note=who(cur)+" unterstützt dich.   "+HELP[r.job]
func draw(h,x,y):
	var r=person(cur)
	h.text(x,y,"Meister & Schüler",29,h.white,h.serif)
	h.text(x+354,y+12,"Haus %d   /   %d abgeschlossene Wege"%[cur+1,s.families],15,h.sub,h.bold,false,359)
	h.btn(x+737,y,50,43,"‹","saga:pupil:select:-1" if cur>0 else "",0,18)
	h.btn(x+796,y,50,43,"›","saga:pupil:select:1" if cur<s.families else "",0,18)
	if choice==1 and r.n==1 and g.room=="" and "pupil" in g.npcs and g.a.distance_to(g.npcs.pupil.p)<3.15:
		h.text(x,y+72,"Was soll "+who(cur)+" von dir lernen?",23,h.gold,h.serif)
		for j in 6:
			var xx=x+(j%2)*432
			var yy=y+129+int(j/2)*126
			h.box(xx,yy,418,112,h.panel,h.edge,10)
			h.btn(xx+12,yy+11,393,43,JOBS[j],"saga:pupil:job:"+str(j),3,18)
			h.para(xx+19,yy+64,HELP[j],384,15,h.sub,19)
		return
	h.box(x,y+70,845,138,h.panel,h.edge,11)
	h.text(x+21,y+87,who(cur),25,h.white,h.serif,false,400)
	h.text(x+21,y+134,TRAITS[r.trait].capitalize()+"   ·   "+ ("Ohne Lehre" if r.job<0 else JOBS[r.job])+"   ·   Vertrauen "+str(r.bond),16,h.sub,h.bold,false,472)
	h.text(x+21,y+169,("Tochter   ·   "+label(cur)) if r.n>=6 else "Erste Begegnung am Südweg",15,h.gold,h.body)
	if r.n>=6:h.btn(x+544,y+113,277,49,"Aktiver Beistand" if cur==s.crew else "Beistand wählen","saga:pupil:help",1 if cur==s.crew else 0,16)
	for i in 7:
		var xx=x+54+121*i
		if i<6:h.line(xx,y+259,122,h.gold if i<r.n else h.edge)
		h.gem(xx,y+259,13,h.gold if i<=r.n else h.muted)
		h.text(xx,y+284,"Jahr "+str(YEARS[i]),15,h.gold if i<=r.n else h.sub,h.bold,true)
	h.text(x+3,y+340,TITLE[r.n] if r.n<7 else "Ein neues Haus",25,h.white,h.serif)
	var line=["Rette den Jungen vor dem Schleim und rede danach mit ihm.","Wähle eine von sechs Lehren. Sie bestimmt, welchen Weg dein Schüler einschlägt.","Begleite ihn bei seinem ersten Besuch in der Gilde.","Entscheide über die erste Expedition seiner neuen Gruppe.","Er ist schwer verletzt. Bring einen Trank mit oder bleibe acht Stunden bei ihm.","Hilf ihm bei der Entscheidung über das Gildenamt.","Triff seine Tochter und höre dir ihren Wunsch an.","Über den Pfeil oben kannst du das nächste Haus öffnen. Die sieben Stationen wiederholen sich mit einer neuen Familie und deiner Wahl der Lehre."][r.n]
	if waiting(r):
		if delayed():line="Ein Brief ist unterwegs. "+g.clockwork.chapter_hint("pupil"+str(cur))+" Erkunde das Tal oder kümmere dich um eine andere Geschichte."
		else:line+=" Der Brief ist da. Jahrestag an Tag %d."%r.due
	h.para(x+3,y+387,line,833,17,h.sub,24)
	if waiting(r) and delayed():h.btn(x,y+473,403,51,"Zurück ins Tal","close",3,17)
	else:h.btn(x,y+473,403,51,"Brief aus Jahr "+str(YEARS[r.n])+" lesen" if waiting(r) else "Zur Familie" if r.n==7 else "Zum Treffpunkt","saga:pupil:later" if waiting(r) else "saga:pupil:visit",1,17)
	if r.n==7:h.btn(x+419,y+473,421,51,"Nächstes Haus","saga:pupil:select:1",3,16)
	else:h.text(x+436,y+489,"Unterstützung ab Jahr 17   ·   Rang frei wählbar",15,h.gold,h.bold,false,385)
