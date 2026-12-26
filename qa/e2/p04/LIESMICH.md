# P04 · Kampagnenprüfung mit separater E2-Ortsprobe

In einer Linux-Umgebung mit Godot 4.8 Standard und den beiden ausgepackten Projektwurzeln ausführen. Die erste Wurzel enthält das unveränderte Spiel 0.8.15. Die zweite enthält die private 0.8.16 E1 mit den unveränderten E2-Modulen A05 und A06 und den E1-Prüfskripten.

```bash
bash p04.sh /pfad/zu/0.8.15 /pfad/zu/0.8.16-E2
```

Der Lauf erzeugt alte Profile und Sicherungen aus dem 0.8.15-Spielcode. Der Eigentümer hat eine befüllte Haustruhe und 12.345 Kupfer, das zweite Profil weder Haus noch Schlüssel und 9.999 Kupfer. Nur in einem temporären Verzeichnis angelegte Profilkopien werden in 0.8.16 geöffnet. Das Skript kontrolliert Dateien, Sicherungen und Kopien der Altprofile per SHA-256. Die Kampagne schreibt in ihre eigenen privaten 0.8.16-Plätze.

Die Probe verwendet eine eigene Physikwelt. Die Kampagne bleibt am Ausgangsort. Die 1,80 m hohe Kapsel folgt mit den bestehenden Bewegungs- und Leseverfahren aus `ort_e1.gd` den beiden E2-Wegeverläufen. Los geht es direkt am Wegehaus in A05, nicht in der Altstadt. A05 und A06 teilen ein Bezugssystem mit dem Ursprung von A06. Die Rasterindizes bleiben global. Das Skript findet die Originalzellen über die jeweilige `inhalt.json`, lädt ein synchrones 3×3-Fenster und hängt sie ohne vollständige Region ein. An der gemeinsamen Grenze können mehrere verschiedene Szenen im selben Rasterfeld liegen. Nach der Prüfung jeder Etappe werden nicht mehr benötigte Zellen entfernt.

Es geht über P04 zur Markthalle, zum Vorplatz und hinauf zum Fenster in Kleehagen. Die obere und untere Bodenhöhe werden getrennt angefragt. Die E-Taste wird zweimal betätigt. Der echte Kampagnenstand wird am Testzeitpunkt gespeichert und in derselben Spielsitzung erneut geladen. Die Prüfung wiederholt beide Abfragen und kehrt über die Markthalle und P04 zum Wegehaus zurück. Der Atlas wird wieder auf A05 gestellt. Verglichen werden unter anderem Geld, Zugang zum Haus, Ausrüstung, Truhe, Karten, Miete, Questdaten, Zeit und ursprüngliche Kampagnenposition.

**Prüfgrenze.** Die Position der separaten Besucherkapsel bleibt während des Neuladens der Kampagne im Arbeitsspeicher. Ein Wiedereinstieg in der Wohnung nach Prozessende ist damit offen. Die Route benutzt gebündelte Bewegungsaufrufe und außerhalb der Orte bis zu 24 m/s. Sie belegt weder Spielzeit noch Bildrate. Es wurden weder ein Wagen noch der asynchrone Spiellader oder andere Ausfahrten getestet. Die Untersuchung setzt kein `gate_ready`.

## Gemessen am 26. Dezember 2026

Unter Godot 4.8 Standard auf Linux ohne Grafikfenster bestanden die 34 Prüfungen zur Herstellung der Altprofile und 1.916 Prüfungen einschließlich der laufenden Zellkontrollen. Die beiden Testpersonen bewältigten zusammen 44.000,07 m simulierten 3D-Weg mit vier P04-Überquerungen, 182 Fensteraufbauten einschließlich Start und höchstens zwölf gleichzeitig gehaltenen Zellszenen. Die Unter- und Obergeschossprüfung sowie beide kostenlosen Besichtigungen vor und nach dem Laden waren erfolgreich. Beide Geldstände blieben erhalten. Alle acht Altdateien einschließlich der vier Testkopien blieben bytegleich. Das vollständige Schlussprotokoll liegt in `ERGEBNIS.txt`.

Beim ersten Versuch übernahm eine Projektkopie einen noch unvollständigen Importcache. Der aktuelle Starter nimmt den Cache aus und importiert in frischen Kopien. Eine zusätzliche Höhenprüfung im frühen Test verwendete ein leeres SubViewport-Feld. Sie liest jetzt direkt die Physikwelt der Testfigur. Der Starter verwirft auch Läufe, die trotz einer erfolgreichen Abschlusszählung Godot-Fehlermeldungen enthalten.
