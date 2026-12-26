# Eigene Gegner in Heimweg

Mit einer JSON-Datei kannst du aus jedem der 100 Grundmodelle eine eigene Gegnerart machen. Das Spiel übernimmt die Animationen der Vorlage. Du bestimmst Farbe, Größe, Verhalten im Kampf, Vorkommen und Beute.

Am schnellsten geht das über **Pause → Pakete → Baukasten öffnen**. Dort kannst du Vorlagen auswählen, die Felder ausfüllen und die fertige Datei herunterladen. Wenn du Ideen in einem separaten Chat ausarbeitest, kannst du dort stattdessen das folgende Beispiel und die Feldtabellen mitgeben.

## Was bei Unterarten gilt

Seit 0.8.9 führt das Gildenbuch 100 Grundarten und 448 Unterarten. Die sechs Schleimarten haben je zwölf Unterarten, alle übrigen Arten je vier. Im F12-Menü blätterst du mit ↑ und ↓ durch die Formen. **Umschalt + F12** öffnet die kostenlose Testfütterung in 32 Metern Umkreis. Die [Anleitung zum Bestiarium](BESTIARIUM.txt) führt dich in der Windkluft vom Tauschleim zum Eisenschleim.

Für Erweiterungen bleibt das Dateiformat `heimweg.pack/1` unverändert. **Paketgegner bilden eigene Arten.** Ein Paketwesen mit `"model": "hw001"` erbt das Grundmodell des Tauschleims. Seine Kennung, Form, Trophäe und der konfigurierte Beuteeintrag bleiben erhalten. Es nimmt nicht an der Fütterung teil. Der Baukasten bietet weiterhin alle 100 Grundmodelle an.

Intern trennt ein Schrägstrich den Schlüssel einer Grundart von ihrer Nahrungsform. Beispielhaft steht `hw001/iron` für den Eisenschleim. Dieser Schlüssel gehört ausschließlich zum Spiel. Für die Felder `id`, `model` und `drop` gelten die unten beschriebenen Paketregeln. Ältere Paketkennungen wie `hw001_iron` bleiben dadurch unabhängig von den eingebauten Unterarten.

Erst nach einem erfolgreichen Familienwurf entscheidet die Nahrung, welche Form ein einheimisches oder zugewandertes Wesen annimmt. So vervielfachen zwölf Schleimunterarten die Anzahl der Familienwürfe nicht. Innerhalb der Hauptfassung bleibt die Grundart für Aufträge und Werkstoffbeute maßgeblich.

## In fünf Minuten zum Nebelfuchs

1. Erstelle im Ordner `Pakete` neben der Spielanwendung die Datei `abendhain.json`. Speichere sie als UTF-8. Im Quellprojekt liegt `Pakete` neben `game`. Alternativ liest Heimweg auch `user://Pakete` im persönlichen Datenordner.
2. Kopiere das folgende Paket in die Datei. Die Zahl `12.5` steht für 12,5 Prozent. JSON verwendet den Dezimalpunkt.
3. Starte Heimweg neu, lade eine Figur und öffne **F12 → Pakete**. Beim Nebelfuchs siehst du die Werte und kannst mit A und D das Modell drehen.
4. Zum Kampftest geh vor die Stadt an einen freien Platz und wähle **Anlocken**. Das löst einen echten Kampf aus. Die Trophäe wird im Buch gezählt.

```json
{
  "format": "heimweg.pack/1",
  "id": "abendhain",
  "title": "Spuren im Nebel",
  "enemies": [
    {
      "id": "abendhain.nebelfuchs",
      "name": "Nebelfuchs",
      "model": "hw028",
      "habitat": "wald",
      "chance": 12.5,
      "level": 2,
      "attack": "leap",
      "skill": "Sprung aus dem Nebel",
      "element": "Eis",
      "color": "#72c9ff",
      "scale": 1.15,
      "trophy": "Silberschweif",
      "lore": "Sein Schweif leuchtet im Nebel. Vor dem Sprung erlischt das Licht."
    }
  ]
}
```

