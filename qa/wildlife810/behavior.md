# Wildnis · Entscheidungen nach einer Begegnung

Die Hauptentwicklung platziert die Gegner wie bisher. Die Verhaltenslogik arbeitet mit den bereits zugewiesenen Individuen. Sie erzeugt weder neue Tiere noch weitere Familienwürfe. Der zulässige Bestand umfasst bis zu 24 Wildtiere und einen zusätzlichen aktiven, gezähmten Begleiter. Theo, Funkel und Beschwörungen bleiben außerhalb dieser Liste.

## Aufruf durch 01

`plan_behavior(entity_id, context)` liefert eine Vorschau für ein Tier. Die Vorschau verändert weder Tiere noch Uhr oder Zufallszustand. Beim tatsächlichen Spiel übernimmt `tick_wildlife(delta, context)` die gemeinsame Berechnung. Die erste Entscheidung erfolgt beim ersten positiven Zeitschritt, anschließend frühestens nach jeweils 0,20 Sekunden Spielzeit. Ein leerer Rückgabewert zwischen Schritten bedeutet, dass es keine neue Entscheidung gibt. Veraltete Anweisungen spätestens nach `ttl` verwerfen.

`behavior.gd` verändert an einem Tier ausschließlich `mode`, `remaining`, `target` und `group`. Alle vier Werte werden von `record.gd` als Teil des individuellen Zustands vorbereitet. Bei der Wiederaufnahme liefert 01 die echten Positionen erneut. Eine Flucht kann zeitlich auslaufen, auch wenn der ursprüngliche Verfolger bereits verschwunden ist.

| Eingabe in context | Bedeutung |
| --- | --- |
| `player`, `positions` | Spielerposition als Vector2 sowie aktuelle Tierpositionen als Dictionary mit individuellen Textkennungen. Alle Entfernungen verwenden die horizontale Spielebene in Metern. |
| `time_s` | Optionale laufende Spielsekunden für Streifzüge. Ohne diesen Wert nutzt der Planer die seit dem letzten Szenenwechsel simulierte Zeit. |
| `indoors`, `paused`, `sandbox` | Wahr beendet den Entscheidungsschritt ohne Vorschlag. Bei Szenenwechseln die Fassade mit `clear_scene()` zurücksetzen. |
| `safe`, `passable` | Optionale, rein lesende Callables von Vector2 nach bool für zusätzliche Schutzzonen und Begehbarkeit. Die Grenzen der Spielwelt sowie CITY, WEST und FIELD aus 0.8.9 gelten bereits im Modul. |
| `busy` | Dictionary mit `true` für Tiere, die sich z. B. bereits in einer zentralen Angriffsanimation befinden. Deren eigene Befehle pausieren. Sie bleiben für andere Tiere sichtbar. |
| `attacker`, `threats` | Textkennung eines Angreifers des Spielers und Dictionary von Opferkennung zu Angreiferkennung. Die reservierte Kennung `player` steht für den Spieler. Nur bereits aktive, zulässige Gegner werden als Angreifer verfolgt. |
| `resources`, `feed_cd` | Maximal 64 örtliche Quellen als Array von Dictionaries mit `p` (Vector2), `food` (Ernährungsprofil der Ökologie), optional `id` und `available`. Vorab durch 01 auf den relevanten Umkreis begrenzen. Verbleibende Futterzeit pro Tier in Sekunden verhindert vorzeitige Mahlzeiten. |
| `sightings` | Von der Geschichtenlogik bestimmte Sichtungen. Ein markierter Boss streift nur bei passender Individuums- und Begegnungskennung umher. |

## Antworten und Zuständigkeit

Die Antwort enthält `entity_id`, `encounter_id` (auch als `origin`), `period`, `mode`, `target`, `group`, `remaining`, `ttl`, `action`, `to` und `speed`. Bei der Verarbeitung müssen Individuum und aktuelle Begegnung weiterhin übereinstimmen. Eine Gruppe trägt die individuelle Kennung ihres Anführers. Die Flug- und Laufgeschwindigkeit bleibt unter der Kontrolle von 01.

