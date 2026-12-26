# Heimweg 0.8.14 · Pakete für Aurecanto

## Erst spielen, dann umbauen

Entpacke das ganze Spiel und starte Heimweg. Mit **Esc → Pakete** siehst du die geladenen Dateien und die gültigen Wahrscheinlichkeiten. Das mitgelieferte Paket „Die Jäger des Mondhains“ ist aktiv. Im Bestiarium unter **F12 → Pakete** findest du Frostwolf und Bernsteinschleim. Unter **I → Waffenkammer → Eigene** kannst du Winterzahn und Harzwams anprobieren.

Für neue Inhalte hast du drei Möglichkeiten.

1. **Selbst gestalten.** Öffne den Baukasten aus der Paketübersicht oder im Browser. Wähle „Neu“, füge Figuren oder Gegenstände hinzu, passe ihre Eigenschaften an und exportiere die JSON-Datei. Die Vorschau zeigt die Ausgangsmodelle. Farbe und Größe der Gegner siehst du im Spiel.
2. **Mit zwei Chats arbeiten.** Gib dem Gegnerchat die Datei `Heimweg-Gegner-Chat.txt` und dem Ausrüstungschat die Datei `Heimweg-Ausruestung-Chat.txt`. Beide liegen im Ordner `docs` und sind im Baukasten unter „JSON“ verfügbar. Lege für gemeinsame Beute eine ID fest, etwa `schmiede.nord.silberwams`. Der Ausrüstungschat verwendet sie als `id`, der Gegnerchat als `drop`. Bitte jeden Chat um eine fertige JSON-Datei. Die beiden Beispieldateien in `docs/Beispiele` passen bereits zueinander.
3. **Direkt schreiben.** Nimm `Pakete/mondhain.json` als Vorlage. Einzelheiten stehen in [GEGNER.md](GEGNER.md) und [AUSRUESTUNG.md](AUSRUESTUNG.md).

Ziehe neue JSON-Dateien direkt auf die geöffnete Paketübersicht oder kopiere sie in `Pakete` neben der ausführbaren Datei. Danach Heimweg vollständig beenden und neu starten. Wer ein vorhandenes Paket aktualisiert, ersetzt bei geschlossenem Spiel die bisherige Datei im Ordner. Der Import im Spiel überschreibt keine Dateien. Eine zweite Kopie mit derselben ID wird übersprungen.

Bei einem schreibgeschützten Installationsordner kannst du `Pakete` auch im Benutzerprofil anlegen. Unter Windows liegt es in `%APPDATA%\NEST84\Heimweg\Pakete`, unter Linux normalerweise in `~/.local/share/NEST84/Heimweg/Pakete`. Im Godot-Projekt liegt der erste Ordner neben `game`.

## Wann ein Drache kommt

In der Wildnis unterteilt das Spiel das Gelände in Felder mit 46 m Kantenlänge. Alle sechs Spielstunden beginnt eine neue Wache. Pro Feld bestimmt das Spiel einen möglichen Ort, rund 72 % werden vor den weiteren Platzprüfungen berücksichtigt. Plätze in der Stadt, im Rosenfeld, direkt bei Bewohnern oder auf unpassierbarem Gelände scheiden aus. Die Begegnungspunkte werden beim Erkunden in einem Umkreis von 18 bis 78 m geprüft. Mitglieder eines Rudels können ein paar Meter näher stehen.

Pro geeignetem Begegnungsort gibt es einen eigenen Wurf je Familie. **100 % Schleime** ergibt einen Treffer für die Schleimfamilie. Anschließend wird die Art ausgewählt. Ein zusätzlicher Drache ist möglich. Der Drachenwurf gilt für die ganze Familie und umfasst auch die beiden Drachen des Bestiariums. Die 100 % garantieren keine bestimmte Schleimart. Im Anfängerwald entspricht der Drachenwurf einer Chance von 1 zu 1.000.000. Eine Million Versuche garantieren keinen Treffer.

| Gebiet | Schlüssel | Schleime | Drachen |
| --- | --- | ---: | ---: |
| Anfängerwald | `startwald` | 100 % | 0,0001 % |
| Honigwiesen | `wiese` | 100 % | 0,01 % |
| Bernsteinwald | `wald` | 100 % | 0,05 % |
| Salzhafen | `ufer` | 100 % | 0,1 % |
| Windpass | `pass` | 100 % | 12 % |
| Eisglocken | `ruine` | 100 % | 4 % |
| Schleierwarte | `gruft` | 100 % | 2 % |
| Feuertiegel | `schlund` | 100 % | 25 % |
| Sternenlinse | `riss` | 100 % | 15 % |

Der Anfängerwald umfasst für Familienwürfe das ungeschützte Umland im Radius unter 202 m um den Weltursprung. Bei der Auswahl einzelner Arten gelten dort nördlich die Waldvorlagen und südlich die Wiesenvorlagen. Bei größerer Entfernung entscheiden acht Himmelsrichtungen über das Gebiet.

