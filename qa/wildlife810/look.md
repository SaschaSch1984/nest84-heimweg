# Individuelle Wildtiere in der 3D-Ansicht

Für HEIMWEG 03 auf Grundlage von 0.8.9, Commit `671cc80ddd6a8130f7b440f7983468c273550a79`. Die drei Dateien `look.gd`, `look_details.gd` und `look_coat.gdshader` liegen gemeinsam unter `game/wildlife810/`.

## Anschluss durch 01

01 hält pro dargestelltem Tier eine eigene Instanz von `Look` außerhalb des Spielstands. Nach regulärer Platzierung, Individualisierung und dem üblichen `actor.setup(form)` bindet 01 das Modell. Wo nötig führt 01 eine bestätigte Formänderung über das bisherige `actor.change_form(form)` aus und bindet anschließend denselben Treiber erneut. Bei neuer Identität, Zustandsänderung, Wachstum, Wetterwechsel oder Wechsel der Detailstufe aktualisiert 01 die Ansicht mit `apply`.

```gdscript
const Look = preload("res://wildlife810/look.gd")
var look = Look.new()

func sync_appearance(actor, wildlife, entity_id):
    return look.apply(actor, wildlife.visual_state(entity_id))

func update_pose(actor, delta, moving, attack):
    actor.pose(delta, moving, attack)
    look.animate(delta)

func release_appearance():
    look.detach()
```

Der Aufruf von `pose` steht für die bisherige Animation. 01 ruft diese einmal auf, dann folgt `animate`. Die Blickrichtung, die Reaktion auf Verletzungen und die zweite Kopfhaltung variieren nach Verhalten und persönlicher Phase. Die zusätzliche Bewegung bestimmt weder Trefferzeitpunkt noch Schaden. Vor Wiederverwendung oder Freigabe des Darstellers stellt `detach()` die Hierarchie und alle übernommenen Materialüberschreibungen wieder her. Ein leerer Zustand entfernt die Anpassung ebenfalls.

Die Skalierung betrifft den Modellkörper. Wurzelknoten, Kollisionsform und Weltposition bleiben erhalten. Für Namensschilder kann 01 die bestehende Höhe mit dem individuellen Maßstab multiplizieren und über dem Sternenkranz bei Bedarf etwas Platz lassen. Klima, Tageszeit und Kameradistanz kommen ausschließlich von 01.

## Sichtbare Unterschiede

- Die sechs zugelassenen Körper mit zwei Köpfen sind Kohlenmolch, Pfauenbasilisk, Rippenwolf, Skorpionslöwe, Schlackendrache und Vael. Die beiden Hälse teilen die Bewegungen des Brustkorbs. Blick und Kiefer reagieren eigenständig.
- Die sechs Schleimgrundarten erhalten während der Entwicklung kleine Auswüchse. Beim Tauschleim zeigen sich nach der ersten Eisenmahlzeit Facetten, nach zwei bis vier Mahlzeiten wachsen genietete Platten. Ab der bestätigten fünften Mahlzeit in passender Region trägt die vorhandene Form `hw001/iron` den Helm. Weitere Arten nehmen während der Entwicklung die Farbe ihres Nahrungsprofils an. Das Modul vergibt keine Gegenstände.
- Schrammen und Wunden verändern Farbe und Haltung. Die Verletzung eines passenden Horns, Geweihs oder Eisenhelms verändert dessen Silhouette. Bruchstücke bleiben rein optisch.
- Fell, Schuppen, Gel und Panzer reagieren auf Nässe, Schnee setzt sich vorwiegend oben ab, Schlamm färbt bodennahe Flächen. Beleuchtete Details der ursprünglichen Modelle, darunter Augen und Runen, leuchten nachts stärker. Der Sternenkranz kennzeichnet das ausgewürfelte Merkmal `legendary`. Er setzt keine benannte Geschichte voraus.

| Stufe | Darstellung |
|---|---|
| 0 | Bewegliche Glieder, individuelle Zeichnung, Nahrungsdetails, Narben und gegebenenfalls Kranz |
| 1 | Bewegliche Glieder und Narben, vereinfachte Oberfläche ohne zusätzliche Nahrungsdetails |
| 2 | Eine zusammengefasste Oberfläche aus der neutralen Ausgangshaltung mit Körperbewegung, Färbung und Wetter |

Der Fernspeicher hält höchstens 16 verschiedene unveränderte Modelle vor. Junge und ausgewachsene Tiere sowie die Zahl der Köpfe unterscheiden sich im Schlüssel. Das Zusammenfassen liest die vorhandenen Gliedmaßeinträge von 0.8.9 in ihrer Ausgangshaltung. Fehlt diese Tabelle, bleibt Stufe 1 sichtbar. Sobald 01 eine neue Körperstruktur einführt, ist dieser Zugriff erneut zu prüfen. Der Shader ist gemeinsam, alle veränderlichen Materialparameter sind pro Exemplar getrennt.

## Reproduzierbare Prüfung

Im Projektstamm mit Godot 4.8 Standard ausführen.

```sh
godot --headless --path game --script "$PWD/qa/wildlife810/look.gd"
```

Der Test baut die 100 Grundarten und 448 Unterarten sowie die sechs bisherigen Gegnerkörper auf. Er prüft unabhängige Tauschleime, Formwechsel bei gebundenem Modell, mehrfaches Anwenden, alle sechs Doppelkopfmodelle, gemeinsame Ausgangsmeshes, die unveränderte Skalierung des Wurzelknotens und die Rücknahme der Darstellung. Bei 24 gleichzeitig eingebundenen Tieren wechseln Wetter, Tageszeit und Detailstufe. Außerdem prüft er, ob Angriffsposen aus dem Fernspeicher herausbleiben.

Der Headless-Test prüft die Shader-Syntax und die Materialparameter. Die Modelltafel zeigt separat gerenderte Testsituationen mit erzwungenen Merkmalen, eigener Kamera und Studiolicht. Dafür wurden die Geometrie, Posen und Parameter aus Godot übernommen und die Shaderfunktionen für OpenGL ES in Mesa eingebettet. Für die gemeinsame Abnahme bleiben Spielansicht, Schatten, Wetterabgleich, beide Grafikprofile und die Bildrate auf Zielhardware offen.
