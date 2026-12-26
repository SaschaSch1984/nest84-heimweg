# Heimweg in deiner Sprache

Im Titelbild oder im Pausenmenü öffnest du **Sprache / Language**. Die Auswahl gilt für alle drei Reiseplätze und wird unabhängig von den Spielständen gespeichert. Beim ersten Start ist Deutsch aktiv. Englisch ist eine spielbare Teilübersetzung. Viele Beschreibungen, spätere Dialoge und zusammengesetzte Namen können weiterhin auf Deutsch erscheinen. Fehlende Einträge verhindern den Start nicht.

## In zwei Minuten eine Sprache hinzufügen

1. Beende das Spiel. Öffne den Ordner **Sprachen** neben Heimweg.exe oder Heimweg.x86_64. Bei einem Godot-Projekt liegt der Ordner neben **game** und **Pakete**.
2. Erstelle darin die Datei **fr.json** als reinen Text in UTF-8. Übernimm das folgende Beispiel. Die Endung muss tatsächlich `.json` sein.
3. Starte das Spiel und wähle **Sprache → Français**. Unter „Commencer le voyage“ siehst du die erste Änderung. Fehlende Sätze erscheinen auf Deutsch.
4. Bearbeite die rechten Seiten, füge Zeilen hinzu und starte nach Änderungen neu. Für eine andere Sprache änderst du **code** und **name**. Ein Texteditor genügt, Godot ist dafür nicht erforderlich.

```json
{
  "format": "heimweg.lang/1",
  "code": "fr",
  "name": "Français",
  "strings": {
    "Sprache": "Langue",
    "Reise beginnen": "Commencer le voyage",
    "Weiterspielen": "Continuer",
    "Steuerung": "Commandes",
    "Beenden": "Quitter",
    "Karte": "Carte",
    "Stufe {0}": "Niveau {0}",
    "Seite {0} von {1}": "Page {0} sur {1}",
    "Aufträge": ""
  }
}
```

Alternativ kannst du **Sprachen** im Profilordner anlegen. Unter Windows ist das üblicherweise `%APPDATA%\NEST84\Heimweg\Sprachen`, unter Linux `~/.local/share/NEST84/Heimweg/Sprachen`, gegebenenfalls unter `$XDG_DATA_HOME`. Diese Dateien überstehen eine Neuinstallation. Wenn deine Sprachauswahl fehlt, kannst du bei geschlossenem Spiel **sprache.txt** im Profilordner entfernen. Dann startet Heimweg wieder auf Deutsch.

## Wörterbücher pflegen

- Der zweistellige oder dreistellige Sprachcode verwendet Kleinbuchstaben. Regionen können mit Bindestrich folgen, etwa `pt-br`. Deutsch (`de`) ist die eingebaute Ausgangssprache. Gib den Namen so an, wie Muttersprachler ihn schreiben.
- Links steht der tatsächlich sichtbare deutsche Text, rechts die Übersetzung. Deutsche Schlüssel sind in allen Sprachen gleich. Achte auf Großschreibung, Zeichen und typografische Anführungszeichen. Mehrere normale Leerzeichen zählen im Schlüssel als eines.
- Die Oberfläche übersetzt zuerst ganze Zeilen, danach einzelne Abschnitte einer zusammengesetzten Zeile, etwa links und rechts von ` · `. So funktioniert „Karte“ auch in „Karte · M“. Kurze Übersetzungen passen besser auf Schaltflächen.
- Setze für veränderliche Inhalte `{0}`, `{1}` bis maximal `{5}` ein. Die Nummern beginnen bei null und müssen auf beiden Seiten genau einmal vorkommen. Die Zielsprache kann die Reihenfolge ändern. Zwischen zwei Platzhaltern muss links fester Text stehen. Nimm möglichst aussagekräftige Textteile. `Seite {0} von {1}` ist eindeutiger als `{0} von {1}`.
- Eine leere rechte Seite überspringt die Zeile. Wenn keine Übersetzung vorhanden ist, bleibt der deutsche Text sichtbar. Spielwerte, Ausrüstungsschlüssel, Paketkennungen und gespeicherte Geschichten bleiben unverändert.
- Pro Sprache können mehrere Dateien entstehen, etwa `fr-menue.json` und `fr-quests.json`. Verwende überall denselben Code und denselben Namen. Das Spiel lädt zuerst die Dateien der Installation alphabetisch, dann die des Profils. Bei gleichen Schlüsseln gewinnt der letzte gültige, ausgefüllte Eintrag. Neue Dateien liegen direkt im Ordner, ohne Unterordner.
- Nur JSON-Daten sind erlaubt. Verwende keine Kommentare, abschließenden Kommas, Steuerzeichen oder Zeilenumbrüche innerhalb eines Textes. Dateien über 4 MiB werden übersprungen. Insgesamt gelten 16 MiB, 128 JSON-Dateien je Ordner, 30.000 ausgefüllte Einträge und 1.536 Platzhaltermuster. Ein Text darf höchstens 1.600 Zeichen lang sein.
- Teste lange Wörter besonders bei der Charaktererstellung, in Dialogantworten, bei der Werkbank und im kleinen HUD. Schriften und Layout sind für lateinische Schriften ausgelegt. Für andere Schriftsysteme können weitere Fonts, Leserichtung und geänderte Umbrüche nötig sein.

## Hilfen im Quellprojekt

Im Projektordner mit Python 3.10 oder neuer ausführen. Die Befehle brauchen keine Zusatzpakete. Unter Windows kannst du `python3` durch `py -3` ersetzen.

```sh
python3 tools/sprachen.py --new fr Français
python3 tools/sprachen.py --check Sprachen/fr.json
python3 tools/sprachen.py --missing fr
python3 tools/sprachen.py --scan --missing fr
python3 tools/sprachen.py --scan
```

**--new** legt eine leere Vorlage aus allen vorhandenen englischen Wörterbüchern an. Bestehende Dateien werden dabei nie überschrieben. Verwende für dieses Beispiel einen freien Dateinamen oder arbeite in einer Projektkopie. Mit **--scan** kommen Vorschläge aus Zeichenaufrufen im GDScript dazu. Prüfe diese Kandidaten vor dem Übersetzen, denn einzelne Fragmente, technische Bezeichner und absichtlich unveränderte Eigennamen können auftauchen.

**--check** prüft Dateien einschließlich Platzhaltern. **--missing** gibt noch nicht ausgefüllte Schlüssel aus. Die Zählung bezieht sich auf Wörterbucheinträge und optionale Fundstellen. Dynamische Kombinationen, gespeicherte Texte, Ortsnamen, Farbvarianten und die vielen Spielgeschichten lassen sich so nur teilweise erfassen. Der Wert entspricht keinem Prozentsatz des übersetzten Spiels.

## Contributing in English

Copy the French example into a UTF-8 JSON file in **Sprachen**, choose your own lowercase language code and native name, then translate the values. Keep the German keys. A blank value falls back to the existing translation or to German. Numbered placeholders can be reordered. Restart the game and choose **Sprache / Language** on the title screen. To create a larger blank glossary, run `python3 tools/sprachen.py --new es Español` from the source project. The tool refuses to overwrite an existing file.
