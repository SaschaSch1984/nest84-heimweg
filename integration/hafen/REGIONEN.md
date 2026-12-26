# Arvenna · Entscheidung für Sakura und die zwölf Gebietschats

Privater Westkai-Stand auf 0.8.16 Osttor. **A02 P0 abgenommen, E3-Innenausbau für Kesselbrück freigegeben.** Die elf übrigen E3-Innenstände sind übernommen. Alle zwölf Gebiete dürfen innen weiterarbeiten. Wege über Gebietsgrenzen, Interaktionen mit Inventar oder Spielständen und die Reisefreigabe bleiben bei 01. Keine neue Kampagnenroute durch diese Prüfung.

## Prioritäten und nächste örtliche Prüfung

| Gebiet | Befund von 01 | Nächster Schritt im bestehenden Chat |
|---|---|---|
| A02 Kesselbrück | 72/72 Kapselläufe. Der alte Anlauf stoppt bei Z −0,881. Die 21 leeren Strahlen am Vertragsanker gehören zum Wasserfall. | Oberen Westkopf aus `ort_e1.gd` freihalten. Einstieg lokal (−162 / 48,08 / 56), Welt (10590 / 48,08 / −9160). Nach Deko bei Dämmerung beide Ebenen, Brüstungen und Anlauf mit entladener Mittelzelle prüfen. |
| A12 Ostkap | Hafen auf 10 m mit Schwerkraft in beide Richtungen frei. Die direkte Schubprobe ab lokal (1807 / 1 / 1664) bleibt 9,23 m, zurück 4,93 m vor dem Ziel. | A12 und 01 prüfen die 10-cm-Schübe mit 6 cm Absenkung in `qa/hafen/regionen.gd` gegen die Collider der Zelle 143/45. Vorher kein Wagenverkehr im Hafen. Ruinensperre Z 5778,17 erhalten. |
| A07 Rabenfurt | Nach 44 Fußläufen ohne Bodenverlust am südlichen Tor 0,582 m Zielabweichung bei konstantem Schritt, unter 1 mm mit absoluten Zwischenzielen. | Für Arbeitswege absolute Wegpunkte anpeilen. Test vom Markt zum Südtor und zurück mit Pausen. 01 prüft die zentrale Wegsteuerung. |
| A08 Graustein | P06 hat je Fußrichtung 25 Einzelstrahlen mit vier gültigen Stützpunkten. P17 insgesamt sechs. Beide Kapselrichtungen halten. | A08 und A07 prüfen die Dreiecke an der Mittellinie in Weltkoordinaten, getrennt von den freien Küstenrändern. |
| A01 Hellerbucht | Am exakten Rand P01 allein 0/9, Gegenstück 9/9. P10 allein 4/9, A05 5/9. Zusammen jeweils 9/9. | Randvertrag halten, P10 mit A05 in 5-mm- und 4-m-Abständen wiederholen. Keine doppelte Bodenplatte. |
| A03 Grauwehr | 147/147 Ortspunkte, Zielwege frei. | Träger zwischen Bergweide und Lager zuerst auf den Ortswegen testen. |
| A04 Dornwacht | Waldkorridor bei Y 37 je Richtung 0/61 Treffer, 6-m-Box frei. | Förster, Holzfäller oder Sammler seitlich pausieren lassen. Korridor mit gefülltem Holzplatz erneut prüfen. |
| A05 Aurecanto | Neun gekoppelte Zellen, eine Nela, vier Altstadtsperren im Rohbau. Cindaro-Gassen frei. | Hafen und Osttor bleiben zentral bei 01. Arbeitswege im Landesinneren ausarbeiten. Keine neue Nela, keine Änderung am Feuertiegel. |
| A06 Kleehagen | Vier lokale Besichtigungen ohne dauerhafte Änderung in zwei Prozessen. Ebenen 23,99 und 27 m getrennt. | Lieferwege von Mühle zur Markthalle, Zugang zum Wohnungsfenster auch abends prüfen. |
| A09 Kranichmark | 245/245 Ortsstrahlen, P14 und P20 einzeln befahren. | Marktstände mit beiden Zufahrten prüfen, keine Vermischung der Tore. |
| A10 Serevia | 84/84 Geländerstrahlen, 42/42 Stopps. | Sammler am Teich nur landseitig platzieren, Wasseraktionen bei 01 belassen. |
| A11 Südklippen | P09 auf beiden Seiten je 81/81, Y 26. Vier geladene Teilzellen zeigen Kies #d6b780 und Bankett #82915b im Material. | Belag mit A12 beibehalten, als Nächstes Seitenlicht und Laternen am Übergang im Fenster kontrollieren. |

## Prüfumfang und Grenzen

- Die 20.172 E2-Prüfsummen stimmten vor dem Einspielen. Elf E3-Deltas mit 189 Dateien und separat zehn A02-Dateien wurden mit Paket- und Einzelprüfsummen, CRC, Pfadgrenzen und den Vorversionen aus E2 und Osttor abgeglichen. 104 Ersetzungen und 95 neue Dateien. Eine Ersetzung betrifft die bereits im Quellpaket enthaltene `a01_bucht.tscn` außerhalb der 20.172 E2-Einträge. `regionen.json` nennt unter `files` je Projektpfad `base` (null bei Neuzugang) und `delta` in SHA-256. Die Liste in `integration/e2` bleibt historisch.
- 20.268 finale Modulprüfsummen, alle zwölf unveränderten Verträge, 18.433 registrierte Zellen, beide Katalogvarianten und CSV-Importschutz geprüft. 45 Ortsanker jeweils zweimal geladen, 2.184 von 2.205 Bodenstrahlen je Runde. Aurecanto selbst bleibt zentral. A02 zusätzlich zweimal 81/81 am Wartepunkt drei Meter westlich vom Einstieg, vier 74-m-Läufe und zwei 68-m-Läufe ab dem vorhandenen Einstieg ohne Kontaktverlust.
- Im gemeinsamen Lader 20 Nahtabschnitte je 40 m, je zwei Richtungen zu Fuß, mit kinematischem Prüfwagen und mit Schwerkraft. 120 erfolgreiche Durchläufe. 320 Zellinstanzen wieder entladen. 56 fehlende Einzelstrahlen im Fahrtest hatten jeweils alle vier unmittelbaren Stützpunkte. Am P06-Rand trifft A07 lokal 9/9, global isoliert 0/9, 5 mm innen 9/9. Die gemeinsamen Tests ersetzen keine Freigabe ganzer Straßen oder freier Inselreisen.
- Linux, Godot 4.8 headless. Wiederholung nach Erstimport mit `bash qa/hafen/regionen.sh`. Einzelläufe in `Regionen-Test.txt`. Bei der Erstprüfung wurde für die Nahtprobe allein der erlaubte temporäre Profilpfad in einer Arbeitskopie angepasst. Das Skript zur Wiederholung legt den vom Original geforderten Testpfad an. P04 hier als Naht mit Prüfposition und isolierter Besichtigung, keine Kampagnenmigration. Keine Fenster-, Windows-, GPU- oder Leistungsaussage.
