-- Path of Building
--
-- PREVIEW gem entries for the sword skills in Data/Skills/act_preview.lua.
-- Hand-built from the Gamescom Duelist demo tooltips (PoE2 1.0 reveal), not from game data.
-- Modules/Data.lua only adds an entry when the exported Gems.lua has no gem with the same
-- key or name, so real data takes over as soon as it is exported.
--
-- Tooltips at gem level 13 show "Requires Level 52, 51 Str, 51 Dex": a 50/50 Str/Dex gem.
-- Tier (lowest uncut gem level that can roll the skill) was not shown; 1 is a placeholder.

local function swordGem(name, variantId, grantedEffectId, tags, tagString)
	local gemTags = { strength = true, dexterity = true, grants_active_skill = true, attack = true }
	for _, tag in ipairs(tags) do
		gemTags[tag] = true
	end
	
return {
		name = name,
		baseTypeName = name,
		gameId = "Metadata/Items/Gem/SkillGem" .. variantId,
		variantId = variantId,
		grantedEffectId = grantedEffectId,
		tags = gemTags,
		gemType = "Attack",
		tagString = tagString,
		weaponRequirements = "One Hand Sword, Two Hand Sword",
		reqStr = 50,
		reqDex = 50,
		reqInt = 0,
		Tier = 1,
		naturalMaxLevel = 20,
	}
end

local function defaultSwordGem(variantId, grantedEffectId, weaponRequirements)
	return {
		name = "Sword Slash",
		baseTypeName = "Sword Slash",
		gameId = "Metadata/Items/Gem/SkillGem" .. variantId,
		variantId = variantId,
		grantedEffectId = grantedEffectId,
		tags = { grants_active_skill = true, attack = true, area = true, melee = true, strike = true },
		gemType = "Attack",
		tagString = "AoE, Melee, Strike",
		weaponRequirements = weaponRequirements,
		reqStr = 0,
		reqDex = 0,
		reqInt = 0,
		Tier = 0,
		naturalMaxLevel = 20,
	}
end

-- Shadow trap and dagger skills (ExileCon 2026 Day 1 and the Act 5 demo; see Data/Skills/act_preview.lua).
-- Tooltips at gem level 13 show "Requires Level 52, 51 Dex, 51 Int": a 50/50 Dex/Int gem. Poison Trap and Parry show a
-- level only. Skills with no gem tooltip in the footage have no known requirements.
local function shadowGem(name, variantId, grantedEffectId, gemType, tagString, weaponRequirements, attributes)
	local gemTags = { grants_active_skill = true }
	for tag in tagString:gmatch("%a+") do
		gemTags[tag:lower() == "aoe" and "area" or tag:lower()] = true
	end
	if gemType == "Attack" then
		gemTags.attack = true
	end
	if attributes then
		gemTags.dexterity = true
		gemTags.intelligence = true
	end
	return {
		name = name,
		baseTypeName = name,
		gameId = "Metadata/Items/Gem/SkillGem" .. variantId,
		variantId = variantId,
		grantedEffectId = grantedEffectId,
		tags = gemTags,
		gemType = gemType,
		tagString = tagString,
		weaponRequirements = weaponRequirements,
		reqStr = 0,
		reqDex = attributes and 50 or 0,
		reqInt = attributes and 50 or 0,
		Tier = variantId:match("^PlayerDefault") and 0 or 1,
		naturalMaxLevel = 20,
	}
end

