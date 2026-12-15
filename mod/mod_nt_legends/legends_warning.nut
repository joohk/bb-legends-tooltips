// A3: Legends' "hard incompatible" popup for Nested Tooltips.
//
// Legends (mod_legends/compat_defs.nut) lists mod_nested_tooltips in ::Legends.Compat.HardIncompat with every
// other Reforged framework, and its compatibility check (mod_legends/compat.nut, queued as mod_legends_compat_check,
// after mod_legends) shows a full-screen popup for each entry: "... is NOT compatible and will crash your game".
// The two things that do break are fixed by this mod (perk_tooltip.nut, templates.nut), so this mod takes that one
// entry off the list. It runs in this mod's queue function, which is queued before mod_legends_compat_check.
// The list is Legends' internal data: if it isn't there in the expected shape, nothing is changed.

::NTLegends.removeLegendsWarning <- function()
{
	if (!::NTLegends.RemoveLegendsWarning)
		return 0;
	if (!("Legends" in ::getroottable()) || !("Compat" in ::Legends) || !("HardIncompat" in ::Legends.Compat))
		return 0;
	local hard = ::Legends.Compat.HardIncompat;
	if (!("List" in hard) || typeof hard.List != "array")
		return 0;
	local removed = 0;
	for (local i = hard.List.len() - 1; i >= 0; i--)
	{
		local entry = hard.List[i];
		if (typeof entry != "table" || !("ID" in entry) || entry.ID != "mod_nested_tooltips")
			continue;
		// Today's entry names no version. One that does would mean Legends found a given Nested Tooltips version
		// broken: keep that popup.
		if ("Version" in entry && entry.Version != null)
		{
			::logWarning(::NTLegends.LogPrefix + "Legends lists Nested Tooltips up to version " + entry.Version + " as incompatible: keeping its warning");
			continue;
		}
		hard.List.remove(i);
		removed++;
	}
	if (removed > 0)
		::logInfo(::NTLegends.LogPrefix + "took Nested Tooltips off Legends' incompatible list: this mod makes them work together");
	return removed;
};

// This mod's queue function only runs before Legends' check while Legends registers it under this name
if (!::Hooks.hasMod("mod_legends_compat_check"))
	::logWarning(::NTLegends.LogPrefix + "Legends' compatibility check (mod_legends_compat_check) isn't registered: its popup for Nested Tooltips may still show");
::NTLegends.safeCall("removeLegendsWarning", ::NTLegends.removeLegendsWarning);
