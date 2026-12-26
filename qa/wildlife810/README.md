# Heimweg · Die lebendige Wildnis

Nach einer regulären Platzierung bekommt jedes geeignete Tier seine Merkmale. Ein Tauschleim kann mit jeder Eisenmahlzeit sichtbare Platten bilden. Haben alle fünf Mahlzeiten in einer geeigneten Region das Profil `iron`, bestätigt die bestehende Ökologie seine Form `hw001/iron`. Eine Verletzung kann den Helm beschädigen. Bei einer Flucht sucht das Tier einen kurzen Weg aus der Gefahrenzone.

Die Anbindung an das Hauptspiel erfolgt über `game/fauna_link.gd`. Für die Integrationstests siehe [TESTING.md](../../TESTING.md). Die nachfolgenden Prüfungen beschreiben den isolierten Modulstand auf Basis von 0.8.9.

## Geprüfte Bereiche

| Teil | Inhalt |
| --- | --- |
| Individuen | Stabile Textkennung, eigene Zufallsfolge, alters- und körperabhängige Merkmale, Narben, Verletzungen und regionale Nahrungsentwicklung |
| [Darstellung](look.md) | 100 Grundarten, 448 Unterarten und sechs ältere Körper. Drei Detailstufen, getrennte Materialien, Wetterparameter, zusätzliche Animationen und sechs geeignete Doppelkopfmodelle |
| [Verhalten](behavior.md) | Revier, Rudel, Schutz, Flucht, Jagd, lokale Futterquellen, Drachen und Lagerverhalten. Entscheidungen für die zentrale Simulation |
| Aufzucht | Pflegevorschau, Vertrauen, wartende Tiere, ein eigener aktiver Begleiterplatz und Wachstum an getrennten Spieltagen |
| [Geschichten](tales.md) | Nera, Mirai und Orun mit acht möglichen Abschlüssen insgesamt, dazu regionale Hinweise für Theo |
| Jagd | Rivalen, Wiedererkennung, bestätigte Größen- und Seltenheitsrekorde, eindeutige Rückmeldung für die Beuteentscheidung |
| Spielstand | Freiwilliger Block `s.wildlife810` mit `v = 1`. Kein zusätzlicher Speicherpfad. Entkopplung von Nodes und Materialien |
