// Nested Tooltips for Legends: makes the Nested Tooltips framework (MSU team, installed separately) work on the
// Legends mod, and links the names of perks, skills, effects and so on inside Legends' tooltips.
::NTLegends <- {
	ID = "mod_nt_legends",
	Version = "0.1.4",
	Name = "Nested Tooltips for Legends",
	LogPrefix = "[NTL] ",

	// Legends lists Nested Tooltips as "hard incompatible" and shows a full-screen popup at every start
	// ("... is NOT compatible and will crash your game"). This mod fixes what breaks, but Legends doesn't support
	// Nested Tooltips either: so in place of Legends' popup it shows its own notice that says so. Set to false to
	// keep Legends' popup instead.
	ReplaceLegendsWarning = true
};

::NTLegends.MH <- ::Hooks.register(::NTLegends.ID, ::NTLegends.Version, ::NTLegends.Name);
::NTLegends.MH.require("mod_msu >= 1.9.0", "mod_nested_tooltips >= 0.5.6", "mod_legends >= 20.0.7", "mod_modern_hooks >= 0.7.0");

// After the frameworks and Legends; before Legends' compatibility check, which shows its popups.
::NTLegends.MH.queue(">mod_msu", ">mod_nested_tooltips", ">mod_legends", "<mod_legends_compat_check", function() {
	// Fixes for Nested Tooltips' UI code (armor and helmets with layers): registered here, after Nested Tooltips' queue
	// function registers its nested_tooltips.js, so the page loads this file after it
	::Hooks.registerJS("ui/mods/mod_nt_legends/nested_tooltips_fixes.js");
	::NTLegends.Mod <- ::MSU.Class.Mod(::NTLegends.ID, ::NTLegends.Version, ::NTLegends.Name);

	// Log the error instead of breaking the tooltip or game code we sit in.
	::NTLegends.safeCall <- function( _what, _fn, _fallback = null )
	{
		try
		{
			return _fn();
		}
		catch (e)
		{
			::logError(::NTLegends.LogPrefix + "error in " + _what + ": " + e);
			return _fallback;
		}
	};

	::include("mod_nt_legends/legends_warning.nut");
	::include("mod_nt_legends/templates.nut");
	::include("mod_nt_legends/perk_tooltip.nut");
	// The linker: after templates.nut, so its tooltip hook wraps the template one and sees filled-in text
	::include("mod_nt_legends/linker/lists.nut");
	::include("mod_nt_legends/linker/table.nut");
	::include("mod_nt_legends/linker/matcher.nut");
	::include("mod_nt_legends/item_skills.nut");
	::include("mod_nt_legends/linker/hooks.nut");
	::include("mod_nt_legends/perk_groups.nut");
	::include("mod_nt_legends/settings.nut");
	::include("mod_nt_legends/api.nut");
	::logInfo(::NTLegends.LogPrefix + ::NTLegends.Name + " " + ::NTLegends.Version + " loaded");
});

// The linker's table, built once per session when the first campaign starts or loads (it creates ~750 objects, which
// would stall a hover). Queued here, at load: Modern Hooks ignores functions queued from inside a queued function.
::NTLegends.MH.queue(">mod_msu", ">mod_nested_tooltips", ">mod_legends", function() {
	::NTLegends.safeCall("building the linker's table", function() {
		::NTLegends.Linker.clearCaches();
		::NTLegends.Table.build();
	});
}, ::Hooks.QueueBucket.FirstWorldInit);
