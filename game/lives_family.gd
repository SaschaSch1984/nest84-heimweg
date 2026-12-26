extends RefCounted

## One living household per independent timeline. The youngest child inherits
## a name, occupation, property, history and the circumstances of the last choice.
const GIVEN=[
	["Fridolin","Jano","Kaspar","Veit","Ebbe","Mischa","Emmerich","Sune","Marten","Pepe","Ole","Finn","Niklas","Gregor","Hanno","Cai","Lovis","Silas","Rasmus","Nils","Luan","Farid","Emil","Ferdinand"],
	["Alma","Selma","Solea","Maren","Edda","Junia","Florine","Ada","Lotta","Kaja","Meerle","Roza","Käthe","Solveig","Mia","Dorle","Kim","Ayla","Ronja","Teja","Karina","Inga","Ari","Emilia"]]
const HOMES=[
	["Westufer",Vector2(-61,41),Vector2(-75,47)],
	["Südpfad",Vector2(12,65),Vector2(22,71)],
	["Apfelhof",Vector2(-48,358),Vector2(-53,366)],
	["Drachennest",Vector2(86,-374),Vector2(79,-369)],
	["Rosental",Vector2(-361,345),Vector2(-367,334)],
	["Leuchtturm",Vector2(402,89),Vector2(417,80)],
	["Königsruinen",Vector2(363,-250),Vector2(365,-260)],
	["Schmiededorf",Vector2(-346,141),Vector2(-343,125)],
	["Glockenkloster",Vector2(-319,-337),Vector2(-323,-348)],
	["Seenwacht",Vector2(301,320),Vector2(305,315)]]
const PROFS=[
	["Heilkunde","eine Krankenstube eröffnen","der letzte Verband","Das neue Heilhaus hat schon in der ersten Woche jedes Bett vergeben.","Heilhaus"],
	["Kartografie","eine Insel auf der Karte ergänzen","ein Kompass aus Bein","Die erste Karte des Tals hängt am Gildentor. Die Kinder zeichnen ihre Häuser ein.","Kartenstube"],
	["Schmiedehandwerk","eine Klinge aus Glas schmieden","ein kleiner Hammer","Die erste Klinge singt, als eine Haarsträhne auf die Schneide fällt.","Schmiede"],
	["Tierpflege","alte Zugtiere aufnehmen","eine Glocke aus Messing","Vor dem Stall streiten drei ehemalige Kutschpferde darum, wer Theo zuerst begrüßen darf.","Stallungen"],
	["Glaskunst","die Farben des Meeres in einer Flasche sammeln","eine Glaskugel","Ein Sonnenstrahl fällt durchs neue Fenster. Das ganze Dorf steht in einem Meer von Farben.","Glashütte"],
	["Gartenbau","den ersten Winterapfel züchten","ein Tütchen Kerne","Aus dem Schnee ragt ein Zweig mit genau zwei Äpfeln. Einer ist schon für dich reserviert.","Obsthain"],
	["Raummagie","eine Tasche für den Regen bauen","ein Knopf mit acht Löchern","Beim ersten Versuch regnet es im Haus. Beim zweiten wachsen die Blumen auf der Fensterbank.","Magierturm"],
	["Geleitschutz","die kleinste Karawane beschützen","ein zerschlissener Handschuh","Der erste Auftrag ist ein voller Erfolg. Eine ganze Kindergartengruppe steigt vom Wagen.","Wachhaus"]]
