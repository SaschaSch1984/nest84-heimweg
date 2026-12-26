# Die Seele der Schmiede

Die Anbindung an das Hauptspiel erfolgt über `game/smith.gd`. Für die Integrationstests siehe [TESTING.md](../../TESTING.md). Die nachfolgenden Prüfungen beschreiben den isolierten Modulstand auf Basis von 0.8.9.

## Schnittstellen

| Bereich | Datei unter game/forge810 | Aufgabe in 01 |
|---|---|---|
| Dienst, Teilstand | `forge.gd`, `ledger.gd` | Nach Aufbau der Kataloge und Besitzer laden, Integrität prüfen, zentral speichern |
| Bestand und Rezepte | `adapter.gd`, `recipes.gd` | Vollständigen Bestand liefern, Auftrag freigeben, einmalig verrechnen |
| Fenster | `workbench.gd`, `ui_emblem.gd` | Im HUD öffnen, zentrale Eingaben blockieren, Signal beantworten. Siehe [Werkbank](ui.md) |
| Kacheln und Figuren | `appearance.gd`, `visual_weapon.gd`, `visual_mount.gd`, `visual_proxy.gd`, `visual_weather.gdshader` | Bei Kleiderwechsel, Handpose, Wetter und Distanz anschließen. Siehe [Darstellung](visuals.md) |
| Boni und Übergaben | `effects.gd`, `effects_handoff.gd` | Effekte gezielt freischalten, Ereignisse prüfen, Besitz und Belohnungen zentral verwalten. Siehe [Effekte](effects.md) |

### 1 · Initialisierung und Datenhoheit

Die Namen `g`, `inventory_revision` und `facts_by_key` unten stehen für die von 01 bereitgestellte Spielinstanz, eine monoton erhöhte Revision und zusätzliche, vom Hauptspiel bestätigte Besitzmerkmale. Eine Dienstinstanz gehört zu genau einem geladenen Spielstand. Beim Slotwechsel alle offenen Angebote verwerfen.

```gdscript
const Forge = preload("res://forge810/forge.gd")
const Adapter = preload("res://forge810/adapter.gd")
var forge = Forge.new()

func sync_forge(g, inventory_revision, facts_by_key):
    var policy = {"revision": inventory_revision, "facts": facts_by_key}
    var ctx = Adapter.snapshot(g, policy)
    return forge.init_state(g.s.get("forge810", {}), ctx)
```

Der Adapter liest Inventar, Lager, Itembox, Depot, Werkstoffvorrat, Berufsstufen, Erz, Münzen, Namen, Haltbarkeit, Runen, Verzauberung und den vorhandenen Fortschritt der Waffe. Nach jeder relevanten Änderung und vor der Buchung neu lesen. Keine Abfrage pro Bild. Im erweiterten Besitzmodell ergänzt 01 die Angaben über Besitzer, Verleih, Schutz, Ständer und belegte Geheimfächer. Wenn neue Ablagen außerhalb der bisherigen Inventarlisten liegen, muss 01 deren Einträge im selben `ctx.owned` ergänzen. Auch ausgelagerte Stücke bleiben im Besitzindex.

* Öffentliche Schlüssel sind beispielsweise `hw1_sword_0_0`, `hw1_sword_0_0@mithril` und `mondhain.winterzahn`. Das interne Paketpräfix entfernt der Adapter. Doppeldeutige öffentliche Schlüssel bleiben für die Bearbeitung gesperrt. Die Kategorie ergibt sich aus dem tatsächlichen Arsenal. Es gibt keine neuen Paketfelder, Ausrüstungs- oder Beute-IDs.
* Der Teilstand `s.forge810` enthält `v = 1`, `rev`, `instances` und `phoenix_day`. Nur bearbeitete Exemplare benötigen einen Eintrag. Der Schlüssel in `instances` ist der vollständige Katalogschlüssel. Gespeichert werden `id`, `parts`, `paid`, `quality`, `name`, `mark`, `skin` und `heirloom`. `paid` enthält die belegte Menge pro noch eingebautem Teil. Keine Laufzeitobjekte und keine numerischen Gegenstandsverweise im Teilstand.
* Fehlende Daten, `null` und `{}` starten leer. Bei `ok == false` bleibt der vorhandene Stand erhalten. Den Fehler anzeigen und die Schmiede gesperrt lassen. `export_state()` liefert bei diesem Fehler `null`, sonst eine unabhängige Kopie. Weder löschen noch stillschweigend neu anlegen. Paketplätze zuerst mit dem alten `gear87` und `hw_front` wiederherstellen, damit archivierte Schlüssel erhalten bleiben.
* `instance_for(key)` und `key_for(instance_id)` lösen den aktuellen Besitzerindex auf. Alte Stücke haben bis zur zentralen Umstellung eine schlüsselgebundene Identität `alt/<key>`. Neuanfertigungen aus dieser Werkbank erhalten `esse/<Folgenummer>`. Die Folge läuft über alle bestätigten Revisionen des Slots. 01 muss beim endgültigen Entfernen eines Gegenstands auch seine Schmiededaten und zentralen Referenzen im selben Vorgang auflösen. Beim bloßen Umlagern die Identität beibehalten. Bei erneutem Erwerb über andere Quellen verhindert 01 die Wiederverwendung alter Bindungen. Mehrere Exemplare desselben Vollschlüssels benötigen die angekündigte zentrale Umstellung.
* Die lokale Schutzgrenze beträgt vorläufig 1 MiB und 4.096 bearbeitete Einträge. `policy.max_bytes` kann das Budget für den nächsten Vorgang senken. 01 prüft die tatsächliche **gesamte** zukünftige Datei einschließlich 4 Byte Längenfeld auf weniger als 8.388.608 Byte. Die Migration auf `heimweg_0810_N.sav` und alle Sicherungen bleiben bei 01.

