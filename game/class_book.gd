extends RefCounted
## Each row defines a class, its active art, an affinity, its base element,
## and seven specialisations. Each branch has its own element and final gift.
const BOOK=[
 ["Krieger","Eisensturm","Zwei Rundhiebe treffen Feinde in 4,5 m. Der zweite Hieb ist stärker.",0,10,
  [["Berserker",7,0],["Schwertmeister",11,1],["Vulkanbrecher",1,2],["Runenkrieger",12,3],["Eiswache",0,4],["Gladiator",15,5],["Titan",10,6]]],
 ["Beschwörer","Wolfsrudel","Ruft zwei Geisterwölfe für 9 Sekunden. Ihre Bisse tragen dein Element.",2,14,
  [["Bestienrufer",5,0],["Elementarist",15,1],["Paktmagier",13,2],["Geisterrufer",14,3],["Golemmeister",10,4],["Feenfürst",2,5],["Dämonologe",1,6]]],
 ["Waldläufer","Fächerschuss","Drei Schüsse durchbohren Feinde auf 15 m. Aus der Nähe können alle treffen.",1,11,
  [["Scharfschütze",12,0],["Windschütze",11,1],["Flammenbogen",1,2],["Arkaner Schütze",14,3],["Pfadfinder",0,4],["Waldhüter",5,5],["Giftpfeiljäger",8,6]]],
 ["Paladin","Lichtbastion","Schützt 5 Sekunden, heilt 12 % Leben und trifft alle Gegner in 5 m.",3,9,
  [["Kreuzritter",1,0],["Sonnenwache",9,1],["Inquisitor",13,2],["Eidwahrer",14,3],["Schildritter",10,4],["Templer",2,5],["Blitzritter",3,6]]],
 ["Drachenritter","Drachenzorn","Feuert einen breiten Kegel auf 10 m ab und beschleunigt dich 3 Sekunden.",0,1,
  [["Rotdrache",1,0],["Sturmreiter",11,1],["Blitzklaue",3,2],["Sternendrache",14,3],["Frostwyrm",0,4],["Smaragdschuppe",5,5],["Blutdrache",7,6]]],
 ["Nekromant","Grabesgriff","Fesselt bis zu drei Gegner auf 13 m und entzieht jedem getroffenen Ziel Leben.",2,13,
  [["Totenfürst",13,0],["Seelensammler",6,1],["Seuchenbringer",8,2],["Lich",14,3],["Knochenwächter",10,4],["Blutweber",7,5],["Grabwandler",4,6]]],
 ["Heiler","Quellsegen","Heilt dich sofort um 24 % und erzeugt eine heilende Lichtwelle mit 6 m Radius.",3,2,
  [["Kampfpriester",15,0],["Wanderpriester",11,1],["Exorzist",9,2],["Orakel",14,3],["Seelsorger",12,4],["Lichtbischof",2,5],["Lebensweber",7,6]]],
 ["Schurke","Nachtklingen","Wirft bis zu fünf Messer auf verschiedene Ziele und verbirgt dich für 1,4 Sekunden.",1,4,
  [["Assassine",4,0],["Akrobat",11,1],["Giftmischer",8,2],["Trickmagier",6,3],["Duellant",10,4],["Phantom",14,5],["Schatzjäger",15,6]]],
 ["Speerkämpfer","Himmelsstoß","Durchbohrt Gegner auf 17 m und trifft im Kreis um den anvisierten Gegner erneut.",0,3,
  [["Lanzenmeister",10,0],["Windlanze",11,1],["Donnerlanze",3,2],["Astralkrieger",14,3],["Phalanx",0,4],["Lichtlanze",9,5],["Drachentöter",12,6]]],
 ["Alchemist","Kettenreaktion","Eine Phiole zerplatzt am Ziel, schwächt seine Abwehr und explodiert ein zweites Mal.",2,8,
  [["Bombardier",1,0],["Sprengmeister",15,1],["Toxikologe",8,2],["Transmutator",14,3],["Kristallzüchter",12,4],["Apotheker",2,5],["Blutdestillateur",7,6]]],
 ["Magier","Sternenfall","Nach einer Sekunde schlägt ein Stern im Zielgebiet ein. Er trifft alle Gegner in 5 m.",2,1,
  [["Feuermagier",1,0],["Zeitmagier",6,1],["Blitzmagier",3,2],["Erzmagier",14,3],["Eismagier",0,4],["Lichtmagier",9,5],["Hexenmeister",13,6]]],
 ["Mönch","Hundert Fäuste","Vier schnelle Treffer folgen dir im Umkreis von 3,8 m. Deine Rolle ist sofort bereit.",0,10,
  [["Faustmeister",10,0],["Windmönch",11,1],["Donnerfaust",3,2],["Meditierender",14,3],["Eisenkörper",12,4],["Pilger",2,5],["Asket",7,6]]],
 ["Barde","Sternenlied","Sechs Töne verfolgen Gegner im Umkreis von 15 m. Du regenerierst 4 Sekunden Mana.",3,14,
  [["Kriegssänger",1,0],["Klingentänzer",11,1],["Donnersänger",3,2],["Chronist",6,3],["Runensänger",12,4],["Troubadour",2,5],["Nachtpoet",4,6]]],
 ["Druide","Wurzelhain","Bindet Gegner im Zielgebiet, trifft dreimal im Umkreis von 5 m und heilt dich über Zeit.",3,5,
  [["Dornenhüter",5,0],["Sturmrufer",11,1],["Pilzseher",8,2],["Mondweiser",6,3],["Steinformer",10,4],["Quellhüter",2,5],["Wildrufer",7,6]]],
 ["Tierbändiger","Gemeinsame Jagd","Ruft einen Jagdwolf, markiert die Beute und wirft einen Bumerang auf 12 m.",1,5,
  [["Rudelführer",7,0],["Falkner",11,1],["Schlangenmeister",8,2],["Geistgefährte",14,3],["Bärenhüter",10,4],["Waldflüsterer",5,5],["Greifenreiter",3,6]]],
 ["Ninja","Schattensiegel","Wird kurz unsichtbar und legt drei zeitversetzte Siegel um das anvisierte Ziel.",1,4,
  [["Shinobi",4,0],["Windläufer",11,1],["Brandstifter",1,2],["Illusionist",6,3],["Nebelwächter",0,4],["Mondklinge",9,5],["Schattenjäger",13,6]]]
]
const SCHOOL=["Nahkampf","Jagd & List","Zauberei","Schutz & Heilung"]
const CHAIN=["+35 % Schaden der nächsten Klassenkunst.","Die nächste Klassenkunst klingt 35 % schneller ab.","Die nächste Klassenkunst kostet 8 Mana weniger.","Die nächste Klassenkunst heilt 10 % deiner LP."]
const CYCLE=["Waffensegen","Flügelschritt","Nachbeben","Ätherquell","Bollwerk","Morgentau","Jagdgefährte"]
const ENDING=["Die nächsten 3 Waffenhiebe richten 60 % mehr Schaden an.","5 s Hast. Die Rolle ist sofort wieder bereit.","Eine weitere Welle trifft das Zielgebiet.","12 Mana sofort und 4 s verstärkte Erholung.","4 s halber Schaden und 3 s Schaden zurückwerfen.","Heilt sofort 14 % deiner maximalen Lebenspunkte.","Ein zusätzlicher Geisterwolf kämpft 6 s mit dir."]
const CD=[7.,14.,8.,14.,10.,10.,15.,10.,8.,9.,12.,8.,12.,12.,13.,9.]
const MANA=[12,24,16,19,18,19,22,16,15,17,25,14,20,20,21,17]
# Stable gameplay identifiers. The first entry in every pair is the value shown.
const EFFECT={
 "blade":["Klingenstärke","+8 % Schaden mit normalen Waffenhieben."],
 "sorcery":["Zauberkraft","+8 % Schaden mit deiner frei gebauten Q-Kunst."],
 "art":["Entfesselung","+12 % Schaden mit beiden Klassenkünsten."],
 "ward":["Harte Schale","Du erleidest 6 % weniger Schaden."],
 "cost":["Einklang","Q und beide Klassenkünste kosten je 2 Mana weniger."],
 "potion":["Heilkräuter","Heiltränke stellen zusätzlich 10 % deiner LP wieder her."],
 "dash":["Federfuß","Die Ausweichrolle ist 0,2 s früher bereit."],
 "haste":["Taktgefühl","Deine Klassenkünste klingen 10 % schneller ab."],
 "echo":["Kurze Formel","Die Abklingzeit deiner Q-Kunst sinkt um 8 %."],
 "bite":["Wildes Herz","Bisse deiner Geisterwölfe richten 18 % mehr Schaden an."],
 "pace":["Flotte Schritte","Du läufst zu Fuß 4 % schneller."],
 "last":["Unbeugsam","Unter 35 % Leben erleidest du 14 % weniger Schaden."],
 "finish":["Vollstrecker","+14 % Schaden gegen Gegner unter 30 % Leben."],
 "fresh":["Überraschung","+14 % Schaden gegen Gegner über 80 % Leben."],
 "giant":["Riesentöter","+10 % Schaden gegen Bosse."],
 "focus":["Meditation","Du regenerierst 0,8 Mana mehr pro Sekunde."],
 "leech":["Bluternte","Ein besiegter Feind heilt dich um 4 % deiner LP."],
 "spark":["Seelenfunke","Ein besiegter Feind gibt dir 5 Mana zurück."],
 "critical":["Präzision","Jeder dritte Waffenhieb verursacht 25 Prozentpunkte mehr Schaden."],
 "near":["Nah am Feind","+9 % Schaden auf höchstens 4 m Entfernung."],
 "far":["Falkenauge","+13 % Schaden ab 7 m Entfernung."],
 "castheal":["Lebenspuls","Deine Q-Kunst heilt dich zusätzlich um 4 % Leben."],
 "rollmana":["Atemholen","Eine Ausweichrolle erstattet dir 3 Mana."],
 "chain":["Nachklang","Dein Zeitfenster für Klassenkombos wächst um 2 s."],
 "thirst":["Energiefluss","Ein erfolgreicher Waffenhieb stellt 2 weitere Mana her."],
 "tempo":["Schneller Hieb","Zwischen Waffenhieben vergehen 7 % weniger Zeit."],
 "armor":["Deckung","Gegen schwere Angriffe erleidest du 12 % weniger Schaden."],
 "heal":["Heilkunst","Direkte Heilung von Zaubern und Tränken steigt um 10 %."],
 "mark":["Jägerblick","+13 % Schaden gegen gebundene, gefrorene oder verlangsamte Ziele."],
 "conjure":["Seelenband","Eure Geisterwölfe bleiben 2 s länger."],
 "duo":["Zusammenspiel","Bei einer Klassenkombo verursacht die zweite Kunst 20 % mehr Schaden."],
 "counter":["Vergeltung","Nach einem Treffer gegen dich sinkt die Q-Abklingzeit um 0,45 s."]
}
# Tiers of the constellation. Every node needs ONE incoming connection.
const PARENTS=[[],[0],[0],[0],[1],[1,2],[2,3],[3],[4,5],[5,6],[5,6],[6,7],[8,9],[9,10],[10,11],[12,13,14]]
const ARCH=[
 ["blade","near","critical","armor","thirst","tempo","last","finish","ward","counter","dash","giant","art","duo"],
 ["far","fresh","dash","pace","critical","rollmana","mark","tempo","finish","spark","chain","thirst","art","duo"],
 ["sorcery","cost","focus","echo","far","castheal","spark","mark","haste","giant","fresh","chain","art","duo"],
 ["heal","ward","potion","focus","armor","counter","castheal","last","leech","echo","cost","chain","art","duo"]]
