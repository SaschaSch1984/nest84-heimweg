extends RefCounted
## Each row contains age, chapter name, dialogue, replies and an optional errand.
## {N|a|b} reads the answer given in chapter N. Page text in the album
## is regenerated from the original decisions even after several time skips.
const BOOKS=[
	{
		"name":"Emil","title":"Der kleine Schmied","town":"Schmiededorf","point":Vector2(-339,137),"female":false,
		"intro":"Zwischen den Schlägen auf den Amboss ist ein dünnes Klopfen zu hören. Theo kratzt an einer brennenden Tür.",
		"after":"In der Esse glüht ein neues Feuer. Emil zählt die Schläge seiner Tochter mit. Erst beim vierten merkt er, dass sie ihm seinen Takt gestohlen hat.",
		"scenes":[
			[8,"Drei Schläge","Emil fällt dir rußverschmiert in die Arme. „Mein Papa hat immer gesagt, wenn ich mich mal einsperre, soll ich dreimal klopfen.“ Mit der Faust klopft er gegen deinen Brustkorb. Einmal. Zweimal. Beim dritten Mal weint er.",["Dreimal antworten","Theo zu ihm setzen"],
				["magic","Glühendes Türschloss",Vector2(-348,136),"Ein Balken blockiert die Hintertür der Schmiede. Wirke dort mit Q eine Kunst, um das Schloss zu sprengen.","Aus dem Rauch hörst du ein Kind husten. Die Hintertür ist offen."]],
			[13,"Die Lederschürze","Unter der viel zu langen Schürze baumeln zwei nackte Füße. {0|„Drei Schläge. Ich wusste, du bist es.“|„Der Dackel lässt sich morgens noch immer vor meiner Tür kraulen.“} Emil darf eine Lehre beginnen. Zwei Werkstätten wollen ihn.",["Zur Waffenschmiedin","Zum Werkzeugmacher"]],
			[17,"Sterneneisen","{1|„Ich kann schon ein Schwert härten. Aber der Rücken bricht mir noch.“|„Fünfzig Zangen habe ich geschmiedet. Die einundfünfzigste gehört endlich mir.“} Emil hält den Brocken so vorsichtig, als trüge er ein Ei. „Für wen soll mein erstes echtes Stück sein?“",["Für dich selbst","Für einen Lehrling"],
				["find","Ader im Westhang",Vector2(-369,166),"Emil braucht das seltene Metall aus einem alten Stollen. Löse am Westhang einen Brocken für ihn.","Im Gestein ziehen sich Lichtpunkte zu einer schmalen Ader zusammen. Theo schnuppert und niest."]],
			[23,"Über der Tür","Sein Name steht schief. „Den Buchstaben da hat {2|mein Hammer erwischt|unser Lehrling geschlagen}. Ich lass das so.“ Ein Schlüssel ist übrig. Wem soll Emil nach Feierabend die Werkstatt öffnen?",["Den Kindern aus dem Ort","Den alten Gesellen"]],
			[31,"Das erste Meisterstück","Emil zieht das Tuch weg. {1|Eine Sternenklinge, gerade und still wie der erste Frost.|Eine breite Sternenklinge. In den Griff hat er seine erste Schmiedezange graviert.} „Acht Jahre lang hab ich dir bei jedem Besuch auf die Hände geschaut. Passt er?“",["Den Griff erproben"]],
			[47,"Vier Schläge","„Meine Tochter Jette. Sie will von dir lernen.“ Vor dir steht ein Mädchen mit zwei nackten Füßen in einer viel zu langen Schürze. {3|Hinter ihr drängen sich die Kinder.|Die alten Gesellen nicken dir zu.} Womit beginnt der Unterricht?",["Mit dem Funken","Mit Geduld"],
				["magic","Jettes Übungsblock",Vector2(-340,143),"Zeig Jette am Übungsblock einen Zauber mit Q. Sie soll sehen, wie man Energie bündelt.","Ein Funke hüpft auf den kalten Amboss. Jette zieht den Handschuh über die Finger."]],
			[72,"Für dich","„Schau.“ Jette arbeitet {5|mit winzigen, hellen Funken|langsam, jeden Schlag ganz für sich}. Emil überreicht dir seinen ersten Schmiedehammer. Im Griff steht „Für den Menschen, der mir damals eine Zukunft geschenkt hat.“ Dreimal klopft er dir gegen die Brust.",["Dreimal antworten"]]
		]
	},
	{
		"name":"Funkel","title":"Das verlassene Drachenei","town":"Drachennest","point":Vector2(94,-373),"female":false,
		"intro":"Durch den Riss in der Schale fällt ein Streifen Sonnenlicht. Drinnen bewegt sich etwas im Takt von Theos Atmung.",
		"after":"Der erste kleine Drache wagt sich an Theos Schwanz heran. Vier andere schauen zu. Theo wedelt so vorsichtig wie noch nie.",
		"scenes":[
			[0,"Unter dem Schnee","Ein Ei, kalt und schwer, mit einem Riss so lang wie dein Zeigefinger. Die Forscherin breitet ein Tuch aus. Ein Händler bietet hundert Kupfer. Unter der Schale regt sich ein Flügel.",["Selbst ausbrüten","Zur Forscherin","Verkaufen · +100 Cu","Schale aufbrechen"]],
			[2,"Der erste Sprung","{0|Zwei Winter hat Funkel in deiner Manteltasche geschlafen. Heute hat er sie endgültig durchgebissen.|Aus dem Institut kam ein Brief mit kleinen Brandlöchern. „Er will zu seinem Finder.“|Der Händler hat das Tier an einen Zirkus gegeben. Heute Nacht hat Funkel sich freigebissen.|Die Eierschale zerbrach in deiner Hand. Ein viel zu kleines Junges überlebte bei der Forscherin.} Das Tier springt. Für zwei Herzschläge fliegt es.",["Beim Landen helfen","Selbst landen lassen"]],
			[7,"Über den Wolken","Aus dem Tal kommt ein heller Schrei. {1|Funkel wartet mit ausgestreckter Klaue, bis du sie berührst.|Funkel landet zielsicher auf einem Felsen, kaum größer als seine Pfote.} Auf dem Weg liegen eiserne Fallen. Ein Siegel der Jäger hängt daran.",["Fallen einschmelzen","Jäger zur Rede stellen"],
				["hunt","Eisernes Netz",Vector2(70,-357),"Goblins haben ein eisernes Netz über den Flugweg gespannt. Vertreibe die drei Jäger und löse es am Felsen.","Du ziehst die letzte Schlinge vom Fels. Regenbogenfarbene Schuppen liegen darunter.","goblin"]],
			[26,"Ein Nest zu zweit","Der kleine Drache kommt mit einer Gefährtin zurück. Sie legt {2|eine Kralle aus geschmolzenem Eisen|einen Friedensbrief mit dem Siegel der Jäger} vor dir ab. In der Höhle glimmen drei Eier. Wer darf erfahren, wo sie liegen?",["Das Geheimnis hüten","Die Kinder im Tal"]],
			[58,"Der Gast im Tal","Drei ausgewachsene Drachen neigen die Köpfe. {3|Außer dir kennt noch immer kein Mensch diesen Pfad.|Aus den Kindern sind die Hüter des Tals geworden. Sie warten auf dich.} Ein Junges stolpert in Theos Richtung. Es hat dieselbe krumme Flügelspitze wie sein Großvater.",["Die Klaue reichen"]]
		]
	},
	{
		"name":"Runa","title":"Die Bettlerin am Brunnen","town":"Aurecanto","point":Vector2(-5,7),"female":true,
		"intro":"Runa lässt eine Münze über ihre Finger tanzen. Als sie herunterfällt, rollt sie durch ihre zu großen Schuhe hindurch.",
		"after":"Runa hat zwei Plätze am Tisch freigehalten. Auf einem steht dein Name. Auf dem anderen ein Napf.",
		"scenes":[
			[9,"Zwei Hälften","Runa bricht das Brötchen in zwei Teile. Die größere Hälfte steckt sie in die Manteltasche. „Für Ben. Er hat mich gestern auch suchen lassen.“ Neben ihr stehen zwei Paar Schuhe. Wie soll sie sich morgen ihr Brot verdienen?",["Mit mir zum Markt","Auf den Dächern lauschen"],
				["find","Warme Brötchen",Vector2(-12,1),"Runa hat heute noch nichts gegessen. Hol die übrigen Brötchen von der Bank vor der Taverne.","Ein Leinenbeutel liegt im Warmen. Die Wirtin hat für Ben ein zweites Brötchen dazugelegt."]],
			[14,"Das zweite Paar Schuhe","{0|Runa liest Preise vom Brett, bevor der Händler sie nennen kann.|Runa hört bei geschlossenen Fensterläden, wer in der Gasse Schulden hat.} „Ben trägt meine alten Schuhe. Schon wieder zu klein. Morgen gehe ich zum ersten Mal allein los.“",["Die Rechnung prüfen","Den Fluchtweg zeigen"]],
			[21,"Die erste Lieferung","{0|Beim ersten eigenen Handel hat sie zehn Säcke Mehl gekauft.|Im Versteck ihrer Bande liegen zehn Säcke Mehl mit dem Siegel eines Wucherers.} {1|Die Zahlen im Buch gehen auf.|Der Weg über die Dächer ist frei.} Eine Bäckerei steht vor dem Aus. Ben fragt, wem das Mehl gehört.",["Der Bäckerei schenken","Am Markt verkaufen"]],
			[36,"Der Schlüsselbund","Runa leitet {0|eine Handelsgesellschaft mit vierundzwanzig Wagen|die Diebesgilde der Unterstadt}. {2|Die Bäckerfamilie stiftet jeden Morgen Brot für ihr Waisenhaus.|Mit dem Gewinn hat sie ein altes Gasthaus gekauft. Jetzt soll dort ein Waisenhaus entstehen.} Die Bewohner warten auf eine Hausordnung.",["Jedes Kind hat ein Bett","Jedes Kind hat eine Stimme"],
				["find","Messingschlüssel",Vector2(9,8),"Der Schlüssel für das neue Haus liegt beim Tischler. Theo hat das Messing schon erschnuppert.","Am Ring baumeln zwei kleine Schuhe aus Messing."]],
			[61,"Was bleibt","Ein Kind teilt sein Brot und steckt die größere Hälfte ein. Runa sagt leise „Das mache ich immer noch.“ {3|Oben steht ein Bett für jeden, der spät kommt.|Auf der Tafel neben der Tür stehen die Beschlüsse des Kinderrats.} Ben hat einen Stuhl an den Brunnen gestellt.",["Mit beiden frühstücken"]]
		]
	},
	{
		"name":"Jarek","title":"Der verschonte Bandit","town":"Königsruinen","point":Vector2(371,-247),"female":false,
		"intro":"Der Mann im Graben lässt das Messer fallen. Seine Hand zittert. An seinem Ärmel ist ein Kinderhandschuh festgenäht.",
		"after":"Jarek hat den kleinen Handschuh in einer Vitrine aufgehängt. Sein Sohn trägt inzwischen die Rüstung seines Vaters.",
		"scenes":[
			[22,"Auf den Knien","Der Anführer liegt verwundet im Gras. „Meinem Jungen habe ich erzählt, ich wäre ein Ritter.“ Rufe nach der Stadtwache werden laut. Jarek schiebt dir das Messer mit dem Griff voran hin.",["Frei gehen lassen","Strafe abarbeiten lassen"],
				["hunt","Straßenräuber",Vector2(352,-230),"Jareks Bande hat einen Wagen überfallen. Vertreibe die drei Goblins am Hang und befreie den Weg.","Die letzten Angreifer fliehen. Im Graben liegt ihr Anführer.","goblin"]],
			[25,"Das schwere Hemd","{0|„Du hast mich laufen lassen. Ich bin bis zur nächsten Kaserne gelaufen.“|„Drei Winter lang habe ich Steine für diese Brücke geschleppt. Jetzt will mich die Wache als Rekruten.“} Zwischen den Ringen seines Kettenhemdes steckt derselbe kleine Handschuh.",["Den Eid mitsprechen","Für seinen Jungen schreiben"]],
			[37,"Der Unbekannte","Ein gepanzerter Ritter fängt den letzten Pfeil mit dem Schild ab. Er nimmt den Helm ab. „Damals hast du mir eine zweite Chance gegeben. Heute konnte ich endlich etwas davon zurückgeben.“ {1|Er spricht euren Eid noch einmal.|Deinen Brief trägt er in der Brusttasche.}",["Den Schild berühren","Ihn in den Arm nehmen"],
				["hunt","Hinterhalt",Vector2(385,-269),"Am Königsweg schnappt eine Falle zu. Zwei Knochenwachen rücken gegen dich vor. Halte durch und sieh nach der Spur.","Ein Schild schlägt in den Boden. Ein Ritter winkt dich hinter die Deckung.","skeleton",2]],
			[58,"Ein Ritter wie du","„Papa, den kenn ich.“ Der junge Hauptmann blinzelt dich an. {2|Auf seinem Schild ist noch der Abdruck deiner Hand.|„So hat er nie jemanden umarmt.“} Jarek will seinen Helm weitergeben. Sein Sohn hat längst einen eigenen.",["Den Helm annehmen"]]
		]
	},
	{
		"name":"Niko","title":"Die blaue Naht","town":"Rosental","point":Vector2(-354,348),"female":false,
		"intro":"An einem Fenster im Rosental hängt der schiefste Lederrucksack der Welt. Daneben ein Schild mit nur einem Wort. „Erstling.“",
		"after":"Mila führt das Auftragsbuch weiter. Unter der Zeile für den Rucksack steht jetzt „Wiedergekommen.“",
		"scenes":[
			[21,"Ein erster Auftrag","Niko zieht den letzten Stich fest. „Einen Unterschied zum Meister habe ich noch. Ich brauche doppelt so lange.“ Er reicht dir einen Lederrucksack. „Ich darf meine erste Naht signieren. Was soll ich hineinsticken?“",["Drei blaue Kreuze","Eine Dackelpfote"],
				["cost","Lederrucksack",12,"Niko nimmt zwölf Kupfer für das Leder. Du kannst im Gegenzug selbst den Riemen vom Gerber abholen.","Leder und Garn liegen bereit.",Vector2(-374,356)]],
			[30,"Der Fleck","„{0|Drei blaue Kreuze|Die kleine Pfote}. Natürlich erkenne ich die noch.“ Niko zieht eine stumpfe Nadel aus der Schürze. Theo hat damals einen Abdruck auf dem Leder hinterlassen. „Den könnte ich kaschieren.“",["Den Fleck behalten","Ein Blatt darüber nähen"]],
			[45,"Das Auftragsbuch","Ein kleines Mädchen lugt unter dem Tisch hervor. „Mila. Meine Enkelin. Sie will wissen, was aus den Dingen geworden ist, die ich vor Jahren genäht habe.“ {1|Mila drückt die Nase gegen Theos alten Pfotenabdruck.|Mila zählt jede Ader des gestickten Blattes.}",["Vom See erzählen","Vom Sternentief erzählen"]],
			[61,"Vierzig Jahre später","„{0|Die drei blauen Kreuze|Die Dackelpfote} hat mein Großvater selbst gestickt.“ Mila öffnet sein Tagebuch. „Er hat so oft davon erzählt. Ich dachte, den gäbe es längst nicht mehr.“ Aus {2|blauem Seidengarn|glänzendem Spinnsilber} will sie eine Tasche ohne Boden nähen.",["Den Rucksack veredeln"],
				["magic","Blaue Schneiderkreide",Vector2(-363,349),"Mila hat einen Raumkreis gezeichnet. Wecke die Fäden darin mit Q. Dein erster Rucksack bleibt als Andenken erhalten.","Die Kreide zerfällt zu Licht. Darunter liegt ein Faden, länger als der ganze Tisch."]]
		]
	},
	{
		"name":"Ilvi","title":"Ein Licht für die Heimkehr","town":"Leuchtturm","point":Vector2(406,85),"female":true,
		"intro":"Ein Brief ist im Glas einer Laterne eingeklemmt. Das Mädchen am Wasser kennt die Schrift ihres Vaters schon von Weitem.",
		"after":"Der Turm antwortet auf dreimaliges Blinken. Unten im Fenster brennt ein zweites, viel kleineres Licht.",
		"scenes":[
			[12,"Auf dem Fenstersims","„Mein Vater will von draußen sehen, ob ich noch wach bin.“ Ilvi streicht die Knicke aus einem Brief. Als die kleine Laterne angeht, blinkt es vom Wasser zurück. „Er fragt bestimmt, ob ich wieder auf dem Sims sitze.“",["Dreimal blinken","Lange leuchten lassen"],
				["magic","Kaputte Laterne",Vector2(398,85),"Der Sturm hat das Glas der Laterne zerschlagen. Entzünde das Licht mit Q, bevor die Boote zurückkehren.","Ein warmer Kreis fällt aufs Wasser."]],
			[19,"Die erste Wache","„Der Hafenmeister hat sich den Fuß gebrochen. Heute Nacht habe ich den Schlüssel.“ Das Feuer im Turm flackert {0|in drei kurzen Stößen|lange und ruhig}. Zwei Schiffe melden Seenot. Eines ist winzig. Vom anderen kommt kein Signal mehr.",["Das kleine Boot zuerst","Zum stummen Schiff"]],
			[27,"Die Namen an der Wand","{1|Der Junge aus dem kleinen Boot war der Einzige, der den sicheren Weg zum großen Schiff kannte.|Auf dem großen Schiff gab es noch ein Ruderboot. Damit konnten wir auch die beiden Fischer holen.} Ilvi hat ein Brett mit so vielen Namen gebracht, dass es nicht durch die Tür passt.",["Eine Bank daraus bauen","In die Stufen schnitzen"]],
			[52,"Die letzte Nachtschicht","{2|Ihr sitzt auf der Bank und lest die Namen zwischen euren Knien.|Mit jedem Schritt in die Höhe liest du einen geretteten Namen.} Ilvi übergibt den Schlüssel an ihren Nachfolger. Vom Wasser blinken drei kleine Laternen und eine ganz große.",["Zurückblinken"],
				["find","Geschliffene Linse",Vector2(419,110),"Ilvi hat eine neue Linse bestellt. Nimm sie am Karren der Glaserin in Empfang.","Ein Strahl trifft die Glasfläche. Plötzlich hast du einen Regenbogen auf der Hand."]]
		]
	},
	{
		"name":"Enno","title":"Der hundertste Sommer","town":"Apfelhof","point":Vector2(-40,359),"female":false,
		"intro":"Ein Junge hält einen Apfelkern in jeder Faust. Ein Obstgarten passt gerade noch in zwei kleine Hände.",
		"after":"Der Baum ist hohl genug für zwei Kinder und einen Dackel. Drei Hände und eine Pfote haben ihre Spuren im Lehm hinterlassen.",
		"scenes":[
			[10,"Der kleinste Garten","„Der eine Kern kommt aus Mamas rotem Apfel. Den anderen hat Theo aus dem Kuchen gefischt.“ Enno hat ein einziges Loch gegraben. Seine Mutter hat ihm erklärt, wie groß so ein Baum werden kann.",["Den roten pflanzen","Theos Kern nehmen"]],
			[17,"Die erste Blüte","Es ist genau eine Blüte. Enno hat ein Seil um den Stamm gespannt. „Wenn jetzt jemand dagegenkommt, haben wir wieder ein Jahr gewartet.“ {0|Die Blütenblätter sind rosarot.|Theo stellt sich auf die Hinterbeine und riecht an seinem Werk.}",["Ein eigenes Schild malen","Theo Wache halten lassen"],
				["find","Wasser vom Quellhang",Vector2(-55,345),"Die Blüte lässt den Kopf hängen. Hol Wasser aus dem Schmelzbach am Hang.","Gletscherwasser tropft durch die Finger. Eine Schöpfkelle passt noch in den Krug."]],
			[38,"Der erste Raub","{1|Unter dem verwitterten Schild|An Theos altem Wachposten} sitzt ein Mädchen mit fünf Äpfeln im Rock. „Die sind für die Leute auf dem Weg nach Süden.“ Enno streicht den Preis von der Tafel. „Was schreibe ich jetzt hin?“",["Nimm dir einen","Pflanz einen nach"]],
			[75,"Die lange Leiter","{2|Der Weg zum Hof ist zur Raststelle geworden.|Ein Band aus Bäumen reicht fast bis an die Straße.} „Kannst du noch mal auf die Leiter? Früher musste ich die besten Äpfel für dich holen.“ Enno hält mit beiden Händen den Holm fest.",["Den obersten pflücken"]],
			[110,"Hundert Jahre danach","„Du hast dich kaum verändert.“ Ennos Urenkelin nimmt einen alten Abdruck aus Lehm heraus. „Der ist hundert Jahre alt.“ Als Theo seine Pfote hineinsetzt, passt sie bis auf das kleinste Zehennägelchen. {0|Ein roter Apfel fällt ins Gras.|Es riecht nach warmem Apfelkuchen.}",["Einen neuen Kern setzen"]]
		]
	},
	{
		"name":"Ria","title":"Die dreizehnte Stunde","town":"Seenwacht","point":Vector2(305,325),"female":true,
		"intro":"Rias Uhr hat dreizehn Ziffern. Wo der letzte Zeiger sein sollte, steckt eine winzige Feder.",
		"after":"Ria hat die Feder hinter Glas gelegt. Wenn du vorbeikommst, tickt sie im Takt deiner Schritte.",
		"scenes":[
			[16,"Ein Zahn zu viel","„Zähl mal.“ Der Sekundenzeiger schiebt sich über zwölf und bleibt bei dreizehn hängen. „Meine Mutter hat das so gebaut. Sie hat immer behauptet, am Abend fehle ihr eine Stunde.“ Was soll Ria mit dem letzten Zahn machen?",["Die Uhr so lassen","Den Zahn herausnehmen"]],
			[24,"Im Schilf","{0|„Wenn sie dreizehn schlägt, steht für einen Moment die Welt still.“|„Der Zahn tickt jetzt von allein.“} In der kleinen Kammer unter dem Zifferblatt hat Ria eine Feder entdeckt. Um Mitternacht schreibt sie einen Satz an den Rand eines alten Einkaufszettels.",["Die Feder lesen lassen","Selbst antworten"],
				["find","Zettel im Schilf",Vector2(288,330),"Der Wind hat Rias Zettel in den Schilfgürtel getragen. Such nach dem Blatt mit der Tintenfleckspur.","Die Tinte ist noch nass. Unten rechts ist der Umriss einer Hand zu sehen."]],
			[32,"Eine Stunde geschenkt","„{1|Die Einkaufsliste ist ein Stundenplan. Jeden Abend genau sechzig Minuten für mich.|Ich habe Mutter geschrieben, wie es mir geht. Am nächsten Tag stand ein Häkchen daneben.}“ Ria möchte die geschenkte Zeit weitergeben. Vor der Tür warten eine müde Heilerin und ein erschöpfter Vater.",["Der Heilerin schenken","Dem Vater schenken"]],
			[46,"Die neue Werkstatt","{2|Die Heilerin hat die Stunde zum Schlafen genutzt. Jetzt passt sie nachts auf die Kinder der anderen auf.|In seiner Stunde hat der Vater gelernt, Geschichten zu erzählen. Heute liest er in der Krankenstube.} Ria will das Geheimnis mit dir teilen. „Versuch mal, den Raum zwischen zwei Ticks zu greifen.“",["Die Hand schließen"],
				["magic","Der Zwischenraum",Vector2(297,325),"Halte den Raumkreis mit einer Kunst stabil. Drücke Q an der kleinen Uhr.","Das Ticken dehnt sich. Zwischen zwei Schlägen findest du eine Falte im Raum."]]
		]
	},
	{
		"name":"Piet","title":"Die Glocke im Schnee","town":"Glockenkloster","point":Vector2(-311,-336),"female":false,
		"intro":"Seit der Lawine hängt die Glocke schief. Piet kann den Klang nicht hören. Er legt die Hand an den Balken.",
		"after":"Jeden ersten Schneetag steigt Piet zum Turm hinauf. Du legst die Hand neben seine. Auf der anderen Seite legt Theo die Pfote dazu.",
		"scenes":[
			[7,"Durch die Handfläche","Piet hält deine Finger fest an den Balken. Mit dem Fuß stampft er auf. Die Vibration zieht dir bis in den Ellenbogen. Seine Schwester übersetzt. „Er fragt, ob du das auch spürst.“",["Einen Rhythmus klopfen","Seinen Takt nachmachen"]],
			[18,"Auf dünnem Eis","Piet legt den Kopf schief. {0|Deinen ersten Rhythmus|Den Takt aus seiner Kindheit} gibt er heute an die Bergführer weiter. Im Schnee sitzt ein zweites Zittern. „Da ist jemand unter dem Eis“, gebärdet seine Schwester.",["Mit ihm graben","Einen Tunnel schmelzen"],
				["hunt","Verschütteter Pfad",Vector2(-291,-342),"Zwei Schatten haben sich am vereisten Weg eingenistet. Bezwinge sie und prüfe die Spur im Schnee.","Zweimal klopft es von unten. Piet zeigt auf die dünnste Stelle.","wraith",2]],
			[29,"Der erste Versuch","{1|Das Kind aus der Schneehöhle hat noch den kleinen Spaten von damals.|Das Mädchen trägt die geschmolzene Glasscherbe als Anhänger.} Heute hilft sie Piet, die Glocke mit dem Fußboden der Schlafsäle zu verbinden. Welches Signal soll eine Lawine ankündigen?",["Drei lange Schläge","Zwei kurze, ein langer"]],
			[55,"Der ruhige Morgen","Auf dem Dorfplatz zählen sie durch. Alle sind da. An diesem Morgen haben {2|drei lange Schläge|zwei kurze und ein langer Schlag} das ganze Tal geweckt. Piet sucht in der Menge nach dir. Seine Hände fragen „Hast du es gespürt?“",["In seinem Takt antworten"]]
		]
	},
	{
		"name":"Maris","title":"Ein Fenster nach Westen","town":"Aurecanto","point":Vector2(10,12),"female":true,
		"intro":"Die erwachsene Kartografin Maris sucht jemanden, der ihr hilft, einen weißen Fleck auf der Karte zu schließen. Ihr könnt Freunde bleiben oder eine Familie gründen.",
		"after":"In der Küche schiebt Maris wortlos eine zweite Tasse über den Tisch. Auf der Fensterbank liegt ein alter Kompass mit einem Sprung im Glas.",
		"scenes":[
			[26,"Ein Loch in der Karte","„Ich habe jede Brücke in diesem Tal gezeichnet. Nur diese eine Stelle ist noch leer.“ Maris legt eine Seite auf den Tisch. „Hier streiten sich zwei Händler, wo die Sonne untergeht. Komm mit. Ich kenne einen Hügel.“",["Einen Ausflug zu zweit","Mit der ganzen Gilde"]],
			[29,"Der lange Heimweg","{0|Sie lehnt den Kopf kurz an deine Schulter.|Vom Lachen in der Schänke klingt dir der Kopf.} „Ich möchte dir etwas sagen, bevor du wieder für ein paar Jahre verschwindest. Ich habe mich in dich verliebt. Wollen wir es miteinander versuchen?“",["Ja, ich auch","Freunde bleiben"],
				["find","Kaputter Kompass",Vector2(-20,11),"Maris hat auf dem Heimweg ihren Kompass verloren. Theo hat eine Fährte nahe der Gilde.","Eine Nadel dreht sich hinter dem gesprungenen Glas. Sie zeigt auf den Marktplatz."]],
			[32,"Eine freie Wand","{1|„Ich hätte gern ein Fenster nach Westen. Und dich zum Frühstück. Jeden Tag.“ Maris legt zwei Ringe auf das raue Holz. „Willst du mich heiraten?“|„Die Gilde gibt mir die alte Werkstatt für eine Kartenschule. Hättest du Lust, die Schule mit mir zu führen? Beste Freunde und Geschäftspartner, das schaffen doch andere auch.“}",["Sehr gern","So bleiben, wie wir sind"]],
			[35,"Ein freier Stuhl","{1|Maris und du habt lange darüber gesprochen. „Im Waisenhaus lebt ein Kind, das ganze Städte auf eine Kastanie zeichnen kann. Wollen wir Alin bei uns aufnehmen?“|Maris hat ein Kind mit einer viel zu großen Mappe mitgebracht. „Alin sucht jemanden, der beim Lernen hilft. Möchtest du eine Patenschaft übernehmen?“} Theo rückt schon mal zur Seite.",["Alin aufnehmen","Die Ausbildung stiften"]],
			[50,"Der Aufbruch","{3|Alin hat euch einen Platz in der ersten eigenen Ausstellung reserviert.|Die erste große Karte von Alin trägt deinen Namen in der Legende.} Ein Weg führt von Haus zu Haus, dann über den Rand des Blattes. „Wie weit geht der noch?“, fragt Maris.",["Bis zu uns nach Hause","So weit Alin möchte"]],
			[67,"Die andere Seite","„Sieh mal, das war die Rückseite.“ Maris dreht das alte Blatt um. {4|Alle Wege führen zu eurem Tisch am Westfenster.|Der Weg läuft um die Welt und endet an diesem Fenster.} Ganz unten, in winzigen Buchstaben, hat Alin „Theo war hier“ geschrieben.",["Eine Pfote daneben setzen"]]
		]
	}
]

