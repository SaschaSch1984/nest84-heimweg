# HEIMWEG-ARVENNA-E2-2612 · A11 Südklippen
Privater Rohbau für Sakura und 01. Das endgültige Freigabepaket vom 26.12., 00-Sakura.md, A11/Auftrag.md, Profile.csv und Referenz wurden berücksichtigt. Die enthaltenen Prüfsummen und das Archiv-CRC wurden kontrolliert. Alte BAUREGELN und START bleiben Grundlage. Keine Freigabe von Übergängen oder E3.

## Herkunft · SHA-256
- HEIMWEG-Sakura-Arvenna-E2-2612.zip · 98.268 Bytes · 712b90b4d377f30ec3a418b5e83ab65220b669ce8a37ba96fd00c4eb80ba4268
- Privates 0.8.16 E1 · 52.058.294 Bytes · a8654c652c50363e2953f0977d25203d9f65cbe70f3c79d9c71b9011d2f2b953
- Lückenliste von 01 · f8b49810b558a26b1f2ba86c638edd2fbcb8ec1ddd17c9e1227c1e99fa7f9a4a
- E1-Modul · 5ecc26b4a8915f3805c20a945bed46b09149e6a69aa2ab2394535edaa6cbd86f
- Originalpaket A11 aus 0.8.15 · 191fd1b211cc7243da538ed375d1c5afa7a45a53bb6f05cff3eea34492a1a6fd
- Plan · 511b81f891d2ecbbf76eb03d6255263a25ef96f35442ec16324dddbfea53a1f6
- region.json beider Stände und Referenz bytegleich · d1af59acff2c1626df1521891576ed45faacefc0f8a685250178e04af169264e

## Einbau durch 01
Delta im Projektverzeichnis oberhalb game/ auf den privaten E1-Stand anwenden. Dateiliste und SHA-256 je Datei außer der Liste selbst in nachweis/SHA256SUMS.txt. Keine Löschwünsche, keine gekoppelten Zellen. E1-UIDs bleiben bestehen. Die alte PNG im Grundstand zeigt E1. Eigene einfache Modelle, Texte und Skripte zur Verwendung in HEIMWEG.

Region neutral, je Zelle eine Instanz. Alle Koordinaten lokal. Ursprung 27136 / 11264 einmal am Gebietscontainer anwenden. Raster aus Weltposition. Im Streaming nur die Einzelszenen per cells[].file laden, nie zusätzlich die Komplettszene. Vorlauf für benachbarte Zellen bei Bewegung einplanen. Die Komplettszene enthält 1.556 Zellen und ist für die lokale Probe bestimmt. 01 muss die zentrale Zellliste neu erstellen und die Kosten des Ladens messen.

## Stand im Gelände
- Grobrelief mit 64-m-Grundraster, geschnitten an Polygon und Weltzellen, rund 94,99 km². Kalkhöhen, vereinfachte Waldsäume und Küste. Die Testwasserfläche bleibt getrennt. Gelände unter Bauwerken und Wegen ist eine eigene Ebene. Der Belag ist teilweise aufgeständert. Offene Geländekanten abseits der markierten Wege sind kein abgenommener Zugang.
- Kalkdorf mit Ofenkörpern, Brunnen, Häusern und Platz. Muschelstrand mit eigener Rampe und flachem Zugang. Südkai mit Anleger. Leuchtfeuer mit Stufen, Umgehung, Arbeitstisch, Lotsenstube und drei Peilmarken an der Küste. Sichtstrahl vom Dorf zum Feuer ohne physisches Hindernis. Sichtbarkeit im Fenster noch zu beurteilen.
- a11_road_01 über P08, Kalkdorf, Abzweig −1536 / 3584, Strand, Kurve −1024 / 5248 und Südkai zum Feuer. a11_road_02 nach P16, a11_road_03 nach P09. a11_road_04 und 05 bis an die eigene Küstenlinie mit schräg abgestuften Enden. Kein Bau über die Grenze. Straßen im Inneren rechtwinklig angepasst. roads enthält die Planreferenz, paths die 15 lokalen 3D-Teilwege. Steigungen und Treppe nutzen geneigte Kollision. Keine absichtliche Straßensperre. Enge E1-Geländer, Kurvenradien und Wendeflächen müssen vor Wagenfreigabe geprüft werden.
- blocks und blocks_3d sind indexgleich. 3D-Boxen als x/y/z und Breite/Höhe/Tiefe. Geneigte Körper konservativ umschlossen. Die Physik ist für die Ebene maßgeblich. Unter der Rampe liegt kein ausgeschilderter Durchgang. Keine Wohnungs-, Karten-, Quest- oder Postbuchung. a11_mira ist ausschließlich die örtliche Lotsin gemäß Einzelauftrag. a11_use liefert nur Texte. Die Gildenkarte bleibt bei Mira in Aurecanto.

