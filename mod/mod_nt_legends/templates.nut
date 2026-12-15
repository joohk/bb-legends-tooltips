// A2: Legends' text templates in Nested Tooltips' nested tooltips.
//
// Legends writes colors and values as templates ("[color=%negative%]-25%[/color]", "[color=%status%]Rooted[/color]")
// and fills them in with ::Legends.tooltip(text, entry.param) in patchTooltip
// (mod_legends/hooks/ui/screens/tooltip/tooltip_events.nut), which wraps the vanilla onQuery* functions of
// tooltip_events. MSU's onQueryMSUTooltipData isn't wrapped, so Nested Tooltips' nested tooltips (Skill+, Item+,
// Perk+ links ...) would show the templates unfilled. This fills them in on that path too, the same way Legends does,
// entry by entry. Only for Nested Tooltips' object tooltips, Legends' own MSU tooltips (some of which hold its
// templates, e.g. the camp's configure button) and this mod's own: other mods' MSU tooltips (mod settings
// descriptions and the like) are left exactly as they are.

// The MSU tooltips whose text comes from game objects: Nested Tooltips' built-in kinds, in MSU's table
::NTLegends.ObjectTooltipKinds <- ["Perk", "Skill", "Item", "Entity", "WorldEntity", "CharacterStats", "Obj"];

::NTLegends.isObjectTooltip <- function( _data )
{
	if (typeof _data != "table" || !("modId" in _data) || !("elementId" in _data) || typeof _data.elementId != "string")
		return false;
	if (_data.modId == ::NTLegends.ID || _data.modId == "mod_legends")
		return true;
	if (_data.modId != ::MSU.ID)
		return false;
	local key = split(_data.elementId, "+");
	local kind = key.len() == 0 ? [] : split(key[0], ".");
	return kind.len() != 0 && ::NTLegends.ObjectTooltipKinds.find(kind[0]) != null;
};

// A skill's own description can hold its owner's name and pronouns ("%their% veins", "%name% is dazed"). Legends fills
// them in resolveDescription (mod_legends/hooks/skills/skill.nut) only when the skill's container is a WeakTableRef
// instance; Nested Tooltips sets a stand-in skill's container to the dummy's container table, so they stay unfilled.
// A nested skill tooltip describes the skill in general, so they're filled in neutrally: "this character", "they".
// (A skill the root tooltip's brother has is read off him by Nested Tooltips, with his own name and pronouns.)
::NTLegends.NeutralVars <- null;
::NTLegends.getNeutralVars <- function()
{
	if (::NTLegends.NeutralVars != null)
		return ::NTLegends.NeutralVars;
	local vars = [["title", ""]];
	try
	{
		// -1: Legends' neutral forms (they, them, their, ...), through its older integer-gender path
		::Const.LegendMod.extendVarsWithPronouns(vars, -1);
	}
	catch (e)
	{
		::logWarning(::NTLegends.LogPrefix + "Legends' pronoun helper failed (" + e + "): using plain English ones");
		vars = [["title", ""]];
		foreach (p in ["they", "them", "their", "theirs", "themselves"])
		{
			vars.push([p, p]);
			vars.push([p.slice(0, 1).toupper() + p.slice(1), p.slice(0, 1).toupper() + p.slice(1)]);
		}
	}
	::NTLegends.NeutralVars = vars;
	return vars;
};

// True when position _i of _text starts a sentence: only spaces and BBCode tags stand between it and the start of the
// text or a ".", "!", "?", ":" or line break.
::NTLegends.startsSentence <- function( _text, _i )
{
	local j = _i - 1;
	while (j >= 0)
	{
		local c = _text[j];
		if (c == ' ')
		{
			j--;
		}
		else if (c == ']')
		{
			while (j >= 0 && _text[j] != '[')
				j--;
			j--;
		}
		else
		{
			return c == '.' || c == '!' || c == '?' || c == ':' || c == '\n';
		}
	}
	return true;
};

// "%name%" and "%fullname%" become "this character", capitalized at the start of a sentence
::NTLegends.fillNames <- function( _text )
{
	foreach (key in ["%name%", "%fullname%"])
	{
		local i;
		while ((i = _text.find(key)) != null)
			_text = _text.slice(0, i) + (::NTLegends.startsSentence(_text, i) ? "This character" : "this character") + _text.slice(i + key.len());
	}
	return _text;
};

// Fill in Legends' templates in the text of each entry of a tooltip; returns the same array.
::NTLegends.fillTemplates <- function( _tooltip )
{
	if (typeof _tooltip != "array" || !("Legends" in ::getroottable()) || !("tooltip" in ::Legends))
		return _tooltip;
	foreach (entry in _tooltip)
	{
		if (typeof entry != "table" || !("text" in entry) || typeof entry.text != "string" || entry.text.find("%") == null)
			continue;
		try
		{
			// ::Legends.tooltip appends its colors to the array it gets, so it gets a copy of the entry's own parameters.
			local vars = "param" in entry && typeof entry.param == "array" ? clone entry.param : [];
			local text = ::Legends.tooltip(entry.text, vars);
			if (text.find("%") != null)
				text = ::buildTextFromTemplate(::NTLegends.fillNames(text), ::NTLegends.getNeutralVars());
			entry.text = text;
		}
		catch (e)
		{
			::logError(::NTLegends.LogPrefix + "error filling Legends' templates in \"" + entry.text + "\": " + e);
		}
	}
	return _tooltip;
};

::NTLegends.MH.hook("scripts/ui/screens/tooltip/modules/tooltip", function(q) {
	q.onQueryMSUTooltipData = @(__original) function( _data )
	{
		local ret = __original(_data);
		if (::NTLegends.safeCall("checking an MSU tooltip's kind", @() ::NTLegends.isObjectTooltip(_data), false))
			::NTLegends.fillTemplates(ret);
		return ret;
	}
});
