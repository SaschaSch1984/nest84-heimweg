# Theo und der Weg zum Osttor

Die Skripte starten Godot 4.8 headless mit einem temporären Profil unter diesem Testverzeichnis. Nach dem Lauf wird ausschließlich dieses Profil entfernt. Unter Linux mit Bash und timeout aus dem Projektstamm einzeln starten.

| Aufruf | Prüfumfang |
|---|---|
| `bash qa/ost/theo/run.sh test` | Echte Ostachse und Originalfigur mit Animation, Halsband und Rucksack. Zustandswechsel, Hin- und Rückweg mit seitlicher Bewegung, Pause, Tageswechsel, Augenblick des Ortswechsels und beschleunigte Schritte. Die kleine Testumgebung speichert nur den geprüften Zustand. |
| `bash qa/ost/theo/run.sh stadt` | Echtes Stadtgitter eines frischen Spielstands. Die Probe folgt der Wegführung mit `g.shift`, drei Schrittlängen und 20 freien Zwischenpunkten je Kante. Sie prüft den Übergang über die Brücke bei X660 und die Abweisung gesperrter Ziele. |
| `bash qa/ost/theo/run.sh schutz` | Anschluss ans Hauptspiel mit und ohne bereits gefundenen Theo. Ein Teststart bei X826 erlaubt die Prüfung einer laufenden Gassirunde, der ersten Schritte am Tor und des Fortsetzens nach einem regulär gespeicherten Spielstand. |

Die beiden ersten Skripte prüfen Begleiter und Stadtweg getrennt. Für die durchgehende Spielreise einschließlich Zellwechsel und Wohnung ist der Test in `qa/ost/reise.gd` vorgesehen. Die Freischaltung von Theo im Testprofil stellt einen bereits erreichten Questzustand nach. Die Spielmodule ändern keine Freischaltung.
