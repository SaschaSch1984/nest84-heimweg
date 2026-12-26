# A07 Rabenfurt · Innenausbau E3

Privates Delta zur Abnahme durch 01 über Sakura, HEIMWEG-SAKURA-POST-E2-2612-ABNAHME. Auf Heimweg-0.8.16-E2-Godot.zip ab Projektwurzel anwenden. Basis 85.208.930 Byte, SHA-256 `ddcf76540f7af305bac6ad8dfb45c2224a16d9e0e8093f93bcc8cb843f194540`. region.json unverändert, SHA-256 `b01c99f03056ffb6dc288e1bef0ec04b58751012ea0be144b333d4bf3e62b76a`.

## Änderungen im Inneren

Steinfurt hat getrennte Hinweise für Bohlen und Wagen, helle Randsteine und verschnürte Post. Am Speicher markieren Messingbeschläge den Westzugang. Maren steht am Schalter mit Ablagefächern und offenem Buch. Am Südportal der Versunkenen Krone sitzen drei goldene Spitzen über dem verwitterten Stein. Rabenfurt hat zweifarbige Pflasterbänder auf dem Markt, Fensterriegel, Läden, Dachstufen, Kamine und Stadtfarben. Die Ergänzungen nutzen eigene Godot-Geometrie. Dekor wird pro betroffener Zelle als MultiMesh zusammengefasst und auf die Zellgrenzen beschnitten. Sichtweite 145 m. Die Grundgebäude bleiben erhalten. T schaltet die Dämmerung in der Ortsprobe.

Im ersten Boxtest berührte die 6-m-Box beidseitig die Wassersperre. Die östliche Stegsperre ragte 1 m auf die Bohlen. a07_fluss1 und a07_fluss2 sind in inhalt.json auf die Deckkante und beidseits 4 cm Furtauflage korrigiert. Die Fahrspur bleibt 6 m breit, die tragende Platte misst 6,08 m. Keine weiteren Blockänderungen. Sämtliche Zellenszenen, Raster, Regionsversatz, Torpositionen und Randflächen bleiben erhalten. Keine Löschwünsche.

## Messung der offenen Randfrage

Nur A07 im unveränderten Vorlauf von 01. Pro Tor neun Punkte quer von −16 bis +16 m im Abstand von 4 m bei Tiefe null. Strahl ab Y 100 bis −20. Der lokale Durchgang neutralisiert den Weltversatz am Testträger, der zweite nutzt die reguläre Weltposition. Die Vergleichsstrahlen gehen jeweils nominell 0,005 m entgegen der Außennormalen ins Gebiet. Godots Standardgenauigkeit begrenzt den tatsächlich darstellbaren Versatz.

| Tor | Y | Lokal direkt | Welt direkt | Lokal / Welt innen | E2-Ersatzwerte |
|---|---:|---:|---:|---:|---:|
| P05 | 23 | 0/9 | 0/9 | 9/9 · 9/9 | 9 |
| P06 | 14 | 9/9 | 0/9 | 9/9 · 9/9 | 0 |
| P12 | 43 | 0/9 | 0/9 | 9/9 · 9/9 | 9 |
| P18 | 32 | 0/9 | 0/9 | 9/9 · 9/9 | 9 |

a07_rand_e3.csv führt direkte Werte, eingerückte Werte und historische Ersetzungen getrennt. Leere Direktfelder sind Fehlstrahlen. a07_ersatz27.csv enthält ausschließlich die historischen 27 Positionen in lokaler Messung. Beide CSV mit keep. Die neun Weltfehlstrahlen P06 gehören nicht zu diesen 27. Bitte P06 unter Weltversatz mit A08 und der Stützprobe von 01 vergleichen. Diese einseitige Messung erlaubt keine Aussage über die Tragfähigkeit des gemeinsamen Übergangs. Alle sechs Ränder bleiben frei, auf A07 Erdweg mit Wiesenrand, trocken, kein neuer Belagswechsel im 32-m-Streifen. Marktstein und Furtauflagen liegen ausschließlich im Inneren. Der Abgleich der äußeren Beläge bleibt bei 01.

## Prüfprotokoll

Linux, Godot 4.8 Standard, headless, eigenes Nutzerverzeichnis. Reproduktion ab Projektwurzel in isolierter Kopie. Die Skripte schreiben Messdaten ausschließlich in das Testprofil.

    godot --headless --fixed-fps 60 --path game res://arvenna/a07/bau/test.tscn -- --check
    godot --headless --fixed-fps 60 --path game --script res://arvenna/a07/bau/a07_nachtest.gd
    godot --headless --path game --script res://arvenna/a07/bau/a07_messung.gd

- Ortsprobe mit Eimer, Steg, Furt, Sperren, Jette, Meldestelle, Zugängen und Fragmentattrappe. Fünf Zustände einschließlich 18 Uhr, Regenoption und reduzierten Steinfurt-Details ohne Fehler.
- 608 Zelleinbindungen und 608 Entladungen mit wege_e2/vorlauf.gd. 70 Wegweiser und sieben Ortsbeschriftungen in beiden Durchläufen auf Text, Namen, Position, Sichtbarkeit im Baum und Kontur geprüft. Vor der Wiederholung vollständiger Zellabbau. Schilderbefund bezieht sich auf Knoten und Materialeinstellungen.
- 22 freie Prüfboxen und 44 Fußläufe mit Kapselradius 0,33 m, Höhe 1,8 m und Schwerkraft 22 m/s². Durchfahrten von Furt, Speicher, Ringwall und drei Stadttoren je 6 × 3,8 m, Steg 2,4 × 1,9 m und Arbeitszugänge 2 × 1,9 m. Im ersten Lauf summierte sich am südlichen Stadttor bei konstantem Schritt eine Zielabweichung von etwa 0,58 m ohne Bodenverlust. Der Wiederholungstest steuert absolute Zwischenziele bei nominell 4 m/s, Korrektur bis 4,25 m/s. Endtoleranz 5 cm und kein fehlender Bodenkontakt nach dem Aufsetzen. Die ungeregelte Weltkoordinatenabweichung bleibt ein Hinweis für 01.
- E2-Regression über 1554 Zellen, 62190 Bewegungsproben auf fünf Straßen und drei Zugängen, 2496 Randbodenproben ohne Sollabweichung im Test. Die E2-Regression verwendet weiterhin Ersatzstrahlen wie im alten Protokoll. Für direkte Treffer gilt die gesonderte E3-Tabelle. Rohprotokoll in a07_pruefung_e3.txt.

## An 01

a07_texte.json enthält die stabilen Kennungen der Beschriftungen und vier deutsche Interaktionsvorschläge an vorhandenen Ankern. Keine automatische Gutschrift oder Registrierung. Post, Sprache, NPC-Zeit, Fundzustand, Besitz und Reise bleiben zentral. Kein gate_ready. Separate Prüfung von Nachbarseite, echtem Gespann, Kampagne, Saves und Fensterbild durch 01 erforderlich. Kein GL-Fenster verfügbar, lokale Sockets gesperrt. Dämmerungswerte und Laufverhalten wurden geprüft, die optische Lesbarkeit und Bildzeiten bleiben offen. Kein neuer Grafiknachweis.
