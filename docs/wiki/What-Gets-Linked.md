# What Gets Linked

## The kinds of links

| Kind | Examples | Opens |
|---|---|---|
| **Perks** | Nimble, Battle Forged, Rotation | The perk's tooltip. About one of your brothers (in his perk tree, say), it's Legends' full tooltip with his own numbers; elsewhere, the perk's name and description. |
| **Active skills** | Rotation, Shieldwall, Bash, Puncture | The skill's tooltip |
| **Effects and statuses** | Dazed, Stunned, Rooted, Netted, Staggered, Reassured | The effect's tooltip |
| **Traits** | Iron Jaw, Night Owl, the Brave trait | The trait's tooltip |
| **Injuries** | Broken Arm, Missing Eye, Cut Artery | The injury's tooltip |
| **Stats** | Fatigue, Initiative, Melee Skill, Resolve, Vision, morale states (Steady, Wavering, Fleeing...) | The stat's tooltip. Morale states open the Morale tooltip, where Legends colors them. |
| **Perk groups** | "Has an aptitude for **maces**", "From the **Mace** perk group" | The group's perks, tier by tier, each a link. See [Perk groups](#perk-groups). |
| **Other mods' words** | Whatever they add | That mod's own tooltip. See [For Modders](For-Modders.md). |

Legends writes the same thing many ways: "stuns", "stunned" and "Stun" all open Stunned; "daze" opens Dazed; "Netted" opens Trapped in Net. Those are linked too.

A weapon's tooltip lists each skill it gives on its own line, with its icon ("Bash (4 AP)"); each one is linked, and opens as that weapon has it: its own costs, range and damage. The same goes for shields and thrown items. Linked anywhere else, a weapon skill shows what it does with a typical weapon, without damage numbers. In battle, the effects listed in a fighter's tooltip (Dazed, say) are linked too.

Nested Tooltips' own links work too: the stat icons in tooltips (the fatigue icon opens the Fatigue tooltip), and perk icons.

## What isn't linked, and why

The goal is links where you'd want one, and none in ordinary words. So:

- **Everyday words stay words.** Many Legends names are also plain English: Charge, Strike, Hook, Recover, Hidden, and one-word traits and injuries such as Brave, Quick, Old or Sick. These are linked only where Legends colored them as a skill, status or perk, or where the next word says what they are ("the Recover skill", "the Brave trait"). Multi-word names (Iron Jaw, Broken Arm) are linked anywhere.
- **Not at the start of a sentence**, for a one-word name in plain text, and not when it's part of a longer name ("Wooden Flail" isn't the Flail skill).
- **Once per tooltip.** Each thing is linked at its first mention only ("stuns" and "Stunned" count as one). The [settings](Settings.md) can link every mention instead.
- **Never the tooltip's own thing.** The Rotation perk's tooltip links the Rotation *skill* it grants, not itself.
- **Not on a stat icon's own line.** When a line already has the Fatigue icon (a link), "Fatigue" in it isn't linked again. Other stats on that line still are.
- **Names that mean two things** aren't linked. "Poisoned" is both the goblins' poison and the spiders'. "Reload" is both the crossbow's and the handgonne's. "Reload Bolt" is linked.
- **Not linked at all:** item names, enemies' names, and enemy-only racial traits.
- **Not in the main menu.** The links need a campaign: start or load one.
- **Not in other mods' own tooltips**, unless that mod asks for it (see [For Modders](For-Modders.md)). Mod settings descriptions and the like are left exactly as they are.

## Perk groups

Legends builds every perk tree from perk groups: Mace, Axe, Agile, Faith, Ranger and so on. Two places name them:

- **A background's tooltip**: "Has an aptitude for maces and swords. Likes wearing heavy armor. Is skilled in faith. Is agile." Each of those words is that brother's group, linked. You see it when you hover a recruit's background icon on the hire screen, and in the other town and camp screens that show one (barber, temple, training hall; the camp's commander, healer and painter). Legends picks the words at random each time it shows the tooltip, so they can change between hovers; the links follow.
- **A perk's tooltip**, at the bottom: "From the Flail or Mace perk groups". Each group name is a link.

A group's tooltip lists its perks by tier: "Tier 1: Nimble, ...". Each perk is a link.

Two pairs of groups share a name: "Sling" (a weapon group and a class group) and "Ranger" (a player group and an enemy-only one). In a perk's tooltip, the link goes to the group that holds that perk. Where nothing tells them apart, the name isn't linked.

## Languages

The links follow Legends' English names, as Legends writes them.