## Lokale Wiederholung
Isolierte Arbeitskopie mit originaler project.godot aus 0.8.16 und A11. Für Nutzerdaten separate XDG-Verzeichnisse wählen. F6 auf test.tscn oder folgende Befehle ab Projektwurzel.

    godot --path game res://arvenna/a11/bau/test.tscn
    godot --headless --path game res://arvenna/a11/bau/test.tscn -- --a11-check
    godot --headless --path game --script res://arvenna/a11/bau/a11_audit.gd

WASD, Maus, Shift, E, N Nacht, R Regen, L Detailstufe. Tasten 1 Feuer, 2 Kai, 3 Strand, 4 Dorf. Vom Dorf südwärts bis Z 3584, westwärts bis X −2944, südlich zum Strand. Wieder hinauf, ostwärts bis X −1024, nordwärts bis Z 5248, über X −750 zum Kai. Zurück bis Z 5760, ostwärts über Treppe oder südliche Rampe zum Feuer. Retour in umgekehrter Folge.

## Messbefunde · Linux x86_64 · Godot 4.8.stable.official.6b1d9928d
- Korrigiert wurden bis 9 m Zellüberstand, Geländer am Strandabzweig, Rampenkante und Bodenprobe direkt auf P08. 3.313 Kollisionsformen, maximaler Rasterüberstand 0 m. Keine identischen Boxen. Einzelladung mit Bodenstrahlen im Abstand bis 2 m auf allen Wegen in beiden Richtungen. 130 unterschiedliche Zellen, 275 Ladevorgänge, 274 Wechsel mit Entladung, anschließend letzte Zelle entfernt und Gesamtregion wieder geladen.
- Oberkante Rampe bei X 1596 / Z 5780 auf Y 5,3333, darunter Boden 0,65. Stütze auf Y 2 bei Z 5778,3 getroffen. Stufen, Tischblockade, Arbeitszugang und wiederholte Dialogaufrufe einschließlich Neuladen geprüft. Hin- und Rückfahrt der Testfigur zu Fuß als durchgehende Ortsfolge. Alle 15 Strecken mit CharacterBody3D einzeln hin und zurück bei lokalen Tag-, Nacht-, Regen- und Detailzuständen. Lange Geraden beschleunigt. Null Fehler. Protokolle in nachweis/.
- nachweis/Profile.csv enthält die 243 Sollpositionen von 01 zuerst, danach alle Polygonkanten in Planreihenfolge ab Index 00, jeweils ab kleinerer X/Z-Ecke alle 4 m plus Endpunkt. Bei Randzeilen steht lateral_m für die Strecke ab Startecke, depth_m für die Einwärtstiefe 0 bis 32 m. Außerhalb liegende Versatzpunkte ausgelassen. 96.643 Messungen gesamt, davon 1.870 am exakten Rand ohne direkten Treffer mit ausdrücklich vermerkter Ersatzmessung 1 cm innen. Die 243 Torwerte trafen direkt. Zusätzliche Prüfung alle 1 m über jeweils 32 m Tiefe und ±6 m Breite. Der Audit überschreibt nur die lokale Profilkopie.
- P08 A10 Y31, P09 A12 Y26 und P16 A07 Y25. Je 6 m Belag mit mindestens 3 m freien Seiten und 24 m gerade. Keine lokalen Gewässer an den Toren. Für P09 schlägt A11 über Sakura durchgehend Y26, Kalkweg und Grasbankett vor. P08 und P16 zur Abstimmung an A10 und A07. Alle Nachbarseiten offen.

## Restarbeiten
Gemeinsame Prüfung durch 01 mit A10, A12 und A07, danach erst Öffnung. Keine Fenster-, GPU-, Windows-, Wagen-, Kampagnen-, Speicher-, Leistungs- oder echten Wettertests. Das Höhenprofil belegt lokale Geometrie. Die Einzelzellprüfung nutzt Strahlen, der Fußtest die vollständige Gebietsszene. Keine gemeinsame Welt gestartet. Detaillierung, Kartograf und dauerhafte Folgen warten auf separate Freigabe.
