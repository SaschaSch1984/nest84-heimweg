# Heimweg · Paths through Aurecanto

[Deutsch](../README.md) · **0.8.14 alpha** · Windows & Linux x64 · Godot 4.8 Standard · Offline single-player RPG

![The South Road into Aurecanto](0814/suedweg.jpg)

Start with a weapon from one of sixteen classes. Join the Adventurers’ Guild at your own pace, look for a missing dachshund and meet the Black Roses. A creature that escapes may turn up again as a rival. The city keeps changing while you explore the valley.

## Start playing

Use [Releases](https://github.com/SaschaSch1984/nest84-heimweg/releases) for published desktop builds. Check the version on the download. For the current source, extract the full repository, open **game/project.godot** in **Godot 4.8 Standard** and press **F5**. Keep the **Sprachen** and **Pakete** directories next to **game**. Back up your profile before trying this version. It shares the three 0.8.13 slots.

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
