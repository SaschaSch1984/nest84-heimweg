# Osttor · Prüfbericht 0.8.16

**Privater Stand vom 26. Dezember 2026** · Godot 4.8 Standard, Linux x86_64. Die [Bedienung](../../OSTTOR.md) gilt für die Kampagne. Alle Tests nutzen getrennte Testprofile.

![Laufende Partie mit Theo auf der Oststraße](Oststrasse.png)

## Was geprüft wurde

| Prüfung | Befund | Beleg |
|---|---|---|
| Durchgehende Kampagne | Südweg → Windpass → A05 → P04 → A06 → Fenster → Südweg. 18.638 Logikschritte. Unveränderte Welt-, Helden-, Kamera- und Theo-Instanz. Kein Raumwechsel und kein Lademenü. Ziel 1,59 m vom Start. | [Rundgang](Rundgang.log) |
| Bewegung und Wetter | Pause, Seitenbegrenzung, Vor- und Rückschritt. Bei der Grenze zweimal umgedreht. Testwetter ab Wegehaus auf Regen gesetzt. Niederschlag am Fenster aus. Kein wartender Schritt bei einem Physiktakt je Straßenschritt. | [Testablauf](../../qa/ost/reise.gd) |
| Neustart im Export | Zwei unabhängige Godot-Prozesse auf dem Linux-PCK. Am Fenster speichern, laden, E erneut betätigen, R und heimlaufen. Station, Theo und Ausgangspunkt rekonstruiert. Besichtigung ohne Preis oder Hausübergang. Höchstens 12 Zellen gleichzeitig beim Hinlauf. | [Neustart](Neustart.log) |
| Theo | Auf der gesamten Runde einschließlich Stadtweg maximal 1,65 m Abstand. Der Test setzt eine bereits erfüllte Suchquest im Testprofil voraus. Zusätzlich getrennte Prüfungen mit und ohne gefundenen Hund, laufendem Streifzug, Halsband und Rucksack. | [Schutztest](../../qa/ost/theo/schutz.log) und [Bewegung](../../qa/ost/theo/test.log) |
| Weggeometrie | 6 durchgehende separate Kapselläufe auf Mitte, linkem und rechtem Rand, jeweils in beide Richtungen. Maximal 9,08 mm Höhenfehler. Test der konkreten Torzelle einschließlich Sperrbalken. | [Achse](../../qa/ost/achse/LIESMICH.md) und [Tor](../../qa/ost/tor/windpass.log) |
| Atlas | Alle 20 Grenzpaare unabhängig vom neuen Kampagnenweg. Die übrigen Übergänge bleiben im Testmodus. | [Protokoll](Atlas.log) |
| Grafik | Native Linux-Datei im Menü gestartet. Das exportierte Spielpaket in Godot unter Linux mit X11, OpenGL Compatibility und Mesa llvmpipe bei 960 × 540 ab Straßenmeter 3250 aus Testspielstand geladen. 48 von 48 Bewegungsbildern mit Fortschritt, kein Warten auf die nächste Zelle. | [Linux](Linux.log) und [OpenGL](OpenGL.log) |

Der komplette Kampagnenlauf ist ein automatisierter Logik- und Physiktest. Er ruft die normale Spielschleife mit 1/15 s pro Schritt und beschleunigtem Marschtempo auf. Beim Stadtweg werden mehrere Schritte je Physiktakt gebündelt. Die sichtbaren Stichproben starten aus speziell angelegten Speicherständen. Sie sind keine vollständige Videoaufzeichnung der Reise. Im exportierten GL-Prüflauf aus dem separaten Arbeitsordner wurden keine externen Pakete geladen. Beim nativen Linux-Start sowie den regulären Kampagnenläufen war Mondhain dabei. Beide ZIPs liefern es mit. Die gepackten Spieldaten sind auf beiden Plattformen bytegleich. Die [Prüfsummen](Packs.sha256) belegen das, die [Archivliste](Downloads.txt) nennt Größe und Hash der Desktop-Downloads.

## Grenzen und Auffälligkeiten

