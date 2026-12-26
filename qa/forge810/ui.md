# Werkbank für HEIMWEG – 02

## Anschluss durch 01

Das Hauptspiel öffnet die Werkbank für das ausgewählte Muster oder eine konkrete Ausführung. Dafür wird der vollständige Textschlüssel benötigt, etwa `hw1_sword_0_0` oder `hw1_sword_0_0@mithril`. Bei einem Paketstück wird der öffentliche Schlüssel verwendet. Der bestehende Katalog und die normalen Rezepte bleiben erhalten.

1. `forge.init_state(saved, context)` mit dem aktuellen Stand aufrufen und das Ergebnis auf `ok` prüfen. Bei einem Fehler den Originalstand erhalten.
2. Die Werkbank als letztes Kind eines bildschirmfüllenden HUD-Controls einhängen. Solange das Fenster geöffnet ist, sperrt 01 eigene globale Eingaben und Spielaktionen. Bei pausiertem Spiel muss der HUD-Zweig weiter Eingaben verarbeiten.
3. Die Signale einmal verbinden, dann `setup` aufrufen. Dieses Beispiel zeigt die Aufrufe im zentralen Controller. Die beiden Signalempfänger stellt 01 bereit.

```gdscript
var bench = preload("res://forge810/workbench.gd").new()
hud.add_child(bench)
bench.submitted.connect(_on_forge_submitted)
bench.closed.connect(_on_forge_closed)
bench.setup(forge, full_key)
```

- `submitted(plan)` übergibt eine Kopie des vollständigen Plans. Das Fenster blockiert weitere Aufträge bis zur Rückmeldung. Für `salvage` wird dieses Signal erst nach dem gesonderten Bestätigungsklick gesendet.
- 01 prüft den Auftrag mit `forge.stage_transaction(plan, live_saved, live_context, confirm_salvage)` erneut. Die letzte Angabe darf nur bei einem ausdrücklich bestätigten Einschmelzauftrag wahr sein. Das Ergebnis enthält einen Vorschlag für die zentrale Transaktion. Bei noch aktuellem Stand übernimmt 01 alle Änderungen gemeinsam und genau einmal. Dazu gehören die Kosten, die Besitzverwaltung, das Exemplar und der neue Teilstand. Die Fensterlogik führt keine Buchung durch.
- Nach Abschluss ruft 01 einmal `bench.show_result(true)` oder `bench.show_result(false, grund)` auf. Bei einer Ablehnung den Dienst vorher mit dem aktuellen Stand synchronisieren. Das Fenster zeigt die Meldung und aktualisiert die Vorschau. Bei Erfolg blendet es sich aus und sendet `closed`.
- `closed` wird auch beim Schließen ohne Auftrag gesendet. 01 gibt die Eingabe wieder frei und kann das Fenster entfernen oder mit `setup` erneut öffnen.

## Bedienung

Die linke Spalte vergleicht Werte und zeigt das individuelle Bild. Die Pfeile geben die Zahlenrichtung an. Türkis markiert die Verbesserung, auch bei einer kürzeren Angriffspause. In der Mitte stehen die Bauteile mit Suche, Seiten und Vorratsfilter. Der Vorrat berücksichtigt Reservierungen anderer Bauteile des Entwurfs. Rechts wechselt ein Klick auf eine Zeile direkt zum gewünschten Bauteil. Bei einer Ausführung mit festem Werkstoff bleibt dieser gesperrt. Bereits verbaute, unveränderte Materialien haben keinen neuen Bedarf.

Die Gesamtsumme umfasst erlaubte Zukäufe. Bei mehreren Werkstoffen zeigt der Hinweis unter der Summe beim Überfahren die Einzelposten. Stufe 2 erfordert einen bewussten Klick. Nach einer Änderung des Entwurfs wird die Zustimmung zurückgesetzt. Bei mehreren Hinderungsgründen zeigt der Hinweis in der Fußzeile die vollständige Liste. Lange Namen lassen sich am Vorschaubild nachlesen.

Unter **Optik** werden eigene passende Vorlagen angeboten. **Original** entfernt die Übertragung im Entwurf. Leere Namensfelder behalten beim Umschmieden die bisherige Eintragung. Unter **Einschmelzen** erscheint das Original aus dem Besitz. Der zweite Klick liegt absichtlich an einer anderen Stelle, damit ein Doppelklick den Auftrag abbricht. Escape leert zuerst eine aktive Suche, kehrt aus den Nebenansichten zu den Bauteilen zurück oder schließt das Fenster.

## Prüfung

Nach dem regulären Import der Ressourcen im Projektstamm ausführen. Die Prüfung erstellt eine eigene Werkbank im Szenenbaum, verwendet das reale Arsenal und sendet Mausereignisse an den Viewport. Sie schreibt keinen Spielstand. Getestet werden unter anderem Herstellung, Stufe-2-Zustimmung, Optik, Umschmieden, Schutz und Bestätigung beim Einschmelzen sowie Vorschauen für je ein Grundmuster aus allen 35 Ausrüstungsarten. Die Prüfung umfasst vier Fenstergrößen einschließlich Armbrust und Repeater mit je sechs Bauteilen.

```bash
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --script "$PWD/qa/forge810/ui_test.gd"
```

Für ein natives Bild auf einem Rechner mit grafischer Sitzung das Ausgabeverzeichnis angeben. Der Schalter erstellt `Werkbank.png` aus dem echten Godot-Viewport während der Prüfung. Die Aufnahme zeigt die isolierte Integration mit Beispieldaten.

```bash
export FORGE_CAPTURE_DIR="$(mktemp -d)"
XDG_DATA_HOME="$(mktemp -d)" godot --path game --resolution 1280x720 --script "$PWD/qa/forge810/ui_test.gd" -- --capture
```

Die automatischen Prüfungen messen Überlappungen, Einpassung und Textbreiten der verwendeten Fälle. Längere dynamische Bezeichnungen erhalten bei Bedarf Auslassungspunkte. Die Prüfung des endgültigen HUD, des Fokus bei einem Controller sowie der Darstellung unter Windows und Linux mit aktivem Renderer bleibt bei der gemeinsamen Integration.
