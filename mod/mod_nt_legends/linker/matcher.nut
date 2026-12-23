// The linker's matcher: finds the names of the table (table.nut) in a tooltip's text and turns each into a Nested
// Tooltips link, leaving the text as Legends wrote it otherwise.
//
// Rules, in order:
// - Text inside a BBCode tag, an existing link or an image is never touched; title lines neither. In Legends' perk group
//   footer ("From the Flail or Mace perk groups") only perk group names are linked (perk_groups.nut).
// - At each word, the longest name that matches there, case-sensitive and ending at a word boundary ("'s" allowed).
// - Which thing a name means: Legends' category color around it (status -> effect, skill -> active, perk -> perk),
//   else the next word ("the Recover skill", "the Nimble perk"), else active, perk, effect, trait, injury, stat, other
//   mods' keywords in that order.
// - Inside one of Legends' category colors, only a name that is the whole colored text ("[color=%skill%]Glaive
//   Strike[/color]" is a skill the table doesn't know, not the skill "Strike").
// - Never the tooltip's own thing (a perk's tooltip that names the skill it grants links the skill).
// - In plain text (no color, no hint word), these one-word names aren't linked: an everyday word (Lists.DenyWords),
//   one at the start of a sentence, one next to another capitalized word mid-sentence (part of a longer name:
//   "Wooden Flail"), any trait or injury (Brave, Quick, Sick); nor are Lists.ColoredOnly aliases.
// - Not the stat a line's stat icon is about (or its family: fatigue and max fatigue): Nested Tooltips links the icon.
// - Each thing is linked once per tooltip (Config.FirstMentionOnly).
// - Skill lines of item tooltips (an entry whose icon is a skill's icon, text starting with its name) link that name: by
//   the skills the item grants (item_skills.nut), else by the icon. Any other skill line gets no link.
// - In an item's tooltip, a link to a skill that item grants names the item, so it opens the item's own version.
// - "•", "—" and the like are neither words nor sentence ends; words inside links and images don't count either.
//   Sentences end at ".", "!", "?" and line breaks (not ":", which Legends puts before references).
// - Quoted names count ("the 'Cocky' trait"). Lists.DenyWords applies to any plain-text name (deny() can add longer ones).

