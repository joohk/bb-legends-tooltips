// The linker's table of names, built from Legends' own data once per session (at the first campaign start or load),
// so a new Legends release with new perks, skills or effects is linked with no update to this mod.
//
// - Perks: ::Const.Perks.LookupMap (name and script from each def).
// - Active skills, effects, traits and injuries: the scripts Nested Tooltips registered (::MSU.NestedTooltips.SkillObjectsByFilename,
//   whose keys are what a Skill+ link names). Each is created once and its m.Name read: 34 Legends defs carry another
//   name than the object shows. Only scripts a Legends def points at, vanilla's, and Lists.ExtraScripts are created:
//   Legends' broken orphan scripts (no def points at them) throw in create(), which logs a script error.
// - Stats from Lists.Stats, aliases from Lists.Aliases, other mods' keywords from Lists.Custom (api.nut).
//
// An entry: { Text, Kind ("perk", "active", "effect", "trait", "injury", "stat", "custom"), Target (the link's tooltip
// ID), Key (script filename), ID (the perk's or skill's ID), Single (a one-word name), Alias, ColoredOnly, Icon,
// LinkMod (the mod whose tooltip the link opens; null: MSU's, through this mod) }.

::NTLegends.Table <- {
	IsBuilt = false,
	Entries = [],          // every entry
	ByFirstWord = {},      // first word of the text -> entries, longest text first
	TargetsByID = {},      // perk or skill ID -> [targets] (variants share IDs)
	ByIcon = {},           // skill icon -> [entries], for the skill lines of item tooltips
	ByTarget = {},         // target -> entry (the exact-name one)
	GroupsByFirstWord = {},  // perk groups, by the first word of their name, for the perk group footer (perk_groups.nut)
	KeyByPath = {},        // skill script path -> its key (a Skill+ link's name), every script Nested Tooltips registered
	AllByTarget = {},      // the same, ambiguous names included: what aliases may point at ("Reload Bolt" -> reload_bolt)
	Stats = { Built = 0, Created = 0, Failed = [], Skipped = 0, Millis = 0 },

	// The first word of a name or of text at a position, as the matcher reads words. Letters outside ASCII (UTF-8 bytes,
	// e.g. the "ä" of "Meistersänger") count as letters; UTF-8 punctuation (U+2000-U+207F: "•", "—", "…") doesn't.
	function isWordChar( _c )
	{
		return (_c >= 'a' && _c <= 'z') || (_c >= 'A' && _c <= 'Z') || (_c >= '0' && _c <= '9') || _c == '\'' || _c < 0 || _c > 127;
	}

	// The length of a UTF-8 general punctuation character at _i (3 bytes, E2 80 xx / E2 81 xx), or 0
	function punctuationAt( _text, _i )
	{
		if (_i + 2 >= _text.len() || (_text[_i] & 0xFF) != 0xE2)
			return 0;
		local b = _text[_i + 1] & 0xFF;
		return b == 0x80 || b == 0x81 ? 3 : 0;
	}

	function firstWord( _text, _start = 0 )
	{
		local i = _start;
		while (i < _text.len() && this.isWordChar(_text[i]) && this.punctuationAt(_text, i) == 0)
			i++;
		return _text.slice(_start, i);
	}

	// One word, maybe with closing punctuation ("Incoming!", "Flux!")
	function isSingle( _text )
	{
		local word = this.firstWord(_text);
		if (word == _text)
			return true;
		local rest = _text.slice(word.len());
		foreach (i, c in rest)
			if (c != '!' && c != '?' && c != '.')
				return false;
		return word.len() != 0;
	}

	function hasEnemyPrefix( _key )
	{
		foreach (p in ::NTLegends.Lists.EnemyPrefixes)
			if (_key.find(p) == 0)
				return true;
		return false;
	}

	// Of two same-kind scripts with the same name, the one a link should open
	function isBetter( _a, _b )
	{
		local preferred = _a.Text in ::NTLegends.Lists.Prefer ? ::NTLegends.Lists.Prefer[_a.Text] : null;
		if (preferred != null)
			return _a.Key == preferred;
		local ea = this.hasEnemyPrefix(_a.Key), eb = this.hasEnemyPrefix(_b.Key);
		if (ea != eb)
			return !ea;
		// Legends' own version over vanilla's (legend_miasma_skill is what the Miasma perk grants, debilitate is shelved)
		local la = _a.Key.find("legend_") == 0, lb = _b.Key.find("legend_") == 0;
		if (la != lb)
			return la;
		return _a.Key.len() < _b.Key.len() || (_a.Key.len() == _b.Key.len() && _a.Key < _b.Key);
	}

	function clear()
	{
		this.IsBuilt = false;
		this.Entries = [];
		this.ByFirstWord = {};
		this.TargetsByID = {};
		this.ByIcon = {};
		this.ByTarget = {};
		this.GroupsByFirstWord = {};
		this.KeyByPath = {};
		this.AllByTarget = {};
		this.Stats = { Built = 0, Created = 0, Failed = [], Skipped = 0, Millis = 0 };
	}

	function addEntry( _entry )
	{
		this.Entries.push(_entry);
		local word = this.firstWord(_entry.Text);
		if (word == "")
			return;
		if (!(word in this.ByFirstWord))
			this.ByFirstWord[word] <- [];
		this.ByFirstWord[word].push(_entry);
	}

	function noteID( _id, _target )
	{
		if (_id == null || _id == "")
			return;
		if (!(_id in this.TargetsByID))
			this.TargetsByID[_id] <- [];
		if (this.TargetsByID[_id].find(_target) == null)
			this.TargetsByID[_id].push(_target);
	}

	// Script paths a Legends def points at (effects, actives, traits)
	function getCoveredScripts()
	{
		local covered = {};
		foreach (name in ["Effects.EffectDefObjects", "Actives.ActiveDefObjects", "Traits.TraitDefObjects"])
		{
			try
			{
				local parts = split(name, ".");
				foreach (hash, def in ::Legends[parts[0]][parts[1]])
					covered[def.Script] <- true;
			}
			catch (e)
			{
				::logWarning(::NTLegends.LogPrefix + "Legends' " + name + " isn't there (" + e + "): its scripts aren't linked");
			}
		}
		return covered;
	}

	// The kind of a skill script by its folder, or null for folders the linker doesn't use
	function getKind( _path )
	{
		if (_path.find("scripts/skills/actives/") == 0)
			return "active";
		if (_path.find("scripts/skills/effects/") == 0 || _path.find("scripts/skills/terrain/") == 0)
			return "effect";   // terrain: Hidden, Swamp
		if (_path.find("scripts/skills/traits/") == 0)
			return "trait";
		if (_path.find("scripts/skills/injury/") == 0 || _path.find("scripts/skills/injury_permanent/") == 0)
			return "injury";
		return null;
	}

	function build()
	{
		this.clear();
		local start = ::Time.getExactTime();
		// The best entry per (kind, name)
		local best = {};
		local self = this;
		local function offer( _entry )
		{
			local k = _entry.Kind + "\t" + _entry.Text;
			if (!(k in best) || self.isBetter(_entry, best[k]))
				best[k] <- _entry;
		}

		foreach (id, def in ::Const.Perks.LookupMap)
		{
			if (!("Script" in def) || !("Name" in def) || typeof def.Name != "string" || def.Name == "")
				continue;
			local key = split(def.Script, "/").top();
			offer({ Text = def.Name, Kind = "perk", Target = "Perk+" + key, Key = key, ID = def.ID, Single = false, Alias = false, ColoredOnly = false, Icon = null, LinkMod = null });
			this.noteID(def.ID, "Perk+" + key);
		}

		local covered = this.getCoveredScripts();
		foreach (key, value in ::MSU.NestedTooltips.SkillObjectsByFilename)
		{
			local path = typeof value == "string" ? value : ::IO.scriptFilenameByHash(value.ClassNameHash);
			this.KeyByPath[path] <- key;
			local kind = this.getKind(path);
			if (kind == null)
				continue;
			local filename = split(path, "/").top();
			if (filename.find("legend_") == 0 && !(path in covered) && ::NTLegends.Lists.ExtraScripts.find(filename) == null)
			{
				this.Stats.Skipped++;
				continue;
			}
			local obj;
			try
			{
				obj = typeof value == "string" ? ::new(path) : value;
				this.Stats.Created++;
			}
			catch (e)
			{
				this.Stats.Failed.push(filename + ": " + e);
				continue;
			}
			local name = obj.m.Name;
			if (typeof name != "string" || name == "")
				continue;
			local target = "Skill+" + key;
			offer({ Text = name, Kind = kind, Target = target, Key = key, ID = obj.m.ID, Single = false, Alias = false, ColoredOnly = false, Icon = obj.m.Icon, LinkMod = null });
			this.noteID(obj.m.ID, target);
		}

		foreach (k, entry in best)
		{
			entry.Single = this.isSingle(entry.Text);
			this.AllByTarget[entry.Target] <- entry;
			if (::NTLegends.Lists.Ambiguous.find(entry.Text) != null)
				continue;
			this.addEntry(entry);
			this.ByTarget[entry.Target] <- entry;
			if (entry.Icon != null && entry.Icon != "")
			{
				if (!(entry.Icon in this.ByIcon))
					this.ByIcon[entry.Icon] <- [];
				this.ByIcon[entry.Icon].push(entry);
			}
		}

		// Aliases: an extra name for an entry's target
		foreach (form, target in ::NTLegends.Lists.Aliases)
			this.addAlias(form, target);

		// Stats: their names as Legends' text writes them
		foreach (text, stat in ::NTLegends.Lists.Stats)
		{
			local entry = { Text = text, Kind = "stat", Target = "CharacterStats+" + stat, Key = stat, ID = null,
				Single = this.isSingle(text), Alias = false, ColoredOnly = false, Icon = null, LinkMod = null };
			this.addEntry(entry);
			if (!(entry.Target in this.ByTarget))
				this.ByTarget[entry.Target] <- entry;
		}

		// Other mods' keywords (api.nut)
		foreach (k in ::NTLegends.Lists.Custom)
			this.addCustom(k);

		// Perk group names, matched only in Legends' perk group footer ("From the Flail or Mace perk groups")
		if ("PerkGroups" in ::NTLegends)
		{
			foreach (group in ::NTLegends.PerkGroups.getAll())
			{
				local word = this.firstWord(group.Name);
				if (word == "")
					continue;
				if (!(word in this.GroupsByFirstWord))
					this.GroupsByFirstWord[word] <- [];
				this.GroupsByFirstWord[word].push({ Text = group.Name, Group = group, Target = "PerkGroup+" + group.ID });
			}
			foreach (word, list in this.GroupsByFirstWord)
				list.sort(@(a, b) b.Text.len() <=> a.Text.len());
		}

		// Longest text first, so "Shield Bash" wins over "Shield"
		foreach (word, list in this.ByFirstWord)
			list.sort(@(a, b) b.Text.len() <=> a.Text.len());

		this.Stats.Built = this.Entries.len();
		this.Stats.Millis = ((::Time.getExactTime() - start) * 1000).tointeger();
		this.IsBuilt = true;
		::logInfo(::NTLegends.LogPrefix + "linker table: " + this.Entries.len() + " names (" + this.Stats.Created + " scripts read, "
			+ this.Stats.Skipped + " skipped, " + this.Stats.Failed.len() + " failed) in " + this.Stats.Millis + " ms");
		foreach (f in this.Stats.Failed)
			::logWarning(::NTLegends.LogPrefix + "couldn't create " + f);
	}

	// An alias: another form of the name of target's thing (a script filename, or "CharacterStats+<stat>"); false when
	// there's no such script (the self-check reports it) or the arguments aren't text
	function addAlias( _form, _target )
	{
		if (typeof _form != "string" || typeof _target != "string" || this.firstWord(_form) == "")
			return false;
		local entry = null;
		if (_target.find("CharacterStats+") == 0)
		{
			entry = { Text = _form, Kind = "stat", Target = _target, Key = _target, ID = null, Icon = null, LinkMod = null };
		}
		else if (("Skill+" + _target) in this.AllByTarget)
		{
			entry = this.AllByTarget["Skill+" + _target];
		}
		else if (("Perk+" + _target) in this.AllByTarget)
		{
			entry = this.AllByTarget["Perk+" + _target];
		}
		if (entry == null)
			return false;
		// A new alias for the same form replaces the old one (API alias() after the build)
		local word = this.firstWord(_form);
		if (word in this.ByFirstWord)
			this.ByFirstWord[word] = this.ByFirstWord[word].filter(@(_i, _e) !(_e.Alias && _e.Text == _form));
		this.Entries = this.Entries.filter(@(_i, _e) !(_e.Alias && _e.Text == _form));
		this.addEntry({ Text = _form, Kind = entry.Kind, Target = entry.Target, Key = entry.Key, ID = entry.ID,
			Single = this.isSingle(_form), Alias = true, ColoredOnly = ::NTLegends.Lists.ColoredOnly.find(_form) != null, Icon = null, LinkMod = entry.LinkMod });
		this.ByFirstWord[word].sort(@(a, b) b.Text.len() <=> a.Text.len());
		return true;
	}

	// Another mod's keyword: _keyword = { Text, ModID, TooltipID }. Call build() first, or it's added by build().
	function addCustom( _keyword )
	{
		foreach (e in this.Entries)
			if (e.Text == _keyword.Text && e.Kind != "custom")
			{
				::logWarning(::NTLegends.LogPrefix + "keyword \"" + _keyword.Text + "\" (" + _keyword.ModID + ") is also a Legends name, which wins");
				break;
			}
		local entry = { Text = _keyword.Text, Kind = "custom", Target = _keyword.ModID + ":" + _keyword.TooltipID,
			Key = _keyword.TooltipID, ID = null, Single = this.isSingle(_keyword.Text), Alias = false, ColoredOnly = false,
			Icon = null, LinkMod = _keyword.ModID };
		this.addEntry(entry);
		local word = this.firstWord(entry.Text);
		if (word in this.ByFirstWord)
			this.ByFirstWord[word].sort(@(a, b) b.Text.len() <=> a.Text.len());
		return entry;
	}

	// What the hand-kept lists name that this Legends no longer has (checked after each Legends update)
	function getStaleListEntries()
	{
		local stale = [];
		foreach (form, target in ::NTLegends.Lists.Aliases)
			if (typeof target != "string" || (target.find("CharacterStats+") != 0 && !(("Skill+" + target) in this.AllByTarget) && !(("Perk+" + target) in this.AllByTarget)))
				stale.push("alias " + form + " -> " + target);
		foreach (name, key in ::NTLegends.Lists.Prefer)
			if (!(("Skill+" + key) in this.AllByTarget))
				stale.push("prefer " + name + " -> " + key);
		local items = {};
		foreach (value in ::MSU.NestedTooltips.ItemObjectsByFilename)
			items[typeof value == "string" ? value : ::IO.scriptFilenameByHash(value.ClassNameHash)] <- true;
		foreach (list in [::NTLegends.Lists.TypicalItems, ::NTLegends.Lists.HeldItems])
			foreach (key, item in list)
				if (!(("scripts/skills/actives/" + key) in this.KeyByPath) || !(("scripts/items/" + item) in items))
					stale.push("item " + key + " -> " + item);
		return stale;
	}
};
