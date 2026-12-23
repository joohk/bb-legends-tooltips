# Getting Started

## Requirements

| Mod | Version | Where |
|---|---|---|
| Legends | 20.0.7 or later | [Legends' releases](https://github.com/Battle-Brothers-Legends/Legends-public/releases), installed as Legends' own guide says |
| MSU (Modding Standards & Utilities) | 1.9.0 or later | [MSU's releases](https://github.com/MSUTeam/MSU/releases) |
| Modern Hooks | 0.7.0 or later | [Modern Hooks' releases](https://github.com/MSUTeam/Modern-Hooks/releases) |
| Nested Tooltips | 0.5.6 or later | [Nested Tooltips' releases](https://github.com/MSUTeam/nested-tooltips/releases): `mod_nested_tooltips-<version>.zip` |

The versions in this table are the ones it was first tested with; 0.1.4 was tested with Legends 20.0.10. Legends updates often: the names come from Legends' own data, so a new Legends version's perks and effects are linked without an update of this mod. If something breaks after a Legends update, please [say so](https://github.com/joohk/bb-legends-tooltips/issues).

## Install

1. Have Legends running as usual (MSU, Modern Hooks, Legends and its parts).
2. Find your game's `data` folder. On Steam: right-click Battle Brothers, then **Manage > Browse local files**, and open `data`. Your other mods' zips are there.
3. Download **Nested Tooltips**: the file `mod_nested_tooltips-<version>.zip` from [its releases](https://github.com/MSUTeam/nested-tooltips/releases/latest). Put it in `data` as it is: don't unzip it.
4. Download **`mod_nt_legends-<version>.zip`** from the [latest release](https://github.com/joohk/bb-legends-tooltips/releases/latest): the zip under "Assets", not "Source code". Put it in `data` too, without unzipping it.
5. Start the game. Instead of Legends' warning about Nested Tooltips, you'll see this add-on's notice: Legends doesn't officially support Nested Tooltips, this add-on is a stand-in until it does, and you use it at your own risk. Click **Ok**. You don't need to set a load order. The links appear once you start or load a campaign.

**To upgrade**, delete the old `mod_nt_legends` zip from `data`, then put the new one there. Keep only one: with two, the game can load the older one. Up to 0.1.3 the file was called `mod_nt_legends.zip`. **To remove** the mod, delete its zip from `data`.

It's **safe to add to a campaign in progress**, and **safe to remove** from one: the mod keeps nothing in your saves except its settings, which MSU stores there for every mod. If you remove this mod but keep Nested Tooltips, Legends' warning comes back, and Nested Tooltips' perk links break on Legends again.

> Building it yourself: zip the contents of the [repository](https://github.com/joohk/bb-legends-tooltips)'s `mod/` folder (`scripts/`, `mod_nt_legends/` and `ui/`) into `mod_nt_legends-<version>.zip`.

## Using nested tooltips

1. **Hover** something that has a tooltip: a perk in the perk tree, a skill on the skill bar, a recruit's background icon. Names in it that are links are underlined.
2. **Wait for it to lock.** A small hourglass in the tooltip's top-right corner fades out (half a second), then turns into a padlock. Or press **Ctrl** to lock it at once.
3. **Move the mouse into it** and hover a link. Its tooltip opens beside the first, and it can lock in turn, so you can keep following links.
4. **Move away** to close them. A locked tooltip stays a moment after the mouse leaves it.
5. **Or click.** A left-click on a tooltip closes the newest one; a right-click closes them all.

You can change the timings, the lock key and how links look: see [Settings](Settings.md#nested-tooltips-own-settings).

![A recruit's background on the hire screen, and the tooltip of a perk group it names](images/hire.jpg)

## Where the links are

Anywhere Legends shows a tooltip, once a campaign is loaded: the character screen (perks, skills, traits, injuries, stats, items), the hire screen, the world map, battles, and the nested tooltips themselves. Not in the main menu. [What Gets Linked](What-Gets-Linked.md) has the details.