::NTLegends.Linker <- {
	// Set from the mod settings (settings.nut) before each tooltip; these are the defaults
	Config = {
		FirstMentionOnly = true,
		Kinds = { perk = true, active = true, effect = true, trait = true, injury = true, stat = true, custom = true, group = true }
	},
	ConfigSignature = "",
	KindOrder = ["active", "perk", "effect", "trait", "injury", "stat", "custom"],
	HintWords = { perk = "perk", perks = "perk", skill = "active", skills = "active", effect = "effect", status = "effect",
		trait = "trait", traits = "trait", injury = "injury", injuries = "injury" },
	// Kinds whose one-word names are everyday words as a rule (Brave, Quick, Sick): linked only colored or hinted
	PlainShyKinds = { trait = true, injury = true },
	ColorKinds = null,
	LinkCache = {},
	LinkCacheSize = 0,
	TooltipCache = {},
	TooltipCacheSize = 0,
	MaxCache = 400,

	function clearCaches()
	{
		this.ColorKinds = null;
		this.LinkCache = {};
		this.LinkCacheSize = 0;
		this.TooltipCache = {};
		this.TooltipCacheSize = 0;
	}

	// Legends' category colors as they appear in filled-in text, and the templates themselves where unfilled
	function getColorKinds()
	{
		if (this.ColorKinds != null)
			return this.ColorKinds;
		local kinds = { "%status%": "effect", "%effect%": "effect", "%skill%": "active", "%perk%": "perk" };
		foreach (pair in [["Status", "effect"], ["Skill", "active"], ["Perk", "perk"]])
		{
			if (pair[0] in ::Const.UI.Color && typeof ::Const.UI.Color[pair[0]] == "string")
				kinds[::Const.UI.Color[pair[0]].tolower()] <- pair[1];
		}
		this.ColorKinds = kinds;
		return kinds;
	}

	// The Nested Tooltips link for _text, pointing at _target: a tooltip of MSU's table (through this mod), or with
	// _mod, of that mod's own table (made once, then cached)
	function makeLink( _text, _target, _mod = null )
	{
		// Text Nested Tooltips can't parse into a link would show as raw markup
		if (typeof _text != "string" || _text == "" || _text.find("[") != null || _text.find("]") != null || _text.find("|") != null)
			return null;
		local key = _text + "|" + _target + "|" + (_mod == null ? "" : _mod);
		if (key in this.LinkCache)
			return this.LinkCache[key];
		local link = null;
		if (_mod == null)
		{
			link = ::NTLegends.Mod.Tooltips.parseString("[" + _text + "|" + _target + "]");
		}
		else if (this.canLinkTo(_mod, _target))
		{
			link = ::MSU.getMod(_mod).Tooltips.parseString("[" + _text + "|" + _target + "]");
		}
		if (link == null)
			return null;   // not cached: the other mod may register its tooltip later
		if (this.LinkCacheSize >= this.MaxCache * 4)
		{
			this.LinkCache = {};
			this.LinkCacheSize = 0;
		}
		this.LinkCache[key] <- link;
		this.LinkCacheSize++;
		return link;
	}

	// The tooltip ID a link to _entry opens. A skill that the tooltip's own item grants: with the item's data.
	function getLinkID( _entry, _ctx )
	{
		if (_entry.LinkMod != null)
			return _entry.Key;
		local item = "Item" in _ctx ? _ctx.Item : null;
		return item != null && _entry.Target in item.Targets ? _entry.Target + item.Data : _entry.Target;
	}

	// Another mod's tooltip exists (its mod is known to MSU, the ID is in its table); a missing one is logged once
	BadTargets = {},
	function canLinkTo( _mod, _target )
	{
		local ok = false;
		try
		{
			ok = ::MSU.hasMod(_mod) && (!("hasKey" in ::MSU.System.Tooltips) || ::MSU.System.Tooltips.hasKey(_mod, _target));
		}
		catch (e) {}
		if (!ok && !((_mod + "." + _target) in this.BadTargets))
		{
			this.BadTargets[_mod + "." + _target] <- true;
			::logError(::NTLegends.LogPrefix + "keyword link to " + _mod + "." + _target + ": no such MSU tooltip, so it isn't linked");
		}
		return ok;
	}

	// Is _target the stat (or of the stat family) of the line's stat icon?
	function isIconsStat( _ctx, _target )
	{
		if (!("Icon" in _ctx) || _ctx.Icon == null || !(_ctx.Icon in ::NTLegends.Lists.StatIcons))
			return false;
		local stat = ::NTLegends.Lists.StatIcons[_ctx.Icon];
		local family = stat in ::NTLegends.Lists.StatFamilies ? ::NTLegends.Lists.StatFamilies[stat] : [stat];
		foreach (f in family)
			if ("CharacterStats+" + f == _target)
				return true;
		return false;
	}

	function isEnabled( _entry )
	{
		return _entry.Kind in this.Config.Kinds && this.Config.Kinds[_entry.Kind];
	}

	// The entry a mention means: of the kind the color or hint word names (none if that kind is switched off: the
	// Rotation perk switched off doesn't make "[perk color]Rotation" the skill), else by KindOrder
	function pick( _found, _kind )
	{
		if (_kind != null)
			foreach (e in _found)
				if (e.Kind == _kind)
					return this.isEnabled(e) ? e : null;
		foreach (k in this.KindOrder)
			foreach (e in _found)
				if (e.Kind == k && this.isEnabled(e))
					return e;
		return null;
	}

	// The kind named by the word after position _i ("skill", "perk", "effect"), or null
	function getHint( _text, _i )
	{
		local n = _text.len();
		while (_i < n && (_text[_i] == ' ' || _text[_i] == '\'' || _text[_i] == '"'))
			_i++;   // spaces, and a closing quote ("the 'Cocky' trait")
		local word = ::NTLegends.Table.firstWord(_text, _i).tolower();
		return word in this.HintWords ? this.HintWords[word] : null;
	}

	// Does a name end at _end of _text? A following "'s" (possessive) counts as an end.
	function endsWord( _text, _end )
	{
		local n = _text.len();
		if (_end >= n || !::NTLegends.Table.isWordChar(_text[_end]) || ::NTLegends.Table.punctuationAt(_text, _end) != 0)
			return true;
		// A closing quote: an apostrophe not followed by a word character ("the 'Cocky' trait")
		if (_text[_end] == '\'' && (_end + 1 >= n || !::NTLegends.Table.isWordChar(_text[_end + 1])))
			return true;
		return _text[_end] == '\'' && _end + 1 < n && _text[_end + 1] == 's' && (_end + 2 >= n || !::NTLegends.Table.isWordChar(_text[_end + 2]));
	}

	// Is there a capitalized word right after _end (one space between)?
	function capitalizedNext( _text, _end )
	{
		return _end + 1 < _text.len() && _text[_end] == ' ' && _text[_end + 1] >= 'A' && _text[_end + 1] <= 'Z';
	}

	// The link for a name starting at _i, or null. _span is the innermost color span ({ Value, Start, End }) or null;
	// _afterName: a capitalized mid-sentence word ends right before _i, one space between.
	function matchAt( _text, _i, _candidates, _span, _sentence, _ctx, _afterName = false )
	{
		local found = null;
		foreach (e in _candidates)
		{
			if (found != null && e.Text.len() < found[0].Text.len())
				break;   // longest first: shorter names lose to the one found
			local end = _i + e.Text.len();
			if (end > _text.len() || _text.slice(_i, end) != e.Text || !this.endsWord(_text, end))
				continue;
			if (found == null)
				found = [e];
			else
				found.push(e);
		}
		if (found == null)
			return null;

		local length = found[0].Text.len();
		local colorKind = _span != null && _span.Value in this.getColorKinds() ? this.getColorKinds()[_span.Value] : null;
		if (colorKind != null && (_i != _span.Start || _i + length != _span.End))
			return { Link = null, Length = length };   // a category color around more than this name
		local hint = colorKind == null ? this.getHint(_text, _i + length) : null;
		// A name that matched but isn't linked still uses up its text: "Zombie Bite" in the Zombie Bite perk's own
		// tooltip mustn't become "Zombie" + a link to some other "Bite".
		local skip = { Link = null, Length = length };
		local chosen = this.pick(found, colorKind != null ? colorKind : hint);
		if (chosen == null || chosen.Target in _ctx.Self)
			return skip;
		if (colorKind == null && hint == null)
		{
			if (chosen.ColoredOnly)
				return skip;
			if (::NTLegends.Lists.DenyWords.find(chosen.Text) != null)
				return skip;
			if (chosen.Single && (_sentence || _afterName || this.capitalizedNext(_text, _i + length) || chosen.Kind in this.PlainShyKinds))
				return skip;
		}
		else if (colorKind == null && chosen.ColoredOnly)
		{
			return skip;
		}
		if (this.Config.FirstMentionOnly && chosen.Target in _ctx.Linked)
			return skip;
		// Not the stat a line's stat icon is about: Nested Tooltips links the icon already ("-25% Max Fatigue")
		if (chosen.Kind == "stat" && this.isIconsStat(_ctx, chosen.Target))
			return skip;
		local link = this.makeLink(_text.slice(_i, _i + length), this.getLinkID(chosen, _ctx), chosen.LinkMod);
		if (link == null)
			return skip;
		_ctx.Linked[chosen.Target] <- true;
		return { Link = link, Length = length };
	}

	function isDigits( _s )
	{
		if (_s.len() == 0)
			return false;
		foreach (c in _s)
			if (c < '0' || c > '9')
				return false;
		return true;
	}

	// A Nested Tooltips link's opening tag: "<digits>=<digits>" (encoded), or "tooltip=..." / "imgtooltip=..." (raw)
	function isLinkOpen( _tag )
	{
		if (_tag.find("tooltip=") == 0 || _tag.find("imgtooltip=") == 0)
			return true;
		local eq = _tag.find("=");
		return eq != null && this.isDigits(_tag.slice(0, eq)) && this.isDigits(_tag.slice(eq + 1));
	}

	function isLinkClose( _tag )
	{
		return _tag == "/tooltip" || _tag == "/imgtooltip" || (_tag.len() > 1 && _tag[0] == '/' && this.isDigits(_tag.slice(1)));
	}

	// A perk group's name at _i, in the perk group footer: { Link, Length }, or null. Two groups can share a name ("Sling":
	// the weapon group and the class group); the one holding the tooltip's own perk wins.
	function matchGroupAt( _text, _i, _word, _ctx )
	{
		if (!this.Config.Kinds.group || !(_word in ::NTLegends.Table.GroupsByFirstWord))
			return null;
		local found = [];
		foreach (g in ::NTLegends.Table.GroupsByFirstWord[_word])
		{
			if (found.len() != 0 && g.Text.len() < found[0].Text.len())
				break;
			local end = _i + g.Text.len();
			if (end <= _text.len() && _text.slice(_i, end) == g.Text && this.endsWord(_text, end))
				found.push(g);
		}
		// "Sling or Sling" (a perk in both groups): a group linked already gives way to the other; with every mention
		// linked (FirstMentionOnly off), it's linked again when there's no other
		local fresh = found.filter(@(_i, _g) !(_g.Target in _ctx.Linked));
		if (fresh.len() == 0)
		{
			if (this.Config.FirstMentionOnly)
				return null;
			fresh = found;
		}
		local chosen = this.chooseGroup(fresh, _ctx);
		if (chosen == null)
			return null;
		local link = this.makeLink(chosen.Text, chosen.Target);
		if (link == null)
			return null;
		_ctx.Linked[chosen.Target] <- true;
		return { Link = link, Length = chosen.Text.len() };
	}

	// Of groups sharing a name, the one meant: the one holding the tooltip's own perk; without an own perk, none rather
	// than a guess (Legends' enemy-only "Ranger" group holds Pathfinder; the player one holds Big Game Hunter)
	function chooseGroup( _found, _ctx )
	{
		if (_found.len() == 1)
			return _found[0];
		foreach (target, _ in _ctx.Self)
		{
			if (typeof target != "string" || target.find("Perk+") != 0)
				continue;
			local holding = _found.filter(@(_i, _g) ::NTLegends.PerkGroups.hasPerk(_g.Group, target.slice(5)));
			if (holding.len() != 0)
				return holding[0];   // several: a later mention of the name gets the next (the linked one gives way)
		}
		return null;
	}

	// _tag is the text between "[" and "]", which ends at _end of _text; updates the color stack and how deep inside a
	// no-link region we are. Legends' perk group footer ("[color=...]From the Flail or Mace perk groups[/color]",
	// mod_legends/afterHooks/perk_tooltips.nut) names groups, not skills: it's a no-link region.
	function readTag( _tag, _state, _text = "", _end = 0 )
	{
		if (_tag.find("color=") == 0)
		{
			local close = _text.find("[/color]", _end);
			local inner = close == null ? "" : _text.slice(_end + 1, close);
			local footer = inner.find("From the ") == 0 && inner.find("perk group") != null;
			if (footer)
				_state.Footer++;
			// Where the colored text starts and ends, without surrounding spaces
			local start = _end + 1, stop = close == null ? _end + 1 : close;
			while (start < stop && _text[start] == ' ')
				start++;
			while (stop > start && _text[stop - 1] == ' ')
				stop--;
			_state.Colors.push({ Value = _tag.slice(6).tolower(), Skip = footer, Start = start, End = stop });
		}
		else if (_tag == "/color")
		{
			if (_state.Colors.len() != 0 && _state.Colors.pop().Skip && _state.Footer > 0)
				_state.Footer--;
		}
		else if (_tag == "img" || _tag == "leg_img")
		{
			_state.Skip++;
		}
		else if (_tag == "/img" || _tag == "/leg_img")
		{
			if (_state.Skip > 0)
				_state.Skip--;
		}
		else if (this.isLinkOpen(_tag))
		{
			_state.Skip++;   // a Nested Tooltips link: encoded as digits ("[116111...=109111...]text[/116111...]") or raw
		}
		else if (this.isLinkClose(_tag))
		{
			if (_state.Skip > 0)
				_state.Skip--;
		}
	}

	// _text with the names in it linked; _ctx = { Self = {target: true}, Linked = {target: true} }
	function linkText( _text, _ctx )
	{
		local T = ::NTLegends.Table;
		local n = _text.len(), i = 0, last = 0, out = "";
		local state = { Colors = [], Skip = 0, Footer = 0 };
		local sentence = true;
		local capitalEnd = -2;   // where the last capitalized mid-sentence word ended
		while (i < n)
		{
			local c = _text[i];
			if (c == '[')
			{
				local j = _text.find("]", i);
				if (j == null)
					break;
				this.readTag(_text.slice(i + 1, j), state, _text, j);
				i = j + 1;
				continue;
			}
			if (state.Skip != 0)
			{
				i++;   // inside a link or an image: not text the player reads (no names, no sentence ends: "x.png")
				continue;
			}
			local punctuation = T.punctuationAt(_text, i);
			if (punctuation != 0)
			{
				i += punctuation;   // "•" and "—" neither start nor end a sentence, and aren't words
				continue;
			}
			if (!T.isWordChar(c) || c == '\'')
			{
				// (a ":" doesn't start a sentence: "See also: Morale"; an apostrophe before a word is a quote mark)
				if (c == '.' || c == '!' || c == '?' || c == '\n')
					sentence = true;
				i++;
				continue;
			}
			local word = T.firstWord(_text, i);
			if (state.Footer != 0)
			{
				// Legends' perk group footer: only perk group names
				local m = this.matchGroupAt(_text, i, word, _ctx);
				if (m != null)
				{
					out += _text.slice(last, i) + m.Link;
					last = i + m.Length;
					i = last;
				}
				else
				{
					i += word.len();
				}
				continue;
			}
			// "Nimble's" is looked up as "Nimble" (names with an apostrophe of their own are found as they are)
			local key = word;
			if (!(key in T.ByFirstWord))
			{
				local apostrophe = word.find("'");
				if (apostrophe != null)
					key = word.slice(0, apostrophe);
			}
			if (key in T.ByFirstWord)
			{
				local m = this.matchAt(_text, i, T.ByFirstWord[key], state.Colors.len() != 0 ? state.Colors.top() : null, sentence, _ctx,
					capitalEnd == i - 1 && i > 0 && _text[i - 1] == ' ');
				if (m != null)
				{
					if (m.Link != null)
					{
						out += _text.slice(last, i) + m.Link;
						last = i + m.Length;
					}
					capitalEnd = !sentence && c >= 'A' && c <= 'Z' ? i + m.Length : -2;
					i += m.Length;
					// A name ending in "!" or "." ("Incoming!") ends its sentence
					local lastChar = _text[i - 1];
					sentence = lastChar == '!' || lastChar == '.' || lastChar == '?';
					continue;
				}
			}
			capitalEnd = !sentence && c >= 'A' && c <= 'Z' ? i + word.len() : -2;
			sentence = false;
			i += word.len();
		}
		return last == 0 ? _text : out + _text.slice(last);
	}

	// An item tooltip's line for a skill the item grants (Legends: icon = the skill's icon, text = its name + " (AP,
	// Fat)"). Linked as the item's own skill when the item said it grants it (_ctx.Item), whatever its name and icon
	// ("Staff Daze"; a Militia Glaive's Cleave has another icon than an axe's), else by the icon when the icon is known.
	// A line with a skill icon and a name neither knows gets no link at all rather than a link for part of the name.
	// Returns the line's new text, or null when it isn't a skill line.
	function linkIconLine( _text, _icon, _ctx )
	{
		if (typeof _icon != "string")
			return null;
		local candidates = "Item" in _ctx && _ctx.Item != null ? _ctx.Item.Entries.filter(@(_i, _e) _e.Icon == _icon) : [];
		if (_icon in ::NTLegends.Table.ByIcon)
			candidates.extend(::NTLegends.Table.ByIcon[_icon]);
		// The longest name that fits; of two the same, the item's own
		local best = null;
		foreach (e in candidates)
			if ((best == null || e.Text.len() > best.Text.len()) && _text.find(e.Text) == 0 && this.endsWord(_text, e.Text.len()) && this.isEnabled(e))
				best = e;
		if (best != null)
		{
			if (best.Target in _ctx.Self || (this.Config.FirstMentionOnly && best.Target in _ctx.Linked))
				return _text;
			local link = this.makeLink(best.Text, this.getLinkID(best, _ctx), best.LinkMod);
			if (link == null)
				return _text;
			_ctx.Linked[best.Target] <- true;
			return link + _text.slice(best.Text.len());
		}
		if (_icon.find("skills/") == 0 && _text.find(" (") != null)
			return _text;
		return null;
	}

	// Read the mod settings into Config (settings.nut); a change empties the caches
	function syncConfig()
	{
		if (!("Settings" in ::NTLegends))
			return;
		local signature = ::NTLegends.Settings.read(this.Config);
		if (signature != this.ConfigSignature)
		{
			this.ConfigSignature = signature;
			this.TooltipCache = {};
			this.TooltipCacheSize = 0;
		}
	}

	// Link the entries of a tooltip in place; _self = {target: true} for the tooltip's own thing, _item = the item it's
	// about, if it grants skills (::NTLegends.ItemSkills.getItem)
	function linkTooltip( _tooltip, _self, _item = null )
	{
		if (typeof _tooltip != "array" || !::NTLegends.Table.IsBuilt)
			return _tooltip;
		this.syncConfig();

		// The same tooltip again (same texts, same own thing, same item) gets the same links
		local selfKey = _item == null ? "" : _item.Data + ";";
		foreach (t, _ in _self)
			selfKey += t + ";";
		local key = selfKey;
		local entries = [];
		foreach (entry in _tooltip)
		{
			if (typeof entry != "table" || !("text" in entry) || typeof entry.text != "string" || ("type" in entry && entry.type == "title"))
				continue;
			entries.push(entry);
			key += "\x01" + ("icon" in entry && typeof entry.icon == "string" ? entry.icon : "") + "\x02" + entry.text;
		}
		if (entries.len() == 0)
			return _tooltip;
		if (key in this.TooltipCache)
		{
			local texts = this.TooltipCache[key];
			foreach (i, entry in entries)
				entry.text = texts[i];
			return _tooltip;
		}

		// All texts first, then written back: an error midway leaves the tooltip as it was
		local ctx = { Self = _self, Linked = {}, Icon = null, Item = _item };
		local texts = [];
		foreach (entry in entries)
		{
			ctx.Icon = "icon" in entry && typeof entry.icon == "string" ? entry.icon : null;
			local text = this.linkIconLine(entry.text, ctx.Icon, ctx);
			texts.push(text != null ? text : this.linkText(entry.text, ctx));
		}
		foreach (i, entry in entries)
			entry.text = texts[i];
		if (this.TooltipCacheSize >= this.MaxCache)
		{
			this.TooltipCache = {};
			this.TooltipCacheSize = 0;
		}
		this.TooltipCache[key] <- texts;
		this.TooltipCacheSize++;
		return _tooltip;
	}
};
