// The linker's hand-kept lists. Everything else comes from Legends' own data each session (table.nut).
// Written from a dump of Legends 20.0.7's names. Targets are script filenames, Nested Tooltips' keys, which survive a
// rename of what the player sees. Table.getStaleListEntries() lists Aliases, Prefer, TypicalItems and HeldItems
// entries whose script is gone.

::NTLegends.Lists <- {
	// Other forms Legends' text uses for a thing (the exact name always works too). Form -> script filename, or
	// "CharacterStats+<stat>" for a stat. Case matters: list each form as it's written.
	Aliases = {
		// Statuses, written as the verb, a short form or the old name
		"Stun": "stunned_effect", "stun": "stunned_effect", "stuns": "stunned_effect", "Stuns": "stunned_effect", "stunned": "stunned_effect",
		"Daze": "dazed_effect", "daze": "dazed_effect", "dazes": "dazed_effect", "dazed": "dazed_effect",
		"Stagger": "staggered_effect", "stagger": "staggered_effect", "staggers": "staggered_effect", "Staggers": "staggered_effect", "staggered": "staggered_effect",
		"Baffle": "legend_baffled_effect", "baffle": "legend_baffled_effect", "baffled": "legend_baffled_effect",
		"Bleed": "bleeding_effect", "bleed": "bleeding_effect", "bleeding": "bleeding_effect",
		"Netted": "net_effect", "netted": "net_effect",
		"Webbed": "web_effect", "webbed": "web_effect",
		"Rooted": "rooted_effect", "rooted": "rooted_effect",
		"Debilitate": "debilitated_effect",   // as a status; the skill of the same name wins when Legends colors it a skill
		"Swallowed": "swallowed_whole_effect",
		"Taunt effect": "taunted_effect",
		"Grazes": "legend_grazed_effect", "Graze": "legend_grazed_effect",
		"Knocked Back": "knock_back", "Knock Back": "knock_back", "knockback": "knock_back", "Knockback": "knock_back",
		// Skills under an older or shorter name
		"Hand to Hand": "hand_to_hand",
		"Insect Swarm": "insects_skill",
		"Forward Push": "legend_push_forward_skill",
		"Warchant": "legend_war_chant_skill", "War Chants": "legend_war_chant_skill",
		"Reload Bolt": "reload_bolt",
		"Cheer On": "legend_cheer_on_skill",
		"shieldwall": "shieldwall",
		// Morale states: Legends colors them as statuses; they're part of the Morale stat
		"Fleeing": "CharacterStats+Morale", "Wavering": "CharacterStats+Morale", "Breaking": "CharacterStats+Morale",
		"Steady": "CharacterStats+Morale", "Confident": "CharacterStats+Morale"
	},

	// Stat names as Legends' text writes them (its stat tooltips' titles) -> Nested Tooltips' CharacterStats+<stat>
	Stats = {
		"Action Points": "ActionPoints", "Hitpoints": "Hitpoints", "Morale": "Morale", "Fatigue": "Fatigue",
		"Maximum Fatigue": "MaximumFatigue", "Max Fatigue": "MaximumFatigue", "Head Armor": "ArmorHead",
		"Body Armor": "ArmorBody", "Melee Skill": "MeleeSkill", "Ranged Skill": "RangeSkill",
		"Melee Defense": "MeleeDefense", "Ranged Defense": "RangeDefense", "Vision": "SightDistance",
		"Initiative": "Initiative", "Resolve": "Bravery"
	},

	// The stat icons Nested Tooltips already makes links (nt msu_tooltips.nut): a line with one of these icons doesn't
	// also link that stat's name ("-25% Initiative" next to the initiative icon), nor its family's (StatFamilies);
	// other stats on the line still link ("of Initiative as Melee Defense" next to the melee defense icon). Icon -> stat.
	StatIcons = {
		"ui/icons/action_points.png": "ActionPoints", "ui/icons/health.png": "Hitpoints", "ui/icons/morale.png": "Morale",
		"ui/icons/fatigue.png": "Fatigue", "ui/icons/armor_head.png": "ArmorHead", "ui/icons/armor_body.png": "ArmorBody",
		"ui/icons/melee_skill.png": "MeleeSkill", "ui/icons/ranged_skill.png": "RangeSkill",
		"ui/icons/melee_defense.png": "MeleeDefense", "ui/icons/ranged_defense.png": "RangeDefense",
		"ui/icons/vision.png": "SightDistance", "ui/icons/initiative.png": "Initiative", "ui/icons/bravery.png": "Bravery"
	},

	// Stats an icon's tooltip covers besides its own (the fatigue icon's tooltip is about maximum fatigue too)
	StatFamilies = { Fatigue = ["Fatigue", "MaximumFatigue"] },

	// Aliases that are everyday words too: linked only where Legends colored them as a skill, status or perk
	ColoredOnly = ["Steady", "Confident", "Fleeing", "Wavering", "Breaking", "Swallowed", "Graze", "Grazes"],

	// One-word names that are everyday words: not linked in plain text unless Legends colored them or the next word
	// says what they are ("the Recover skill"). Any one-word name at the start of a sentence is treated the same way,
	// and so is every one-word trait or injury (Brave, Quick, Old, Sick: nearly all everyday words).
	DenyWords = [
		"Alert", "Anchor", "Assault", "Balance", "Bash", "Batter", "Bite", "Breach", "Charge", "Charm", "Chop", "Clarity",
		"Climb", "Collection", "Conservation", "Crumble", "Dedication", "Deflection", "Devour", "Disarm", "Drag",
		"Execute", "Explode", "Fade", "Fury", "Gore", "Gut", "Hail", "Harvest", "Hidden", "Hook", "Horror", "Howl",
		"Ignite", "Impale", "Infected", "Inject", "Inspire", "Inspired", "Kick", "Lash", "Leap", "Liberty", "Lunge",
		"Marked", "Passage", "Peaceful", "Peck", "Penance", "Possessed", "Possession", "Pound", "Premonition",
		"Prepared", "Rage", "Rally", "Rallied", "Reap", "Rebound", "Reclamation", "Recover", "Recuperation", "Reload",
		"Repel", "Retaliation", "Revolt", "Root", "Roots", "Rust", "Shatter", "Slash", "Sleep", "Smack", "Spike",
		"Split", "Stab", "Stealth", "Strike", "Student", "Swing", "Tackle", "Taunt", "Terror", "Thrust", "Tumble",
		"Twirl", "Vengeance", "Visions", "Volley", "Wail", "Whip", "Wither", "Gifted", "Resilient", "Versatile",
		"Sluggish", "Commanded", "Sergeant", "Warden", "Executioner", "Lurker", "Athlete", "Pacifist", "Brawny",
		"Fearsome", "Chilled", "Buzzed", "Feasted", "Whipped", "Disarmed", "Constrained", "Choked", "Reassured"
	],

	// Names shared by different things that do different things: never linked, a link would mislead
	Ambiguous = ["Poisoned", "Possessed", "Reload", "Weapon coated with poison", "Eat or Give Strange Mushrooms"],

	// Among same-kind scripts sharing a name, which one a link opens, when the rule (not an enemy's variant, then
	// Legends' own legend_ version, then the shortest filename) picks wrong. Name -> script filename.
	Prefer = {
		Hidden = "hidden_effect"   // vanilla's terrain status; legend_hidden_kobold_effect is marked unused
	},

	// Keywords other mods added through ::NTLegends.addKeyword (api.nut): { Text, ModID, TooltipID }
	Custom = [],

	// The item a skill borrows for its card when a link names none (item_skills.nut): skills that show something of their
	// item (range, ammo, damage to shields, loaded or not), and those whose script doesn't say it's a weapon's
	// (IsWeaponSkill). Any other weapon skill makes do with a plain weapon. Script filename -> scripts/items/<path>.
	TypicalItems = {
		aimed_shot = "weapons/hunting_bow", quick_shot = "weapons/hunting_bow", legend_full_draw_skill = "weapons/hunting_bow",
		legend_volley_skill = "weapons/short_bow",
		shoot_bolt = "weapons/light_crossbow", reload_bolt = "weapons/light_crossbow", legend_strafing_run_skill = "weapons/light_crossbow",
		legend_piercing_bolt_skill = "weapons/crossbow", shoot_stake = "weapons/greenskins/goblin_crossbow",
		fire_handgonne_skill = "weapons/oriental/handgonne", reload_handgonne_skill = "weapons/oriental/handgonne",
		legend_line_them_up_skill = "weapons/oriental/handgonne",
		sling_stone_skill = "weapons/legend_sturdy_sling", legend_sling_heavy_stone_skill = "weapons/staff_sling",
		legend_shoot_stone_skill = "weapons/legend_slingshot", legend_shoot_precise_stone_skill = "weapons/legend_slingshot",
		throw_axe = "weapons/throwing_axe", throw_javelin = "weapons/javelin", legend_piercing_javelin_skill = "weapons/javelin",
		throw_spear_skill = "weapons/throwing_spear", throw_net = "tools/throwing_net",
		knock_back = "shields/wooden_shield", legend_buckler_bash_skill = "shields/buckler_shield",
		legend_backstab_skill = "weapons/knife", legend_flowing_slash_skill = "weapons/scimitar",
		legend_halfsword_skill = "weapons/arming_sword"
	},

	// The same for skills whose tooltip looks at what the brother holds: the dummy brother really holds it
	HeldItems = { shieldwall = "shields/wooden_shield", split_shield = "weapons/hand_axe" },

	// Filename prefixes of enemies' variants of a skill (golem_bash_skill next to bash)
	EnemyPrefixes = ["golem_", "ghost_", "kraken_", "orc_", "goblin_", "serpent_", "alp_", "legend_alp_", "legend_skin_ghoul_", "legend_shadow_alp_", "legend_ninetails_", "legend_super_", "fake_"],

	// Legends scripts no Legends def points at that are still fine to create (no def points at Legends' broken orphan
	// scripts either, so the others aren't created: that would log a script error every session).
	ExtraScripts = [
		"legend_drink_alcohol_skill", "legend_spawn_skill", "legend_scarred_injury", "legend_drink_potion_skill",
		"legend_burned_injury", "legend_super_nightmare_skill", "legend_super_sleep_skill", "legend_eat_skill",
		"legend_infected_injury", "legend_alp_serpent_hook_skill", "legend_unleash_animal_skill"
	]
};
