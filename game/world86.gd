extends RefCounted

var g
const PLACES={
	"westkai":[Vector2(-80,7),"Westkai"],
	"ostmarkt":[Vector2(80,7),"Seidenmarkt"],
	"nordtor":[Vector2(0,-68),"Nordtor"],
	"garten":[Vector2(-57,52),"Gärtnerhof"],
	"carillon":[Vector2(-760,-674),"Eisglocken"],
	"veil":[Vector2(18,-844),"Schleierwarte"],
	"lens":[Vector2(747,-719),"Sternenlinse"],
	"wind":[Vector2(828,-147),"Windpass"],
	"salt":[Vector2(788,676),"Salzhafen"],
	"honey":[Vector2(56,840),"Honigwiesen"],
	"amber":[Vector2(-729,734),"Bernsteinwald"],
	"kiln":[Vector2(-821,148),"Feuertiegel"],
}

## Each guild hires two independent couriers. The player can find the
## stranded shipments before visiting town. Contracts never gate a region.
const DISTRICTS={
	"westkai":["salt","kiln"],
	"ostmarkt":["wind","amber"],
	"nordtor":["carillon","veil"],
	"garten":["honey","lens"],
}
const JOBS={
	"salt":["westkai","Salz für die Kähne","Die Fischer haben den Fang verdorben. Am Salzhafen liegt noch eine Probe vom weißen See. Die Flößer am Westkai warten darauf.","Der erste Hering für den Winter kommt ins Fass. Die Flößer übernehmen den nächsten Transport."],
	"kiln":["westkai","Der letzte Haken","An einem Kran ist ein Lasthaken gerissen. Die Gießer legen dir einen Nachguss in den kalten Sand. Er muss zum Westkai.","Der Kran hebt die erste Fuhre. Selbst die Lehrlinge dürfen am Schwungrad stehen."],
	"wind":["ostmarkt","Der Faden im Wind","Am Segelrad flattert ein Faden, dünn und reißfest. Die Weber am Seidenmarkt suchen genau dieses Garn für ihr größtes Festtuch.","Das Festtuch übersteht seinen ersten Sturm. Im Saum findest du die Initialen aller vier Weberinnen."],
	"amber":["ostmarkt","Gold im Saum","Zwischen den Wurzeln der Eiche liegt ein honigfarbener Stein. Im Inneren steckt die verlorene Nadel einer Schneiderin vom Seidenmarkt.","Mit einer warmen Klinge befreit die Schneiderin ihre Nadel. Aus dem Harz schnitzt sie einen Knopf."],
	"carillon":["nordtor","Die fünfte Glocke","Eine Glocke blieb in der Lawinennacht stumm. Ihr gesprungener Klöppel soll am Nordtor als Warnung über der Straße hängen.","Die Wache schlägt dreimal gegen den Klöppel. Aus den Bergen antwortet eine fünfte Stimme."],
	"veil":["nordtor","Ein Streifen Morgenrot","Im Schleier steckt ein Stück Karte. Darauf ist der Pass bei Nebel eingezeichnet. Nur die Wache am Nordtor kann die blasse Schrift lesen.","Ein Wachmann legt die Karte ans Feuer. Im Rauch erscheint die sichere Spur über den Pass."],
	"honey":["garten","Der stille Stock","Die Bienen umschwärmen einen alten Korb. Ein Ableger der letzten Königin könnte im Gärtnerhof wieder die Apfelblüten bestäuben.","Noch am selben Abend fliegen die ersten Sammlerinnen die Reihe der Apfelbäume ab."],
	"lens":["garten","Die Nachtblüher","Unter der Linse keimen silberne Samen bei Sternenlicht. Bring eine Kapsel zum Gärtnerhof. Dort kennen sie die richtige Erde.","Eine helle Blüte öffnet sich im Schatten der Apfelbäume. Die Gärtnerin tauft sie auf deinen Namen."],
}
var d={}
var selected=""

func init_save():
	var raw=g.s.get("couriers",{})
	d={"cargo":[],"signed":{},"weekly":{}}
	if raw is Dictionary:
		for id in JOBS:
			if raw.get("signed") is Dictionary and raw.signed.get(id) in ["pay","trade"]:
				d.signed[id]=raw.signed[id]
				if d.signed[id]=="trade":
					var due=raw.weekly.get(id) if raw.get("weekly") is Dictionary else null
					d.weekly[id]=due if due is int and due>0 else g.s.day+7
			elif raw.get("cargo") is Array and id in raw.cargo:
				d.cargo.append(id)
	g.s.couriers=d
	selected=""

func after_build():
	if g.room=="":_banners()

func _banners():
	for id in g.landscape.works.trophies:
		g.landscape.works.trophies[id].visible=id in d.signed

func clear():
	selected=""

func spawn():
	if g.room!="":return
	for id in PLACES:
		g.new_npc(id,PLACES[id][0],"",PLACES[id][1])

func _title(id):
	return PLACES[id][1]

func _tag():
	return "Die acht Handelswege    /    %d von 8 Wappen    /    %d Sendungen dabei"%[d.signed.size(),d.cargo.size()]

