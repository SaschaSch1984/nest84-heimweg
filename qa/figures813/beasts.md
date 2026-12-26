# Tiere und Monster

## Darstellung

Der gemeinsame Wegstreckentreiber ruft `Beasts.handles(actor)` und `Beasts.stride(actor)` auf. Die Schrittweite ist in Metern pro vollem Zyklus angegeben. Für den Goblin Rotzipfel sind es 1,02 m und für den Orksöldner Passriegler 2,07 m vor der Skalierung des Exemplars. Größere und kleine Körper bekommen unterschiedliche Gewichtsverlagerungen. Der Pferdetrab berücksichtigt den vorhandenen Phasenfaktor 0,906. Die eigene Bewegung von Theo, Funkel und den Begleitern bleibt erhalten. Theos Ohren bewegen sich im Stand auf zwei Achsen weiter, während die Schrittphase ruht.

`update(actor, delta, ctx)` folgt der bestehenden Pose. Für Tiere verwendet der Treiber `pace`, `phase`, `clock`, `attack`, `lod`, `reduced` und `teleport`. Hinzu kommen bei gebundenen Individuen `entity_id`, `rival`, `rival_rank`, `scar`, `broken`, `mode` und `wound`. Nur der Treiber des Modells speichert diese Daten vorübergehend. Nach einem Körperwechsel oder vor dem Aushängen räumt `detach()` die Zusatzpose und den Markierungsknoten auf.

- Ein Schleim drückt sich vor dem Sprung zusammen, streckt sich beim Abheben und federt beim Anhalten gedämpft nach. Seine Breite folgt der Höhe annähernd volumenerhaltend. Bei einem Positionssprung verschwindet das Nachfedern sofort.
- Tiere verlagern den Schultergürtel und gleichen die Bewegung mit dem Kopf aus. Verletzte Vierbeiner entlasten ein Vorderbein. Die Fluchtpose beugt den Körper nach vorn und lässt den Kopf kurz zur Seite blicken. Der Ausschlag verringert sich mit der Entfernung. Am Höhepunkt des Angriffs bleibt die originale Angriffspose erhalten.
- Erst eine vorhandene Rivalenkennung aktiviert die Kerben. Die stabile Tierkennung legt die Seite fest. Der vorhandene Rang bestimmt die Zahl der Kerben von eins bis fünf. Ein eigener Shader projiziert eine helle Narbe oder eine Messingkante auf ein bereits vorhandenes Körperteil. Der Zusatzknoten teilt dessen unverändertes Mesh, hat eigene Parameter und wirft keinen weiteren Schatten. Das benötigt in der Nähe eine zusätzliche Oberflächendarstellung je sichtbarem Rivalen. Die Kennzeichnung schrumpft beim Entfernen und wird in der Ferne ausgeblendet. In reduzierter Qualität ist sie auf den Nahbereich begrenzt.

## Anschlüsse in der Testkopie

- `actors.gd` und `bestiary/base.gd` führen die Standardpose über den gemeinsamen Wegstreckentreiber aus. Die alten Zeitinkremente bleiben nur beim Betrieb außerhalb des Treibers aktiv.
- `fauna_link.gd` übergibt die vorhandenen Merkmale beim Binden, nach Treffern, nach einer Niederlage des Spielers, beim Formwechsel und bei geänderter Verhaltensart. Nur die bestehende Spiellogik bestätigt Niederlagen und Rettungen. Die zusätzlichen Kerben ändern weder die gespeicherten Werte noch den Zufallszustand, die Trefferfolge oder die Warnflächen.
- Das vorhandene Wildnismodul behandelt Farbvarianten, Wetter, Panzerbruch und Halsbewegung an separaten Modellteilen. Ausrüstung und Hände bleiben in den bestehenden Systemen.

## Prüfung unter Linux

Im Projektstamm der integrierten Testkopie mit einem leeren Testprofil starten.

```bash
work="$(mktemp -d /tmp/heimweg-813-beasts.XXXXXXXX)"
XDG_DATA_HOME="$work" XDG_CONFIG_HOME="$work/config" godot --headless --path game --script "$PWD/qa/figures813/beasts.gd"
```

Der dokumentierte Lauf unter Godot 4.8 Standard bestand 6.312 Prüfaussagen. Die Matrix erzeugt 100 Grundarten, 448 Nahrungsformen und 13 weitere Körper aus dem Spiel. Sie vergleicht Transformationszustände, kontrolliert die Wiederholung der Pose, die isolierte Darstellung und den Vorrang eines Treffers. Anschließend lädt der Test die reguläre Hauptszene mit Mondhain. Am ersten Morgen platziert die bestehende Erkundung bei Welt-Seed 77021 im Feuertiegel zwei Tauschleime. Ein Treffer durch die Kampffunktion verursacht eine Verletzung. Der Test meldet zuerst eine Rettung und danach eine echte Niederlage über die vorhandene Rivalenschnittstelle. Die Hauptszene speichert, wechselt zum Titel und lädt erneut. Kennung, Leben, Verletzung, Rang, Seite und Materialparameter der Kerben stimmen überein. Die Niederlagenmeldung wird im Test gezielt aufgerufen. Ein separater Test in `combat813.gd` prüft einen gegenseitigen Trefferaustausch mit dem Schlackendrachen. Der komplette Kampf bis zu einer Niederlage und die Sichtkontrolle auf der Zielhardware bleiben für die gemeinsame Abnahme offen.
