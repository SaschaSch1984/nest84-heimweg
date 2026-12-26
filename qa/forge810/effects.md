# 02 · Effekte und Übergaben für 01

Stand 0.8.9, Basis `671cc80ddd6a8130f7b440f7983468c273550a79`. Die folgenden Methoden liefern Vorschläge. 01 kontrolliert die Daten der tatsächlich getragenen Exemplare, führt alle Änderungen aus und verbucht jeden Vorgang einmal. Das Paketformat bleibt unverändert. Es gibt keine neuen Gear-IDs.

## Ausrüstung und Schwarze Rose

`adapter.gd.snapshot(g, policy)` liest Besitz, Zustand, `s.rose`, `g.academy.unlocked(2)` und den Spieltag. Über `policy.features` schaltet 01 einzelne Systeme mit booleschen Werten frei. Alle Schalter sind anfangs aus. 01 ordnet seine freigegebenen Eigenschaften über `policy.facts[full_key]` den Originalen zu, z. B. `black_rose`, `relic`, `curse`. Keine Übernahme aus Paketen, Skins oder Benutzereingaben. Nach Ausrüstungswechsel, Verschleiß, Reparatur, Paketwechsel und Änderungen an Freigaben die Daten aktualisieren.

* `F.equipment_effects(instance_id)` liefert das Einzelprofil. Die vorhandenen Basiswerte gelten weiter. 01 kann den Schmiedeanteil `value_delta` einmal einrechnen.
* `F.set_effects()` liefert `rose` und `monster`. Für Set- und Sondereffekte den zuletzt angewendeten Zustand durch dieses Ergebnis ersetzen. Die Einzelwerte in `stats` und `specials` nicht nochmals dazuaddieren.
* `effects.gd` prüft die tatsächlichen Schlüssel und Plätze gegen das Arsenal. Nur intakte, getragene, freigeschaltete Originale des Helden zählen. Verliehene, archivierte, konfliktbehaftete, kosmetische oder ausgelagerte Einträge bleiben außen vor. Die angelegte Vorlage zur optischen Übertragung hat keinen Einfluss auf die Effekte des Originals.

Für `rose` müssen `features.black_rose`, `rose == 1` und `rose_academy` gelten. Zusätzlich muss 01 pro Exemplar `black_rose = true` und `unlocked = true` bestätigen. Zugehörigkeit zu Rosenhof genügt dafür nicht. 01 legt die Zuordnung zum Geheimset noch fest.

`rose.count` zählt eindeutige Exemplar-IDs, Grundmuster und Plätze. Werkstoffvarianten teilen sich das Grundmuster. Bei Paketgegenständen gilt das Ursprungssymbol als Verweis auf die Vorlage. Die Plätze sind `weapon`, `head`, `necklace`, `shoulder`, `shirt`, `armor`, `gloves`, `belt`, `legs`, `boots`, `cloak`, `pack`.

| Teile ab | Ergebnis in `rose` | Anschluss bei 01 |
|---|---|---|
| 2 | `stats.mana = 30` | Manavorrat |
| 4 | `stats.life = 50` | Lebensvorrat |
| 6 | `stats.summon_pct = 10` | Beschwörungsstärke in Prozent |
| 8 | `stats.mana_regen_pct = 5`, `petals = true` | Regeneration und Rosenblätter |
| 10 | `guard_count = 1` | Genau einen Rosenritter über `guard_key` verwalten |
| 12 | `heerbann = true` | Fähigkeit über `ability_key` freigeben, Auslösung durch Spieler |

Beim Ablegen sinkt der Sollwert für den Ritter auf null, sobald weniger als zehn Teile zählen. Vorhandene Ritter anhand von `forge810.rose.guard` abgleichen. Für `forge810.rose.heerbann` bleiben Wirkzeit, Kosten und Abklingzeit bei 01. Diese Schlüssel bezeichnen Effekte.

## Optionale Balancevorschläge

