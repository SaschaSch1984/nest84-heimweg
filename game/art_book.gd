extends RefCounted
## Compact catalogue. A verb combines a combat pattern, the branch element,
## a secondary property and its discipline's rule. No name or id is random.
const Registry=preload("res://art_names.gd")
const D=preload("res://class_book.gd")
const FORMS={
 "s":["Schwung","Schneidet im Halbkreis."],
 "r":["Ring","Trifft rund um dich."],
 "d":["Vorstoß","Stürme vor. Trifft entlang des Weges."],
 "e":["Vollstreckung","Ein Hieb trifft geschwächte Ziele stärker."],
 "t":["Stoß","Kurzer Stoß. Bricht normale Angriffe ab."],
 "l":["Strahl","Durchstößt eine ganze Reihe."],
 "f":["Fächer","Drei Schüsse durchbohren den Fächer."],
 "b":["Explosion","Sprengt den Bereich um dein Ziel."],
 "o":["Kugel","Feuert ein explodierendes Geschoss."],
 "m":["Meteorit","Nach einer Sekunde schlägt ein Komet ein."],
 "c":["Kette","Springt auf bis zu vier Gegner über."],
 "x":["Dreierfolge","Drei gezielte Hiebe in kurzer Folge."],
 "u":["Aufprall","Stoß vor dir. Wirft nahe Ziele zurück."],
 "g":["Sog","Zieht nahe Gegner in den Zielkreis."],
 "w":["Welle","Eine Welle trifft auf dem Weg nach vorn."],
 "p":["Zielschuss","Präziser Schuss auf den nächsten Feind."],
 "j":["Sprung","Spurt zum Ziel mit Wucht beim Landen."],
 "a":["Salve","Drei Pfeilsalven regnen ins Zielgebiet."],
 "v":["Tanz","Drei mitwandernde Rundhiebe."],
 "h":["Heilung","Heilung und ein Lichtstoß um dich."],
 "y":["Ansporn","Stärkt deinen nächsten Hieb und trifft ringsum."],
 "q":["Schutz","Halbiert kurz Schaden und pulst um dich."],
 "k":["Parade","Wirft Schaden zurück und pariert mit Wucht."],
 "n":["Mine","Nahfalle am Ziel. Zündet spätestens nach 5 s."],
 "z":["Gefängnis","Sperrt Feinde im Zielkreis fest."],
 "i":["Suchschüsse","Drei Geschosse suchen nacheinander Ziele."],
 "L":["Blitz","Ein vertikaler Blitz schlägt zweimal ein."],
 "E":["Echo","Ein Schlag und ein Echo von deiner Position."],
 "G":["Hammer","Schwerer Einschlag vor dir mit Druckwelle."],
 "A":["Jagd","Ruft kurz einen Jagdwolf und zeichnet Beute."],
 "D":["Rückzug","Weiche zurück. Am Start detoniert ein Siegel."],
 "R":["Bumerang","Durchschlägt den Hin- und Rückweg."],
 "B":["Opfer","Opfere bis zu 5 % LP für einen starken Ausbruch."],
 "T":["Raumsprung","Versetzt dich nach vorn. Beide Orte pulsieren."],
 "M":["Serie","Fünf Schläge, der letzte ist stärker."],
 "S":["Beben","Zwei Stoßwellen im weiten Umkreis."],
 "C":["Eruption","Eine Eruption wandert vom Kern zum Rand."],
 "Y":["Sternenregen","Fünf Einschläge rund um das Ziel."],
 "P":["Falle","Eine Falle fesselt Gegner und schlägt zu."],
 "F":["Atem","Zwei Atemstöße treffen in einem Kegel."],
 "W":["Wirbel","Ein Wirbel zieht Gegner viermal heran."],
 "V":["Kreuz","Zwei sich kreuzende Strahlen am Ziel."],
 "H":["Heilkreis","Ein Kreis heilt dich und trifft Gegner darin."],
 "I":["Spitzen","Vier Spitzen wachsen nach vorn aus dem Boden."],
 "N":["Umlauf","Kreisende Klingen feuern viermal auf Gegner."],
 "O":["Wächter","Stellt am Ziel einen schießenden Wächter auf."],
 "X":["Streuladung","Ein Treffer zerfällt in vier Splitterladungen."],
 "J":["Wall","Eine pulsierende Wand quer zum Ziel."],
 "U":["Entzug","Ein Strahl trifft dreimal und heilt bei Kontakt."],
 "Z":["Stillstand","Hält Gegner im Feld an. Bosse nur kurz."]}