const GIFTS=["Zahlen im Kopf behalten","Geschichten erzählen","Tierspuren lesen","bei Sturm den Weg finden","kleine Dinge reparieren","auch im Dunkeln Farben spüren","Hände lesen","Geräusche nachahmen"]
const CHALLENGES=[
	["find","Verschwundene Kiste","Ein Hochwasser hat den halben Hof fortgespült. Hol die versiegelte Kiste vom Weg zurück.","Auf dem Deckel sind ein Name und eine winzige Pfote eingeritzt."],
	["magic","Stumme Rune","Die Schutzzone flackert. Erneuere die Rune am Weg mit deiner Kunst, indem du Q drückst.","Grünes Licht streicht über die Wiesen."],
	["hunt","Verlassener Karren","Wölfe schleichen um den Karren. Vertreibe beide und berge die Ladung.","Unter der Plane liegt ein zerknittertes Stück Papier mit einer Lieferadresse.","wolf",2],
	["hunt","Weg im Nebel","Die Nachbarskinder stecken hinter einer Gruppe Goblins fest. Hilf ihnen sicher nach Hause.","Ein kleiner Schuh fehlt. Theo findet ihn unter einer Kiefer.","goblin",3],
	["find","Brief im Gras","Ein Lehrvertrag ist auf dem Weg verloren gegangen. Theo hat eine Fährte.","Der Wind hat das Blatt unter eine Wurzel geweht. Die Tinte hat gehalten."],
	["magic","Erstes Licht","Nach einem Gewitter ist der Brunnen versiegt. Wirke dort mit Q eine Kunst.","Ein dünner Strahl trifft Theo direkt im Gesicht."],
	["magic","Der Frost im Stall","Seit der Nacht sind die Türen zugefroren. Löse den Winterzauber mit Q.","Das letzte Eis schmilzt. Ein Kalb steckt seine rosige Nase durch den Spalt."],
	["find","Vaters Blechdose","Die Familie hat ihre Ersparnisse unter einem Wegstein vergraben. Finde die Dose.","Im Moos glänzt Blech. Die Münzen sind in ein altes Kinderhemd gewickelt."],
	["hunt","Ein Pferd am Weg","Das letzte Postpferd scheut vor drei Wölfen. Verjage sie und suche danach die Posttasche.","Die Zustellerin steigt ab. Aus einer der Satteltaschen lugt die Schnauze eines ganz jungen Hundes.","wolf",3],
	["find","Der beste Platz","Heute übt jemand heimlich Lesen. Suche das ABC-Buch draußen am Weg.","Vorn auf der ersten Seite sind noch alle Buchstaben verkehrt herum. Dann steht da, zum ersten Mal ganz richtig, ein Name."],
	["magic","Das erste Versprechen","Zwei Gesellen haben eine Leuchtrune in einen Stein geritzt. Erwecke sie mit Q.","Zwei Namen glühen auf. Wer von ihnen sein Meisterstück zuerst abliefert, muss dem anderen einen Kuchen backen."],
	["hunt","Die gestohlene Fahne","Zwei Goblins haben die Fahne des Lehrbetriebs mitgenommen. Hol sie für das Fest zurück.","Am Rand der Fahne steht in winziger Schrift der Name des ersten Lehrlings der Stadt.","goblin",2]]
const OPENINGS=["Auf der Türschwelle liegt eine winzige Holzkrone.","Aus dem Fenster fliegt ein schief gefalteter Papierdrache.","Ein Eimer wackelt. Darunter steckt eine Handvoll Federn.","Ein kleiner Hut hängt ganz oben im Baum.","Eine Reihe nasser Fußabdrücke führt mitten durchs Haus.","Im Kräuterbeet steht ein winziger Thron für Theo."]
const FRAGMENTS=["an dem Abend im Schneesturm","an deinem ersten Schultag","als du das Scheunentor zuziehen wolltest","als wir die Bachforellen gezählt haben","im Sommer der roten Monde","am ersten warmen Morgen nach der Flut"]
const GUILDS=["die alte Werkstatt","eine Reisegruppe","die Gilde","eine Tauschbörse","ein abgelegener Hof","die Heilstube"]
const POV=["die gerade erst eingezogenen Nachbarn","die reisenden Handwerker","die Lehrlinge","die Kinder am Markttor","die Familien der Minenarbeiter","die Gaukler"]
const ROOT="Wester"
static func choose(rng,options):
	return options[rng.randi_range(0,options.size()-1)]
static func forename(rng,sex,except=[]):
	var options=GIVEN[sex].duplicate()
	for t in except:options.erase(t)
	return choose(rng,options)
