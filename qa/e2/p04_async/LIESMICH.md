# P04 · Asynchrones Laden und Rückweg nach Prozessneustart

**Private Prüfung der Hauptentwicklung · 0.8.16 E2 · Godot 4.8 Standard · Linux ohne Grafikfenster**

```bash
bash p04_async.sh /pfad/zu/0.8.15 /pfad/zu/0.8.16-E2
```

Der erste Parameter bezeichnet den Projektordner mit dem unveränderten 0.8.15-Spiel. Im zweiten Ordner liegen die private 0.8.16 mit den beiden Originalmodulen A05/A06, der aktuelle Lader `game/wege_e2/vorlauf.gd`, `zellen.json` und der Profilgenerator `qa/migration816.gd`. Es werden ausschließlich isolierte Projektkopien unter Linux mit eigenen temporären Nutzerdaten verwendet. Benötigt werden Bash, tar, sha256sum und godot im Suchpfad. Die beiden ursprünglichen Testprofile, ihre Sicherungen und ihre vier Kopien werden abschließend mit SHA-256 verglichen.

## Was geschieht

1. Der Originalcode von 0.8.15 erzeugt einen Eigentümer mit einer befüllten Haustruhe und 12.345 Kupfer sowie einen zweiten Spielstand ohne Haus und mit 9.999 Kupfer.
2. **Prozess „out“** lädt die kopierten Altprofile in der Kampagne. Parallel läuft in einer getrennten Physikwelt die Ortsprobe. Die Testfigur beginnt am Wegehaus A05 und folgt dem E2-Weg über P04, die Markthalle, den Vorplatz in Kleehagen und die Treppe bis zum Fenster über der Werkstatt. Die tatsächliche 3D-Kollision wird an beiden Stockwerken geprüft. Die E-Taste ruft zweimal die kostenlose Besichtigung auf.
3. Der Spielcode speichert die Kampagne. Nur die Testhülle schreibt zusätzlich pro Slot eine temporäre Positionsdatei mit der gemessenen Kapselposition, den erwarteten Vergleichswerten und einem SHA-256-Abgleich zum zugehörigen Kampagnenstand. Beide Ortsproben und alle Zellinstanzen werden freigegeben. Der Prozess endet.
4. **Prozess „back“** liest die beiden Spielstände und die zugehörigen Prüfdateien neu ein. Die Ortsprobe lädt den Ort rund um die Prüfposition mit dem asynchronen Lader neu. Sie prüft die Lage binnen 2 cm und den Text noch zweimal, dann geht die Kapsel auf dem umgekehrten Weg zum Wegehaus zurück. Der Kampagnenatlas zeigt abschließend A05. Es werden unter anderem Kupfer, Hausschlüssel, Truheninhalt, Miete, Karten, Ausrüstung, Aufgaben, Zeit und Kampagnenposition verglichen.

## Abgrenzung

Der Kampagnenspielstand behält die ursprüngliche Kampagnenposition. Der Wiedereinstieg am Fenster nutzt ausschließlich die zusätzliche temporäre Prüfdatei. Dieses Verhalten ist keine eingebaute Kampagnenfunktion. Es wird kein eigenes Feld im Spielstand gespeichert. Die Prüfung umfasst keine Fahrt mit Wagen, keinen Weg von oder zur Altstadt und keine Torfreigabe. Bei der beschleunigten Simulation werden je nach Umgebung bis zu zehn Aufrufe von `ort_e1.move` pro Ladezyklus gebündelt. Die gemessenen Warteschritte betreffen Abfragen des Laders nach der anfänglichen Ortsabdeckung. Sie entsprechen keiner realen Echtzeit oder Framerate. Kein Gebiet wird als Vollregion geladen.

## Ergebnis vom 26. Dezember 2026

34 Prüfungen bei der Erzeugung der Altprofile, 636 auf dem Hinweg und 638 auf dem Rückweg bestanden. Die genaue Anzahl kann mit der Zahl gleichzeitig geladener Kacheln variieren. Beide Profile überquerten P04 auf dem Hin- und Rückweg. Der Gesamtweg beider Profile betrug rund 44 km. Die neu eingelesene Position am Fenster war in beiden Fällen lokal X −649, Y 27,00084 und Z −1518. Die Kampagnenpositionen blieben erhalten. Alle acht Profil- und Sicherungsdateien der 0.8.15 einschließlich der Kopien stimmten im SHA-256-Vergleich überein.

In diesem Lauf waren gleichzeitig bis zu zwölf Zellwurzeln und bis zu fünf Ladeaufträge registriert. Nach der initialen Ortsabdeckung gab es beim Hinweg 75 zusätzliche Warteschritte des Laders, beim Rückweg keinen. Diese Werte hängen von der jeweiligen Last und dem zeitlichen Ablauf ab. Die vollständige Konsolenausgabe mit den Prüfsummen von Lader und Zellindex steht in `ERGEBNIS.txt`.
