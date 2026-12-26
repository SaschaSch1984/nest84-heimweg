![NEST84 — Open Source Workshop](https://github.com/SaschaSch1984/SaschaSch1984/raw/main/nest84-banner.svg)

# Heimweg · Licht über Aurecanto

**Alpha 0.8.10 · Godot 4.8 Standard · offline single-player · German**

You arrive at the gates of Aurecanto without a home or a profession. Find a lost dachshund, build a life among the Black Roses or study the forbidden arts. One character can eventually learn all 1,680 techniques and eight fusions. Guild promotion is optional.

[Desktop releases](https://github.com/SaschaSch1984/nest84-heimweg/releases) · [German player guide](ANLEITUNG.txt) · [Shared project baseline](PROJEKTSTAND.md) · [Testing](TESTING.md)

![The summoned undead wolves in front of Aurecanto](docs/Hoellenwoelfe.png)

## New in 0.8.10

* **Track an individual creature.** Use **Ctrl + F12** to open the field journal. The feeding preview is free. Feed a suitable slime real iron five times to transform it. A defeated iron slime drops one quartz.
* **Forge your own weapon.** Open **I → Waffenkammer → Feinschmiede**. Set the quartz into the pommel, name your sword and add a maker's mark. Reforging preserves its identity.
* **Explore Aurecanto.** Set **F1 → Bild & Sicht** to High or Ultra for the new forests, lighting, reflections and tracks. A melee attack now checks range on contact.
* **Count your coins.** The wallet uses whole copper pieces. 100 copper make 1 silver and 100 silver make 1 gold.

See the [German guide](ANLEITUNG.txt) for the controls, the phoenix amulet and save compatibility. Back up files from earlier 0.8.10 previews before using the same slots.

## Previously in 0.8.9

* **Evolve a technique.** Under **Tab → Evolution**, pair Nebelwölfe with a fire spell three times. Select Glutwolf, then use five pairs with necromancy to unlock Untoter Höllenwolf. Successful casts must be within 15 seconds of one another. Each of the 1,240 usable techniques can progress along four shared elemental paths. Progress stays with each skill. Passive development remains in the grimoire.
* **Discover 448 subspecies.** Open **F12** to browse the 100 base species, their forms and installed packs. Visit Windkluft and use **Shift + F12** near a slime to try different diets. Details are in [BESTIARIUM.txt](BESTIARIUM.txt).
* **Forge equipment.** Under **I → Waffenkammer**, search for Südtor and try another material. The armory offers 1,387 designs and 106,207 additional material combinations. An iron blade and a mithril blade share a pattern. Learn more about the [81 materials and crafting](AUSRUESTUNG.md).

![Evolution and progress for Nebelwölfe](docs/Evolution.png)

| Field guide | Workshop |
| --- | --- |
| ![Slime forms in the bestiary](docs/Unterarten.png) | ![Mithril weapon in the armory](docs/Werkstoffe.png) |

These are game captures from prepared profiles. The screenshots include unlocked features. Start a new character to discover them at your own pace.

## Train across classes

Press **Tab** to explore all 112 paths and their 1,680 techniques, or **Ctrl + F** in the tree to search. Choose up to five goals. Your first locked goal outside your two active classes earns 25% extra class XP. Training pauses in the practice room. The eight fusions link back to their ingredients. **X** shows a least-cost talent route and supports individual refunds. **K** still opens the Q editor. See [the German guide](ANLEITUNG.txt) for a summoner learning necromancy.

![The Bestienrufer skill tree](docs/Skillbaum.png)

The main project includes the subspecies and material systems and retains the original JSON pack format. Experimental side builds keep their own profiles.

## Die Jäger des Mondhains

This build combines the bestiary, armory and data-only expansion packs. Keep `Pakete/` next to `game/` in this project, or next to the executable in a desktop export. Open **Esc → Pakete** after entering the world. You can drop new JSON files onto this page, then restart. **F12 → Pakete** shows enemy models and **I → Waffenkammer → Eigene** shows equipment. The offline editor is [Baukasten.html](Baukasten.html).

The [package format](PACKFORMAT.md) covers regional chances, loading order and cross-package rewards. See [enemy fields](GEGNER.md) and [item fields](AUSRUESTUNG.md). [Test instructions](TESTING.md) include a reproducible wild dragon encounter and save compatibility checks.

![Wild dragon and slime during the same encounter](docs/Anfaengerwald.png)


You wake up on the road to Aurecanto without a home, a coat of arms or your dog. Take your first job from Mira, look for a trail of paw prints and decide how close to get to the Black Roses. Promotions are optional. If you have a minute, Karl needs help with a carburettor.

![Riding the red moped into Aurecanto](docs/Die-Rote.jpg)

## Explore the enlarged valley

The 2,048 m square now includes four additional city districts and eight outlying destinations. Press **M** for local routes. **F1** opens the postal service, freight and travel planner, and the atlas. The six continents and twelve proposed realms are reference material. The playable region remains the valley around Aurecanto.

Open a travel chest near the South Road with **E**. Take a single stack and reopen the chest. Dungeon rewards use the same persistent layout. Monsters appear beyond town and their positions are hidden on both maps. The quest tracker points to a hunting area.

Seventeen local residents reconsider their plans, trade and spread news during the day. Follow Jette and Ylvie as they start a boat service. Help Nela at the West Quay recover her papers and choose an independent future.

## Test the living city

Use **F1** to visit Anni, share a meal and pledge to help her family. Look for an apple tree on the road south. The five chapters of each family story span twelve in-game years. Open the district page to prioritize construction and the chronicle to see how residents and buildings change. Use a separate slot for time skips, which are saved automatically.

Two caves and the ten floors of Sternentief change at 06:00. Theo may go for a walk once he joins. **N** recalls him. The broken road south of town starts the story of bus 84. F1 also holds prior careers, guild management, spell research and work for the undead.

## Desktop packages

Choose the ZIP for your operating system under [Releases](https://github.com/SaschaSch1984/nest84-heimweg/releases). Compare the version with the source above. Build from source if a desktop package is still pending.

Extract the complete ZIP and keep the data pack next to the executable. Launch `Heimweg.exe` on Windows or `./Heimweg.x86_64` on Linux. For Linux archives extracted without execute permissions, run `chmod +x Heimweg.x86_64` in the game folder first. The in-game text and bundled manual are in German.

**Save compatibility** · An empty 0.8.10 slot imports version 0.8.9 or earlier without modifying the original or its backup.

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

Desktop releases use three local slots. A free slot can import a previous version. Version 0.8.10 writes its own files. Back up your profile before editing save data or testing project changes. The editor and release builds use the same local game directory.

## Scope and development

This alpha focuses on one region, its interiors and ten dungeon floors. Armies use simulated cohorts with up to eight visible vanguard troops. The pupil story has seven milestones, six career paths and recurring families. Long time spans can be advanced through letters.

- [Roadmap](ROADMAP.md) · [GitHub Actions](https://github.com/SaschaSch1984/nest84-heimweg/actions)
- [German player guide](ANLEITUNG.txt) · controls, unlocks and save paths
- [Developer notes](ENTWICKLUNG.txt) · project structure and system interactions
- [Testing](TESTING.md) · checks, scope and limitations
- [MIT license](LICENSE) · [third-party notices](THIRD_PARTY_NOTICES.md)

A NEST84 hobby project by Sascha, built with ChatGPT assistance. The game draws on his original story *Die schwarzen Rosen*. Please keep personal data and saves out of public issues.

[More NEST84 projects](https://nest84.de)
