# Heimweg · Westkai und Osttor

**[Downloadable desktop alpha: 0.8.10 (Windows/Linux x64)](https://github.com/SaschaSch1984/nest84-heimweg/releases/tag/v0.8.10) · Main source preview: 0.8.16**　/　Offline single-player 3D RPG　/　Godot 4.8

**Desktop-Alpha zum Download: 0.8.10 · Entwicklungsvorschau aus dem Quellcode: 0.8.16**

[Spielen](#spielen) · [Desktop-Releases](https://github.com/SaschaSch1984/nest84-heimweg/releases) · [Anleitung](ANLEITUNG.txt) · [English](docs/EN.md)

![Die Heimkehr im Hafen von Aurecanto](integration/hafen/Bilder/panorama.png)

## Development update / Entwicklungsbericht · 2 January 2027

**English**

The new year started with the foundations of a shared party and progression system, while the world and its assets continue to take shape.

- **Party and save tests.** In a private Godot test, a four-member party completed a shared movement sequence. A fresh process loaded all four positions without displacement and preserved 186 checked save fields and six regional bindings. This is a local test, not yet intercontinental party travel.
- **RPG progression.** Sixteen initial class profiles, free attribute allocation and separate attribute and learning-point balances have been prepared and tested offline. Repeatable dungeon reward rules are being developed to allow renewed rewards after a genuine dungeon refresh without rewarding a reload twice.
- **World-building.** Modular buildings, equipment and regional props are being prepared separately. Our [Sculta modeling comparison](https://youtu.be/-8pslS6gZ6E) shows 60 new prop designs, not integrated gameplay.
- **Next steps.** The actual land-to-ship transition and intercontinental journeys still need verification. The new RPG rules still need integration and gameplay balancing; Windows graphics and performance acceptance also remain open.

**Deutsch**

Zum Jahresstart arbeiten wir am gemeinsamen Gruppen- und Fortschrittssystem, während die Welt und ihre Modelle weiter Gestalt annehmen.

- **Gruppe und Spielstände.** Eine Vierergruppe hat in einem privaten Godot-Test gemeinsam einen Bewegungsablauf absolviert. Ein neuer Prozess lud alle vier Positionen ohne Abweichung und erhielt 186 geprüfte Speicherfelder sowie sechs Regionalbindungen. Das ist ein lokaler Test, noch keine Kontinentüberfahrt.
- **RPG-Fortschritt.** 16 einmalige Startklassenprofile, freie Attributverteilung und getrennte Attribut- und Lernpunktekonten sind privat vorbereitet und offline geprüft. Wiederholbare Dungeonbelohnungen sollen nach einem echten Dungeonwechsel erneut verfügbar sein, ohne durch Neuladen doppelt vergeben zu werden.
- **Weltbau.** Modulare Gebäude, Ausrüstung und regionale Requisiten entstehen separat. Unser [Sculta-Modellvergleich](https://youtu.be/-8pslS6gZ6E) zeigt 60 neue Requisitenentwürfe, keinen integrierten Spielablauf.
- **Als Nächstes.** Der tatsächliche Übergang vom Land aufs Schiff und die Kontinentreisen müssen noch nachgewiesen werden. Auch Integration und Spielbalance der neuen RPG-Regeln sowie die Windows-Grafik- und Leistungsabnahme stehen aus.

**Progress report only / Nur Entwicklungsbericht:** Desktop alpha **0.8.10**, public source preview **0.8.16**. None of the private tests above constitutes a new public build. / Die privaten Tests sind kein neues öffentliches Spiel-Release.

## Earlier development update / Früherer Entwicklungsbericht · 27 December 2026

**English**

HEIMWEG is an offline fantasy RPG set in the world of Sascha's story *Die schwarzen Rosen* (The Black Roses). Explore Aurecanto, choose your own classes and crafts, meet its inhabitants and follow your own path through a living world.

The private development work on 27 December focused on a connected world rather than more isolated features:

- **World foundations.** All twelve districts of Arvenna have regional modules. A private, automated player-character test covered 11.37 km out and back with 54 cell transitions, without a fall through the ground or a position reset. A second 220 m road connection between two districts has been built and traversed in both directions. These routes are not yet available as unrestricted campaign travel.
- **Shared systems.** A reusable supply-chain prototype uses the same logic for grain, timber and ore. It passed 475 automated checks, including reservation, processing, interruption and recovery. A private mill visit also tested one-time conversion of grain into flour.
- **Content and variety.** Regional building and production designs, distinct equipment silhouettes and 49 modular dungeon pieces are being prepared and checked separately. Reusable building kits and near/far models help keep the world varied without duplicating implementation.
- **Next steps.** Finish coherent terrain, roads, ports and access points, improve loading times and complete rendered graphics testing before bringing more regions into the normal game. The performance acceptance gate is not yet met.

**This is a progress report, not a new game release.** The downloadable desktop alpha remains **0.8.10**. The public source preview is **0.8.16**; the experiments described above are not included in the public download.

**Deutsch**

HEIMWEG ist ein Offline-Fantasy-Rollenspiel in der Welt von Saschas Geschichte *Die schwarzen Rosen*. Erkunde Aurecanto, entdecke Klassen und Handwerke, lerne die Bewohner kennen und finde deinen eigenen Weg durch eine lebendige Welt.

Die private Entwicklungsarbeit vom 27. Dezember konzentrierte sich auf eine zusammenhängende Welt statt weiterer isolierter Funktionen:

- **Weltgrundgerüst.** Für alle zwölf Gebiete Arvennas liegen Regionalmodule vor. Eine private, automatisierte Spielfigur-Probe führte 11,37 km hin und zurück über 54 Zellwechsel, ohne Sturz durch den Boden oder Positionsreset. Ein zweiter, etwa 220 m langer Straßenanschluss zwischen zwei Gebieten wurde gebaut und in beiden Richtungen durchlaufen. Freies Reisen in der Kampagne ist dort noch nicht freigegeben.
- **Gemeinsame Systeme.** Ein wiederverwendbarer Lieferketten-Prototyp verwendet dieselbe Technik für Getreide, Holz und Erz. 475 automatisierte Prüfungen bestanden, darunter Reservierung, Verarbeitung, Störung und Wiederaufnahme. In einem privaten Mühlenversuch wurde Getreide genau einmal zu Mehl verarbeitet.
- **Inhalte und Vielfalt.** Regionale Gebäude- und Produktionsentwürfe, unterschiedliche Ausrüstungssilhouetten und 49 modulare Dungeonbauteile werden separat vorbereitet und geprüft. Wiederverwendbare Gebäudebaukästen sowie Nah- und Fernmodelle helfen, die Welt abwechslungsreich zu gestalten.
- **Als Nächstes.** Zusammenhängendes Gelände, Straßen, Häfen und Zugänge fertigstellen, Ladezeiten verbessern und die grafische Abnahme durchführen, bevor weitere Gebiete ins normale Spiel kommen. Die Leistungsgrenze ist noch nicht erreicht.

**Das ist ein Entwicklungsbericht, kein neues Spiel-Release.** Die herunterladbare Desktop-Alpha bleibt **0.8.10**. Die öffentliche Quellcode-Vorschau steht bei **0.8.16**; die oben beschriebenen Experimente sind nicht im öffentlichen Download enthalten.

Du wachst am Südweg auf. Du hast die Waffe deiner Klasse, ein paar Kupfer und weder Haus noch Gildenruf. Am Schalter wartet ein Brief auf dich. Und irgendwo draußen verliert sich die Spur eines kleinen Dackels.

## Wohin führt dein erster Weg?

| An den Westkai · Strg + H | Durchs Osttor · Strg + K |
| --- | --- |
| ![Theo auf der Werftfähre](integration/hafen/Bilder/ferry0.png) | ![Mit Theo auf der Oststraße](integration/ost/Oststrasse.png) |
| Sprich mit der Hafenmeisterin. Geh an Bord der **Heimkehr** oder ruf die kleine Fähre zur Werft. Die Heimkehr selbst bleibt am Kai. [Landgang und Rückweg](HAFEN.md) | Folge der Oststraße über den Windpass und die Grenze P04 nach **Kleehagen**. Nach rund 15,8 km ab Osttor kannst du die Wohnung über der Werkstatt besichtigen und wieder umkehren. [Reise und Speicherpunkte](OSTTOR.md) |

Beide Wegführungen starten draußen in Aurecanto. Theo begleitet dich, wenn du ihn schon gefunden und zurückgerufen hast.

## Wie weit reicht Arvenna?

**A05** enthält das begehbare Startgebiet mit Aurecanto. Von **A06** ist die Strecke bis nach Kleehagen mit Besichtigung spielbar. Die zehn anderen Gebiete sind als Rohbau für Orts- und Grenzproben eingebunden. Die Insel ist noch nicht frei durchquerbar.

Hol dir die Weltkarte am Tisch der Gildenhalle. **Strg + M** öffnet die Kartenmappe. **Strg + G** führt zu den separaten Grenzproben. Ein eingezeichneter Übergang zeigt die Planung und sagt noch nichts über die freie Reise aus.

[Atlas und Wirtschaft](NEU-0816.md) · [Gebietsstand](integration/hafen/REGIONEN.md) · [Testbericht Westkai](integration/hafen/ABNAHME.md) · [Testbericht Osttor](integration/ost/ABNAHME.md)

## Die Stadtzeichen

**Umschalt + M** zeigt dir die Ereignisse der Stadt und 16 farbige Zeichen. Ein Klick startet die Wegführung. Mit **F8** kannst du dir die neuen Details von der Südbrücke bis zum Gildenhaus ansehen.

| Tagesziele und Symbole | Am Abend vor der Gilde |
| --- | --- |
| ![Zeichen](docs/0815/Legende.jpg) | ![Laternen](docs/0815/Laternen.jpg) |

[Neu in 0.8.15](NEU-0815.md) · [Alle neuen Spielaufnahmen](docs/0815/README.md)

## Was machst du mit deinem ersten Tag?

| Am Brückenmarkt | In der Schmiede |
|:---|:---|
| ![Falk auf seiner Runde mit dem Schild der Stadtwache](docs/0814/falk.jpg) | ![Silja hebt in der Schmiede den Hammer](docs/0814/silja.jpg) |
| Folge Falk auf seiner Runde. Sprich ihn an und beobachte, wie er danach seinen Weg fortsetzt. | Nimm deinen Entwurf mit zu Silja. Wähle Bauteile aus, prüfe die Kosten und gib der fertigen Waffe einen Namen. |
| **Bei der Karawane** | **Vor den Mauern** |
| ![Eine Händlerin im Regen vor ihrem Planwagen](docs/0814/karawane.jpg) | ![Ein verletzter Schleim mit seinem persönlichen Erkennungszeichen](docs/0814/rivale.jpg) |
| Wer heute am Wagen steht, hängt von den Handelswegen der Reiche ab. Über die Gilde erfährst du von neuen Bündnissen und Konflikten. | Ein verwundeter Gegner kann entkommen. Erkennst du ihn beim nächsten Mal an seiner Kerbe wieder? |

## Neu in 0.8.14

Mit **Esc** öffnest du den Wegweiser. Wähle eine Werkstatt und folge der Route. Sobald du dort bist, öffnet derselbe Eintrag die passende Werkbank.

| Ein Ziel wählen | Eine Werkstatt finden |
|:---:|:---:|
| [![Wegweiser mit fünf Bereichen und aktuellem Ziel](docs/0814/wegweiser.jpg)](docs/0814/wegweiser.jpg) | [![Die sechs Ziele im Werkstattbereich](docs/0814/werkstaetten.jpg)](docs/0814/werkstaetten.jpg) |
| **Mit Elske sprechen** | **Die Post von Mira lesen** |
| [![Elske am Seidenmarkt bietet Nähen und Färben an](docs/0814/elske.jpg)](docs/0814/elske.jpg) | [![Das persönliche Briefarchiv nach der Abholung](docs/0814/brief.jpg)](docs/0814/brief.jpg) |

- **Handwerk vor Ort.** Rezepte und Materialkosten kannst du unterwegs anschauen. Für die Herstellung gehst du zur passenden Werkstatt. Auch beim Abschließen eines Angebots prüft das Spiel deinen Standort.
- **Post zum Abholen.** Du siehst von unterwegs, wie viel bei Mira wartet. Erst nach dem Besuch im Gildenhaus liest du die neuen Briefe im persönlichen Archiv. Bereits zugängliche Briefe älterer Spielstände bleiben erhalten.
- **Zeit für Geschichten.** Zwischen längeren Kapiteln zählt gespielte Zeit. Schlafen, Menüpausen und Kalendersprünge verkürzen diese Fristen nicht. [Beispiele für Lina, Solenne und den Erinnerungshain](NEU-0814.md)
- **Eine weitere Sprache hinzufügen.** Wähle im Titelbild oder Wegweiser **Sprache**. Deutsch ist vollständig, Englisch in Arbeit. Für einen eigenen Beitrag genügt eine JSON-Datei. [Vorlage und Erklärung](SPRACHEN.md)

## Dein Charakter kann alles lernen

Starte mit einer von **16 Klassen** und kombiniere später Techniken aus **112 Unterklassen**. Ein Beschwörer kann sich mit Runenkunde beschäftigen, mit dem Bogen jagen und ein Handwerk lernen. Wann du zur nächsten Gildenprüfung antrittst, bestimmst du selbst.

| Im Spiel | Umfang der eingebauten Kataloge |
| --- | --- |
| Grimoire | 1.680 Künste und acht Fusionen |
| Wildnis | 100 Grundarten und 448 Unterarten |
| Waffenkammer | 1.387 Grundmuster und 81 Materialien |
| Atlas | Sechs Kontinente und zwölf Regierungen. Begehbar ist das Gebiet um Aurecanto. |

In der Stadt entscheidet der Rat über Wiederaufbau, Schutz und Versorgung. Draußen können Tiere jagen, fliehen und sich durch Nahrung verändern. Das Abenteuer spielt in der Welt von Saschas Geschichte *Die schwarzen Rosen*.

## Spielen

**Windows und Linux x64** · Auf der [Release-Seite](https://github.com/SaschaSch1984/nest84-heimweg/releases) steht die Versionsnummer bei jedem Download. Der Hauptzweig kann bereits weiter sein. Entpacke das vollständige Desktop-Archiv und starte unter Windows **Heimweg.exe** oder unter Linux **Heimweg.x86_64**. Das Windows-Programm ist unsigniert.

**Mit Godot** · Lade den [Quellstand von main](https://github.com/SaschaSch1984/nest84-heimweg/archive/refs/heads/main.zip) herunter. Entpacke das Projekt, öffne **game/project.godot** in **Godot 4.8 Standard** und drücke **F5**. Die Ordner **Pakete** und **Sprachen** gehören neben den Ordner **game**.

Der optionale Figuren-Cache wird beim Testen und beim Desktop-Export aus den Modellen erzeugt. Ohne Cache baut das Spiel die Figuren beim Laden auf. Zum Vorbereiten im Projektstamm unter Linux mit Godot 4.8 im Suchpfad genügen folgende Befehle.

```bash
godot --headless --path game --import
HEIM_BAKE_E2=1 godot --headless --path game --script "$PWD/qa/figures813/e2_bake.gd"
```

> **Spielstände sichern.** 0.8.16 übernimmt ältere Plätze in neue Dateien mit dem Präfix `heimweg_e2_0816_`. Die alten Dateien bleiben erhalten. Kopiere vor dem Wechsel den ganzen Profilordner bei geschlossenem Spiel. Pfade für beide Systeme stehen in der [Spielanleitung](ANLEITUNG.txt).

| Taste | Aktion | Taste | Aktion |
| --- | --- | --- | --- |
| WASD | Laufen | E | Ansprechen und eintreten |
| Esc | Wegweiser und Pause | M | Karte |
| J | Aufträge | I | Inventar |
| F | Der Bote | Tab | Skillbaum |
| Umschalt + F1 | Weltatlas | Umschalt + F3 | Bildrate und Bildzeiten |

## Mitbauen

[Sprachen](SPRACHEN.md) · [Paketformat](PACKFORMAT.md) · [Gegner](GEGNER.md) · [Ausrüstung](AUSRUESTUNG.md) · [Projektstand](PROJEKTSTAND.md) · [Tests](TESTING.md) · [Roadmap](ROADMAP.md)

Für eigene Inhalte kannst du den [Baukasten](Baukasten.html) lokal im Browser öffnen. Ein Beispiel findest du in [Mondhain](Pakete/mondhain.json). Bei einem [Fehlerbericht](https://github.com/SaschaSch1984/nest84-heimweg/issues) helfen Version, Betriebssystem und die Schritte bis zum Fehler. Bitte behalte persönliche Daten und Spielstände bei dir.

Alle Bilder auf dieser Seite stammen aus dem Titelbild und den Spielszenen von 0.8.14, 0.8.15 und 0.8.16. Die Aufnahmen zeigen die Alpha.

Ein [NEST84](https://nest84.de)-Projekt von Sascha mit Unterstützung von ChatGPT. [MIT-Lizenz](LICENSE) · [Mitwirkende und Lizenzen weiterer Komponenten](THIRD_PARTY_NOTICES.md)