static func birth(seed_value:int,prev,older):
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var p={}
	p.gen=prev.get("gen",0)+1
	p.dob=prev.get("dob",-34)+34
	p.sex=prev.get("child_sex",rng.randi_range(0,1))
	p.first=prev.get("child",forename(rng,p.sex))
	p.parents=prev.get("first","Juri")+" & "+prev.get("mate","Oda")
	p.mate=forename(rng,1-p.sex,[p.first])
	p.sibling=forename(rng,p.sex,[p.first,p.mate])
	p.child_sex=rng.randi_range(0,1)
	p.child=forename(rng,p.child_sex,[p.first,p.mate,p.sibling,prev.get("first","")])
	p.buddy=forename(rng,rng.randi_range(0,1),[p.first,p.mate,p.sibling,p.child])
	p.foe=forename(rng,rng.randi_range(0,1),[p.first,p.mate,p.sibling,p.child,p.buddy])
	p.trade=prev.get("legacy",rng.randi_range(0,PROFS.size()-1))
	p.calling=(p.trade+rng.randi_range(1,PROFS.size()-1))%PROFS.size()
	p.gift=choose(rng,GIFTS)
	p.trouble=rng.randi_range(0,CHALLENGES.size()-1)
	p.home=prev.get("home",0)
	if older.size()>0 and older[3]==1:p.home=(p.home+rng.randi_range(1,HOMES.size()-1))%HOMES.size()
	p.inherited=prev.get("gifted","ein Lederband")
	p.land=prev.get("land","das Häuschen am Fluss")
	p.owed=prev.get("owed",0)
	p.start_debt=p.owed
	p.start=choose(rng,OPENINGS)
	p.time=choose(rng,FRAGMENTS)
	p.place=choose(rng,GUILDS)
	p.help=choose(rng,POV)
	p.chance=rng.randi_range(0,1)
	p.moment=[p.gen%3,rng.randi_range(0,2),rng.randi_range(0,2),rng.randi_range(0,2)]
	p.town=HOMES[p.home][0]
	p.base=prev.get("next_bond",5)
	return p

static func trade_index(p,choices):
	return p.trade if choices.is_empty() or choices[0]==0 else p.calling
static func vocation(p,choices):
	return PROFS[trade_index(p,choices)]
static func estate(p,choices):
	var inherited=vocation(p,choices)
	var kept=choices[2]==0
	p.legacy=trade_index(p,choices)
	p.gifted=inherited[2] if choices[4]==0 else "eine Seite aus dem Familienbuch"
	p.land=inherited[4] if kept else "ein Platz im Gemeinschaftshaus"
	p.owed=clampi(p.owed+(-2 if kept else 1),0,3)
	p.next_bond=10+(5 if choices[1]==0 else 0)+(5 if choices[4]==1 else 0)
	return {"name":p.first,"male":p.sex==0,"born":p.dob,"gen":p.gen,"job":inherited[0],"child":p.child,"relation":p.mate,"home":p.town,"item":p.gifted,"gift":p.gift,"place":p.land,"sibling":p.sibling,"help":p.help if not kept else p.buddy,"foe":p.foe,"mem":p.time,"choice":choices.duplicate()}