local gems = {
	["Metadata/Items/Gems/SkillGemPlayerDefault1HSword"] = defaultSwordGem("PlayerDefault1HSword", "MeleeOneHandSwordPlayer", "One Hand Sword"),
	["Metadata/Items/Gems/SkillGemPlayerDefault2HSword"] = defaultSwordGem("PlayerDefault2HSword", "MeleeTwoHandSwordPlayer", "Two Hand Sword"),
	["Metadata/Items/Gems/SkillGemPlayerDefaultSwordSword"] = defaultSwordGem("PlayerDefaultSwordSword", "MeleeSwordSwordPlayer", "One Hand Sword, Two Hand Sword"),
	["Metadata/Items/Gems/SkillGemEngage"] = swordGem("Engage", "Engage", "EngagePlayer", { "area", "melee", "strike" }, "AoE, Melee, Strike"),
	["Metadata/Items/Gems/SkillGemBloodiedBlade"] = swordGem("Bloodied Blade", "BloodiedBlade", "BloodiedBladePlayer", { "area", "melee", "physical", "channelling" }, "AoE, Melee, Physical, Channelling"),
	["Metadata/Items/Gems/SkillGemSwordParry"] = swordGem("Sword Parry", "SwordParry", "SwordParryPlayer", { "melee", "physical", "duration", "channelling" }, "Melee, Physical, Duration, Channelling"),
	["Metadata/Items/Gems/SkillGemPerforate"] = swordGem("Perforate", "Perforate", "PerforatePlayer", { "area", "melee" }, "AoE, Melee"),
	["Metadata/Items/Gems/SkillGemWorldCutter"] = swordGem("World Cutter", "WorldCutter", "WorldCutterPlayer", { "area", "melee", "slam", "channelling" }, "AoE, Melee, Slam, Channelling"),
	["Metadata/Items/Gems/SkillGemCyclone"] = swordGem("Cyclone", "Cyclone", "CyclonePlayer", { "area", "melee", "strike", "sustained", "channelling" }, "AoE, Melee, Strike, Sustained, Channelling"),
	["Metadata/Items/Gems/SkillGemHaemorrhage"] = swordGem("Haemorrhage", "Haemorrhage", "HaemorrhagePlayer", { "area", "melee", "strike", "physical", "payoff" }, "AoE, Melee, Strike, Physical, Payoff"),
	["Metadata/Items/Gems/SkillGemRendingDash"] = swordGem("Rending Dash", "RendingDash", "RendingDashPlayer", { "area", "melee", "physical", "travel", "payoff" }, "AoE, Melee, Physical, Travel, Payoff"),
	["Metadata/Items/Gems/SkillGemChargedSlash"] = swordGem("Charged Slash", "ChargedSlash", "ChargedSlashPlayer", { "area", "melee", "strike", "projectile", "lightning" }, "AoE, Melee, Strike, Projectile, Lightning"),
	["Metadata/Items/Gems/SkillGemEarthrend"] = swordGem("Earthrend", "Earthrend", "EarthrendPlayer", { "area", "melee", "trigger", "sustained", "duration" }, "AoE, Melee, Trigger, Sustained, Duration"),
	["Metadata/Items/Gems/SkillGemBladeConduit"] = swordGem("Blade Conduit", "BladeConduit", "BladeConduitPlayer", { "area", "lightning", "duration", "nova" }, "AoE, Lightning, Duration, Nova"),
	["Metadata/Items/Gems/SkillGemFireTrap"] = shadowGem("Fire Trap", "FireTrap", "FireTrapPlayer", "Attack", "AoE, Trap, Trigger, Fire, Detonator, Hazard", "Trap", true),
	["Metadata/Items/Gems/SkillGemElectrocutionTrap"] = shadowGem("Electrocution Trap", "ElectrocutionTrap", "ElectrocutionTrapPlayer", "Attack", "AoE, Trap, Trigger, Lightning, Hazard", "Trap", true),
	["Metadata/Items/Gems/SkillGemConcussiveTrap"] = shadowGem("Concussive Trap", "ConcussiveTrap", "ConcussiveTrapPlayer", "Attack", "AoE, Trap, Trigger, Duration, Payoff, Hazard, Wind", "Trap", true),
	["Metadata/Items/Gems/SkillGemPoisonTrap"] = shadowGem("Poison Trap", "PoisonTrap", "PoisonTrapPlayer", "Attack", "AoE, Trap, Trigger, Fire, Chaos, Duration, Hazard", "Trap", false),
	["Metadata/Items/Gems/SkillGemShrapnelTrap"] = shadowGem("Shrapnel Trap", "ShrapnelTrap", "ShrapnelTrapPlayer", "Attack", "AoE, Trap, Trigger, Hazard", "Trap", false),
	["Metadata/Items/Gems/SkillGemFreezingTrap"] = shadowGem("Freezing Trap", "FreezingTrap", "FreezingTrapPlayer", "Attack", "AoE, Trap, Cold", "Trap", false),
	["Metadata/Items/Gems/SkillGemClusterTrap"] = shadowGem("Cluster Trap", "ClusterTrap", "ClusterTrapPlayer", "Attack", "AoE, Trap", "Trap", false),
	["Metadata/Items/Gems/SkillGemEtherealKnives"] = shadowGem("Ethereal Knives", "EtherealKnives", "EtherealKnivesPlayer", "Attack", "Projectile, Physical, Chaos", "Dagger", true),
	["Metadata/Items/Gems/SkillGemPestilentVolley"] = shadowGem("Pestilent Volley", "PestilentVolley", "PestilentVolleyPlayer", "Attack", "AoE, Projectile, Chaos, Duration, Payoff", "Dagger", true),
	["Metadata/Items/Gems/SkillGemBladeVortex"] = shadowGem("Blade Vortex", "BladeVortex", "BladeVortexPlayer", "Attack", "AoE, Sustained, Physical, Duration, Channelling", "Dagger", true),
	["Metadata/Items/Gems/SkillGemBladeOfNight"] = shadowGem("Blade of Night", "BladeOfNight", "BladeOfNightPlayer", "Attack", "AoE, Melee, Strike, Trigger, Duration", "Dagger", true),
	["Metadata/Items/Gems/SkillGemShadowExtraction"] = shadowGem("Shadow Extraction", "ShadowExtraction", "ShadowExtractionPlayer", "Attack", "AoE, Melee, Strike", "Dagger", true),
	["Metadata/Items/Gems/SkillGemDaggerParry"] = shadowGem("Dagger Parry", "DaggerParry", "DaggerParryPlayer", "Attack", "AoE, Melee, Physical, Duration, Channelling", "Dagger", false),
	["Metadata/Items/Gems/SkillGemPlayerDefaultDagger"] = shadowGem("Dagger Stab", "PlayerDefaultDagger", "MeleeDaggerPlayer", "Attack", "Melee, Strike", "Dagger", false),
	["Metadata/Items/Gems/SkillGemPlayerDefaultDaggerDagger"] = shadowGem("Dagger Stab", "PlayerDefaultDaggerDagger", "MeleeDaggerDaggerPlayer", "Attack", "Melee, Strike", "Dagger", false),
	["Metadata/Items/Gems/SkillGemViperStrike"] = shadowGem("Viper Strike", "ViperStrike", "ViperStrikePlayer", "Attack", "Melee", "Dagger", false),
	["Metadata/Items/Gems/SkillGemShroud"] = shadowGem("Shroud", "Shroud", "ShroudPlayer", "Attack", "AoE, Melee, Trigger, Duration, Travel", "Dagger", false),
	["Metadata/Items/Gems/SkillGemEclipse"] = shadowGem("Eclipse", "Eclipse", "EclipsePlayer", "Spell", "Buff, Conditional", nil, true),
	["Metadata/Items/Gems/SkillGemScrapCollector"] = shadowGem("Scrap Collector", "ScrapCollector", "ScrapCollectorPlayer", "Buff", "Buff", nil, false),
	["Metadata/Items/Gems/SkillGemContingencyPlan"] = shadowGem("Contingency Plan", "ContingencyPlan", "ContingencyPlanPlayer", "Buff", "Buff", nil, false),
	["Metadata/Items/Gems/SkillGemDetonate"] = shadowGem("Detonate", "Detonate", "DetonatePlayer", "Buff", "Buff", nil, false),
	["Metadata/Items/Gems/SkillGemGhostDance"] = shadowGem("Ghost Dance", "GhostDance", "GhostDancePlayer", "Buff", "Buff", nil, false),
	["Metadata/Items/Gems/SkillGemNullTrap"] = shadowGem("Null Trap", "NullTrap", "NullTrapPlayer", "Attack", "AoE, Trap", "Trap", false),
	["Metadata/Items/Gems/SkillGemShadowAssault"] = shadowGem("Shadow Assault", "ShadowAssault", "ShadowAssaultPlayer", "Attack", "AoE, Melee, Strike", "Dagger", true),
	["Metadata/Items/Gems/SkillGemDuplicity"] = shadowGem("Duplicity", "Duplicity", "DuplicityPlayer", "Attack", "AoE, Melee, Trigger, Duration, Channelling, Remnant", "Dagger", true),
	["Metadata/Items/Gems/SkillGemNightmare"] = shadowGem("Nightmare", "Nightmare", "NightmarePlayer", "Attack", "AoE, Melee, Strike, Duration, Conditional", "Dagger", true),
	["Metadata/Items/Gems/SkillGemGrimBargain"] = shadowGem("Grim Bargain", "GrimBargain", "GrimBargainPlayer", "Buff", "Buff, Persistent", nil, true),
	["Metadata/Items/Gems/SkillGemEngulfInDarkness"] = shadowGem("Engulf in Darkness", "EngulfInDarkness", "EngulfInDarknessPlayer", "Attack", "AoE, Trigger, Duration, Remnant", "Any Martial Weapon, Unarmed", false),
}

-- Fourth sweep: poe2db.tw (2026-11-17). See the matching section of Data/Skills/act_preview.lua.
local function setTags(gem, tagString)
	gem.tagString = tagString
	for tag in tagString:gmatch("%a+") do
		gem.tags[tag:lower() == "aoe" and "area" or tag:lower()] = true
	end
end
setTags(gems["Metadata/Items/Gems/SkillGemPlayerDefault1HSword"], "AoE, Melee, Strike, Sustained")
setTags(gems["Metadata/Items/Gems/SkillGemPlayerDefault2HSword"], "AoE, Melee, Strike, Sustained")
setTags(gems["Metadata/Items/Gems/SkillGemPlayerDefaultSwordSword"], "AoE, Melee, Strike, Sustained")
setTags(gems["Metadata/Items/Gems/SkillGemBloodiedBlade"], "AoE, Melee, Strike, Physical, Channelling")
setTags(gems["Metadata/Items/Gems/SkillGemPerforate"], "AoE, Melee, Strike, Sustained, Physical")
setTags(gems["Metadata/Items/Gems/SkillGemCyclone"], "AoE, Melee, Strike, Sustained, Channelling, Wind")
setTags(gems["Metadata/Items/Gems/SkillGemClusterTrap"], "AoE, Trap, Projectile, Trigger, Physical, Hazard")
setTags(gems["Metadata/Items/Gems/SkillGemFreezingTrap"], "AoE, Trap, Projectile, Trigger, Cold, Hazard, Fragment")
setTags(gems["Metadata/Items/Gems/SkillGemNullTrap"], "AoE, Trap, Trigger, Chaos, Duration, Hazard")
setTags(gems["Metadata/Items/Gems/SkillGemPoisonTrap"], "AoE, Trap, Trigger, Fire, Chaos, Detonator, Hazard")
setTags(gems["Metadata/Items/Gems/SkillGemBladeOfNight"], "AoE, Melee, Strike, Trigger, Duration, Remnant")
-- poe2db shows "Requires: Level 52, 51 Dex, 51 Int" or "Level 90, 86 Dex, 86 Int" for these: 50/50 Dex/Int gems
for _, key in ipairs({ "Metadata/Items/Gems/SkillGemFreezingTrap", "Metadata/Items/Gems/SkillGemClusterTrap", "Metadata/Items/Gems/SkillGemNullTrap" }) do
	gems[key].reqDex = 50
	gems[key].reqInt = 50
	gems[key].tags.dexterity = true
	gems[key].tags.intelligence = true
