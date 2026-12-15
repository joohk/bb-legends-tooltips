# Nested Tooltips for Legends

**Nested Tooltips for Legends** is a Battle Brothers mod for [Legends](https://github.com/Battle-Brothers-Legends/Legends-public). It turns the names in Legends' tooltips into **links**: hover a perk, a skill, an effect, a trait, an injury, a stat or a perk group named in a tooltip, and its own tooltip opens beside it. Then follow the links in that one too. It is built on the MSU team's [Nested Tooltips](https://github.com/MSUTeam/nested-tooltips), and fixes what keeps that framework from working with Legends.

**[Download the latest release](https://github.com/joohk/bb-legends-tooltips/releases/latest)** · [The wiki](https://github.com/joohk/bb-legends-tooltips/wiki) · [Install](docs/wiki/Getting-Started.md#install) · [What gets linked](docs/wiki/What-Gets-Linked.md) · [FAQ](docs/wiki/FAQ.md)

![The Wind Reader perk's tooltip in the perk tree, with links to Ranged Defense and two perk groups, and the Ranged Defense tooltip opened from it](docs/wiki/images/perk-tree.jpg)

## Requirements

- Legends 20.0.7 or later, MSU 1.9.0 or later, Modern Hooks 0.7.0 or later, and [Nested Tooltips](https://github.com/MSUTeam/nested-tooltips/releases) 0.5.6 or later. Those are the tested versions.

## Install

1. Download Nested Tooltips (`mod_nested_tooltips-<version>.zip`) from [its releases](https://github.com/MSUTeam/nested-tooltips/releases/latest) and put it in your Battle Brothers `data` folder (on Steam: right-click the game, **Manage > Browse local files**, then `data`). Don't unzip it.
2. Download `mod_nt_legends.zip` from the [latest release](https://github.com/joohk/bb-legends-tooltips/releases/latest) (under Assets, not "Source code") and put it in the same folder, also without unzipping it. When upgrading, replace the old file.
3. Start the game: Legends' warning about Nested Tooltips no longer shows. The links appear once you start or load a campaign.

Safe to add to a campaign in progress, and to remove from one: delete `mod_nt_legends.zip` from `data`.

## Bugs and feedback

Open an [issue](https://github.com/joohk/bb-legends-tooltips/issues/new/choose): a wrong link, a missing one, or an error. A screenshot of the tooltip helps most; attach the game's `log.html` (in your `Documents/Battle Brothers` folder) too.

## For modders

Other mods can link their own text, add their own words and adjust the rules: see [For Modders](docs/wiki/For-Modders.md). The mod is in `mod/`: `scripts/` (registration) and `mod_nt_legends/` (the fixes, the linker, perk groups, the settings and the API).

## License

All rights reserved, with the same permissions Reforged uses: you may download, play and read the source; no re-uploads; ask before modifying, forking or using its files; no use in paid mods. Calling its API from your own mod needs no permission. See [LICENSE.md](LICENSE.md). To ask, open an issue.

Battle Brothers is the work of Overhype Studios. Legends, MSU, Modern Hooks and Nested Tooltips are the work of their own authors and aren't included here.
