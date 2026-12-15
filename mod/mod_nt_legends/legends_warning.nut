// A3: Legends' "hard incompatible" popup for Nested Tooltips, replaced with this add-on's own notice.
//
// Legends (mod_legends/compat_defs.nut) lists mod_nested_tooltips in ::Legends.Compat.HardIncompat with every
// other Reforged framework, and its compatibility check (mod_legends/compat.nut, queued as mod_legends_compat_check,
// after mod_legends) shows a full-screen popup for each entry: "... is NOT compatible and will crash your game".
// With this add-on that isn't so: what breaks is fixed (perk_tooltip.nut, templates.nut). But Legends doesn't
// support Nested Tooltips either, so this add-on doesn't just drop the warning: it takes that one entry off the list
// and shows its own notice in the same full-screen popup, saying so. It runs in this mod's queue function, which is
// queued before mod_legends_compat_check. The list is Legends' internal data: if it isn't there in the expected
// shape, nothing is changed and Legends' popup shows as before.

// The notice. MSU's popup puts this mod's name above it.
::NTLegends.LegendsNotice <- "Legends doesn't officially support Nested Tooltips, and lists it as incompatible. "
	+ "This compatibility add-on makes them work together, as a stand-in until Legends supports Nested Tooltips itself. "
	+ "Use it at your own risk.";

::NTLegends.replaceLegendsWarning <- function()
{
	if (!::NTLegends.ReplaceLegendsWarning)
		return 0;
	if (!("Legends" in ::getroottable()) || !("Compat" in ::Legends) || !("HardIncompat" in ::Legends.Compat))
		return 0;
	local hard = ::Legends.Compat.HardIncompat;
	if (!("List" in hard) || typeof hard.List != "array")
		return 0;
	local found = [];
	foreach (i, entry in hard.List)
	{
		if (typeof entry != "table" || !("ID" in entry) || entry.ID != "mod_nested_tooltips")
			continue;
		// Today's entry names no version. One that does would mean Legends found a given Nested Tooltips version
		// broken: keep that popup.
		if ("Version" in entry && entry.Version != null)
		{
			::logWarning(::NTLegends.LogPrefix + "Legends lists Nested Tooltips up to version " + entry.Version + " as incompatible: keeping its warning");
			continue;
		}
		found.push(i);
	}
	if (found.len() == 0)
		return 0;
	// The notice first: if it can't be shown, Legends' warning stays
	::NTLegends.Mod.Debug.addPopupMessage(::NTLegends.LegendsNotice, ::MSU.Popup.State.Full);
	for (local j = found.len() - 1; j >= 0; j--)
		hard.List.remove(found[j]);
	::logInfo(::NTLegends.LogPrefix + "replaced Legends' warning about Nested Tooltips with this add-on's notice");
	return found.len();
};

// This mod's queue function only runs before Legends' check while Legends registers it under this name
if (!::Hooks.hasMod("mod_legends_compat_check"))
	::logWarning(::NTLegends.LogPrefix + "Legends' compatibility check (mod_legends_compat_check) isn't registered: its popup for Nested Tooltips may show as well as this add-on's notice");
::NTLegends.safeCall("replaceLegendsWarning", ::NTLegends.replaceLegendsWarning);