Die Zahlen dieses Abschnitts sind Entwürfe für spätere Spieltests. 01 verwaltet Zeit, Treffer, Heilung, Chancen, Widerstandsgrenzen und die Zuordnung zu den Ausrüstungsstücken. `monster.stats` und `monster.specials` zählen jede gleichartige Wirkung höchstens einmal.

| Schalter | Merkmal auf dem Original | Wirkung |
|---|---|---|
| `monster` | `relic = slime` am Brustpanzer | 1 Haltbarkeit pro 60 s außerhalb des Kampfs bei 1 bis 99 Haltbarkeit |
| `monster` | `relic = frostwolf` an Rüstung | +12 % Kälteresistenz |
| `monster` | `relic = dragon` an Rüstung | +12 % Feuerresistenz und +5 % Einschüchterung |
| `monster` | `relic = vampire` am Ring | 3 % Lebensraub |
| `monster` | `relic = skeleton` an drei verschiedenen Rüstungsplätzen und Mustern | +10 % Stärke beschworener Untoter |
| `curses` | `curse = blood_price` | +4 Angriff, −12 Leben |
| `curses` | `curse = glass` | +6 Magie, −4 Schutz |
| `phoenix` | `relic = phoenix` an der Halskette | Einmal je Spieltag Rettung auf 25 % des maximalen Lebens |

Als Rüstung zählen `armor`, `head`, `shoulder`, `gloves`, `legs`, `boots` und `cloak`.

### Phönixrettung

01 ruft bei bestätigtem tödlichem Treffer auf den Helden `F.plan_phoenix(event)` auf. Das Ereignis enthält `hit_id` als Text, `target = "hero"`, `confirmed = true`, `fatal = true` und `day` als aktuellen Spieltag ab 1. Bei Erfolg prüft 01 den noch offenen Treffer und lässt `F.stage_transaction(plan, live_saved, live_context)` erneut prüfen. Nur bei Erfolg, unveränderter Revision und gültigem Treffer ersetzt 01 im selben Vorgang den tödlichen Ausgang durch die Rettung, beendet den Treffer und übernimmt `next_state`. `s.forge810.phoenix_day` gilt für alle Amulette desselben Spielstands. Ein Wechsel des Amuletts und ein Neuladen geben keine zweite Rettung am selben Tag frei.

## Werkstoffe und Beute

01 übergibt einen anrechenbaren Sieg an `F.on_defeat(event)`. Beispiel mit frei gewählten Testkennungen für Begegnung und Individuum.

```gdscript
var result = F.on_defeat({
    "encounter_id": "test.begegnung.8", "individual_id": "test.tier.3",
    "base": "hw001", "form": "hw001/iron", "cause": "player",
    "confirmed": true, "credited": true
})
```

