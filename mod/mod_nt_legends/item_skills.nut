// Skill links that know their item.
//
// Legends' weapons, shields and thrown items list the skills they grant, and change some of them: a Militia Glaive's
// Cleave costs 6 AP and reaches 2 tiles, an axe's costs 4 AP. A plain Skill+ link opens the skill with no item, so it
// shows the generic version, and for most weapon skills nothing but the short fallback: Legends asks the skill's item
// about its mastery (::Legends.Weapons.isCharacterWeaponSpecialized), and there is none ("the index 'isWeaponType' does
// not exist").
//
// - In an item's own tooltip, the links to the skills it grants name the item (",itemId:<id>", Nested Tooltips' own
//   extra data): Nested Tooltips puts the item on its hidden dummy brother and shows the item's own skill.
//   getGrantedSkills() (Legends) says which skills those are, by script, whatever the item calls them or draws them as.
// - Nested Tooltips copies an item that is worn or in a bag, but puts one from the stash, a shop or the ground on the
//   dummy itself. Equipping writes to an item (who used it last, which decides arena loot; a net's owner; an unnamed
//   famed item's name). And its copy goes through a save, which leaves things out: a famed shield's rolled damage,
//   whether a crossbow is loaded. So here it always gets this file's own, exact copy.
// - A link in any other text has no item: the skill borrows a typical one, through Nested Tooltips' own field for that
//   (MSU_NestedTooltipItemScript), which also leaves the damage numbers out. Two skills look at what their user holds
//   instead of asking their item (Lists.HeldItems): for them the dummy brother holds a new one.

::NTLegends.ItemSkills <- {
	// While an item's tooltip is built: the skills it said it grants, as { Icon, Name, Path }; null at other times
	Granted = null,
	// A plain weapon: enough for a skill that only asks its weapon's type, accuracy or damage
	PlainWeapon = "scripts/items/weapons/weapon",

	function noteGranted( _skills )
	{
		if (this.Granted == null || typeof _skills != "array")
			return;
		foreach (skill in _skills)
			this.Granted.push({ Icon = skill.m.Icon, Name = skill.getName(), Path = ::IO.scriptFilenameByHash(skill.ClassNameHash) });
	}

	// What the linker needs to know about an item whose tooltip asked for _args = [[entityId, itemId, itemOwner]]:
	// { Data (the links' extra data), Entries (as the table's, for the lines), Targets }, or null if it grants nothing or
	// can't be found again: a crafting preview comes as [null, <recipe>] or [<recipe>, <slot number>], not an item's ID
	function getItem( _args, _granted )
	{
		local data = _args.len() != 0 ? _args[0] : null;
		if (_granted == null || _granted.len() == 0 || typeof data != "array" || data.len() < 2 || typeof data[0] == "string")
			return null;
		// The ID goes into a link's text: digits only
		local id = data[1] == null ? "" : data[1].tostring();
		if (!::NTLegends.Linker.isDigits(id.len() > 1 && id[0] == '-' ? id.slice(1) : id))
			return null;
		local ret = { Data = ",itemId:" + id + (typeof data[0] == "integer" ? ",entityId:" + data[0] : ""), Entries = [], Targets = {} };
		foreach (g in _granted)
		{
			local kind = ::NTLegends.Table.getKind(g.Path);
			if (kind == null || !(g.Path in ::NTLegends.Table.KeyByPath) || typeof g.Name != "string" || g.Name == "")
				continue;
			local key = ::NTLegends.Table.KeyByPath[g.Path], target = "Skill+" + key;
			ret.Entries.push({ Text = g.Name, Kind = kind, Target = target, Key = key, Icon = g.Icon, LinkMod = null });
			ret.Targets[target] <- true;
		}
		return ret.Entries.len() == 0 ? null : ret;
	}

	// The item to put on the dummy brother for a skill link: a copy of the one it names, a new one for Lists.HeldItems;
	// null = leave it to Nested Tooltips
	function getDummyItem( _events, _data )
	{
		local entityId = "entityId" in _data ? _data.entityId : null, item = null;
		if ("itemId" in _data && _data.itemId != null)
			item = _events.getItemByItemOwner(entityId, _data.itemId, "itemOwner" in _data ? _data.itemOwner : null);
		return ::MSU.isNull(item) ? this.getHeldItem(entityId, _data.filename) : this.copyItem(item);
	}

	function getHeldItem( _entityId, _filename )
	{
		local key = split(_filename, "/").top();
		if (!(key in ::NTLegends.Lists.HeldItems))
			return null;
		// A fighter who has the skill shows his own
		local entity = _entityId == null ? null : ::Tactical.getEntityByID(_entityId);
		local skill = ::MSU.NestedTooltips.getObjFromFilename(_filename, ::MSU.NestedTooltips.SkillObjectsByFilename);
		if (entity != null && entity.getSkills().getSkillByID(skill.getID()) != null)
			return null;
		return ::new("scripts/items/" + ::NTLegends.Lists.HeldItems[key]);
	}

	function copyItem( _item )
	{
		local data = ::MSU.Class.SerializationData();   // as Nested Tooltips does
		_item.onSerialize(data.getSerializationEmulator());
		local copy = ::new(::IO.scriptFilenameByHash(_item.ClassNameHash));
		copy.onDeserialize(data.getDeserializationEmulator());
		// Then every plain value, class by class (each has its own m), for what a save leaves out. Not the slot it's in:
		// the copy is in none, and the game won't equip an item that says it's in one.
		for (local from = _item, to = copy; ; from = from[from.SuperName], to = to[to.SuperName])
		{
			foreach (key, value in from.m)
				if (key != "CurrentSlotType" && ["integer", "float", "bool", "string"].find(typeof value) != null)
					to.m[key] = value;
			if (from.ClassName == "item")
				break;
		}
		return copy;
	}

	// The item a skill borrows when its link names none, or null: from Lists.TypicalItems, else a plain weapon for a
	// weapon's skill
	function getTypicalItem( _skill )
	{
		local key = split(::IO.scriptFilenameByHash(_skill.ClassNameHash), "/").top();
		if (key in ::NTLegends.Lists.TypicalItems)
			return "scripts/items/" + ::NTLegends.Lists.TypicalItems[key];
		return _skill.m.IsWeaponSkill ? this.PlainWeapon : null;   // (inherited: "in" wouldn't see it)
	}

	// Only for the skill objects Nested Tooltips keeps for its links: a real brother's or enemy's skill stays as it is
	function lendItem( _skill )
	{
		if (!::MSU.isNull(_skill.getItem()) || !::MSU.isEqual(_skill.getContainer(), ::MSU.getDummyPlayer().getSkills()))
			return;
		// The skill object is kept from card to card, and building one can add to its values (Sling Stone ignores 25%
		// more of a shield's block each time). A brother's skills are reset at every update: so is this one.
		if (_skill.m.IsBaseValuesSaved)
			_skill.softReset();
		if (_skill.m.MSU_NestedTooltipItemScript == null)
			_skill.m.MSU_NestedTooltipItemScript = this.getTypicalItem(_skill);
	}
};

