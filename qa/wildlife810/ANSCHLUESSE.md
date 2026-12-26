# Vorschlag an 01 · Anschlüsse im Hauptspiel

Alle folgenden Ausschnitte sind Anschlussvorschläge. Im Änderungssatz bleiben die gemeinsamen Dateien unverändert. Die Tests `real89.gd` und `food89.gd` zeigen vollständige Aufrufe gegen die vorhandene Hauptszene.

## 1 · Spielerprofil und Speicherung

In der zentralen Steuerung je geladenem Slot genau eine Instanz von `wildlife.gd` und `link.gd` halten. Beide gehören außerhalb der Speicherdaten in die Laufzeit. Den Einstieg über `main.gd` wählen. Die Wildnis liest Konstanten aus `wild86.gd`. Ein umgekehrtes `preload` direkt dort könnte eine zyklische Abhängigkeit erzeugen.

```gdscript
const Wildlife = preload("res://wildlife810/wildlife.gd")
const WildlifeLink = preload("res://wildlife810/link.gd")
var animals = Wildlife.new()
var views = WildlifeLink.new()

# Nach wild86.init_save(), bevor reguläre Wildgegner zugeordnet werden
var status = animals.init_state(s.get("wildlife810"), {
    "wild_seed": s.wild_seed, "period": wild86.period()
})
```

Bei `status.ok == false` den Originalblock erhalten und für diesen Slot keine Rückschreibung auslösen. Eine fremde Version oder ein abweichender Welt-Seed wird abgewiesen. `status.ignored` zählt übersprungene fehlerhafte Tiere. Vor dem zentralen Speichern bei gültigem Zustand `s.wildlife810 = animals.export_state()` übernehmen. `audit_state()` meldet Blockgröße in Bytes, aktive und gespeicherte Tiere, Bindungen und den Begleiter. Vor dem Schreiben weiterhin den vollständigen Spielstand gegen 8 MiB prüfen. Die Migration auf `heimweg_0810_N.sav` samt Sicherungen gehört 01.

Form und Mahlzeiten einer echten Einheit haben beim erneuten Zuordnen Vorrang. Fehlt im direkten Aufruf die Form, bleibt die gespeicherte Form erhalten. Die Hauptentwicklung stellt Position und tatsächliche Lebenspunkte wieder her. Andernfalls kann eine frische 0.8.9-Einheit volle Lebenspunkte haben, obwohl die Wildnis noch eine Verletzung kennt. `describe(id).hp_ratio` liefert den letzten bestätigten Anteil. Nach zentraler Heilung den neuen Anteil synchronisieren.

## 2 · Scout, Wiedersehen und Modell

In `wild86.scout()` erst nach erfolgreicher Platzierung und `u.merge` mit `cell86`, `pack86` und `period` zuordnen. Das zusätzliche Argument `returning_id` ist optional. Bei normaler Erstbegegnung leer lassen.

```gdscript
var row = g.views.bind(g.animals, u, g.room)
if not row.is_empty():
    var ids = g.views.identity(u)
    # ids.entity_id ist dauerhaft, ids.encounter_id bezeichnet diese Begegnung.
```

Der direkte Aufruf `individualize(encounter)` erwartet `placed = true`, `base` oder `id` als Grundart, `period`, `pack86` und `p` als Vector2. Optional sind `form`, `biome`, `meals`, `forage`, `wild_seed` und `returning_id`. Beim Futter ist `biome` der Lebensraum von `Beasts.habitat`, der Familienwurf verwendet weiterhin `wild86.region`. Der Adapter nutzt die reale Einheit. Er trägt keine Referenzen in `u` oder `s` ein.

- Die ursprüngliche Kennung besteht aus Welt-Seed, Wache, Grundart und `pack86`. Zellen mit mehreren Familien haben verschiedene Platzschlüssel. Die Zufallsmerkmale verwenden eine eigene Godot-Zufallsfolge. `returning(base, biome, period)` bietet nur geeignete frühere Tiere an. Erst nach einem regulären Treffer derselben Art und Region darf 01 eine Kennung an `bind` weiterreichen. Die neue Begegnung erhält eine eigene Kennung. Dabei gibt es keinen neuen Wurf.
- Ein leeres Ergebnis lässt die Einheit auf dem Standardpfad. Auftragsgegner, Innenräume, Lockversuche, geschützte Flächen, unbekannte Modelle und unbestätigte Platzierungen sind ausgenommen. Niemals einen Ersatzgegner würfeln. Die Weltkarte bleibt unverändert.
- Vor der Entfernung des Actors `views.release(animals, u)`, beim Szenen- oder Slotwechsel `views.clear(animals)` aufrufen. Vor einem tatsächlichen Körperwechsel `views.before_form_change(u)`. Anschließend den neuen Zustand mit `views.refresh(animals, u)` binden. Nach der regulären Pose sichtbarer Tiere `views.pose(u, delta)` aufrufen.
- `animals.apply_environment({wetness, snow, mud, indoors, night, lod, lod_by_id})` übernimmt den vollständigen Wetterstand. Nässe, Schnee und Schlamm werden auf 0 bis 1 begrenzt, unter Dach auf null gesetzt. `lod` ist 0, 1 oder 2. Die optionale Zuordnung `lod_by_id` hat je Tier Vorrang. Bei Änderungen betroffene Ansichten aktualisieren. Größenfaktoren verändern den Modellzweig. Kollision und die endgültige Platzierung von Namensschild und Trefferanzeige bleiben bei 01.

