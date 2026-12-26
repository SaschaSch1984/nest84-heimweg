# Validation · Heimweg 0.6.5

Validated with Godot 4.8 stable Standard in headless mode, on isolated Linux data directories.

| Suite | Checks | Failures |
| --- | ---: | ---: |
| classes_test.gd | 4,042 | 0 |
| arts_test.gd | 10,809 | 0 |
| pacts_test.gd | 3,977 | 0 |
| academy_test.gd | 170 | 0 |
| grimoire_test.gd | 3,439 | 0 |
| Total | 22,437 | 0 |

All five commands returned exit code 0. Initial project import returned exit code 0. A new empty /tmp directory is required for every suite because the fixtures create saves.

From the repository root, on Linux:
```bash
XDG_DATA_HOME="$(mktemp -d /tmp/qa-heimweg-import.XXXXXX)" godot --headless --path game --import
for test in classes_test arts_test pacts_test academy_test grimoire_test; do
  XDG_DATA_HOME="$(mktemp -d /tmp/qa-heimweg.XXXXXX)" godot --headless --path game --script "$PWD/qa/$test.gd" || exit 1
done
```

Manual graphics, sound, long sessions, Windows binaries and physical devices were not exhaustively tested.
