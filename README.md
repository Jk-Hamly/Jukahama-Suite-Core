# Jukahama Suite - Core

**The shared engine behind the Jukahama interface suite for World of Warcraft: Forever.**

Core shows nothing on screen by itself. It is the one addon every Jukahama module needs, and it keeps
them all looking and behaving the same: one style, one settings window, one way to move things.

## What it gives you

- **One settings window** for the whole suite, opened from its minimap button or with `/juka`.
  Every installed module adds its own page.
- **One look.** Windows, buttons, lists and fonts share one dark, gold-trimmed style that sits
  naturally beside Blizzard's own UI.
- **Movable windows.** Drag any suite window by its title bar; windows that stand in for Blizzard
  panels open exactly where Blizzard's would.
- **Fast by design.** Windows build once and open in a fraction of a millisecond; long lists only
  draw the rows you can see.
- **Combat safe.** Anything that may not change in combat waits until combat ends.
- **Debug output** on demand with `/juka debug`, silent otherwise. While it is on, the suite also
  keeps a debug log in your saved settings (window opening times, stutters, frame rate, memory),
  written when you `/reload` or log out, to help track down a problem you report. Nothing is
  recorded while it is off.

## The modules

Install Core, then pick the modules you want. Each is a separate download and can be removed at any
time without breaking the others.

| Module | What it does |
| --- | --- |
| **Vendor** | The merchant window as a searchable grid or sortable list |
| **Trainer** | The trainer window as a searchable, filterable list with a Learn button |
| **Quest Log** | A quest log grouped by zone, with a map of each quest's location, also docked beside the map |
| **Auction** | A Buy tab that filters and sorts the auction house by item stats |
| **Map** | One seamless, zoomable, hand-drawn style map of both continents |

## Commands

- `/juka` opens the settings window.
- `/juka debug` switches debug messages (and the debug log) on or off.
- `/juka log` shows how many lines the debug log holds; `/juka log clear` empties it.

## Source code

This addon is open source on GitHub: [Jk-Hamly/Jukahama-Suite-Core](https://github.com/Jk-Hamly/Jukahama-Suite-Core), one of the Jukahama Suite's repositories (one per addon). Its code is under the MIT License, so you are free to use, change and share it; the game data and art it ships keep their own licences (see its LICENSE.txt).

## Credits

The suite's data and art come from these sources, with thanks. Their licences travel with the
data that uses them.

- **Blizzard Entertainment**: World of Warcraft: Forever's art, interface templates and client
  data, which every window and the map's images are made from. World of Warcraft is a trademark of
  Blizzard Entertainment, Inc.; this suite is not affiliated with or endorsed by Blizzard.
- **MapGen**: the world and dungeon map images and zone data, rendered from the game client's
  files.
- **AI-generated art**: the Alliance and Horde wax seals on the work order page, made for the
  suite (not covered by the code's MIT License).
- **[forever-db](https://github.com/foreverfraddons/forever-db)** (GPL-3.0): WoW Forever's
  townsfolk, vendors and their stock, mailboxes, dungeon entrances, and the boats and zeppelins
  with their routes.
- **Data from [ForeverDB.net](https://foreverdb.net)** (GPL-3.0): the Warband Journal's dungeon
  and raid bosses and what each drops, with drop chances from players' kills in WoW Forever
  (Classic's from cMaNGOS classic-db where Forever has none).
- **[cMaNGOS classic-db](https://github.com/cmangos/classic-db)** (GPL-3.0): what each NPC does,
  vendors' stock, dungeons' levels, where instance entrances lead and where bosses stand.
- **WoW Forever and WoW Classic client tables** (from [wago.tools](https://wago.tools);
  Blizzard Entertainment's game data): where each instance portal stands, so every door of an
  instance has its own entrance, every recipe a work order can ask for, with its materials, and
  the flight masters the map finds the player from inside instances.
- **[Dungeon Journal](https://www.curseforge.com/wow/addons/dungeonjournal)** by Exehn: the idea of
  finding the player inside instances from the game's navigation distances to flight masters.
  The map's way of doing it is written anew, with none of its code.

Through forever-db:

- [QuestieDB (WoW Forever)](https://github.com/Questie/QuestieDB) (GPL-3.0)
- [VMaNGOS world database](https://github.com/vmangos/core) (GPL-2.0-or-later)
- [pfQuest database](https://github.com/shagu/pfQuest) (MIT)
- [AllTheThings (WoW Forever database)](https://github.com/ATTWoWAddon/AllTheThings) (MIT)
- WoW Forever client tables ([wago.tools](https://wago.tools), via AllTheThings): Blizzard
  Entertainment's game data
- [LegacyForever](https://github.com/cjber/legacy-forever) (GPL-3.0-or-later)
- [Shortest Path Forever](https://github.com/cjber/shortest-path-forever) (GPL-3.0-or-later)
- [Drop Tables](https://github.com/valcheffnet/DropTables) (CC BY-SA 4.0), with Blackthornes
  Farmer (MIT), EG Link (CC BY 4.0) and Everloot (CC BY-SA 4.0) data
- WoW Forever client terrain ([wago.tools](https://wago.tools)), zone borders after OpenMap's
  method (MIT)