## 3 · Verhalten und Ernährung

`tick_wildlife(delta, context)` erhält die Spielzeit, aktuelle Wache und reale Positionen und liefert höchstens fünf reguläre Entscheidungen je Spielsekunde. `plan_behavior(entity_id, context)` ist eine Vorschau. Die Einzelheiten stehen in [behavior.md](behavior.md). Die Hauptentwicklung prüft Weg, Hindernisse, Schaden, Kosten und Nahrungsquellen. Vorhandene Kampf- und Futtertimer dürfen pro Handlung nur einmal laufen. Ein Wechsel der Wache nach sechs Spielstunden lässt sich auch über `advance_watch(period)` melden.

Für eine echte Mahlzeit entscheidet 01 über die Portion und ruft einmal `wild86.feed(u, portion)` auf. Erst danach erhält 03 den bestätigten Zustand. Das folgende Beispiel setzt eine noch gültige Tierkennung und eine von 01 erzeugte Ereigniskennung voraus.

```gdscript
var meal = views.identity(u)
meal.merge({"event_id": transaction_id, "confirmed": true, "sandbox": false,
            "meals": u.meals.duplicate(), "forage": u.forage, "form": u.form})
if not animals.sync_food(meal).is_empty():
    views.refresh(animals, u)
```

Die letzten fünf Portionen laufen von alt nach neu. Die bestehende Funktion `Eco.resolve` entscheidet die Form. Die kostenlose Testfütterung auf einer getrennten Vorschau durchführen. Bei Verwendung eines lebenden Testobjekts vorher `isolate_test(id)` prüfen, den Bezug lösen und alle zentralen Folgen einschließlich `wild_meals`, Beute, Rekorden und Geschichten sperren. Bei ausbleibender Isolierung abbrechen. Die fachliche Sperre in 03 kann die bereits vorhandenen zentralen Buchungen von 0.8.9 nicht abschalten.

## 4 · Treffer und genau eine Entscheidung zur Beute

Eine schreibende Rückmeldung trägt in der Regel `entity_id` und `encounter_id` aus `views.identity(u)`, dazu `confirmed = true`, `sandbox = false` und eine zentrale eindeutige `event_id` aus maximal 96 Zeichen. Erlaubt sind ASCII-Buchstaben, Ziffern, Punkt, Unterstrich, Doppelpunkt, Bindestrich und Schrägstrich. Für Dialoge und den Wechsel des Begleiterplatzes genügen die jeweils beschriebenen Angaben und eine eigene bestätigte Ereigniskennung.

1. `on_hit(event)` nach einem tatsächlichen Treffer mit `hp_ratio` zwischen 0 und 1 sowie `cause` aufrufen. Unter 60 % bleibt eine Narbe, unter 35 % kann ein geeignetes Teil sichtbar brechen. Über 85 % wird der Bruch zurückgesetzt. `fracture` ist rein optisch. Die sechs letzten Trefferkennungen je Tier sperren kurze Wiederholungen.
2. `on_defeat(event)` vor Entfernung der Bindung aufrufen. `outcome = "creature_down"` unterscheidet `cause` mit den Werten `player`, `companion`, `wildlife` und `environment`. Das Ergebnis enthält Grundart, Form, Tierkennung, Begegnungskennung, Ursache und Ereigniskennung. Nur `review = true` eröffnet eine zentrale Entscheidung.
3. **Zuerst die Todesursache prüfen.** Für Wildtier- und Umwelttod den Tod im Hauptspiel abschließen, ohne die bestehende Spielerbelohnung aufzurufen. `fight.gd` vergibt im alten Pfad bereits Zähler, Erfahrung, Münzen, Trophäen und Beute. Ein späterer Abzug wäre zu spät. Für Tests gilt dieselbe Sperre.
4. `yield_candidates(report)` ist eine lesende Anfrage. `material_hint` zeigt die geprüfte Grundartzuordnung, `additional` bleibt bis zur gemeinsamen Freigabe leer. `hw001/iron` liefert über `hw001` ausschließlich den vorhandenen Hinweis `quartz`. Kein künstlicher `drop`, keine Plattenvergütung. Berufsbonus und optionale Zutaten entscheidet 01 gemeinsam mit 02. Die Grenze für einen neuen Bonus auf geeignete gewöhnliche Materialien beträgt 20 %.
5. Mit `(encounter_id, event_id)` als Transaktionsschlüssel einmalig entscheiden. Die zentrale Buchung, ein eventueller 02-Bonus und `settle_defeat(decision)` müssen im selben Speicherschritt abgeschlossen werden. `decision` enthält dieselben Kennungen und Bestätigungsfelder plus `credited = true` oder `false`. Nur eine positive Entscheidung schreibt einen Rekord. Danach ist die Meldung geschlossen. `pending_reports()` nach dem Laden gegen das zentrale Transaktionsprotokoll prüfen. Niemals eine bereits verbuchte Belohnung erneut ausgeben.
6. Bei bestätigter Bossbegegnung kann `story_action` danach mit derselben Ereigniskennung den Erzählpfad beenden. Siehe [tales.md](tales.md). Die aktuelle Wache und die bestätigte Sichtung müssen übereinstimmen.

