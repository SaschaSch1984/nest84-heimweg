# A05 · Aurecanto | Innenausbau E3
HEIMWEG-SAKURA-POST-E2-2612-ABNAHME · privat für Sakura und 01

Basis Heimweg-0.8.16-E2-Godot.zip · 85.208.930 Byte · CRC geprüft  
SHA-256 ddcf76540f7af305bac6ad8dfb45c2224a16d9e0e8093f93bcc8cb843f194540  
Abnahme von 01 · SHA-256 f5d0e00a18914348c236615840e3b12a28a199ae8622c7ce7e4498c1dc01267f  
region.json unverändert · 77cbd9643d973eff0e4d20aa5fa8c1b621e82352ed2b12f90e1c3eb9f10c0d71

## Delta ab Projektwurzel
a05_e3_sha256.txt enthält die geänderten und neuen Pfade mit SHA-256 außer sich selbst. Nur auf die angegebene Basis anwenden. Keine Löschwünsche. Die bisherige SHA256SUMS.txt bleibt der historische E2-Nachweis.

- a05_orte.gd erweitert die vier betroffenen Zellen. Die bestehenden Pfosten und Dächer sind weiterverwendet. Gebündelte Mesh-Instanzen für Holz, Blech, Messing, Leuchtglas und vereinfachbare Kleinteile. Keine neuen Lichtquellen. Eigene Geometrie ohne externe Assets.
- a05_e2_22_0 · Wegehaus mit Wegstern, Postfächern, Theke und Ostwegweiser. Zugang von Norden. Die Weltkarte bleibt bei Mira.
- a05_8_6 · Netzstand mit Schwimmern, Seilringen, Bank und Schild. Controller und neun gekoppelte Zellen unverändert. 01 bindet Nela.
- a05_e2_1_8 · Porto Salice mit Radzeichen, Anbinderingen und Trog östlich der Durchfahrt. Die helle Markierung bei X 406,47 führt außen am Eckpfosten (405 / 2164) vorbei. Die Diagonale durch den Pfosten ist gesperrt.
- a05_e2_2_14 · Cindaro mit Hafenwegweiser, Sitzbank, Wimpeln und Rettungsring. Der erste Test fand am Übergang Hof zu Bankett eine Stufe. Jetzt steigt dort das bestehende grüne Bankett lokal zum Hof auf Y 7,99 an. Nur zwei Dreiecke durch sechs ersetzt. Die Fahrbahn selbst bleibt unverändert. Keine neuen Belagswechsel an den Grenzen. Keine Eingriffe in die reservierten Randstreifen, vier Altstadtsperren oder den Feuertiegel.
- inhalt.json ergänzt vier sperrende Rechtecke und sechs Schildertexte unter a05_e3_schilder. Unter a05_e3_hinweise liegen die vier unverbindlichen Vorschläge a05_wegehaus_hinweis, a05_strand_hinweis, a05_porto_hinweis und a05_cindaro_hinweis mit Ort, Aktion und Rohtext. Nur 01 bindet Sprache und Interaktion ein. Keine Kampagnenwirkung.
- a05_test.gd ergänzt T für Dämmerung und richtet 2, 3, 4 und Ende auf die Eingänge von Porto Salice, Cindaro, Wegehaus und Strand aus. N für Tag/Nacht, L für niedrigere Details. Keine Änderung an den aktiven Kampagnensystemen.

## Reproduzierbare Prüfung
Linux x86_64 · Godot 4.8.stable.official.6b1d9928d · headless. Originale project.godot, wege_e2/vorlauf.gd und zellen.json aus dem E2-Archiv, auf A05 beschränkte Arbeitskopie. Getrenntes leeres Profil. Aus dem Verzeichnis game ausführen.

```sh
export HOME="$(mktemp -d)"
export XDG_DATA_HOME="$HOME/data" XDG_CONFIG_HOME="$HOME/config" XDG_CACHE_HOME="$HOME/cache"
godot --headless --path . --fixed-fps 60 --max-fps 10000 --script res://arvenna/a05/bau/a05_e3_test.gd
godot --headless --path . --fixed-fps 60 --max-fps 10000 res://arvenna/a05/bau/test.tscn -- --a05-check
```

a05_e3_befunde.txt enthält beide Endprotokolle. Der Lader von 01 hat um 9 und 21 Uhr zwischen den Orten vollständig entladen. Insgesamt 54 Einbindungen und 54 Freigaben. Jeweils neun gekoppelte Zellen am Stadtstrand und genau eine ansprechbare Nela an der vorgesehenen Position. Nach dem Entladen keine Nela. Um 18 Uhr separate Vollregion mit Testkamera, Dämmerungszustand und umgeschalteten Details.

Je Durchgang 196 von 196 vertikalen Ortsstrahlen mit Boden- oder Objekttreffer. Je 22 gerichtete Laufabschnitte mit Kapsel Radius 0,33 m, Höhe 1,80 m, Geschwindigkeit 4 m/s. 66 von 66 bestanden, darunter drei Linien des Cindaro-Zugangs bei X 749, 751 und 753. Vier neue Blocker beidseitig per Strahl und gegen die hinterlegten Rechtecke geprüft. Vier Altstadtsperren per test_move. Vier Titel im Kamerabild geometrisch geprüft, sechs Schildtexte mit den IDs abgeglichen. Testszene mit Westweg, Gespräch und Rückweg über 32.059 Schritte bestanden.

## Offen bei 01
Die Umgebung erlaubt keine lokalen X11-Sockets. Die Dämmerungsprobe prüft Zustände, Kameraprojektion, Kollisionen und Positionen. Lesbarkeit, Verdeckung und Lichtwirkung im GL-Fenster sind offen. Keine neuen Zeitmessungen, Wagen-, Grenz-, Speicher-, Windows- oder Kampagnentests. 01 prüft die Einbindung, den Gespannhof mit Wagen und die geänderte Hofzufahrt. Keine Torfreigabe und keine Veröffentlichung. Profile.csv und Rand.csv samt keep-Import bleiben bytegleich.
