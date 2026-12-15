// Perk groups: Legends builds every perk tree from perk groups (::Const.Perks.MaceTree, .AgileTree, ...: ID, Name,
// Icon, Descriptions, Tree = rows of perks by tier; mod_legends/config/z_perks_tree_*.nut). Players meet them in two
// places, which this links to a PerkGroup tooltip listing the group's perks by tier, each a perk link:
// - a background's tooltip (the hire screen and the town and camp screens with a background icon; the UI element
//   "character-backgrounds.generic"): "Has an aptitude for maces and swords. Likes wearing heavy armor. Is skilled in
//   faith. Is agile." The words are the groups' Descriptions, picked at random (getPerkTreeGroupDescription). The
//   linker's tooltip hook (linker/hooks.nut) links them on the tooltip's way to the UI, from the very groups the
//   background names (getDescribedPerkTrees), so "axes" links the Axe group in the weapons sentence and the Woodsman
//   group in the skills sentence. Only that tooltip is changed: the background's own functions return Legends' text as
//   they always did.
// - the footer of a perk's tooltip: "From the Flail or Mace perk groups" (afterHooks/perk_tooltips.nut). The matcher
//   (linker/matcher.nut) links the group names there.

::NTLegends.PerkGroups <- {
	// Every perk group: a table in ::Const.Perks with an ID, a Name and a Tree
	function getAll()
	{
		local ret = [];
		foreach (key, group in ::Const.Perks)
		{
			if (typeof group == "table" && "ID" in group && "Name" in group && "Tree" in group && typeof group.Tree == "array"
				&& typeof group.Name == "string" && group.Name != "")
				ret.push(group);
		}
		return ret;
	}

	function get( _id )
	{
		if (typeof _id != "string" || !(_id in ::Const.Perks))
			return null;
		local group = ::Const.Perks[_id];
		return typeof group == "table" && "Tree" in group && "Name" in group ? group : null;
	}

	// The perk script filename of a perk in a group's tree (the tree holds perk def hashes), or null
	function getPerkKey( _hash )
	{
		if (!(_hash in ::Const.Perks.PerkDefObjects))
			return null;
		return split(::Const.Perks.PerkDefObjects[_hash].Script, "/").top();
	}

	// Does the group's tree hold the perk with this script filename?
	function hasPerk( _group, _perkKey )
	{
		foreach (row in _group.Tree)
			foreach (hash in row)
				if (this.getPerkKey(hash) == _perkKey)
					return true;
		return false;
	}

	// The PerkGroup+<group ID> tooltip: the group's perks by tier, each a perk link
	function getTooltip( _data )
	{
		local id = ::MSU.System.Tooltips.parseExtraDataForNestedTooltip(_data.ExtraData).filename;
		local group = this.get(id);
		if (group == null)
		{
			::logError(::NTLegends.LogPrefix + "no perk group " + id);
			return null;
		}
		::NTLegends.Linker.syncConfig();   // (this runs before the linker's own pass over the tooltip)
		local ret = [{ id = 1, type = "title", text = group.Name + " perk group" }];
		foreach (tier, row in group.Tree)
		{
			local names = [];
			foreach (hash in row)
			{
				local key = this.getPerkKey(hash);
				if (key == null)
					continue;
				local name = ::Const.Perks.PerkDefObjects[hash].Name;
				local link = ::NTLegends.Linker.Config.Kinds.perk ? ::NTLegends.Linker.makeLink(name, "Perk+" + key) : null;
				names.push(link != null ? link : name);
			}
			if (names.len() != 0)
				ret.push({ id = 10 + tier, type = "text", icon = "ui/icons/special.png", text = "Tier " + (tier + 1) + ": " + names.reduce(@(a, b) a + ", " + b) });
		}
		if (ret.len() == 1)
			ret.push({ id = 2, type = "description", text = "No perks in this group." });
		return ret;
	}

	// Is _word at _at of _text a whole word (not part of "handaxes")?
	function isWholeWord( _text, _at, _len )
	{
		local T = ::NTLegends.Table;
		return (_at == 0 || !T.isWordChar(_text[_at - 1])) && (_at + _len >= _text.len() || !T.isWordChar(_text[_at + _len]));
	}

	// Link the group descriptions in a background tooltip's perk group sentences. _trees: the background's
	// getDescribedPerkTrees() (Weapon, Defense, Class, Traits: arrays of groups), in the order Legends writes them.
	function linkBackground( _tooltip, _trees )
	{
		if (typeof _tooltip != "array" || typeof _trees != "table")
			return;
		::NTLegends.Linker.syncConfig();
		if (!::NTLegends.Linker.Config.Kinds.group)
			return;
		foreach (entry in _tooltip)
		{
			if (typeof entry != "table" || !("text" in entry) || typeof entry.text != "string" || !("id" in entry) || entry.id != 3)
				continue;
			local text = entry.text, pos = 0;
			foreach (category in ["Weapon", "Defense", "Class", "Traits"])
			{
				if (!(category in _trees) || typeof _trees[category] != "array")
					continue;
				foreach (group in _trees[category])
				{
					if (typeof group != "table" || !("Descriptions" in group) || !("ID" in group))
						continue;
					// The description Legends picked for this group: the first one found from here on (the longest, if two
					// start there); without surrounding spaces (Legends' Martyr group has "strictly penatant ")
					local best = null, bestAt = null;
					foreach (raw in group.Descriptions)
					{
						if (typeof raw != "string")
							continue;
						local d = ::strip(raw);
						if (d == "")
							continue;
						local at = text.find(d, pos);
						while (at != null && !this.isWholeWord(text, at, d.len()))
							at = text.find(d, at + 1);
						if (at != null && (bestAt == null || at < bestAt || (at == bestAt && d.len() > best.len())))
						{
							best = d;
							bestAt = at;
						}
					}
					if (best == null)
						continue;
					local link = ::NTLegends.Linker.makeLink(best, "PerkGroup+" + group.ID);
					if (link == null)
						continue;
					text = text.slice(0, bestAt) + link + text.slice(bestAt + best.len());
					pos = bestAt + link.len();
				}
			}
			entry.text = text;
		}
	}
};

::NTLegends.Mod.Tooltips.setTooltips({
	PerkGroup = ::MSU.Class.CustomTooltip(@(_data) ::NTLegends.safeCall("a perk group's tooltip", @() ::NTLegends.PerkGroups.getTooltip(_data)))
});
