# Wildnis · Nera, Mirai und Orun

Die Geschichten spielen in der Windkluft und in sechs Freilandregionen. Im Modul gibt es drei Erzählpfade. Nera ist das verletzte schwarze Drachenjunge. Mirai und Orun schöpfen aus den bestehenden Bestiariumseinträgen. Ihre benannten Geschichten lassen sich unabhängig vom zufälligen Merkmal „legendär“ abschließen.

## Anschlüsse für 01

Die zentrale Wildnisschnittstelle in `game/wildlife810/wildlife.gd` ruft intern `game/wildlife810/tales.gd` auf. Sie reicht den Bestand aktiver Tiere automatisch weiter. Die Hauptentwicklung bestimmt Ort, Spielzeit, erlaubte Begegnungen und Interaktionen. Für eine Anzeige in der Taverne, der Gildenpost und im Jagdbuch stehen folgende Lesefunktionen zur Verfügung.

| Abfrage | Ergebnis |
| --- | --- |
| `rumors({day, period})` | Karten aller offenen Gerüchte, einschließlich aktueller Region und nächster Region bei wandernden Legenden. Vor dem nächsten Pflegetag fehlen die Optionen. |
| `logbook()` | Aktueller oder letzter Eintrag aller begonnenen Geschichten, samt abgeschlossenem Ausgang. Für die aktuelle Wache im Freiland immer die Gerüchte abfragen. |
| `sightings(context)` | Je nach Spuren und Wache ein Hinweis pro Legende auf höchstens ein bereits anwesendes geeignetes Tier. Die Auswahl ist für dieselbe Menge von Begegnungen stabil. Der Rückgabewert ist nach `mirai` und `orun` indiziert. |
| `trail(context)` | Optionaler Text und eine Richtung für Theo. `theo` muss wahr sein und `player` eine gültige Position vom Typ Vector2. Reichweite 72 m. |
| Intern `companion()` | Identitätsnachweis für eine bereits angenommene Nera zur Wiederherstellung im Speicher des Fachmoduls. Liefert sonst ein leeres Dictionary. |

Eine Karte enthält `story`, `name`, `base`, `stage`, `title`, `text`, `biome`, `region`, `choices`, `earliest_day`, `period`, `roaming` und `finished`. Wandernde Geschichten nennen auch `next_biome` und `next_region`. Jeder Eintrag in `choices` trägt `action` und `label`. Abgeschlossene Karten enthalten `outcome`. Ortsnamen dienen der erzählerischen Orientierung. Die Hauptentwicklung wählt geeignete Interaktionspunkte in der jeweiligen Region und zeichnet die Oberflächen.

Für die Fährte erhalten wir eine Auswahl mit höchstens 24 dynamischen Tieren und optional einem aktiven Wildnisgefährten. Theo, Funkel und Beschwörungen bleiben außerhalb dieser Liste. Innenräume, Testfälle, geschützte Tiere, Tiere ohne Leben und Gefährten sind ausgeschlossen. Die Richtung weist zuerst auf eine aktuelle Sichtung, dann auf Rivalen und anschließend auf seltene Merkmale. Bei Gleichstand entscheiden Abstand und Text-ID. Die Methode gibt keine Weltposition aus. Sie setzt keine Kartenmarkierung und ändert weder Theos Lebenspunkte noch seine eigenen Aufgaben.

## Übergabe bestätigter Entscheidungen

Nur die Hauptentwicklung darf nach Prüfung der konkreten Situation eine Entscheidung bestätigen. Der Knopfdruck im Dialog ist ein Wunsch. Die Führung der Ingame-Zeit, Positionsprüfung, Kampfzuordnung und das Aussortieren der Testfütterung verbleiben bei 01. Ein als Test, freie Fütterung oder Lockversuch gekennzeichnetes Ereignis wird zusätzlich im Modul abgewiesen.

Beispiel für die Entdeckung des Verstecks in der Windkluft

```gdscript
var event = {
    "story": "nera", "action": "find", "biome": "karst",
    "event_id": "story.nera.find.1", "day": 1, "period": 5,
    "confirmed": true, "sandbox": false
}
var card = wildlife.story_action(event)
```

Die Hauptentwicklung verwendet pro Vorgang eine eindeutige Ereignis-ID mit maximal 96 Zeichen. Individuen- und Begegnungskennungen dürfen bis zu 168 Zeichen umfassen. Zugelassen sind ASCII-Buchstaben, Ziffern, Punkt, Bindestrich, Unterstrich, Doppelpunkt und Schrägstrich. Für einen erneuten Zustellversuch dieselbe Kennung beibehalten. Die Wache ist `day * 4 + int(hour / 6.0)`. Bei wandernden Schlussszenen ist sie zwingend. Für alle anderen Ereignisse wird die aktuelle Wache ebenfalls empfohlen. Die Wildnisschnittstelle verwirft ungeprüfte Eingaben mit einem leeren Dictionary. Bei inhaltlichen Fehlern liefert die interne Methode `act(event)` zusätzlich `ok = false` und eine Fehlerkennung in `reason`. Für die Anzeige genügt die Prüfung von `card.get("ok", false)`. Erfolgreiche Entscheidungen liefern `ok = true` und die Folgekarte.

