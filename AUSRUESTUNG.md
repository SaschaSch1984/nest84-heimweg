# Heimweg · Waffenkammer und eigene Ausrüstung

## Die erste Anprobe

Drücke nach der Einführung **I** und öffne rechts **Waffenkammer**. Du siehst 1.380 Standardbaupläne und sieben Nachbauten klassischer Waffen. Für die Nachbauten brauchst du das jeweilige Original. Mit **Mein Besitz** siehst du die bereits gefundenen und gefertigten Stücke. **Eigene** filtert die Entwürfe aus Zusatzpaketen. Das Suchfeld erkennt auch Gegenstands-IDs.

1. Suche nach **Langschwert Südtor**. Unter **Anprobe** drehst du die Figur und schaltest zwischen vier Abnutzungsstufen um. Ausprobieren kostet nichts und deine Ausrüstung bleibt unverändert.
2. Unter **Werkbank** kostet das Schwert zu Beginn 8 Kupfer und 1 Erz. Wähle **Herstellen** und dann **Anlegen**.
3. Setze unter **Runen** die Rune **Zahn** für 8 Kupfer ein. Sie gibt dir einen Angriffspunkt. Erneutes Anklicken nimmt die Rune kostenlos heraus. Unter **Magie** gibt **Glut** weitere vier Punkte.
4. Suche nach **Schild Aurecanto**. Ein intakter Schild gibt zusammen mit einem Langschwert zusätzlich 2 % Schutz. Zwei unterschiedliche intakte Teile aus demselben Set geben außerdem 8 Leben, vier Teile weitere 3 Angriff und sechs Teile weitere 5 % Magie.
5. Ringe legst du über **Finger wählen** oder **U** an. Jeder der zehn Finger trägt bis zu drei Breiteneinheiten. Du kannst jede Werkstoffausführung einmal besitzen.

Der Vorrat umfasst 1.000 Waffen, 210 Rüstungsteile, 100 Ringe und 70 Zubehörteile. Die 52 Reisetruhen und Wegschätze können beim ersten Öffnen ein zusätzliches Stück enthalten. Was du in einer geöffneten Truhe lässt, bleibt dort. Es gibt auch Beute im Kampf.

## Werkstoffe und Varianten

Öffne **I → Waffenkammer**, suche nach **Südtor** und wähle das Langschwert. Rechts unter den Werten öffnet **Werkstoff** die möglichen Ausführungen. Wähle eine davon, um Bauteil, Herkunft, Vorrat und Kosten zu sehen. Die Vorschau ist kostenlos. Auf der Werkbank stellst du die gewählte Variante her. Mit **Mein Besitz** findest du alle gefertigten und erbeuteten Ausführungen einzeln.

* Holz ergibt eine leichtere Übungsklinge. Eine Holzklinge nutzt sich schneller ab als eine Mithrilklinge. Schweinsleder verändert beim Schwert den Griff.
* Für einen Bogen kannst du unter anderem die Sehne aus einem geeigneten Gewebe wählen. Einen Bogen aus Basalt bietet die Werkbank nicht an.
* Suche nach **Drachenschuppenhaut** für passende Rüstungsteile. Werkstoffe verändern je nach Bauteil die Oberfläche, die Haltbarkeit und die Kampfwerte.
* Es gibt pro Rezept ein verändertes Bauteil. Eine Holzwaffe und die Mithrilausführung desselben Musters können eigene Runen, Verzauberungen und Gebrauchsspuren tragen. Für den Setbonus zählt das gemeinsame Muster einmal.

| Gruppe | Grundmuster | Zusätzliche Ausführungen |
| --- | ---: | ---: |
| Waffen in 20 Gattungen | 1.000 | 78.150 |
| Nachbauten | 7 | 547 |
| Rüstung in drei Gewichtsklassen | 210 | 16.050 |
| Ringe | 100 | 6.100 |
| Zubehör | 70 | 5.360 |
| **Gesamt** | **1.387** | **106.207** |

