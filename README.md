![NEST84 — Open Source Workshop](https://github.com/SaschaSch1984/SaschaSch1984/raw/main/nest84-banner.svg)

# HEIMWEG · Die erwachende Welt

**Playable alpha 0.7.6 · Godot 4.8 Standard · offline single-player · German**

You wake up on the road to Aurecanto without a home, a coat of arms or your dog. Take your first job from Mira, look for a trail of paw prints and decide how close to get to the Black Roses. Promotions are optional. If you have a minute, Karl needs help with a carburettor.

![Riding the red moped into Aurecanto](docs/Die-Rote.jpg)

## Download the playable alpha

[Heimweg 0.7.6 · Windows x64, Linux x64 and SHA-256 checksums](https://github.com/SaschaSch1984/nest84-heimweg/releases/tag/v0.7.6)

Extract the complete ZIP and keep the data pack next to the executable. Launch `Heimweg.exe` on Windows or `./Heimweg.x86_64` on Linux. For Linux archives extracted without execute permissions, run `chmod +x Heimweg.x86_64` in the game folder first. The in-game text and bundled manual are in German.

**Save compatibility** · This patch keeps the 0.7.5 save format, including workshop progress and mileage.

## First ride

- **F10** opens the workshop. Follow the directions to Karl in the market square. Talk to him with **E**, find Misao and Évariste, then return and repair the moped. Start the engine and follow six markers. Use **F10** outside to mount or dismount.
- **F9** opens the adventure journal. Learn from your companions, send generals on missions or follow a pupil from his first wooden sword to the next generation.
- **N** picks up Theo's trail after your first guild job. Your dachshund cannot die. His second story begins after the reunion.
- **F6** opens the Grimoire. Combine 16 classes and 112 specializations. Each summon type shares a named leader. The mist wolf has seven possible evolutions.
- **U** opens the ring layout. Combine narrow rings on ten fingers. Your weapon remembers its own battles.
- **F9 → Sternenhort** introduces the world inside the item box. Unlock a farm, lake, town and castle. Its clock runs at up to twelve times the outside rate.

![Evening in the expanded pocket world](docs/Sternenhort.jpg)

## Run from source

1. Install [Godot 4.8 Standard](https://godotengine.org/). This project uses the GL Compatibility renderer.
2. Open `game/project.godot`, wait for the import, then press **F5**. No external add-ons are required.
3. To export, install the matching official templates. Choose **Windows** or **Linux** for x86-64. Keep the executable, `Heimweg.pck`, manual, project license and third-party notices together. The Windows alpha is unsigned.

The game uses keyboard and mouse and includes touch controls. Minimum performance requirements have yet to be measured.

Desktop releases use three local slots. A free slot can import a previous version. Version 0.7 writes its own files. Back up your profile before editing save data or testing project changes. The editor and release builds use the same local game directory.

## Scope and development

This alpha focuses on one region, its interiors and ten dungeon floors. Armies use simulated cohorts with up to eight visible vanguard troops. The pupil story has seven milestones, six career paths and recurring families. Long time spans can be advanced through letters.

- [Roadmap](ROADMAP.md) · [GitHub Actions](https://github.com/SaschaSch1984/nest84-heimweg/actions)
- [German player guide](ANLEITUNG.txt) · controls, unlocks and save paths
- [Developer notes](ENTWICKLUNG.txt) · project structure and system interactions
- [Testing](TESTING.md) · checks, scope and limitations
- [MIT license](LICENSE) · [third-party notices](THIRD_PARTY_NOTICES.md)

A NEST84 hobby project by Sascha, built with ChatGPT assistance. The game draws on his original story *Die schwarzen Rosen*. Please keep personal data and saves out of public issues.

[More NEST84 projects](https://nest84.de)
