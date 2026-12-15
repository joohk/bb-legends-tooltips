// For other mods: link Legends' names in their own text, and add their own words to this mod's links.
//
// Why link(): this mod links the tooltips the game builds (Legends' skills, perks, items ...) and Nested Tooltips' nested
// ones. Another mod's own MSU tooltips aren't linked automatically: run their text through link() to get the same links.
//
// Use it guarded, in a queue function that runs after this mod:
//
//   ::MyMod.MH.queue(">mod_nt_legends", function() {
//       if (!::Hooks.hasMod("mod_nt_legends"))
//           return;
//       ::NTLegends.addKeyword("Influence", ::MyMod.Mod, "Concept.Influence");   // a tooltip in MyMod's MSU table
//       ::NTLegends.alias("befuddled", "legend_baffled_effect");                 // another form of a Legends name
//       ::NTLegends.deny("Vision");                                               // a name not to link in plain text
//   });
//   ...
//   local text = ::Hooks.hasMod("mod_nt_legends") ? ::NTLegends.link(myText) : myText;
//
// link() returns the text unchanged until the table of names is built (the first campaign start or load in a session)
// and while no campaign is loaded (the main menu). Names and forms are case-sensitive everywhere.

// _text with the names in it turned into links, by the same rules as Legends' own tooltips. _selfTarget: one thing not
// to link, such as the tooltip's own subject: "Perk+perk_nimble", "Skill+dazed_effect", "CharacterStats+Fatigue", or for
// a keyword of another mod "<modID>.<tooltipID>" (as Nested Tooltips writes it) or "<modID>:<tooltipID>".
::NTLegends.link <- function( _text, _selfTarget = null )
{
	if (typeof _text != "string" || !::NTLegends.Table.IsBuilt || !("State" in ::World) || ::World.State == null)
		return _text;
	local self = {};
	if (typeof _selfTarget == "string")
	{
		self[_selfTarget] <- true;
		local dot = _selfTarget.find(".");
		if (dot != null)
			self[_selfTarget.slice(0, dot) + ":" + _selfTarget.slice(dot + 1)] <- true;
	}
	return ::NTLegends.safeCall("link()", function() {
		::NTLegends.Linker.syncConfig();
		return ::NTLegends.Linker.linkText(_text, { Self = self, Linked = {}, Icon = null });
	}, _text);
};

// Make the words _text a link to _tooltipID in _mod's MSU tooltips. _mod: the mod's ::MSU.Class.Mod, or its ID; "mod_msu"
// for one of MSU's or Nested Tooltips' own tooltips, such as "CharacterStats+Hitpoints". The same rules apply as to
// Legends' names (a one-word keyword isn't linked at the start of a sentence, for one), and where a keyword is also a
// Legends name, Legends' name wins (a warning in the log says so). Returns false, with an error in the log, for a
// keyword it can't use: a mod MSU doesn't know, or text that doesn't start with a letter or digit or holds [ ] or |.
// A tooltip ID the mod hasn't registered is accepted, but its links aren't made (an error in the log, once).
::NTLegends.addKeyword <- function( _text, _mod, _tooltipID )
{
	local fail = function( _why ) {
		::logError(::NTLegends.LogPrefix + "addKeyword(" + _text + "): " + _why);
		return false;
	};
	local modID = typeof _mod == "string" ? _mod : ((typeof _mod == "instance" || typeof _mod == "table") && "getID" in _mod ? _mod.getID() : null);
	if (typeof modID != "string")
		return fail("the mod must be a ::MSU.Class.Mod or its ID");
	if (!::MSU.hasMod(modID))
		return fail("MSU doesn't know a mod " + modID);
	if (typeof _tooltipID != "string" || _tooltipID == "")
		return fail("the tooltip ID must be text");
	if (typeof _text != "string" || _text.find("[") != null || _text.find("]") != null || _text.find("|") != null
		|| ::NTLegends.Table.firstWord(_text) == "" || _text[0] == '\'')
		return fail("a keyword must be text that starts with a letter or digit, without [ ] or |");
	local keyword = { Text = _text, ModID = modID, TooltipID = _tooltipID };
	::NTLegends.Lists.Custom.push(keyword);
	if (::NTLegends.Table.IsBuilt)
	{
		::NTLegends.safeCall("addKeyword()", @() ::NTLegends.Table.addCustom(keyword));
		::NTLegends.Linker.clearCaches();
	}
	return true;
};

// Never link the name _word (one or more words; it must match the whole name exactly) in plain text. Where Legends colors
// it, or the next word says what it is ("the Rally skill"), it still links. Returns false only for a non-text _word.
::NTLegends.deny <- function( _word )
{
	if (typeof _word != "string")
		return false;
	if (::NTLegends.Lists.DenyWords.find(_word) == null)
		::NTLegends.Lists.DenyWords.push(_word);
	::NTLegends.Linker.clearCaches();
	return true;
};

// Another form of a thing's name: _text links to the perk or skill script _scriptFilename ("dazed_effect", "perk_nimble",
// "iron_jaw_trait"), or to a stat with "CharacterStats+<stat>" ("CharacterStats+Bravery"). A second alias for the same
// form replaces the first. Returns false, with an error in the log, for arguments that aren't text or (once the table
// is built) a script that doesn't exist; called before that, a wrong filename just gets no link
// (::NTLegends.Table.getStaleListEntries() lists it once the table is built).
::NTLegends.alias <- function( _text, _scriptFilename )
{
	if (typeof _text != "string" || typeof _scriptFilename != "string" || ::NTLegends.Table.firstWord(_text) == "" || _text[0] == '\'')
	{
		::logError(::NTLegends.LogPrefix + "alias(): needs a form starting with a letter or digit and a script filename");
		return false;
	}
	::NTLegends.Lists.Aliases[_text] <- _scriptFilename;
	local added = true;
	if (::NTLegends.Table.IsBuilt)
	{
		added = ::NTLegends.safeCall("alias()", @() ::NTLegends.Table.addAlias(_text, _scriptFilename), false);
		if (!added)
			::logError(::NTLegends.LogPrefix + "alias(" + _text + "): no skill or perk script " + _scriptFilename);
	}
	::NTLegends.Linker.clearCaches();
	return added;
};