## Welche Felder brauche ich?

Jeder Gegner braucht nur vier Felder. Für weitere Wesen fügst du mit einem Komma getrennte Objekte in die Liste `enemies` ein.

| Pflichtfeld | Inhalt |
|---|---|
| `id` | Eindeutige, dauerhafte Kennung wie `abendhain.nebelfuchs`. 3 bis 64 Zeichen, am Anfang ein Kleinbuchstabe von a bis z, danach sind auch Ziffern, Punkt, Unterstrich und Bindestrich erlaubt. |
| `name` | Anzeigename mit 1 bis 40 Zeichen. |
| `model` | `hw001` bis `hw100`. Die Nummer findest du im F12-Buch. Zum Beispiel ist `hw001` der Tauschleim, `hw028` der Laubfuchs und `hw048` der Schlackendrache. |
| `habitat` | Einer der acht Gebietsschlüssel aus der Tabelle unten. |

Die ID bleibt auch dann gleich, wenn du den Anzeigenamen änderst oder die Liste umsortierst. Heimweg ordnet der ID die erbeuteten Trophäen zu. Entfernst du das Paket, verschwindet sein Eintrag aus dem Buch. Mit derselben ID findest du nach dem Wiedereinbau deine bisherige Sammlung wieder. Verwende für ein anderes Wesen eine neue ID.

## Wo und wie oft?

| Schlüssel | Gebiet | Schlüssel | Gebiet |
|---|---|---|---|
| `wald` | Bernsteinwald | `wiese` | Honigwiesen |
| `ufer` | Salzhafen | `pass` | Windpass |
| `ruine` | Eisglocken | `gruft` | Schleierwarte |
| `schlund` | Feuertiegel | `riss` | Sternenlinse |

- **Regionale Auswahl** gilt für `family` gleich `"other"` oder ein fehlendes Familienfeld. Ohne `chance` kommt die Art in die normale Auswahl ihres Gebiets. Dabei spielen unter anderem Rang und Stufe eine Rolle.
- **Eine eigene Chance** vergibst du mit `"chance": 12.5`. Der Wurf ersetzt für diese Art die regionale Auswahl und gilt unabhängig von der Stufengrenze an geeigneten Punkten im angegebenen Gebiet. Zulässig sind 0 bis 100 Prozent mit bis zu vier Nachkommastellen. Bei 0 bleibt der manuelle Kampftest über F12 möglich.
- **Schleime und Drachen** nutzen `"family": "slime"` oder `"family": "dragon"`. Lass bei diesen Arten das Feld `chance` weg. Für die ganze Familie gelten die Gebietsregeln. So kann dieselbe Drachenfamilie im Startwald außerordentlich selten sein und in gefährlichem Gelände häufig auftreten. Der Name, das Modell und der Beschreibungstext wählen die Familie nicht automatisch.

Die Familien würfeln unabhängig voneinander alle sechs Spielstunden pro geeignetem Ort. Bei einem erfolgreichen Familienwurf wird eine passende Art ausgewählt. Hundert Prozent Schleimchance garantieren deshalb keinen bestimmten Schleim. Eigene Varianten berücksichtigen ihr `habitat`. Bei Schleimen zählt zusätzlich die Stufengrenze der Umgebung.

Im Bereich `regions` eines Pakets lassen sich die Familienwerte anpassen. Im folgenden Beispiel bleibt der Startwert für Drachen bei 0,0001 %. Im Feuertiegel steigt er auf 40 %. `startwald` regelt beide Hälften des Startgebiets. Als `habitat` für einzelne Arten wählst du dort `wald` im Norden oder `wiese` im Süden.

```json
{
  "format": "heimweg.pack/1",
  "id": "abendhain.regeln",
  "regions": {
    "startwald": { "slime": 100, "dragon": 0.0001 },
    "schlund": { "dragon": 40 }
  }
}
```