const BONUS={
 "W":"Stärkt Waffenhiebe.","A":"Gibt Hast.","Q":"Verkürzt die Wartezeit von Q.","S":"Gibt kurz Schutz.",
 "L":"Heilt dich.","M":"Gibt Mana zurück.","R":"Wirft Schaden zurück.","D":"Erneuert deine Rolle.",
 "H":"Macht kurz unsichtbar.","G":"Gibt kurz doppelte Beute in Kupfer.","U":"Stärker gegen frische Ziele.",
 "F":"Stärker unter 45 % Ziel-LP.","K":"Bricht die Abwehr.","V":"Vergiftet.","C":"Blendet.",
 "P":"Setzt Ziele in Brand.","B":"Fesselt.","I":"Friert ein.","O":"Verlangsamt.",
 "X":"Splitter treffen Nachbarn.","J":"Stärker gegen Bosse.","Y":"Zieht Ziele heran.",
 "Z":"Hemmt Angriffe.","N":"Stößt zurück."}
const WHEN={
 "A":"Nach Waffentreffern", "B":"Bei Bossen", "C":"Im Kampf", "D":"Nach Rollen", "F":"Ab 6 m Feindabstand",
 "H":"Unter 65 % LP", "K":"Nach Siegen", "M":"Unter 55 % Mana", "N":"Bei Gegnern in 4 m",
 "U":"Bei Angriffswarnung","V":"Nach erlittenen Treffern","W":"Bei Zielen unter 45 % LP"}
const SCHOOL=[
 "Stärker unter 50 % LP.","","Stärker ab 7 m.","Gibt kurz Schutz.","Verlängert Hast.","","Heilt auch dich.",
 "Stärker gegen volle LP.","Stärker bei drohendem Angriff.","Längere Effekte.","Stärker mit vollem Mana.",
 "Beschleunigt Hiebe.","Gibt auch Mana.","Stärker gegen gebundene Ziele.","Stärker mit Begleitern.","Verkürzt die Rollpause."]
const SPECIAL={
 1066:["Rücklauf","Deine Beschwörungen folgen ihrer Spur rückwärts. Eine aktive Gewitterleine wandert mit ihnen."],
 1080:["Gewitterleine","Verknüpft zwei beschworene Gefährten für 7 s mit einem elektrischen Band. Gegner auf der Linie erleiden Schaden."]}
const MANA=[10,12,13,16,19,21,0,0,0,0,13,16,27,30,36]
const CD=[3.,4.,5.,6.,8.,9.,8.,9.,10.,11.,10.,13.,17.,21.,27.]
const POTENCY=[.96,1.,1.10,1.19,1.29,1.38,.26,.30,.34,.38,.84,1.,1.72,2.,2.55]
const ALT={"P":1,"C":9,"B":5,"V":8,"K":12,"I":0,"Z":10,"O":6,"N":11,"X":15,"Y":6,"H":4,"L":2,"Q":14}
const AMPLIFY={"P":"Schürt die Flammen.","C":"Verlängert Blendung.","B":"Bindet länger.","V":"Doppelte Giftdosis.","K":"Vertieft Risse.","I":"Frost hält länger.","Z":"Verlängert den Schock.","O":"Verzögert länger.","N":"Stößt weiter zurück.","X":"Mehr Splitter."}
static func make(c,j):
	var out=[]
	var element=D.BOOK[c][5][j][1]
	for k in 15:
		var record=Registry.DATA[c][j][k]
		var code=record.get_slice(" ",0)
		var title=record.substr(code.length()+1)
		var trigger=code[0] if code.length()==3 else ""
		var form=code[-2]
		var boon=code[-1]
		var id=c*105+j*15+k
		var text=FORMS[form][1]+" "+(AMPLIFY.get(boon,BONUS[boon]) if ALT.get(boon,-1)==element else BONUS[boon])
		if trigger!="":text=WHEN[trigger]+" · "+text
		if text.length()+SCHOOL[c].length()<143:text+=" "+SCHOOL[c]
		var tag=FORMS[form][0]
		if id in SPECIAL:
			text=SPECIAL[id][1]
			tag=SPECIAL[id][0]
		out.append({"name":title,"desc":text,"tag":tag,"element":element,"mp":MANA[k],"cd":CD[k],"id":id,
			"form":form,"boon":boon,"trigger":trigger,"potency":POTENCY[k],"class_id":c,"slot":k,"path":j})
	return out