Die 81 Werkstoffe stammen aus Kämpfen und Reisetruhen. Im Bestiarium **F12** findest du den Werkstoff der jeweiligen Grundart. Unterarten geben den Werkstoff ihrer Grundart. Vier weitere Materialien stecken in den 52 Reisetruhen. Bereits in älteren Versionen geöffnete Truhen behalten ihren Restinhalt. Du startest mit sechs Einheiten Holz, drei Einheiten Schweinsleder und drei Einheiten Leinen. Fehlmengen kauft die Werkbank automatisch zum angezeigten Gesamtpreis zu. Erst bei erfolgreicher Herstellung zieht sie Kupfer, Erz und Vorräte ab.

**Paketstücke** wie Winterzahn und Harzwams behalten die vom Entwurf vorgegebene Ausführung. Die sieben Nachbauten und ihre Varianten können weder in der normalen Zufallsbeute noch in Reisetruhen auftauchen. Bei einem Nachbau bleibt die Originalwaffe in deinem Besitz.

## Eigene Datei in einem zweiten Chat erstellen

Den folgenden Auftrag kannst du direkt als Vorlage übernehmen.

> Erstelle eine gültige JSON-Datei für Heimweg mit format „heimweg.pack/1“, einer neuen Paket-ID, title und einer Liste gear. Gib jedem Gegenstand eine weltweit eindeutige id, einen name und einen template-Schlüssel aus der Tabelle unten. Nutze für einen Ringpanzer etwa hw1_armor_0_2. Wähle optionale Felder nur aus description, rank, sockets, value, metal, trim, gem, cloth. Nutze sechsstellige RGB-Hexfarben ohne Raute. Gib nur die JSON-Datei aus.

Speichere das folgende vollständige Beispiel als `farn.json` in **Pakete** neben dem Spiel. Im Godot-Projekt liegt **Pakete** neben **game**. Alternativ liest das Spiel den Ordner `user://Pakete` im Profil. Starte das Spiel danach neu. Fehler stehen unter **Pakete**. Einzelne fehlerhafte Ausrüstungsstücke überspringt das Spiel.

```json
{
  "format": "heimweg.pack/1",
  "id": "farn.ausstattung",
  "title": "Die Wache am Farnbach",
  "gear": [
    {
      "id": "farn.brust",
      "template": "hw1_armor_0_2",
      "name": "Farnbachs Wacht",
      "description": "Grüne Ringe schimmern unter dem Wollkragen.",
      "rank": 0,
      "value": 4,
      "sockets": 2,
      "metal": "457460",
      "trim": "e3af5b",
      "cloth": "204239"
    }
  ]
}
```

Der Entwurf ist über **I → Waffenkammer → Eigene** sofort zum Anprobieren und Herstellen verfügbar. Soll ein bestimmter Gegner ihn fallen lassen, ergänze im Gegnerobjekt die Felder `"drop": "farn.brust"` und `"drop_chance": 12.5`. Der Gegner darf in einem anderen Paket stehen. Die Chance gilt je Sieg über diesen Gegner. Die Werkbank zeigt bei ungebauten Stücken den Gegner mit der höchsten Chance an. Ist ein Stück als gezielte Beute eingetragen, bleibt es diesen Gegnern und der Werkbank vorbehalten. Es fällt aus der normalen Zufallsbeute und aus neuen Truhen heraus. Das gilt auch bei einer eingetragenen Chance von 0 %. Alle übrigen aktiven Baupläne nehmen an der Zufallsauswahl ihrer Seltenheit teil.

## Felder im Eintrag unter gear