end

-- "World Cutter" in the Gamescom commentary; the gem is "Worldcutter", Two Hand Sword only
gems["Metadata/Items/Gems/SkillGemWorldCutter"] = nil
gems["Metadata/Items/Gems/SkillGemWorldcutter"] = swordGem("Worldcutter", "Worldcutter", "WorldCutterPlayer", { "area", "melee", "strike", "duration", "channelling", "staged" }, "AoE, Melee, Strike, Duration, Channelling, Staged")
gems["Metadata/Items/Gems/SkillGemWorldcutter"].weaponRequirements = "Two Hand Sword"

gems["Metadata/Items/Gems/SkillGemSandScour"] = swordGem("Sand Scour", "SandScour", "SandScourPlayer", { "area", "melee", "strike", "sustained", "channelling" }, "AoE, Melee, Strike, Sustained, Channelling")
gems["Metadata/Items/Gems/SkillGemBladePlunge"] = swordGem("Blade Plunge", "BladePlunge", "BladePlungePlayer", { "area", "melee", "trigger", "sustained", "physical", "duration", "channelling" }, "AoE, Melee, Trigger, Sustained, Physical, Duration, Channelling")
gems["Metadata/Items/Gems/SkillGemBladePlunge"].weaponRequirements = "Single Two Hand Sword"
gems["Metadata/Items/Gems/SkillGemSlicingWinds"] = swordGem("Slicing Winds", "SlicingWinds", "SlicingWindsPlayer", { "area", "melee", "strike", "physical", "wind" }, "AoE, Melee, Strike, Physical, Wind")
gems["Metadata/Items/Gems/SkillGemEchoingStrikes"] = swordGem("Echoing Strikes", "EchoingStrikes", "EchoingStrikesPlayer", { "buff", "duration" }, "Buff, Duration")
gems["Metadata/Items/Gems/SkillGemEchoingStrikes"].gemType = "Spell"
gems["Metadata/Items/Gems/SkillGemEchoingStrikes"].tags.attack = nil
gems["Metadata/Items/Gems/SkillGemEchoingStrikes"].tags.spell = true
gems["Metadata/Items/Gems/SkillGemIntimidate"] = swordGem("Intimidate", "Intimidate", "IntimidatePlayer", { "warcry", "area", "melee", "trigger", "nova" }, "Warcry, AoE, Melee, Trigger, Nova")
gems["Metadata/Items/Gems/SkillGemIntimidate"].weaponRequirements = nil
gems["Metadata/Items/Gems/SkillGemBloodRage"] = swordGem("Blood Rage", "BloodRage", "BloodRagePlayer", { "buff", "conditional" }, "Buff, Conditional")
gems["Metadata/Items/Gems/SkillGemBloodRage"].weaponRequirements = nil
gems["Metadata/Items/Gems/SkillGemBloodRage"].gemType = "Buff"
gems["Metadata/Items/Gems/SkillGemBloodRage"].tags.attack = nil

local function singleAttributeGem(name, variantId, grantedEffectId, gemType, tagString, weaponRequirements, attribute)
	local gem = shadowGem(name, variantId, grantedEffectId, gemType, tagString, weaponRequirements, false)
	gem.reqStr = attribute == "str" and 100 or 0
	gem.reqInt = attribute == "int" and 100 or 0
	gem.tags[attribute == "str" and "strength" or "intelligence"] = true
	return gem
end
gems["Metadata/Items/Gems/SkillGemMoltenForge"] = singleAttributeGem("Molten Forge", "MoltenForge", "MoltenForgePlayer", "Attack", "AoE, Slam, Trigger, Sustained, Duration", "One Hand Mace, Two Hand Mace", "str")
gems["Metadata/Items/Gems/SkillGemSoulExtraction"] = singleAttributeGem("Soul Extraction", "SoulExtraction", "SoulExtractionPlayer", "Spell", "AoE, Sustained, Chaos, Duration, Channelling", nil, "int")
gems["Metadata/Items/Gems/SkillGemSoulExtraction"].tags.spell = true
gems["Metadata/Items/Gems/SkillGemDemonMagus"] = singleAttributeGem("Summon Demon Magus", "DemonMagus", "DemonMagusPlayer", "Minion", "Minion, Companion, Persistent, Meta", nil, "int")
gems["Metadata/Items/Gems/SkillGemDemonMagus"].tags.minion = true

-- Support gems. poe2db shows "Support Requirements: +5 Str/Dex/Int"; Tier was not shown, 1 is a placeholder.
local function supportGem(name, variantId, grantedEffectId, tagString, attribute, family)
	local tags = { support = true }
	for tag in tagString:gmatch("%a+") do
		tags[tag:lower() == "aoe" and "area" or tag:lower()] = true
	end
	return {
		name = name,
		gameId = "Metadata/Items/Gem/SupportGem" .. variantId,
		variantId = variantId .. "Support",
		grantedEffectId = grantedEffectId,
		tags = tags,
		gemType = "Support",
		gemFamily = family or name,
		tagString = tagString,
		reqStr = attribute == "str" and 100 or 0,
		reqDex = attribute == "dex" and 100 or 0,
		reqInt = attribute == "int" and 100 or 0,
		Tier = 1,
		naturalMaxLevel = 1,
	}
end
for _, def in ipairs({
	{ "Elemental Penetration", "ElementalPenetration", "SupportElementalPenetrationPlayer", "Lightning, Cold, Fire", "int" },
	{ "Overchannel", "Overchannel", "SupportOverchannelPlayer", "Trigger, Channelling", "dex" },
	{ "Sandstorm", "Sandstorm", "SupportSandstormPlayer", "Lightning", "dex" },
	{ "Galvanising Blades I", "GalvanisingBlades", "SupportGalvanisingBladesPlayer", "", "dex", "Galvanising Blades" },
	{ "Eroding Sands", "ErodingSands", "SupportErodingSandsPlayer", "Physical", "str" },
	{ "Shattering Parry", "ShatteringParry", "SupportShatteringParryPlayer", "Physical", "dex" },
	{ "Rending Blade", "RendingBlade", "SupportRendingBladePlayer", "", "dex" },
	{ "Impaling Blade II", "ImpalingBladeTwo", "SupportImpalingBladePlayerTwo", "", "dex", "Impaling Blade" },
	{ "Gouge", "Gouge", "SupportGougePlayer", "Fragment, Attack, AoE, Projectile, Trigger, Physical", "str" },
	{ "Vampirism", "Vampirism", "SupportVampirismPlayer", "Attack, Melee, Strike", "dex" },
	{ "Volatile Shades", "VolatileShades", "SupportVolatileShadesPlayer", "", "int" },
	{ "Glorious Carnage", "GloriousCarnage", "SupportGloriousCarnagePlayer", "", "str" },
	{ "Conceal", "Conceal", "SupportConcealPlayer", "", "dex" },
	{ "Abundant Remnants I", "AbundantRemnants", "SupportAbundantRemnantsPlayer", "Remnant", "int", "Abundant Remnants" },
	{ "From the Icy Brink", "FromTheIcyBrink", "SupportFromTheIcyBrinkPlayer", "Minion, Persistent", "int", "Crazed Minions" },
	{ "Infernal Empowerment", "InfernalEmpowerment", "SupportInfernalEmpowermentPlayer", "Attack, AoE, Trigger, Fire", "str" },
}) do
	gems["Metadata/Items/Gems/SkillGem" .. def[2] .. "Support"] = supportGem(def[1], def[2], def[3], def[4], def[5], def[6])
end