### Nera · Die schwarze Königstochter

| Ort und Zeitpunkt | Freigabe und Folge |
| --- | --- |
| Windkluft, erster Besuch | `find` folgt dem zweiten Atem. |
| Windkluft, ab Entdeckung | `warm` legt ihr einen Mantel um oder `splint` schient den Flügel. Der gewählte Weg bestimmt den Text der nächsten zwei Szenen. |
| Frühestens am Tag nach der Versorgung | `practice` begleitet den ersten Flug. |
| Frühestens am Tag nach dem ersten Flug | `echo` beantwortet den Ruf des Berges und enthüllt Neras Abstammung. |
| Nach dem Ruf | `adopt` bietet die offene Hand an. `release` ermöglicht die Rückkehr zur Mutter. Beide beenden den Pfad. |

Genau der erfolgreiche Abschluss mit `adopt` liefert einmalig `companion = {base: "hw048", name: "Nera", story: "nera"}`. Das Wildnismodul ordnet die individuelle Begleiterkennung zu. Nach Auswahl am sicheren Ort kann 01 an drei weiteren Spieltagen je einmal `care` mit der Aktion `raise` aufrufen. Nera wird erwachsen und behält ihre Narbe. Das Drachenei, Funkels Geschichte und vorhandene Gefährtenplätze bleiben unverändert.

### Mirai und Orun · Bewegliche Reviere

| Geschichte | Erste Spur | Zweite Spur | Schluss ohne erforderlichen Zufallstreffer |
| --- | --- | --- | --- |
| Mirai, hw049 | `prints` im Klee der Honigwiesen | `lantern` an der Buche im Bernsteinwald | `quiet` verwischt die Spur oder `mark` hinterlässt ein Wegzeichen. |
| Orun, hw100 | `count` bei den Eisglocken | `gate` am Windpass | `unwind` gibt die Minute heute frei oder `keep` bewahrt sie für künftige Heimkehrer. |

Nach der zweiten Spur wandert der erzählerische Schauplatz alle sechs Spielstunden. Die vier Wachen ab Mitternacht führen Mirai durch Bernsteinwald, Honigwiesen, Bernsteinwald und Schleierwarte. Orun durchquert Eisglocken, Sternenlinse, Windpass und Sternenlinse. Die friedlichen Schlüsse sind an passende Spuren im aktuellen Gebiet gebunden. Es wird keine zusätzliche Begegnung erzwungen.

Trifft 01 im passenden Gebiet und in der richtigen Wache regulär auf den zugeordneten Boss, kann es die von `sightings` gelieferten Felder `entity_id`, `encounter_id`, `base`, `story`, `period` und `biome` am laufenden Kampf hinterlegen. Erst bei einem vom Hauptspiel bestätigten, anrechenbaren Spielersieg darf 01 diese Daten mit `action = "defeat"`, `cause = "player"` und den übrigen Ereignisfeldern als Abschluss melden. Der Kampfausgang wird im Dialog niemals als Auswahl angeboten. Für `on_defeat`, `settle_defeat` und anschließend `story_action` dieselben Kennungen für Tier, Begegnung und Sieg weiterreichen. Die Wildnisschnittstelle prüft die beim letzten Treffer oder beim Sieg ermittelte Sichtung, das Gebiet, die Wache und die bestätigte Anrechenbarkeit. Bei ausstehender oder negativer Entscheidung bleibt die Geschichte offen. Bei einem Wachenwechsel die Sichtung erneut prüfen. Das Skript schreibt ausschließlich den Erzählfortschritt fort.

## Speicherung und Prüfung

`export_state()` liefert ein kompaktes Protokoll mit `v = 1` und einer Liste aus höchstens elf Schritten. Der Spielstand enthält keine Nodes, Texte aus der Anzeige oder Laufzeitreferenzen. `init_state(saved, context)` validiert die Reihenfolge und übernimmt bei Beschädigung nur die bis zum ersten Fehler gültigen Schritte. Es werden keine Effekte an die Außenwelt ausgegeben. Ein unbekannter Stand wird leer initialisiert.

Im Projektordner mit Godot 4.8 Standard aufrufen

```bash
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --script "$PWD/qa/wildlife810/tales_test.gd"
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --script "$PWD/qa/wildlife810/tales_link.gd"
```

Der erste Test prüft alternative Enden, Zeit und Ort, Verbot von Testfortschritt, Wiederherstellung, doppelte Zustellung, erlaubte Bossgebiete, Theos Fährte und die Trennung von Sieg und Belohnung. Der zweite Test prüft die Wildnisschnittstelle mit bestätigten und abgewiesenen Siegen, Unterbrechungen vor und nach der Abrechnung, Neras Aufnahme und drei weiteren Pflegetagen. Die tatsächlich erreichbaren Interaktionspunkte und die korrekte Zuordnung von bestätigten Ereignissen sind nach Einbindung im Hauptspiel zu prüfen.
