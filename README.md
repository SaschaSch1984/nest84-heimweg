![NEST84 — Open Source Workshop](https://github.com/SaschaSch1984/SaschaSch1984/raw/main/nest84-banner.svg)

# HEIMWEG — Die Sternenschule

**Playable alpha 0.6.5 · Godot 4.8 Standard · single-player / offline**

An original isekai adventure set in Aurecanto, developed as part of the NEST84 hobby workshop with ChatGPT assistance. Explore the world, combine combat classes, learn spells, summon companions, and search for Theo.

## Features
- A character editor, exploration, quests, dungeons and local save slots.
- 16 classes with flexible main- and secondary-class progression.
- Modular arts, an in-game Grimoire, class combinations, configurable slots and loadouts.
- 210 summon entries for summoners and necromancers; companions, fusions and the Academy.
- Procedural environments and effects. No online account required for play.

## Run from source
1. Install **Godot 4.8 Standard** from https://godotengine.org/.
2. Open `game/project.godot` in the Project Manager.
3. Allow the initial resource import, then press F5.

No external add-ons are required. The Windows and Linux export presets are supplied; install the matching official Godot export templates before exporting. The existing alpha binaries are unsigned. The engine is not included in this source archive.

## Hardware / software
- Windows x64 or Linux x86_64 for desktop development and builds.
- A PC with a graphics driver compatible with Godot's GL Compatibility renderer.
- Keyboard and mouse; touch controls are part of the game.
- Minimum RAM, GPU and frame-rate targets have not yet been measured systematically.

## Technical checks
Godot 4.8 headless import succeeded. The five selected regression scripts passed with **22,437 checks and 0 failures** (class system, arts, pacts, academy, grimoire). See TESTING.md. These do not replace manual graphics, sound or hardware tests.

## Project structure
- `game/` – Godot project, scripts, scenes, shaders and resources.
- `qa/` – regression tests.
- `ANLEITUNG.txt`, `ENTWICKLUNG.txt` – original German gameplay and developer guides.

## License and credits
Original project code and project-created assets are offered under the MIT license to the extent the maintainer has rights to them. Bundled third-party components keep their own license notices; see THIRD_PARTY_NOTICES.md.

This is an alpha: issues and development feedback are welcome. Never upload personal save data or credentials in issue reports.

[More NEST84 projects](https://nest84.de)

## Development tracking

See [ROADMAP.md](ROADMAP.md) for milestones and [GitHub Actions](https://github.com/SaschaSch1984/nest84-heimweg/actions) for automated checks. On a published tagged release, the separate desktop workflow attempts to build unsigned Windows and Linux ZIPs from that tag, with SHA-256 checksums. Check the release assets and workflow status before downloading.
