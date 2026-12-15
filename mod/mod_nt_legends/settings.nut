// The mod settings page (MSU's mod settings: main menu > Mod Options > Nested Tooltips for Legends). The linker reads
// them before each tooltip (Linker.syncConfig), so a change shows on the next tooltip. Like every MSU setting, they're
// also stored in each save and come back with it when it's loaded (MSU's design: no opt-out).

::NTLegends.Settings <- {
	// Setting ID -> the kind it switches in Linker.Config.Kinds
	Kinds = {
		LinkPerks = "perk", LinkSkills = "active", LinkEffects = "effect", LinkTraits = "trait",
		LinkInjuries = "injury", LinkStats = "stat", LinkPerkGroups = "group", LinkOtherMods = "custom"
	},

	Objects = {},   // setting ID -> the setting, looked up once

	function add()
	{
		local page = ::NTLegends.Mod.ModSettings.addPage("General", "Links");
		page.addTitle("LinksTitle", "Turn names into links", "Like every MSU setting, these are stored in each save too: loading a save restores the values it was saved with.");
		page.addBooleanSetting("LinkPerks", true, "Perks", "Names of perks (Nimble, Battle Forged ...) open the perk's tooltip.");
		page.addBooleanSetting("LinkSkills", true, "Active skills", "Names of active skills (Rotation, Shieldwall ...) open the skill's tooltip.");
		page.addBooleanSetting("LinkEffects", true, "Effects and statuses", "Names of effects and statuses (Dazed, Stunned, Rooted ...) open the effect's tooltip.");
		page.addBooleanSetting("LinkTraits", true, "Traits", "Names of traits (Iron Jaw, Night Owl ...) open the trait's tooltip. One-word traits (Brave, Quick) only where the text says it's a trait.");
		page.addBooleanSetting("LinkInjuries", true, "Injuries", "Names of injuries (Broken Arm, Missing Eye ...) open the injury's tooltip. One-word injuries (Sick, Scarred) only where the text says it's an injury.");
		page.addBooleanSetting("LinkStats", true, "Stats", "Names of stats (Fatigue, Initiative, Melee Skill ...) and morale states (Steady, Wavering ...) open the stat's tooltip. Not on a line whose stat icon already links to that stat.");
		page.addBooleanSetting("LinkPerkGroups", true, "Perk groups", "Perk groups in a background's tooltip (\"Has an aptitude for maces\") and at the bottom of a perk's tooltip (\"From the Mace perk group\") open a list of the group's perks by tier.");
		page.addBooleanSetting("LinkOtherMods", true, "Other mods' links", "Words other mods register with this mod open those mods' own tooltips.");
		page.addDivider("OptionsDivider");
		page.addBooleanSetting("FirstMentionOnly", true, "Only the first mention", "Link each thing once per tooltip, at its first mention (\"stuns\" and \"Stunned\" count as one). Off: every mention is a link.");
	}

	// Copy the settings into _config; returns a string that changes whenever a setting does
	function read( _config )
	{
		local signature = "";
		foreach (id, kind in this.Kinds)
		{
			local on = this.get(id, true);
			_config.Kinds[kind] = on;
			signature += on ? "1" : "0";
		}
		_config.FirstMentionOnly = this.get("FirstMentionOnly", true);
		return signature + (_config.FirstMentionOnly ? "1" : "0");
	}

	function get( _id, _default )
	{
		try
		{
			if (!(_id in this.Objects))
				this.Objects[_id] <- ::NTLegends.Mod.ModSettings.getSetting(_id);
			return this.Objects[_id].getValue();
		}
		catch (e)
		{
			return _default;
		}
	}
};

::NTLegends.safeCall("adding the settings page", @() ::NTLegends.Settings.add());
