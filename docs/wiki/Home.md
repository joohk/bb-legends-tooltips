# Nested Tooltips for Legends

**Nested Tooltips for Legends** is a Battle Brothers mod for [Legends](https://github.com/Battle-Brothers-Legends/Legends-public). It turns the names in Legends' tooltips into **links**. When a tooltip names a perk, a skill, an effect, a trait, an injury, a stat or a perk group, hover the name and that thing's own tooltip opens beside it. Then follow the links in that one too.

It's a **compatibility add-on** for [Nested Tooltips](https://github.com/MSUTeam/nested-tooltips), LordMidas's framework from the MSU team. You install Nested Tooltips as it is, and this add-on makes it work with Legends.

> **Use it at your own risk.** Legends doesn't officially support Nested Tooltips, and lists it as incompatible. This add-on is a stand-in until Legends supports Nested Tooltips itself. At start-up it shows a notice that says so, in place of Legends' warning.

**[Download the latest release](https://github.com/joohk/bb-legends-tooltips/releases/latest)** · [Install](Getting-Started.md#install) · [What gets linked](What-Gets-Linked.md) · [FAQ](FAQ.md) · [Report a bug](https://github.com/joohk/bb-legends-tooltips/issues)

Needs Legends 20.0.7 or later, with MSU, Modern Hooks and Nested Tooltips. Safe to add to a campaign in progress, and to remove from one. Version 0.1.4. Free to reuse: [MIT license](https://github.com/joohk/bb-legends-tooltips/blob/main/LICENSE.md).

![The Wind Reader perk's tooltip in the perk tree, with links to Ranged Defense and two perk groups, and the Ranged Defense tooltip opened from it](images/perk-tree.jpg)

## The mod in one minute

- **Names become links.** "Unlocks the Rotation skill", "anyone hit is Dazed", "builds up 15 Fatigue", "Has an aptitude for maces": each name opens its own tooltip. There's no list to keep up: the names come from Legends' own data each time you play, so a new Legends version's perks and effects are linked too.
- **Tooltips inside tooltips.** Hover a link and its tooltip opens. When a tooltip **locks** (after half a second, its hourglass turns into a padlock; or press **Ctrl**), you can move the mouse into it and hover the links inside. See [Using nested tooltips](Getting-Started.md#using-nested-tooltips).
- **Nested Tooltips works with Legends**, unofficially:
  - perk links show Legends' own perk tooltips (with a brother's own numbers when the link is about him);
  - Legends' colors and numbers are filled in inside nested tooltips;
  - an attack linked in a weapon's tooltip opens as that weapon has it, with its own costs and range;
  - armor and helmets with layers show their tooltips;
  - events and contracts list the weapons, armor and helmets you get;
  - at start-up, this add-on's notice takes the place of Legends' warning that Nested Tooltips "will crash your game".
- **Perk groups.** A recruit's "Has an aptitude for maces and swords" and a perk's "From the Mace perk group" link to the group: its perks, tier by tier, each a link.
- **In battle too.** Fighters' tooltips, the skill bar and status effects are linked as everywhere else.
- **Your choice.** A [settings page](Settings.md) switches each kind of link on or off, and can link every mention instead of the first.

## In pictures

| | |
|---|---|
| <a href="What-Gets-Linked.md"><img src="images/battle.jpg" width="420" alt="A skill's tooltip in battle, and the Fatigue tooltip it links"></a><br>**In battle:** a skill's tooltip links Fatigue | <a href="What-Gets-Linked.md#perk-groups"><img src="images/hire.jpg" width="420" alt="A recruit's background on the hire screen, and a perk group's tooltip"></a><br>**Perk groups:** a recruit's aptitudes, and a group's perks |

## Where to start

| If you want to... | Read |
|---|---|
| Install it, and learn to use nested tooltips | [Getting Started](Getting-Started.md) |
| Know what becomes a link, and what doesn't | [What Gets Linked](What-Gets-Linked.md) |
| Turn some links off | [Settings](Settings.md) |
| Find an answer, or a known issue | [FAQ](FAQ.md) |
| Add links from your own mod | [For Modders](For-Modders.md) |
| See what changed | [Changelog](Changelog.md) |

## Credits

[Nested Tooltips](https://github.com/MSUTeam/nested-tooltips) is LordMidas's, with the MSU team. [MSU](https://github.com/MSUTeam/MSU) and [Modern Hooks](https://github.com/MSUTeam/Modern-Hooks) are the MSU team's. [Legends](https://github.com/Battle-Brothers-Legends/Legends-public) is the Legends team's. Battle Brothers is Overhype Studios'. None of their files are included here: this mod changes the game at run time, through hooks, and needs each of them installed.
