# Heimweg 0.8.16 · Osttor nach Kleehagen

**Privat** · [Reise starten und zurückkehren](OSTTOR.md) · Draußen in Aurecanto **Strg + K** drücken. Die folgenden älteren Hinweise zu Atlas und Grenzproben beschreiben eigene Testmodi.

# Heimweg 0.8.16 · Arvenna E2 Wege

**Privater Teststand vom 26. Dezember 2026.** Der Atlas enthält zwölf Gebiete und zwanzig Grenzpaare. P04, P14 und P20 bieten jeweils 600 Meter zum Ausprobieren. Die weiteren 17 Paare haben je 40 Meter Teststrecke im gemeinsamen Rohbau. Die Oststraße ist separat im Hauptspiel geöffnet. Die weitgehend leeren Straßen zeigen den Baustand der Gebiete.

## Die erste Fahrt

1. Entpacke die Ausgabe in einen eigenen Ordner. Lass Heimweg.pck neben dem Programm. Starte unter Windows Heimweg.exe oder unter Linux Heimweg.x86_64. Die Windows-Datei ist unsigniert.
2. Lade einen Spielstand. Fehlt dir die Weltkarte, schreib sie in der Gildenhalle am Kartentisch neben Mira mit **E** kostenlos ab. Schließe die Menüs.
3. Öffne den Atlas mit **Strg + G**. Wähle **A05 Aurecanto**, dann mit den Pfeilen **P14 · Kranichmark** und **E2 prüfen**. P04 führt nach Kleehagen. P20 ist eine eigene Strecke Richtung Kranichmark.
4. Du beginnst 20 m vor der Grenze. Für die ganze Strecke drücke **Pos1** und dann **C** für den Wagen. Halte **W** zum Fahren, **Shift** beschleunigt. Die Leiste unten markiert die gesamte Strecke und ihre Mitte. Sobald du die Grenze überquerst, erscheint der Name des Nachbargebiets. Mit **R** kannst du Regen ausprobieren. Mit **Esc** kommst du zum Atlas und zu deiner laufenden Partie zurück.

| Taste | Funktion in der Grenzprobe |
|---|---|
| W / S | Vorwärts und rückwärts auf der Trasse |
| A / D | Zu Fuß seitlich gehen |
| C | Zwischen Fußprobe und Prüfwagen wechseln, zurück in die Straßenmitte |
| Rechte Maustaste ziehen | Umschauen |
| N / R | Licht wechseln oder Regen testen. Das Wetter deiner Partie bleibt erhalten. |
| Shift | Schneller gehen oder fahren |
| F3 | Bildzeiten, höchste Laderzeit, Zellwechsel und Wartezyklen anzeigen |
| F4 | Zwischen voller Auflösung und 75 % je Achse ohne Schatten umschalten. Nur in der Probe. |
| F5 / F9 | Prüfposition ablegen oder wieder laden, getrennt nach Spielplatz, Übergang und Startseite |
| Pos1 | Zurück an den Streckenanfang, bei den langen Strecken 300 m vor der Grenze |
| Esc | Zurück zum Atlas |

**Planmodell** öffnet die frühere Vermessung. Über den **E1-Knopf** besuchst du die bisherigen Ortsproben. In A06 kannst du oben am Fenster die Wohnung kostenlos ansehen. Die lange Wanderung vom Wegehaus über P04 bis zur Wohnung ist jetzt auch im Hauptspiel möglich. Im Atlas spielt man jeweils den Grenzabschnitt. Die E2-Probe zahlt keine Belohnung aus und verbraucht weder Reisezeit noch Geld. Sie verschiebt den Helden im normalen Spiel nicht.

## Wenn es ruckelt

F3 zeigt nach den ersten 15 Bildern die mittlere Bildzeit und p95 über bis zu 120 Bilder. Bei 16,7 ms pro Bild sind rund 60 Bilder pro Sekunde möglich. p95 bedeutet, dass 95 Prozent der erfassten Bilder höchstens diese Zeit brauchten. Das Maximum läuft seit dem Einschalten oder der letzten Größenänderung mit. Die Laderzeit ist nur ein Teil der Arbeit. Wartezyklen zählen angehaltene Schritte wegen noch fehlender Zellen.

Fahre P14 einmal mit und einmal ohne F4. Vergleiche denselben Abschnitt und dieselbe Blickrichtung. In der kleinen Ansicht werden nur die 3D-Auflösung und die Schatten der Probe verändert. Die Schrift bleibt scharf. F3 aus und wieder an setzt die Bildmessung zurück. Beim Laden wird die erste Darstellung von Schildern und Niederschlag vorgezogen. Der Start kann dadurch etwas länger dauern.

## Spielstände

Diese Testfassung nutzt dieselben privaten Speicherplätze wie der bisherige E2-Stand. Sie verwendet `heimweg_e2_0816_N.sav` und Sicherungen. Fehlt ein eigener Stand, liest er nach Möglichkeit einen passenden E1-Stand, davor angelegte 0.8.16-Stände oder ältere kompatible Stände. Reguläre Speicherplätze und E1 bleiben beim Speichern unangetastet. Wie immer vor einem Alphatest den Profilordner sichern. F5 und F9 gelten hier ausschließlich für die getrennte Prüfposition.

## Wo noch Arbeit ansteht

In Kesselbrück ist der Kesselrand im E2-Rohbau unsicher. Betrete ihn im Editor nur als Test. Die vier alten Zugänge von Aurecanto und der Feuertiegel bleiben gesperrt. Nebenstraßen, Küsten, Gefälle und vollständige Wagenfahrten mit Zugtier benötigen weitere Prüfungen. Die bisherigen Figuren sind enthalten. Die neue Arbeit an Held, Elske und Falk ist separat beauftragt.

Die technische Dokumentation samt Messreihen, Bildern und Wiederholungstests liegt im Quellpaket unter `integration/wege`, `integration/e2` und `qa/e2`. Die Softwaregrafik der Testmaschine erlaubt keine Aussage zur Leistung auf einer RTX 3070.