-- Fifth sweep: LumdouN "21 Skills Shadow" (World Tour Bangkok), every Shadow gem's tooltip at level 13. See the matching
-- section of Data/Skills/act_preview.lua.
gems["Metadata/Items/Gems/SkillGemWhispersOfTheDamned"] = shadowGem("Whispers of the Damned", "WhispersOfTheDamned", "WhispersOfTheDamnedPlayer", "Warcry", "Warcry, AoE, Chaos, Duration, Nova", nil, true)
gems["Metadata/Items/Gems/SkillGemWhirlingBlades"] = shadowGem("Whirling Blades", "WhirlingBlades", "WhirlingBladesPlayer", "Attack", "Projectile, Physical", "Dagger", true)
setTags(gems["Metadata/Items/Gems/SkillGemViperStrike"], "AoE, Melee, Strike, Trigger, Chaos")
setTags(gems["Metadata/Items/Gems/SkillGemNullTrap"], "AoE, Trap, Trigger, Chaos, Duration, Remnant, Hazard")
setTags(gems["Metadata/Items/Gems/SkillGemPoisonTrap"], "AoE, Trap, Trigger, Fire, Chaos, Duration, Hazard")
gems["Metadata/Items/Gems/SkillGemContingencyPlan"].weaponRequirements = "Trap"
gems["Metadata/Items/Gems/SkillGemDetonate"].weaponRequirements = "Trap"
gems["Metadata/Items/Gems/SkillGemDetonate"].gemType = "Detonator"
gems["Metadata/Items/Gems/SkillGemDetonate"].tagString = ""
gems["Metadata/Items/Gems/SkillGemDetonate"].tags.buff = nil
-- Every tooltip shows "Requires: Level 52, 51 Dex, 51 Int" at level 13 (Poison Trap shows the level only)
for _, name in ipairs({ "ViperStrike", "Shroud", "ContingencyPlan", "Detonate" }) do
	local gem = gems["Metadata/Items/Gems/SkillGem" .. name]
	gem.reqDex = 50
	gem.reqInt = 50
	gem.tags.dexterity = true
	gem.tags.intelligence = true
end

-- Knight (Duelist) and Infiltrator (Shadow) ascendancy skills, granted by their notables like other ascendancy skills: no gem item, no requirements.
-- See the Knight section of Data/Skills/act_preview.lua.
for _, def in ipairs({
	{ "SummonSquire", "Summon Squire", "Minion", "Minion, Companion, Persistent", { "minion", "companion", "persistent" } },
	{ "LiberatorsChariot", "Liberator's Chariot", "Attack", "Attack, AoE, Melee, Travel, Physical", { "attack", "area", "melee", "travel", "physical" } },
	{ "HonourboundBlade", "Honourbound Blade", "Attack", "Attack, AoE, Melee", { "attack", "area", "melee" } },
	{ "MarakethStandard", "Maraketh Standard", "Buff", "Buff, Persistent, AoE, Trigger, Duration", { "buff", "persistent", "area", "trigger", "duration", "banner" } },
	{ "KaruiStandard", "Karui Standard", "Buff", "Buff, Persistent, AoE, Melee, Slam, Trigger, Duration", { "buff", "persistent", "area", "melee", "slam", "trigger", "duration", "banner" } },
	{ "VaalStandard", "Vaal Standard", "Buff", "Buff, Persistent, AoE, Duration", { "buff", "persistent", "area", "duration", "banner" } },
	{ "EzomyteStandard", "Ezomyte Standard", "Buff", "Buff, Persistent, AoE, Duration", { "buff", "persistent", "area", "duration", "banner" } },
	{ "KalguuranStandard", "Kalguuran Standard", "Buff", "Buff, Persistent, AoE, Duration", { "buff", "persistent", "area", "duration", "banner" } },
	-- Infiltrator (Shadow ascendancy); see the Infiltrator section of act_preview.lua
	{ "Scapegoat", "Scapegoat", "Buff", "Buff, Persistent, Trigger, Duration", { "buff", "persistent", "trigger", "duration" } },
	{ "DartTraps", "Dart Traps", "Attack", "Attack, Trigger, Projectile, Hazard", { "attack", "trigger", "projectile", "hazard" } },
	{ "MaligarosExtraction", "Maligaro's Extraction", "Attack", "Attack, Projectile, AoE, Physical, Channelling", { "attack", "projectile", "area", "physical", "channelling" } },
	{ "IzarosPrototype", "Izaro's Prototype", "Totem", "AoE, Duration, Nova", { "area", "duration", "nova" } },
	{ "CadigansMasterwork", "Cadigan's Masterwork", "Buff", "Buff, Persistent", { "buff", "persistent" } },
	-- Assassin (Shadow ascendancy); see the Assassin section of act_preview.lua
	{ "IntoTheShadows", "Into the Shadows", "Spell", "Spell, Trigger, AoE, Duration", { "spell", "trigger", "area", "duration" } },
	{ "Bloodstalker", "Bloodstalker", "Spell", "Attack, Trigger, Projectile, AoE, Duration", { "attack", "trigger", "projectile", "area", "duration" } },
	{ "AssassinsMark", "Assassin's Mark", "Mark", "Mark, Duration", { "mark", "duration" } },
	-- Infernalist (Witch ascendancy, reworked for 1.0); see the Infernalist section of act_preview.lua
	{ "PyromanticPact", "Pyromantic Pact", "Buff", "Buff, Persistent, Fire", { "buff", "persistent", "fire" } },
	{ "CovenantOfBeidat", "Covenant of Beidat", "Spell", "Spell, AoE, Physical, Duration", { "spell", "area", "physical", "duration" } },
	{ "CovenantOfGhorr", "Covenant of Ghorr", "Spell", "Spell, Minion, AoE, Duration", { "spell", "minion", "area", "duration" } },
	{ "CovenantOfKTash", "Covenant of K'Tash", "Spell", "Spell, AoE, Duration", { "spell", "area", "duration" } },
}) do
	local tags = { grants_active_skill = true }
	for _, tag in ipairs(def[5]) do
		tags[tag] = true
	end
	gems["Metadata/Items/Gems/SkillGem" .. def[1]] = {
		name = def[2],
		baseTypeName = def[2],
		gameId = "Metadata/Items/Gems/SkillGemAscendancy" .. def[1],
		variantId = def[1],
		grantedEffectId = def[1] .. "Player",
		tags = tags,
		gemType = def[3],
		tagString = def[4],
		reqStr = 0,
		reqDex = 0,
		reqInt = 0,
		Tier = 0,
		naturalMaxLevel = 20,
	}
end
-- Maligaro's Perfection grants Maligaro's Extraction at level 1 ("Grants Skill: Level 1 Maligaro's Extraction"); other
-- tree-granted skills follow character level up to naturalMaxLevel
gems["Metadata/Items/Gems/SkillGemMaligarosExtraction"].naturalMaxLevel = 1