Für eine tatsächliche Spielerniederlage nach abgeschlossener Rettungsprüfung `outcome = "player_down"`, `cause = "creature"` und `rescued = false` melden. Erst dann entsteht ein Rivale. Eine Phönixrettung verhindert diesen Eintrag. Der Namenszusatz, maximal fünf Ränge und `power_multiplier` sind Vorschläge. Der Faktor erhöht sich für „kräftig“ um 0,10 und je Rang um 0,06. 01 entscheidet über die tatsächlichen Kampfwerte.

## 5 · Pflege, Jagdbuch und Gefährten

- `field_notes(id)` zeigt Name, Art, Form, Merkmale, Region, Futterfortschritt, erlaubte Futterprofile und Bindung. `rivals()` liefert die wiedererkennbaren Gegner. `observe(event)` protokolliert eine echte Sichtung. `journal()` liefert bestätigte Jagden, Rekorde und gesichtete Formen. `trail` gibt Theo eine lokale Richtung. `rumors`, `sightings` und `logbook` liefern die Texte für Orte und Menüs von 01.
- Bei `preview_care(request)` die Tier- und Begegnungskennung, `day`, `period`, `action` und gegebenenfalls `food` übergeben. Ein leeres Ergebnis sperrt die Handlung. Der Vorschlag verändert weder Tier noch Inventar. 01 prüft die tatsächliche Ressource und bestätigt unmittelbar danach mit `care(event)`. Einen Gegenstand nur gemeinsam mit der erfolgreichen Rückmeldung verbrauchen. `food` ist ein Profil aus der Ökologie, keine Inventar-ID.
- Erster Balanceentwurf je Wache und passendem Tier. `offer` gibt 35 Vertrauen, `tend` bei mindestens 20 % Verletzung 30 und eine ruhige Annäherung `approach` 15. Bei 100 wartet das Tier am sicheren Ort. 01 entfernt die Wild-Einheit ohne Tötung und sperrt die belegte Position für die Wache, damit keine Kopie entsteht. `raise` lässt ein gebundenes Jungtier an drei verschiedenen Folgetagen wachsen.
- `choose_follower(id, context)` braucht `safe_place = true` und die zentralen Bestätigungsfelder. Eine leere Kennung lässt das aktive Tier warten. `companions()` nennt den Bestand. Erst nach zentraler Aufstellung `accompany(p)` und eine eigene Ansicht mit `Look.apply` verwenden. Theo, Funkel, Jagdwolf, Gefährten und Beschwörungen bleiben außerhalb des einen Wildnisplatzes. Theo erhält keinen Lebens- oder Schadenspfad in 03.

## 6 · Grenzen des ersten Stands

Eine normale Wache hält bis zu 256 vorübergehende Einträge. Sind die Plätze belegt, können unverletzte, inaktive Tiere ohne dauerhafte Folgen aus ihren ursprünglichen Daten neu berechnet werden. Gewöhnliche Tiere werden nach dem Wachwechsel entfernt, sobald sie nicht mehr aktiv sind. Für Bindung, Rivalen, Legenden und offene Entscheidungen gibt es einen Schutzbereich mit einer Aufnahmeschwelle von 240 dauerhaften Einträgen. Die Schwelle für neue Vertrauensbindungen liegt bei 40, Nera hat einen eigenen Geschichtsplatz. Bei ausgeschöpftem Speicherbereich kehrt `individualize` leer zurück. Dauerhafte Geschichten werden dabei erhalten. Der Richtwert von 1.800.000 Byte für das Modul ist eine Diagnose. Verbindlich bleibt die zentrale 8-MiB-Grenze. Die Kapazitäten und die Balancewerte sollten im Langzeittest mit 01 überprüft werden.
