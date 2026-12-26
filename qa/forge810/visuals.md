# Schmiede 02 · Darstellung und Anschlüsse

Ausgangsstand 0.8.9, Commit `671cc80ddd6a8130f7b440f7983468c273550a79`, Godot 4.8 Standard. Die folgenden Anschlüsse sind Vorschläge für 01. Die Testklasse `PreviewHero` in `visual_test.gd` führt sie schon mit dem unveränderten 0.8.9-Darsteller aus.

## Inventar, Werkbank und Kostüm

`View` steht für `preload("res://forge810/appearance.gd")`. `View.icon(v)` liefert ein eigenständiges transparentes 192×192-Bild aus dem importierten Waffenatlas und den Komponentenmasken der Waffenkammer. Sowohl `plan.visual` als auch `forge.visual_state(id)` sind gültige Eingaben. Die Bearbeitung lässt die Vorlage unverändert. Ein leerer Eintrag liefert ein transparentes Bild. Der Arbeitsspeicher hält eine Atlas-Seite und bis zu 32 fertige Kacheln. Bei einem Wechsel des Paketbestands kann 01 `View.reset_cache()` aufrufen.

Nach `Arsenal.clothe(config)` beim Kleiderwechsel erstellt 01 eine Zuordnung von **getragenem Vollschlüssel** zu Darstellungsdaten. Für Paketgegenstände gilt der öffentliche Schlüssel ohne internes `user/`. Die Zuordnung muss auch die gewünschten Fingerringe enthalten. Bei einer optischen Übertragung liefert `visual_state` bereits das Aussehen und die Werkstoffe des Vorbilds. Der echte Vollschlüssel bleibt der Schlüssel der Zuordnung.

```gdscript
var by_key := {}
for key in worn_keys:
    var id = forge.instance_for(key)
    if id != "":
        by_key[key] = forge.visual_state(id)
var next = View.outfit(config, by_key)
actor.outfit(next)
mount.bind(actor, forge.apply_environment(weather))
```

Der Adapter behält ausgeblendete Plätze, Ringbreiten und Waffengriff der Ausgangskonfiguration bei. `View.avatar_row(v)` liefert die einzelne Modellzeile, etwa für einen Anprobebereich. Beide Hilfen arbeiten auf Kopien. Für die optische Zuordnung müssen weder Inventar noch Spielstand umgeschrieben werden. Die öffentlichen Eingaben sind durch die Fassade aufbereitete Werte. Bei eigenen Werkzeugen sind die Schlüssel und Typen der Beispieldaten in `visual_test.gd` zu beachten.

## Drei gezielte Ergänzungen in der Figurenzeichnung von 01

Diese drei bedingten Verzweigungen sind in `visual_test.gd` mit einem abgeleiteten Darsteller ausführbar. Die Standardpfade bleiben im Hauptspiel erhalten.

- In `_weapon(hand,w)` bei einem Helden mit `_kit("weapon").has("forge810")` zuerst `preload("res://forge810/visual_weapon.gd").new().build(self,hand,_kit("weapon"))` ausführen und zurückkehren. Die übrigen Waffen gehen über den bisherigen Aufbau.
- In `_dye` nach dem vorhandenen Hemd-Farbabgleich bei `row.has("forge810")` den Wert `View.fabric(row,dye,key)` verwenden. Die Farbmarkierung grenzt Kleidungsstoff innerhalb zusammengefasster Körpermeshes von Haut ab.
- In `_magic` bei `row.has("forge810")` den Wert `View.edging(row,outfit_data.get("glow",{}).get(key))` verwenden. Das berücksichtigt Einlagen, Verzauberung und Runen.

Der Waffenaufbau erweitert die zwanzig bestehenden Familien. Hals, Schultern, Kleidung, Rüstung, Zubehör und Finger verwenden die Schnittmuster und Gelenke aus 0.8.9. Die Texturen im Inventar sind gezeichnete Ansichten. Am Modell wirken die Bauteilfarben und die vorhandenen Werkstoffklassen. Wo die Vorlage mehrere Teile auf derselben Farbfläche abbildet, kann die spätere Schicht überwiegen. Eine neue Silhouette pro Material ist nicht erforderlich.

## Holster, Wetter und Entfernung

`var mount = preload("res://forge810/visual_mount.gd").new()` einmal je Darsteller anlegen und für seine Lebensdauer halten. Nach `actor.outfit(...)` binden und erst nach dem regulären `actor.pose(...)` den Wert `mount.set_draw(progress)` setzen. 0 bedeutet eingesteckt, 1 vollständig gezogen. Solange die Waffe vom Arm entkoppelt ist, muss der Aufruf jeder neuen Körperpose folgen. Es gibt keine eigene Uhr, keine Treffersteuerung und keine Steuerung des menschlichen Arms. 01 legt das Verhältnis zwischen Ziehen, Handbewegung und den Kampfphasen fest. Beim Entfernen zuerst `mount.unbind()` aufrufen. Das löst den Zwischenknoten und stellt die vorherigen Mesh- und Materialreferenzen wieder her.

