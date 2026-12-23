# Nested Tooltips for Legends

**Nested Tooltips for Legends** is a Battle Brothers mod for [Legends](https://github.com/Battle-Brothers-Legends/Legends-public). It turns the names in Legends' tooltips into **links**: hover a perk, a skill, an effect, a trait, an injury, a stat or a perk group named in a tooltip, and its own tooltip opens beside it. Then follow the links in that one too. It's a **compatibility add-on** for [Nested Tooltips](https://github.com/MSUTeam/nested-tooltips), LordMidas's framework from the MSU team: you install Nested Tooltips as it is, and this add-on makes it work with Legends.

> **Use it at your own risk.** Legends doesn't officially support Nested Tooltips, and lists it as incompatible. This add-on is a stand-in until Legends supports Nested Tooltips itself. At start-up it shows a notice that says so, in place of Legends' warning.

**[Download the latest release](https://github.com/joohk/bb-legends-tooltips/releases/latest)** · [The wiki](https://github.com/joohk/bb-legends-tooltips/wiki) · [Install](docs/wiki/Getting-Started.md#install) · [What gets linked](docs/wiki/What-Gets-Linked.md) · [FAQ](docs/wiki/FAQ.md)

![The Wind Reader perk's tooltip in the perk tree, with links to Ranged Defense and two perk groups, and the Ranged Defense tooltip opened from it](docs/wiki/images/perk-tree.jpg)

## Requirements

- Legends 20.0.7 or later, MSU 1.9.0 or later, Modern Hooks 0.7.0 or later, and [Nested Tooltips](https://github.com/MSUTeam/nested-tooltips/releases) 0.5.6 or later. Tested with Legends 20.0.10, MSU 1.9.0, Modern Hooks 0.7.0 and Nested Tooltips 0.5.6.

## Install

1. Download Nested Tooltips (`mod_nested_tooltips-<version>.zip`) from [its releases](https://github.com/MSUTeam/nested-tooltips/releases/latest) and put it in your Battle Brothers `data` folder (on Steam: right-click the game, **Manage > Browse local files**, then `data`). Don't unzip it.
2. Download `mod_nt_legends-<version>.zip` from the [latest release](https://github.com/joohk/bb-legends-tooltips/releases/latest) (under Assets, not "Source code") and put it in the same folder, also without unzipping it. When upgrading, delete the old `mod_nt_legends` zip first: keep only one in `data`, or the game can load the older one. Up to 0.1.3 the file was called `mod_nt_legends.zip`.
3. Start the game. Instead of Legends' warning about Nested Tooltips, you'll see this add-on's notice: Legends doesn't officially support Nested Tooltips, and you use it at your own risk. Click **Ok**. The links appear once you start or load a campaign.

Safe to add to a campaign in progress, and to remove from one: delete its zip from `data`.

## Bugs and feedback

Open an [issue](https://github.com/joohk/bb-legends-tooltips/issues/new/choose): a wrong link, a missing one, or an error. A screenshot of the tooltip helps most; attach the game's `log.html` (in your `Documents/Battle Brothers` folder) too.

## For modders

Other mods can link their own text, add their own words and adjust the rules: see [For Modders](docs/wiki/For-Modders.md). The mod is in `mod/`: `scripts/` (registration), `mod_nt_legends/` (the fixes, the linker, perk groups, the settings and the API) and `ui/` (a fix for Nested Tooltips' UI code).

## License

[MIT](LICENSE.md): use, copy, change and share it freely, in your own mods too. Keep the copyright notice and the license text with the files you take.

Battle Brothers is the work of Overhype Studios. Legends, MSU, Modern Hooks and Nested Tooltips are the work of their own authors: they aren't included here, and this license doesn't cover them.