static func book(p,choices):
	var trade=vocation(p,choices)
	var ch=CHALLENGES[p.trouble]
	var task=[ch[0],ch[1],HOMES[p.home][2],ch[2],ch[3]]
	if ch.size()>4:task.append_array(ch.slice(4))
	var born=p.first+" "+ROOT
	var memories=p.start+" „Ich kann "+p.gift+". Aber ich würde gern auch "+PROFS[p.calling][1]+".“ Auf dem Tisch liegt das Erbe der Familie. Was soll "+p.first+" lernen?"
	var shift="Die Familie hat alte Schulden. " if p.get("start_debt",p.owed) else "Die erste Rechnung ist bezahlt. "
	var request="„"+p.buddy+" hat mir geholfen, als "+p.foe+" mich ausgelacht hat. Nun soll ich mich entscheiden. Wem schicke ich meine erste Einladung?“"
	var memory=trade[3]+" {1|"+p.buddy+" ist früher gekommen als alle anderen.|"+p.foe+" hat sich für den Spott entschuldigt.} Was geschieht mit dem ersten Gewinn?"
	var baby="„Das ist "+p.child+".“ "+p.mate+" schiebt die Decke am winzigen Kopf zurecht. {2|Das eigene Haus ist fast fertig.|Heute kommen "+p.help+" zum Dank vorbei.} Wo soll das Kind aufwachsen?"
	var again="„Du warst "+p.time+" schon dabei. Jetzt bin ich so alt wie meine Eltern damals.“ "+p.child+" zeichnet eine Pfote ins Familienbuch. „Was nehmen wir mit, wenn wir {3|hier weiterbauen|aufbrechen}?“"
	# These encounters are picked once at birth so the transcript survives a reload.
	var moments=p.get("moment",[0,0,0,0])
	if moments[0]==1:
		memories=p.start+" „Ich darf den Beruf von früher lernen. Aber ich will "+PROFS[p.calling][1]+".“ "+p.first+" sieht nach deinen Händen. „Wie hast du damals entschieden?“"
	elif moments[0]==2:
		memories="„Das war schon vor mir da.“ "+p.first+" zeigt dir, was in der Truhe lag. Darin ist "+p.inherited+". „Ich kann "+p.gift+". Könnte ich damit auch "+PROFS[p.calling][1]+"?“"
	if moments[1]==1:
		request="„Die ganze Woche hat "+p.buddy+" mit mir bis abends geübt. Aber nebenan sitzt "+p.foe+" mit einem zerbrochenen Prüfstück. Wir haben seit dem Streit nicht gesprochen. Wen lade ich ein?“"
	elif moments[1]==2:
		request="„Einen Platz habe ich noch. "+p.buddy+" ist immer dabei. Diesmal hat "+p.foe+" den Tisch gedeckt und ist dann einfach wieder gegangen. Wegen damals, glaube ich.“"
	if moments[2]==1:
		baby=p.mate+" trägt einen Korb zur Tür herein. Ein winziger Fuß schiebt das Tuch weg. „Wir nennen das Kind "+p.child+".“ {2|Im neuen Haus riecht es nach Holz.|Vor dem Gemeinschaftshaus hängt schon eine Wäscheleine.} Wo bleibt ihr?"
	elif moments[2]==2:
		baby="„Sei ganz leise.“ "+p.mate+" summt mit geschlossenen Augen. Im Nebenzimmer weint "+p.child+". {2|Der erste Schrei im eigenen Haus.|Jemand von nebenan kommt mit Suppe.} Wo wird das Kind seine ersten Schritte machen?"
	if moments[3]==1:
		again="„Mein erstes Stück hast du noch, oder?“ "+p.first+" legt zwei Dinge auf den Tisch. „Eins für mich, eins für "+p.child+".“ {3|Draußen wird angebaut.|Die Koffer stehen im Flur.} Was soll das Kind mitnehmen?"
	elif moments[3]==2:
		again=p.child+" sitzt auf deiner Schulter. „Wenn ich groß bin, finde ich meine eigene Geschichte.“ {3|An der Tür hängt ein neues Namensschild.|Der Wagen ist bis auf eine Ecke voll.} Was gibst du dem Kind mit?"
	var end="„Als Kind wollte ich "+trade[1]+". Was ich behalten habe, ist der Moment, als Theo an meine Hand gestupst hat.“"
	if p.chance==1:end="„Nur noch einmal umdrehen.“ "+p.first+" führt dich zur Tür. Im Holz fällt dir ein vertrauter Strich auf. So groß war "+p.child+" gestern. Und so groß waren die Eltern damals."
	return {"name":born,"title":"Das Haus "+ROOT,"town":p.town,"point":HOMES[p.home][1],"female":p.sex==1,
		"intro":"Generation %d. "%p.gen+"Bei "+p.parents+" wächst "+p.first+" heran. In der Truhe liegt "+p.inherited+".","after":end,
		"scenes":[
			[9,"Der erste Wunsch",memories,[PROFS[p.trade][0],PROFS[p.calling][0]]],
			[17,"Die Gesellenzeit",shift+request,[p.buddy+" einladen",p.foe+" einladen"],task],
			[25,"Auf eigenen Füßen",memory,["Eigentum erwerben","Nachbarn helfen"]],
			[34,"Besuch in der Nacht",baby,["Hier am Ort","Auf Wanderschaft"]],
			[43,"Das nächste Blatt",again,["Das Werkzeug","Unsere Geschichte"]]
		]}