// Legends' list of an item's skills, as it adds it to the item's tooltip
foreach (path in ["scripts/items/weapons/weapon", "scripts/items/shields/shield"])
{
	::NTLegends.MH.hook(path, function(q) {
		if (!q.contains("getGrantedSkills"))
		{
			::logWarning(::NTLegends.LogPrefix + "Legends' getGrantedSkills is gone: links to an item's skills show their generic version");
			return;
		}
		q.getGrantedSkills = @(__original) function()
		{
			local ret = __original();
			::NTLegends.safeCall("noting an item's skills", @() ::NTLegends.ItemSkills.noteGranted(ret));
			return ret;
		}
	});
}

::NTLegends.MH.hook("scripts/ui/screens/tooltip/tooltip_events", function(q) {
	q.general_querySkillNestedTooltipData = @(__original) function( _data )
	{
		local events = this;
		local item = ::NTLegends.safeCall("getting an item for its skill's tooltip", @() ::NTLegends.ItemSkills.getDummyItem(events, _data));
		if (item == null)
			return __original(_data);
		// Nested Tooltips finds it by its ID, in its own list of items
		local id = item.getInstanceID(), items = ::MSU.NestedTooltips.ItemObjectsByInstanceID;
		local data = clone _data;
		data.itemId <- id;
		data.itemOwner <- null;
		items[id] <- item;
		local ret, error = null;
		try
		{
			ret = __original(data);
		}
		catch (e)
		{
			error = e;
		}
		delete items[id];
		if (error != null)
			throw error;
		return ret;
	}
});

::NTLegends.MH.hook("scripts/skills/skill", function(q) {
	q.__MSU_getNestedTooltipSafe = @(__original) function()
	{
		local skill = this;
		::NTLegends.safeCall("lending a skill an item", @() ::NTLegends.ItemSkills.lendItem(skill));
		return __original();
	}
});