func _near(id):
	return g.room=="" and id in g.npcs and id in PLACES and g.a.distance_to(g.npcs[id].p)<3.15

func interact(k):
	if not _near(k):return false
	selected=k
	if k not in g.s.ways:
		g.s.ways.append(k)
		g.worldbook.record(_title(k),"Wegstein entdeckt und als Reiseziel freigeschaltet.")
		g.toast("Neuer Wegstein   ·   "+_title(k))
		g.snd("loot")
	if k in DISTRICTS:_district(k)
	else:_post(k)
	return true

func _district(k):
	var options=[]
	var open=[]
	var count=0
	for id in DISTRICTS[k]:
		if id in d.signed:
			count+=1
		elif id in d.cargo:
			open.append(JOBS[id][1])
			options.push_front(["Abgabe · "+_title(id),"world86:offer:"+id])
		else:
			options.append([_title(id),"world86:hint:"+id])
	var line="Für jeden aufgelebten Handelsweg hissen wir ein Wappen am Platz. Hol die Sendung am Ziel ab und bring sie zurück. Dann wählst du zwischen Kupfer und Lieferungen für die Stadt."
	if not open.is_empty():
		line="Du hast Post für dieses Viertel dabei. " + " · ".join(open) + ". Wähle eine Sendung zur Abgabe aus."
	elif count==2:
		line="Beide Wappen wehen über dem Platz. Von hier aus fahren wieder Wagen nach %s und %s."%[_title(DISTRICTS[k][0]),_title(DISTRICTS[k][1])]
		if d.signed.size()==8:line+=" Alle acht Handelswege sind wieder offen."
	options.append(["Reisen","world86:travel:"+k])
	options.append(["Gehen","close"])
	g.story.dialog(_title(k)+"   ·   "+str(count)+" / 2",line,options,_tag())

func _post(k):
	var job=JOBS[k]
	var dest=job[0]
	var line=job[2]
	var options=[]
	if k in d.signed:
		line=job[3]
		if k in d.weekly:line+=" Nächste Lieferung an Tag %d."%d.weekly[k]
	elif k in d.cargo:
		line="Du hast die Sendung bei dir. Ziel in Aurecanto ist der Platz am "+_title(dest)+"."
		options.append(["Zum Ziel laufen","walk:"+dest])
	else:
		options.append(["Mitnehmen","world86:take:"+k])
	options.append(["Reisen","world86:travel:"+k])
	options.append(["Gehen","close"])
	g.story.dialog(job[1],line,options,_tag())

func _offer(id):
	g.story.dialog(JOBS[id][1],"Nimm einmalig 80 Kupfer oder schließe einen Liefervertrag ab. Damit erhält der Stadtrat alle sieben Tage zwei Baumaterialien bis zum Lagerlimit. Beide Wege geben 75 Erfahrung und ein Wappen.",[["80 Kupfer","world86:pay:"+id],["Liefervertrag","world86:trade:"+id],["Zurück","world86:back:"+selected]],_tag())

func _complete(id,mode):
	d.cargo.erase(id)
	d.signed[id]=mode
	if mode=="trade":d.weekly[id]=g.s.day+7
	var all_done=d.signed.size()==JOBS.size()
	g.gain(75,80 if mode=="pay" else 0,2 if all_done else 0)
	g.snd("level" if all_done else "loot")
	_banners()
	var line=JOBS[id][3]
	if all_done:line+=" Alle acht Handelswege sind offen. Du erhältst zwei zusätzliche Lernpunkte."
	g.worldbook.record(JOBS[id][1],line)
	g.story.dialog(_title(selected)+"    /    Wappen gehisst",line,[["Zum Platz","world86:back:"+selected],["Weiter","close"]],_tag())

func act(command):
	if not _near(selected):return
	var mode=command.get_slice(":",0)
	var id=command.get_slice(":",1)
	if id==selected:
		if mode=="travel":
			g.routes86.open(id)
		elif mode=="back":
			interact(id)
		elif mode=="take" and id in JOBS and id not in d.signed and id not in d.cargo:
			d.cargo.append(id)
			var dest=JOBS[id][0]
			g.track=dest
			g.worldbook.record(JOBS[id][1],"Sendung von "+_title(id)+" nach Aurecanto zum Wegstein „"+_title(dest)+"“ bringen.")
			g.snd("loot")
			_post(id)
		return
	if selected not in DISTRICTS or id not in DISTRICTS[selected] or id in d.signed:return
	if mode=="hint":
		g.story.dialog(JOBS[id][1],JOBS[id][2],[["Hinlaufen","walk:"+id],["Zurück","world86:back:"+selected]],_tag())
	elif id in d.cargo:
		if mode=="offer":_offer(id)
		elif mode in ["pay","trade"]:_complete(id,mode)

func tick(_dt):
	# A skipped decade costs the same as a skipped week. Unused deliveries
	# expire once the existing stockpile has reached its cap.
	for id in d.weekly:
		var due=d.weekly[id]
		if due<=g.s.day:
			var shipments=1+floori((g.s.day-due)/7.)
			d.weekly[id]=due+shipments*7
			g.city.gift(2*shipments,"Handelsweg "+_title(id))
