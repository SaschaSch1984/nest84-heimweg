# A11 Südklippen · E3 innen · P2
HEIMWEG-SAKURA-POST-E2-2612-ABNAHME · Privates Delta für Sakura und 01.

Basis Heimweg-0.8.16-E2-Godot.zip, 85.208.930 Bytes, SHA-256 ddcf76540f7af305bac6ad8dfb45c2224a16d9e0e8093f93bcc8cb843f194540. CRC vollständig geprüft, 1.569 A11-Dateien gegen integration/e2/Module.sha256 geprüft. region.json unverändert d1af59acff2c1626df1521891576ed45faacefc0f8a685250178e04af169264e. Anwendung ab Projektwurzel über dem privaten E2-Stand. Alle Änderungen betreffen A11/bau. Neue Geometrie und Texte sind eigene Arbeiten für HEIMWEG.

## Löschwünsche
Keine.

## Ortsarbeit
Die Galerie erhält eine Messingreling und leuchtende Laternenflächen. Am offenen Messplatz liegen Kompass, Lineal und Peilblatt. Die Lotsenstube hat einen freien Westzugang und eine Werkbank. An Treppe und Rampe kennzeichnen helle Kanten und Reflektoren den Abstieg. Poller mit Tau und Markierungen führen am Kai zum Anleger. Am Muschelstrand markieren Lichter den eigenen Aufstieg. Kalkdorf erhält Ofenbänder, Schlote, Brunnenwinde und Fassadendetails. Fünf neue Hindernisse sind in blocks und blocks_3d nachgetragen. Bestands-IDs und Zellen bleiben erhalten. Das Leuchtfeuer ist außen gestaltet, die Turmtür bleibt eine Fassade.

## P09 · an 01 und A12
A12 verwendet laut E2-Profil Kies, laut a12_119_42/43 Kiesfarbe #d6b780, Rand #82915b. Die beiden A11-Zellhälften übernehmen diese Farben am bestehenden 40-m-Abschnitt. Der sichtbare Belag liegt wie in A12 18 mm über der Fahrbahn. Kollisionsoberkante unverändert Y 26. Kalkweg wechselt bei lokal X 3472,2969 zu Kies, 40 m vor der Naht, Welt X 30608,2969. Keine neuen Hindernisse im 32-m-Rand. P08 und P16 unberührt. Das alte E2-Profil bleibt historisch erhalten. Für P09 gilt nachweis/a11_e3_p09.csv mit 81 direkten Treffern. „Nachbar offen“ bezeichnet den Umfang der lokalen Nachprüfung. Gemeinsame Belagsabnahme durch 01 ausstehend.

## Textvorschläge an 01
Die E-Taste zeigt lokal wiederholbare, ungespeicherte Texte aus inhalt.json. Jeweils 1,55 m Radius. a11_pegel_lesen am Südkai, a11_journal_lesen in der Lotsenstube, a11_brand_lesen vor dem Ofen und a11_strand_lesen am Aufstieg. Die zugehörigen Text-IDs enden vor _lesen. Pegeltext ist eine atmosphärische Notiz ohne Messung einer realen Tide. Keine Gutschrift, Kartenvergabe oder Persistenz. a11_mira bleibt örtliche Lotsin. Kartograf, Sprache und verbindliche Folgen bleiben bei 01.

## Reproduktion und Messung
Isolierte Kopie der integrierten project.godot mit A11. Testdaten über eigene HOME- und XDG-Verzeichnisse getrennt. Godot 4.8.stable.official.6b1d9928d, Linux x86_64, headless.

    godot --path game res://arvenna/a11/bau/test.tscn
    godot --headless --path game --script res://arvenna/a11/bau/a11_e3_test.gd
    godot --headless --path game --script res://arvenna/a11/bau/a11_audit.gd

F6 auf test.tscn. T für Dämmerung, R Regen, L Details, E Lesen, 1 Feuer, 2 Kai, 3 Strand, 4 Dorf. Der Prüfer lädt diese Szene zweimal, löst T aus und setzt im zweiten Lauf zusätzlich R und L. Kapsel 0,33 m Radius, 1,80 m Höhe, 4 m/s und 22 m/s². Beide Zyklen jeweils 196/196 Strahlen an vier Orten. Y 9 am Leuchtfeuer und Y 1 am Südkai separat. Sechs Strecken hin und zurück, 32.524 Bewegungsschritte zusammen ohne Bodenverlust. Beide Rampenstützen bei X 1596 auf Y 2 getroffen. Werkbank und Poller blockieren. Vier Lesetexte je Zyklus über E geprüft. 56 Prüfeinträge in nachweis/a11_e3_test.csv. Beide CSV-Nachweise haben importer keep.

