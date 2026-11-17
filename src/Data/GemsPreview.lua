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
}
