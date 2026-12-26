![Heimweg · Wege durch Aurecanto](docs/0814/heimweg.jpg)

# Heimweg

**0.8.14 · Wege durch Aurecanto**　/　3D-Rollenspiel　/　Einzelspieler · offline　/　Godot 4.8

[English](docs/EN.md)　·　[Erste Schritte](NEU-0814.md)　·　[Neue Sprache beisteuern](SPRACHEN.md)　·　[Veröffentlichte Downloads](https://github.com/SaschaSch1984/nest84-heimweg/releases)

Du wachst am Südweg auf. Hinter der Brücke liegt Aurecanto. Du hast die Waffe deiner Klasse, ein paar Kupfer und weder Haus noch Gildenruf. Am Schalter wartet ein Brief auf dich. Und irgendwo draußen verliert sich die Spur eines kleinen Dackels.

![Blick vom Südweg durch das Tor von Aurecanto, mit Spielfigur und Aktionsleiste](docs/0814/suedweg.jpg)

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

> **Spielstände sichern.** 0.8.14 nutzt die drei Plätze von 0.8.13 weiter. Kopiere vor dem Wechsel den ganzen Profilordner bei geschlossenem Spiel. Pfade für beide Systeme stehen in der [Spielanleitung](ANLEITUNG.txt).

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

Alle Bilder auf dieser Seite stammen aus dem Titelbild und den Spielszenen von 0.8.14. Die Aufnahmen zeigen die Alpha.

Ein [NEST84](https://nest84.de)-Projekt von Sascha mit Unterstützung von ChatGPT. [MIT-Lizenz](LICENSE) · [Mitwirkende und Lizenzen weiterer Komponenten](THIRD_PARTY_NOTICES.md)