### 2 · Beispiel und Buchung

```gdscript
var request = forge.current_request("hw1_sword_0_0")
request.parts = {"blade": "mithril", "grip": "dragonleather", "pommel": "ruby"}
request.name = "Nachtzorn"
request.mark = "N84"
var quote = forge.preview_recipe(request)
var plan = forge.plan_craft(request)
```

Bei Schmiedestufe 10, ohne Hammer und mit vollständigem Vorrat benötigt dieses Beispiel 2 Mithril, 1 Drachenleder, 1 Rubin, 192 Kupfer und 5 Erz. Es erreicht im Entwurf die Qualität „Vollendet“. Für eine bereits vorhandene Ausführung immer mit `current_request` starten. Ein übergebenes `parts` ersetzt die komplette Belegung, eine fehlende Angabe lässt sie bestehen. Ein durch `@material` bestimmter Platz bleibt fest. Das Rezept darf bis zu sechs Teile tragen. Leere Namens- und Zeichenfelder bewahren vorhandene Angaben.

1. `preview_recipe` und `plan_craft` produzieren dieselbe Kalkulation. Die Aktion ist `craft` oder `reforge`. Der Plan enthält Schlüssel, ID, Token, Kosten, Vorschau, Ausgangswerte und den vorgeschlagenen Eintrag. UI-Anfragen haben keinerlei Schreibrechte. Nur gültige Pläne weitergeben. Bei fehlenden Materialien Stufe 2 ausschließlich nach Zustimmung `buy_tier2` setzen. Stufen 3 und 4 bleiben bei Fehlmengen gesperrt.
2. Zum Einschmelzen `forge.plan_salvage({"instance_id": iid})` verwenden. Die Rückgabe ist die abgerundete Hälfte der nachgewiesenen, weiterhin verbauten Menge je Material. Entfernte Teile und unbestätigter Altbestand liefern keinen Ertrag. Bei leerem Ertrag wird abgelehnt. Die zweite Bestätigung erfolgt erst im Fenster.
3. Im zentralen Vorgang `forge.stage_transaction(plan, live_saved, Adapter.snapshot(g, live_policy), confirm_salvage)` aufrufen. `live_saved` ist der aktuelle Teilstand. `confirm_salvage` ist nur nach der separaten Bestätigung wahr. Bei abweichendem Angebot, inzwischen fehlender Berechtigung oder ungültigen Werten abbrechen. Die Wetterlage darf sich ändern.
4. 01 vergleicht `result.expected` unter seiner Schreibsperre mit beiden tatsächlichen Revisionen. Nur bei `result.ok` und übereinstimmenden Revisionen den neu berechneten `result.plan` verwenden. Bestand, Besitz und gesamtes Speicherbudget vor jeder Änderung prüfen. `costs.coins` enthält alle Zukäufe. `costs.ore` einmal abziehen und nur `costs.stock` aus dem Lager nehmen. `costs.buy` ist bereits eingepreist. `costs.used` ist die Summe der eingesetzten Materialien. Die bisherige Standardherstellung und die Materialabbuchung für Varianten hier nicht erneut ausführen.
5. Bei Herstellung genau ein Stück vergeben. Beim Umschmieden bleiben das vorhandene Stück, sein Katalogschlüssel und seine ID erhalten. `s.aliases` bei Namensänderung spiegeln. Die vorhandenen Felder für Runen, Magie, Abnutzung, Bindung und Erinnerungen bleiben maßgeblich. Eine kosmetische Vorlage steuert allein die Darstellung. Beim Einschmelzen das Original und abhängige Referenzen entfernen, dann nur `returns` gutschreiben. 01 entscheidet über Berufserfahrung und weitere Fortschritte.
6. 01 übernimmt alle Änderungen einschließlich `result.next_state` als **einen** Vorgang, erhöht die Inventarrevision und speichert zentral. Bei Fehlschlag vollständig zurückrollen. Ein zweiter Aufruf ohne zentrale Übernahme wäre weiterhin eine reine Vorschau. Die Revision des Hauptspiels muss sich auch bei relevanten Änderungen außerhalb der Schmiede erhöhen. Dienst vor dem nächsten Auftrag neu synchronisieren.

