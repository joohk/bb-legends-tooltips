// Where the linker runs: every tooltip the UI asks for passes through one class, the tooltip module
// (scripts/ui/screens/tooltip/modules/tooltip). Its onQuery*TooltipData functions are vanilla's 10 kinds, Legends'
// onQueryUIProfessionTooltipData and MSU's onQueryMSUTooltipData (every Nested Tooltips nested tooltip). Each one
// found there is wrapped, so a kind Legends adds later is covered too. The text arrives with Legends' templates filled
// in (Legends' patchTooltip; templates.nut for MSU's path, whose hook sits inside this one).

::NTLegends.LinkerHooks <- {
	// The tooltip's own thing, as {target: true}; null for a tooltip not to link (another mod's MSU tooltip)
	function getSelf( _query, _args )
	{
		local self = {};
		local data = _args.len() != 0 ? _args[0] : null;
		switch (_query)
		{
			case "onQuerySkillTooltipData":
			case "onQueryStatusEffectTooltipData":
			case "onQueryUIPerkTooltipData":
				if (typeof data == "array" && data.len() > 1 && data[1] in ::NTLegends.Table.TargetsByID)
					foreach (t in ::NTLegends.Table.TargetsByID[data[1]])
						self[t] <- true;
				break;
			case "onQueryUIElementTooltipData":
				// A stat's own tooltip ("character-stats.Fatigue") doesn't link its own name
				if (typeof data == "array" && data.len() > 1 && typeof data[1] == "string" && data[1].find("character-stats.") == 0)
					self["CharacterStats+" + data[1].slice(16)] <- true;
				// Legends' obituary shows a skill's or perk's tooltip by its script path ("scripts/skills/perks/perk_x")
				if (typeof data == "array" && data.len() > 1 && typeof data[1] == "string" && data[1].find("scripts/skills/") == 0)
				{
					local file = split(data[1], "/").top();
					self[(data[1].find("scripts/skills/perks/") == 0 ? "Perk+" : "Skill+") + file] <- true;
				}
				break;
			case "onQueryMSUTooltipData":
				if (!::NTLegends.isObjectTooltip(data))
					return null;
				local id = split(data.elementId, ",")[0];
				self[id] <- true;
				break;
		}
		return self;
	}

	// _granted: the skills the item said it grants while the tooltip was built (item_skills.nut), for an item's tooltip
	function onQuery( _query, _args, _ret, _granted = null )
	{
		if (!::NTLegends.Table.IsBuilt || typeof _ret != "array")
			return _ret;
		// Only while a campaign is loaded: a skill link's tooltip needs Nested Tooltips' dummy brother, which doesn't exist
		// in the main menu (after quitting a campaign the table is still built)
		if (!("State" in ::World) || ::World.State == null)
			return _ret;
		local self = this.getSelf(_query, _args);
		if (self == null)
			return _ret;
		// A background's tooltip: its perk group sentences first (perk_groups.nut), from the groups its background names
		local data = _args.len() != 0 ? _args[0] : null;
		if (_query == "onQueryUIElementTooltipData" && typeof data == "array" && data.len() > 1 && data[1] == "character-backgrounds.generic"
			&& "PerkGroups" in ::NTLegends)
		{
			::NTLegends.safeCall("linking a background's perk groups", function() {
				local entity = data[0] == null ? null : ::Tactical.getEntityByID(data[0]);
				if (entity != null && "getBackground" in entity && entity.getBackground() != null)
					::NTLegends.PerkGroups.linkBackground(_ret, entity.getBackground().getDescribedPerkTrees());
			});
		}
		local item = _granted == null ? null
			: ::NTLegends.safeCall("reading an item's skills", @() ::NTLegends.ItemSkills.getItem(_args, _granted));
		return ::NTLegends.Linker.linkTooltip(_ret, self, item);
	}
};

::NTLegends.MH.hook("scripts/ui/screens/tooltip/modules/tooltip", function(q) {
	local names = [];
	foreach (name, value in q)
	{
		if (typeof name == "string" && name.find("onQuery") == 0 && name.len() > 18 && name.slice(-11) == "TooltipData")
			names.push(name);
	}
	// A function per query, so each wrapper knows its own query's name. The wrapper takes the same parameters as the
	// original (the UI calls onQueryTileTooltipData with a null argument it doesn't declare: passing that on would throw).
	local function link( _query, _args, _ret, _granted = null )
	{
		try
		{
			return ::NTLegends.LinkerHooks.onQuery(_query, _args, _ret, _granted);
		}
		catch (e)
		{
			::logError(::NTLegends.LogPrefix + "error linking a tooltip (" + _query + "): " + e);
			return _ret;
		}
	}
	local function wrap( _query )
	{
		return function( __original ) {
			local infos = __original.getinfos();
			local count = infos.parameters.len() - 1;   // without "this"
			if (count == 0)
				return function() { return link(_query, [], __original()); };
			if (count == 1 && _query == "onQueryUIItemTooltipData")
				return function( _data ) {
					// The item says which skills it grants while its tooltip is built (item_skills.nut)
					local granted = [], ret, error = null;
					::NTLegends.ItemSkills.Granted = granted;
					try { ret = __original(_data); }
					catch (e) { error = e; }
					::NTLegends.ItemSkills.Granted = null;
					if (error != null)
						throw error;
					return link(_query, [_data], ret, granted);
				};
			if (count == 1 && infos.parameters[1] != "...")
				return function( _data ) { return link(_query, [_data], __original(_data)); };
			if (count == 2 && infos.parameters[2] != "...")
				return function( _a, _b ) { return link(_query, [_a, _b], __original(_a, _b)); };
			::logWarning(::NTLegends.LogPrefix + "not linking " + _query + ": unexpected parameters");
			return __original;
		};
	}
	foreach (name in names)
		q[name] = wrap(name);
	::logInfo(::NTLegends.LogPrefix + "linking " + names.len() + " tooltip queries");
});

// The table is built at the first world init: see the preload file (queued functions must be queued there, at load).