------------------------------------------------------------------------------ 1.0 patch notes: new active skills
-- See the matching section of Data/Skills/act_preview.lua for the sources and for the translated names in the notes
-- that are gems above (Bloodsoaked Blade = Bloodied Blade, Echoing Strike = Echoing Strikes, Blade of Thunder =
-- Blade Conduit, Blade Blast = Blade Plunge, Scavenge = Scrap Collector, Smoke Cloak = Shroud, Blind Fury = Blood Rage).
-- Tier is poe2db's where it shows one, else the usual placeholder 1.
do
	local function strDex(gem)
		gem.reqStr = 50
		gem.reqDex = 50
		gem.reqInt = 0
		gem.tags.strength = true
		gem.tags.dexterity = true
		gem.tags.intelligence = nil
		return gem
	end
	-- Rain of Steel and Arcane Parry: vaal.tools shows "51 Str, 51 Dex" at level 13 (poe2db shows Dex/Int; the Duelist
	-- gems' Str/Dex is taken)
	gems["Metadata/Items/Gems/SkillGemRainOfSteel"] = swordGem("Rain of Steel", "RainOfSteel", "RainOfSteelPlayer", { "area", "melee", "projectile", "trigger", "sustained", "duration", "conditional" }, "AoE, Melee, Projectile, Trigger, Sustained, Duration, Conditional")
	gems["Metadata/Items/Gems/SkillGemRainOfSteel"].Tier = 13
	gems["Metadata/Items/Gems/SkillGemArcaneParry"] = strDex(shadowGem("Arcane Parry", "ArcaneParry", "ArcaneParryPlayer", "Buff", "Buff, Attack, Persistent, AoE, Melee, Trigger, Physical, Duration", nil, false))
	gems["Metadata/Items/Gems/SkillGemSeethingMetal"] = strDex(shadowGem("Seething Metal", "SeethingMetal", "SeethingMetalPlayer", "Buff", "Buff, Persistent, AoE, Projectile, Trigger, Duration", "One Hand Sword, Two Hand Sword", false))
	-- Cloak of Darkness: "Requires Level 58, 57 Dex, 57 Int" at level 14
	gems["Metadata/Items/Gems/SkillGemCloakOfDarkness"] = shadowGem("Cloak of Darkness", "CloakOfDarkness", "CloakOfDarknessPlayer", "Buff", "Buff, Persistent", nil, true)
	gems["Metadata/Items/Gems/SkillGemCloakOfDarkness"].Tier = 14
	-- No gem tooltips: no requirements are known
	-- Jagged Edge: the official name for the notes' Lacerate (see act_preview.lua); the game-file id is kept
	gems["Metadata/Items/Gems/SkillGemLacerate"] = shadowGem("Jagged Edge", "Lacerate", "LaceratePlayer", "Attack", "AoE, Melee, Physical", "One Hand Sword, Two Hand Sword, One Hand Axe, Two Hand Axe", false)
	gems["Metadata/Items/Gems/SkillGemCobraLash"] = shadowGem("Cobra Lash", "CobraLash", "CobraLashPlayer", "Attack", "Projectile, Chaos", nil, false)
	gems["Metadata/Items/Gems/SkillGemGladiatorsProwess"] = shadowGem("Gladiator's Prowess", "GladiatorsProwess", "GladiatorsProwessPlayer", "Unknown", "", nil, false)
	gems["Metadata/Items/Gems/SkillGemSandblast"] = shadowGem("Sandblast", "Sandblast", "SandblastPlayer", "Unknown", "", nil, false)
	gems["Metadata/Items/Gems/SkillGemShockAndAwe"] = shadowGem("Shock and Awe", "ShockAndAwe", "ShockAndAwePlayer", "Unknown", "", nil, false)
	-- Scrap Collector: level 12 tooltip "Requires Level 46, 46 Dex, 46 Int", Tier 4 (poe2db), Persistent, Remnant
	local scrap = gems["Metadata/Items/Gems/SkillGemScrapCollector"]
	scrap.reqDex = 50
	scrap.reqInt = 50
	scrap.tags.dexterity = true
	scrap.tags.intelligence = true
	scrap.Tier = 4
	setTags(scrap, "Buff, Persistent, Remnant")
end

-- 1.0 patch notes: skills granted by new or reworked ascendancy notables (see the "1.0 patch notes: ascendancy changes"
-- section of Data/Skills/act_preview.lua). Like other ascendancy skills: no gem item, no requirements.
for _, def in ipairs({
	{ "Dominate", "Dominate", "Spell", "Spell, AoE, Curse, Minion, Duration", { "spell", "area", "curse", "minion", "duration" } },
	{ "BloodReservoir", "Blood Reservoir", "Spell", "Spell, AoE, Physical, Duration", { "spell", "area", "physical", "duration" } },
	{ "KeeperOfTheFlame", "Keeper of the Flame", "Minion", "Minion, Companion, Persistent", { "minion", "companion", "persistent" } },
	{ "DreamersPath", "Dreamer's Path", "Spell", "AoE, Travel, Chaos", { "area", "travel", "chaos" } },
}) do
	local tags = { grants_active_skill = true }
	for _, tag in ipairs(def[5]) do
		tags[tag] = true
	end
	gems["Metadata/Items/Gems/SkillGemAscendancy" .. def[1]] = {
		name = def[2],
		baseTypeName = def[2],
		gameId = "Metadata/Items/Gems/SkillGemAscendancy" .. def[1],
		variantId = def[1],
		grantedEffectId = def[1] .. "Player",
		tags = tags,
		gemType = def[3],
		tagString = def[4],
		reqStr = 0,
		reqDex = 0,
		reqInt = 0,
		Tier = 0,
		naturalMaxLevel = 20,
	}
end

-- 1.0 patch notes: new support gems (see the matching section of Data/Skills/act_preview.lua). Attributes come from a
-- tooltip's "Support Requirements" where one was seen and are otherwise a guess from the gem's theme. Lineage gems
-- show no attribute until their tooltips are known.
for _, def in ipairs({
	{ "Amplification", "AmplificationPreview", "SupportAmplificationPreviewPlayer", "Lightning", "dex" },
	{ "Open Wound", "OpenWoundPreview", "SupportOpenWoundPreviewPlayer", "Physical", "str" },
	{ "Open Wound II", "OpenWoundPreviewTwo", "SupportOpenWoundPreviewPlayerTwo", "Physical", "str", "Open Wound" },
	{ "Wind Blades", "WindBladesPreview", "SupportWindBladesPreviewPlayer", "Attack, Melee, Physical", "dex" },
	{ "Durability II", "DurabilityPreviewTwo", "SupportDurabilityPreviewPlayerTwo", "", "dex", "Durability" },
	{ "Font of Anger", "FontOfAngerPreview", "SupportFontOfAngerPreviewPlayer", "Totem", "str", "Font" },
	{ "Ancestral Advantage", "AncestralAdvantagePreview", "SupportAncestralAdvantagePreviewPlayer", "Attack, Melee", "str" },
	{ "Impaling Blade III", "ImpalingBladePreviewThree", "SupportImpalingBladePreviewPlayerThree", "Attack, AoE, Melee, Strike, Trigger", "dex", "Impaling Blade" },
	{ "Impaling Blade I", "ImpalingBladePreview", "SupportImpalingBladePreviewPlayer", "Attack, AoE, Melee, Strike, Trigger", "dex", "Impaling Blade" },
	{ "Galvanising Blades II", "GalvanisingBladesPreviewTwo", "SupportGalvanisingBladesPreviewPlayerTwo", "", "dex", "Galvanising Blades" },
	{ "Abundant Remnants II", "AbundantRemnantsPreviewTwo", "SupportAbundantRemnantsPreviewPlayerTwo", "Remnant", "int", "Abundant Remnants" },
	{ "Ancestral Inferno", "AncestralInfernoPreview", "SupportAncestralInfernoPreviewPlayer", "", "str" },
	{ "Armour Implosion", "ArmourImplosionPreview", "SupportArmourImplosionPreviewPlayer", "Physical", "str" },
	{ "Atmospheric Mana", "AtmosphericManaPreview", "SupportAtmosphericManaPreviewPlayer", "", "int" },
	{ "Blade Eruption", "BladeEruptionPreview", "SupportBladeEruptionPreviewPlayer", "", "dex" },
	{ "Blood Reave", "BloodReavePreview", "SupportBloodReavePreviewPlayer", "Physical", "str" },
	{ "Breaking Pin", "BreakingPinPreview", "SupportBreakingPinPreviewPlayer", "Physical", "dex" },
	{ "Cleaving Stance", "CleavingStancePreview", "SupportCleavingStancePreviewPlayer", "", "str" },
	{ "Cold Inhibitor", "ColdInhibitorPreview", "SupportColdInhibitorPreviewPlayer", "Cold", "dex" },
	{ "Combustion", "CombustionPreview", "SupportCombustionPreviewPlayer", "Fire", "str" },
	{ "Decay", "DecayPreview", "SupportDecayPreviewPlayer", "Chaos", "int" },
	{ "Defensive Stance", "DefensiveStancePreview", "SupportDefensiveStancePreviewPlayer", "", "str" },
	{ "Dismember I", "DismemberPreview", "SupportDismemberPreviewPlayer", "Physical", "str", "Dismember" },
	{ "Dismember II", "DismemberPreviewTwo", "SupportDismemberPreviewPlayerTwo", "Physical", "str", "Dismember" },
	{ "Escalating Totems", "EscalatingTotemsPreview", "SupportEscalatingTotemsPreviewPlayer", "Totem", "str" },
	{ "Explosive Retreat", "ExplosiveRetreatPreview", "SupportExplosiveRetreatPreviewPlayer", "", "dex" },
	{ "Fire Inhibitor", "FireInhibitorPreview", "SupportFireInhibitorPreviewPlayer", "Fire", "dex" },
	{ "Grounding Rod", "GroundingRodPreview", "SupportGroundingRodPreviewPlayer", "Lightning", "dex" },
	{ "Growing Storm", "GrowingStormPreview", "SupportGrowingStormPreviewPlayer", "", "int" },
	{ "Infusion Inhibitor", "InfusionInhibitorPreview", "SupportInfusionInhibitorPreviewPlayer", "", "dex" },
	{ "Lightning Inhibitor", "LightningInhibitorPreview", "SupportLightningInhibitorPreviewPlayer", "Lightning", "dex" },
	{ "Lunar Bombardment", "LunarBombardmentPreview", "SupportLunarBombardmentPreviewPlayer", "Projectile, Cold", "dex" },
	{ "Multitrap", "MultitrapPreview", "SupportMultitrapPreviewPlayer", "Trap", "dex" },
	{ "Overpowering Fury", "OverpoweringFuryPreview", "SupportOverpoweringFuryPreviewPlayer", "", "str" },
	{ "Planned Fuse", "PlannedFusePreview", "SupportPlannedFusePreviewPlayer", "Grenade", "str" },
	{ "Prolonged Electrocution", "ProlongedElectrocutionPreview", "SupportProlongedElectrocutionPreviewPlayer", "Lightning", "dex" },
	{ "Puppet Master I", "PuppetMasterPreview", "SupportPuppetMasterPreviewPlayer", "Minion", "int", "Puppet Master" },
	{ "Puppet Master II", "PuppetMasterPreviewTwo", "SupportPuppetMasterPreviewPlayerTwo", "Minion", "int", "Puppet Master" },
	{ "Quench", "QuenchPreview", "SupportQuenchPreviewPlayer", "", "int" },
	{ "Reprieve", "ReprievePreview", "SupportReprievePreviewPlayer", "", "str" },
	{ "Resilient Shades I", "ResilientShadesPreview", "SupportResilientShadesPreviewPlayer", "", "int", "Resilient Shades" },
	{ "Resilient Shades II", "ResilientShadesPreviewTwo", "SupportResilientShadesPreviewPlayerTwo", "", "int", "Resilient Shades" },
	{ "Searing Flame III", "SearingFlamePreviewThree", "SupportSearingFlamePreviewPlayerThree", "Fire", "str", "Searing Flame" },
	{ "Sharpened Blades", "SharpenedBladesPreview", "SupportSharpenedBladesPreviewPlayer", "", "dex" },
	{ "Sitting Duck", "SittingDuckPreview", "SupportSittingDuckPreviewPlayer", "", "dex" },
	{ "Spectral Staggershot", "SpectralStaggershotPreview", "SupportSpectralStaggershotPreviewPlayer", "Projectile", "dex" },
	{ "Spectral Twinshot", "SpectralTwinshotPreview", "SupportSpectralTwinshotPreviewPlayer", "Projectile", "dex" },
	{ "Splintering Ice", "SplinteringIcePreview", "SupportSplinteringIcePreviewPlayer", "Cold", "int" },
	{ "Unstable Ground", "UnstableGroundPreview", "SupportUnstableGroundPreviewPlayer", "", "str" },
	{ "Darktongue's Reproach", "DarktonguesReproachPreview", "SupportDarktonguesReproachPreviewPlayer", "Lineage" },
	{ "Greatwolf's Bane", "GreatwolfsBanePreview", "SupportGreatwolfsBanePreviewPlayer", "Lineage" },
	{ "Hyrri's Draw", "HyrrisDrawPreview", "SupportHyrrisDrawPreviewPlayer", "Lineage" },
	{ "Innocence's Ambition", "InnocencesAmbitionPreview", "SupportInnocencesAmbitionPreviewPlayer", "Lineage" },
	{ "Lundara's Gale", "LundarasGalePreview", "SupportLundarasGalePreviewPlayer", "Lineage" },
	{ "Meginord's Pride", "MeginordsPridePreview", "SupportMeginordsPridePreviewPlayer", "Lineage" },
	{ "Ngamahu's Fire", "NgamahusFirePreview", "SupportNgamahusFirePreviewPlayer", "Lineage" },
	{ "Sevira's Devotion", "SevirasDevotionPreview", "SupportSevirasDevotionPreviewPlayer", "Lineage" },
	{ "Sevira's Malice", "SevirasMalicePreview", "SupportSevirasMalicePreviewPlayer", "Lineage" },
	{ "Silas' Hunger", "SilasHungerPreview", "SupportSilasHungerPreviewPlayer", "Lineage" },
	{ "Solerai's Spite", "SoleraisSpitePreview", "SupportSoleraisSpitePreviewPlayer", "Lineage" },
	{ "Viridi's Lead", "ViridisLeadPreview", "SupportViridisLeadPreviewPlayer", "Lineage" },
}) do
	gems["Metadata/Items/Gems/SkillGem" .. def[2] .. "Support"] = supportGem(def[1], def[2], def[3], def[4], def[5], def[6])
end

-- 1.0 patch notes: gem gap-fill, round two (see the matching section of Data/Skills/act_preview.lua). Break Endurance and
-- Break Posture are the 0.5 export's entries (removed in 9c93232fb), with Break Endurance moved into the Armour Break
-- family by the notes; Dreamer's Knell and Polar Sparks (Empowered Sparks II) are from poe2db.tw.
gems["Metadata/Items/Gems/SkillGemEnduranceChargeOnArmourBreakSupport"] = {
	name = "Break Endurance",
	gameId = "Metadata/Items/Gem/SupportGemBreakEndurance",
	variantId = "EnduranceChargeOnArmourBreakSupport",
	grantedEffectId = "SupportEnduranceChargeOnArmourBreak",
	tags = {
		support = true,
	},
	gemType = "Support",
	gemFamily = "Armour Break",
	tagString = "",
	reqStr = 100,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 1,
}
gems["Metadata/Items/Gems/SkillGemDazedBreakSupport"] = {
	name = "Break Posture",
	gameId = "Metadata/Items/Gems/SupportGemBreakPosture",
	variantId = "DazedBreakSupport",
	grantedEffectId = "SupportDazedBreakPlayer",
	tags = {
		support = true,
		attack = true,
	},
	gemType = "Support",
	gemFamily = "Break Posture",
	tagString = "Attack",
	reqStr = 0,
	reqDex = 100,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 1,
}
gems["Metadata/Items/Gems/SkillGemDreamersKnellSupport"] = {
	name = "Dreamer's Knell",
	gameId = "Metadata/Items/Gem/SupportGemDreamersKnell",
	variantId = "DreamersKnellSupport",
	grantedEffectId = "SupportDreamersKnellPlayer",
	additionalGrantedEffectId1 = "TriggeredDreamersKnellPlayer",
	tags = {
		support = true,
		grants_active_skill = true,
		lineage = true,
		attack = true,
		area = true,
		melee = true,
		trigger = true,
		duration = true,
	},
	gemType = "Support",
	gemFamily = "Dreamers' Knell",
	tagString = "Lineage, Attack, AoE, Melee, Trigger, Duration",
	reqStr = 0,
	reqDex = 100,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 1,
}
gems["Metadata/Items/Gems/SkillGemEmpoweredSparksSupportTwo"] = {
	name = "Polar Sparks",
	gameId = "Metadata/Items/Gems/SupportGemEmpoweredSparksTwo",
	variantId = "EmpoweredSparksSupportTwo",
	grantedEffectId = "SupportEmpoweredSparksPlayerTwo",
	tags = {
		support = true,
		trigger = true,
	},
	gemType = "Support",
	gemFamily = "Empowered Sparks",
	tagString = "Trigger",
	reqStr = 0,
	reqDex = 0,
	reqInt = 100,
	Tier = 4,
	naturalMaxLevel = 1,
}

-- Radiance, granted by the 1.0 Radiant Grief (see the Unique items section of act_preview.lua)
gems["Metadata/Items/Gems/SkillGemRadiance"] = {
	name = "Radiance",
	baseTypeName = "Radiance",
	gameId = "Metadata/Items/Gems/SkillGemRadiance",
	variantId = "Radiance",
	grantedEffectId = "RadiancePlayer",
	tags = { grants_active_skill = true, fire = true, persistent = true },
	gemType = "Buff",
	tagString = "Fire, Persistent",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

-- Frostflame, granted by the 1.0 Blueflame Bracers (see the Unique items section of act_preview.lua)
gems["Metadata/Items/Gems/SkillGemFrostflame"] = {
	name = "Frostflame",
	baseTypeName = "Frostflame",
	gameId = "Metadata/Items/Gems/SkillGemFrostflame",
	variantId = "Frostflame",
	grantedEffectId = "FrostflamePlayer",
	tags = { grants_active_skill = true, spell = true, buff = true, persistent = true, trigger = true, cold = true, fire = true, duration = true },
	gemType = "Buff",
	tagString = "Spell, Buff, Persistent, Trigger, Cold, Fire, Duration",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

-- Skills granted by the reworked uniques of the 1.0 patch notes (see "Unique item rework skills" in act_preview.lua)
gems["Metadata/Items/Gems/SkillGemFlamewalker"] = {
	name = "Flamewalker",
	baseTypeName = "Flamewalker",
	gameId = "Metadata/Items/Gems/SkillGemFlamewalker",
	variantId = "Flamewalker",
	grantedEffectId = "FlamewalkerPlayer",
	tags = { grants_active_skill = true, fire = true },
	gemType = "",
	tagString = "Fire",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemCandlemakersIncinerate"] = {
	name = "Candlemaker's Incinerate",
	baseTypeName = "Candlemaker's Incinerate",
	gameId = "Metadata/Items/Gems/SkillGemCandlemakersIncinerate",
	variantId = "CandlemakersIncinerate",
	grantedEffectId = "CandlemakersIncineratePlayer",
	tags = { grants_active_skill = true, spell = true, fire = true, channelling = true, area = true },
	gemType = "Spell",
	tagString = "Spell, Fire, Channel, Area",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemShadowIllusion"] = {
	name = "Shadow Illusion",
	baseTypeName = "Shadow Illusion",
	gameId = "Metadata/Items/Gems/SkillGemShadowIllusion",
	variantId = "ShadowIllusion",
	grantedEffectId = "ShadowIllusionPlayer",
	tags = { grants_active_skill = true, buff = true, persistent = true },
	gemType = "Buff",
	tagString = "Buff, Persistent",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemBonespearField"] = {
	name = "Bonespear Field",
	baseTypeName = "Bonespear Field",
	gameId = "Metadata/Items/Gems/SkillGemBonespearField",
	variantId = "BonespearField",
	grantedEffectId = "BonespearFieldPlayer",
	tags = { grants_active_skill = true, area = true, physical = true, duration = true },
	gemType = "",
	tagString = "Area, Physical, Duration",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemBastionofLight"] = {
	name = "Bastion of Light",
	baseTypeName = "Bastion of Light",
	gameId = "Metadata/Items/Gems/SkillGemBastionofLight",
	variantId = "BastionofLight",
	grantedEffectId = "BastionOfLightPlayer",
	tags = { grants_active_skill = true, buff = true, persistent = true, area = true },
	gemType = "Buff",
	tagString = "Buff, Persistent, Area",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemSerpentBearer"] = {
	name = "Serpent Bearer",
	baseTypeName = "Serpent Bearer",
	gameId = "Metadata/Items/Gems/SkillGemSerpentBearer",
	variantId = "SerpentBearer",
	grantedEffectId = "SerpentBearerPlayer",
	tags = { grants_active_skill = true, chaos = true, area = true, persistent = true },
	gemType = "",
	tagString = "Chaos, Area, Persistent",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemThunderousImpact"] = {
	name = "Thunderous Impact",
	baseTypeName = "Thunderous Impact",
	gameId = "Metadata/Items/Gems/SkillGemThunderousImpact",
	variantId = "ThunderousImpact",
	grantedEffectId = "ThunderousImpactPlayer",
	tags = { grants_active_skill = true, lightning = true, area = true, trigger = true },
	gemType = "",
	tagString = "Lightning, Area, Trigger",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemAnchorDrop"] = {
	name = "Anchor Drop",
	baseTypeName = "Anchor Drop",
	gameId = "Metadata/Items/Gems/SkillGemAnchorDrop",
	variantId = "AnchorDrop",
	grantedEffectId = "AnchorDropPlayer",
	tags = { grants_active_skill = true, area = true, physical = true, trigger = true },
	gemType = "",
	tagString = "Area, Physical, Trigger",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemExecutioner"] = {
	name = "Executioner",
	baseTypeName = "Executioner",
	gameId = "Metadata/Items/Gems/SkillGemExecutioner",
	variantId = "Executioner",
	grantedEffectId = "ExecutionerPlayer",
	tags = { grants_active_skill = true, buff = true, persistent = true },
	gemType = "Buff",
	tagString = "Buff, Persistent",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

-- 1.0 unique gap-fill (package p10/uniq2): Werewolf Pack (Alpha's Howl) and Idle Hands (Idle Hands), see act_preview.lua
gems["Metadata/Items/Gems/SkillGemWerewolfPack"] = {
	name = "Werewolf Pack",
	baseTypeName = "Werewolf Pack",
	gameId = "Metadata/Items/Gems/SkillGemWerewolfPack",
	variantId = "WerewolfPack",
	grantedEffectId = "WerewolfPackPlayer",
	tags = { grants_active_skill = true, minion = true, companion = true, persistent = true, physical = true },
	gemType = "Minion",
	tagString = "Minion, Companion, Persistent, Physical",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemIdleHands"] = {
	name = "Idle Hands",
	baseTypeName = "Idle Hands",
	gameId = "Metadata/Items/Gems/SkillGemIdleHands",
	variantId = "IdleHands",
	grantedEffectId = "IdleHandsPlayer",
	tags = { grants_active_skill = true, buff = true, persistent = true },
	gemType = "Buff",
	tagString = "Buff, Persistent",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

-- p12/classes: new skills named only in the official 1.0 notes (see the p12/classes block of Data/Skills/act_preview.lua).
-- No requirements are known.
gems["Metadata/Items/Gems/SkillGemEviscerate"] = shadowGem("Eviscerate", "Eviscerate", "EvisceratePlayer", "Unknown", "", nil, false)
gems["Metadata/Items/Gems/SkillGemSkewer"] = shadowGem("Skewer", "Skewer", "SkewerPlayer", "Unknown", "", nil, false)
gems["Metadata/Items/Gems/SkillGemVipersBite"] = shadowGem("Viper's Bite", "VipersBite", "VipersBitePlayer", "Unknown", "", nil, false)
gems["Metadata/Items/Gems/SkillGemWeaversTrap"] = shadowGem("Weaver's Trap", "WeaversTrap", "WeaversTrapPlayer", "Unknown", "Trap", nil, false)
gems["Metadata/Items/Gems/SkillGemSpiritsOfSolerai"] = shadowGem("Spirits of Solerai", "SpiritsOfSolerai", "SpiritsOfSoleraiPlayer", "Unknown", "Persistent", nil, false)

-- 1.0 official notes (package p12/uniq-a): skills granted by reworked uniques (Apron of Emiran, Ashrend, Beetlebite,
-- Byrnabas, The Everlasting Gaze, Icetomb, Igniferis), see act_preview.lua
gems["Metadata/Items/Gems/SkillGemGuillotine"] = {
	name = "Guillotine",
	baseTypeName = "Guillotine",
	gameId = "Metadata/Items/Gems/SkillGemGuillotine",
	variantId = "Guillotine",
	grantedEffectId = "GuillotinePlayer",
	tags = { grants_active_skill = true, area = true, physical = true },
	gemType = "Area",
	tagString = "Area, Physical",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemOakswornFlame"] = {
	name = "Oaksworn Flame",
	baseTypeName = "Oaksworn Flame",
	gameId = "Metadata/Items/Gems/SkillGemOakswornFlame",
	variantId = "OakswornFlame",
	grantedEffectId = "OakswornFlamePlayer",
	tags = { grants_active_skill = true, fire = true, area = true },
	gemType = "Fire",
	tagString = "Fire, Area",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemBeetleSwarm"] = {
	name = "Beetle Swarm",
	baseTypeName = "Beetle Swarm",
	gameId = "Metadata/Items/Gems/SkillGemBeetleSwarm",
	variantId = "BeetleSwarm",
	grantedEffectId = "BeetleSwarmPlayer",
	tags = { grants_active_skill = true, persistent = true, physical = true, area = true },
	gemType = "Persistent",
	tagString = "Persistent, Physical, Area",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemStormCaster"] = {
	name = "Storm Caster",
	baseTypeName = "Storm Caster",
	gameId = "Metadata/Items/Gems/SkillGemStormCaster",
	variantId = "StormCaster",
	grantedEffectId = "StormCasterPlayer",
	tags = { grants_active_skill = true, persistent = true, lightning = true, cold = true, area = true, storm = true },
	gemType = "Persistent",
	tagString = "Persistent, Lightning, Cold, Area, Storm",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemBlessingOfLunaris"] = {
	name = "Blessing of Lunaris",
	baseTypeName = "Blessing of Lunaris",
	gameId = "Metadata/Items/Gems/SkillGemBlessingOfLunaris",
	variantId = "BlessingOfLunaris",
	grantedEffectId = "BlessingOfLunarisPlayer",
	tags = { grants_active_skill = true, buff = true, cold = true },
	gemType = "Buff",
	tagString = "Buff, Cold",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemArcticTomb"] = {
	name = "Arctic Tomb",
	baseTypeName = "Arctic Tomb",
	gameId = "Metadata/Items/Gems/SkillGemArcticTomb",
	variantId = "ArcticTomb",
	grantedEffectId = "ArcticTombPlayer",
	tags = { grants_active_skill = true, buff = true, cold = true, area = true },
	gemType = "Buff",
	tagString = "Buff, Cold, Area",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemWarmth"] = {
	name = "Warmth",
	baseTypeName = "Warmth",
	gameId = "Metadata/Items/Gems/SkillGemWarmth",
	variantId = "Warmth",
	grantedEffectId = "WarmthPlayer",
	tags = { grants_active_skill = true, aura = true, buff = true, persistent = true, area = true },
	gemType = "Aura",
	tagString = "Aura, Buff, Persistent, Area",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

-- 1.0 official notes (package p12/uniq-b): skills granted by reworked uniques, see act_preview.lua
gems["Metadata/Items/Gems/SkillGemGeyser"] = {
	name = "Geyser",
	baseTypeName = "Geyser",
	gameId = "Metadata/Items/Gems/SkillGemGeyser",
	variantId = "Geyser",
	grantedEffectId = "GeyserPlayer",
	tags = { grants_active_skill = true, cold = true, area = true, trigger = true },
	gemType = "",
	tagString = "Cold, Area, Trigger",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemSelfSacrifice"] = {
	name = "Self Sacrifice",
	baseTypeName = "Self Sacrifice",
	gameId = "Metadata/Items/Gems/SkillGemSelfSacrifice",
	variantId = "SelfSacrifice",
	grantedEffectId = "SelfSacrificePlayer",
	tags = { grants_active_skill = true, buff = true },
	gemType = "Buff",
	tagString = "Buff",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemSirensScales"] = {
	name = "Siren's Scales",
	baseTypeName = "Siren's Scales",
	gameId = "Metadata/Items/Gems/SkillGemSirensScales",
	variantId = "SirensScales",
	grantedEffectId = "SirensScalesPlayer",
	tags = { grants_active_skill = true, buff = true, persistent = true },
	gemType = "Buff",
	tagString = "Buff, Persistent",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemPowerLeylines"] = {
	name = "Power Leylines",
	baseTypeName = "Power Leylines",
	gameId = "Metadata/Items/Gems/SkillGemPowerLeylines",
	variantId = "PowerLeylines",
	grantedEffectId = "PowerLeylinesPlayer",
	tags = { grants_active_skill = true, buff = true, persistent = true },
	gemType = "Buff",
	tagString = "Buff, Persistent",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemEmpowerMedallion"] = {
	name = "Empower Medallion",
	baseTypeName = "Empower Medallion",
	gameId = "Metadata/Items/Gems/SkillGemEmpowerMedallion",
	variantId = "EmpowerMedallion",
	grantedEffectId = "EmpowerMedallionPlayer",
	tags = { grants_active_skill = true, buff = true },
	gemType = "Buff",
	tagString = "Buff",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemDancingMirages"] = {
	name = "Dancing Mirages",
	baseTypeName = "Dancing Mirages",
	gameId = "Metadata/Items/Gems/SkillGemDancingMirages",
	variantId = "DancingMirages",
	grantedEffectId = "DancingMiragesPlayer",
	tags = { grants_active_skill = true, movement = true, travel = true },
	gemType = "",
	tagString = "Movement, Travel",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

gems["Metadata/Items/Gems/SkillGemStoneWard"] = {
	name = "Stone Ward",
	baseTypeName = "Stone Ward",
	gameId = "Metadata/Items/Gems/SkillGemStoneWard",
	variantId = "StoneWard",
	grantedEffectId = "StoneWardPlayer",
	tags = { grants_active_skill = true, buff = true, persistent = true, guard = true },
	gemType = "Buff",
	tagString = "Buff, Persistent, Guard",
	reqStr = 0,
	reqDex = 0,
	reqInt = 0,
	Tier = 0,
	naturalMaxLevel = 20,
}

-- p12/sup-a: new supports of the official English 1.0.0 notes that the branch lacked (see the matching block at the end
-- of Data/Skills/act_preview.lua). Attributes are a guess from the gem's theme.
for _, def in ipairs({
	{ "Beguiling Shades", "BeguilingShadesPreview", "SupportBeguilingShadesPreviewPlayer", "", "int" },
	{ "Bloodthirst", "BloodthirstPreview", "SupportBloodthirstPreviewPlayer", "Physical", "str" },
	{ "Excision", "ExcisionPreview", "SupportExcisionPreviewPlayer", "", "int" },
	{ "Imminent Doom", "ImminentDoomPreview", "SupportImminentDoomPreviewPlayer", "", "int" },
	{ "Pinned", "PinnedPreview", "SupportPinnedPreviewPlayer", "Physical", "dex" },
	{ "Skitterbots", "SkitterbotsPreview", "SupportSkitterbotsPreviewPlayer", "", "int" },
}) do
	gems["Metadata/Items/Gems/SkillGem" .. def[2] .. "Support"] = supportGem(def[1], def[2], def[3], def[4], def[5])
end

return gems
