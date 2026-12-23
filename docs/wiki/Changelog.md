# Changelog

What came in with each version. The current version is **0.1.4**; downloads are on the [releases page](https://github.com/joohk/bb-legends-tooltips/releases).

## 0.1.4

Tested with Legends 20.0.10, MSU 1.9.0, Modern Hooks 0.7.0 and Nested Tooltips 0.5.6.

- **A weapon's attacks open as that weapon has them.** Hover an attack in a weapon's tooltip, and you get that weapon's version. A Militia Glaive's Decapitate link used to show a one-handed cleaver's: 4 AP and 20 fatigue, instead of the glaive's 6 and 25. Shields and thrown items work the same way.
- **Every attack a weapon lists is a link**, also where the weapon gives it another icon or name: the Militia Glaive's Cleave, "Staff Daze", "Chain Thresh".
- **Weapon skills linked in other text show their full tooltip.** A link to Reap in a perk's text, say, opened a short card without the skill's effects: Legends asks which weapon is used, and there was none. Now the skill borrows a typical weapon. Its damage isn't shown there, because that depends on your weapon.
- **The zip's name now has the version in it**, like other mods: `mod_nt_legends-0.1.4.zip` (it was `mod_nt_legends.zip`). When you update, delete the old zip from your `data` folder. If you keep it, the game loads the old one.

## 0.1.3

Tested with Legends 20.0.8, MSU 1.9.0, Modern Hooks 0.7.0 and Nested Tooltips 0.5.6.

- **Armor and helmets with layers show their tooltips.** With Nested Tooltips installed, armor or a helmet with layers (mail, a cloak, a visor ...) showed no tooltip at all, on Legends 20.0.7 and 20.0.8 alike. Nested Tooltips broke on the layers' pictures. Armor and helmets without layers were never affected.
- **Events and contracts list the weapons, armor and helmets you get.** With Nested Tooltips installed, an event or contract reward that gave you a weapon, armor or a helmet couldn't show its "You gain ..." line, with or without layers. The same fix covers it.

## 0.1.2

- **A notice in place of Legends' warning.** At start-up, Legends' warning that Nested Tooltips "will crash your game" is replaced with this add-on's own notice: Legends doesn't officially support Nested Tooltips, this add-on is a stand-in until it does, and you use it at your own risk. 0.1.0 and 0.1.1 took the warning away and showed nothing.
- **Plainer docs.** The wiki and README say that this is a compatibility add-on for Nested Tooltips, and that Legends doesn't officially support it.

## 0.1.1

- **License: MIT.** Use, copy, change and share the mod freely, in your own mods too; keep the copyright notice and the license text with what you take. 0.1.0 was "all rights reserved". Nothing in the game changed.

## 0.1.0

First release. Tested with Legends 20.0.7, MSU 1.9.0, Modern Hooks 0.7.0 and Nested Tooltips 0.5.6.

- **Links.** Names of perks, active skills, effects, traits, injuries, stats and perk groups in Legends' tooltips open their own tooltips, wherever a campaign shows a tooltip, battles included.
- **Nested Tooltips works with Legends.** Perk links show Legends' own perk tooltips, with a brother's own numbers when the link is about him. Legends' colors and numbers are filled in inside nested tooltips. Legends' warning about Nested Tooltips is gone (0.1.2 shows a notice in its place).
- **Perk groups.** A group's tooltip lists its perks by tier. A background's "Has an aptitude for ..." and a perk's "From the ... perk group" link to it.
- **Settings.** Switch each kind of link on or off, and link every mention instead of the first.
- **For modders.** An API to link your own text and to add your own words.
