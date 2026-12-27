# Heimweg · Paths through Aurecanto

[Deutsch / bilingual development update](../README.md) · **[Downloadable desktop alpha: 0.8.10 (Windows/Linux x64)](https://github.com/SaschaSch1984/nest84-heimweg/releases/tag/v0.8.10) · Main source preview: 0.8.16** · Godot 4.8 Standard · Offline single-player RPG

![The South Road into Aurecanto](0814/suedweg.jpg)

Start with a weapon from one of sixteen classes. Join the Adventurers’ Guild at your own pace, look for a missing dachshund and meet the Black Roses. A creature that escapes may turn up again as a rival. The city keeps changing while you explore the valley.

## West Quay and the East Gate

In the 0.8.16 source build, press **Ctrl + H** outdoors in Aurecanto to visit the harbour. Board the moored Heimkehr or cross the basin on the shipyard ferry. **Ctrl + K** guides you along the East Road to Kleehagen and back. The remaining border trails are tests. The full island is still in development. Back up your profile before trying the new save slots (`heimweg_e2_0816_`). See the [build instructions](../README.md#spielen) for the optional actor cache.

## Border trails

Copy the world map for free at the guild hall map table. Press **Ctrl + G**, pick Aurecanto and try P14 towards Kranichmark. The twenty routes are walking trials of the connections between the twelve planned districts. The campaign clock and your position stay put. Press **Esc** to return. Full district scenery and new towns are still in development.

Use **Ctrl + M** for your five maps and dated notes. **Ctrl + P** opens six guild commissions and the household ledger. Start a job at Mira's desk, do the work at the assigned bench, then return to Mira. You can tour a townhouse, rent it or save up to buy it. [German test guide](../NEU-0816.md)

## City signs

Press **Shift + M** or choose **City signs** in the Wayfinder. Pick a live destination or reduce the on-screen icons to nearby signs or your current target. Press **F8** to toggle the extra details on the bridge, stalls and guild buildings. [New screenshots](0815/README.md)

## Start playing

Use [Releases](https://github.com/SaschaSch1984/nest84-heimweg/releases) for published desktop builds. Check the version on the download. For the current source, extract the full repository, open **game/project.godot** in **Godot 4.8 Standard** and press **F5**. Keep the **Sprachen** and **Pakete** directories next to **game**. Back up your profile before trying this version. The game imports legacy saves into new 0.8.16 files and leaves the originals in place.

Choose **Sprache → English** on the title screen. Translation is in progress. Missing text appears in German.

![The Wayfinder in English](0814/wayfinder.jpg)

- Press **Esc** for the Wayfinder. Select a workshop to find a route. Press **E** to enter a building or speak to someone. You can browse recipes on the road and craft at the relevant workstation.
- Meet **Mira** inside the guild hall to pick up mail. Collected letters stay available on the road.
- Long stories require time in the live world between chapters. Menus, sleeping and calendar jumps do not count towards these intervals.
- **I** opens your inventory, **J** the quest log and **M** the map. **Shift + F3** cycles the performance display.

## Add a language

A UTF-8 JSON file in **Sprachen** is enough. Create a starting glossary from the project root and fill in the values. Keep the keys and numbered placeholders. Empty values fall back to German. Restart the game to discover new files.

```sh
python3 tools/sprachen.py --new fr Français
python3 tools/sprachen.py --check Sprachen/fr.json
```

[Language pack format](../SPRACHEN.md) · [Contributing content](../PACKFORMAT.md) · [Tests](../TESTING.md) · [License](../LICENSE) · [Credits](../THIRD_PARTY_NOTICES.md)
