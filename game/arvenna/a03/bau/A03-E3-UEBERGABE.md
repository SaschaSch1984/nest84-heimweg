# A03 · Grauwehr | Innenausbau E3
HEIMWEG-SAKURA-POST-E2-2612-ABNAHME · P2 · private Rückgabe an Sakura und 01

## Basis und Einbau
Heimweg-0.8.16-E2-Godot.zip, 85.208.930 Bytes. SHA-256 `ddcf76540f7af305bac6ad8dfb45c2224a16d9e0e8093f93bcc8cb843f194540`. CRC und 1.537 A03-Einträge aus integration/e2/Module.sha256 vor der Arbeit geprüft. Die vollständige Abnahme von 01 ist berücksichtigt. Gesperrter Plan unverändert, SHA-256 `317338df1d9c6b5ad9ad4360a7f1c842ebd8347c1cf4af5cfcba128e7a31e0d6`.

Nur Delta ab Projektwurzel. a03_e3_SHA256SUMS.txt führt geänderte und neue Pfade ohne sich selbst. Löschwünsche in a03_e3_loeschwuensche.txt. Der Rest des E2-Moduls einschließlich seiner historischen Prüfdateien bleibt stehen. Die neue Messdatei a03_anker.csv wird per keep von der Übersetzungsübernahme ausgenommen.

## Änderungen für 01
- Sechs Zellen im Inneren. Eigene MultiMeshes mit Holz, Stein, Schiefer, Messing, emaillierten Flächen und emissiven Laternen. Grauwehr erhält Brieffach, Heilstubenregal, markierten Zugang und Rampenhinweis. Nordwacht erhält Feuerkorb, Turmbänder, Zinnen und Signaltafel. Bergweide erhält Saumsättel und Höfe mit Giebeln, Läden und geschlossenen Toren. Fassaden bleiben geschlossen. Dekor trägt keine eigene Kollision. Die vier neuen Wegweiser haben physische Pfosten und Einträge in blocks.
- Innenbelag nur sieben optische Trittplatten vor der Heilstube bei X 12 und Z −252 bis −247,26. Die Bodenhöhe bleibt gleich. Keine Änderungen am 32-m-Rand, den Straßenbelägen, Anschlüssen, Normalen oder Übergängen. Keine Freigabe durch das Modul.
- a03_texte.json bündelt deutsche Rohtexte, Schilder und Vorschläge. a03_pult bei (−6, 56, −260) ist der einzige Abruf für a03_sperre und a03_frei aus a03_meldung.json. a03_signal bei (2688, 182, −2697) zeigt ausschließlich die Wachstafel. a03_zinnen bei (9, 60, −268) beschreibt den Blick zum Feuer. E prüft den Standort. Vorgeschlagene zentrale Bindung über 01, keine zweite Gilde, Belohnung, Speicherung oder Zeitfortschreibung.

## Reproduktion und Grenzen
Linux, Godot 4.8 Standard 6b1d9928d, separates Nutzerverzeichnis. Direkteinstieg ab game in der isolierten Kopie mit unveränderter project.godot. Im Fenster wären B für Abend, N für Nacht, R für Regen und L für Details vorgesehen.

    godot --headless --quit-after 6 res://arvenna/a03/bau/test.tscn
    godot --headless --fixed-fps 60 --script res://arvenna/a03/bau/a03_e3.gd
    godot --headless --fixed-fps 60 --script res://arvenna/a03/bau/a03_pruefung.gd
    godot --headless --fixed-fps 60 --script res://arvenna/a03/bau/a03_e2.gd

Die E3-Probe benutzt die vorhandene Zellwechselprüfung. Getrennte Anläufe ab Hof (0, −239) über (0, −256) zum Pult und ab Westzugang (2651, −2688) über (2688, −2688) zur Wachstafel. Jeweils Rückweg mit neu gesetztem Startpunkt. E per Testeingabe, Fernzugriff, Tischkontakt, Entladen des anderen Ziels und Wiederkehr bei Dämmerung erfolgreich. Alle 147 Ortsstrahlen trafen. Die 1.844 Kollisionsformen in 1.525 Zellen haben maximal 0 m Rasterüberstand. Schilder, Emissionsmaterialien und Bauteilzahlen geprüft.

Die unveränderte E2-Streckenprobe lief mit der neuen Geometrie vor dem abschließenden Text- und Dämmerungsanschluss. 16.110 Fahrbahnproben, 42,94 km lokaler Hin- und Rückweg, 229 Zellfenster und 668 Nachladungen ohne Fehler. Erneut erzeugte Tor- und Randdaten bytegleich zu E2, einschließlich der bekannten 1.791 leeren direkten Außenkantenwerte mit separaten Innenproben. Die Ortsprobe bestand bei Tag, Nacht, Nachtregen und Nachtregen mit reduzierten Details. Logauszüge in a03_e3_tests.txt.

Kein Fenster oder GL-Bild geprüft. Die Dämmerungsprüfung erfasst die lokale Lichtkonfiguration, Materialpräsenz, Bewegung und Bedienung. Sichtbare Lesbarkeit, Bildzeiten, Kampagnenkontakt, Wagen, Nachbarquerung, Saves und Windows bleiben bei 01. Die frühere gemeinsame Abnahme von P02/P03/P12 stammt von 01. Keine Veröffentlichung.
