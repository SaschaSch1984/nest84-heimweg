# Menschen und Völker

## Integration

`game/figures813/motion.gd` erzeugt in `attach()` für jede Person ein eigenes `People`. Nach der bisherigen Pose und der Fußkorrektur ruft `_context()` genau einmal je neu berechneter Pose `update(actor, delta, ctx)` auf. `release()` ruft `detach()` auf. Weitere Eingriffe in die Welt oder die Modellbibliothek entfallen.

| Eingang | Darstellung |
|---|---|
| `id`, `role`, vorhandene Modellart und Herkunft | Stabile Auswahl von Stoff, Haarlicht und Gestenphase ohne Zufallswurf. |
| `action = talk`, `look` als Weltpunkt auf Augenhöhe | Erst die Augen, dann Kopf und Oberkörper. Kurze Nickbewegungen und Mundbewegungen, bei freien Händen passende Gesten. |
| `bridge811`, `patrol811` | Wache hält Schild und Speer auch beim Ansprechen. Die Ausrüstung stammt weiterhin aus `roadcart811.gd`. |
| `travelling811` mit `action = unload` | Die Hände führen eine Kiste beim Heben, Wenden und Absenken. Im Gehen klingt die Bewegung aus. |
| `action = craft` | Die beiden Schmiedemodelle holen mit ihrem Hammer aus und federn nach. Andere passende Modelle greifen und prüfen Ware mit beiden Händen. |
| `attack > 0` | Die ursprüngliche Angriffspose behält Vorrang, auch direkt nach einem Gespräch. |
| `pace`, `lod`, `reduced` | Arbeit und Stehgesten klingen mit der Bewegung aus. Feine Fasern und Hautdetails werden in der Nähe zugeschaltet, sofern die Grafikstufe das zulässt. |

Die Augen folgen der übergebenen Spielzeit. Die Shader verwenden keine unabhängig weiterlaufende Uhr. Bei angehaltener Darstellung entfällt der Aufruf oder `ctx.paused` ist gesetzt.

## Modelle und Grenzen

- `people_face.gdshader` nutzt die vorhandenen Porträtkoordinaten, Haut- und Haarfarben. Jede Instanz erhält ihr eigenes Gesichtsmaterial. Beim Helden bleiben Outfit, Haltung und Hände vollständig beim bisherigen Modell.
- `people_weave.gdshader` nutzt die vorhandenen Kleidungsflächen der Bewohner. Sieben Rollen, vier Farbabstufungen und zwei Detailstufen ergeben höchstens 56 nach Bedarf erzeugte, danach unveränderte Materialien. Bestehende Abzeichen und die Windrose behalten ihre ursprüngliche Geometrie und Zuordnung. Externe Materialübersteuerungen behalten Vorrang.
- `people_parcel.gd` baut einmalig eine gemeinsam genutzte Frachtkiste mit einer Zeichenfläche. Sie erscheint nur am Händler. Der Bewegungsablauf bleibt am Platz. Das Spiel überträgt keine Ware an den Wagen, die Welt oder das Inventar.
- Die vorhandenen Arme haben keine gesonderten Ellbogengelenke. Die Gesten nutzen Arm und Oberkörper. Die Mundbewegung folgt einem Gesprächsrhythmus ohne Tonanalyse. Kampfmodelle wie `asgardfight`, `armor` und `crossbow` bleiben im Originalzustand.

## Wiederholbarer Einzeltest

Aus dem integrierten Projektstamm mit Godot 4.8 Standard ausführen.

```sh
godot --headless --path game --script "$PWD/qa/figures813/people.gd"
```

Der Lauf mit Godot 4.8.stable.official.6b1d9928d ergab 1.128 erfolgreiche Prüfungen bei 52 Modell- und Volksvarianten. Der Test umfasst unter anderem zwei Instanzen mit gemeinsamem Ausgangsmodell, entgegengesetzte Blicke, Anhalten und erneutes Zeichnen, die drei Entfernungsstufen, sechs Arbeitsgesten sowie 30 Bogenschützenposen direkt nach dem Gespräch. Die beiden Händlermodelle hoben die Kiste bei 60 Schritten pro Sekunde um 34,2 bzw. 32,9 cm. Bei vollständig gefasster Kiste blieb die größte gemessene Abweichung zwischen Handpunkt und Griff unter 0,001 mm.

Der Einzeltest prüft Modell-, Material- und Bewegungsdaten. Die Bildqualität und der tatsächliche Spieleinstieg gehören zur gemeinsamen Abnahme.