- Frühe Tests deckten eine Kollision mit einer Godot-Klassenbezeichnung, einen Typfehler der HUD-Schaltflächen und eine falsche Bodenanforderung beim Laden kurz hinter dem Tor auf. Die Korrektur nutzt den Stadtboden bis X 1024. Am Übergang zählen danach die tatsächlich geladenen Zellen.
- Ein früherer künstlicher Stresstest mit acht Bewegungsaufrufen je Physiktakt wartete 21 Aufrufe auf die nächste Zelle. Die Sperre verhindert das Betreten fehlender Böden. Zeitbedarf und Ruckler hängen vom Gerät ab. Mehrere große Fensterläufe in der Testumgebung wurden unter Speicherlast beendet. Deshalb sind die bestätigten GL-Läufe kurze Ausschnitte mit kleinerer Auflösung. Keine Windows-, RTX- oder stabile FPS-Aussage.
- Die Spielfigur geht auf einer vermessenen Achse mit seitlichem Spielraum und Bodenstrahlen. Die separate Prüfkapsel ist kein frei steuerbarer Charakter außerhalb der Straße. Ein Prüfwagen an der Tornaht ersetzt keine Kutschenabnahme. Eine tiefe, direkt schleifende Wagenbox stieß am Pflaster an.
- Die aus der Landschaft wiederverwendeten Bäume, Wegränder und der Horizont sind Kulisse. Die achsengebundene Führung pausiert Kämpfe außerhalb des Stadtwegs. Ein voll bespielbares Dorf und das Hafenbecken sind weitere Aufgaben.

## Übergabe für 01

Der Ausgangsstand war Heimweg-0.8.16-E2-Wege-Godot.zip mit SHA-256 `820d099a2e3da28b3367236ea5d89d1b13887ef3567eefd79728831227da837d`. An den 20.172 Dateien der zwölf regionalen Bauverzeichnisse wurde nichts geändert. Das [Manifest](../e2/Module.sha256) ist gegen die zwölf E2-Module geprüft. Es gibt keine Änderung der Regionsverträge und keine allgemeine Freigabe über gate_ready.

- `game/ost/reise.gd` steuert Kampagne, Eingaben, Speichern, Kamera und HUD. `s.ost816` enthält nur während der Reise v1 mit Station, Seite, Richtung und Rückkehrziel. Die alte Position bleibt als sichere Rückfallebene auf der Stadtseite. Laden beginnt im Stand bei Normaltempo. 8-MiB-Grenze und bisherige Sicherungskette bleiben erhalten.
- `game/ost/osttor.gd` schließt die Höhen an und löst den geprüften Sperrbalken ausschließlich aus einer frischen Kampagneninstanz. Der optionale Aufruf in `game/wege_e2/vorlauf.gd` wird im Atlas nicht gesetzt. Keine parallele Vollregion. `game/ost/achse.gd`, `achse.json`, `theo.gd` und `zubringer.gd` teilen sich die Strecke. Die Geometrieprotokolle der Teilprüfung entstanden vor der Ergänzung des optionalen Laderaufrufs. Die vollständige Reise prüft diesen Aufruf.
- Für spätere Regionsänderungen die Achse neu prüfen. `saum.gd`, `ferne.gd` und `boden.gdshader` sind von der Physik getrennt. Bei Übernahme ausgearbeiteter E3-Wegränder die provisorische Bepflanzung ablösen. Kleehagens lokaler Bewohner und der Lesezugriff verwenden das bestehende A06-Skript.

## Tests wiederholen

Aus dem entpackten Godot-Projekt unter Linux mit Godot 4.8, Bash und Python 3. Die Fensteraufnahme braucht eine X11-Anzeige. Die einzelnen Befehle nacheinander ausführen.

```bash
godot --headless --path game --editor --import
python3 scripts/check-baseline.py
bash qa/ost/test.sh "" continuous
bash qa/ost/test.sh
bash qa/ost/theo/run.sh schutz
bash qa/ost/tor/test.sh
bash qa/ost/achse/test.sh
bash qa/e2/test.sh
OST_D=3250 OST_FRAMES=48 OST_SIZE=960x540 bash qa/ost/stellung/run.sh /tmp/ost-aufnahme
```

Für den Export kann `qa/ost/test.sh` den absoluten PCK-Pfad als erstes und `qa/ost/stellung/run.sh` ihn als zweites Argument erhalten.

## Sichtprobe in Kleehagen

Die [Aufnahme vor der Wohnungstür](Vor_der_Tuer.png) stammt aus dem [Lauf ab Meter 15.777](Treppe.log). Für diese Stichprobe wurde das Windows-PCK mit Godot 4.8 unter Linux geladen. Auf dem Weg vom Platz über die Treppe zum oberen Podest erreichten alle 100 gerenderten Bewegungsschritte eine neue Position. Der Höhenwechsel ging von 23,99 m auf 27 m. Der erste Steuerimpuls in diesen GL-Proben geht an den regulären G-Befehl. Die Tests stellen keinen nativen Windows-Start dar.

Ein zweiter [Teststand im Zimmer](Zimmer.log) am exakten Endpunkt zeigt [den Helden und Theo auf der oberen Etage](Zimmer.png). Das Zimmer und der Blick aus dem Fenster benötigen noch die regionale Ausgestaltung. Die Ansicht zeigt die einfache Möblierung des E2-Standes.