const TRACK=[
 ["blade","finish","giant","critical","tempo"],
 ["pace","dash","rollmana","haste","chain"],
 ["sorcery","fresh","mark","echo","art"],
 ["cost","focus","thirst","spark","duo"],
 ["ward","last","armor","counter","potion"],
 ["heal","castheal","leech","potion","focus"],
 ["conjure","bite","leech","giant","haste"]]
const ELEMENTS=[
 ["mark","ward"],["finish","art"],["heal","potion"],["fresh","echo"],["dash","critical"],["mark","pace"],["haste","chain"],["leech","last"],["spark","tempo"],["ward","counter"],["armor","near"],["rollmana","pace"],["fresh","giant"],["finish","far"],["echo","cost"],["near","thirst"]]
const PERSONAL=[
 ["blade","critical"],["conjure","bite"],["far","fresh"],["ward","counter"],["art","haste"],["leech","mark"],["heal","castheal"],["finish","dash"],["giant","near"],["potion","spark"],["sorcery","focus"],["tempo","rollmana"],["chain","duo"],["mark","heal"],["bite","conjure"],["dash","counter"]]
static func tree(c,j):
	var branch=BOOK[c][5][j]
	var values=[]
	var pools=[PERSONAL[c],TRACK[branch[2]],ELEMENTS[branch[1]],ARCH[BOOK[c][3]]]
	for v in pools:
		for key in v:
			if not values.has(key):values.append(key)
	# Always include some power for each half of a mixed build.
	var result=["root"]
	for k in [0,2,1,6,3,7,4,10,5,8,11,12,9,13]:result.append(values[k])
	result.append("master")
	return result
