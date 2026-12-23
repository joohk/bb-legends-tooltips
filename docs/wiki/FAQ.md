# FAQ

## Using it

**How do I open a link inside a tooltip?** Wait for the tooltip to lock (after half a second, the hourglass in its top-right corner turns into a padlock), or press **Ctrl**. Then move the mouse into it and hover the link. See [Using nested tooltips](Getting-Started.md#using-nested-tooltips).

**The tooltip closes when I move toward it.** It hasn't locked yet. Wait for the padlock, or press Ctrl first. You can shorten the wait (**Lock Time**) in [Nested Tooltips' settings](Settings.md#nested-tooltips-own-settings).

**There are too many links.** Switch off the kinds you don't want, and keep **Only the first mention** on. See [Settings](Settings.md).

**Why isn't this word a link?** Usually on purpose: it's an everyday word (Charge, Hook, Brave), it starts a sentence, it's part of a longer name, or it was linked earlier in the same tooltip. [What isn't linked](What-Gets-Linked.md#what-isnt-linked-and-why) has the rules. If you think a link is missing or wrong, please [open an issue](https://github.com/joohk/bb-legends-tooltips/issues) with a screenshot.

**Some underlined words open nothing.** Legends underlines a few headings itself, such as "Company Capacity" in a background's tooltip. They look like links, but they aren't. You can make the real links look different (bold, or another color) in [Nested Tooltips' settings](Settings.md#nested-tooltips-own-settings).

**Why are there no links in the main menu?** The links need a campaign. Start or load one.

**My armor or helmet shows no tooltip.** That's armor or a helmet with layers (mail, a cloak, a visor ...): Nested Tooltips alone can't show their tooltips. Version 0.1.3 of this add-on fixes it: [update](https://github.com/joohk/bb-legends-tooltips/releases/latest). Your `log.html` shows which version you have: `Nested Tooltips for Legends <version> loaded`. If it still happens with 0.1.3 or later, check that only one `mod_nt_legends` zip is in `data`, then please [open an issue](https://github.com/joohk/bb-legends-tooltips/issues) with your `log.html`.

**A skill's numbers differ from what my brother sees in battle.** A link shows the skill itself, not your brother's use of it: perks, masteries and injuries that change its costs or damage aren't counted. In a weapon's tooltip, the link uses that weapon. Anywhere else, crafting previews included, a weapon skill uses a typical weapon and leaves the damage numbers out. The Shieldwall skill shows a wooden shield's block, and Split Shield a hand axe's damage to shields.

## Installing

**I updated, but nothing changed.** Keep only one `mod_nt_legends` zip in your `data` folder: delete the old ones. With two, the game can load the old one. Up to 0.1.3 the file was called `mod_nt_legends.zip`. Your `log.html` says which version loaded: `Nested Tooltips for Legends <version> loaded`.

**Do I need Nested Tooltips too?** Yes. This mod uses it to show the tooltips: install both. See [Install](Getting-Started.md#install).

**Legends says Nested Tooltips is incompatible.** Without this add-on, it is: perk links break, the colors in nested skill tooltips are lost, many weapon skills open only a short card, armor and helmets with layers show no tooltip, and events can't list the weapons, armor and helmets you get. This add-on fixes these, but Legends still doesn't officially support Nested Tooltips. So at every start, in place of Legends' warning that Nested Tooltips "will crash your game", the add-on shows its own notice: it's a stand-in until Legends supports Nested Tooltips, and you use it at your own risk. Click **Ok**. If you still see Legends' warning, check that this add-on's zip (`mod_nt_legends-<version>.zip`) is in your `data` folder, and only one. If it is, please [open an issue](https://github.com/joohk/bb-legends-tooltips/issues) with your `log.html`.

**A tooltip won't go away.** Left-click it to close the newest tooltip, or right-click to close them all.

**Can I add it to a campaign in progress? Remove it?** Yes to both. It keeps nothing in your saves except its settings.

**Does it work with Reforged?** No. Reforged links its own tooltips already, and Reforged and Legends don't go together.

**Does it slow the game down?** It reads the names once per session, in about 25 milliseconds, and keeps each linked tooltip for reuse.

## Known issues

- **Some Legends tooltips show `%effect%` or a broken color.** That's Legends' own: it uses a color named `%effect%` that it never defines. The same text shows without this mod.
- **Split Shield says 4 AP in a two-handed weapon's tooltip, and 6 AP when you open it.** It costs 6. Legends' list in the weapon's tooltip leaves that out.
- **A few Legends skills have no link.** Six unused Legends skills have no working tooltip, so they aren't linked.
- **Names that mean two things aren't linked**: "Poisoned" (two different poisons), "Reload" (the crossbow's and the handgonne's).

## Reporting a bug

Open an [issue](https://github.com/joohk/bb-legends-tooltips/issues). Say what you hovered, and what you saw. Please attach a screenshot, and the game's `log.html` from your `Documents/Battle Brothers` folder. This mod's lines in it start with `[NTL]`.