Weitere Gegner kommen aus der gebietsabhängigen Auswahl nach Stufe und Rang. Der Schwellenwert für die Stufe steigt von 2 auf 4, 6 und 10 bei 202, 390 und 560 m. Gegner mit einer eigenen `chance` erhalten stattdessen ihren eigenen Wurf im passenden Lebensraum. Einträge mit `family` gleich `dragon` oder `slime` verwenden ausschließlich die Familienregel. Wer selbst Drachen entwirft, setzt ausdrücklich `"family": "dragon"`.

Die Ergebnisse hängen vom Spielstand, Ort und der Wache ab. Ein Neuladen erzeugt keinen weiteren Versuch. Feste Questgruppen, Dungeons und der freiwillige Testkampf über F12 sind getrennt. Es sind höchstens 24 dynamische Wildnisgegner gleichzeitig aktiv. Bei vielen gleichzeitigen Erfolgen zählt der verfügbare Platz. Drachen und Schleime werden zuerst platziert, dann seltene Zusatzeinträge und schließlich die normale Auswahl.

## Rudel und Einzelgänger

Ab 0.8.11 gilt für einheimische Arten eine eigene Gruppenstärke. Mittlere Größen sind häufiger. Normale Schleime und Wölfe ziehen mit 1–5 Tieren durch die Welt, Goblins bilden Trupps von 2–6 und Orks Rotten von 2–4. Elite-Goblins und Elite-Orks erscheinen mit 1–3 Mitgliedern. Gelände und freie Plätze können eine Gruppe verkleinern. Drachen, Bosse und Paketgegner erhalten keine zusätzlichen Exemplare durch diese Regel.

Verschiedene Gruppen können dasselbe Gelände nutzen. Orks nehmen keine Fremden in ihr Lager auf. Goblins teilen ihr Lager mit Schleimen in 14 % der passenden Fälle, wenn der Platz reicht. Sonst suchen die Gruppen getrennte Stellen mit Abstand. Wer einen Wächter trifft, kann seine Nachbarn derselben Art im Lager alarmieren.

Die alten Kennungen der ersten Mitglieder bleiben gültig. Weitere Mitglieder haben je einen eigenen Platz mit eigener Nahrung, Gesundheit und Erledigt-Markierung pro Wache. Die JSON-Dateien verwenden weiterhin `heimweg.pack/1`.

## Beispiel für eine eigene Regel

Mit dieser Datei steigt die Drachenchance am Windpass auf 18 %. Alle übrigen Werte bleiben gleich.

```json
{
  "format": "heimweg.pack/1",
  "id": "mein.windpass",
  "title": "Die Drachen des Windpasses",
  "regions": { "pass": { "dragon": 18 } }
}
```

## Dateiregeln

- UTF-8 und eine Datei pro Paket. Zahlen in JSON verwenden einen Dezimalpunkt. Alle Chancen sind Prozentwerte von 0 bis 100 mit höchstens vier Nachkommastellen. 0 bedeutet nie, 100 bedeutet immer beim passenden Wurf.
- `format` und `id` sind Pflicht. `title` ist optional und darf bis zu 80 Zeichen lang sein. Die optionalen Listen `gear` und `enemies` und das Objekt `regions` lassen sich einzeln oder zusammen verwenden. Maximal 8 MiB je Datei und insgesamt je 2.048 zusätzliche Ausrüstungs- und Gegnereinträge.
- IDs bestehen aus 3 bis 64 Zeichen. Beginne mit einem kleinen lateinischen Buchstaben. Danach sind auch Ziffern, Punkt, Unterstrich und Bindestrich möglich. Nutze einen eigenen Namensraum wie `mondhain.`. Grundspiel-IDs, `hw` mit nachfolgenden Zahlen und das Präfix `hw1_` bleiben reserviert.
- Die Dateien des Spielordners werden alphabetisch geladen, danach die des Profils. Bei einer doppelt vergebenen ID oder Gebietsregel hat der erste Eintrag Vorrang. Fehler erscheinen unter **Esc → Pakete**. Ist die Beute-ID unbekannt, bleibt der Gegner spielbar. Nach Installation des passenden Gegenstands und Neustart wird seine Beute verfügbar.
- Die Vorlagen liefern Geometrie, Animationen und Kampfverhalten. Pakete enthalten reine Daten. Neue Modellformen, Bewegungen und Angriffsmuster erfordern Änderungen im Godot-Projekt.
- Erhaltene Gegenstände behalten ihren Platz im Spielstand, wenn das zugehörige Paket fehlt. Wechsle bei einer neuen Ausrüstungsvorlage die ID. Sichere bei einem Umzug die Spielstände und die gesamten Paketordner.
