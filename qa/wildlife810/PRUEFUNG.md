# Abnahmestand des Fachmoduls 03

26. Dezember 2026 · Linux · Godot `4.8.stable.official.6b1d9928d` · ohne Bildschirmausgabe
Referenz `671cc80ddd6a8130f7b440f7983468c273550a79` · [GitHub](https://github.com/SaschaSch1984/nest84-heimweg/commit/671cc80ddd6a8130f7b440f7983468c273550a79)

## Herkunft und Umfang

Der Hauptzweig zeigte bei erneuter Prüfung auf den freigegebenen Commit. Für die Tests diente das ursprüngliche Quellarchiv `Heimweg-0.8.9-Godot.zip`. Bei 21 Basisdateien wurden die Git-Blob-Kennungen mit dem freigegebenen Commit verglichen. Alle stimmten überein. Das separate Prüfverzeichnis im Übergabearchiv enthält die Liste. Nach der Entwicklung waren alle 391 Originaldateien des Quellarchivs bytegleich. Die Godot-Importdaten im temporären Verzeichnis `.godot` gehören nicht zum Änderungssatz.

## Eigene Tests

`bash qa/wildlife810/run.sh` startet acht Testskripte in zehn getrennten Godot-Prozessen zuzüglich Import. Alle 23.447 Einzelprüfungen im dokumentierten Lauf waren erfolgreich.

| Prüfdatei | Prüfungen | Ergebnis |
| --- | ---: | --- |
| `contract.gd` | 7.082 | Getrennte Zufallsfolge, genaue Intervallgrenzen, Entwicklungsstufen, Verletzung, Flucht, Vertrauen, Pflegevorschau, Rückkehr, Rivalen, Wiederholungen, Quarantäne, Last und Bereinigung |
| `behavior.gd` | 6.272 | Verhaltensentscheidungen, Angriffs- und Fluchtziele, Schutzzonen, Gruppen, Jungtiere, 24 Tiere mit 64 Nahrungsquellen |
| `tales_test.gd` | 683 | Erzählpfade, Voraussetzungen, Reihenfolge, Entdeckungen, Zeit, Ausgänge und Fährten |
| `tales_link.gd` | 164 | Bestätigte und abgelehnte Siege, Speichern vor und nach der Entscheidung, Neras Aufnahme und Aufzucht |
| `look.gd` | 8.267 | 100 Grundarten, 448 Unterarten, sechs frühere Modelle, sechs geeignete Doppelkopfmodelle, Körperwechsel, Fernansicht und isolierte Materialien |
| `real89.gd` | 913 | Hauptszene, 106 reguläre Einheiten an neun Orten, identische Begegnungsfolgen, unveränderte Ausrüstung, Speichern, Titelmenü, Neuladen und Wiedererkennung |
| `food89.gd` | 39 | Echtes Tauschleimpaar, fünf Mahlzeiten, bestätigte Form, genau ein Quarz und ein Jagdeintrag |
| `pack_cycle.gd` | 27 | Drei Spielstarts mit Mondhain, ohne Paket und mit wiederhergestelltem Paket. Winterzahn behielt Platz 1576 und blieb einmal ausgerüstet. Die Verletzung blieb erhalten. |

### Eisenmahlzeiten und Beute

Mit Welt-Seed `77021` am ersten Morgen bei `(-300, 0)` im Feuertiegel platzierte `wild86.scout` zwei geeignete Tauschleime. `wild86.feed` und die vorhandene Formanpassung veränderten nur den ersten Schleim. Der vorhandene Spielerschadenspfad vergab für seinen Sieg exakt einen Quarz, einen Kill und einen Schleimfortschritt. Das Modul erhielt im Test stellvertretend für 01 die Bestätigung. Erneute Meldungen und eine erneute Schadensanforderung ergaben keine zweite Gutschrift.

Beim zweiten Tier wurde ein Wildtiertod als Ereignis an 03 gemeldet. Die vollständigen zentralen Speicherdaten blieben gleich. Der Test ruft für diese Ursache absichtlich keinen Spielerschaden auf. Die zentrale Unterscheidung der Angreifer und die tatsächliche Sterbesequenz müssen in 01 folgen.

### Zufall und Speicher

Die geprüften Intervalle je Million ab null sind halboffen. Alter und Größe belegen gemeinsam `[0,100)` für uralt, `[100,80100)` für Jungtiere und `[80100,100100)` für Riesen. Farbintervalle sind `[0,5000)` für Albino, `[5000,10000)` für dunkel und `[10000,10500)` für gold. Die unabhängigen Grenzen für kräftig, zwei Köpfe und legendär liegen bei 100.000, 1.000 und 10. Art- und Anatomiefilter gelten zusätzlich. In 100.000 reproduzierbaren Stichproben gab es zehn uralte und kein zufällig legendäres Tier. Die exakten Grenztests umfassen beide Seiten der Legendenschwelle. Benannte Legenden benötigen keinen solchen Losgewinn.

Im Test mit 24 gleichzeitig aktiven Tieren umfasste der optionale Speicherblock 22.092 Byte. Bei 600 weiteren Erkundungen in derselben Wache blieben 258 Datensätze mit 235.656 Byte erhalten. Nach dem Wachenwechsel und dem Abschluss einer offenen Entscheidung blieb nur der dauerhafte Rivale. Die 250 Logikschritte mit Wetterwechsel und 24 Zustandsabfragen pro Schritt dauerten im Referenzlauf im Mittel rund 1,08 ms. Diese Laufzeit enthält Prüfaussagen und keine Grafikberechnung.

## Prüfungen des Hauptprojekts

- `python3 scripts/check-baseline.py`, `bash scripts/ci-test.sh` und `bash qa/cross87.sh` liefen erfolgreich.
- `bash qa/suite.sh game <temporäres Ziel>` schloss im zweiten Durchgang alle 58 Skripte erfolgreich ab. Im ersten Durchlauf scheiterte `chronicle.gd` an `lesson` und `option l:sign` bei Lina am Steg. Der neue Lauf in einem frischen Profil meldete 100 erfolgreiche Prüfungen für diese Episode. Der erste Befund bleibt als Hinweis für 01 dokumentiert. Die Ursache ist offen.
- Der bestehende Pakettest zählte genau ein erfolgreiches Drachenticket aus einer Million im Anfängerwald. Die regionale Prüfung erfasste alle 448 möglichen Formen. Diese Tests und die übergreifende Projektprüfung bleiben auch nach der zentralen Integration notwendig.

## Offene gemeinsame Abnahme

Die Aufnahme in das Hauptspiel, das neue Speicherformat, der kombinierte Betrieb mit der Schmiede, die wirtschaftliche Buchung, die vollständige Gefährtenbelegung und die Phönixrettung mit echtem Amulett werden in 01 geprüft. Das Modul verarbeitet die entsprechende Rettungsmeldung. Ein vollständiger Spieltest dieser Kombination ist hier nicht erfolgt.

Das Testsystem hatte keinen nutzbaren Grafikdesktop. Die Modelltafel verwendet die Geometrie, Posen und Materialparameter der Godot-Modelle mit einer separaten Mesa-OpenGL-ES-Darstellung und Studiolicht. Es fehlen Live-Spielaufnahmen, ein Windows-Lauf, der Vergleich von Kompatibilitätsrenderer und Forward+ sowie der 1080p-Test auf der RTX 3070. Aus den Logikzeiten lässt sich keine Bildrate ableiten.