Separater Zelltest mit 1.556 Zellen, 3.318 Formen und 0 m Überstand. 275 Ladevorgänge, 274 Entladungen, 130 verschiedene Zellen im Streckentest. 243 Torstrahlen. Von 96.643 Profilpositionen insgesamt 1.870 Ersatzmessungen 1 cm innen an weiteren Polygonrändern. Keine Ersatzmessungen in der P09-Vorlage. Die Skripte schreiben Messdateien nur in das isolierte user-Verzeichnis. Originale Nachweisdateien bleiben erhalten.

## Offen
Die Dämmerungsprüfung deckt Szenenzustand, Physik und Lesetexte ab. Fensterdarstellung, visuelle Lesbarkeit, RTX, Windows, Wagen, Spielstände und gemeinsame Querung nach der Belagsanpassung sind offen. Zellwechsel wurden mit Strahlen geprüft, die Fußwege mit eingehängter Gesamtregion. Keine eigene Freischaltung, kein Loader und keine Veröffentlichung.

## Geänderte und neue Dateien · SHA-256

Zusätzlich diese Übergabe unter game/arvenna/a11/bau/a11_E3_UEBERGABE.md. Die ZIP-Prüfsumme wird separat übermittelt.

~~~
a66d6feee8b15974e80f7d700c8d249ec084a5299000b6f2b65e3622b3e05557  game/arvenna/a11/bau/a11_audit.gd
4e3d7dd66587f4bfcf055cdf8efea292c5dcf92b5e91c1d02e787ca8b44ffbed  game/arvenna/a11/bau/a11_e3_test.gd
87fc3139af45ff1710760915d824b02c0afbd6f9d2c76151a7f2fdb69d7c286b  game/arvenna/a11/bau/a11_local.gd
cb13a30920b953a73768846095e6e228004eb34bdcf994fe4760768551f6fd6d  game/arvenna/a11/bau/a11_test.gd
cd4159e865ea73fb0d932efbd92900a7e8eb4b61b2ad8550f93140e52571fc86  game/arvenna/a11/bau/cells/a11_102_39.tscn
babf63b2507bccfc113e6bc8f3b1e334ddd1abb4511248bfe89316be0eeefd3a  game/arvenna/a11/bau/cells/a11_102_73.tscn
e164e4015cf4cb395962f405c2e3e54bf9160592ecb8df994335877955ef3542  game/arvenna/a11/bau/cells/a11_102_74.tscn
f58a8bfcd55464a495d1e7f46230bb4e2bf974518f02ee87ab8378a0948b4f38  game/arvenna/a11/bau/cells/a11_103_73.tscn
cada486ad56775aff7119c7ad414e15b944846d8f4783bc54b8bb0eda45c1347  game/arvenna/a11/bau/cells/a11_103_74.tscn
7c2b2cf806096f5d4f6313a9e87daccab0ebf73b5394b1b3c8a2d9d00db08e19  game/arvenna/a11/bau/cells/a11_112_66.tscn
955e6176e94bd6622049e8a56ee01bdb93c3fa8f084f976af11607472840219e  game/arvenna/a11/bau/cells/a11_119_42.tscn
57a96db98dae14561151f674d214fac22cf60e9b7fc8f03eacb5bf3a09761115  game/arvenna/a11/bau/cells/a11_119_43.tscn
5c60a813a86d8118af281489841244df0e34f443ac26f87032b09684bcc0b8b3  game/arvenna/a11/bau/cells/a11_94_66.tscn
75af12a34adf7ca3631e0d97c0078b1cf512b7cda14b67ddb6afdbb4135e842c  game/arvenna/a11/bau/inhalt.json
48f18dac7989d78d57584515c60ddb1a6cc09e8082947ad84d0fbfbab72aac6d  game/arvenna/a11/bau/nachweis/a11_e3_audit.log.txt
6fae1563735ba689fe1c93569751036ff31a4a1074c7310557818bf2411d7768  game/arvenna/a11/bau/nachweis/a11_e3_e3.log.txt
c5f6fe870583c589287d5cf810fb9c95433234ab2721fe86781594ecb9278b78  game/arvenna/a11/bau/nachweis/a11_e3_p09.csv
c7d129df259feb5addb132a77ded322a6d94840a35e6112510cf7ff731f474bb  game/arvenna/a11/bau/nachweis/a11_e3_p09.csv.import
b1b951882a7caaa2efbe2a9724bf672a7b3e9055fcdca028c89b643ac4de3a23  game/arvenna/a11/bau/nachweis/a11_e3_test.csv
c7d129df259feb5addb132a77ded322a6d94840a35e6112510cf7ff731f474bb  game/arvenna/a11/bau/nachweis/a11_e3_test.csv.import
~~~