* `form` darf fehlen, leer sein, der Grundart entsprechen oder eine vorhandene Unterart sein. Die Grundart bestimmt den Werkstoff über `arsenal.sources`. `result.material` informiert über die bestehende Zuordnung. Der Eisenschleim liefert damit Quarz. 01 führt die bisherige Vergabe genau einmal aus.
* `uses` enthält passende vorhandene Bauprofile mit `profile`, `part` und `units`. Die Mengen beschreiben den Bedarf bei der Herstellung.
* Bestehende Berufsboni bleiben bei 01. Für `features.profession` liefert 01 den zum Beruf und Werkstoff passenden ganzzahligen Wert `policy.profession_pct`. Nur bei Stufen 0 und 1 und bekannter Verwendung gibt es einen Vorschlag für eine zusätzliche Einheit desselben Werkstoffs. 01 würfelt für `bonus.chance_pct` höchstens einmal, maximal 20 %.
* `ingredient` bleibt leer, bis 01 gemeinsam bestätigte Zuordnungen in `policy.form_yields[form]` hinterlegt und `features.form_yields` setzt. Es darf nur ein vorhandener anderer Werkstoff sein. Keine zusätzliche Gutschrift durch abgelöste Platten.
* Testfütterung, Wildtierabschuss durch andere Tiere, bereits abgerechnete oder verworfene Vorgänge sind ausgeschlossen. Sperrmerkmale sind `test`, `test_feeding`, `training`, `preview`, `wildlife_kill`, `settled`, `cancelled`. Optional kann 01 `context.settled_encounters` als Verzeichnis abgerechneter Kennungen ergänzen. 01 muss jede Begegnungskennung vor der Vergabe zentral prüfen und mit Fortschritt, Erfahrung und Beute zusammen abschließen. Mehrere Aufrufe mit identischen Eingaben liefern denselben Vorschlag.
* Bei fehlender gültiger Werkstoffquelle ist `ok = false`. Daraus folgt keine Entscheidung über sonstige reguläre Belohnungen. 01 kontrolliert auch diese.
* Für die Vorprüfung von `drop` bietet `effects.gd` die Methode `verified_drop(key, context)` an. 01 ergänzt dazu `context.packs` mit der Instanz aus `packs87.gd`. Zulässig sind aktive, paketkompatible Gear-Schlüssel wie `hw1_sword_0_0` oder bei geladenem Paket `mondhain.winterzahn`. Die endgültige Zuordnung bleibt bei `Packs87.link_rewards`.

## Spätere Übergaben und Hauswerkstatt

`effects_handoff.gd` ist ein getrenntes Werkzeug für den zukünftigen zentralen Besitzindex. Es gibt noch keinen Aufruf aus dem Hauptspiel. 01 liefert `context.holder_revision` als nichtnegative Ganzzahl sowie `context.holders[id]` mit `kind`, `root = true`, `granted = true` und dem passenden Schalter in `context.features`.

| Schalter | Art | Bedingung |
|---|---|---|
| `home` | `workshop` | `can_use_workshop(id, context)` verlangt `active` und `nearby` |
| `home`, `depot` | `stand`, `depot` | Freier passender Platz |
| `companion` | `companion`, `summon` | `can_reserve_return` für garantierte Rückgabe |
| `pockets` | `pocket` | Andere `host_instance`, nur Inhalte mit `container = false`, keine Rucksäcke, Köcher, Beutel oder Gürtel |
| `heirloom` | `heir` | Exemplar mit `heirloom` und bestätigte Nachfolge über `succession_confirmed` |

`plan_move(row, destination, context)` verlangt `instance_id`, `key`, `slot`, `holder`, `unique = true` und `movable = true`. Für eine Abgabe von `hero` muss das Ziel aktiv sein, `free > 0` und den Platz in `accepts` aufführen. 01 muss Schutz- und Belegungsmerkmale liefern, insbesondere `occupied` an gefüllten Behältern. Die Rückkehr zu `hero` setzt `row.return_reserved` oder `context.hero_space` voraus und ist auch nach dem Ende einer Beschwörung möglich. Erbschaft ist ein Eigentumswechsel.

01 prüft unter `expected_revision` die einzige Herkunft, Berechtigung und Zielkapazität erneut. 01 verschiebt dasselbe Exemplar in einem Vorgang und setzt erforderliche Reservierungen oder Eigentumswechsel dabei um. Für einen belegten Träger sperrt 01 Einschmelzen und erneute Ablage. Das Modul führt kein zweites Inventar.

## Einzeltest im Projektstamm

```sh
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --script "$PWD/qa/forge810/effects_test.gd"
```

Der Test nutzt das 0.8.9-Arsenal und das echte Mondhain-Paket. Er prüft unter anderem die sechs Schwellen, Dubletten, Paketentfernung und Wiederinstallation, Phönix nach binärer Serialisierung im Arbeitsspeicher, 108 Quellen, 448 Unterarten, Berufsgrenzen und die Bedingungen für Übergaben. Die Laufzeittests im integrierten Spiel sowie die sichtbaren Rosenblätter, Begleiter und tatsächlichen Transaktionen liegen weiterhin bei 01.
