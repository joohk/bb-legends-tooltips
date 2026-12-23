# For Modders

This mod links the tooltips the game builds: Legends' skills, perks, items, stats and so on, and Nested Tooltips' nested ones. Your mod can use the same links in its own text, add its own words, and adjust the rules. Mod id `mod_nt_legends`, namespace `::NTLegends`. The code is [MIT](https://github.com/joohk/bb-legends-tooltips/blob/main/LICENSE.md): copy or adapt any of it in your own mod, keeping the notice. The functions are in [`mod/mod_nt_legends/api.nut`](https://github.com/joohk/bb-legends-tooltips/blob/main/mod/mod_nt_legends/api.nut).

## Use it guarded

The mod is optional for your players, so check for it, in a queue function that runs after it:

```squirrel
::MyMod.MH.queue(">mod_nt_legends", function() {
    if (!::Hooks.hasMod("mod_nt_legends"))
        return;
    ::NTLegends.addKeyword("Influence", ::MyMod.Mod, "Concept.Influence");   // a tooltip in MyMod's MSU table
    ::NTLegends.alias("befuddled", "legend_baffled_effect");                 // another form of a Legends name
    ::NTLegends.deny("Vision");                                               // a name not to link in plain text
});
```

Names and forms are case-sensitive everywhere.

## The functions

### `::NTLegends.link(_text, _selfTarget = null)`

Returns `_text` with Legends' names in it turned into links, by the same rules as Legends' own tooltips. Your mod's own MSU tooltips aren't linked automatically; run their text through `link()` to get the links.

```squirrel
local text = ::Hooks.hasMod("mod_nt_legends") ? ::NTLegends.link(myText) : myText;
```

- `_selfTarget`: one thing not to link, such as your tooltip's own subject: `"Perk+perk_nimble"`, `"Skill+dazed_effect"`, `"CharacterStats+Fatigue"`. For one of your keywords: `"<modID>.<tooltipID>"` (as Nested Tooltips writes it) or `"<modID>:<tooltipID>"`.
- Returns the text unchanged until the names are read (at the first campaign start or load in a session), and while no campaign is loaded (the main menu). It never throws: on an error it returns the text as it was, and logs the error.

### `::NTLegends.addKeyword(_text, _mod, _tooltipID)`

Makes the words `_text` a link to `_tooltipID` in `_mod`'s MSU tooltips.

- `_mod`: your mod's `::MSU.Class.Mod`, or its ID. Use `"mod_msu"` for one of MSU's or Nested Tooltips' own tooltips, such as `"CharacterStats+Hitpoints"`.
- The link is made with your mod's own `Tooltips.parseString`, so register the tooltip with `Mod.Tooltips.setTooltips` as usual.
- The same rules apply as to Legends' names. A one-word keyword isn't linked at the start of a sentence, for one. Where a keyword is also a Legends name, Legends' name wins, with a warning in the log.
- Works before and after the names are read. Your keywords show in every tooltip this mod links, and in `link()`'s text. Players can switch them off with the **Other mods' links** setting.
- Returns `false`, with an error in the log, for a keyword it can't use: a mod MSU doesn't know, or text that doesn't start with a letter or digit, or that holds `[`, `]` or `|`. A tooltip ID your mod hasn't registered is accepted, but gets no links (one error in the log).

### `::NTLegends.deny(_word)`

Never link the name `_word` in plain text. It must match the whole name exactly, and may be more than one word. Where Legends colors the name, or the next word says what it is ("the Rally skill"), it's still linked. Returns `false` only for a `_word` that isn't text.

### `::NTLegends.alias(_text, _scriptFilename)`

Another form of a thing's name. `_text` links to the perk or skill script `_scriptFilename` (`"dazed_effect"`, `"perk_nimble"`, `"iron_jaw_trait"`), or to a stat with `"CharacterStats+<stat>"` (`"CharacterStats+Bravery"`).

- A second alias for the same form replaces the first.
- Returns `false`, with an error in the log, for arguments that aren't text. Once the names are read, it also returns `false` for a script that doesn't exist; called before that, a wrong filename gets no link.

## How it works

- **Where.** Every tooltip the UI asks for passes through one class, `scripts/ui/screens/tooltip/modules/tooltip`. The mod wraps each of its `onQuery*TooltipData` functions, Legends' and MSU's included. It links the `text` of each entry the tooltip returns, and skips the tooltip's own thing. Other mods' MSU tooltips are left alone.
- **The names** are read once per session, at the first world start or load, from Legends' perk defs and from the skill scripts Nested Tooltips registered: about 1,000 names in about 25 ms. A few short hand-kept lists add the other forms Legends uses ("stuns", "daze", "Netted"), keep everyday words plain, and leave out names that mean two things.
- **Caching.** Each link is made once. Each linked tooltip is kept, keyed by its texts, its own thing and its item, up to a size cap.
- **An item's skills.** In a weapon's, shield's or thrown item's tooltip, the links to the skills it grants carry Nested Tooltips' own item data (`Skill+cleave,itemId:<id>,entityId:<id>`), so the item's own version opens. Which skills those are comes from Legends' `getGrantedSkills()`. Nested Tooltips can equip the item itself on its hidden dummy brother; this mod always gives it a copy, so opening a link doesn't run `onEquip` on the player's own item. A skill linked without an item gets a typical one through Nested Tooltips' `m.MSU_NestedTooltipItemScript`: from a short list, else a plain weapon when the skill has `IsWeaponSkill`. Set that field in your skill's `m` to choose the item yourself.
- **Safety.** An error while linking gives back the tooltip as Legends built it, and logs the error. Linking never changes an object's own text: only the copy that goes to the UI.
- **The UI fix.** `ui/mods/mod_nt_legends/nested_tooltips_fixes.js` loads after Nested Tooltips' `nested_tooltips.js` and wraps `MSU.NestedTooltip.replaceIconImagesWithPlaceholders`: the function only gets list items that are objects. Plain values, such as the file names in Legends' `imageOverlayPath` (the layer pictures of armor and helmets, which Nested Tooltips otherwise throws on), are left for Legends to draw. Nested Tooltips runs the same function on event and contract list lines (its `WorldEventScreen.prototype.renderListItem` hook), where Legends gives every weapon, armor and helmet line an `imageOverlayPath` (`[""]` when the item has no layers), so those are covered as well. If the function isn't found, the script logs an error to the UI console and changes nothing.
- **What the fixes do.** Nested Tooltips' perk links are replaced with one that uses Legends' own perk tooltip (MSU's `Perk` tooltip). Legends' `%...%` templates are filled in for Nested Tooltips' object tooltips. Nested Tooltips is taken off Legends' incompatible list, only for the entry that names no version, and this add-on's notice is shown in place of Legends' popup. Set `::NTLegends.ReplaceLegendsWarning = false` before this mod's queue function runs to keep Legends' popup instead.

## Load order

The mod queues after MSU, Nested Tooltips and Legends, and before Legends' compatibility check: `>mod_msu`, `>mod_nested_tooltips`, `>mod_legends`, `<mod_legends_compat_check`. It requires MSU 1.9.0, Nested Tooltips 0.5.6, Legends 20.0.7 and Modern Hooks 0.7.0, or later.

## Found a problem?

Open an [issue](https://github.com/joohk/bb-legends-tooltips/issues): a wrong link, a missing one, or a clash with your mod.
