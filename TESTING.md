# Verification for 0.7.5

The release used Godot 4.8 Standard stable on Linux x86-64. The test scripts use simulated inputs, fast-forwarded time, supplied materials and prepared characters to cover late unlocks. They do not measure how long a normal playthrough takes.

## Reproduce the checks

Run these commands from the extracted source directory with Godot on your PATH. The suite needs Bash, realpath and timeout.

```bash
godot --headless --path game --import
bash qa/suite.sh game reports
```

The test runner creates an isolated temporary user data directory and deletes it on exit. Reports remain in `reports/`. Run the additional click test from a graphical Linux desktop using a fresh temporary profile.

```bash
XDG_DATA_HOME="$(mktemp -d)" HEIM_TEST_UI_ONLY=1 godot --path game --script "$PWD/qa/input.gd"
```

To test migration with the optional tool, open a fresh shell in this folder, export a new temporary XDG_DATA_HOME under /tmp, then run the following command twice in that shell. Use the absolute path to the old 0.6.5 pack first and the new 0.7.5 pack second.

```bash
export XDG_DATA_HOME="$(mktemp -d /tmp/heim-migrate.XXXXXXXX)"
godot --headless --main-pack "/path/to/0.6.5/Heimweg.pck" --script "$PWD/tools/slots_065.gd"
godot --headless --main-pack "/path/to/0.7.5/Heimweg.pck" --script "$PWD/tools/slots_065.gd"
```

## Results

All 25 scripts in the main suite passed after importing a clean copy of the project. Selected results follow.

| Test | Result |
| --- | --- |
| saga_test | 244 checks covering names, Theo, pupils, equipment and talents |
| simme_test | 41 checks covering workshop, ride, patrol and saves |
| legion_test | 314 checks including 212 bonds and a simulated army of 5,040 |
| domain_test | 80 checks covering pocket world upgrades, buildings and time |
| nav | 591 successful routes |
| tower | 126 kills, zero deaths and zero stalls |
| input | 88 successful UI actions in a separate graphical test with the exported data |

The desktop archives passed ZIP integrity tests and contain byte-identical PCK files. The Linux executable was launched in a software-rendered X11 session. The character creation screens, outside world, adventure menu and F10 workshop were inspected. Three synthetic 0.6.5 profiles were migrated to new slots and reopened. Old save files were checked for changes, including their original file hashes. The old 0.6.5 migration run reported two Godot objects still alive at shutdown.

The Windows pack was loaded with the Linux engine. Launch on a native Windows desktop, sound on physical hardware, performance on dedicated GPUs and full game balance remain unverified.

## Quick playtest

1. Start a game named Theo or Asgard. Talk to Mira, continue, and try Brannok at the Rose gate. The first lines should differ. Rank and relations should stay unchanged.
2. Open F10 outdoors, follow the marker to Karl and talk with E. Collect the parts, assemble the carburettor, kick-start and ride the marked loop. Return to Karl after all six.
3. Reopen the slot. Check the key, mileage and bike storage. Check the same actions after a visit to the pocket world.
4. Save on another slot under a different name. The original slot should still keep its progress. The special name dialogue should disappear in the new slot.