0,0001 % entsprechen einer Chance von 1 zu 1.000.000 pro entsprechendem Wurf. Selbst nach einer Million Würfen ist eine Begegnung nicht garantiert. Die Stadt bleibt geschützt. Ein erfolgreicher Wurf braucht außerdem einen freien Platz für die Begegnung.

## Optionale Felder

| Feld | Erlaubte Werte oder Wirkung |
|---|---|
| `type` | Bezeichnung im Buch, etwa `"Waldgeister"`, 1 bis 28 Zeichen. |
| `level` | Ganze Zahl von 1 bis 10. |
| `rank` | `"Normal"`, `"Elite"` oder `"Boss"`. |
| `attack` | Eines der zehn Angriffsmuster unten. |
| `skill` | Name des Angriffs, 1 bis 40 Zeichen. |
| `element` | Feuer, Eis, Wind, Blitz, Gift, Licht, Schatten, Erde, Wasser, Äther, Stahl oder Natur. Bestimmt Buchfarbe und Beschreibung. |
| `hp` / `damage` | Ganze Zahlen von 1 bis 100000 für Leben und 1 bis 2000 für Grundschaden. Rüstung und Angriffsfaktoren beeinflussen den Treffer. |
| `speed` / `scale` | Lauftempo von 0.25 bis 9 und Größe von 0.5 bis 2. `1.15` macht das Modell um 15 % größer. Die Angriffszonen richten sich nach dem Angriffsmuster. |
| `color` | Färbung als `"#rrggbb"` mit Raute. Schattierung und helle Details der Vorlage bleiben erkennbar. |
| `xp` / `coins` | Jeweils ganze Zahlen von 0 bis 10000 für Erfahrung und Kupfer. |
| `trophy` | Trophäenname, 1 bis 36 Zeichen. Die Sammlung braucht keinen Platz im Rucksack. |
| `lore` | Kurzer Buchtext, 1 bis 150 Zeichen. |
| `drop` / `drop_chance` | ID eines Ausrüstungsstücks und dessen Chance in Prozent, standardmäßig 100. Mit dem aktiven Mondhain-Paket funktionieren z. B. `"drop": "mondhain.winterzahn"` und `"drop_chance": 35`. |

Alle Texte sind einzeilig. Wenn Werte fehlen, verwendet Heimweg die Modellvorgaben und berechnet die Kampfwerte passend zu Stufe, Rang und Angriff. Eigene Zahlen überschreiben diese Berechnung feldweise. Für fehlende Trophäen- und Buchtexte erzeugt das Spiel einen kurzen Standardtext.

| `attack` | Verhalten | `attack` | Verhalten |
|---|---|---|---|
| `bite` | Kurzer Nahkampftreffer | `slam` | Wuchtiger Schlag im Umkreis |
| `charge` | Gerader Ansturm | `bolt` | Markierter Treffer am Ziel |
| `rain` | Drei Zielkreise in einer Reihe | `ring` | Ringwelle mit sicherer Mitte |
| `fan` | Fächer nach vorn | `twin` | Zwei schnelle Treffer |
| `leap` | Sprung mit Landekreis | `drain` | Lebensraub bei Treffer |

Unter **Pause → Pakete** zeigt die Paketprüfung unter anderem Tippfehler, unbekannte Felder und doppelte IDs an. Pro Datei sind bis zu 8 MiB möglich. Über alle Pakete hinweg liest das Spiel bis zu 2048 Gegner und 2048 Ausrüstungsstücke. Die Reihenfolge einer Liste kannst du ändern, solange die IDs gleich bleiben.

Für neue Körperformen, Animationen oder ein elftes Angriffsmuster brauchst du weiterhin eine Erweiterung des Spiels. Pakete wählen aus den vorhandenen Vorlagen und enthalten reine Daten.
