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

return {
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