Das Holster sitzt je nach Familie an Hüfte oder Rücken. Für eine ausgewählte Scheide gibt es einen angepassten Körper, beim Säbel einen gebogenen Verlauf. Andere Waffen erhalten Halteriemen. Das Schmiedezeichen ergibt am Halter ein kurzes Punzmuster. Die lesbare Beschriftung gehört zur Werkbank. Bindungsbänder, Klingensterne und Leuchten wachsen mit der Stufe. Die vier Verschleißstufen übernehmen die Bruchkanten und Abriebformen der Waffenkammer.

Bei Wetter- oder Entfernungswechsel `mount.apply_environment(forge.apply_environment(weather))` aufrufen. Nässe verändert Glanz und Helligkeit. Schnee bevorzugt nach oben zeigende Flächen. Schlamm wirkt an Schuhen stärker. Innenräume setzen die drei Werte auf null. Die Farbkanäle der gemeinsamen Originalmeshes bleiben unverändert. Nur der jeweilige Darsteller erhält lokale Materialüberschreibungen.

| Detailstufe | Darstellung |
| --- | --- |
| 0 | Nahe Flächen mit Maserung, Faser, Glanz, Kratzern und bewegtem Runenlicht |
| 1 | Originalgeometrie mit reduziertem Materialaufwand |
| 2 | Vereinfachtes Waffenmodell, beim ersten Wechsel erzeugt und anschließend wiederverwendet. Reduzierter Stoffshader und ruhiger Umhang |

Der Körper selbst bleibt das Modell der Hauptentwicklung. Das Modul verändert weder Kollisionskörper noch Licht, Weltzeit oder globale Grafikeinstellungen.

## Prüfungen und Aufnahmen

Die folgenden Befehle gelten im Projektstamm nach dem gewöhnlichen Godot-Import. Ein eigener temporärer Datenordner hält die Tests vom Spielstand getrennt.

```sh
out="$(mktemp -d)"
export XDG_DATA_HOME="$out/data"
godot --headless --path game --script "$PWD/qa/forge810/visual_test.gd"
FORGE_PORTRAITS="$out" godot --headless --path game --script "$PWD/qa/forge810/visual_gallery.gd"
FORGE_MESH="$out/forge_mesh.png" godot --headless --path game --script "$PWD/qa/forge810/visual_test.gd"
```

Der normale Test prüft 35 Objektarten, 49 Typ-/Gewichtskombinationen und 20 Waffenfamilien einschließlich Ausrüsten, Klima, Griff, Fernmodell, getrennten Exemplaren und unberührter Ausgangskonfiguration. Die Galerie erzeugt 43 Inventarbilder und `poses.json` mit den zugehörigen Textschlüsseln und Bauteilen.

Die optionale CPU-Projektion zeichnet die tatsächlich erzeugten 3D-Dreiecke mit Tiefenpuffer, Vertexfarben und einfacher Prüfbeleuchtung in ein transparentes PNG. Links trägt der Held das Langschwert Südtor mit Mithril, Drachenleder, Gold, Rubin und Rosenholz. In der Mitte ist der Zweihänder Südtor in der Rosenholzscheide zu sehen, rechts der Zauberstab Südtor. Die Darstellung belegt die Geometrie und die Materialfarben. Die räumlichen Shader und die GPU-Leistung müssen auf einem Rechner mit Grafiktreiber geprüft werden.

Bei einem aktiven Display kann 01 beide Renderer mit der gleichen Testszene prüfen. Die Aufnahmen zeigen das Testgestell mit drei Figuren und eigener Prüfbeleuchtung, keine Szene aus einem Spielstand.

```sh
FORGE_SCENE="$out/compat.png" godot --rendering-method gl_compatibility --resolution 1920x1080 --path game --script "$PWD/qa/forge810/visual_test.gd"
FORGE_SCENE="$out/forward.png" godot --rendering-method forward_plus --resolution 1920x1080 --path game --script "$PWD/qa/forge810/visual_test.gd"
```

Offen für die zentrale Abnahme bleiben die echte GPU-Darstellung, die Bildrate auf der RTX 3070, die Übergänge mit den finalen Handanimationen sowie die Kontrolle aller Kombinationen mit Schild, Rucksack, Köcher und Umhang auf Überschneidungen.
