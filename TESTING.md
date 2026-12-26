# Heimweg 0.8.9 · Tests

## Local regression

Use Godot 4.8 Standard. Run these commands from the source directory. Use isolated profiles for every test. Keep the shipped Mondhain file in place for the package integration test.

```bash
godot --headless --path game --import
bash qa/suite.sh game "$(mktemp -d)"
bash qa/cross87.sh
```

The cross-package smoke test loads the two example files in a temporary profile, checks the link from Silberwolf to Silberwams, then forces a successful drop in the test instance. The actual configured rate is 15 percent. Test files are removed on exit.

## Integration in 0.8.9

- `qa/evolution89.gd` covers all 1,240 usable arts and the four forms for each. `qa/evo_ui89.gd` casts the fire and necromancy combinations through the regular grimoire and checks selection, navigation and persistence. The fixture replenishes mana and clears cooldowns to exercise the transitions quickly.
- `qa/materials_test.gd` covers all 106,207 generated combinations. `qa/materials89.gd` checks the previously colliding custom gear range and character switching. To replay the two-pass migration, use the same empty `/tmp/heim-mat89.XXXXXXXX` profile with the 0.8.8 release pack first and the current build second.
- `qa/migration_088.gd` checks three actual 0.8.8 profiles, including two custom items and the saved learning plan. Use the same setup as the 0.8.7 migration test.
- `qa/subspecies89.gd` covers the wild pools, base rewards, pack additions and 448 forms. The ecology suites test the models, the field guide and feeding.
- In the normal tower test, the character visits the guild depot if necessary to retrieve the armor awarded at the end of the chronicle. Difficulty and enemy stats remain the same.
- Past release results below include the original package editor and prior save formats.

## Freies Lernen

- `qa/study88.gd` runs in a fresh temporary profile. It exercises keyboard navigation, the 4/2/1 XP split with fractional carry, class swaps, a full plan, fusion prerequisites, room isolation, saving, loading and cross-class casts. It then advances the classes with test XP, checks eligibility before granting all remaining base skills and tests every fusion. This measures reachability. Normal campaign pacing still needs player feedback.
- `qa/routes88.gd` checks all 5,195 legal masks of the 16-node graph against a separate reference, covering 83,120 mask/target pairs.
- `qa/migration_087.gd` first creates three test characters using the original 0.8.7 pack. It then reads them in 0.8.9 and checks the new profiles and unchanged source files. Use the same fresh `XDG_DATA_HOME` under `/tmp/heim-migration.XXXXXXXX` for both runs.

## Release checks and retained package tests

- The Linux x64 build was launched headless and with an X11 window using software OpenGL rendering. The Windows executable was checked as a PE32+ x64 export. It has no publisher signature. Native Windows startup and GPU performance still need a Windows device.
- Both exported data packs passed the 1,739 checks in `study88.gd` as well as `valley86.gd` (including 52 chests, safe areas and the wild population budget) and all 71 checks in `packs87.gd` using desktop Godot. For a pack-based run, use the directory containing the pack and its sibling Pakete folder as the working directory.
- `packs87.gd` checks parsing, reference resolution, duplicates, limits, ID rules and exact ticket boundaries. It simulates the window drop signal, checks that duplicate files remain untouched and reloads the staged file. Operating system shell integration differs by desktop environment.
- All one million possible tickets were checked for the starter dragon. Only ticket zero succeeds. In a separate deterministic sample, the Feuertiegel rate produced 2,545 successes in 10,000 rolls. The Frostwolf rate produced 1,473 out of 10,000. These samples do not set a quota.
- A real wild group in cell (-2, -3) on day 1 at 09:00 with seed 76954 contained a dragon, a slime and hw054. The test verifies that killing the dragon and reloading preserves the cleared encounter through that watch. The screenshot in docs was taken in photo mode at that encounter.
- Source tests include both quest endings, a tower run, navigation, city and long-running changes, Theo, gear, professions, skills, classes, pacts, spells, village life and 118 user interface actions. Bestiary tests cover the original 100 models, attack timing, the book and custom variants. Armory tests cover 1,380 templates, weapon behavior, UI and retained items after pack removal.
- Browser tests included importing and exporting JSON, rendering the enemy and item selections, and checking layouts from 320 to 1,280 pixels. The exported default file matched the installed example.
- Three legacy slots each were read from actual 0.3.0, 0.8.5 and 0.8.6 game test runs. The 0.8.6 migration test also checked the old files and backups byte for byte. `qa/migration.gd` requires the three profiles produced by running the original 0.3.0 chronicle test first. For the later versions, use `qa/migration_085.gd` or `qa/migration_086.gd` twice, first with the respective old pack, then with the current project in the same disposable profile.

## Manual playtest

1. Load a character. Open Esc → Pakete. Expect Mondhain, two extra enemies and two extra designs. Inspect the rates for Anfängerwald and Feuertiegel.
2. Open F12 → Pakete and rotate the Frostwolf. Check that the town prevents luring. Walk outside to a clear area, lure the wolf and defeat it. Repeated practice fights can yield rewards and experience.
3. Press I → Waffenkammer → Eigene. Inspect the weapon and armor. Try a custom color in the offline editor and use a new ID and filename.
4. Drag the new file onto Esc → Pakete and restart. Edit the same file with the game closed for later updates. Check one malformed file separately and confirm the warning. Remove the malformed file afterwards.
