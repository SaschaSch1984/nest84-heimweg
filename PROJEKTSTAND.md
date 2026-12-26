# Heimweg 0.8.16 · Westkai und Osttor

**Entwicklungsstand vom 26. Dezember 2026** · [Zum Hafen](HAFEN.md) mit **Strg + H** · [Nach Kleehagen](OSTTOR.md) mit **Strg + K**

![Die Heimkehr vor dem Fuhrhof am eisernen Rad](integration/hafen/Bilder/panorama.png)

[Prüfbericht](integration/hafen/ABNAHME.md) · [Arvenna und Folgearbeiten](integration/hafen/REGIONEN.md) · [Schiff](integration/hafen/SCHIFF.md) · [Personen](integration/hafen/FIGUREN.md)

Die folgenden Abschnitte und die Testberichte dokumentieren die Vorgeschichte. Die jeweils erwähnten privaten Testpakete gehören nicht zu den öffentlichen Downloads.

# Heimweg 0.8.16 · Osttor nach Kleehagen

**Privat** · [Reise starten und zurückkehren](OSTTOR.md) · Draußen in Aurecanto **Strg + K** drücken. Die folgenden älteren Hinweise zu Atlas und Grenzproben beschreiben eigene Testmodi.

# Heimweg 0.8.16 · Arvenna E2 Wege privat

[Grenzproben](ARVENNA-E2.md) · [Messungen und Freigabe](integration/wege/WEGE.md). Die älteren Abschnitte dokumentieren die Vorgeschichte.

# Heimweg 0.8.16 · Arvenna E1

Private Testausgabe. [Einstieg und Speicherplätze](ARVENNA-E1.md) · [Ortsprobe Kleehagen](docs/e1/a06.jpg). Reguläre Spielstände werden nur gelesen. Die folgenden Abschnitte gehören zur bisherigen 0.8.16.

# Heimweg 0.8.16 · Die Wege von Arvenna

**Private Testfassung** · [Erster Rundgang](NEU-0816.md) · [Steuerung](ANLEITUNG.txt)

Kartenkauf, Funde und Vermessungen, Hausbesichtigung und Mietvertrag, Werkaufträge vor Ort und Marktdaten laufen im Hauptspiel. Strg + G öffnet nach Erwerb der Weltkarte die Gebietsauswahl. Die 20 Wege sind begehbare Planungsmodelle. Die zwölf Gebietspläne sind eingebunden. Die Gelände und Siedlungen der Fachchats stehen aus. Die aktuelle Kampagne bleibt während der Wegprobe im Speicher.

Die drei Spielplätze wechseln zu `heimweg_0816_N.sav`. Der vorige Stand bleibt erhalten. Die Erweiterungen `charts816`, `lease816`, `economy816` und `arvenna816` tragen jeweils die interne Fassung 1. Bestehende IDs und das Paketformat bleiben unverändert.

## Vorherige Fassung

## Heimweg 0.8.15 · Im Zeichen der Stadt

**Testfassung für Windows und Linux** · [Stadtzeichen](NEU-0815.md) · [Bilder](docs/0815/README.md)

Die Gestaltung der Altstadt bleibt an den Detailmodus gebunden. Die Markierungen nutzen dieselben Motive im Wegweiser, auf der Karte und in der Welt. Die Ereignisse leiten sich aus vorhandenen Spielwerten ab. Die Anzeigeeinstellung liegt separat in `user://zeichen815.txt`. Spielstände, Handwerksregeln und Paketkennungen bleiben kompatibel.

## Vorherige Fassung

## Heimweg 0.8.14 · Wege durch Aurecanto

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
