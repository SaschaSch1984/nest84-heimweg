# Heimweg 0.8.14 · Wege durch Aurecanto

Godot 4.8 Standard · Einzelspieler · Windows und Linux x64

[Erste Schritte](NEU-0814.md) · [Sprachen](SPRACHEN.md) · [Pakete](PACKFORMAT.md) · [Spielanleitung](ANLEITUNG.txt)

## Aktueller Stand

- Der Wegweiser in `game/guide814.gd` verbindet Ziele, Auftrag und Navigation. Ortsprüfungen in `game/work814.gd` gelten auch im Moment der Transaktion. Eine angezeigte Rezeptur berechtigt noch nicht zum Bau.
- In `game/realms811.gd` bleiben zugestellte Nachrichten getrennt von den abgeholten Briefen. Mira übergibt die Post im Gildenhaus. Alte Briefe bleiben bei der Umstellung lesbar. Das Archiv hält die 32 neuesten abgeholten Briefe.
- `game/sky.gd` verwaltet die Fristen der Geschichten in `chapter814`. Die Zeit stammt aus dem laufenden Spiel. Die Bedingungen für einzelne Meilensteine, Familien und Lehrjahre gelten zusätzlich.
- `game/language814.gd` liest lokale JSON-Wörterbücher. Gespeichert wird das Sprachkürzel im Profil. Interne Schlüssel, Werte und Paket-IDs hängen nicht von der gewählten Sprache ab. Die englische Übersetzung ist in Arbeit.
- Spieler aus 0.8.13 verwenden dieselben drei Speicherplätze. Vor dem Ausprobieren das Profil sichern. Vorgängerdateien bis 0.8.12 haben eigene Namen. Das Datenlimit von 8 MiB und `heimweg.pack/1` bleiben erhalten.

## Seit der vorherigen öffentlichen Fassung

| Version | Schwerpunkt |
| --- | --- |
| [0.8.13](NEU-0813.md) | Rivalen, sechs Abenteurerkarrieren, Bote, acht Monsterkünste und neue Animationen für Menschen und Tiere |
| [0.8.12](NEU-0812.md) | Startwaffen der 16 Klassen, Handbelegung, Gefahrenstufen und Stadtrat |
| [0.8.11](NEU-0811.md) | Zwölf Regierungen, Karawanen, Gruppengrößen und Bildzeiten |
| [0.8.10](NEU-0810.md) | Feinschmiede, Wildnis und Währung mit 100 Kupfer je Silber und 100 Silber je Gold |

Spielbar ist das Gebiet um Aurecanto. Weitere Länder sind Teil von Atlas, Handel und Nachrichten. Die Alpha hat noch keine vermessenen Mindestanforderungen.