| action | Anwendung |
| --- | --- |
| `move` | `to` ist ein kurzer Wegpunkt bis 1,70 m. `speed` ist der gewünschte Geschwindigkeitsfaktor. Die Hauptentwicklung prüft den tatsächlichen Weg mit Kollision und Zeitdelta. |
| `wait` | Das Tier bleibt stehen oder wartet auf die zentrale Kampfsteuerung. Bei einem Ziel `player` laufen Treffer und Vorwarnung vollständig über 01. |
| `attack` | Das Tier schlägt einen Angriff gegen das bestehende Tier `target` vor. Vorwarnung, Reichweite beim Treffer, Hindernisse, Tod und einmalige Gutschrift prüft ausschließlich 01. `cause=wildlife` schließt jede Spielerbelohnung aus. `cause=companion` meldet einen aktiven Begleiter zur zentralen Prüfung. |
| `meal` | `food` und `resource` bezeichnen eine vor Ort erreichbare, zum Tier und seiner Region passende Kost. Menge und Verfügbarkeit erneut prüfen. Eine akzeptierte Portion einmalig über `wild86.feed` anwenden und der Fassade mit `sync_food` die tatsächliche Mahlzeitenfolge melden. Den natürlichen Futtertimer im selben Schritt nur einmal auslösen. |
| `camp` | Der Anführer meldet den Standort `site` seines Goblinlagers. Die Hauptentwicklung kann einen bestehenden Lagerplatz mit dieser Gruppenkennung aktualisieren. Es entsteht kein zusätzlicher Gegner. |

Das Modul liefert Vorschläge. Jeder Vorschlag wird höchstens einmal je Entscheidung verarbeitet. Eine zwischengespeicherte Bewegung darf bis zum angegebenen Ablauf fortlaufen. Angriffe und Mahlzeiten dürfen in den dazwischenliegenden Bildern nicht wiederholt werden. Die kurzen Sperrzeiten sind eine Hilfe für das Verhalten. Die verbindlichen Kampf- und Futterzeiten bleiben zentral.

## Verhalten und Grenzen

- Erwachsene Tiere schließen sich im Umkreis zu Gruppen von höchstens sechs Mitgliedern zusammen. Gesunde Erwachsene führen zuerst. Bei Gleichstand entscheiden Merkmale und zuletzt die stabile Textkennung. Jungtiere suchen Schutz. Erwachsene verteidigen sie bei konkreter Bedrohung.
- Wölfe jagen Hornhasen und weitere Beutetiere. Erwachsene Hirsche und Widder jagen sie erst mit mindestens zwei gesunden erwachsenen Wölfen. Der Leitwolf nähert sich direkt, weitere Wölfe laufen seitlich an. Junge oder verletzte Begleiter bleiben beim Spieler.
- Ein tatsächlich platzierter erwachsener Drache unterbricht in der Umgebung die Jagd und beansprucht ein Revier. Junge oder zahme Drachen lösen keine solche Panik aus. Verletzte Tiere weichen nach Möglichkeit aus. Goblins teilen Lagerdienst, Patrouille und Nahrungssuche untereinander auf.
- Die Wegwahl prüft kurze Strecken und alternative Richtungen. Sie ersetzt keine Navigation um weitläufige Hindernisse. Globale Wege, Treffer, Tierbewegung und die Darstellung des Lagers verbleiben bei 01. Feste Quests, Innenräume, Testbegegnungen, Paketgegner ohne genehmigten Verhaltensvertrag und inaktive Haustiere sind ausgenommen.

## Prüfen

Aus dem Projektstamm in einem temporären Profil ausführen.

```bash
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --script "$PWD/qa/wildlife810/behavior.gd"
```

Der Test deckt Vorschau, Verfolgung, Gruppenverhalten, Flucht mit Speichern und Wiederaufnahme, Verteidigung, sichere Zonen, Hindernisse, Futter, die aktive Begleiterrolle, Nera, markierte Legenden und 128 volle Entscheidungsschritte mit 24 Wildtieren und 64 Quellen ab. Die ausgegebene Zeit enthält auch die Prüfaussagen und erlaubt keine Aussage zur Bildrate auf dem Zielgerät.
