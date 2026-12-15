// A1: perk links (Nested Tooltips' Perk+<perk script filename>, and its perk-icon image links).
//
// Nested Tooltips builds a perk link's tooltip with ::TooltipEvents.general_queryUIPerkTooltipData(dummyID, perkID),
// where the dummy is a hidden brother it keeps for tooltips (::MSU.getDummyPlayer()). Legends replaces that function
// (mod_legends/hooks/ui/screens/tooltip/tooltip_events.nut): it looks the perk up in the brother's own perk tree with
// getBackground().getPerk(id), which is null for a perk outside the tree, and reads perk.Tooltip before its null
// check. The dummy has one random Legends tree, so most perk links throw.
//
// The replacement:
// - When the link is about a brother who has the perk in his tree, it asks Legends' own function with him: Legends'
//   full perk tooltip, with his numbers. The brother is the one named in the link (extra data "entityId:<id>", as
//   Nested Tooltips' Skill+ and Item+ links take it; "entityId:default" = the root tooltip's), else the brother whose
//   tooltip holds the link (Nested Tooltips passes the root tooltip's entityId on).
// - Otherwise it shows the perk's name and description from Legends' perk def (::Const.Perks.findById), which is
//   what Legends' function shows first. Not the lines Legends adds from getDynamicTooltip(brother): those are about
//   one brother. This needs no dummy, so it also works in the main menu.
// - If this can't work at all (Nested Tooltips' perk table moved, say), it falls back to Nested Tooltips' own.
// Legends' templates in the text (colors) are filled in by templates.nut, on the way out of the tooltip.

::NTLegends.Perks <- {
	// Nested Tooltips' own Perk tooltip, kept as the last resort
	NTPerkTooltip = null,
	// Warnings already logged, so a hover doesn't log the same one again
	Warned = {},

	function warnOnce( _key, _message )
	{
		if (_key in this.Warned)
			return;
		this.Warned[_key] <- true;
		::logWarning(::NTLegends.LogPrefix + _message);
	}

	// The perk ID for a perk script filename, as Nested Tooltips registered it from ::Const.Perks.LookupMap
	function getID( _filename )
	{
		if (!("PerkIDByFilename" in ::MSU.NestedTooltips))
			throw "Nested Tooltips' PerkIDByFilename is gone";
		local map = ::MSU.NestedTooltips.PerkIDByFilename;
		return _filename in map ? map[_filename] : null;
	}

	// The brother the link is about: the link's own entityId, else the root tooltip's
	function getEntityID( _data, _extra )
	{
		if ("entityId" in _extra)
		{
			if (_extra.entityId != "default")
				return _extra.entityId;
		}
		return "entityId" in _data ? _data.entityId : null;
	}

	// That brother, if he has this perk in his tree
	function getOwner( _entityID, _perkID )
	{
		if (_entityID == null)
			return null;
		try
		{
			local entity = ::Tactical.getEntityByID(_entityID);
			if (entity == null || !::isKindOf(entity, "player"))
				return null;
			local background = entity.getBackground();
			return background != null && background.getPerk(_perkID) != null ? entity : null;
		}
		catch (e)
		{
			this.warnOnce("tree " + _perkID, "couldn't check a brother's tree for perk " + _perkID + " (" + e + "): showing the plain tooltip");
			return null;
		}
	}

	// Legends' perk tooltip for a brother who has the perk in his tree; null if it fails
	function getOwnersTooltip( _owner, _perkID )
	{
		try
		{
			return ::TooltipEvents.general_queryUIPerkTooltipData(_owner.getID(), _perkID);
		}
		catch (e)
		{
			this.warnOnce("legends " + _perkID, "Legends' tooltip for perk " + _perkID + " failed (" + e + "): showing the plain one");
			return null;
		}
	}

	// The perk's name and description, as Legends' perk tooltip begins
	function getPlainTooltip( _perkID )
	{
		local def = ::Const.Perks.findById(_perkID);
		if (def == null)
		{
			::logError(::NTLegends.LogPrefix + "no perk def for " + _perkID);
			return null;
		}
		return [
			{ id = 1, type = "title", text = def.Name },
			{ id = 2, type = "description", text = def.Tooltip }
		];
	}

	function getTooltip( _data )
	{
		local extra = ::MSU.System.Tooltips.parseExtraDataForNestedTooltip(_data.ExtraData);
		local filename = extra.filename;
		local perkID = filename == null ? null : this.getID(filename);
		if (perkID == null)
		{
			::logError(::NTLegends.LogPrefix + "no perk for the perk link \"" + filename + "\"");
			return null;
		}

		local owner = this.getOwner(this.getEntityID(_data, extra), perkID);
		local ret = owner != null ? this.getOwnersTooltip(owner, perkID) : null;
		if (typeof ret != "array" || ret.len() == 0)
			ret = this.getPlainTooltip(perkID);
		if (ret == null)
			return null;
		// Nested Tooltips lays the tooltip out by the first entry's contentType: like the perk tree's
		ret.insert(0, { contentType = "ui-perk" });
		return ret;
	}

	function getUIData( _data )
	{
		try
		{
			return this.getTooltip(_data);
		}
		catch (e)
		{
			::logError(::NTLegends.LogPrefix + "error in a perk link's tooltip: " + e);
		}
		if (this.NTPerkTooltip == null)
			return null;
		return ::NTLegends.safeCall("Nested Tooltips' own perk tooltip", @() ::NTLegends.Perks.NTPerkTooltip.getUIData(_data));
	}
};

// Replace Nested Tooltips' Perk tooltip in MSU's table, which its perk links and perk-icon image links point at.
::NTLegends.safeCall("keeping Nested Tooltips' perk tooltip", function() {
	local table = ::MSU.System.Tooltips.Mods[::MSU.ID];
	if ("Perk" in table)
		::NTLegends.Perks.NTPerkTooltip = table.Perk;
});
::MSU.Mod.Tooltips.setTooltips({
	Perk = ::MSU.Class.CustomTooltip(@(_data) ::NTLegends.Perks.getUIData(_data))
});