| Feld | Zulässiger Inhalt |
| --- | --- |
| `id` | Pflicht. Dauerhaft eindeutige Kennung mit 3 bis 64 Zeichen. Beginne mit einem Kleinbuchstaben a–z. Erlaubt sind a–z, 0–9, Punkt, Unterstrich und Bindestrich. Nutze ein eigenes Präfix wie `farn.`. |
| `template` | Pflicht. Originalschlüssel eines der 1.380 Standardstücke. Der Bauplan bestimmt Form, Platz, Set, Beruf, Attribut und Kampfverhalten. |
| `name` | Pflicht. 1 bis 50 Zeichen in einer Zeile. |
| `description` | 1 bis 220 Zeichen in einer Zeile. |
| `value` | Ganze Zahl von 1 bis 100. Sie ersetzt den Grundwert des vorhandenen Attributs. Beispiele sind Angriff beim Schwert, Schutz in Prozent beim Ringpanzer und zusätzliche Plätze beim Rucksack. |
| `rank` | Ganze Zahl von 0 bis 4. Gewöhnlich, Fein, Selten, Episch oder Legendär. Das steuert die Seltenheit und die Herstellungskosten. |
| `sockets` | 1, 2 oder 3 Runensockel. |
| `metal`, `trim`, `gem`, `cloth` | Je sechs Hex-Zeichen als Text, etwa `"457460"`. Die Modellteile nutzen je nach Bauplan Metall, Besatz, Stein und Stoff. Das Spiel färbt passende Farbtöne im Symbol mit um. |

Lass optionale Felder weg, um die Werte des Originals zu behalten. Neue Formen oder Angriffsarten erfordern eine Erweiterung des Godot-Moduls. Ein Datensatz kann keine Dateien oder Skripte laden.

## Vorlagen zum Kopieren

Die vollständige Vorlagenliste steht im Baukasten. Im Quellprojekt entsprechen ihr die ersten 1.380 Einträge in `game/arsenal/catalog.json`. Die sieben Nachbauten gehören zu den Freischaltungen des Spiels. In der Waffenkammer kannst du gezielt nach einem Schlüssel suchen.

| Vorlage | Schlüssel | Vorlage | Schlüssel |
| --- | --- | --- | --- |
| Langschwert | `hw1_sword_0_0` | Zweihänder | `hw1_greatsword_0_0` |
| Säbel | `hw1_saber_0_0` | Rapier | `hw1_rapier_0_0` |
| Dolch | `hw1_dagger_0_0` | Doppelklingen | `hw1_twin_0_0` |
| Beil | `hw1_axe_0_0` | Streitaxt | `hw1_greataxe_0_0` |
| Streitkolben | `hw1_mace_0_0` | Kriegshammer | `hw1_hammer_0_0` |
| Speer | `hw1_spear_0_0` | Hellebarde | `hw1_halberd_0_0` |
| Kriegssense | `hw1_scythe_0_0` | Grimoire | `hw1_tome_0_0` |
| Kurzbogen | `hw1_bow_0_0` | Langbogen | `hw1_longbow_0_0` |
| Armbrust | `hw1_crossbow_0_0` | Repetierarmbrust | `hw1_repeater_0_0` |
| Zauberstab | `hw1_staff_0_0` | Zauberrute | `hw1_wand_0_0` |
| Kettenhaube | `hw1_head_0_2` | Schuppenschutz | `hw1_shoulder_0_2` |
| Ringpanzer | `hw1_armor_0_2` | Lederstulpen | `hw1_gloves_0_2` |
| Beinschienen | `hw1_legs_0_2` | Jagdstiefel | `hw1_boots_0_2` |
| Wollmantel | `hw1_cloak_0_2` | Ring mit Leben | `hw1_ring_0_2` |
| Amulett | `hw1_necklace_0_0` | Schild | `hw1_offhand_0_0` |
| Gürtel | `hw1_belt_0_0` | Köcher | `hw1_quiver_0_0` |
| Rucksack | `hw1_pack_0_0` | Unterhemd | `hw1_shirt_0_0` |
| Raumbeutel | `hw1_pouch_0_0` | Ring mit Angriff | `hw1_ring_0_3` |