### 3 · Darstellung, Kampf und Balance

* `apply_environment` akzeptiert `wetness`, `snow`, `mud` von 0 bis 1, `lod` von 0 bis 2 und `indoor`. `visual_state(instance_id)` enthält Farben, Teile, Namen, Verschleiß und die optische Stufe. Die vier Zustandsbereiche sind 70–100, 35–69, 1–34 und 0. Bei Bruch erlöschen die Runen. Die Inventarklinge verliert ihre Spitze. Die Darstellung erneuert sich bei Änderungen und verwendet die bestehenden Assets.
* `on_hit` erwartet nach bestätigtem Treffer `confirmed`, `hit_id`, `instance_id` und optional `previous_level`. Erst die zentrale Bindung aktualisieren. Die Antwort enthält Darstellungsdaten und `evolved` beim Überschreiten einer Schwelle. Ein kurzlebiger Puffer über 64 Treffer dient nur der Anzeige bis zum nächsten Laden des Zustands. 01 führt den verbindlichen Ereignisabgleich. Treffer, Fortschritt und Schaden werden in 02 nie gebucht.
* `equipment_effects(instance_id)` liefert `profile` und bei aktivem Original `value_delta` relativ zum 0.8.9-Wert. `profile.value` ist der gesamte neue Grundwert. `hardness` ist der Haltbarkeitsfaktor in Prozent, `delay` die Angriffspause in Sekunden und `power` der Schadensfaktor. Die Profilwerte ersetzen die zugehörigen Ausgangswerte. Runen, bestehende Aufwertungen und Pfadboni anschließend einmal wie bisher berücksichtigen. Zusätzliche Sockel und Stauraum entstehen durch die Bauteile nicht.
* Qualität, Profilgrenzen, Arbeitslohn und Umbaukosten sind Spieltestentwürfe. Der Qualitätswert ist deterministisch und stammt aus Berufsstufe, Anzahl und Stufen der Teile. Das Umschmieden verbraucht nur die neu eingesetzten Teile. Rein optische Änderungen kosten im Entwurf 3 Kupfer.
* Für `set_effects()`, `plan_phoenix(event)`, `on_defeat(event)`, den Schutz vor Mehrfachvergabe und spätere Besitzerwechsel gilt [der Effektvertrag](effects.md). Die erweiterten Schalter bleiben bis zur aktiven Freigabe durch 01 aus. Der Eisenschleim behält Quarz. 02 würfelt keine Beute aus.

## Reproduzieren

Im Projektstamm mit Godot 4.8 Standard unter Linux und dem Originalpaket Mondhain ausführen.

```sh
bash qa/forge810/check.sh
```

Der Aufruf importiert Ressourcen und legt je Prüfung ein neues temporäres Profil an. Ein optionales Argument bestimmt das Protokollverzeichnis. `GODOT` kann den vollständigen Engine-Pfad enthalten. Für die zusätzliche CPU-Modellansicht vor dem Aufruf `FORGE_MESH` auf eine beschreibbare absolute PNG-Datei setzen. Für Bilder und Messbedingungen siehe [Grafik](visuals.md) und [Fenster](ui.md).

`core_test.gd` prüft Rezeptregeln, Varianten, Datenvalidierung und Transaktionsvorschläge. `effects_test.gd` prüft die Erweiterungen. `ui_test.gd` bedient das echte Fenster. `visual_test.gd` benutzt die Basisfigur mit den vorgeschlagenen Anschlüssen. `bridge_test.gd` startet die echte Hauptszene in einem leeren Testprofil mit 0.8.9, simuliert dort die Buchung durch 01 und lässt ausschließlich das vorhandene Spiel speichern. Für 0.8.10 muss 01 diesen Test nach seiner Migration auf die neuen Dateinamen und Versionsprüfungen umstellen.
