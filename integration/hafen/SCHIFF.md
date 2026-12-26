# Heimkehr am Westkai

Die Heimkehr liegt fest vertäut im Becken. Das Fahrzeugmodul enthält den in den Buchkapiteln beschriebenen Kartenplatz für Tavia bereits in seiner neueren Fassung. Der Einbau löst weder Übernahme noch Zahlungen oder Reisen aus.

## Stand und Herkunft

- Originalarchiv `HEIMWEG-Fahrzeuge-2612-01-Heimkehr.zip` mit SHA-256 `9a680da79c1a993b0c67ad2dcdd44fb85a79356b35b765e2fd5da0475d5017ef`.
- Nur `game/vehicles/heimkehr.scn` übernommen. 529.937 Byte, SHA-256 `658064c37192b2c7df1330e1a44ec0429836b485d90a9ddb522f3790a0ab0363`. Die 145 Bordkollisionen und die Sichtweiten für Innenraum, Unterdeck und Fernansicht bleiben erhalten. Die separate Liegeprobe mit Prüfkai und Wasser verbleibt im Eingangspaket.
- `game/hafen/heimkehr.gd` erzeugt die Szene einmal pro Aufbau durch `build(land)`. Der Rückgabewert ist der Schiffsknoten. Der feste Anbau `HeimkehrAnleger` enthält eine gemeinsame Zeichenfläche für Landgang, vier Hängefender, zwei Festmacher und deren Poller sowie fünf Kollisionskörper für Steg, Geländer und Poller. Die Poller bei X −138 und −112, Z 3,45 stehen zusätzlich in der Hindernisliste. Die Tauwerke dienen der Darstellung.

## Liegeplatz und Wege

Y-Drehung +90°, Anker (−125 / −0,8 / 9,5). Bug nach Westen. Steuerbord weist zum Nordkai. Der 2 m breite Landgang steigt auf 3,35 m horizontaler Länge um 0,75 m an. Das sind 22,4 % Steigung. Eine barrierefreie Verbindung für Tavia bleibt zu prüfen. Die Tabelle gibt geprüfte Mittellinien und seitliche Spielräume der Kapsel an.

| Weg | Feste Achse mit seitlicher Toleranz | Verlauf |
|---|---|---|
| Landgang und Querdeck | X −125 ±0,56 | Z 3,015 bis 12,12 |
| Mittschiffs | Z 9,5 ±0,33 | X −131,86 bis −114,04 |
| Kammern | X −121,67 ±0,14 | Z 7,74 bis 11,03 |
| Waschraum | X −118,27 ±0,28 | Z 9,5 bis 11,26 |

Landganghöhe `clamp((z-3)*0.75/3.35, 0, 0.75)`. Ab Z 6,35 beträgt die Deckhöhe 0,75 m. Durch den Winkel am Übergang und die vorhandene Deckkollision ab Z 6,25 sind auf den letzten Zentimetern bis zu 2,24 cm Abweichung möglich.

## Prüfumfang

Im Projektstamm ausführen

```sh
godot --headless --fixed-fps 60 --path game --script "$PWD/qa/hafen/schiff/test.gd"
```

Godot 4.8 prüft die tatsächliche Schiffsszene und den Anleger isoliert. 3.230 Boden- und Kapselpositionen mit 0,32 m Radius und 1,80 m Höhe über fünf Spuren je Korridor. Ein zusätzlicher Prüfkörper läuft vom Fuß der Rampe über das Querdeck Richtung Bug, ans Heck und wieder zurück. Die 973 Physikschritte mit Bodenkontakt und die übrigen Proben ergeben 6.481 bestandene Prüfungen. Protokoll in `qa/hafen/schiff/test.log`. Der Test umfasst weder die angrenzende Stadt noch das Thema Begleiter und Kamera.

Die Hüllbox aller Schiffsteile misst 24,141 × 6,670 m. Der Kiel liegt auf Y −2,65 und hat bei angesetztem Grund Y −5,8 noch 3,15 m Reserve. Das Schiff passt ins 30 × 8,5 m große Liegefenster. Seine Ecken bleiben im Grundriss höchstens 12,528 m vom Anker entfernt. Für das eigene Wendemanöver müsste zuerst der Landgang eingeholt und losgeworfen werden. Nach einem 15,5 m weiten Querverschub zum Mittelpunkt (−125 / 25) bleiben im 14-m-Kreis 1,472 m Reserve. Das Ergebnis gilt für die vereinbarten Begrenzungen des Beckens, den Fährkorridor und den Slip. Es ist eine geometrische Platzprüfung. Der Kreis überlappt den belegten Liegeplatz und darf für ein zweites Schiff nicht pauschal als frei gelten. Eine Ausfahrt oder Drehung unter Antrieb wurde nicht simuliert.