Bei Waffen stehen die letzten beiden Zahlen für das Set von 0 bis 9 und die Variante von 0 bis 4. Für die sieben Rüstungsplätze gibt es je Set die Gewichtsklassen 1 bis 3. Ringe haben Varianten von 0 bis 9. Bei sonstigem Zubehör nimm den genauen Schlüssel aus dem Katalog.

## Beute und Haltbarkeit

Bei Bestiariumsgegnern und eigenen Gegnern beträgt die zusätzliche Chance auf ein zufälliges Stück 15 % bei Normal, 45 % bei Elite und 100 % bei Bossen, solange noch ein unbekanntes Stück der passenden Seltenheit vorhanden ist. Die Gegnerstufen 1–3, 4–6, 7–9 und 10 geben die Grundseltenheit 0, 1, 2 und 3 vor. Elite erhöht diese um eine Stufe bis höchstens 3, ein Boss um zwei bis höchstens 4.

Alle acht erfolgreichen Grundangriffe verschleißt die Waffe entsprechend ihrer Materialhärte. Ein Holzschwert hält 58 solcher Schritte, eine Mithrilklinge 224. Bei Treffern nutzen sich Rüstung und Zubehör ab. Bei null ruhen Kampfwerte, Setboni, Runen und Magie des Stücks. Dein Stauraum bleibt erhalten. Du kannst das Stück auf der Werkbank reparieren.

## Was mit dem Spielstand passiert

Jeder Speicherplatz behält die bisherige Reihenfolge seiner Gegenstands-IDs. Beim Import aus 0.8.7 oder 0.8.8 bleiben die Paketstücke ab Nummer 1.576 an ihrem bisherigen Platz. Das Spiel hängt die sieben Nachbauten und die Werkstoffvarianten dahinter. Neu hinzugefügte Entwürfe kommen ans Ende. Namen, Farben und Werte darfst du bei gleicher ID und Vorlage aktualisieren. Beim Verringern der Sockelzahl entfallen überzählige Runen.

Entfernst du eine Datei, bleiben bereits erhaltene Gegenstände und angebrochene Truhen mit der zuletzt geladenen Vorlage nutzbar. Es gibt keine neuen Funde und keine Herstellung der entfernten Stücke. Installierst du die Datei wieder, erkennt der Spielstand die IDs. Bei einem Wechsel von einer Vorlage zu einer anderen **vergib immer eine neue ID**. Anderenfalls behält ein vorhandener Spielstand das alte Modell und kennzeichnet den Konflikt mit „Andere Vorlage“.


## Für die gemeinsame Entwicklung

Verwende Textschlüssel für die Übergabe zwischen den Arbeitsteilen. Numerische Gegenstandsnummern hängen vom Spielstand ab. Über `ar = g.inv.arsenal` und `ar.lookup["hw1_sword_0_0@mithril"]` findest du im Spiel die passende laufende Nummer. `ar.choices(id)` liefert ein Grundmuster und die zulässigen Varianten. `ar.variant_for(id, "mithril")` liefert bei einem unzulässigen Werkstoff −1. Im Format `heimweg.pack/1` bleiben die 1.380 ursprünglichen Vorlagen verfügbar. Werkstoff- und Nachbauschlüssel dienen der Entwicklung im Spielcode.

Die Werkstoffe und ihre Quellen stehen in `game/arsenal/materials.json`. Die Kombinationen in `game/arsenal/plans.json` bestimmen die Reihenfolge der Varianten. `game/arsenal/layers.bin` ordnet die Komponentenmasken nach Bildindex zu. Beide Exportprofile benötigen die Filter für JSON und BIN. Wenn die Zahl oder die Reihenfolge der Grundmuster oder Rezepte geändert wird, müssen auch die gespeicherten IDs migriert werden. Insbesondere können hinter dem Rezeptblock weitere Paketstücke stehen. Die Tests `qa/materials89.gd`, `qa/gear87_test.gd` und `qa/materials_test.gd` prüfen diese Übergänge.
