-- Path of Building
--
-- PREVIEW sword skills (Duelist, PoE2 1.0 "pre-ExileCon" reveal)
--
-- These are NOT exported from game data. They are hand-built from the level 13
-- tooltips shown in the Gamescom Duelist demo (poe2extractor/output/duelist).
-- Every number that was visible on a tooltip at gem level 13 is reproduced exactly;
-- other levels are extrapolated with the curves every PoE2 attack gem shares
-- (damage, mana cost, level requirement and actor level all match Fangs of Frost,
-- Earthquake, Earthshatter, Mace Strike...). Mechanics with no visible numbers
-- (readied variants, Wind Blades, Buried Blades, Blood Loss consumption) are not modelled.
--
-- This file loads before the exported skill files, so once real game data defines the
-- same skill ids the exported definitions replace these.
--
return function(skills, mod, flag, skill)

-- Per-level multipliers relative to gem level 13 (index = gem level)
local damageCurve = { 0.4502, 0.4976, 0.5450, 0.5924, 0.6398, 0.6872, 0.7393, 0.7820, 0.8199, 0.8626, 0.9052, 0.9526, 1.0000, 1.0474, 1.0995, 1.1564, 1.2133, 1.2749, 1.3365, 1.4028, 1.4739, 1.5498, 1.6256, 1.7062, 1.7915, 1.8815, 1.9763, 2.0758, 2.1801, 2.2891, 2.4028, 2.5213, 2.6493, 2.7820, 2.9194, 3.0664, 3.2180, 3.3791, 3.5498, 3.7251 }
local costCurve = { 0.2222, 0.2778, 0.3333, 0.3889, 0.4444, 0.5000, 0.5556, 0.6111, 0.6667, 0.7222, 0.8333, 0.8889, 1.0000, 1.0556, 1.1667, 1.2778, 1.3889, 1.5000, 1.6667, 1.7778, 1.9444, 2.0556, 2.2222, 2.3889, 2.5556, 2.7778, 3.0000, 3.1667, 3.4444, 3.6667, 3.9444, 4.1667, 4.5000, 4.7778, 5.1111, 5.4444, 5.7778, 6.1667, 6.5556, 7.0000 }
local levelRequirement = { 0, 3, 6, 10, 14, 18, 22, 26, 31, 36, 41, 46, 52, 58, 64, 66, 72, 78, 84, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90, 90 }
local actorLevel = { 1, 3.4519999027252, 6.7670001983643, 10.307999610901, 14.074999809265, 18.068000793457, 22.287000656128, 26.732000350952, 31.40299987793, 36.299999237061, 41.423000335693, 46.771999359131, 52.34700012207, 58.147998809814, 64.175003051758, 70.428001403809, 76.906997680664, 83.611999511719, 90.542999267578, 97.699996948242, 105.08300018311, 112.69200134277, 120.52700042725, 128.58799743652, 136.875, 145.38800048828, 154.12699890137, 163.09199523926, 172.28300476074, 181.69999694824, 191.34300231934, 201.21200561523, 211.30700683594, 221.62800598145, 232.17500305176, 242.94799804688, 253.94700622559, 265.17199707031, 276.62298583984, 288.29998779297 }

local function roundTo(value, places)
	local scale = 10 ^ places
	return math.floor(value * scale + 0.5) / scale
end

-- Builds the 40 gem levels from the level 13 tooltip values
-- spec.damage: Attack Damage at level 13 (1.44 = 144%)
-- spec.mana / spec.manaPerSecond: cost at level 13
-- spec.attackSpeed: "Attack Speed: X% of base" at level 13, as X - 100
local function gemLevels(spec)
	local levels = { }
	for level = 1, 40 do
		local entry = { levelRequirement = levelRequirement[level] }
		if spec.damage then
			entry.baseMultiplier = roundTo(spec.damage * damageCurve[level], 2)
		end
		entry.attackSpeedMultiplier = spec.attackSpeed
		if spec.cooldown then
			entry.cooldown = spec.cooldown
			entry.storedUses = 1
		end
		if spec.manaPerSecond then
			entry.cost = { ManaPerMinute = math.floor(spec.manaPerSecond * 60 * costCurve[level] + 0.5) }
		else
			entry.cost = { Mana = math.floor((spec.mana or 0) * costCurve[level] + 0.5) }
		end
		levels[level] = entry
	end
	return levels
end

-- Stat set levels; damage overrides the gem's Attack Damage for this stat set only
local function statSetLevels(damage)
	local levels = { }
	for level = 1, 40 do
		levels[level] = { actorLevel = actorLevel[level], baseMultiplier = damage and roundTo(damage * damageCurve[level], 2) or nil }
	end
	return levels
end

-- A part of a skill the demo showed (a tooltip tab or a described mechanic) without any numbers.
-- It is listed so the skill's structure is complete, but calculating it is disabled until real data exists.
local function unknownStatSet(label, baseFlags, requireCondition, requireConditionLabel)
	return {
		label = label,
		previewUnknown = true,
		requireCondition = requireCondition,
		requireConditionLabel = requireConditionLabel,
		incrementalEffectiveness = 0.054999999701977,
		statDescriptionScope = "skill_stat_descriptions",
		baseFlags = baseFlags,
		constantStats = { },
		stats = { },
		levels = statSetLevels(),
	}
end

local swordWeaponTypes = {
	["One Hand Sword"] = true,
	["Two Hand Sword"] = true,
}

local function swordSlash(id, description, oneHandOnly, twoHandOnly, dualWield)
	local skillTypes = { [SkillType.Attack] = true, [SkillType.MeleeSingleTarget] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.AttackInPlace] = true, }
	local constantStats = { { "melee_conditional_step_distance", 10 }, }
	local stats = { "is_area_damage", "precise_cursor_targeting_uses_contact_point_height_offset", }
	if dualWield then
		skillTypes[SkillType.DualWieldOnly] = true
		table.insert(constantStats, { "active_skill_attack_speed_+%_final_while_dual_wielding", -30 })
		table.insert(stats, "skill_double_hits_when_dual_wielding")
	end
	skills[id] = {
		name = "Sword Slash",
		baseTypeName = "Sword Slash",
		fromItem = true,
		color = 4,
		description = description,
		skillTypes = skillTypes,
		weaponTypes = (oneHandOnly and { ["One Hand Sword"] = true }) or (twoHandOnly and { ["Two Hand Sword"] = true }) or swordWeaponTypes,
		castTime = 1,
		qualityStats = { },
		altQualityStats = { },
		-- Default attacks deal 100% at level 1 and follow the shared curve (Mace Strike, Spear Stab)
		levels = gemLevels({ damage = 2.22, mana = 0 }),
		statSets = {
			[1] = {
				label = "Sword Slash",
				incrementalEffectiveness = 0.054999999701977,
				statDescriptionScope = "skill_stat_descriptions",
				baseFlags = {
					attack = true,
					area = true,
					melee = true,
				},
				constantStats = constantStats,
				stats = stats,
				levels = statSetLevels(),
			},
			-- "fire shockwaves from Ready Stance"
			[2] = unknownStatSet("Shockwaves (Ready Stance)", { attack = true, area = true }, "ReadyStance", "Ready Stance"),
		},
	}
end
swordSlash("MeleeOneHandSwordPlayer", "Strike quickly with your Sword, or fire shockwaves from Ready Stance.", true)
swordSlash("MeleeTwoHandSwordPlayer", "Strike quickly with your Sword, or fire shockwaves from Ready Stance.", false, true)
swordSlash("MeleeSwordSwordPlayer", "Strike quickly with your Swords, or fire shockwaves from Ready Stance.", false, false, true)

skills["EngagePlayer"] = {
	name = "Engage",
	baseTypeName = "Engage",
	color = 1,
	description = "Stab forward with your weapon, causing Knockback and Stun buildup. Hitting an enemy that has been Parried Consumes the Debuff to cause an explosion around them and grant you a Frenzy Charge. This Skill can be used while using other Skills to interrupt them.",
	skillTypes = { [SkillType.Attack] = true, [SkillType.MeleeSingleTarget] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.SkillConsumesParried] = true, [SkillType.GeneratesCharges] = true, [SkillType.CanCancelActions] = true, [SkillType.AttackInPlace] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = {
		{ "active_skill_base_area_of_effect_radius", 0.25 },
	},
	altQualityStats = { },
	levels = gemLevels({ damage = 1.44, mana = 38 }),
	statSets = {
		[1] = {
			label = "Engage",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				melee = true,
			},
			constantStats = {
				{ "melee_conditional_step_distance", 10 },
			},
			stats = {
				"global_knockback",
				"consume_parried_on_hit",
				"precise_cursor_targeting_uses_contact_point_height_offset",
			},
			levels = statSetLevels(),
		},
		[2] = {
			label = "Explosion",
			-- Only happens when Engage hits a Parried enemy
			requireCondition = "EnemyParried",
			requireConditionLabel = "A Parried enemy",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				melee = true,
				area = true,
			},
			constantStats = {
				{ "active_skill_base_area_of_effect_radius", 20 },
				{ "active_skill_hit_damage_stun_multiplier_+%_final", 100 },
				{ "knockback_distance_+%", 200 },
			},
			stats = {
				"is_area_damage",
				"global_knockback",
				"base_skill_show_average_damage_instead_of_dps",
			},
			levels = statSetLevels(2.49),
		},
	},
}

skills["BloodiedBladePlayer"] = {
	name = "Bloodied Blade",
	baseTypeName = "Bloodied Blade",
	color = 1,
	-- PREVIEW: only the skill bar tooltip (cost 48 Mana at level 13, attack time 1.01s with the demo's swords)
	-- was shown. Attack Damage and Attack Speed were not, so this assumes 100% of base for both.
	description = "Whirl and slash to Bleed Parried enemies, and Channel to put yourself in Ready Stance. (Preview: Attack Damage and Attack Speed were not shown in the demo; 100% assumed.)",
	skillTypes = { [SkillType.Attack] = true, [SkillType.MeleeSingleTarget] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.Physical] = true, [SkillType.AttackInPlace] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ damage = 1, mana = 48 }),
	statSets = {
		[1] = {
			label = "Bloodied Blade",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				melee = true,
				area = true,
			},
			baseMods = {
				mod("BleedChance", "BASE", 100, ModFlag.Attack, 0, { type = "Condition", var = "EnemyParried" }),
			},
			constantStats = {
			},
			stats = {
				"is_area_damage",
			},
			levels = statSetLevels(),
		},
	},
}

-- The demo's Parry sat on the sword Weapon Set (skill bar: attack time 0.66s, "Parry incoming Hits and leave the
-- enemy off balance"). PoB's exported Parry needs a Buckler, so this is a separate preview gem.
skills["SwordParryPlayer"] = {
	name = "Sword Parry",
	baseTypeName = "Sword Parry",
	color = 1,
	description = "(Preview: the Duelist demo's Parry, used with Swords) Parry incoming Hits and leave the enemy off balance.",
	skillTypes = { [SkillType.Attack] = true, [SkillType.Melee] = true, [SkillType.Physical] = true, [SkillType.Channel] = true, [SkillType.Duration] = true, [SkillType.ActiveBlock] = true, [SkillType.UsableWhileMoving] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ }),
	statSets = {
		[1] = unknownStatSet("Parry", { attack = true, melee = true, area = true }),
	},
}

-- Seen in the demo without a tooltip (Skills panel: Weapon Set I, 852 DPS at level 13 with three supports)
skills["PerforatePlayer"] = {
	name = "Perforate",
	baseTypeName = "Perforate",
	color = 1,
	description = "(Preview, from the demo commentary: its tooltip was not shown) Thrust forward, sending a very narrow line of damage out in front of you.",
	skillTypes = { [SkillType.Attack] = true, [SkillType.MeleeSingleTarget] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.AttackInPlace] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ }),
	statSets = {
		[1] = unknownStatSet("Perforate", { attack = true, melee = true, area = true }),
	},
}

-- Described in the demo commentary but not in the demo build
skills["WorldCutterPlayer"] = {
	name = "World Cutter",
	baseTypeName = "World Cutter",
	color = 1,
	description = "(Preview, from the demo commentary: not in the demo build) Channel for about 3 seconds while your sword grows to about three times its size, then slam it down. Used from Sand Stance, it leaves a lasting aftereffect.",
	skillTypes = { [SkillType.Attack] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.Slam] = true, [SkillType.Channel] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ }),
	statSets = {
		[1] = unknownStatSet("Slam", { attack = true, melee = true, area = true }),
		[2] = unknownStatSet("Aftereffect (Sand Stance)", { attack = true, area = true, duration = true }, "SandStance", "Sand Stance"),
	},
}

skills["CyclonePlayer"] = {
	name = "Cyclone",
	baseTypeName = "Cyclone",
	color = 1,
	description = "Channel to spin rapidly, damaging targets around you and moving forward. Overlapping an Elemental Ground Surface takes on that Element, applying the Elemental Ground Surface's Debuff to enemies Hit. Using this Skill from Blood or Sand Stances causes blood waves or sand disks to fly out for the first few seconds of Channelling.",
	-- "Requires Dual Swords or Single Two Hand Sword"
	requireDualWieldOrTwoHand = true,
	skillTypes = { [SkillType.Attack] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.Channel] = true, [SkillType.Sustained] = true, [SkillType.MeleeSingleTarget] = true, [SkillType.InteractsWithElementalGround] = true, [SkillType.UsableWhileMoving] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = {
		{ "movement_speed_+%_final_while_performing_action", 0.5 },
	},
	altQualityStats = { },
	levels = gemLevels({ damage = 0.78, manaPerSecond = 25, attackSpeed = 230 }),
	-- Blood waves: 5 waves every 3.1 seconds, scaled by modifiers to Attack Speed.
	-- HitTime = Time * multiplier, and Time already includes the weapon's attack rate and the 330% base,
	-- so cancel those out to leave only the Attack Speed modifiers.
	preDamageFunc = function(activeSkill, output)
		if activeSkill.skillData.cycloneBloodWaves then
			local weaponData = activeSkill.actor.weaponData1
			local attackRate = weaponData and weaponData.AttackRate or 1
			activeSkill.skillData.hitTimeMultiplier = (3.1 / 5) * attackRate * (1 + (activeSkill.skillData.attackSpeedMultiplier or 0) / 100)
		end
	end,
	statSets = {
		[1] = {
			label = "Cyclone",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				melee = true,
				area = true,
			},
			constantStats = {
				{ "movement_speed_+%_final_while_performing_action", -40 },
				{ "active_skill_attack_speed_+%_final_while_dual_wielding", -30 },
			},
			stats = {
				"is_area_damage",
				"skill_double_hits_when_dual_wielding",
				"cannot_be_knocked_back_while_channelling",
			},
			levels = statSetLevels(),
		},
		[2] = {
			label = "Sand Disks (Sand Stance)",
			-- Blood and Sand enhancements last for the first 8 seconds of Channelling
			requireCondition = "SandStance",
			requireConditionLabel = "Sand Stance",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				area = true,
			},
			baseMods = {
				-- Each disk hits every 0.15 seconds; one disk is assumed to be on the target at a time
				skill("hitTimeOverride", 0.15),
			},
			constantStats = {
				{ "active_skill_attack_speed_+%_final_while_dual_wielding", -30 },
				{ "active_skill_base_area_of_effect_radius", 9 },
			},
			stats = {
				"is_area_damage",
				"skill_double_hits_when_dual_wielding",
			},
			levels = statSetLevels(0.55),
		},
		[3] = {
			label = "Blood Waves (Blood Stance)",
			requireCondition = "BloodStance",
			requireConditionLabel = "Blood Stance",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				area = true,
			},
			baseMods = {
				skill("cycloneBloodWaves", true),
			},
			constantStats = {
				{ "active_skill_bleeding_effect_+%_final", 200 },
				{ "base_chance_to_inflict_bleeding_%", 100 },
				{ "active_skill_attack_speed_+%_final_while_dual_wielding", -30 },
				{ "active_skill_base_area_of_effect_radius", 15 },
			},
			stats = {
				"is_area_damage",
				"skill_double_hits_when_dual_wielding",
			},
			levels = statSetLevels(),
		},
	},
}

skills["HaemorrhagePlayer"] = {
	name = "Haemorrhage",
	baseTypeName = "Haemorrhage",
	color = 1,
	description = "Perform a series of three extended slashes that open wounds in your target. Bleeding targets Hit have their Bleeding Ruptured, causing the Bleeding damage to be dealt more quickly. The Final Strike has a longer range, Ruptures more Bleeding, and is performed immediately if you use this Skill from Ready Stance. Hitting a Bleeding target causes its blood to erupt in an explosion of gore.",
	skillTypes = { [SkillType.Attack] = true, [SkillType.MeleeSingleTarget] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.Physical] = true, [SkillType.PerformsFinalStrike] = true, [SkillType.AttackInPlace] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ damage = 0.89, mana = 17, attackSpeed = 25 }),
	-- "Hitting a Bleeding target Ruptures Bleeding equal to 200% of Physical Hit damage dealt":
	-- that much of the Bleeding's remaining damage is dealt over 0.1 seconds instead of its duration.
	-- Total Bleeding damage is unchanged, so this is reported, not added to DPS.
	preDotFunc = function(activeSkill, output, breakdown)
		local rupturePercent = activeSkill.skillData.ruptureBleedingPercentOfPhysicalHit
		local bleedDamage = output.BleedDamage or 0
		if not rupturePercent or bleedDamage <= 0 then
			return
		end
		local physicalHit = 0
		local hands = 0
		for _, hand in ipairs({ output.MainHand, output.OffHand }) do
			if hand and hand.PhysicalHitAverage then
				physicalHit = physicalHit + hand.PhysicalHitAverage
				hands = hands + 1
			end
		end
		physicalHit = hands > 0 and physicalHit / hands or (output.PhysicalHitAverage or 0)
		output.RupturedBleeding = math.min(physicalHit * rupturePercent / 100, bleedDamage)
		if breakdown then
			breakdown.RupturedBleeding = {
				string.format("%.1f ^8(average Physical Hit damage)", physicalHit),
				string.format("x %d%% ^8(Ruptured per Hit on a Bleeding target)", rupturePercent),
				string.format("capped at %.1f ^8(total damage of the Bleeding)", bleedDamage),
				string.format("= %.1f ^8(dealt over 0.1 seconds instead of the Bleeding's duration)", output.RupturedBleeding),
			}
		end
	end,
	statSets = {
		[1] = {
			label = "Normal Strikes",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				melee = true,
				area = true,
			},
			baseMods = {
				skill("ruptureBleedingPercentOfPhysicalHit", 200),
			},
			constantStats = {
				-- Rupturing deals 200% of physical hit damage worth of Bleeding faster; total Bleeding damage is unchanged
				{ "melee_range_+", 25 },
				{ "active_skill_damage_+%_final_while_dual_wielding", -20 },
			},
			stats = {
				"is_area_damage",
			},
			levels = statSetLevels(),
		},
		-- Tooltip tabs shown but not opened: the Final Strike has longer range, Ruptures more Bleeding,
		-- and is performed immediately from Ready Stance; hitting a Bleeding target explodes in gore
		[2] = unknownStatSet("Final Strike", { attack = true, melee = true, area = true }),
		[3] = unknownStatSet("Explosion", { attack = true, area = true }),
	},
}

skills["RendingDashPlayer"] = {
	name = "Rending Dash",
	baseTypeName = "Rending Dash",
	color = 1,
	description = "Dash through an enemy or target location, dealing damage as you travel. Wind Blades on enemies Hit activate immediately and deal extra damage, and enemies suffering from Blood Loss lose extra life. Can be used in Ready Stance without breaking the stance.",
	skillTypes = { [SkillType.Attack] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.Physical] = true, [SkillType.Movement] = true, [SkillType.Travel] = true, [SkillType.Cooldown] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ damage = 1.41, mana = 44, attackSpeed = -10, cooldown = 4.5 }),
	statSets = {
		[1] = {
			label = "Rending Dash",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				melee = true,
				area = true,
			},
			statMap = {
				["rending_dash_consume_blood_loss_to_lose_life_equal_to_%"] = {
					skill("bloodLossDamagePercent", nil),
				},
			},
			constantStats = {
				-- Wind Blades activated by this skill deal 50% more damage (Wind Blades are not modelled)
				{ "rending_dash_consume_blood_loss_to_lose_life_equal_to_%", 70 },
			},
			stats = {
				"is_area_damage",
				"base_skill_show_average_damage_instead_of_dps",
			},
			levels = statSetLevels(),
		},
		-- "Wind Blades on targets Hit immediately activate, dealing 50% more damage". Wind Blades come from
		-- another (unrevealed) source, so only the 50% more is known.
		[2] = (function()
			local statSet = unknownStatSet("Activated Wind Blades", { attack = true, area = true })
			statSet.baseMods = { mod("Damage", "MORE", 50, 0, 0) }
			return statSet
		end)(),
	},
}

skills["ChargedSlashPlayer"] = {
	name = "Charged Slash",
	baseTypeName = "Charged Slash",
	color = 1,
	description = "Slash in front of you, dealing Shocking Hits. If used from Ready Stance, instead perform a spinning slash that creates Chaining Projectiles of electricity. Charges Buried Blades on Hit.",
	skillTypes = { [SkillType.Attack] = true, [SkillType.MeleeSingleTarget] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.Projectile] = true, [SkillType.Lightning] = true, [SkillType.Chains] = true, [SkillType.AttackInPlace] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ damage = 1.33, mana = 18, attackSpeed = 15 }),
	statSets = {
		[1] = {
			label = "Slash",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				melee = true,
				area = true,
			},
			constantStats = {
				{ "melee_range_+", 5 },
				{ "active_skill_base_physical_damage_%_to_convert_to_lightning", 75 },
				{ "active_skill_shock_chance_+%_final", 325 },
				{ "active_skill_damage_+%_final_while_dual_wielding", -30 },
			},
			stats = {
				"is_area_damage",
			},
			levels = statSetLevels(),
		},
		-- "Readied" tab: a spinning slash that creates Chaining Projectiles of electricity
		[2] = unknownStatSet("Readied Spin (Ready Stance)", { attack = true, area = true, projectile = true }, "ReadyStance", "Ready Stance"),
	},
}

skills["EarthrendPlayer"] = {
	name = "Earthrend",
	baseTypeName = "Earthrend",
	color = 1,
	description = "Gouge the ground with your sword, creating a damaging fissure that causes a blade to erupt at its terminus. If used from Ready Stance, instead create a series of blades along the length of the fissure.",
	skillTypes = { [SkillType.Attack] = true, [SkillType.Melee] = true, [SkillType.Area] = true, [SkillType.Triggers] = true, [SkillType.Sustained] = true, [SkillType.Duration] = true, [SkillType.CreatesFissure] = true, [SkillType.AttackInPlace] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ damage = 0.66, mana = 19, attackSpeed = 10 }),
	statSets = {
		[1] = {
			label = "Fissure",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				melee = true,
				area = true,
			},
			constantStats = {
			},
			stats = {
				"is_area_damage",
			},
			levels = statSetLevels(),
		},
		-- The Fissure Triggers a Buried Blade at its end (a row of them from Ready Stance). The triggered blade
		-- costs 0 Mana; Charged Blades (charged by Charged Slash) persist and fire Lightning beams at nearby targets.
		[2] = unknownStatSet("Buried Blade: Eruption", { attack = true, area = true }),
		[3] = unknownStatSet("Buried Blade: Charged Blades", { attack = true, area = true, duration = true }),
	},
}

skills["BladeConduitPlayer"] = {
	name = "Blade Conduit",
	baseTypeName = "Blade Conduit",
	color = 1,
	description = "Use your Sword as a conduit for Lightning, calling down a surging Nova around you, leaving behind Shocked Ground.",
	skillTypes = { [SkillType.Attack] = true, [SkillType.Area] = true, [SkillType.Lightning] = true, [SkillType.Duration] = true, [SkillType.Nova] = true, [SkillType.Cooldown] = true, [SkillType.CreatesGroundEffect] = true, [SkillType.AttackInPlace] = true, },
	weaponTypes = swordWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ damage = 2.88, mana = 54, attackSpeed = -35, cooldown = 6 }),
	statSets = {
		[1] = {
			label = "Nova",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				attack = true,
				area = true,
				duration = true,
			},
			constantStats = {
				{ "active_skill_base_physical_damage_%_to_convert_to_lightning", 100 },
				{ "active_skill_base_area_of_effect_radius", 30 },
				{ "base_skill_effect_duration", 4000 },
			},
			stats = {
				"is_area_damage",
				"base_skill_show_average_damage_instead_of_dps",
			},
			levels = statSetLevels(),
		},
	},
}

-----------------------------------------------------------------------------------------------------------------------
-- PREVIEW Shadow skills: traps and daggers (PoE2 1.0, ExileCon 2026 Day 1 reveal and the Act 5 demo)
--
-- Hand-built from the level 13 gem tooltips transcribed in poe2extractor
-- extractions/shadow_exilecon_day1/abilities.md. Every number a tooltip showed is reproduced exactly; other gem
-- levels follow the shared attack-gem curves above. A tooltip only ever shows the stat lines of its selected tab, so
-- the other tabs (Throw, Stealth, Explosion, Backstab, ...) and the skills that were only hovered on the skill bar
-- exist here as numberless parts: listed, but disabled with a "Preview:" reason. Nothing is invented.
--
-- Trap skills are Attacks that need a Trap weapon. Their Throw tab was never opened, so the throwing speed is not
-- known from a tooltip: the skill bar shows Attack Time 0.45 s for a 1.70 attacks per second trap with 8% increased
-- Attack Speed on the gloves, which is 120% of base. That inference is used and is the one number here not read off
-- a tooltip line.
-----------------------------------------------------------------------------------------------------------------------
local trapWeaponTypes = { ["TrapTool"] = true }
local daggerWeaponTypes = { ["Dagger"] = true }
local TRAP_THROW_SPEED = 20

local function levelsWithUses(spec)
	local levels = gemLevels(spec)
	if spec.uses then
		for _, entry in ipairs(levels) do
			entry.storedUses = spec.uses
		end
	end
	return levels
end

local function statSet(label, baseFlags, damage, constantStats, stats, baseMods)
	return {
		label = label,
		incrementalEffectiveness = 0.054999999701977,
		statDescriptionScope = "skill_stat_descriptions",
		baseFlags = baseFlags,
		baseMods = baseMods,
		constantStats = constantStats or { },
		stats = stats or { },
		levels = statSetLevels(damage),
	}
end

-- def: id, name, description, types, levels spec, statSets
local function trapSkill(def)
	local skillTypes = { [SkillType.Attack] = true, [SkillType.Area] = true, [SkillType.Trapped] = true, [SkillType.Triggerable] = true, [SkillType.Cooldown] = true, [SkillType.Hazard] = true, }
	for _, skillType in ipairs(def.types or { }) do
		skillTypes[skillType] = true
	end
	for _, set in ipairs(def.statSets) do
		-- thrown with the trap weapon's attack time, not the fixed throwing time older trap code assumes
		set.baseMods = set.baseMods or { }
		table.insert(set.baseMods, skill("trapThrowIsAttack", true))
	end
	table.insert(def.statSets, unknownStatSet("Throw", { attack = true, trap = true }))
	def.spec.attackSpeed = def.spec.attackSpeed or TRAP_THROW_SPEED
	skills[def.id] = {
		name = def.name,
		baseTypeName = def.name,
		color = 2,
		description = def.description,
		skillTypes = skillTypes,
		weaponTypes = trapWeaponTypes,
		castTime = 1,
		qualityStats = { },
		altQualityStats = { },
		levels = levelsWithUses(def.spec),
		statSets = def.statSets,
	}
end

local function daggerSkill(def)
	local skillTypes = { [SkillType.Attack] = true, }
	for _, skillType in ipairs(def.types or { }) do
		skillTypes[skillType] = true
	end
	skills[def.id] = {
		name = def.name,
		baseTypeName = def.name,
		fromItem = def.fromItem,
		color = def.color or 2,
		description = def.description,
		skillTypes = skillTypes,
		weaponTypes = def.weaponTypes or daggerWeaponTypes,
		castTime = def.castTime or 1,
		qualityStats = { },
		altQualityStats = { },
		levels = levelsWithUses(def.spec),
		statSets = def.statSets,
	}
end

local trapFlags = { attack = true, area = true, trap = true }

-- Fire Trap: Level 13, Cost 38 Mana, Cooldown 6.00s (2 uses), Attack Damage 352%
trapSkill({
	id = "FireTrapPlayer", name = "Fire Trap", types = { SkillType.Fire, SkillType.Detonator },
	description = "Throw a Trap that deals Fire damage when Triggered and is particularly effective at Igniting targets.",
	spec = { damage = 3.52, mana = 38, cooldown = 6, uses = 2 },
	statSets = {
		statSet("Fire Trap", trapFlags, nil, {
			{ "active_skill_base_physical_damage_%_to_convert_to_fire", 100 },
			{ "active_skill_ignite_chance_+%_final", 400 },
			{ "active_skill_ignite_effect_+%_final", 100 },
			{ "active_skill_base_area_of_effect_radius", 24 },
		}, { "is_area_damage" }),
	},
})

-- Electrocution Trap: Level 13, Cost 31 Mana, Cooldown 4.00s (3 uses), Attack Damage 141%
trapSkill({
	id = "ElectrocutionTrapPlayer", name = "Electrocution Trap", types = { SkillType.Lightning },
	description = "Throw a Trap that discharges a blast of electricity when Triggered, Electrocuting targets caught in the blast. Any Impale on targets Hit is Electrified, causing it to deal extra Lightning damage and also Electrocute when Extracted.",
	spec = { damage = 1.41, mana = 31, cooldown = 4, uses = 3 },
	statSets = {
		statSet("Electrocution Trap", trapFlags, nil, {
			{ "active_skill_base_physical_damage_%_to_convert_to_lightning", 100 },
			{ "active_skill_electrocutes_as_though_dealt_damage_+%_final", 100 },
			{ "active_skill_base_area_of_effect_radius", 24 },
		}, { "is_area_damage", "base_lightning_damage_can_electrocute", "never_shock" }, { skill("electrifiesImpales", true) }),
	},
})

-- Concussive Trap: Level 13, Cost 33 Mana, Cooldown 6.00s (3 uses); Shockwave: Attack Damage 188%
trapSkill({
	id = "ConcussiveTrapPlayer", name = "Concussive Trap", types = { SkillType.Duration },
	description = "Throw a Trap that emits a forceful blast wave when Triggered, causing significant Heavy Stun buildup. Frozen targets Hit have their icy coating shattered into an explosion, Ignited targets release a cone of embers that Spread the Ignite as Ignited Ground, and any gas clouds in the area are expanded.",
	spec = { damage = 1.88, mana = 33, cooldown = 6, uses = 3 },
	statSets = {
		statSet("Shockwave", trapFlags, nil, {
			{ "active_skill_hit_damage_stun_multiplier_+%_final", 500 },
			{ "active_skill_base_area_of_effect_radius", 32 },
		}, { "is_area_damage", "global_knockback" }),
		unknownStatSet("Icy Blast", { attack = true, area = true, trap = true }),
		unknownStatSet("Embers", { attack = true, area = true, trap = true }),
	},
})

-- Poison Trap: Level 13, Cost 24 Mana, Cooldown 3.00s (3 uses); Gas Cloud: Attack Damage 474%, radius 1.6 m, 8 seconds
-- "Does not Hit, but inflicts Necrotic Poison on targets as though Hitting them": PoB has no hitless Poison, so the
-- cloud is a Hit that always Poisons. Read the Poison numbers, not the Hit.
trapSkill({
	id = "PoisonTrapPlayer", name = "Poison Trap", types = { SkillType.Fire, SkillType.Chaos, SkillType.Duration },
	description = "Throw a Trap that spews Poisonous gas when Triggered. The cloud will detonate if hit by a Detonator skill or Ignited Ground, creating a fiery explosion. (Preview: the Gas Cloud does not Hit; it inflicts Necrotic Poison as though Hitting. PoB shows it as a Hit that always Poisons, so only its Poison numbers are meaningful. Gains 10% more Radius per second up to 40%: not modelled.)",
	spec = { damage = 4.74, mana = 24, cooldown = 3, uses = 3 },
	statSets = {
		statSet("Gas Cloud", { attack = true, area = true, trap = true, duration = true }, nil, {
			{ "active_skill_base_area_of_effect_radius", 16 },
			{ "base_skill_effect_duration", 8000 },
		}, { "is_area_damage" }, { mod("PoisonChance", "BASE", 100), skill("gasCloudPoison", true) }),
		unknownStatSet("Explosion", { attack = true, area = true, trap = true }),
	},
})

-- Shrapnel Trap, the basic attack every trap weapon grants. Level 1 tooltip (Day 2 design talk): Cost 0 Mana, Cooldown
-- 3.00s (4 uses), Attack Damage 50%. Other levels follow the shared curve from that level 1 value.
trapSkill({
	id = "ShrapnelTrapPlayer", name = "Shrapnel Trap", types = { SkillType.Physical },
	description = "Throw a Trap that sprays shards of metal when Triggered, damaging and Impaling nearby enemies. (Preview: Impales 3 times on Hit. Seen at level 1 only.)",
	spec = { damage = 0.50 / damageCurve[1], mana = 0, cooldown = 3, uses = 4 },
	statSets = {
		statSet("Shrapnel Trap", trapFlags, nil, {
			{ "active_skill_impale_magnitude_+%_final", 200 },
			{ "active_skill_base_area_of_effect_radius", 18 },
		}, { "is_area_damage" }, { mod("ImpaleChance", "BASE", 100), skill("impalesPerHit", 3) }),
	},
})
skills["ShrapnelTrapPlayer"].fromItem = true

-- Seen on the skill bar only: no tags, level or stat lines
for _, def in ipairs({
	{ "FreezingTrapPlayer", "Freezing Trap", "Throw a Trap with very high Freeze potential which creates Ice Fragments when Extracting Impale. (Preview: only the skill bar tooltip was shown: Cost 49 Mana with supports, Cooldown Time 4 s.)", { "Freezing Trap", "Ice Fragments" } },
	{ "ClusterTrapPlayer", "Cluster Trap", "Throw a Trap that fires a mass of small bomb Projectiles. (Preview: only the skill bar tooltip was shown: Cost 60 Mana with supports, Cooldown Time 5.93 s, 2 uses.)", { "Cluster Trap" } },
	{ "NullTrapPlayer", "Null Trap", "Throws a Trap that inflicts Engulfs in Darkness when Triggered. (Preview: only the skill bar tooltip was shown: Cost 34 Mana with supports, Cooldown Time 2.86 s, 2 uses.)", { "Null Trap", "Engulf in Darkness" } },
}) do
	local sets = { }
	for _, label in ipairs(def[4]) do
		table.insert(sets, unknownStatSet(label, { attack = true, area = true, trap = true }))
	end
	skills[def[1]] = {
		name = def[2], baseTypeName = def[2], fromItem = def[5], color = 2, description = def[3],
		skillTypes = { [SkillType.Attack] = true, [SkillType.Area] = true, [SkillType.Trapped] = true, [SkillType.Hazard] = true, },
		weaponTypes = trapWeaponTypes, castTime = 1, qualityStats = { }, altQualityStats = { },
		levels = gemLevels({ mana = 0 }), statSets = sets,
	}
end

-- Ethereal Knives: Level 13, Cost 20 Mana, Attack Speed 75% of base, Attack Damage 66%
daggerSkill({
	id = "EtherealKnivesPlayer", name = "Ethereal Knives", types = { SkillType.Projectile, SkillType.Physical, SkillType.Chaos, SkillType.RangedAttack },
	description = "Flip backwards and throw a fan of daggers, multiple of which can Hit the same target, damaging and Impaling them. Using this Skill from Stealth does not break Stealth or backflip, and throws spectral knives in a tighter spread. The spectral knives do not Hit targets or deal damage, but inflict powerful Spectral Impales.",
	spec = { damage = 0.66, mana = 20, attackSpeed = -25 },
	statSets = {
		statSet("Standard", { attack = true, projectile = true }, nil, {
			{ "base_number_of_projectiles", 11 },
			{ "active_skill_impale_magnitude_+%_final", 250 },
		}, { }, {
			mod("ProjectileCount", "MORE", 35, 0, 0, { type = "Condition", var = "DualWielding" }),
			mod("ImpaleChance", "BASE", 100),
		}),
		unknownStatSet("Stealth", { attack = true, projectile = true }),
	},
})

-- Pestilent Volley: Level 13, Cost 38 Mana, Attack Speed 75% of base, Attack Damage 44%
daggerSkill({
	id = "PestilentVolleyPlayer", name = "Pestilent Volley", types = { SkillType.Area, SkillType.Projectile, SkillType.Chaos, SkillType.Duration, SkillType.RangedAttack },
	description = "Jump back and throw multiple knives, which stick into their target or terrain and explode after a short delay. Knives lodged in a Poisoned enemy create a Gas Cloud in the same area, Spreading the largest active Poison affecting the enemy the knife lodged in. The cloud will detonate if hit by a Detonator skill or Ignited Ground, creating a fiery explosion. (Preview: Detonation Time is 0.6 seconds; explosion radius is 0.6 metres, +1 metre if lodged in a Poisoned target.)",
	spec = { damage = 0.44, mana = 38, attackSpeed = -25 },
	statSets = {
		statSet("Projectiles", { attack = true, projectile = true, area = true }, nil, {
			{ "base_number_of_projectiles", 6 },
			{ "active_skill_base_area_of_effect_radius", 6 },
		}, { "is_area_damage" }, { flag("CannotChain") }),
		unknownStatSet("Gas Cloud", { attack = true, area = true, duration = true }),
		unknownStatSet("Explosion", { attack = true, area = true }),
	},
})

-- Blade Vortex: Level 13, Cost 15.3 Mana per second, Attack Speed 160% of base, Attack Damage 25%
daggerSkill({
	id = "BladeVortexPlayer", name = "Blade Vortex", types = { SkillType.Area, SkillType.Physical, SkillType.Duration, SkillType.Channel },
	description = "Channel to periodically Extract Impales from targets in a large radius around you, creating blades that are pulled into orbit around you. These blades disintegrate after Hitting enemies a fixed number of times, but continue orbiting if you stop Channelling. Your weapon also orbits you as a blade while Channelling, but returns to your hand when you stop. (Preview, from poe2db: Blade Plunge Hits one Impaled target per Attack time to create a blade, or removes an Impale from a Corpse if no target was Hit, and cannot Impale. Other modifiers to Attack speed also affect its cost. Blades cannot inflict or Extract Impale: radius 0.7 metres, orbit radius 1.5 metres, one orbit every 0.67 seconds, maximum 50 non-weapon blades, which disintegrate after 5 Hits. Enhanced Blades: blades Extracted from Poisoned targets Poison on Hit with 500% more Magnitude; Spectral blades Gain 100% of damage as Chaos; Electrified blades Gain 50% as Lightning, which Contributes to Electrocution Buildup. Blades deal 100% more damage for each additional Impale Extracted to create them; one Impale per blade is assumed. Attack Damage was seen as 15% at level 11 and 25% at level 13, and the Dual Wielding speed as 30% and 40%: other levels continue that straight line.)",
	spec = { damage = 0.25, manaPerSecond = 15.3, attackSpeed = 60 },
	statSets = {
		statSet("Blade Plunge", { attack = true, area = true }, nil, {
			{ "active_skill_base_area_of_effect_radius", 60 },
		}, { "active_skill_attack_speed_+%_final_while_dual_wielding", "is_area_damage", "attack_speed_modifiers_apply_to_over_time_cost" }),
		unknownStatSet("Blades", { attack = true, area = true }),
		unknownStatSet("Poisoned Blades", { attack = true, area = true }),
		unknownStatSet("Spectral Blades", { attack = true, area = true }),
		unknownStatSet("Electrified Blades", { attack = true, area = true }),
	},
})

do
	-- Blade Vortex does not follow the shared damage curve: two levels were seen, and the rest continue their line
	local vortex = skills["BladeVortexPlayer"]
	for level = 1, 40 do
		vortex.levels[level].baseMultiplier = roundTo(math.max(0.05, 0.25 + 0.05 * (level - 13)), 2)
		vortex.statSets[1].levels[level][1] = math.max(0, 40 + 5 * (level - 13))
	end
end

-- Blade of Night: Level 13, Cost 23 Mana, Attack Speed 80% of base, Attack Damage 144%
daggerSkill({
	id = "BladeOfNightPlayer", name = "Blade of Night", types = { SkillType.Area, SkillType.Melee, SkillType.MeleeSingleTarget, SkillType.Duration },
	description = "Cleave with your dagger, Triggering Engulf in Darkness on enemies Hit. When Ambushing, dash to your target and Hit all enemies within a wide swathe.",
	spec = { damage = 1.44, mana = 23, attackSpeed = -20 },
	statSets = {
		statSet("Normal Strikes", { attack = true, melee = true, area = true }, nil, {
			{ "active_skill_attack_speed_+%_final_while_dual_wielding", 30 },
		}, { "is_area_damage" }, { mod("MeleeWeaponRange", "BASE", 5) }),
		unknownStatSet("Ambushing", { attack = true, melee = true, area = true }),
		unknownStatSet("Engulf in Darkness", { attack = true, area = true, duration = true }),
	},
})

-- Shadow Extraction: Level 13, Cost 46 Mana, Attack Speed 55% of base, Attack Damage 122%
-- "Spin forward, Hitting targets around you twice": two Hits per use. "Performs an additional main hand Hit while Dual
-- Wielding" and the Shades ("Shades have 64% of your maximum Life") are not modelled.
daggerSkill({
	id = "ShadowExtractionPlayer", name = "Shadow Extraction", types = { SkillType.Area, SkillType.Melee, SkillType.MeleeSingleTarget },
	description = "Spin forward, Hitting targets around you twice. Hitting an enemy that is Engulfed in Darkness Consumes the Debuff, manifesting a Shade that backstabs the enemy. (Preview: the two Hits are counted; the additional main hand Hit while Dual Wielding and the Shades, which have 64% of your maximum Life, are not.)",
	spec = { damage = 1.22, mana = 46, attackSpeed = -45 },
	statSets = {
		statSet("Shadow Extraction", { attack = true, melee = true, area = true }, nil, { }, { "is_area_damage" }, { skill("dpsMultiplier", 2) }),
		unknownStatSet("Backstab", { attack = true, melee = true }),
	},
})

-- Parry with a Dagger (Act 5 demo): Level 13, Attack Time 0.75s, Attack Damage 62%, no cost. The exported Parry (buckler)
-- owns the name, so this is a separate gem.
daggerSkill({
	id = "DaggerParryPlayer", name = "Dagger Parry", types = { SkillType.Area, SkillType.Melee, SkillType.Physical, SkillType.Duration, SkillType.Channel },
	description = "Ready your Dagger to parry the next Hit you would take, Blocking the Hit and retaliating with a quick sweep that leaves enemies off balance, causing them to take massively increased Attack damage for a short duration. Parrying causes you to accumulate Heavy Stun buildup. You cannot Evade a Hit you could parry, but Evasion instead grants an equal chance to avoid this Heavy Stun buildup. (Preview: in the Act 5 demo this is the Parry gem itself, with \"Requires: Dagger\". Can Block Damage from enemies within 1 metre, Projectile Damage within 1.5 metres.)",
	castTime = 0.75,
	spec = { damage = 0.62, mana = 0 },
	statSets = {
		statSet("Parry", { attack = true, melee = true, area = true }, nil, {
			{ "active_skill_hit_damage_stun_multiplier_+%_final", 400 },
		}, { "is_area_damage" }, { flag("CannotBeEvaded") }),
	},
})

-- Dagger Stab, the default dagger attack (skill bar tooltip only). Default attacks deal 100% at level 1 and follow the
-- shared curve, as Mace Strike and Spear Stab do.
for _, def in ipairs({ { "MeleeDaggerPlayer", false }, { "MeleeDaggerDaggerPlayer", true } }) do
	local skillTypes = { SkillType.Melee, SkillType.MeleeSingleTarget }
	local constantStats, stats = { { "melee_conditional_step_distance", 10 } }, { }
	if def[2] then
		table.insert(skillTypes, SkillType.DualWieldOnly)
		table.insert(constantStats, { "active_skill_attack_speed_+%_final_while_dual_wielding", -30 })
		table.insert(stats, "skill_double_hits_when_dual_wielding")
	end
	daggerSkill({
		id = def[1], name = "Dagger Stab", fromItem = true, color = 4, types = skillTypes,
		description = def[2] and "Strike quickly with your Daggers. When Ambushing, dash to your target. (Preview: only the skill bar tooltip was shown. 100% of base damage at level 1 like every default attack, and the dual wield behaviour of the other default attacks, are assumed.)"
			or "Strike quickly with your Dagger. When Ambushing, dash to your target. (Preview: only the skill bar tooltip was shown. 100% of base damage at level 1 is assumed, like every default attack.)",
		spec = { damage = 2.22, mana = 0 },
		statSets = {
			statSet("Dagger Stab", { attack = true, melee = true }, nil, constantStats, stats),
			unknownStatSet("Ambushing", { attack = true, melee = true }),
		},
	})
end

-- Seen on the skill bar or by name only
for _, def in ipairs({
	{ "ViperStrikePlayer", "Viper Strike", "Dash forward and perform a Poisonous stab that Empowers subsequent Attacks when used from Stealth. (Preview: only the skill bar tooltip was shown: Cost 34 Mana and Attack Time 0.52 s on the demo character.)", { "Viper Strike", "Virulent Burst" }, { attack = true, melee = true } },
}) do
	local sets = { }
	for _, label in ipairs(def[4]) do
		table.insert(sets, unknownStatSet(label, def[5]))
	end
	daggerSkill({ id = def[1], name = def[2], description = def[3], types = { SkillType.Melee }, spec = { mana = 0 }, statSets = sets })
end

-- Shroud. Level 1 tooltip (Day 2 design talk): Cost 12 Mana, Cooldown 8.00s, Attack Speed 80% of base, Attack Damage 30%
daggerSkill({
	id = "ShroudPlayer", name = "Shroud", types = { SkillType.Area, SkillType.Melee, SkillType.Duration, SkillType.Cooldown },
	description = "Cloak yourself in shadow, dash in the target direction and enter Stealth, Triggering a Shade to appear at your previous location. Targets near the Shade take minor damage and are Blinded, and Unique monsters are Blinded in a much larger radius. This Skill can be used while using other Skills to interrupt them. (Preview: seen at level 1 only. Blinds Unique monsters within 8 metres. While not in Stealth, killing an enemy resets this Skill's Cooldown. Shades have 25 maximum Life at level 1.)",
	spec = { damage = 0.30 / damageCurve[1], mana = 12 / costCurve[1], attackSpeed = -20, cooldown = 8 },
	statSets = {
		statSet("Shroud", { attack = true, melee = true, area = true }, nil, {
			{ "active_skill_hit_damage_stun_multiplier_+%_final", 300 },
			{ "active_skill_base_area_of_effect_radius", 25 },
		}, { "is_area_damage" }, { flag("CannotBeEvaded") }),
		unknownStatSet("Shade", { attack = true, melee = true }),
	},
})

-- Shadow Assault: Level 13, Cost 17 Mana, Attack Speed 110% of base, Attack Damage 78% (Day 1 creator demo)
daggerSkill({
	id = "ShadowAssaultPlayer", name = "Shadow Assault", types = { SkillType.Area, SkillType.Melee, SkillType.MeleeSingleTarget },
	description = "Strike rapidly three times, with the Final Strike creating a Shade that dashes through enemies, and causing any other Shades you have to teleport to the target and repeat the dash. When Ambushing, dash to the target and immediately perform the Final Strike. (Preview: first and third Attack Hit separately with both weapons while Dual Wielding. Shades have 641 maximum Life at level 13.)",
	spec = { damage = 0.78, mana = 17, attackSpeed = 10 },
	statSets = {
		statSet("Shadow Assault", { attack = true, melee = true, area = true }, nil, { }, { "is_area_damage" }),
		unknownStatSet("Shade Dash", { attack = true, melee = true, area = true }),
	},
})

-- Duplicity. Level 9 tooltip (Day 2 design talk): Attack Damage 125%, no Cost line, "Requires: Dagger & Parrying Shield, Dual Daggers"
daggerSkill({
	id = "DuplicityPlayer", name = "Duplicity", types = { SkillType.Area, SkillType.Melee, SkillType.Duration, SkillType.Channel },
	description = "Prepare yourself to bait an attack and take advantage. The next time a nearby enemy would Hit you, Trigger Engulf in Darkness on them and other enemies in the vicinity, and teleport behind them in Stealth, leaving a Shade in your position to take the Hit instead and retaliate. Avoiding damage in this way causes you to accumulate Heavy Stun buildup, and none of this Skill's other effects will occur if the Hit Heavy Stuns you. (Preview: seen at level 9 only. Requires a Dagger and a Parrying Shield, or two Daggers. Can Block Damage from enemies within 2 metres, Projectile Damage within 4 metres. Shades have 327 maximum Life at level 9. Engulfs targets within 2.5 metres.)",
	spec = { damage = 1.25 / damageCurve[9], mana = 0 },
	statSets = {
		statSet("Duplicity", { attack = true, melee = true, area = true }, nil, { }, { "is_area_damage" }),
		unknownStatSet("Engulf in Darkness", { attack = true, area = true, duration = true }),
	},
})

-- Nightmare: Level 13, Cost 68 Mana (Day 2 design talk). No damage line on its own tab.
daggerSkill({
	id = "NightmarePlayer", name = "Nightmare", types = { SkillType.Area, SkillType.Melee, SkillType.Duration },
	description = "Build Glory by creating Shades. When you have maximum Glory, invoke unspeakable powers to create a new Shade, then transform all of your Shades into invulnerable creatures of nightmare. These demonic shades act on their own and no longer copy your Skills, but can move and Attack freely until the energy animating them expires. (Preview: Generate 13 Glory for each Shade you create. Requires 100 Glory to use. Demon Shade duration is 20 seconds.)",
	spec = { mana = 68 },
	statSets = {
		unknownStatSet("Nightmare", { attack = true, melee = true, area = true }),
		unknownStatSet("Shade Whip", { attack = true, melee = true, area = true }),
	},
})

-- Eclipse: Level 13, Cost 57 Mana, Cast Time 0.75s. A buff with no damage of its own.
skills["EclipsePlayer"] = {
	name = "Eclipse",
	baseTypeName = "Eclipse",
	color = 2,
	description = "Build Glory by gaining Darkness. When you have maximum Glory, you may entreat Prospero for aid, binding your Shades to your will. While the Skill lasts, every Attack you make counts as being used from Stealth and your Shades cannot expire. However, your Darkness drains at an accelerating rate, and the Skill ends when you run out. (Preview: Requires 100 Glory to use. After the first 4 seconds, drains 6 Darkness per second, increasing by 40% each second. Stealth, Darkness and Shades are not modelled.)",
	skillTypes = { [SkillType.Spell] = true, [SkillType.Buff] = true, },
	castTime = 0.75,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ mana = 57 }),
	statSets = {
		[1] = {
			label = "Eclipse",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = { spell = true, },
			constantStats = { },
			stats = { },
			levels = statSetLevels(),
		},
	},
}

-- Named in the footage without any tooltip: Skills panel rows of the Act 5 demo, or a support's list of skills
for _, def in ipairs({
	{ "ScrapCollectorPlayer", "Scrap Collector", "(Preview: only its Skills panel row and buff icon were shown. Buff: \"Chance to create Scrap Part Remnants when your Traps and Grenades detonate.\")" },
	{ "ContingencyPlanPlayer", "Contingency Plan", "(Preview: only its row in the Skills panel of the Act 5 demo was shown. No tooltip.)" },
	{ "DetonatePlayer", "Detonate", "Trigger all of your placed Traps, causing them to detonate in the order in which you placed them with more damage and area of effect. If you use this Skill from Stealth, all of the detonations count as Ambushing, and gain damage from your Darkness. (Preview: seen at level 9: Requires a Trap, Has no Sockets, Traps Triggered have 26% more area of effect. The damage it adds was not shown.)" },
	{ "GrimBargainPlayer", "Grim Bargain", "You've made a dark deal with Prospero. While active, you gain Darkness on Critical Hit and your Darkness is more powerful. (Preview: seen at level 8: Reservation 60 Spirit, Gain 5 Darkness on Critical Hit, Skills that consume Darkness count as consuming 10% increased amount of Darkness. Darkness is not modelled.)" },
	{ "GhostDancePlayer", "Ghost Dance", "(Preview: named only in a support gem's list of skills it cannot support. No tooltip.)" },
}) do
	skills[def[1]] = {
		name = def[2], baseTypeName = def[2], color = 2, description = def[3],
		skillTypes = { [SkillType.Buff] = true, }, castTime = 1, qualityStats = { }, altQualityStats = { },
		levels = gemLevels({ mana = 0 }),
		statSets = { unknownStatSet(def[2], { }) },
	}
end

-----------------------------------------------------------------------------------------------------------------------
-- ESTIMATES. The skills below were on screen without stat lines (a skill bar hover, a Skills panel row, or a name).
-- So that they can be used and compared, they replace the numberless placeholders above with best guesses, each one
-- derived from something that was on screen and labelled "Estimate" in its description:
--   cooldowns  the skill bar shows the character's cooldown; the same character's traps with a known gem cooldown give
--              the ratio (Day 1 reveal: Fire Trap 6.00s shows 4 s, Shrapnel Trap 3.00s shows 2 s, so 1.5)
--   costs      the skill bar shows the cost with supports; about 1.5 times the gem's on the skills where both are known
--   damage     the Act 5 demo's Skills panel shows one damage number per skill at level 14; Electrocution Trap, whose
--              Attack Damage is known (141% at level 13), reads 873 there
--   speed      the skill bar's Attack Time against the same character's skills with a known Attack Speed
-- Parts with nothing at all to go on (Ice Fragments, Virulent Burst, Shade Whip) stay disabled.
-----------------------------------------------------------------------------------------------------------------------
local EST = " (Estimate, not from a tooltip: "

-- Freezing Trap: skill bar 4 s cooldown and 49 Mana on the Day 1 character (so about 6.00s and 33); badge shows 2 uses;
-- Act 5 demo panel DMG 874 beside Electrocution Trap's 873, so the same 141%. Cold conversion is assumed from its name.
trapSkill({
	id = "FreezingTrapPlayer", name = "Freezing Trap", types = { SkillType.Cold },
	description = "Throw a Trap with very high Freeze potential which creates Ice Fragments when Extracting Impale." .. EST .. "only the skill bar tooltip was shown. Attack Damage 141% at level 13 because the Act 5 demo's Skills panel shows it level with Electrocution Trap; Cooldown 6.00s with 2 uses and Cost 33 Mana from the skill bar; all Physical damage converted to Cold is assumed. Its Freeze bonus is unknown and not included.)",
	spec = { damage = 1.41, mana = 33, cooldown = 6, uses = 2 },
	statSets = {
		statSet("Freezing Trap", trapFlags, nil, {
			{ "active_skill_base_physical_damage_%_to_convert_to_cold", 100 },
		}, { "is_area_damage" }),
		unknownStatSet("Ice Fragments", { attack = true, area = true, trap = true }),
	},
})

-- Cluster Trap: skill bar 5.93 s cooldown (2 uses) and 60 Mana on the creator-demo character, whose Electrocution Trap
-- (4.00s) shows 2.96 s, so about 8.00s and 40; Act 5 demo panel DMG 1,307 against Electrocution Trap's 873.
trapSkill({
	id = "ClusterTrapPlayer", name = "Cluster Trap", types = { SkillType.Projectile },
	description = "Throw a Trap that fires a mass of small bomb Projectiles." .. EST .. "only the skill bar tooltip was shown. Attack Damage 211% at level 13 is the whole trap, scaled from the Act 5 demo's Skills panel (1,307 against Electrocution Trap's 873 at 141%); how that splits between bombs is unknown. Cooldown 8.00s with 2 uses and Cost 40 Mana from the skill bar.)",
	spec = { damage = 2.11, mana = 40, cooldown = 8, uses = 2 },
	statSets = {
		statSet("Cluster Trap", trapFlags, nil, { }, { "is_area_damage" }),
	},
})

-- Skills with no damage of their own that anything on screen points to: usable, with their known costs and text
local function utilitySkill(def)
	local entryLevels = gemLevels({ mana = def.mana or 0, cooldown = def.cooldown })
	for _, entry in ipairs(entryLevels) do
		entry.storedUses = def.uses or entry.storedUses
		entry.spiritReservationFlat = def.spirit
		if def.spirit then
			entry.cost = nil
		end
	end
	local skillTypes = { }
	for _, skillType in ipairs(def.types) do
		skillTypes[skillType] = true
	end
	local sets = { {
		label = def.name,
		incrementalEffectiveness = 0.054999999701977,
		statDescriptionScope = "skill_stat_descriptions",
		baseFlags = { },
		constantStats = { },
		stats = { },
		levels = statSetLevels(),
	} }
	for _, label in ipairs(def.unknown or { }) do
		table.insert(sets, unknownStatSet(label, { attack = true, area = true }))
	end
	skills[def.id] = {
		name = def.name, baseTypeName = def.name, color = 2, description = def.description,
		skillTypes = skillTypes, weaponTypes = def.weaponTypes, castTime = def.castTime or 1,
		qualityStats = { }, altQualityStats = { }, levels = entryLevels, statSets = sets,
	}
end

utilitySkill({
	id = "NullTrapPlayer", name = "Null Trap", types = { SkillType.Trapped, SkillType.Cooldown, SkillType.Hazard, SkillType.Area }, weaponTypes = trapWeaponTypes,
	mana = 23, cooldown = 4, uses = 2, unknown = { "Engulf in Darkness" },
	description = "Throws a Trap that inflicts Engulfs in Darkness when Triggered." .. EST .. "only the skill bar tooltip was shown: 34 Mana and a 2.86 s cooldown with 2 uses on the demo character, so about 23 Mana and 4.00s on the gem. No damage was shown or said for it; on stream it is described as another way to apply Darkness.)",
})
utilitySkill({
	id = "NightmarePlayer", name = "Nightmare", types = { SkillType.Duration, SkillType.Area }, weaponTypes = daggerWeaponTypes, mana = 68, unknown = { "Shade Whip" },
	description = "Build Glory by creating Shades. When you have maximum Glory, invoke unspeakable powers to create a new Shade, then transform all of your Shades into invulnerable creatures of nightmare. These demonic shades act on their own and no longer copy your Skills, but can move and Attack freely until the energy animating them expires. (Preview: Level 13, Cost 68 Mana, Requires Dagger. Generate 13 Glory for each Shade you create. Requires 100 Glory to use. Demon Shade duration is 20 seconds. The Shade Whip tab was not opened, so the demon Shades' damage is unknown.)",
})
utilitySkill({
	id = "DetonatePlayer", name = "Detonate", types = { SkillType.Detonator }, weaponTypes = trapWeaponTypes,
	description = "Trigger all of your placed Traps, causing them to detonate in the order in which you placed them with more damage and area of effect. If you use this Skill from Stealth, all of the detonations count as Ambushing, and gain damage from your Darkness. (Preview: seen at level 9: Requires a Trap, Has no Sockets, Traps Triggered have 26% more area of effect. How much more damage was not shown.)",
})
utilitySkill({
	id = "GrimBargainPlayer", name = "Grim Bargain", types = { SkillType.Buff, SkillType.Persistent, SkillType.HasReservation }, spirit = 60,
	description = "You've made a dark deal with Prospero. While active, you gain Darkness on Critical Hit and your Darkness is more powerful. (Preview: seen at level 8: Reservation 60 Spirit, Gain 5 Darkness on Critical Hit, Skills that consume Darkness count as consuming 10% increased amount of Darkness. Darkness is not modelled, so this only reserves Spirit.)",
})
utilitySkill({
	id = "ScrapCollectorPlayer", name = "Scrap Collector", types = { SkillType.Buff },
	description = "Chance to create Scrap Part Remnants when your Traps and Grenades detonate. (Preview: this is the text of its buff icon in the Act 5 demo; the gem itself was only seen as a Skills panel row, level 12 with 3 supports. No numbers were shown.)",
})
utilitySkill({
	id = "ContingencyPlanPlayer", name = "Contingency Plan", types = { SkillType.Buff },
	description = "(Preview: only its row in the Skills panel of the Act 5 demo was shown, level 13 with 2 supports and no damage number. What it does was not shown or said.)",
})
utilitySkill({
	id = "GhostDancePlayer", name = "Ghost Dance", types = { SkillType.Buff },
	description = "(Preview: named only in support gems' lists of skills they cannot support. What it does was not shown or said.)",
})

-- Viper Strike: skill bar 34 Mana and Attack Time 0.52 s on the Day 1 character, whose skills with a known Attack Speed
-- put 100% of base at 0.435 s (Ethereal Knives 75% shows 0.58 s, Shadow Extraction 55% shows 0.79 s): about 85% of base.
-- Nothing on screen gives its damage; 130% is a guess in line with the other single dagger strikes at that speed
-- (Blade of Night 144% at 80%, Shadow Assault 78% at 110%).
daggerSkill({
	id = "ViperStrikePlayer", name = "Viper Strike", types = { SkillType.Melee, SkillType.MeleeSingleTarget, SkillType.Chaos },
	description = "Dash forward and perform a Poisonous stab that Empowers subsequent Attacks when used from Stealth." .. EST .. "only the skill bar tooltip was shown. Attack Speed 85% of base and Cost 23 Mana are worked out from the skill bar; Attack Damage 130% at level 13 is a guess from the other dagger strikes, with nothing on screen behind it. It is assumed to always Poison. Said on stream: from Stealth it coats your blade in poison so follow-up strikes cause small poison explosions, which is the Virulent Burst part and is not included.)",
	spec = { damage = 1.30, mana = 23, attackSpeed = -15 },
	statSets = {
		statSet("Viper Strike", { attack = true, melee = true }, nil, { }, { }, { mod("PoisonChance", "BASE", 100) }),
		unknownStatSet("Virulent Burst", { attack = true, melee = true, area = true }),
	},
})

-----------------------------------------------------------------------------------------------------------------------
-- The unopened tabs. A tooltip only shows the stat lines of its selected tab, so the other tabs of the Shadow skills
-- were listed above without numbers. To leave no part of a skill unusable they are resolved here by what the tooltips
-- do say, and each skill's description names the parts this applies to:
--   no damage    parts the description gives no Hit to: the Throw of a trap, Engulf in Darkness (a Debuff), a Shade being
--                created, and Ethereal Knives from Stealth ("do not Hit targets or deal damage")
--   same damage  every other part uses the skill's own Attack Damage. The tooltip header (or the one open tab) is the
--                only damage figure a skill shows, and a tab that differed would say so; that was never seen, so this
--                is an assumption, marked "estimate" on the part's label.
-----------------------------------------------------------------------------------------------------------------------
local noDamageParts = { ["Throw"] = true, ["Engulf in Darkness"] = true, ["Shade"] = true, ["Stealth"] = true }
for _, id in ipairs({
	"FireTrapPlayer", "ElectrocutionTrapPlayer", "ConcussiveTrapPlayer", "PoisonTrapPlayer", "ShrapnelTrapPlayer", "FreezingTrapPlayer", "ClusterTrapPlayer", "NullTrapPlayer",
	"EtherealKnivesPlayer", "PestilentVolleyPlayer", "BladeVortexPlayer", "BladeOfNightPlayer", "ShadowExtractionPlayer", "ShadowAssaultPlayer", "ShroudPlayer",
	"DuplicityPlayer", "DaggerParryPlayer", "MeleeDaggerPlayer", "MeleeDaggerDaggerPlayer", "ViperStrikePlayer", "NightmarePlayer",
}) do
	local effect = skills[id]
	local silent, assumed = { }, { }
	for _, set in ipairs(effect.statSets) do
		if set.previewUnknown then
			set.previewUnknown = nil
			if noDamageParts[set.label] or id == "NullTrapPlayer" or id == "NightmarePlayer" then
				table.insert(silent, set.label)
				set.baseFlags = { }
			else
				table.insert(assumed, set.label)
				set.label = set.label .. " (estimate)"
			end
		end
	end
	local note = ""
	if #assumed > 0 then
		note = note .. " (Estimate: the " .. table.concat(assumed, ", ") .. " tab" .. (#assumed > 1 and "s were" or " was") .. " never opened; " .. (#assumed > 1 and "they are" or "it is") .. " given this skill's own Attack Damage and none of " .. (#assumed > 1 and "their" or "its") .. " own modifiers.)"
	end
	if #silent > 0 and id ~= "NullTrapPlayer" and id ~= "NightmarePlayer" then
		note = note .. " (" .. table.concat(silent, ", ") .. ": no damage of " .. (#silent > 1 and "their" or "its") .. " own.)"
	end
	effect.description = effect.description .. note
end

-- Blade Vortex's Enhanced Blades, from the poe2db stat lines: each kind keeps the estimated Attack Damage and adds its own modifier
do
	local enhanced = {
		["Poisoned Blades (estimate)"] = { mod("PoisonChance", "BASE", 100), mod("AilmentMagnitude", "MORE", 500, 0, KeywordFlag.Poison) },
		["Spectral Blades (estimate)"] = { mod("DamageGainAsChaos", "BASE", 100) },
		["Electrified Blades (estimate)"] = { mod("DamageGainAsLightning", "BASE", 50), flag("LightningCanElectrocute") },
	}
	for _, set in ipairs(skills["BladeVortexPlayer"].statSets) do
		set.baseMods = enhanced[set.label] or set.baseMods
	end
end

-----------------------------------------------------------------------------------------------------------------------
-- Third sweep (poe2extractor extractions/shadow_exilecon_day1/more2/README.md).
--
-- Engulf in Darkness has a full tooltip after all: the stand-alone copy an amulet grants on a keynote slide (Day 1
-- 2:46:41), Level 18, Attack Damage 127%: "Inflicts the Engulfed in Darkness Debuff. Explodes, dealing Attack damage if
-- the target dies, or is Immobilised while Engulfed. The explosion leaves behind a Remnant that grants 5 Darkness when
-- collected. Impaling an Engulfed enemy also grants 1 Darkness." Remnants last for 12 seconds, Explosion radius is 1.8
-- metres, Engulfed in Darkness duration is 6 seconds. The Engulf in Darkness tab of Blade of Night, Null Trap and
-- Duplicity is taken to be this skill.
-----------------------------------------------------------------------------------------------------------------------
local engulfDescription = "Inflicts the Engulfed in Darkness Debuff. Explodes, dealing Attack damage if the target dies, or is Immobilised while Engulfed. The explosion leaves behind a Remnant that grants 5 Darkness when collected. Impaling an Engulfed enemy also grants 1 Darkness."
local function engulfStatSet()
	return statSet("Engulf in Darkness", { attack = true, area = true, duration = true }, 1.27 / damageCurve[18], {
		{ "active_skill_base_area_of_effect_radius", 18 },
		{ "base_skill_effect_duration", 6000 },
	}, { "is_area_damage" })
end
skills["EngulfInDarknessPlayer"] = {
	name = "Engulf in Darkness",
	baseTypeName = "Engulf in Darkness",
	color = 2,
	description = engulfDescription .. " (Preview: seen at level 18 as a skill granted by an amulet: Attack Damage 127%, Requires Any Martial Weapon or Unarmed, no Cost. Remnants last for 12 seconds.)",
	skillTypes = { [SkillType.Attack] = true, [SkillType.Area] = true, [SkillType.Duration] = true, [SkillType.Triggered] = true, },
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ damage = 1.27 / damageCurve[18], mana = 0 }),
	statSets = { engulfStatSet() },
}
for _, id in ipairs({ "BladeOfNightPlayer", "NullTrapPlayer", "DuplicityPlayer" }) do
	local effect = skills[id]
	for index, set in ipairs(effect.statSets) do
		if set.label == "Engulf in Darkness" then
			effect.statSets[index] = engulfStatSet()
		end
	end
	effect.description = effect.description:gsub("Engulf in Darkness, ", ""):gsub(", Engulf in Darkness", ""):gsub(" %(Engulf in Darkness: no damage of its own%.%)", "")
		.. " (Engulf in Darkness: its explosion, from the stand-alone tooltip of that skill: Attack Damage 127% at level 18, radius 1.8 metres, when an Engulfed target dies or is Immobilised.)"
end

-- Detonate: skill bar in the Act 5 demo (G 0:00:45): Cost 9 Mana, Use Time 0.50 s. It has no sockets, so that is the gem's cost.
for _, entry in ipairs(skills["DetonatePlayer"].levels) do
	entry.cost = { Mana = 9 }
end
skills["DetonatePlayer"].castTime = 0.5
skills["DetonatePlayer"].description = skills["DetonatePlayer"].description:gsub("%)$", " Cost 9 Mana and Use Time 0.50 s are from the Act 5 demo's skill bar, at level 13.)")

-- Viper Strike: its damage is no longer a guess. The Day 1 reveal's Skills panel shows "Viper Strike, Level: 13, DMG: 402"
-- on the character whose Blade of Night reads DPS 1,428 with no supports (144% Attack Damage, Attack Time 0.36 s), which
-- puts 100% Attack Damage at about 357 per Hit, so Viper Strike is about 113%. The same sum gives 69% for Ethereal
-- Knives (tooltip: 66%) and 128% for Shadow Extraction (tooltip: 122%), so it is good to about 5%. If Viper Strike had
-- damage supports socketed, the gem's own value is lower.
do
	local viper = skills["ViperStrikePlayer"]
	for level, entry in ipairs(viper.levels) do
		entry.baseMultiplier = roundTo(1.13 * damageCurve[level], 2)
	end
	viper.description = viper.description:gsub("Attack Damage 130%% at level 13 is a guess from the other dagger strikes, with nothing on screen behind it%.",
		"Attack Damage 113%% at level 13 is measured from the Day 1 Skills panel (DMG 402 beside Blade of Night's 1,428 DPS at 144%%); the same sum lands within 5%% of the tooltip for Ethereal Knives and Shadow Extraction.")
end

-- Cluster Trap: the Act 5 demo's skill bar (G 0:00:45) shows Cooldown Time 4.97 s where that character's Electrocution
-- Trap (4.00s) shows 2.48 s, which gives 8.0 s again: the estimate above now has two independent readings.
skills["ClusterTrapPlayer"].description = skills["ClusterTrapPlayer"].description:gsub("from the skill bar%.%)$", "from the skill bar; a second character's skill bar gives the same 8.00s.)")

-----------------------------------------------------------------------------------------------------------------------
-- Fourth sweep: poe2db.tw (2026-11-17, its "Conquerors of Wraeclast" gem list: 60 gems).
--
-- poe2db transcribes 1.0 tooltips from the reveal footage; it is not datamined (1.0 releases December 11). It shows
-- one level per gem: level 13 for most, but level 20 ("Level: 20 (Max)", "Requires: Level 90, 86 Str, 86 Dex") for
-- Bloodied Blade, Perforate, Cyclone, Haemorrhage, Sand Scour, Shroud, Ethereal Knives, Freezing Trap, Concussive Trap
-- and Null Trap, and levels 1, 5 and 9 for a few others. Its level 13 tooltips match ours number for number.
--
-- Rules for this sweep:
--   * A poe2db tooltip replaces ours where both exist. The level shown is the anchor; the other levels follow the
--     shared attack-gem curves from it, the same way level 13 anchors everything above.
--   * Where the curve cannot join the two readings (Cyclone 78% at level 13 at Gamescom and 78% at level 20 on poe2db;
--     Haemorrhage 89% and 103%; Concussive Trap 188% and 290%), the skill was changed between the two builds and
--     poe2db is taken as the later one. Where the curve does join them (Ethereal Knives 66% and 94%, Shroud 30% at
--     level 1 and 94% at level 20) the curve is confirmed.
--   * New tabs with numbers are calculated. New tabs without numbers keep this file's earlier rule: a part with no
--     Hit of its own deals no damage, any other part is given the skill's Attack Damage and labelled "estimate".
-----------------------------------------------------------------------------------------------------------------------
local P2DB = " (poe2db.tw: "

-- Converts a value read at gem level `level` into the level 13 value the curves expect
local function damageAt(level, value)
	return value / damageCurve[level]
end
local function costAt(level, value)
	return value / costCurve[level]
end

-- A stat set read at gem level `level`
local function statSetAt(level, label, baseFlags, damage, constantStats, stats, baseMods)
	return statSet(label, baseFlags, damage and damageAt(level, damage), constantStats, stats, baseMods)
end

-- A part that deals no damage of its own (a Throw, a Shade being created, a Debuff)
local function silentStatSet(label)
	return statSet(label, { }, nil, { }, { })
end

-- A tab poe2db lists without numbers: the skill's own Attack Damage, labelled as an estimate
local function estimateStatSet(label, baseFlags, constantStats, stats, baseMods)
	return statSet(label .. " (estimate)", baseFlags, nil, constantStats, stats, baseMods)
end

-- A damage over time stat set ("Deals X Physical damage per second"), read at gem level `level`.
-- Ground damage of attack skills has no level curve on screen; the attack damage curve is assumed.
local function groundDotStatSet(level, label, statName, perSecond, baseFlags, constantStats, requireCondition, requireConditionLabel)
	local set = statSet(label, baseFlags, nil, constantStats, { statName })
	for gemLevel, entry in ipairs(set.levels) do
		entry[1] = roundTo(perSecond * 60 * damageCurve[gemLevel] / damageCurve[level], 0)
	end
	set.requireCondition = requireCondition
	set.requireConditionLabel = requireConditionLabel
	return set
end

local function previewSkill(def)
	daggerSkill(def)
	local effect = skills[def.id]
	-- daggerSkill defaults to Dagger; here no weaponTypes means no weapon requirement
	effect.weaponTypes = def.weaponTypes
	effect.requireDualWieldOrTwoHand = def.requireDualWieldOrTwoHand
	if def.attackTime then
		for _, entry in ipairs(effect.levels) do
			entry.attackTime = def.attackTime
		end
	end
	if def.lifeCost then
		for _, entry in ipairs(effect.levels) do
			entry.cost = { Life = def.lifeCost }
		end
	end
	return effect
end

local oneHandOrTwoHandSword = swordWeaponTypes
local twoHandSword = { ["Two Hand Sword"] = true }
local maceWeaponTypes = { ["One Hand Mace"] = true, ["Two Hand Mace"] = true }
local inBloodStance = { "BloodStance", "Blood Stance" }
local inSandStance = { "SandStance", "Sand Stance" }
local inReadyStance = { "ReadyStance", "Ready Stance" }
local function inStance(set, stance)
	set.requireCondition = stance[1]
	set.requireConditionLabel = stance[2]
	return set
end
local dualWieldBoth = "skill_double_hits_when_dual_wielding"

----------------------------------------------------------------------------------------------------- Duelist: swords

-- Sword Slash (level 13, Two Hand Sword: Attack Damage 222%, which confirms the 100%-at-level-1 default attack curve)
for _, id in ipairs({ "MeleeOneHandSwordPlayer", "MeleeTwoHandSwordPlayer", "MeleeSwordSwordPlayer" }) do
	local effect = skills[id]
	effect.skillTypes[SkillType.Sustained] = true
	effect.description = "Strike with your Sword. Fires a shockwave if used in Ready Stance, a blood wave from Blood Stance, or a sand disk from Sand Stance." .. P2DB .. "level 13 with a Two Hand Sword: Attack Damage 222%, Causes a Shock when Attacking from Ready Stance. The Shockwave, blood wave and sand disk tabs show no numbers, so they are given the Strike's Attack Damage.)"
	effect.statSets[1].baseMods = { mod("EnemyShockChance", "BASE", 100, 0, 0, { type = "Condition", var = "ReadyStance" }) }
	effect.statSets[2] = inStance(estimateStatSet("Shockwave (Ready Stance)", { attack = true, area = true }, { }, { "is_area_damage" }), inReadyStance)
	effect.statSets[3] = inStance(estimateStatSet("Blood Wave (Blood Stance)", { attack = true, area = true }, { }, { "is_area_damage" }, { mod("BleedChance", "BASE", 100) }), inBloodStance)
	effect.statSets[4] = inStance(estimateStatSet("Sand Disk (Sand Stance)", { attack = true, area = true }, { }, { "is_area_damage" }), inSandStance)
end

-- Engage (level 13): the same numbers, plus the Strike's own lines
do
	local set = skills["EngagePlayer"].statSets[1]
	table.insert(set.constantStats, { "melee_range_+", 8 })
	table.insert(set.constantStats, { "active_skill_damage_+%_final_while_dual_wielding", -30 })
	table.insert(set.stats, dualWieldBoth)
	skills["EngagePlayer"].description = skills["EngagePlayer"].description .. P2DB .. "+0.8 metres to Melee Strike Range; while Dual Wielding, both weapons Hit separately with 30% less damage.)"
end

-- Bloodied Blade (level 20): Cost 62 Mana, Added Attack Time +0.50s, Attack Damage 187%; Explosion 235%
previewSkill({
	id = "BloodiedBladePlayer", name = "Bloodied Blade", color = 1, weaponTypes = oneHandOrTwoHandSword,
	types = { SkillType.MeleeSingleTarget, SkillType.Melee, SkillType.Area, SkillType.Physical, SkillType.Channel, SkillType.AttackInPlace },
	description = "Whirl forward and perform two slashing Strikes. Hitting a Parried target causes an explosion of gore that inflicts Bleeding, and consuming a Frenzy Charge to use this Skill causes the explosion from every target Hit. Holding down the Skill places you in Ready Stance, or Blood Stance if it inflicted Bleeding." .. P2DB .. "level 20: Cost 62 Mana, Added Attack Time +0.50s, Attack Damage 187%, +0.8 metres to Melee Strike Range. Both Strikes are counted. The additional main hand Hit while Dual Wielding is not. The Explosion needs a Parried enemy; the Frenzy Charge version is not modelled.)",
	spec = { damage = damageAt(20, 1.87), mana = costAt(20, 62) },
	statSets = {
		statSet("Strikes", { attack = true, melee = true, area = true }, nil, {
			{ "melee_range_+", 8 },
			{ "additional_weapon_base_attack_time_ms", 500 },
		}, { "is_area_damage" }, { skill("dpsMultiplier", 2) }),
		(function()
			local set = statSetAt(20, "Explosion", { attack = true, area = true }, 2.35, {
				{ "active_skill_base_area_of_effect_radius", 15 },
				{ "additional_weapon_base_attack_time_ms", 500 },
			}, { "is_area_damage" }, { mod("BleedChance", "BASE", 100) })
			set.requireCondition = "EnemyParried"
			set.requireConditionLabel = "A Parried enemy"
			return set
		end)(),
	},
})

-- Perforate (level 20): Cost 29 Mana, Attack Speed 130% of base, Attack Damage 140%; Drill 56%, Blood Waves 312%, Sand Disks 326%
previewSkill({
	id = "PerforatePlayer", name = "Perforate", color = 1, weaponTypes = oneHandOrTwoHandSword,
	types = { SkillType.MeleeSingleTarget, SkillType.Melee, SkillType.Area, SkillType.Sustained, SkillType.Physical, SkillType.PerformsFinalStrike, SkillType.AttackInPlace },
	description = "Stab forward three times in rapid succession. The Final Strike in the sequence drills forward, causing rapid additional Hits that inflict Bleeding. Using this Skill from Ready Stance immediately performs the Final Strike, and additionally causes the drill's first Hit against each enemy to release a Blood Nova if you are in Blood Stance or Sand Disks if you are in Sand Stance." .. P2DB .. "level 20. The Drill Hits every 0.15 seconds over 3.2 metres, with 100% more Area of Effect with Two-Handed Weapons. Blood Waves send out 5 waves in a nova, radius 1 metre; Sand Disks send out 1 Disk per side, radius 0.5 metres, growing by up to 150% more area over 0.4 seconds.)",
	spec = { damage = damageAt(20, 1.40), mana = costAt(20, 29), attackSpeed = 30 },
	statSets = {
		statSet("Strikes", { attack = true, melee = true, area = true }, nil, {
			{ "melee_range_+", 5 },
			{ "active_skill_damage_+%_final_while_dual_wielding", -20 },
		}, { "is_area_damage" }),
		statSetAt(20, "Drill", { attack = true, melee = true, area = true }, 0.56, {
			{ "active_skill_bleeding_effect_+%_final", 400 },
			{ "active_skill_damage_+%_final_while_dual_wielding", -20 },
		}, { "is_area_damage" }, {
			mod("BleedChance", "BASE", 100),
			skill("hitTimeOverride", 0.15),
			mod("AreaOfEffect", "MORE", 100, 0, 0, { type = "Condition", var = "UsingTwoHandedWeapon" }),
		}),
		inStance(statSetAt(20, "Blood Waves (Blood Stance)", { attack = true, area = true }, 3.12, {
			{ "active_skill_base_area_of_effect_radius", 10 },
			{ "active_skill_damage_+%_final_while_dual_wielding", -20 },
		}, { "is_area_damage", dualWieldBoth, "base_skill_show_average_damage_instead_of_dps" }, { mod("BleedChance", "BASE", 100) }), inBloodStance),
		inStance(statSetAt(20, "Sand Disks (Sand Stance)", { attack = true, area = true }, 3.26, {
			{ "active_skill_base_area_of_effect_radius", 5 },
			{ "active_skill_damage_+%_final_while_dual_wielding", -20 },
		}, { "is_area_damage", dualWieldBoth }, { skill("hitTimeOverride", 0.15) }), inSandStance),
	},
})

-- Worldcutter (level 13; the Gamescom commentary called it "World Cutter"): Cost 15 Mana, Attack Time 2.67s, Attack
-- Damage 282%. A fully channelled cleave (3 Stages, 200% more damage per additional Stage) is assumed.
previewSkill({
	id = "WorldCutterPlayer", name = "Worldcutter", color = 1, weaponTypes = twoHandSword,
	types = { SkillType.Melee, SkillType.MeleeSingleTarget, SkillType.Area, SkillType.Duration, SkillType.Channel, SkillType.GainsStages },
	description = "Channel to encase your sword with power and release to cleave the world in twain. Each Stage increases the area and damage of Strike. This Skill has its own Attack time." .. P2DB .. "level 13: Cost 15 Mana, Attack Time 2.67s, Attack Damage 282%, +1.3 metres to Melee Strike Range, Maximum 3 Stages, 200% more Damage per additional Stage. A full channel, 3 Stages for 400% more damage, is assumed. Blood-Enhanced: Blood Ground deals 72.2 Physical damage per second for 8 seconds. Sand-Enhanced: Attack Damage 111%, a Sandstorm that Hits every 0.15 seconds for 1.2 seconds.)",
	castTime = 2.67,
	spec = { damage = 2.82, mana = 15 },
	statSets = {
		statSet("Strike (3 Stages)", { attack = true, melee = true, area = true }, nil, {
			{ "melee_range_+", 13 },
		}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" }, { mod("Damage", "MORE", 400) }),
		groundDotStatSet(13, "Blood Ground (Blood Stance)", "base_physical_damage_to_deal_per_minute", 72.2, { area = true, duration = true }, {
			{ "base_skill_effect_duration", 8000 },
		}, inBloodStance[1], inBloodStance[2]),
		inStance(statSetAt(13, "Sandstorm (Sand Stance)", { attack = true, area = true, duration = true }, 1.11, {
			{ "base_skill_effect_duration", 1200 },
		}, { "is_area_damage" }, { skill("hitTimeOverride", 0.15), mod("Damage", "MORE", 400) }), inSandStance),
	},
})
skills["WorldCutterPlayer"].qualityStats = { { "movement_speed_+%_final_while_performing_action", 0.5 } }
-- "This Skill has its own Attack time": 2.67s replaces the weapon's, modified by Attack Speed
for _, set in ipairs(skills["WorldCutterPlayer"].statSets) do
	set.baseMods = set.baseMods or { }
	table.insert(set.baseMods, skill("castTimeOverridesAttackTime", true))
end

-- Cyclone (level 20): Cost 49.3 Mana per second, Attack Speed 330% of base, Attack Damage 78%; Sand 62%; Blood 234%
do
	local cyclone = skills["CyclonePlayer"]
	cyclone.skillTypes[SkillType.Wind] = true
	cyclone.levels = gemLevels({ damage = damageAt(20, 0.78), manaPerSecond = costAt(20, 49.3), attackSpeed = 230 })
	cyclone.statSets[1].constantStats = { { "active_skill_attack_speed_+%_final_while_dual_wielding", -35 } }
	cyclone.statSets[2].constantStats = { { "active_skill_attack_speed_+%_final_while_dual_wielding", -35 }, { "active_skill_base_area_of_effect_radius", 9 } }
	cyclone.statSets[2].levels = statSetLevels(damageAt(20, 0.62))
	cyclone.statSets[3].constantStats = { { "base_chance_to_inflict_bleeding_%", 100 }, { "active_skill_attack_speed_+%_final_while_dual_wielding", -35 }, { "active_skill_base_area_of_effect_radius", 15 } }
	cyclone.statSets[3].levels = statSetLevels(damageAt(20, 2.34))
	cyclone.description = "Channel to spin rapidly, damaging targets around you and moving forward. Overlapping an Elemental Ground Surface takes on that Element, applying the Elemental Ground Surface's Debuff to enemies Hit. Using this Skill from Blood or Sand Stances causes blood waves or sand disks to fly out for the first few seconds of Channelling." .. P2DB .. "level 20, a later build than the Gamescom level 13 tooltip, which had 25 Mana per second, the same 78% Attack Damage, 30% less Attack Speed while Dual Wielding and 40% less Movement Speed. Now: 35% less Attack Speed while Dual Wielding, no Movement Speed line, Sand-Enhanced 62% (was 55%), Blood-Enhanced Attack Damage 234% with Inflicts Bleeding in place of 200% more Bleeding Magnitude. Elemental cyclones Gain 50% of damage as damage of the corresponding Type: not modelled.)"
end

-- Haemorrhage (level 20): Cost 30 Mana, Attack Speed 125% of base, Attack Damage 103%; Final Strike; Explosion 250%
do
	local haemorrhage = skills["HaemorrhagePlayer"]
	haemorrhage.levels = gemLevels({ damage = damageAt(20, 1.03), mana = costAt(20, 30), attackSpeed = 25 })
	local finalStrike = statSet("Final Strike", { attack = true, melee = true, area = true }, nil, {
		{ "melee_range_+", 48 },
		{ "active_skill_attack_speed_+%_final", -25 },
		{ "active_skill_damage_+%_final_while_dual_wielding", -20 },
	}, { "is_area_damage", dualWieldBoth }, { skill("ruptureBleedingPercentOfPhysicalHit", 400) })
	haemorrhage.statSets[2] = finalStrike
	haemorrhage.statSets[3] = statSetAt(20, "Explosion (Bleeding target)", { attack = true, area = true }, 2.50, {
		{ "active_skill_base_area_of_effect_radius", 14 },
		{ "active_skill_damage_+%_final_while_dual_wielding", -20 },
	}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" })
	haemorrhage.description = haemorrhage.description .. P2DB .. "level 20, a later build than the Gamescom level 13 tooltip's 89%. Final Strike: Ruptures 400% of Physical Hit damage, 25% less Attack Speed, +4.8 metres to Melee Strike Range. Explosion: Attack Damage 250%, radius 1.4 metres, on Hitting a Bleeding target.)"
end

-- Rending Dash (level 13): the same numbers; dash width 1.2 metres
table.insert(skills["RendingDashPlayer"].statSets[1].constantStats, { "active_skill_base_area_of_effect_radius", 12 })

-- Charged Slash (level 13): the Readied tab is now known. Readied Spin: Cost 34 Mana, Attack Speed 60% of base,
-- Attack Damage 133%; Projectiles 129%, 5 Projectiles, Chains 3 times
do
	local chargedSlash = skills["ChargedSlashPlayer"]
	chargedSlash.statSets[2] = inStance(statSet("Readied Spin (Ready Stance)", { attack = true, melee = true, area = true }, nil, {
		{ "melee_range_+", 5 },
		{ "active_skill_base_physical_damage_%_to_convert_to_lightning", 75 },
		-- 60% of base, where the skill's own line is 115% of base
		{ "active_skill_attack_speed_+%_final", -48 },
		{ "active_skill_damage_+%_final_while_dual_wielding", -20 },
	}, { "is_area_damage", "never_shock" }), inReadyStance)
	chargedSlash.statSets[3] = inStance(statSet("Projectiles (Ready Stance)", { attack = true, projectile = true }, 1.29, {
		{ "active_skill_base_physical_damage_%_to_convert_to_lightning", 100 },
		{ "base_number_of_projectiles", 4 },
		{ "number_of_chains", 3 },
		{ "active_skill_attack_speed_+%_final", -48 },
	}, { "never_shock" }), inReadyStance)
	chargedSlash.qualityStats = { { "shock_effect_+%", 1.25 } }
	chargedSlash.description = chargedSlash.description .. P2DB .. "the Readied tab: Readied Spin Cost 34 Mana, Attack Speed 60% of base, Attack Damage 133%, Performs 2 additional Hits while Dual Wielding (not modelled), Cannot Shock; Projectiles Attack Damage 129%, 5 Projectiles, Chains 3 times. The Readied Spin's own cost is not modelled.)"
end

-- Earthrend (level 13): the Buried Blade tabs. Eruption 66%, radius 1 metre, 8 seconds; Charged Blades 43%, zap every 0.6s
do
	local earthrend = skills["EarthrendPlayer"]
	earthrend.statSets[2] = statSet("Buried Blade: Eruption", { attack = true, area = true, duration = true }, 0.66, {
		{ "active_skill_base_area_of_effect_radius", 10 },
		{ "base_skill_effect_duration", 8000 },
	}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" })
	earthrend.statSets[3] = statSet("Buried Blade: Charged Blades", { attack = true, area = true, duration = true }, 0.43, {
		{ "active_skill_base_physical_damage_%_to_convert_to_lightning", 100 },
		{ "active_skill_base_area_of_effect_radius", 35 },
	}, { "is_area_damage" }, { skill("hitTimeOverride", 0.6) })
	earthrend.description = earthrend.description .. P2DB .. "Eruption Attack Damage 66%, radius 1 metre, Blade duration 8 seconds, Limit 10 active Blades. Charged Blades Attack Damage 43%, all Lightning, zap 3 targets within 3.5 metres every 0.6 seconds; Blades charge for 4 seconds when Hit by Lightning beams.)"
end

-- Sand Scour (level 20): Cost 54 Mana, Added Attack Time +0.25s, Attack Damage 218%; Sand Disks 91%
previewSkill({
	id = "SandScourPlayer", name = "Sand Scour", color = 1, weaponTypes = oneHandOrTwoHandSword,
	types = { SkillType.MeleeSingleTarget, SkillType.Melee, SkillType.Area, SkillType.Sustained, SkillType.Channel, SkillType.CanCancelActions, SkillType.AttackInPlace },
	description = "Step backwards and slash forward while flinging sand, Blinding enemies and Heavy Stunning enemies that are Primed for Stun. Consumes a Frenzy Charge if possible to additionally fire Sand Disks. This Skill can be used while using other Skills to interrupt them, and can be held to enter Ready Stance after use, or Sand Stance instead if an enemy was Heavy Stunned or a Frenzy Charge was Consumed." .. P2DB .. "level 20: Cost 54 Mana, Added Attack Time +0.25s, Attack Damage 218%, Blind enemies on Hit, +1.9 metres to Melee Strike Range. Sand Disks (when a Frenzy Charge is Consumed): Attack Damage 91%, 3 Disks, Hit every 0.15 seconds, radius 0.7 metres.)",
	spec = { damage = damageAt(20, 2.18), mana = costAt(20, 54) },
	statSets = {
		statSet("Strike", { attack = true, melee = true, area = true }, nil, {
			{ "melee_range_+", 19 },
			{ "additional_weapon_base_attack_time_ms", 250 },
			{ "global_chance_to_blind_on_hit_%", 100 },
			{ "active_skill_damage_+%_final_while_dual_wielding", -35 },
		}, { "is_area_damage", dualWieldBoth }),
		statSetAt(20, "Sand Disks (Frenzy Charge)", { attack = true, area = true }, 0.91, {
			{ "active_skill_base_area_of_effect_radius", 7 },
		}, { "is_area_damage" }, { skill("hitTimeOverride", 0.15) }),
	},
})

-- Blade Plunge (level 13): Cost 27.9 Mana per second, Attack Speed 150% of base, Attack Damage 155%
previewSkill({
	id = "BladePlungePlayer", name = "Blade Plunge", color = 1, weaponTypes = twoHandSword,
	types = { SkillType.Melee, SkillType.Area, SkillType.Triggers, SkillType.Sustained, SkillType.Physical, SkillType.Duration, SkillType.Channel, SkillType.CreatesFissure },
	description = "Plunge your blade into the ground, damaging nearby targets and sending out multiple fissures that Trigger Buried Blade when they end. All Buried Blades explode after you finish Channelling. Channelling for an additional attack time primes the Buried Blades, causing their explosions to deal more damage in a larger area. Using this Skill from Blood Stance or Sand Stance creates Blood Pools or sand disks around the Buried Blades, damaging nearby enemies for as long as you hold the Skill." .. P2DB .. "level 13, Requires a single Two Hand Sword: 3 fissures, maximum Channelling time 4 seconds. Explosion 244% (primed: 100% more damage, +0.6 metres; not assumed), Lightning Bolts from Charged Blades 177%, Chains 2 times. Blood Ground 144.4 Physical damage per second. Sand Disks 111%. Eruption 66%, Charged Blades 43%, as Earthrend.)",
	spec = { damage = 1.55, manaPerSecond = 27.9, attackSpeed = 50 },
	statSets = {
		statSet("Plunge", { attack = true, melee = true, area = true }, nil, {
			{ "active_skill_base_area_of_effect_radius", 11 },
		}, { "is_area_damage" }),
		statSet("Explosion", { attack = true, area = true }, 2.44, {
			{ "active_skill_base_area_of_effect_radius", 17 },
		}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" }, { mod("BleedChance", "BASE", 100, 0, 0, { type = "Condition", var = "BloodStance" }) }),
		statSet("Lightning Bolts", { attack = true, area = true }, 1.77, {
			{ "active_skill_base_physical_damage_%_to_convert_to_lightning", 100 },
			{ "number_of_chains", 2 },
		}, { "base_skill_show_average_damage_instead_of_dps" }),
		groundDotStatSet(13, "Blood Ground (Blood Stance)", "base_physical_damage_to_deal_per_minute", 144.4, { area = true, duration = true }, {
			{ "active_skill_base_area_of_effect_radius", 20 },
			{ "base_skill_effect_duration", 4000 },
		}, inBloodStance[1], inBloodStance[2]),
		inStance(statSet("Sand Disks (Sand Stance)", { attack = true, area = true }, 1.11, {
			{ "active_skill_base_area_of_effect_radius", 20 },
		}, { "is_area_damage" }, { skill("hitTimeOverride", 0.15) }), inSandStance),
		statSet("Buried Blade: Eruption", { attack = true, area = true, duration = true }, 0.66, {
			{ "active_skill_base_area_of_effect_radius", 10 },
			{ "base_skill_effect_duration", 8000 },
		}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" }),
		statSet("Buried Blade: Charged Blades", { attack = true, area = true, duration = true }, 0.43, {
			{ "active_skill_base_physical_damage_%_to_convert_to_lightning", 100 },
			{ "active_skill_base_area_of_effect_radius", 35 },
		}, { "is_area_damage" }, { skill("hitTimeOverride", 0.6) }),
	},
})

-- Slicing Winds (level 5): Cost 8 Mana, Attack Speed 110% of base, Attack Damage 100%
previewSkill({
	id = "SlicingWindsPlayer", name = "Slicing Winds", color = 1, weaponTypes = oneHandOrTwoHandSword,
	types = { SkillType.MeleeSingleTarget, SkillType.Melee, SkillType.Area, SkillType.Physical, SkillType.Wind, SkillType.AttackInPlace },
	description = "Perform a series of slashes forward that project solid wind, dealing damage and applying Wind Blades to enemies Hit." .. P2DB .. "level 5: Cost 8 Mana, Attack Speed 110% of base, Attack Damage 100%, slash length 5 metres, both weapons Hit separately while Dual Wielding. Wind Blades have no numbers yet and are not modelled. The Third Strike tab shows no numbers and is given the same Attack Damage.)",
	spec = { damage = damageAt(5, 1.00), mana = costAt(5, 8), attackSpeed = 10 },
	statSets = {
		statSet("Normal Strikes", { attack = true, melee = true, area = true }, nil, { }, { "is_area_damage", dualWieldBoth }),
		estimateStatSet("Third Strike", { attack = true, melee = true, area = true }, { }, { "is_area_damage", dualWieldBoth }),
	},
})

-- Intimidate (level 13): Warcry, Cost 56 Mana, Cooldown 8.00s, Use Time 0.80s. The Shockwave shows no numbers.
previewSkill({
	id = "IntimidatePlayer", name = "Intimidate", color = 1, weaponTypes = nil, castTime = 0.8,
	types = { SkillType.Warcry, SkillType.Area, SkillType.Melee, SkillType.Triggers, SkillType.Nova, SkillType.Cooldown },
	description = "Perform a Warcry, Intimidating nearby enemies and Empowering subsequent Melee Attacks to Trigger a damaging shockwave on Hit. This Skill's cooldown can be bypassed by expending an Endurance Charge." .. P2DB .. "level 13: Cost 56 Mana, Cooldown 8.00s, Use Time 0.80s. Empowers one Attack per 10 enemy Power in range, counting up to 50 Power. Intimidates enemies for 8 seconds; Warcry radius 4 metres; Empowered Attacks Trigger a Shockwave on up to the first 5 enemies Hit. The Shockwave tab shows no numbers, so only the Warcry is usable.)",
	spec = { mana = 56, cooldown = 8 },
	statSets = { silentStatSet("Intimidate") },
})
skills["IntimidatePlayer"].statSets[2] = unknownStatSet("Shockwave", { attack = true, area = true })

-- Echoing Strikes (level 1): Spell, Cost 18 Mana, Cooldown 12.80s, Cast Time 0.80s
previewSkill({
	id = "EchoingStrikesPlayer", name = "Echoing Strikes", color = 1, weaponTypes = oneHandOrTwoHandSword, castTime = 0.8,
	types = { SkillType.Spell, SkillType.Buff, SkillType.Duration, SkillType.Cooldown, SkillType.ConsumesCharges, SkillType.EmpowersOtherSkill },
	description = "Become swift and deadly, Consuming your Frenzy Charges on use to Empower your next Strike to create afterimages that use that same Strike in additional locations." .. P2DB .. "level 1: Cost 18 Mana, Cooldown 12.80s, Cast Time 0.80s. Empower duration 10 seconds; 50% less damage with Afterimages; 2 afterimages and 1 more per Frenzy Charge Consumed. The afterimages are not modelled.)",
	spec = { mana = costAt(1, 18), cooldown = 12.8 },
	statSets = { silentStatSet("Echoing Strikes") },
})

-- Blood Rage (level 13): Buff, Cost 19 Life, Cooldown 8.70s
previewSkill({
	id = "BloodRagePlayer", name = "Blood Rage", color = 1, weaponTypes = nil,
	types = { SkillType.Buff, SkillType.Cooldown },
	description = "Overcome the fury of battle to consume all your current Rage to gain Frenzy Charges." .. P2DB .. "level 13: Cost 19 Life, Cooldown 8.70s. Consumes all Rage on use; 5% Surpassing Chance to gain a Frenzy Charge per Rage Consumed.)",
	lifeCost = 19,
	spec = { mana = 0, cooldown = 8.7 },
	statSets = { silentStatSet("Blood Rage") },
})
skills["BloodRagePlayer"].skillTypes[SkillType.Attack] = nil

---------------------------------------------------------------------------------------------------- Other new skills

-- Molten Forge (level 1): Cost 14 Mana, Cooldown 6.00s, Attack Damage 90%, Requires a Mace
previewSkill({
	id = "MoltenForgePlayer", name = "Molten Forge", color = 1, weaponTypes = maceWeaponTypes,
	types = { SkillType.Area, SkillType.Slam, SkillType.Triggers, SkillType.Sustained, SkillType.Duration, SkillType.Cooldown, SkillType.Melee },
	description = "Call down an Anvil from the sky, Slamming into the ground after a delay. Striking the Anvil creates a damaging shockwave, and builds up Forged in Flame on your Weapon, causing your Slam Skills to deal bonus Fire damage. When Ignited, the Anvil's shockwaves have increased area of effect and extra Fire Damage." .. P2DB .. "level 1: Cost 14 Mana, Cooldown 6.00s, Attack Damage 90%, impact radius 2.4 metres, Anvil fall delay 1 second. The shockwave and Forged in Flame have no numbers yet.)",
	spec = { damage = damageAt(1, 0.90), mana = costAt(1, 14), cooldown = 6 },
	statSets = {
		statSet("Forge Slam", { attack = true, melee = true, area = true }, nil, {
			{ "active_skill_base_area_of_effect_radius", 24 },
		}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" }),
		unknownStatSet("Molten Forge shockwave", { attack = true, area = true }),
	},
})

-- Soul Extraction (level 9): Spell, Cost 18.8 Mana per second, Cast Time 0.25s; 18.1 Chaos damage per second,
-- +334.5 against a target with Decay. Spell damage over time has no level curve on screen; the attack curve is used.
previewSkill({
	id = "SoulExtractionPlayer", name = "Soul Extraction", color = 3, weaponTypes = nil, castTime = 0.25,
	types = { SkillType.Spell, SkillType.Area, SkillType.Sustained, SkillType.Chaos, SkillType.Duration, SkillType.Channel, SkillType.DamageOverTime },
	description = "Reach forward your hand and tear the souls of enemies in front of you, dealing Chaos Damage. Removes Decay on the enemy in order to do massively increased Damage." .. P2DB .. "level 9: Cost 18.8 Mana per second, Cast Time 0.25s, cone 3.8 metres. Deals 18.1 Chaos damage per second, +334.5 if the target has Decay, removing 334.5 Decay per second. Other levels follow the attack damage curve, an assumption.)",
	spec = { manaPerSecond = costAt(9, 18.8) },
	statSets = {
		groundDotStatSet(9, "Soul Extraction", "base_chaos_damage_to_deal_per_minute", 18.1, { spell = true, area = true }, { }),
		groundDotStatSet(9, "Against a target with Decay", "base_chaos_damage_to_deal_per_minute", 18.1 + 334.5, { spell = true, area = true }, { }, "EnemyDecaying", "An enemy affected by Decay"),
	},
})
skills["SoulExtractionPlayer"].skillTypes[SkillType.Attack] = nil

-- Summon Demon Magus (level 20; poe2db's "Demon Magus", named by the official 1.0 notes): a Reviving Companion that casts socketed Spells. Meta minion mechanics are not modelled.
previewSkill({
	id = "DemonMagusPlayer", name = "Summon Demon Magus", color = 3, weaponTypes = nil,
	types = { SkillType.Minion, SkillType.Companion, SkillType.Persistent, SkillType.Meta, SkillType.CreatesMinion, SkillType.CreatesDemonMinion },
	description = "Summon a Reviving Demon Magus which casts socketed Spells." .. P2DB .. "level 20: Cost of Spells cast by the Minion are paid by you; Spells cast by the Minion cost 50% less; the Minion deals 15% more Damage per different socketed Skill. Not modelled.)",
	spec = { mana = 0 },
	statSets = { silentStatSet("Summon Demon Magus") },
})
skills["DemonMagusPlayer"].skillTypes[SkillType.Attack] = nil

------------------------------------------------------------------------------------------------- Shadow: daggers, traps

-- Shroud (level 20): Cost 81 Mana, Cooldown 7.00s, Attack Speed 80% of base, Attack Damage 94%. The level 1 slide (30%,
-- 12 Mana, 8.00s) sits on the same damage curve; its cost and cooldown are from an earlier build.
do
	local shroud = skills["ShroudPlayer"]
	shroud.levels = gemLevels({ damage = damageAt(20, 0.94), mana = costAt(20, 81), attackSpeed = -20, cooldown = 7 })
	shroud.description = shroud.description:gsub("%(Preview: seen at level 1 only%.", "(Preview: level 1 on a Day 2 slide (Cost 12 Mana, Cooldown 8.00s) and level 20 on poe2db.tw (Cost 81 Mana, Cooldown 7.00s, Attack Damage 94%, Shades have 97% of your maximum Life), which is used.")
end

-- Ethereal Knives (level 20): Cost 35 Mana, Attack Damage 94% (the Day 1 level 13 66% is on the same curve)
do
	-- Both readings are exact at their own level; the curve from level 13 rounds to 93% and 36 Mana at level 20
	local knives = skills["EtherealKnivesPlayer"]
	knives.levels[20].baseMultiplier = 0.94
	knives.levels[20].cost = { Mana = 35 }
	knives.description = knives.description .. P2DB .. "level 20: Cost 35 Mana, Attack Damage 94%, on the same curve as the Day 1 level 13 tooltip. Stealth: 12 Projectiles, 35% more Projectile Speed, 125% more Impale Magnitude, Spectral Impales, no Hit.)"
end

-- Cluster Trap (level 13): Cost 60 Mana, Cooldown 8.00s, Attack Damage 199%. Replaces the estimate (211%, 40 Mana, 2 uses).
trapSkill({
	id = "ClusterTrapPlayer", name = "Cluster Trap", types = { SkillType.Projectile, SkillType.Physical },
	description = "Throw a Trap that fires a mass of small bomb Projectiles when Triggered. The bombs explode after a delay, or when Detonated. Both the Trap and the bombs Impale enemies with shrapnel when they explode." .. P2DB .. "level 13: Cost 60 Mana, Cooldown 8.00s, Attack Damage 199%, 250% more Impale Magnitude, Impales 3 times on Hit, explosion radius 2.4 metres. The earlier estimate from the skill bar (8.00s, 211%) was close. No uses count is shown, so 1 is used where a skill bar badge showed 2. The Projectiles tab shows no numbers and is given the same Attack Damage.)",
	spec = { damage = 1.99, mana = 60, cooldown = 8 },
	statSets = {
		statSet("Cluster Trap", trapFlags, nil, {
			{ "active_skill_impale_magnitude_+%_final", 250 },
			{ "active_skill_base_area_of_effect_radius", 24 },
		}, { "is_area_damage" }, { mod("ImpaleChance", "BASE", 100), skill("impalesPerHit", 3) }),
		estimateStatSet("Projectiles", { attack = true, area = true, projectile = true, trap = true }, {
			{ "active_skill_impale_magnitude_+%_final", 250 },
		}, { "is_area_damage" }, { mod("ImpaleChance", "BASE", 100), skill("impalesPerHit", 3) }),
	},
})

-- Freezing Trap (level 20): Cost 47 Mana, Cooldown 6.00s (2 uses); Primary 217%, Small Explosions 44%, Ice Fragments 140%
trapSkill({
	id = "FreezingTrapPlayer", name = "Freezing Trap", types = { SkillType.Projectile, SkillType.Cold },
	description = "Throw a Trap that emits an icy burst followed by a series of smaller explosions when Triggered, with very high potential to Freeze targets. Extracting Impale from a target Triggers an Ice Fragment to fly out, and explode after a short delay." .. P2DB .. "level 20: Cost 47 Mana, Cooldown 6.00s (2 uses). Primary Explosion: Attack Damage 217%, all Cold, 250% more Freeze Buildup, Extracts an additional Impale on Hit, radius 2 metres. 8 Small Explosions: 44% each, radius 1 metre. Ice Fragments: 140%, 60% more Projectile Speed, radius 1.8 metres, explode after 2.5 seconds. This replaces the estimate from the skill bar.)",
	spec = { damage = damageAt(20, 2.17), mana = costAt(20, 47), cooldown = 6, uses = 2 },
	statSets = {
		statSet("Primary Explosion", trapFlags, nil, {
			{ "active_skill_base_physical_damage_%_to_convert_to_cold", 100 },
			{ "active_skill_hit_damage_freeze_multiplier_+%_final", 250 },
			{ "active_skill_base_area_of_effect_radius", 20 },
		}, { "is_area_damage" }),
		statSetAt(20, "Small Explosions", trapFlags, 0.44, {
			{ "active_skill_base_physical_damage_%_to_convert_to_cold", 100 },
			{ "active_skill_hit_damage_freeze_multiplier_+%_final", 250 },
			{ "active_skill_base_area_of_effect_radius", 10 },
		}, { "is_area_damage" }),
		statSetAt(20, "Ice Fragments", { attack = true, area = true, projectile = true }, 1.40, {
			{ "active_skill_base_physical_damage_%_to_convert_to_cold", 100 },
			{ "active_skill_projectile_speed_+%_final", 60 },
			{ "active_skill_base_area_of_effect_radius", 18 },
		}, { "is_area_damage" }),
	},
})

-- Concussive Trap (level 20): Cost 60 Mana, Cooldown 6.00s (3 uses); Shockwave 290%, Icy Blast 1363%. The Day 1 level 13
-- tooltip (188%) turned out to be the same gem: see the fifth sweep, where trap Hits get a steeper level curve.
trapSkill({
	id = "ConcussiveTrapPlayer", name = "Concussive Trap", types = { SkillType.Duration, SkillType.Wind },
	description = "Throw a Trap that emits a forceful blast wave when Triggered, causing significant Heavy Stun buildup. Frozen targets Hit have their icy coating shattered into an explosion, Ignited targets release a cone of embers that Spread the Ignite as Ignited Ground, and any gas clouds in the area are expanded." .. P2DB .. "level 20: Cost 60 Mana, Cooldown 6.00s (3 uses). Shockwave: Attack Damage 290%, 500% more Stun buildup, radius 3.2 metres, gas clouds gain 50% more area. Icy Blast (Frozen targets): 1363%, all Cold, radius 2 metres. Embers (Ignited targets): Ignited Ground, radius 1.5 metres, 4 seconds, no Hit. The Day 1 level 13 tooltip's 188% and 33 Mana do not sit on the same curve: a different build.)",
	spec = { damage = damageAt(20, 2.90), mana = costAt(20, 60), cooldown = 6, uses = 3 },
	statSets = {
		statSet("Shockwave", trapFlags, nil, {
			{ "active_skill_hit_damage_stun_multiplier_+%_final", 500 },
			{ "active_skill_base_area_of_effect_radius", 32 },
		}, { "is_area_damage", "global_knockback" }),
		statSetAt(20, "Icy Blast (Frozen target)", trapFlags, 13.63, {
			{ "active_skill_base_physical_damage_%_to_convert_to_cold", 100 },
			{ "active_skill_base_area_of_effect_radius", 20 },
		}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" }),
		silentStatSet("Embers"),
	},
})

-- Null Trap (level 20): Cost 51 Mana, Cooldown 5.00s, Attack Damage 471%; Engulf in Darkness 145%
trapSkill({
	id = "NullTrapPlayer", name = "Null Trap", types = { SkillType.Chaos, SkillType.Duration },
	description = "Throws a Trap that rips a hole in space when Triggered, dealing chaos damage and Triggering Engulf In Darkness on each target hit." .. P2DB .. "level 20: Cost 51 Mana, Cooldown 5.00s, Attack Damage 471%, all Chaos, radius 3.2 metres. Engulf in Darkness: 145%, radius 1.8 metres, 6 seconds; explodes if the target dies or is Immobilised while Engulfed. This replaces the estimate from the skill bar, which had no damage.)",
	spec = { damage = damageAt(20, 4.71), mana = costAt(20, 51), cooldown = 5 },
	statSets = {
		statSet("Null Trap", trapFlags, nil, {
			{ "active_skill_base_physical_damage_%_to_convert_to_chaos", 100 },
			{ "active_skill_base_area_of_effect_radius", 32 },
		}, { "is_area_damage" }),
		statSetAt(20, "Engulf in Darkness", { attack = true, area = true, duration = true }, 1.45, {
			{ "active_skill_base_area_of_effect_radius", 18 },
			{ "base_skill_effect_duration", 6000 },
		}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" }),
	},
})

-- trapSkill appends a numberless Throw tab; the throw deals no damage of its own
for _, id in ipairs({ "ClusterTrapPlayer", "FreezingTrapPlayer", "ConcussiveTrapPlayer", "NullTrapPlayer" }) do
	local sets = skills[id].statSets
	sets[#sets] = silentStatSet("Throw")
end

skills["PoisonTrapPlayer"].skillTypes[SkillType.Detonator] = true

-----------------------------------------------------------------------------------------------------------------------
-- Fifth sweep: LumdouN "21 Skills Shadow" (World Tour Bangkok; YouTube LLgByZW7plM; poe2extractor
-- extractions/lumdoun_shadow_worldtour). All 21 Shadow gems at level 13 in a Thai client, with every tab cut out and
-- shown. Same build and level as the ExileCon tooltips.
--
-- Rules for this sweep:
--   * These level 13 tooltips are the anchor, ahead of poe2db: every tab is shown, and the level-13 values that were
--     already known (Ethereal Knives, Fire Trap, Electrocution Trap, Blade of Night, Shadow Extraction, Shadow Assault,
--     Cluster Trap...) match number for number.
--   * Trap Hits and Engulf in Darkness grow faster with gem level than other attacks. From level 13 (here) to level 20
--     (poe2db), Freezing Trap goes 141% -> 217%, Concussive Trap 188% -> 290%, Null Trap 305% -> 471% and Null Trap's
--     Engulf in Darkness 94% -> 145%: all 1.54 times, where the shared attack curve gives 1.40 (Ethereal Knives and
--     Shroud fit it). steepCurve is the attack curve raised to the power that joins those readings; the amulet's Engulf
--     in Darkness (127% at level 18) lands within 1% of it. A trap's other parts (Small Explosions, Ice Fragments) stay
--     on the attack curve. Every trap's own Hit is assumed to be on the steep curve.
--   * So the Day 1 Concussive Trap (188%) was not a different build: poe2db's 290% is the same gem at level 20.
-----------------------------------------------------------------------------------------------------------------------
local LW = " (World Tour, level 13: "
local STEEP = math.log(1.542) / math.log(damageCurve[20])
local steepCurve = { }
for level = 1, 40 do
	steepCurve[level] = damageCurve[level] ^ STEEP
end

local function setSkillDamage(effect, damage13, curve)
	for level, entry in ipairs(effect.levels) do
		entry.baseMultiplier = roundTo(damage13 * (curve or damageCurve)[level], 2)
	end
end
local function setSetDamage(set, damage13, curve)
	for level, entry in ipairs(set.levels) do
		entry.baseMultiplier = roundTo(damage13 * (curve or damageCurve)[level], 2)
	end
end
local function setSkillMana(effect, mana13)
	for level, entry in ipairs(effect.levels) do
		entry.cost = { Mana = math.floor(mana13 * costCurve[level] + 0.5) }
	end
end
local function replaceSet(effect, label, newSet)
	for index, set in ipairs(effect.statSets) do
		if set.label == label then
			effect.statSets[index] = newSet
			return
		end
	end
	error("act_preview: " .. tostring(effect.name) .. " has no stat set " .. label)
end
local function findSet(effect, label)
	for _, set in ipairs(effect.statSets) do
		if set.label == label then
			return set
		end
	end
	error("act_preview: " .. tostring(effect.name) .. " has no stat set " .. label)
end
local poisonOnHit = mod("PoisonChance", "BASE", 100)
local function poisonMagnitude(percent)
	return mod("AilmentMagnitude", "MORE", percent, 0, KeywordFlag.Poison)
end

-- Engulf in Darkness, on the steep curve: 94% at level 13 (Blade of Night and Duplicity tabs here), 145% at level 20
-- (Null Trap on poe2db), 127% at level 18 (the amulet's copy; the curve gives 128%)
setSkillDamage(skills["EngulfInDarknessPlayer"], 0.94, steepCurve)
setSetDamage(skills["EngulfInDarknessPlayer"].statSets[1], 0.94, steepCurve)
for _, id in ipairs({ "BladeOfNightPlayer", "DuplicityPlayer", "NullTrapPlayer" }) do
	setSetDamage(findSet(skills[id], "Engulf in Darkness"), 0.94, steepCurve)
end
skills["EngulfInDarknessPlayer"].description = skills["EngulfInDarknessPlayer"].description .. LW .. "the Engulf in Darkness tab of Blade of Night and Duplicity shows 94%, and the level 18 amulet copy's 127% is on the same steep level curve as the traps' Hits.)"

-- Traps: each one's own Hit on the steep curve, from its level 13 Attack Damage
for id, damage in pairs({ FireTrapPlayer = 3.52, ElectrocutionTrapPlayer = 1.41, PoisonTrapPlayer = 4.74, ClusterTrapPlayer = 1.99, FreezingTrapPlayer = 1.41, ConcussiveTrapPlayer = 1.88, NullTrapPlayer = 3.05 }) do
	setSkillDamage(skills[id], damage, steepCurve)
	skills[id].description = skills[id].description .. " (Level curve: like every trap's Hit, its Attack Damage grows 1.54 times from level 13 to 20; that is measured on Freezing, Concussive and Null Trap, and assumed here.)"
end

-- Freezing Trap: Primary Explosion 141%, 26 Mana, creates 7 Small Explosions (32%, radius 1 metre); Ice Shards 100%
setSkillMana(skills["FreezingTrapPlayer"], 26)
setSetDamage(findSet(skills["FreezingTrapPlayer"], "Small Explosions"), 0.32)
setSetDamage(findSet(skills["FreezingTrapPlayer"], "Ice Fragments"), 1.00)
skills["FreezingTrapPlayer"].description = skills["FreezingTrapPlayer"].description .. LW .. "Cost 26 Mana, Primary Explosion 141% and creates 7 Small Explosions (8 at level 20 on poe2db), Small Explosions 32%, Ice Shards 100%. The Small Explosions are one Hit each here, not 7.)"

-- Concussive Trap: Shockwave 188%, Icy Blast 738%, 33 Mana. Embers converts to Fire and makes Ignited Ground (no Hit).
setSkillMana(skills["ConcussiveTrapPlayer"], 33)
setSetDamage(findSet(skills["ConcussiveTrapPlayer"], "Icy Blast (Frozen target)"), 7.38)
skills["ConcussiveTrapPlayer"].description = skills["ConcussiveTrapPlayer"].description:gsub(" The Day 1 level 13 tooltip's 188%% and 33 Mana do not sit on the same curve: a different build%.", "")
	.. LW .. "Cost 33 Mana, Shockwave 188%, Icy Blast 738%. The Day 1 188% is the same gem as poe2db's 290%: trap Hits are on a steeper level curve. Icy Blast follows the attack curve, which gives 1035% at level 20 where poe2db shows 1363%; level 20 uses poe2db's number.)"

-- Null Trap: 305%, 29 Mana, Cooldown 5.00s
setSkillMana(skills["NullTrapPlayer"], 29)
skills["NullTrapPlayer"].description = skills["NullTrapPlayer"].description .. LW .. "Cost 29 Mana, Attack Damage 305%, all Chaos, radius 3.2 metres. The Engulf in Darkness and Throw tabs were not shown.)"

-- Poison Trap: Explosion 473%, all Physical converted to Fire, inflicts Gaseous Poison as though Hitting
replaceSet(skills["PoisonTrapPlayer"], "Explosion (estimate)", statSet("Explosion", trapFlags, 4.73, {
	{ "active_skill_base_physical_damage_%_to_convert_to_fire", 100 },
}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" }, { poisonOnHit, skill("trapThrowIsAttack", true) }))
skills["PoisonTrapPlayer"].description = skills["PoisonTrapPlayer"].description:gsub(" %(Estimate: the Explosion tab was never opened; it is given this skill's own Attack Damage and none of its own modifiers%.%)", "")
	.. LW .. "the Gas Cloud is Gaseous Poison, 474%. Explosion: 473%, converts all Physical to Fire, and also inflicts Gaseous Poison as though Hitting. The Gas Cloud's radius grows 10% each second up to 40% (not modelled).)"

-- Cluster Trap: the bombs (Projectile tab): 94%, 15 bombs fired in a circle (the number cannot be modified), Detonation
-- Time 2 seconds, explosion radius 1.2 metres, 250% more Impale Magnitude, Impale on Hit
replaceSet(skills["ClusterTrapPlayer"], "Projectiles (estimate)", statSet("Bombs", { attack = true, area = true, projectile = true, trap = true }, 0.94, {
	{ "active_skill_impale_magnitude_+%_final", 250 },
	{ "active_skill_base_area_of_effect_radius", 12 },
	{ "base_number_of_projectiles", 15 },
}, { "is_area_damage" }, { mod("ImpaleChance", "BASE", 100), skill("trapThrowIsAttack", true) }))
skills["ClusterTrapPlayer"].description = skills["ClusterTrapPlayer"].description:gsub(" The Projectiles tab shows no numbers and is given the same Attack Damage%.", "")
	.. LW .. "Bombs: 94% (the cursor covers part of the line), 15 bombs fired in a circle, the number cannot be modified, Projectiles cannot Split, explode after 2 seconds, radius 1.2 metres. How many bombs hit one target is not known, so this is one bomb.)"

-- poe2db's level 20 readings stay exact at level 20, as for Ethereal Knives and Shroud; the curves land within 1% of
-- them except Concussive Trap's Icy Blast (1035% on the curve, 1363% on poe2db)
do
	local freezing, concussive, null = skills["FreezingTrapPlayer"], skills["ConcussiveTrapPlayer"], skills["NullTrapPlayer"]
	freezing.levels[20].cost = { Mana = 47 }
	findSet(freezing, "Small Explosions").levels[20].baseMultiplier = 0.44
	concussive.levels[20].cost = { Mana = 60 }
	findSet(concussive, "Icy Blast (Frozen target)").levels[20].baseMultiplier = 13.63
	null.levels[20].baseMultiplier = 4.71
	null.levels[20].cost = { Mana = 51 }
end

-- Fire Trap: "Inflicts Flammability with 400% more Magnitude" is the line PoB reads as its ignite chance multiplier
skills["FireTrapPlayer"].description = skills["FireTrapPlayer"].description .. LW .. "the same numbers; its 400% line is \"Inflicts Flammability with 400% more Magnitude\".)"

-- Viper Strike: the whole tooltip. 164%, 22 Mana, 85% of base; Virulent Burst 59%
daggerSkill({
	id = "ViperStrikePlayer", name = "Viper Strike", types = { SkillType.Area, SkillType.Melee, SkillType.MeleeSingleTarget, SkillType.Chaos, SkillType.Triggers },
	description = "Perform a noxious stab that Poisons enemies. If the target is further away, dash to them and Trigger Virulent Burst in addition to the stab. Ambushing a target Empowers your next few Melee Attacks to also Trigger Virulent Burst the first time they Hit a target." .. LW .. "Cost 22 Mana, Attack Speed 85% of base, Attack Damage 164%, +0.3 metres to Melee Strike Range, Hits Poison, 100% more Poison Magnitude, while Dual Wielding both weapons Hit separately with 25% less damage and targets can have one more of this skill's Poisons. Ambushing Empowers your next 3 Melee Attacks to Trigger Virulent Burst on Hit. Virulent Burst: 59%, Poisons on Hit with 200% more Magnitude, radius 1.4 metres. The extra Poison stack is not modelled. This replaces the estimate (113%).)",
	spec = { damage = 1.64, mana = 22, attackSpeed = -15 },
	statSets = {
		statSet("Viper Strike", { attack = true, melee = true }, nil, {
			{ "melee_range_+", 3 },
			{ "active_skill_damage_+%_final_while_dual_wielding", -25 },
		}, { dualWieldBoth }, { poisonOnHit, poisonMagnitude(100) }),
		statSet("Virulent Burst", { attack = true, area = true }, 0.59, {
			{ "active_skill_base_area_of_effect_radius", 14 },
		}, { "is_area_damage" }, { poisonOnHit, poisonMagnitude(200) }),
	},
})

-- Blade of Night: the Ambushing tab. 40% more Attack Speed, +0.5 metres, both weapons Hit separately at 35% less
replaceSet(skills["BladeOfNightPlayer"], "Ambushing (estimate)", statSet("Ambushing", { attack = true, melee = true, area = true }, nil, {
	{ "active_skill_attack_speed_+%_final", 40 },
	{ "active_skill_damage_+%_final_while_dual_wielding", -35 },
}, { "is_area_damage", dualWieldBoth }, { mod("MeleeWeaponRange", "BASE", 5) }))
skills["BladeOfNightPlayer"].description = skills["BladeOfNightPlayer"].description:gsub(" %(Estimate: the Ambushing tab was never opened; it is given this skill's own Attack Damage and none of its own modifiers%.%)", "")
	.. LW .. "Ambushing: 40% more Attack Speed, +0.5 metres to Melee Strike Range, while Dual Wielding both weapons Hit separately with 35% less damage. Engulf in Darkness 94%.)"

-- Pestilent Volley: the Gas Cloud has no Hit of its own (it Spreads the largest Poison); its detonation is 548% Fire
replaceSet(skills["PestilentVolleyPlayer"], "Gas Cloud (estimate)", silentStatSet("Gas Cloud"))
replaceSet(skills["PestilentVolleyPlayer"], "Explosion (estimate)", statSet("Explosion (detonated Gas Cloud)", { attack = true, area = true }, 5.48, {
	{ "active_skill_base_physical_damage_%_to_convert_to_fire", 100 },
}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" }))
skills["PestilentVolleyPlayer"].description = skills["PestilentVolleyPlayer"].description:gsub(" %(Estimate: the Gas Cloud, Explosion tabs were never opened; they are given this skill's own Attack Damage and none of their own modifiers%.%)", "")
	.. LW .. "Gas Cloud: no Attack Damage line, inflicts Gaseous Poison as though Hitting, radius grows 20% each second up to 80%. Explosion: 548% (last digit slightly soft), converts all Physical to Fire. All three tabs \"cannot\" something the Thai text does not name.)"

-- Shadow Assault: the Dashing Shade tab. 177%, Attack Speed 90% of base, Hits with both weapons while Dual Wielding
replaceSet(skills["ShadowAssaultPlayer"], "Shade Dash (estimate)", statSet("Dashing Shade", { attack = true, melee = true, area = true }, 1.77, {
	-- 90% of base, where the skill's own line is 110% of base
	{ "active_skill_attack_speed_+%_final", -18 },
}, { "is_area_damage", dualWieldBoth }))
skills["ShadowAssaultPlayer"].description = skills["ShadowAssaultPlayer"].description:gsub(" %(Estimate: the Shade Dash tab was never opened; it is given this skill's own Attack Damage and none of its own modifiers%.%)", "")
	.. LW .. "the same numbers. Dashing Shade: Attack Damage 177%, Attack Speed 90% of base, Hits with both weapons while Dual Wielding.)"

-- Shadow Extraction: the Backstab tab. 177%, both weapons Hit separately at 35% less while Dual Wielding
replaceSet(skills["ShadowExtractionPlayer"], "Backstab (estimate)", statSet("Backstab", { attack = true, melee = true }, 1.77, {
	{ "active_skill_damage_+%_final_while_dual_wielding", -35 },
}, { dualWieldBoth }))
skills["ShadowExtractionPlayer"].description = skills["ShadowExtractionPlayer"].description:gsub(" %(Estimate: the Backstab tab was never opened; it is given this skill's own Attack Damage and none of its own modifiers%.%)", "")
	.. LW .. "the same numbers, plus: can Consume Engulfed in Darkness one more time against Rare enemies and two more against Unique enemies. Backstab: 177%, while Dual Wielding both weapons Hit separately with 35% less damage.)"

-- Shroud: 66%, 45 Mana, Cooldown 7.40s at level 13. Cooldown is 8.00s at level 1 and 7.00s at level 20, so it falls with
-- level; past level 20 it keeps falling at the 13-20 rate. Level 20 keeps poe2db's exact 94% and 81 Mana.
do
	local shroud = skills["ShroudPlayer"]
	shroud.levels = gemLevels({ damage = 0.66, mana = 45, attackSpeed = -20, cooldown = 7.4 })
	for level, entry in ipairs(shroud.levels) do
		if level <= 13 then
			entry.cooldown = roundTo(8 - 0.6 * (level - 1) / 12, 2)
		else
			entry.cooldown = roundTo(math.max(4, 7.4 - 0.4 * (level - 13) / 7), 2)
		end
	end
	shroud.levels[20].baseMultiplier = 0.94
	shroud.levels[20].cost = { Mana = 81 }
	shroud.description = shroud.description .. LW .. "Cost 45 Mana, Cooldown 7.40s, Attack Damage 66%, Shades have 788 maximum Life. The cooldown falls with gem level: 8.00s at level 1, 7.40s at 13, 7.00s at 20.)"
end

-- Duplicity: 162% (the Day 2 level 9 slide's 125% is about 152% on the curve: that slide was an earlier build)
setSkillDamage(skills["DuplicityPlayer"], 1.62)
skills["DuplicityPlayer"].description = skills["DuplicityPlayer"].description .. LW .. "Attack Damage 162%, no Cost or Cooldown line, Shades have 641 maximum Life, Engulf in Darkness 94%. The level 9 slide's 125% is from an earlier build.)"

-- Detonate: Cost 12 Mana; Triggered Traps have 16% more area of effect (the level 9 slide said 26%)
setSkillMana(skills["DetonatePlayer"], 12)
skills["DetonatePlayer"].description = skills["DetonatePlayer"].description .. LW .. "Cost 12 Mana, has no sockets, Triggered Traps have 16% more area of effect. That replaces the level 9 slide's 26% and the 9 Mana read off a skill bar. The area and damage it adds to Traps are not modelled.)"

-- Blade Vortex: 16% (not 25%), 30% more Attack Speed while Dual Wielding (not 40%), blades break after 6 Hits (not 5).
-- 16% at level 13 is on the attack curve with the Day 1 15% at level 11, so the attack curve is used.
do
	local vortex = skills["BladeVortexPlayer"]
	setSkillDamage(vortex, 0.16)
	for level = 1, 40 do
		vortex.statSets[1].levels[level][1] = 30
	end
	vortex.description = vortex.description:gsub("which disintegrate after 5 Hits", "which disintegrate after 6 Hits")
		:gsub(" Attack Damage was seen as 15%% at level 11 and 25%% at level 13, and the Dual Wielding speed as 30%% and 40%%: other levels continue that straight line%.", "")
		.. LW .. "Cost 15.3 Mana per second, Attack Speed 160% of base, Attack Damage 16%, 30% more Attack Speed while Dual Wielding, Extraction radius 6 metres, blades destroyed after 6 Hits. 16% sits on the attack curve with the Day 1 level 11 tooltip's 15%; the Day 1 level 13 reading of 25% is dropped.)"
end

-- Eclipse: Cost 65 Mana. After the first 3 seconds it drains 8 Darkness per second, increasing by 50% each second;
-- 70% less Darkness gained while active; Shade durations are paused.
setSkillMana(skills["EclipsePlayer"], 65)
skills["EclipsePlayer"].description = "Build Glory by gaining Darkness. When you have maximum Glory, you may entreat Prospero for aid, binding your Shades to your will. While the Skill lasts, every Attack you make counts as being used from Stealth and your Shades cannot expire. However, your Darkness drains at an accelerating rate, and the Skill ends when you run out." .. LW .. "Cost 65 Mana, Cast Time 0.75s, Requires Any Martial Weapon or Unarmed. Requires 100 Glory to use. Attacks count as used from Stealth and pay their full Darkness cost. Pauses the duration of Shades. After the first 3 seconds, drains 8 Darkness per second, increasing by 50% each second. 70% less Darkness gained while active. Stealth, Darkness and Shades are not modelled.)"

-- Contingency Plan: Buff, Cost 57 Mana, Cooldown 50.00s, Requires a Trap. 36% increased Cooldown Recovery Rate (taken as
-- this skill's own); Empowered Traps deal 22% more damage. PoB applies the 22% to all Trap damage when the "Is the
-- skill Empowered?" option is on, although only the next few Traps are Empowered.
skills["ContingencyPlanPlayer"] = {
	name = "Contingency Plan",
	baseTypeName = "Contingency Plan",
	color = 2,
	description = "Refresh all of your Traps' cooldowns, and Empower the next few Traps you throw to deal more damage. Does not break Stealth." .. LW .. "Cost 57 Mana, Cooldown 50.00s, Requires a Trap. 36% increased Cooldown Recovery Rate; Empowered Traps deal 22% more damage. How many Traps are Empowered is not shown: the 22% applies to all Trap damage while \"Is the skill Empowered?\" is checked in the Configuration tab.)",
	skillTypes = { [SkillType.Buff] = true, [SkillType.Cooldown] = true, [SkillType.EmpowersOtherSkill] = true, },
	weaponTypes = trapWeaponTypes,
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = gemLevels({ mana = 57, cooldown = 50 }),
	statSets = {
		[1] = {
			label = "Contingency Plan",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = { },
			constantStats = { },
			stats = { },
			baseMods = {
				mod("CooldownRecovery", "INC", 36),
				mod("Damage", "MORE", 22, 0, KeywordFlag.Trap, { type = "GlobalEffect", effectType = "Buff" }, { type = "Condition", var = "Empowered" }),
			},
			levels = statSetLevels(),
		},
	},
}

-- Whispers of the Damned (new): Warcry, Cost 56 Mana, Cooldown 6.00s, Use Time 0.80s. Empowered Attacks Gain 42% of
-- Damage as extra Chaos Damage (while "Is the skill Empowered?" is checked). The linked fates are not modelled.
previewSkill({
	id = "WhispersOfTheDamnedPlayer", name = "Whispers of the Damned", color = 2, weaponTypes = nil, castTime = 0.8,
	types = { SkillType.Warcry, SkillType.Area, SkillType.Chaos, SkillType.Duration, SkillType.Nova, SkillType.Cooldown, SkillType.Buff, SkillType.EmpowersOtherSkill },
	description = "Whisper a malediction that condemns all who hear it to a shared fate. Chaos damage dealt to one linked target causes every other linked target to Lose Life equal to the Chaos damage dealt. Also Empowers your subsequent Attacks to deal extra Chaos damage. Does not break Stealth." .. LW .. "Warcry, Cost 56 Mana, Cooldown 6.00s, Use Time 0.80s, radius 6 metres, links enemies' fates for 8 seconds. Empowers 1 Attack per 10 Power of enemies in range, counting up to 50 Power. Empowered Attacks Gain 42% of Damage as extra Chaos Damage: applied to Attacks while \"Is the skill Empowered?\" is checked in the Configuration tab. The shared Life loss is not modelled.)",
	spec = { mana = 56, cooldown = 6 },
	statSets = {
		statSet("Whispers of the Damned", { }, nil, {
			{ "base_skill_effect_duration", 8000 },
			{ "active_skill_base_area_of_effect_radius", 60 },
		}, { }, {
			mod("DamageGainAsChaos", "BASE", 42, ModFlag.Attack, 0, { type = "GlobalEffect", effectType = "Buff" }, { type = "Condition", var = "Empowered" }),
		}),
	},
})
skills["WhispersOfTheDamnedPlayer"].skillTypes[SkillType.Attack] = nil

-- Whirling Blades (new): Cost 40 Mana, +0.60s added Attack Time, Attack Damage 65%, 20 Projectiles, 35% more Projectiles
-- while Dual Wielding, 250% more Impale Magnitude, Impales on Hit
daggerSkill({
	id = "WhirlingBladesPlayer", name = "Whirling Blades", types = { SkillType.Projectile, SkillType.Physical, SkillType.RangedAttack },
	description = "Spin forward and throw a volley of knives in a spiral around you, Impaling targets Hit. Multiple knives can hit the same target. When Ambushing, throws additional knives based on the amount of Darkness expended." .. LW .. "Cost 40 Mana, Added Attack Time +0.60s, Attack Damage 65%, 20 Projectiles, 1 more Projectile per Darkness expended when Ambushing, 35% more Projectiles while Dual Wielding, 250% more Impale Magnitude, Impales on Hit. How many knives hit one target is not known, so this is one knife; Darkness is not modelled.)",
	spec = { damage = 0.65, mana = 40 },
	statSets = {
		statSet("Whirling Blades", { attack = true, projectile = true }, nil, {
			{ "base_number_of_projectiles", 20 },
			{ "additional_weapon_base_attack_time_ms", 600 },
			{ "active_skill_impale_magnitude_+%_final", 250 },
		}, { }, {
			mod("ProjectileCount", "MORE", 35, 0, 0, { type = "Condition", var = "DualWielding" }),
			mod("ImpaleChance", "BASE", 100),
		}),
	},
})

-------------------------------------------------------------------------------------------------------- Support gems
-- poe2db lists 17 new supports. Those with a stat PoB can calculate are modelled; the rest carry their text so they
-- can be socketed and read. Fan The Flames is already in the exported data and is left alone.

-- Sand Disk stat sets carry a condition so that Sandstorm only boosts the disks
for _, ref in ipairs({ { "CyclonePlayer", 2 }, { "PerforatePlayer", 4 }, { "SandScourPlayer", 2 }, { "BladePlungePlayer", 5 },
	{ "MeleeOneHandSwordPlayer", 4 }, { "MeleeTwoHandSwordPlayer", 4 }, { "MeleeSwordSwordPlayer", 4 } }) do
	local set = skills[ref[1]].statSets[ref[2]]
	set.baseMods = set.baseMods or { }
	table.insert(set.baseMods, flag("Condition:SandDiskHit"))
end

-- def: id, name, color, description, requireSkillTypes, manaMultiplier, constantStats, baseMods, excludeSkillTypes
local function previewSupport(def)
	skills[def.id] = {
		name = def.name,
		description = def.description,
		color = def.color,
		support = true,
		requireSkillTypes = def.requireSkillTypes,
		addSkillTypes = { },
		excludeSkillTypes = def.excludeSkillTypes or { },
		gemFamily = { def.family or def.name },
		levels = {
			[1] = { levelRequirement = 0, manaMultiplier = def.manaMultiplier },
		},
		statSets = {
			[1] = {
				label = def.name,
				incrementalEffectiveness = 0.092720001935959,
				statDescriptionScope = "gem_stat_descriptions",
				baseFlags = { },
				constantStats = def.constantStats or { },
				stats = { },
				baseMods = def.baseMods,
				levels = {
					[1] = { actorLevel = 1, },
				},
			},
		},
	}
end

-- Calculated
previewSupport({
	id = "SupportElementalPenetrationPlayer", name = "Elemental Penetration", color = 3, manaMultiplier = 20,
	description = "Supports any Skill that Hits, making those Hits Penetrate target Elemental resistances." .. P2DB .. "Cost Multiplier 120%, Supported Skills Penetrate 30% of Enemy Elemental Resistances.)",
	requireSkillTypes = { SkillType.Damage, SkillType.Attack, SkillType.CrossbowAmmoSkill },
	constantStats = { { "base_penetrate_elemental_resistances_%", 30 } },
})
previewSupport({
	id = "SupportOverchannelPlayer", name = "Overchannel", color = 2,
	description = "Supports Channelling Skills. Channelling a Supported Skill for long enough causes it to deal more damage. Using a non-Channelling Skill immediately after you finish Channelling Empowers that Skill with the same bonus." .. P2DB .. "Gain Overchannel after Channelling Supported Skills for 1.5 seconds; Overchannel grants Skills 15% more damage. Calculated as always Overchannelled, which suits long channels; the Empower of the next Skill is not modelled.)",
	requireSkillTypes = { SkillType.Channel },
	baseMods = { mod("Damage", "MORE", 15) },
})
previewSupport({
	id = "SupportSandstormPlayer", name = "Sandstorm", color = 2,
	description = "Supports Skills which create Sand Disks, causing those Sand Disks to deal extra Lightning damage but less Physical damage." .. P2DB .. "Sand Disks created by Supported Skills Gain 40% of damage as extra Lightning Damage. The \"less Physical damage\" in its description has no number and is not included.)",
	requireSkillTypes = { SkillType.Attack },
	baseMods = { mod("DamageGainAsLightning", "BASE", 40, 0, 0, { type = "Condition", var = "SandDiskHit" }) },
})

-- Text only
for _, def in ipairs({
	{ "SupportGalvanisingBladesPlayer", "Galvanising Blades I", 2, 30, { SkillType.CreatesFissure }, "Supports Skills which create Buried Blades, causing you and Allies to gain more damage the more Buried Blades are nearby. (poe2db.tw: Cost Multiplier 130%. Buried Blades from Supported Skills grant 3% more damage with Melee weapons to you or Allies if within 2 metres; a maximum of 5 Blades can affect each target. Not modelled: it needs a Blade count.)", "Galvanising Blades" },
	{ "SupportErodingSandsPlayer", "Eroding Sands", 1, nil, { SkillType.Attack }, "Supports Skills which create Sand Disks, causing those Sand Disks to Break Armour on Hit. (poe2db.tw: at level 13, copying the level of the Sword Slash gem it is socketed into: Hits from Sand Disks created by Supported Skills Break 88 Armour. Not modelled.)" },
	{ "SupportShatteringParryPlayer", "Shattering Parry", 2, nil, { SkillType.Attack }, "Supports Skills which apply Parried, causing you to Break Armour on applying the Parried Debuff. (poe2db.tw: at level 1, copying the level of the gem it is socketed into: Break 50 Armour on applying the Parried Debuff. Not modelled.)" },
	{ "SupportRendingBladePlayer", "Rending Blade", 2, nil, { SkillType.MeleeSingleTarget }, "Supports Strikes you use yourself, causing a gigantic sword to periodically erupt from the earth on Hitting a target in front of you. (poe2db.tw: at level 2, copying the level of the Sword Slash gem: Cooldown 5.00s, Attack Damage 143%, blade length 4.5 metres. The triggered blade is not modelled.)" },
	{ "SupportImpalingBladePlayerTwo", "Impaling Blade II", 2, nil, { SkillType.MeleeSingleTarget }, "Supports Strikes you use yourself, causing a gigantic sword to periodically erupt from the earth on Hitting a target in front of you, impaling them. (poe2db.tw: copies the parent gem's level: Cooldown 5.00s, Attack Damage 343%, Impales on Hit, blade length 4 metres. The triggered blade is not modelled.)", "Impaling Blade" },
	{ "SupportGougePlayer", "Gouge", 1, nil, { SkillType.Attack }, "Supports Attacks you use yourself, causing them to carve Flesh Chunks from targets when inflicting Bleeding. (poe2db.tw: Supported Skills Trigger Flesh Chunks when they inflict Bleeding. The Flesh Chunks tab shows no numbers. Not modelled.)" },
	{ "SupportVampirismPlayer", "Vampirism", 2, nil, { SkillType.MeleeSingleTarget }, "Supports Strikes you use yourself, providing a powerful Vampiric Boost every few seconds. Cannot Support Skills used by Minions. (poe2db.tw: Supported Skills are Vampirically Boosted once every 6 seconds. What the Boost does was not shown. Not modelled.)" },
	{ "SupportVolatileShadesPlayer", "Volatile Shades", 3, nil, { SkillType.Attack }, "Supports Skills which create Shades, causing them to Trigger an explosion on death. (poe2db.tw: copies the parent gem's level: Attack Damage 125%, explosion radius 1.6 metres; modifiers to Shade damage also apply. Shades are not modelled.)" },
	{ "SupportGloriousCarnagePlayer", "Glorious Carnage", 1, nil, { SkillType.Attack, SkillType.Spell, SkillType.Buff }, "Supports Skills which can require Glory, causing them to generate Glory when you kill a target. (poe2db.tw: Supported Skills generate 1 Glory when you kill an enemy. Not modelled.)" },
	{ "SupportConcealPlayer", "Conceal", 2, 10, { SkillType.Attack, SkillType.Spell }, "Supports Skills which can put you into Stealth, causing them to grant you Darkness when they do. (poe2db.tw: Cost Multiplier 110%. Gain 10 Darkness when you enter Stealth with Supported Skills. Not modelled.)" },
	{ "SupportAbundantRemnantsPlayer", "Abundant Remnants I", 3, nil, { SkillType.GeneratesRemnants, SkillType.Attack }, "Supports Skills which create Remnants, causing those Skills to create additional Remnants. (poe2db.tw: 25% chance for Supported Skills to create an additional Remnant. Not modelled.)", "Abundant Remnants" },
	{ "SupportFromTheIcyBrinkPlayer", "From the Icy Brink", 3, nil, { SkillType.Minion }, "Supports Minion Skills which summon Reviving Minions. Supported Minions which have Revived Recently are empowered by the icy cold of death. (poe2db.tw: if they have Revived Recently, Supported Minions cause 200% more Freeze Buildup, Convert 100% of Physical Damage to Cold Damage and Gain 40% of Damage as Extra Cold Damage. Not modelled.)", "Crazed Minions" },
	{ "SupportInfernalEmpowermentPlayer", "Infernal Empowerment", 1, nil, { SkillType.EmpowersOtherSkill, SkillType.Warcry }, "Supports Skills that can Empower Skills other than themselves. Melee Attacks Empowered by Supported Skills will cause targets to Combust when Killed. (poe2db.tw: Combust copies the parent gem's level: Attack Damage 122%, all Fire, 10% more Fire Damage per 1 Power of the exploding Corpse, radius 1.6 metres. Not modelled.)" },
}) do
	previewSupport({ id = def[1], name = def[2], color = def[3], manaMultiplier = def[4], requireSkillTypes = def[5], description = def[6], family = def[7] })
end

----------------------------------------------------------------------------------------- Knight (Duelist ascendancy)
-- Skills granted by the Knight's notables (TreeData/1_0, built by Export/Predictions/build_1_0_tree.py from
-- spec_1_0.KNIGHT). Sources: vaal.tools/release-1-0/knight (ExileCon 2026 Day 1 2:27:40-2:30:17 and 5:34:56-5:35:01,
-- and an r/PathOfExile2 post of a Chinese world tour client, translated); the two Standards' tooltips come from a
-- Japanese tooltip in that post's comments. No numbers for any Hit, buff or minion were shown, so every skill here is
-- listed for its name, types and description only. Their stat sets either deal nothing or are disabled as unknown.
local KNIGHT = " (Preview, Knight ascendancy: "

local function ascendancySkill(def)
	previewSkill(def)
	local effect = skills[def.id]
	if not def.attack then
		effect.skillTypes[SkillType.Attack] = nil
	end
	return effect
end

-- Esteemed Mentor
ascendancySkill({
	id = "SummonSquirePlayer", name = "Summon Squire", color = 1, weaponTypes = nil,
	types = { SkillType.Minion, SkillType.Companion, SkillType.Persistent, SkillType.CreatesMinion, SkillType.CreatesCompanion },
	description = "Recruit a loyal Squire Companion who can be outfitted with weapons and armour and can use any melee Skill Gem." .. KNIGHT .. "granted by Esteemed Mentor. The Squire's equipment and skills are not modelled.)",
	spec = { mana = 0 },
	statSets = { silentStatSet("Summon Squire") },
})

-- Glorious Entrance
ascendancySkill({
	id = "LiberatorsChariotPlayer", name = "Liberator's Chariot", color = 1, weaponTypes = nil, attack = true,
	types = { SkillType.Melee, SkillType.Area, SkillType.Travel, SkillType.Movement, SkillType.Physical },
	description = "Requires Glory. Ride a chariot headlong into enemy ranks, scattering them, and Stunning them so that they wander in a drunken stupor, unable to act for a short time." .. KNIGHT .. "granted by Glorious Entrance. Glory cost, damage and stun duration were not shown.)",
	spec = { mana = 0 },
	statSets = { unknownStatSet("Mounted Charge", { attack = true, melee = true, area = true }) },
})

-- Honourbound
ascendancySkill({
	id = "HonourboundBladePlayer", name = "Honourbound Blade", color = 1, weaponTypes = nil, attack = true,
	types = { SkillType.Melee, SkillType.Area },
	description = "Granted by Honourbound, which also grants Valour: 5 every 2 seconds while a Rare or Unique monster is in your Presence, and 5 per 10 Glory consumed." .. KNIGHT .. "the skill's tooltip was not shown.)",
	spec = { mana = 0 },
	statSets = { unknownStatSet("Honourbound Blade", { attack = true, melee = true, area = true }) },
})

-- Bannerlord: one Standard per choice
local standardTypes = { SkillType.Banner, SkillType.Buff, SkillType.Persistent, SkillType.Area, SkillType.Triggers, SkillType.Duration }
for _, def in ipairs({
	{ "MarakethStandardPlayer", "Maraketh Standard", { SkillType.Projectile }, "A placed Banner periodically creates Whirlwinds that Slow and Blind enemies in their area. Firing Projectiles through a Whirlwind causes it to explode, dealing Damage, Knocking Back enemies and granting nearby allies a buff." .. KNIGHT .. "level 13, Requires Level 52, translated from Japanese. Creates 3 Whirlwinds when you place the Banner, then one every 2.3 seconds; Whirlwinds in the Banner's area gain 1 Stage every second; Cooldown Recovery Rate also applies to Whirlwind creation and Stage gain. Explosion damage and the buff were not shown.)", "Whirlwind explosion" },
	{ "KaruiStandardPlayer", "Karui Standard", { SkillType.Melee, SkillType.Slam }, "A placed Banner periodically creates earthen protrusions. Using a Warcry near a protrusion shatters it, dealing Slam Damage to nearby enemies and granting nearby allies a buff." .. KNIGHT .. "level 13, Requires Level 52, translated from Japanese. Creates 3 protrusions when you place the Banner, then one every 1.4 seconds; Cooldown Recovery Rate also applies to protrusion creation. Slam damage and the buff were not shown.)", "Shattered protrusion" },
	{ "VaalStandardPlayer", "Vaal Standard", { }, "Raise the Vaal standard to cover the battlefield in blood, empowering Attacks." .. KNIGHT .. "described in the reveal only; no tooltip was shown.)" },
	{ "EzomyteStandardPlayer", "Ezomyte Standard", { }, "An Ezomyte War Banner." .. KNIGHT .. "named on Bannerlord only; no tooltip was shown.)" },
	{ "KalguuranStandardPlayer", "Kalguuran Standard", { }, "A Kalguuran War Banner." .. KNIGHT .. "named on Bannerlord only; no tooltip was shown.)" },
}) do
	local types = { }
	for _, skillType in ipairs(standardTypes) do
		table.insert(types, skillType)
	end
	for _, skillType in ipairs(def[3]) do
		table.insert(types, skillType)
	end
	local statSets = { silentStatSet(def[2]) }
	if def[5] then
		table.insert(statSets, unknownStatSet(def[5], { area = true }))
	end
	ascendancySkill({ id = def[1], name = def[2], color = 1, weaponTypes = nil, types = types, description = def[4], spec = { mana = 0 }, statSets = statSets })
end

----------------------------------------------------------------------------------------- Infiltrator (Shadow ascendancy)
-- Skills granted by the Infiltrator's notables (TreeData/1_0, spec_1_0.INFILTRATOR). Source: the official 1.0 patch notes
-- (pathofexile2.com/community/post/683, Infiltrator_Part1/Part2.png), which show every granted skill's tooltip; earlier
-- vaal.tools/release-1-0/infiltrator, from the official reveal video. Ascendancy skills are shown at level 18 (Requires
-- Level 78) and Maligaro's Extraction at level 1. Values with no level curve keep the shown number at every level.
-- Cadigan's Forge grants existing skills (Leylines, Remnants of Kalguur, Conductive Runes, Fragments of the Past).
local INFILTRATOR = " (Preview, Infiltrator ascendancy: "

-- Perfect Crime
ascendancySkill({
	id = "ScapegoatPlayer", name = "Scapegoat", color = 2, weaponTypes = nil,
	types = { SkillType.Buff, SkillType.Persistent, SkillType.Triggers, SkillType.Duration, SkillType.Cooldown },
	description = "When you're caught in a sticky situation, a decoy is the perfect tool to throw pursuers off the scent. While active, being Hit Triggers the creation of a Shade near you." .. INFILTRATOR .. "granted by Perfect Crime, which also takes 20% of Damage from Hits from your nearest Shade's Life before you. Level 18: Cooldown 3.00s, Shades have 1433 maximum Life; quality gives Shades up to 20% increased maximum Life. Neither the Shades nor the damage they take are modelled.)",
	spec = { mana = 0, cooldown = 3 },
	statSets = { silentStatSet("Scapegoat") },
})

-- Target: The Lord's Labyrinth (level 18: Cooldown 0.40s (5 uses), Attack Damage 120%)
ascendancySkill({
	id = "DartTrapsPlayer", name = "Dart Traps", color = 2, weaponTypes = nil, attack = true,
	types = { SkillType.Projectile, SkillType.Triggered, SkillType.Hazard, SkillType.Cooldown },
	description = "This skill is Triggered when your Hazards are activated, and fires Maiming and Poisoning darts in a cross pattern." .. INFILTRATOR .. "granted by Target: The Lord's Labyrinth. Level 18: Cooldown 0.40s (5 uses), Attack Damage 120%, Hits inflict Poison, Maim on Hit, Fires 4 Projectiles in a circle; quality gives up to 20% increased Effect of Maim. Maim is not modelled. It is calculated as if used directly, at most once per Cooldown.)",
	spec = { damage = damageAt(18, 1.20), mana = 0, cooldown = 0.4, uses = 5 },
	statSets = {
		statSet("Dart Traps", { attack = true, projectile = true }, nil, { { "base_number_of_projectiles", 4 } }, { }, { mod("PoisonChance", "BASE", 100) }),
	},
})

-- The Grand Heist, option 1: "Grants Item: Maligaro's Perfection", an item with "Grants Skill: Level 1 Maligaro's
-- Extraction" and the implicit "Extract an additional Impale on Hit". ModParser reads the option's line as that skill.
-- Level 1: Cost 4.7 Mana per second, Attack Speed 130% of base, Attack Damage 10%, Requires Any Martial Weapon.
ascendancySkill({
	id = "MaligarosExtractionPlayer", name = "Maligaro's Extraction", color = 2, weaponTypes = nil, attack = true,
	types = { SkillType.Projectile, SkillType.Area, SkillType.Physical, SkillType.Channel },
	description = "Channel Maligaro's Power, extend your arm and rip the Impales from targets in front of you, pulling the shards into your grasp. Releasing the Skill fires the shards." .. INFILTRATOR .. "granted at level 1 by Maligaro's Perfection, the item The Grand Heist's first option grants; the item also has \"Extract an additional Impale on Hit\". Level 1: Cost 4.7 Mana per second, Attack Speed 130% of base, Attack Damage 10%. Extraction Hits up to 4 targets per Attack time, Removes Impales from Corpses instead if no target was Hit, Cannot Impale, Modifiers to Attack speed also affect this Skill's cost, Extraction radius is 6 metres, Can extract up to 50 Impales per use; quality adds up to 2 targets per Attack time. Impale Extraction is not modelled, and the Blades tab shows no numbers.)",
	spec = { damage = damageAt(1, 0.10), manaPerSecond = costAt(1, 4.7), attackSpeed = 30 },
	statSets = {
		-- one Impale Extracted per Hit, plus Maligaro's Perfection's "Extract an additional Impale on Hit" (the only source of
		-- this skill, so it is part of the skill here). Used by the Impale rotation calc (CalcPerform, calcMaligaroRotation)
		statSet("Extraction", { attack = true, area = true }, nil, { { "active_skill_base_area_of_effect_radius", 60 } }, { "is_area_damage" }, { skill("impalesExtractedPerHit", 2) }),
		unknownStatSet("Blades", { attack = true, projectile = true }),
	},
})

-- The Grand Heist, option 2 (level 18: Cost 78 Mana)
ascendancySkill({
	id = "IzarosPrototypePlayer", name = "Izaro's Prototype", color = 2, weaponTypes = nil,
	types = { SkillType.Area, SkillType.Duration, SkillType.Nova },
	description = "Raise Izaro's Prototype Totem, which holds your Hazards in stasis, preventing them from being Triggered by enemies. It periodically releases a Pulse, detonating and Rearming the Hazards." .. INFILTRATOR .. "an option of The Grand Heist. Level 18: Cost 78 Mana, Totem duration is 10 seconds, Limit 1 Totem, Totem has +55% to all Elemental Resistances and +25% to Chaos Resistance, Pulse radius is 4 metres, Pulses every 2 seconds, Modifiers to Cooldown Recovery Rate also apply to Pulse frequency; quality adds up to 2 seconds to Totem duration. The Totem and its Pulses are not modelled.)",
	spec = { mana = costAt(18, 78) },
	statSets = { silentStatSet("Izaro's Prototype") },
})

-- The Grand Heist, option 3 (level 18, no cost or reservation shown)
ascendancySkill({
	id = "CadigansMasterworkPlayer", name = "Cadigan's Masterwork", color = 2, weaponTypes = nil,
	types = { SkillType.Buff, SkillType.Persistent },
	description = "You are accompanied by a Masterwork Verisium Sentry that grants you random Runic Modifiers. The Modifiers granted change randomly between areas." .. INFILTRATOR .. "an option of The Grand Heist. Level 18: 52% chance to grant one Runic Modifier, 35% chance to grant two Runic Modifiers, 13% chance to grant three Runic Modifiers. Which Runic Modifiers can be granted has not been shown, so none are applied.)",
	spec = { mana = 0 },
	statSets = { silentStatSet("Cadigan's Masterwork") },
})

----------------------------------------------------------------------------------------- Assassin (Shadow ascendancy)
-- Skills granted by the Assassin's notables (TreeData/1_0, spec_1_0.ASSASSIN). Source: the official 1.0 patch notes
-- (pathofexile2.com/community/post/683, Assassin_Tree_Part1/Part2.png), level 18 tooltips (Requires Level 78). Values with
-- no level curve keep the shown number at every level.
local ASSASSIN = " (Preview, Assassin ascendancy: "

-- Veil of Night / Elusive Shade (the two options of one choice node); level 18: Cooldown 8.00s, Cast Time Instant
ascendancySkill({
	id = "IntoTheShadowsPlayer", name = "Into the Shadows", color = 2, weaponTypes = nil,
	types = { SkillType.Spell, SkillType.Triggered, SkillType.InbuiltTrigger, SkillType.Area, SkillType.Duration, SkillType.Cooldown },
	description = "Your supernaturally enhanced reflexes allow you to turn the tables on enemies. This Skill is automatically Triggered when you are Hit, causing you to enter Stealth, create a Shade, and dull the senses of enemies around you, reducing their ability to detect you as if they were Blinded." .. ASSASSIN .. "granted by Veil of Night and by Elusive Shade. Level 18: Cooldown 8.00s, Cast Time Instant. Cannot be detected for 2 seconds after entering Stealth, Shades have 1433 maximum Life, Dulls the senses of enemies within 10 metre radius, Enemy senses are dulled for 4 seconds; quality gives up to 20% increased Cooldown Recovery Rate. Stealth is the \"Are you in Stealth?\" config.)",
	spec = { mana = 0, cooldown = 8 },
	statSets = { silentStatSet("Into the Shadows") },
})

-- First Blood (level 18: Cost 80 Mana, Cooldown 9.00s, Cast Time 0.60s, Requires Any Martial Weapon or Unarmed)
local bloodstalker = ascendancySkill({
	id = "BloodstalkerPlayer", name = "Bloodstalker", color = 2, weaponTypes = nil, attack = true,
	types = { SkillType.Triggers, SkillType.Projectile, SkillType.Area, SkillType.Duration, SkillType.Cooldown, SkillType.Chains, SkillType.Physical },
	description = "Single out your prey and close in for the kill, entering Stealth and creating a Shade. A random nearby enemy is chosen as your Prey, and all other nearby enemies are Deathtouched, reducing their detection range. Killing your Prey heals you and Triggers a bloodsoaked dagger that Chains between Deathtouched enemies. This Skill can be used while using other Skills to interrupt them." .. ASSASSIN .. "granted by First Blood. Level 18: Cost 80 Mana, Cooldown 9.00s, Cast Time 0.60s. Shades have 1433 maximum Life, Deathtouch radius is 10 metres, 10% increased Movement Speed while in Stealth, Your Prey is singled out for 8 second duration, Recover 15% of maximum Life when your Prey is slain, Killing an enemy resets this Skill's Cooldown if it has no uses available and you are not in Stealth; quality gives up to 20% increased Cooldown Recovery Rate. The Death's Dagger tab shows no numbers.)",
	spec = { mana = costAt(18, 80), cooldown = 9 },
	statSets = {
		silentStatSet("Bloodstalker"),
		unknownStatSet("Death's Dagger", { attack = true, projectile = true }),
	},
})
bloodstalker.castTime = 0.6

-- Marked for Death (level 18: Cost 59 Mana, Cooldown 1.00s, Use Time 0.50s). Activating the Mark (Immobilising the target)
-- inflicts 10 Critical Weakness with 42% increased Magnitude: the "Is the enemy Critically Weak" config, whose stacks
-- each give 1.42% Critical Hit Chance.
local assassinsMark = ascendancySkill({
	id = "AssassinsMarkPlayer", name = "Assassin's Mark", color = 2, weaponTypes = nil,
	types = { SkillType.Mark, SkillType.Duration, SkillType.Cooldown, SkillType.Limit, SkillType.Triggerable, SkillType.UsableWhileMoving },
	description = "Mark a target, making them more susceptible to being Immobilised. Immobilising the target Activates the Mark, inflicting potent Critical Weakness and Consuming the Mark." .. ASSASSIN .. "granted by Marked for Death. Level 18: Cost 59 Mana, Cooldown 1.00s, Use Time 0.50s. Limit 1 Marked target, Hits against Marked target cause 34% increased Immobilisation buildup, Marked target is Frozen, Electrocuted, Stunned or Pinned when Hit while Primed for the corresponding Debuff, Inflict 10 Critical Weakness with 42% increased Magnitude on the target when Activated, Mark duration is 4 seconds; quality gives up to 20% more increased Immobilisation buildup. The Critical Weakness is the \"Is the enemy Critically Weak\" config; the buildup and Priming are not modelled.)",
	spec = { mana = costAt(18, 59), cooldown = 1 },
	statSets = {
		statSet("Assassin's Mark", { duration = true }, nil, { { "base_skill_effect_duration", 4000 } }, { }, {
			skill("debuff", true),
			flag("ApplyCriticalWeakness"),
			mod("CriticalWeaknessMagnitude", "MAX", 42),
		}),
	},
})
assassinsMark.castTime = 0.5

------------------------------------------------------------------------------ 1.0 patch notes: new active skills
-- The 1.0.0 patch notes list 51 "Added a new Skill" lines (poe2db.tw/us/Version_1.0.0, translated from the Tencent
-- notes). The list is in alphabetical order of GGG's English names, so a translated name that matches no gem can be
-- placed by its neighbours. Translated names that are skills already in this file:
--   Bloodsoaked Blade = Bloodied Blade, Echoing Strike = Echoing Strikes, Blade of Thunder = Blade Conduit,
--   Blade Blast = Blade Plunge, Scavenge = Scrap Collector ("Scavenge the battlefield for scrap parts"),
--   Smoke Cloak = Shroud ("Cloak yourself in shadow"; listed between Shock and Awe and Slicing Winds),
--   Blind Fury = Blood Rage (the Chinese name links to poe2db's Blood_Rage page).
-- "Exsanguinate" is poe2db's guess for a Chinese name that is not Exsanguinate's Chinese name; it sorts between
-- Ethereal Knives and Fire Trap. The official English notes name it Eviscerate (see the p12/classes block at the end).
-- The rest are new here. Sources: poe2db.tw gem pages and vaal.tools/release-1-0 (Act 5 podcast and Duelist footage).
-- Lacerate and Cobra Lash are named by the game data (poe2db ActiveSkills pages carry the same Chinese names
-- as the notes). The official English notes have no Lacerate: its Chinese name (破空斩) sorts between Intimidate and
-- Molten Forge, where the official list has only Jagged Edge, so the gem is shown as Jagged Edge (id kept). Sand Surge
-- (流沙冲击, between Sand Scour and Scrap Collector) is officially Sandblast. Gladiator's Prowess and Shock and Awe are
-- official names with nothing else known.
do
	-- Rain of Steel (level 13; poe2db.tw and vaal.tools, Munich Duelist footage 0:49): Cost 41 Mana, Attack Speed 50% of
	-- base, Attack Damage 282%, Requires 40 Glory. Fires 18 Projectiles in a 9 by 3 metre storm, impact radius 0.8 metres.
	-- How many swords hit one target is unknown, so it shows one sword's average Hit. Glory is not modelled.
	previewSkill({
		id = "RainOfSteelPlayer", name = "Rain of Steel", color = 1, weaponTypes = oneHandOrTwoHandSword,
		types = { SkillType.Area, SkillType.Melee, SkillType.Projectile, SkillType.Triggers, SkillType.Sustained, SkillType.Duration },
		description = "Build Glory by Heavy Stunning enemies. When you have maximum Glory, you can call forth a hail of swords at the target location. Each sword damages enemies as it lands and leaves behind a Buried Blade." .. P2DB .. "level 13: Cost 41 Mana, Attack Speed 50% of base, Attack Damage 282%. Requires 40 Glory to use; generates 200% of Monster Power as Glory when you Heavy Stun a target. Fires 18 Projectiles which Trigger Buried Blade on impact, +10 to Limit for Buried Blade Triggered this way. Storm 9 by 3 metres, impact radius 0.8 metres. Shown as one sword's average Hit: how many of the 18 hit one target is unknown. Glory is not modelled, and the Buried Blade tab shows no numbers.)",
		spec = { damage = 2.82, mana = 41, attackSpeed = -50 },
		statSets = {
			statSet("Sword Impact", { attack = true, area = true, projectile = true }, nil, {
				{ "active_skill_base_area_of_effect_radius", 8 },
			}, { "is_area_damage", "base_skill_show_average_damage_instead_of_dps" }),
			unknownStatSet("Buried Blade", { attack = true, area = true }),
		},
	})

	-- Arcane Parry (level 13; poe2db.tw and vaal.tools, Act 5 podcast 57:28): Reservation 30 Spirit
	utilitySkill({
		id = "ArcaneParryPlayer", name = "Arcane Parry", spirit = 30, unknown = { "Arcane Wave" },
		types = { SkillType.Buff, SkillType.Persistent, SkillType.HasReservation, SkillType.Triggers, SkillType.Duration },
		description = "While active, imbues your Parry with Arcane Force over time. When fully imbued, your next successful Parry will Trigger an Arcane Wave, applying the Parried Debuff to all enemies Hit and enhancing your weapons with Mana Leech for a short duration." .. P2DB .. "level 13: Reservation 30 Spirit. Fully imbues your Parry in 4 seconds; +4 metres to Parry Range while fully Imbued. The Arcane Wave tab shows no numbers and the Mana Leech is not modelled, so this only reserves Spirit.)",
	})
	skills["ArcaneParryPlayer"].color = 1

	-- Seething Metal (level 13; vaal.tools, Act 5 podcast 57:15, a partly hidden tooltip): Reservation 30 Spirit, Requires a Sword
	utilitySkill({
		id = "SeethingMetalPlayer", name = "Seething Metal", spirit = 30, weaponTypes = oneHandOrTwoHandSword, unknown = { "Floating Swords" },
		types = { SkillType.Buff, SkillType.Persistent, SkillType.HasReservation, SkillType.Area, SkillType.Projectile, SkillType.Triggers, SkillType.Duration },
		description = "While active, Buried Blades in your Presence are Liquefied into floating swords that travel with you, and the accumulated swords are fired at enemies. (Preview, vaal.tools from the Act 5 podcast, level 13: Reservation 30 Spirit, Requires One Hand Sword or Two Hand Sword, Can have up to 8 floating swords. Most of the tooltip was covered; Cooldown Recovery Rate modifies Buried Blade Liquefying, and modifiers to the number of Projectiles give a Surpassing chance for an additional sword. This text is pieced together from those fragments. The swords' damage was not shown, so this only reserves Spirit.)",
	})
	skills["SeethingMetalPlayer"].color = 1

	-- Cloak of Darkness (level 14; poe2db.tw and vaal.tools, Act 5 podcast 57:05): Reservation 60 Spirit
	utilitySkill({
		id = "CloakOfDarknessPlayer", name = "Cloak of Darkness", spirit = 60,
		types = { SkillType.Buff, SkillType.Persistent, SkillType.HasReservation },
		description = "Coalesce the shadows around you to protect you from harm. While active, any Darkness that you consume will be converted into Guard." .. P2DB .. "level 14: Reservation 60 Spirit, Requires Level 58. Gain 10 Guard per Darkness consumed; Guard duration is 4 seconds. Darkness is not modelled, so this only reserves Spirit.)",
	})

	-- Jagged Edge (Lacerate in the game files) and Cobra Lash: in the game files (poe2db ActiveSkills pages), with no gem tooltip anywhere
	previewSkill({
		id = "LaceratePlayer", name = "Jagged Edge", color = 1,
		weaponTypes = { ["One Hand Sword"] = true, ["Two Hand Sword"] = true, ["One Hand Axe"] = true, ["Two Hand Axe"] = true },
		types = { SkillType.Area, SkillType.Melee, SkillType.Physical, SkillType.AttackInPlace },
		description = "Slashes twice, releasing waves of force that damage enemies they hit. Enemies in the middle of the slashes can be hit by both. The slashes will have a chance to inflict Bleeding in Blood Stance, or have a wider angle in Sand Stance. Can be used with Axes and Swords. (Preview: the game files' description of Lacerate (poe2db.tw ActiveSkills), the skill the Chinese 1.0 notes list where the official English notes list Jagged Edge. The official notes put Jagged Edge under the Shadow, so the name match and the Axe/Sword requirement may be wrong. No tooltip with numbers has been shown, so it can't be calculated yet.)",
		spec = { mana = 0 },
		statSets = { unknownStatSet("Slashes", { attack = true, melee = true, area = true }) },
	})
	previewSkill({
		id = "CobraLashPlayer", name = "Cobra Lash", color = 2, weaponTypes = nil,
		types = { SkillType.RangedAttack, SkillType.Projectile, SkillType.ProjectilesFromUser, SkillType.Damage, SkillType.Triggerable, SkillType.Chaos, SkillType.Chains, SkillType.AttackInPlace },
		description = "Fires a poisonous projectile based on your weapon that will chain between enemies. (Preview: the game files' description (poe2db.tw ActiveSkills); its weapon and numbers have not been shown, so it can't be calculated yet.)",
		spec = { mana = 0 },
		statSets = { unknownStatSet("Cobra Lash", { attack = true, projectile = true }) },
	})

	-- Named only in the patch notes. Neither their kind nor their numbers are known.
	for _, def in ipairs({
		{ "GladiatorsProwessPlayer", "Gladiator's Prowess", "New Class: The Duelist" },
		{ "SandblastPlayer", "Sandblast", "New Class: The Duelist; the Chinese notes' name is the monster skill Sandblast's" },
		{ "ShockAndAwePlayer", "Shock and Awe", "New Class: The Duelist" },
	}) do
		previewSkill({
			id = def[1], name = def[2], color = 4, weaponTypes = nil, types = { },
			description = "(Preview: named only in the official 1.0 patch notes (" .. def[3] .. "). What it does has not been shown.)",
			spec = { mana = 0 },
			statSets = { unknownStatSet(def[2], { }) },
		})
		skills[def[1]].skillTypes[SkillType.Attack] = nil
	end

	-- Scrap Collector (Scavenge in the notes) now has a tooltip (level 12; poe2db.tw and vaal.tools): Reservation 30 Spirit,
	-- Persistent, Remnant. It replaces the Act 5 demo's buff icon text.
	local scrap = skills["ScrapCollectorPlayer"]
	scrap.skillTypes[SkillType.Persistent] = true
	scrap.skillTypes[SkillType.HasReservation] = true
	scrap.skillTypes[SkillType.GeneratesRemnants] = true
	for _, entry in ipairs(scrap.levels) do
		entry.cost = nil
		entry.spiritReservationFlat = 30
	end
	scrap.description = "Scavenge the battlefield for scrap parts to use as explosives. While active, your Traps and Grenades leave behind Scrap Remnants when they detonate. Collecting Scraps will let you gain Ordnance which allow extra uses of your Trap and Grenade cooldowns." .. P2DB .. "level 12: Reservation 30 Spirit, Requires Level 46. 58% Surpassing Chance to spawn a Scrap Part Remnant when one of your Grenades or Traps Detonates; Scrap Remnants last for 8 seconds; Gain an Ordnance after collecting 4 Scrap Parts; Ordnance can be used to bypass the cooldown of Grenade and Trap Skills; Maximum 3 Ordnance. Remnants and Ordnance are not modelled, so this only reserves Spirit.)"

	-- Grim Bargain: vaal.tools shows a level 13 tooltip (ExileCon Day 2 52:08): still 60 Spirit, Gain 3 Darkness on Critical Hit
	skills["GrimBargainPlayer"].description = skills["GrimBargainPlayer"].description:gsub("%)$", " A later level 13 tooltip (vaal.tools, ExileCon Day 2) shows Reservation 60 Spirit and Gain 3 Darkness on Critical Hit.)")
end

----------------------------------------------------------------------------------------------------- Unique item rework skills (1.0 patch notes)
-- Skills granted by the reworked uniques of the 1.0 patch notes (poe2db Version_1.0.0, "Unique Item Changes"). Only the
-- notes' descriptions exist: no tooltip numbers, costs or levels were shown, so each is a stat set with previewUnknown
-- (calculating it as the main skill is disabled) and the granting items say "Level (1-20)". Executioner is the exception:
-- the 100% increased Culling Strike Threshold moved from Myris Uxor into the buff and applies while the gem is active.
local function uniqueReworkSkill(id, name, color, types, item, description)
	local skillTypes = { }
	for _, typeName in ipairs(types) do
		table.insert(skillTypes, SkillType[typeName])
	end
	return ascendancySkill({
		id = id, name = name, color = color, weaponTypes = nil, fromItem = true,
		types = skillTypes,
		description = description .. " (Preview, 1.0 patch notes, granted by " .. item .. ". No numbers were published.)",
		spec = { mana = 0 },
		statSets = { unknownStatSet(name, { }) },
	})
end
uniqueReworkSkill("FlamewalkerPlayer", "Flamewalker", 3, { "Fire" }, "Birth of Fury", "While active, stride forth with the glorious aid of Ngamahu, leaving a trail of Ignited Ground with every step. Ignites inflicted by this Skill are able to Spread.")
uniqueReworkSkill("CandlemakersIncineratePlayer", "Candlemaker's Incinerate", 3, { "Spell", "Fire", "Channel", "Area" }, "The Candlemaker", "Conjures a torrent of Fire from your hand, Igniting enemies in front of you. The flames grow stronger the longer you Channel. Consumes a Fire Infusion if possible to gain massively increased Range and apply Exposure.")
uniqueReworkSkill("ShadowIllusionPlayer", "Shadow Illusion", 3, { "Buff", "Persistent" }, "Gloomform", "While the Skill is active, each Dodge Roll creates a short-lived Shade. Shades created this way have 1 Life and explode if destroyed by an enemy Hit. Being Hit while Sprinting also triggers the same explosion.")
uniqueReworkSkill("BonespearFieldPlayer", "Bonespear Field", 3, { "Area", "Physical", "Duration" }, "The Infinite Pursuit", "Stomps the ground, causing a field of bone spears to burst out of the ground in front of you. The spears remain for a duration, or explode when enemies touch them, damaging, Maiming and Impaling them.")
uniqueReworkSkill("BastionOfLightPlayer", "Bastion of Light", 3, { "Buff", "Persistent", "Area" }, "Obern's Bastion", "While stationary, Bastion of Light begins to charge. Once fully charged, it creates Consecrated Ground beneath you and grants you the Bastion of Light Buff, which provides Life Regeneration, Movement Speed, immunity to Elemental Ailments and immunity to Light Stun.")
uniqueReworkSkill("SerpentBearerPlayer", "Serpent Bearer", 2, { "Chaos", "Area", "Persistent" }, "Quatl's Molt", "While active, this Skill stores Venom while you Sprint. When your Sprint ends, this Skill is Triggered to unleash the stored Venom to damage and apply Necrotic Poison to enemies around you.")
uniqueReworkSkill("ThunderousImpactPlayer", "Thunderous Impact", 3, { "Lightning", "Area", "Triggerable" }, "Thunderstep", "Triggered when you land after using a Leap Skill. Slams the ground with the power of thunder, dealing Attack Damage that is not based on your equipped weapon and leaving Shocked Ground in the area.")
uniqueReworkSkill("AnchorDropPlayer", "Anchor Drop", 1, { "Area", "Physical", "Triggerable" }, "Tidebreaker", "After Heavy Stunning a Rare or Unique enemy, you receive the aid of the Brine King, who sends a massive Anchor falling from the sky onto your target. It Slams into the ground after a short delay, dealing immense damage and Crushing enemies.")
ascendancySkill({
	id = "ExecutionerPlayer", name = "Executioner", color = 1, weaponTypes = nil, fromItem = true,
	types = { SkillType.Buff, SkillType.Persistent },
	description = "Grants 100% increased Culling Strike Threshold and increased Damage against enemies on Low Life. (Preview, 1.0 patch notes, granted by Myris Uxor. Only the Culling Strike Threshold has a number; the increased Damage against enemies on Low Life was not given and is not modelled.)",
	spec = { mana = 0 },
	statSets = { statSet("Executioner", { }, nil, { }, { }, { mod("CullPercent", "INC", 100, 0, 0, { type = "GlobalEffect", effectType = "Buff" }) }) },
})

----------------------------------------------------------------------------------- 1.0 patch notes: ascendancy changes
-- Skills granted by the ascendancy notables the 1.0 patch notes add or rework (poe2db.tw/us/Version_1.0.0, translated
-- from the Tencent notes; names from the official English notes, pathofexile2.com/community/post/683; TreeData/1_0,
-- spec_1_0.ASCENDANCY_PATCHES). The notes describe each skill but give no
-- numbers, so every part that would deal damage or grant a buff is a numberless stat set, disabled with a "Preview:"
-- reason. The Infernal Pact skills of the notes are the Covenants in the Infernalist section below (vaal.tools names).
local PATCH_NOTES = " (Preview, 1.0 patch notes: "

-- Blood Mage: Dominion of Blood ("Blood Dominion" in the translated notes)
ascendancySkill({
	id = "DominatePlayer", name = "Dominate", color = 3, weaponTypes = nil,
	types = { SkillType.Spell, SkillType.Area, SkillType.AppliesCurse, SkillType.Minion, SkillType.CreatesMinion, SkillType.Duration },
	description = "Curses all targets in an area after a short delay, summoning any slain monsters under your control for a short duration." .. PATCH_NOTES .. "granted by Dominion of Blood. The Curse's effect, the delay and the summoned monsters have no known numbers.)",
	spec = { mana = 0 },
	statSets = { unknownStatSet("Dominate", { spell = true, area = true, curse = true }) },
})

-- Blood Mage: Blood Barbs (reworked) grants Exsanguinate. The notes' description (chaining tendrils of blood in a cone,
-- Physical Damage) matches 0.5's exported Exsanguinate (Data/Skills/act_int.lua), so that skill is granted. The notes say
-- the tendrils inflict Corrupted Blood rather than Bleeding, so its Bleed on Hit is removed there; set the "Enemy
-- Corrupted Blood" config option for the Corrupted Blood effect. The official English notes confirm the name.

-- Blood Mage: Sanguine Tides (reworked; "Tide of Blood" in the translated notes) grants Blood Reservoir ("Blood Vessel")
ascendancySkill({
	id = "BloodReservoirPlayer", name = "Blood Reservoir", color = 3, weaponTypes = nil,
	types = { SkillType.Spell, SkillType.Damage, SkillType.Physical, SkillType.Area, SkillType.Duration, SkillType.Buff },
	description = "While active, stores blood equal to a percentage of the Life you recover from Leech. Using this Skill violently expels the stored blood, damaging enemies around you for a short duration." .. PATCH_NOTES .. "granted by Sanguine Tides. The stored portion and the damage have no known numbers.)",
	spec = { mana = 0 },
	statSets = { unknownStatSet("Expelled blood", { spell = true, area = true, duration = true }) },
})

-- Infernalist: Loyal Hellhound's Infernal Hounds are no longer Companions and have a Command Skill (granted with Summon
-- Infernal Hound, see Data/Gems.lua). Name, cast time and text from the ExileCon 2026 Day 1 tooltip (vaal.tools/release-1-0);
-- the explosion is dealt by the Hound (minion skill InfernalHoundInstabilityMinion, asctree block at the end of this file).
local houndCommand = ascendancySkill({
	id = "CommandInfernalHoundChargePlayer", name = "Command: Instability", color = 3, weaponTypes = nil,
	types = { SkillType.CommandsMinions, SkillType.Fire, SkillType.Area },
	description = "Activate to Command one of your Infernal Hounds to charge at a target, leap at it and explode, dealing a large amount of Fire damage." .. PATCH_NOTES .. "granted with Summon Infernal Hound by Loyal Hellhound; ExileCon 2026 Day 1 tooltip: Cast Time 1.00s, deals 1632 to 2447 Fire Damage, explosion radius 1.9 metres at level 20. The damage is calculated as the Hound's minion skill.)",
	spec = { mana = 0 },
	statSets = { silentStatSet("Command: Instability") },
})
houndCommand.castTime = 1
houndCommand.hidden = true

-- Acolyte of Chayula: Order of the Keepers ("Order of the Guardians" in the translated notes) grants Keeper of the Flame
ascendancySkill({
	id = "KeeperOfTheFlamePlayer", name = "Keeper of the Flame", color = 2, weaponTypes = nil,
	types = { SkillType.Minion, SkillType.Companion, SkillType.Persistent, SkillType.CreatesMinion, SkillType.CreatesCompanion },
	description = "Grants you a Companion, a Keeper of the Flame, which uses socketed Quarterstaff Attacks." .. PATCH_NOTES .. "granted by Order of the Keepers. The Keeper, its reservation and its socketed Quarterstaff Attacks are not modelled.)",
	spec = { mana = 0 },
	statSets = { silentStatSet("Keeper of the Flame"), unknownStatSet("Keeper Quarterstaff attacks", { attack = true, melee = true }) },
})

-- Acolyte of Chayula: Shared Teachings grants Dreamer's Path ("Way of the Dreamer" in the translated notes)
ascendancySkill({
	id = "DreamersPathPlayer", name = "Dreamer's Path", color = 2, weaponTypes = nil,
	types = { SkillType.Travel, SkillType.Area, SkillType.Chaos, SkillType.Damage },
	description = "Take the position of your Keeper of the Flame, exploding the body you left behind. You or your Keepers' Melee Hits grant the other Flame Training, Gaining extra Chaos damage with Attacks per stack." .. PATCH_NOTES .. "granted by Shared Teachings. The explosion and Flame Training have no known numbers.)",
	spec = { mana = 0 },
	statSets = { unknownStatSet("Body explosion", { area = true }), unknownStatSet("Flame Training", { }) },
})


------------------------------------------------------------------------------- 1.0 patch notes: new support gems
-- Every "Added a new (Lineage) Support Gem" line of the 1.0.0 patch notes (poe2db.tw/us/Version_1.0.0, translated from
-- the Tencent notes) is a selectable support. The poe2db sweep above already has 14 of them. The rest are here, except
-- the six the official English notes showed were not existing gems (Bloodthirst, Excision, Imminent Doom, Pinned) or
-- were missing from the translation (Beguiling Shades, Skitterbots): see "p12/sup-a" at the end of this file.
-- Names: a gem shown in English footage keeps that name (vaal.tools links its own translation of the notes to the gem
-- page: "Open Wounds" is Open Wound, "Windblade" is Wind Blades, "Amplify" is Amplification). Every other gem keeps the
-- poe2db translation, and its description gives vaal.tools' translation as well.
-- Colours and attributes: from a tooltip's "Support Requirements" where one was seen; otherwise a guess from the gem's
-- theme, which only decides the socket colour.
-- Calculated: Amplification, Open Wound, Open Wound II. Every other gem here is text only: no tooltip numbers were
-- seen, or the mechanic (Buried Blades, Shades, object durability, triggered blades) is not modelled.
local NEW_1_0 = " (1.0 patch notes: new support gem"
local NO_TOOLTIP = ". No tooltip has been seen yet, so it has no effect in PoB.)"
local ANY_SKILL = { SkillType.Attack, SkillType.Spell, SkillType.Damage, SkillType.Buff, SkillType.Minion, SkillType.Warcry, SkillType.Persistent }
local HITS = { SkillType.Damage, SkillType.Attack, SkillType.CrossbowAmmoSkill }

-- def: previewSupport's fields, plus lineage
local function newSupport(def)
	previewSupport(def)
	if def.lineage then
		skills[def.id].isLineage = true
	end
end

-- Calculated
newSupport({
	id = "SupportAmplificationPreviewPlayer", name = "Amplification", color = 2, manaMultiplier = 20,
	description = "Supports any Skill that Hits, making its Shocks more effective." .. NEW_1_0 .. "; \"Amplify\" in the poe2db translation. vaal.tools, notawheel gameplay preview: Cost Multiplier 120%, 30% increased Magnitude of Shocks inflicted with Supported Skills.)",
	requireSkillTypes = HITS,
	constantStats = { { "shock_effect_+%", 30 } },
})
newSupport({
	id = "SupportOpenWoundPreviewPlayer", name = "Open Wound", color = 1, manaMultiplier = 20, family = "OpenWound",
	description = "Supports Attacks that Hit, causing targets to take increased Physical damage from all sources while inflicted with Bleeding from those skills." .. NEW_1_0 .. "; \"Open Wounds\" in the poe2db translation. poe2db.tw: Cost Multiplier 120%, Targets take 15% increased Physical Damage while they are Bleeding from Supported Skills. Applied as a Debuff while the enemy is Bleeding (\"Is the enemy Bleeding?\").)",
	requireSkillTypes = { SkillType.Attack, SkillType.CrossbowAmmoSkill },
	baseMods = {
		mod("PhysicalDamageTaken", "INC", 15, 0, 0, { type = "GlobalEffect", effectType = "Debuff", effectName = "Open Wound" }, { type = "Condition", var = "Bleeding" }),
	},
})
newSupport({
	id = "SupportOpenWoundPreviewPlayerTwo", name = "Open Wound II", color = 1, manaMultiplier = 20, family = "OpenWound",
	description = "Supports Attacks that Hit, increasing the duration of Bleeding they inflict and making targets take increased Physical damage from all sources for as long as that Bleed lasts." .. NEW_1_0 .. "; \"Open Wounds II\" in the poe2db translation. poe2db.tw: Cost Multiplier 120%, Supported Attacks have 15% increased Bleeding duration, Targets take 15% increased Physical Damage while they are Bleeding from Supported Skills. Applied as a Debuff while the enemy is Bleeding (\"Is the enemy Bleeding?\").)",
	requireSkillTypes = { SkillType.Attack, SkillType.CrossbowAmmoSkill },
	constantStats = { { "base_bleed_duration_+%", 15 } },
	baseMods = {
		mod("PhysicalDamageTaken", "INC", 15, 0, 0, { type = "GlobalEffect", effectType = "Debuff", effectName = "Open Wound" }, { type = "Condition", var = "Bleeding" }),
	},
})

-- Text only, with a tooltip
newSupport({
	id = "SupportWindBladesPreviewPlayer", name = "Wind Blades", color = 2, manaMultiplier = 20,
	description = "Supports Melee Attacks that Hit and are made with Bladed weapons, causing them to inflict Wind Blades on Hit." .. NEW_1_0 .. "; \"Windblade\" in the poe2db translation. poe2db.tw: Cost Multiplier 120%, Hits from Supported Skills inflict 1 Wind Blade. Wind Blades are not modelled.)",
	requireSkillTypes = { SkillType.Melee },
})
newSupport({
	id = "SupportDurabilityPreviewPlayerTwo", name = "Durability II", color = 2, family = "Durability",
	description = "Supports Skills which create objects that are destroyed after being Hit a number of times, allowing them to last for additional Hits. Cannot Support Skills used by Minions." .. NEW_1_0 .. ". vaal.tools, Spicysushi playtest: Reservation Multiplier 110%, Objects created by Supported Skills can be Hit +3 times. Object durability is not modelled.)",
	requireSkillTypes = { SkillType.ObjectDurability },
})
newSupport({
	id = "SupportFontOfAngerPreviewPlayer", name = "Font of Anger", color = 1,
	description = "Supports Skills which create Totems. Totems created by supported Skills generate a Font of Anger which will Leech Rage to Allies within it." .. NEW_1_0 .. "; \"Font of Rage\" in the poe2db translation and in the 0.4 export, where it was disabled. poe2db.tw (0.4 gem): font radius 4 metres; \"You are regenerating Rage while nearby a Font of Rage\". The amount is hidden, so it is not modelled.)",
	requireSkillTypes = { SkillType.SummonsTotem },
	excludeSkillTypes = { SkillType.Minion, SkillType.Persistent, SkillType.AND },
})
newSupport({
	id = "SupportAncestralAdvantagePreviewPlayer", name = "Ancestral Advantage", color = 1,
	description = "Supports Skills which can Consume Parried, causing your next Strike or Slam after doing so to be Ancestrally Boosted." .. NEW_1_0 .. ". vaal.tools, r/pathofexile2builds post: Consuming Parried with a Supported Skill causes your next Strike or Slam to be Ancestrally Boosted, no more than once every 2 seconds. Not modelled: the boost lands on another Skill.)",
	requireSkillTypes = { SkillType.SkillConsumesParried },
})
newSupport({
	id = "SupportImpalingBladePreviewPlayerThree", name = "Impaling Blade III", color = 2, family = "Impaling Blade",
	description = "Supports Strikes you use yourself, causing a gigantic sword to periodically erupt from the earth on Hitting a target in front of you, Impaling them." .. NEW_1_0 .. "; \"Impaling Blades III\" in the poe2db translation. vaal.tools, at level 14: Cooldown 10.00s, Attack Damage 256%, Impales 5 times on Hit, blade length 4.5 metres. The triggered blade is not modelled.)",
	requireSkillTypes = { SkillType.MeleeSingleTarget },
})
newSupport({
	id = "SupportImpalingBladePreviewPlayer", name = "Impaling Blade I", color = 2, family = "Impaling Blade",
	description = "Supports Strikes you use yourself, causing a gigantic sword to periodically erupt from the earth on Hitting a target in front of you." .. NEW_1_0 .. "; \"Impaling Blades I\" in the poe2db translation. It may be the gem poe2db shows as Rending Blade (Cooldown 5.00s, Attack Damage 143% at level 2). The triggered blade is not modelled.)",
	requireSkillTypes = { SkillType.MeleeSingleTarget },
})
newSupport({
	id = "SupportGalvanisingBladesPreviewPlayerTwo", name = "Galvanising Blades II", color = 2, manaMultiplier = 30, family = "Galvanising Blades",
	description = "Supports Skills which create Buried Blades, causing you and Allies to gain more damage the more Buried Blades are nearby." .. NEW_1_0 .. "; \"Galvanic Blades II\" in the poe2db translation. Only Galvanising Blades I has been seen: 3% more damage with Melee weapons per Buried Blade within 2 metres, up to 5. Its own numbers are unknown, and Buried Blades are not modelled.)",
	requireSkillTypes = { SkillType.CreatesFissure },
})

-- Text only, name only: { id, name, color, requireSkillTypes, poe2db translation if the official name differs, family, lineage }
-- Names are the official English 1.0.0 patch notes' (pathofexile2.com/community/post/683); the branch first had them
-- under poe2db's translations of the Tencent notes, which the descriptions keep.
for _, def in ipairs({
	{ "SupportAbundantRemnantsPreviewPlayerTwo", "Abundant Remnants II", 3, { SkillType.GeneratesRemnants }, nil, "Abundant Remnants" },
	{ "SupportAncestralInfernoPreviewPlayer", "Ancestral Inferno", 1, { SkillType.Melee }, nil },
	{ "SupportArmourImplosionPreviewPlayer", "Armour Implosion", 1, HITS, nil },
	{ "SupportAtmosphericManaPreviewPlayer", "Atmospheric Mana", 3, ANY_SKILL, nil },
	{ "SupportBladeEruptionPreviewPlayer", "Blade Eruption", 2, { SkillType.Attack }, "Blade Burst" },
	{ "SupportBloodReavePreviewPlayer", "Blood Reave", 1, { SkillType.Attack }, "Blood Harvest" },
	{ "SupportBreakingPinPreviewPlayer", "Breaking Pin", 2, HITS, nil },
	{ "SupportCleavingStancePreviewPlayer", "Cleaving Stance", 1, { SkillType.Melee }, nil },
	{ "SupportColdInhibitorPreviewPlayer", "Cold Inhibitor", 2, ANY_SKILL, nil },
	{ "SupportCombustionPreviewPlayer", "Combustion", 1, HITS, "Combust" },
	{ "SupportDecayPreviewPlayer", "Decay", 3, HITS, "Corrode" },
	{ "SupportDefensiveStancePreviewPlayer", "Defensive Stance", 1, { SkillType.Melee }, nil },
	{ "SupportDismemberPreviewPlayer", "Dismember I", 1, { SkillType.Attack }, nil, "Dismember" },
	{ "SupportDismemberPreviewPlayerTwo", "Dismember II", 1, { SkillType.Attack }, nil, "Dismember" },
	{ "SupportEscalatingTotemsPreviewPlayer", "Escalating Totems", 1, { SkillType.SummonsTotem }, "Enhanced Totems" },
	{ "SupportExplosiveRetreatPreviewPlayer", "Explosive Retreat", 2, ANY_SKILL, nil },
	{ "SupportFireInhibitorPreviewPlayer", "Fire Inhibitor", 2, ANY_SKILL, nil },
	{ "SupportGroundingRodPreviewPlayer", "Grounding Rod", 2, HITS, "Lightning Rod Pillar" },
	{ "SupportGrowingStormPreviewPlayer", "Growing Storm", 3, ANY_SKILL, "Swelling Storm" },
	{ "SupportInfusionInhibitorPreviewPlayer", "Infusion Inhibitor", 2, ANY_SKILL, nil },
	{ "SupportLightningInhibitorPreviewPlayer", "Lightning Inhibitor", 2, ANY_SKILL, nil },
	{ "SupportLunarBombardmentPreviewPlayer", "Lunar Bombardment", 2, { SkillType.Projectile }, "Lunar Barrage" },
	{ "SupportMultitrapPreviewPlayer", "Multitrap", 2, { SkillType.Trapped }, nil },
	{ "SupportOverpoweringFuryPreviewPlayer", "Overpowering Fury", 1, ANY_SKILL, "Paramount Fury" },
	{ "SupportPlannedFusePreviewPlayer", "Planned Fuse", 1, { SkillType.Grenade, SkillType.DetonatesAfterTime }, "Preset Fuse" },
	{ "SupportProlongedElectrocutionPreviewPlayer", "Prolonged Electrocution", 2, HITS, nil },
	{ "SupportPuppetMasterPreviewPlayer", "Puppet Master I", 3, { SkillType.CommandableMinion, SkillType.CommandsMinions }, nil, "Puppet Master" },
	{ "SupportPuppetMasterPreviewPlayerTwo", "Puppet Master II", 3, { SkillType.CommandableMinion, SkillType.CommandsMinions }, nil, "Puppet Master" },
	{ "SupportQuenchPreviewPlayer", "Quench", 3, ANY_SKILL, nil },
	{ "SupportReprievePreviewPlayer", "Reprieve", 1, ANY_SKILL, "Rescue" },
	{ "SupportResilientShadesPreviewPlayer", "Resilient Shades I", 3, { SkillType.Attack }, nil, "Resilient Shades" },
	{ "SupportResilientShadesPreviewPlayerTwo", "Resilient Shades II", 3, { SkillType.Attack }, nil, "Resilient Shades" },
	{ "SupportSearingFlamePreviewPlayerThree", "Searing Flame III", 1, HITS, nil, "SearingFlame" },
	{ "SupportSharpenedBladesPreviewPlayer", "Sharpened Blades", 2, { SkillType.Attack }, "Sharpened Blade" },
	{ "SupportSittingDuckPreviewPlayer", "Sitting Duck", 2, HITS, "Easy Target" },
	{ "SupportSpectralStaggershotPreviewPlayer", "Spectral Staggershot", 2, { SkillType.Projectile }, "Spectral Fusillade" },
	{ "SupportSpectralTwinshotPreviewPlayer", "Spectral Twinshot", 2, { SkillType.Projectile }, nil },
	{ "SupportSplinteringIcePreviewPlayer", "Splintering Ice", 3, HITS, nil },
	{ "SupportUnstableGroundPreviewPlayer", "Unstable Ground", 1, { SkillType.Slam, SkillType.Attack }, "Staggering Ground" },
	-- Lineage Supports
	{ "SupportDarktonguesReproachPreviewPlayer", "Darktongue's Reproach", 3, ANY_SKILL, "Blacktongue's Lesson", nil, true },
	{ "SupportGreatwolfsBanePreviewPlayer", "Greatwolf's Bane", 1, ANY_SKILL, "Wolfbane", nil, true },
	{ "SupportHyrrisDrawPreviewPlayer", "Hyrri's Draw", 2, ANY_SKILL, "Siri's Lure", nil, true },
	{ "SupportInnocencesAmbitionPreviewPlayer", "Innocence's Ambition", 3, ANY_SKILL, nil, nil, true },
	{ "SupportLundarasGalePreviewPlayer", "Lundara's Gale", 2, ANY_SKILL, "Lanra's Hurricane", nil, true },
	{ "SupportMeginordsPridePreviewPlayer", "Meginord's Pride", 1, ANY_SKILL, "Meginord's Hubris", nil, true },
	{ "SupportNgamahusFirePreviewPlayer", "Ngamahu's Fire", 1, ANY_SKILL, "Ngamahu's Flame", nil, true },
	{ "SupportSevirasDevotionPreviewPlayer", "Sevira's Devotion", 3, ANY_SKILL, nil, nil, true },
	{ "SupportSevirasMalicePreviewPlayer", "Sevira's Malice", 3, ANY_SKILL, nil, nil, true },
	{ "SupportSilasHungerPreviewPlayer", "Silas' Hunger", 1, ANY_SKILL, "Shiras' Thirst", nil, true },
	{ "SupportSoleraisSpitePreviewPlayer", "Solerai's Spite", 2, ANY_SKILL, "Sorei's Wrath", nil, true },
	{ "SupportViridisLeadPreviewPlayer", "Viridi's Lead", 2, ANY_SKILL, "Verdant Lure", nil, true },
}) do
	local kind = def[7] and "lineage support gem" or "support gem"
	newSupport({
		id = def[1], name = def[2], color = def[3], requireSkillTypes = def[4], family = def[6], lineage = def[7],
		description = "(1.0 patch notes: new " .. kind .. (def[5] and ("; \"" .. def[5] .. "\" in the poe2db translation") or "") .. NO_TOOLTIP,
	})
end

-- Vampirism (poe2db sweep above): vaal.tools now shows what the Boost does. One Boosted Hit every 6 seconds is not
-- modelled.
skills["SupportVampirismPlayer"].description = skills["SupportVampirismPlayer"].description:gsub("What the Boost does was not shown%.", "vaal.tools: Vampirically Boosted Skills deal 30%% more Physical Damage and Leech 50%% of Physical Damage as Life.")

------------------------------------------------------------------------------- 1.0 patch notes: gem gap-fill (round two)
-- Package p10/gems2: a second, wider search (web search, poe2db.tw, vaal.tools/release-1-0, poe2wiki, maxroll, mtmmo,
-- aoeah) for the preview gems above that still have no numbers. Almost none of them has been shown anywhere, so most
-- stay as they are. What was found is applied here and in sup_dex.lua (Charge Inhibitor, Perfection, Tasalio's Rhythm).
do
	-- Jagged Edge (Lacerate): poe2db.tw's ActiveSkills page now ends its description with the default stance
	skills["LaceratePlayer"].description = skills["LaceratePlayer"].description:gsub("Can be used with Axes and Swords%.", "Can be used with Axes and Swords. You are in Blood Stance by default.")

	-- Break Endurance and Break Posture: "re-enabled" and "can now be obtained again" (Support Gem Changes). PoB's export
	-- dropped both in 0.5 as unobtainable (commit 9c93232fb); these are the 0.5 definitions with their old ids.
	-- Break Endurance's 1.0 chance is per point of the enemy's Power ("Energy" in the translation), which PoB has no
	-- input for, and Endurance Charges gained this way are not modelled. The notes move Armour Break I-III into its
	-- family, so it shares their category.
	skills["SupportEnduranceChargeOnArmourBreak"] = {
		name = "Break Endurance",
		description = "Supports any skill that Hits enemies, giving it a chance to gain an Endurance Charge when it Fully Breaks an enemy's Armour. (1.0 patch notes: re-enabled. When Supported Skills Fully Break an enemy's Armour, you have 10% chance per Power of that enemy to gain an Endurance Charge; this chance can Surpass 100%. 0.5 had a flat 40% chance. Not modelled: PoB has no enemy Power input.)",
		color = 1,
		support = true,
		requireSkillTypes = { SkillType.Attack, SkillType.Damage, SkillType.CrossbowAmmoSkill, },
		addSkillTypes = { },
		excludeSkillTypes = { },
		gemFamily = { "ArmourBreak", },
		levels = {
			[1] = { levelRequirement = 0, },
		},
		statSets = {
			[1] = {
				label = "Break Endurance",
				incrementalEffectiveness = 0.054999999701977,
				statDescriptionScope = "gem_stat_descriptions",
				baseFlags = { },
				constantStats = { },
				stats = { },
				levels = {
					[1] = { actorLevel = 1, },
				},
			},
		},
	}
	skills["SupportDazedBreakPlayer"] = {
		name = "Break Posture",
		description = "Supports Attacks, causing them to Daze Enemies when they fully Break Armour. (1.0 patch notes: can be obtained again, with no other change. poe2db.tw: Supported Skills apply Daze when fully Breaking Armour; Daze lasts for 8 seconds. Daze is not modelled.)",
		color = 2,
		support = true,
		requireSkillTypes = { SkillType.Attack, SkillType.CrossbowAmmoSkill, },
		addSkillTypes = { },
		excludeSkillTypes = { },
		gemFamily = { "BreakPosture", },
		levels = {
			[1] = { levelRequirement = 0, },
		},
		statSets = {
			[1] = {
				label = "Break Posture",
				incrementalEffectiveness = 0.054999999701977,
				statDescriptionScope = "gem_stat_descriptions",
				baseFlags = { },
				constantStats = {
					{ "support_daze_break_duration_ms", 8000 },
				},
				stats = {
					"support_apply_daze_on_armour_break",
				},
				levels = {
					[1] = { actorLevel = 1, },
				},
			},
		},
	}

	-- Dreamer's Knell: a lineage support in the game files since 0.4 (poe2db.tw) that PoB's export never included. Its
	-- Small Bell dealt 40% of Default Attack Damage; the 1.0 notes make it scale with the Supported Skill's level instead,
	-- "dealing 40-125% of Weapon Damage at level 20", read as 40% at level 1 and 125% at level 20 (as Brambleslam's
	-- "50-109%"). Levels 2-19 follow the shared attack damage curve (damageCurve) by a power law through both ends,
	-- levels 21-40 keep its shape scaled from level 20. Like the other lineage supports' skills, the Small Bell takes
	-- the Supported Skill's level (CalcSetup). How often Bells are created and struck is not modelled, so it shows
	-- the average Hit of one shockwave.
	skills["SupportDreamersKnellPlayer"] = {
		name = "Dreamer's Knell",
		description = "Supports Skills which build Combo, causing them to create Bells when expending Combo. Hitting a Bell with your Skills creates a damaging shockwave. (poe2db.tw: Supported Skills create a Bell for every 2 Combo expended; Bell duration 8 seconds, limit 8 Bells; the Small Bell's shockwave radius is 1 metre. 1.0 patch notes: the Small Bell's Attack Damage scales with the Supported Skill's level, 40% to 125% at level 20.)",
		color = 2,
		support = true,
		requireSkillTypes = { SkillType.ComboStacking, },
		addSkillTypes = { },
		excludeSkillTypes = { },
		gemFamily = { "DreamersKnell", },
		isLineage = true,
		flavourText = { "Each initiate hears a bell tolling in their dreams. It is the", "clarion call of the Benevolent Dreamer. From then on,", "they dedicate their lives to a singular purpose.", },
		levels = {
			[1] = { levelRequirement = 0, },
		},
		statSets = {
			[1] = {
				label = "Dreamer's Knell",
				incrementalEffectiveness = 0.054999999701977,
				statDescriptionScope = "gem_stat_descriptions",
				baseFlags = { },
				constantStats = { },
				stats = { },
				levels = {
					[1] = { actorLevel = 1, },
				},
			},
		},
	}
	local bellLevels = { }
	local bellSetLevels = { }
	local bellPower = math.log(1.25 / 0.40) / math.log(damageCurve[20] / damageCurve[1])
	for level = 1, 40 do
		local multiplier
		if level <= 20 then
			multiplier = 0.40 * (damageCurve[level] / damageCurve[1]) ^ bellPower
		else
			multiplier = 1.25 * damageCurve[level] / damageCurve[20]
		end
		bellLevels[level] = { baseMultiplier = roundTo(multiplier, 2), levelRequirement = 0, cost = { Mana = 0, }, }
		bellSetLevels[level] = { actorLevel = actorLevel[level], }
	end
	skills["TriggeredDreamersKnellPlayer"] = {
		name = "Small Bell",
		hidden = true,
		description = "Creates a Small Bell which can be Hit by your Skills, creating a damaging shockwave. (Preview: Dreamer's Knell's Bell, 1.0 patch notes and poe2db.tw. Shown as the average Hit of one shockwave.)",
		skillTypes = { [SkillType.Triggerable] = true, [SkillType.Triggered] = true, [SkillType.InbuiltTrigger] = true, [SkillType.Damage] = true, [SkillType.Area] = true, [SkillType.Attack] = true, [SkillType.Melee] = true, [SkillType.Duration] = true, [SkillType.NoAttackOrCastTime] = true, [SkillType.SkillGrantedBySupport] = true, [SkillType.AttackInPlace] = true, },
		castTime = 1,
		qualityStats = { },
		levels = bellLevels,
		statSets = {
			[1] = {
				label = "Small Bell",
				incrementalEffectiveness = 0.054999999701977,
				statDescriptionScope = "skill_stat_descriptions",
				baseFlags = {
					attack = true,
					area = true,
					duration = true,
				},
				constantStats = {
					{ "active_skill_base_area_of_effect_radius", 10 },
					{ "base_skill_effect_duration", 8000 },
				},
				stats = {
					"is_area_damage",
					"base_skill_show_average_damage_instead_of_dps",
				},
				levels = bellSetLevels,
			},
		},
	}

	-- Polar Sparks: "Empowered Sparks II has been renamed to Polar Sparks and has been reworked. Generating a Power Charge
	-- with the supported Skill now grants a Buff causing your next 3 Spells cast to Trigger Polar Sparks." The 0.5 gem
	-- (Empowered Sparks II, poe2db.tw) was never in PoB's export. The reworked Polar Sparks has no published numbers.
	previewSupport({
		id = "SupportEmpoweredSparksPlayerTwo", name = "Polar Sparks", color = 3, family = "EmpoweredSparks",
		description = "Supports Skills which generate Charges. When generating a Power Charge with Supported Skills, your next 3 Spells cast Trigger Polar Sparks. (1.0 patch notes: Empowered Sparks II renamed and reworked. The triggered Polar Sparks has no published numbers, so it has no effect in PoB.)",
		requireSkillTypes = { SkillType.GeneratesCharges },
	})
end


------------------------------------------------------------------- 1.0 unique gap-fill (package p10/uniq2): rework skills
-- Werewolf Pack (Alpha's Howl, "Polar Eye" in the notes): poe2db's "Deferred" level 19 tooltip (Minion, Companion,
-- Persistent, Physical; Requires Level 84; Summons 4 Werewolves). Idle Hands (Idle Hands, "The Wasted Hours"): notes only.
-- Neither has damage, reservation or buff numbers, so both are numberless stubs like the rework skills above.
uniqueReworkSkill("WerewolfPackPlayer", "Werewolf Pack", 2, { "Minion", "Companion", "Persistent", "Physical", "CreatesMinion", "CreatesCompanion" }, "Alpha's Howl", "Activate to summon a Pack of Werewolf Companions. Werewolves explode dealing Cold Damage on death. Werewolves can be Buffed by Lunar Blessing. Summons 4 Werewolves (level 19 tooltip)")
uniqueReworkSkill("IdleHandsPlayer", "Idle Hands", 3, { "Buff", "Persistent" }, "Idle Hands", "While the Skill is active, your hands act of their own accord, periodically creating a Puppet of you that casts one of your Spells from your first active weapon set. Each time the Puppet casts a different Spell, you gain a stack of a Buff that grants increased Skill Speed. The Puppet can only cast damaging Spells you are able to cast, which must be non-Channelling, non-Buff and have no Cooldown.")

----------------------------------------------------------------------------------------------------- Unique items
-- Radiant Grief (1.0): "Grants Skill: Level 19 Radiance" replaces 0.5's "Enemies in your Presence are Ignited as though
-- dealt 200 Base Fire Damage". Source: the item tooltip shown on ExileCon 2026 Day 1 (2:53:42), transcribed by poe2db as
-- the "Deferred" Radiant Grief. The skill's own tooltip was never shown.
-- GUESS (the user asked for a number to theorycraft with): Radiance keeps the 0.5 effect, Ignite enemies in your
-- Presence as though dealt 200 base Fire damage at level 19, scaled to other levels by a spell base damage curve
-- (Detonate Living's explosion, normalised to level 19). The "hit" only sources the Ignite; it deals no damage itself.
local radianceSpellCurve = { 28, 32, 37, 42, 48, 54, 61, 68, 75, 82, 90, 98, 107, 116, 125, 135, 145, 155, 166, 177, 188, 200, 212, 224, 237, 250, 264, 277, 291, 306, 321, 336, 352, 367, 384, 400, 417, 434, 452, 470 }
local radianceSet = statSet("Radiance (guessed)", { area = true, hit = true }, nil, { }, { "spell_minimum_base_fire_damage", "spell_maximum_base_fire_damage" }, {
	mod("EnemyIgniteChance", "BASE", 100),
	flag("NeverCrit"),
	skill("ailmentSourceOnly", true),
	-- official 1.0 notes: increases to Light Radius also apply to Radiance's Area of Effect
	flag("LightRadiusAppliesToAreaOfEffectFull"),
})
for gemLevel, entry in ipairs(radianceSet.levels) do
	local base = roundTo(200 * radianceSpellCurve[gemLevel] / radianceSpellCurve[19], 0)
	entry[1] = base
	entry[2] = base
	entry.statInterpolation = { 1, 1 }
end
ascendancySkill({
	id = "RadiancePlayer", name = "Radiance", color = 2, weaponTypes = nil, fromItem = true,
	types = { SkillType.Fire, SkillType.Persistent, SkillType.Area, SkillType.Damage },
	description = "(Preview, granted by Radiant Grief at level 19. Only its name was shown, so these numbers are a GUESS: it Ignites enemies in your Presence as though dealt 200 base Fire damage at level 19 (the 0.5 helmet's value), always Ignites, never Crits, and the triggering hit deals no damage, so its DPS is the Ignite alone. Fire, Area and Ignite modifiers and the helmet's Light Radius to Ignite Magnitude line scale it.)",
	spec = { mana = 0 },
	statSets = { radianceSet },
})

-- Blueflame Bracers (1.0): "Grants Skill: Level 19 Frostflame". Source: poe2db's "Deferred" Blueflame Bracers and its
-- Frostflame page (level 19 only): Buff, Persistent, Trigger, Cold, Fire, Duration. "While active, ice latches onto enemies
-- you Ignite, rapidly Freezing them but preventing them from being Ignited further until the Ignite expires. Trigger
-- Volatile Ice on Enemies when you Ignite them." Volatile Ice: Instant, Critical Hit Chance 12%, Deals 70 to 105 Cold
-- Damage, hits enemies every 0.5 seconds until the affected Ignite expires, 5% more Freeze Buildup for each 1% of the
-- enemy's Ailment Threshold dealt by the affected Ignite per second.
-- Calculated as Volatile Ice hitting an Ignited enemy twice per second. Other levels follow the spell curve used for
-- Radiance above, normalised to level 19 (a guess). The Freeze Buildup bonus is not modelled.
local volatileIceSet = statSet("Volatile Ice", { spell = true, hit = true }, nil, { }, { "spell_minimum_base_cold_damage", "spell_maximum_base_cold_damage" }, {
	skill("hitTimeOverride", 0.5),
})
for gemLevel, entry in ipairs(volatileIceSet.levels) do
	entry[1] = roundTo(70 * radianceSpellCurve[gemLevel] / radianceSpellCurve[19], 0)
	entry[2] = roundTo(105 * radianceSpellCurve[gemLevel] / radianceSpellCurve[19], 0)
	entry.statInterpolation = { 1, 1 }
end
local frostflame = ascendancySkill({
	id = "FrostflamePlayer", name = "Frostflame", color = 3, weaponTypes = nil, fromItem = true,
	types = { SkillType.Spell, SkillType.Cold, SkillType.Fire, SkillType.Persistent, SkillType.Duration, SkillType.Damage },
	description = "While active, ice latches onto enemies you Ignite, rapidly Freezing them but preventing them from being Ignited further until the Ignite expires. (Preview, granted by Blueflame Bracers at level 19: Triggers Volatile Ice on Enemies when you Ignite them, which deals 70 to 105 Cold Damage with 12% Critical Hit Chance every 0.5 seconds until the Ignite expires. Calculated as Volatile Ice hitting an Ignited enemy twice per second; the 'more Freeze Buildup per Ignite threshold dealt' is not modelled. Only level 19 was shown, other levels are a guess.)",
	spec = { mana = 0 },
	statSets = { volatileIceSet },
})
for _, entry in ipairs(frostflame.levels) do
	entry.critChance = 12
end

------------------------------------------------------------------------------------------- Infernalist (Witch ascendancy)
-- Skills granted by the reworked Infernalist (TreeData/1_0, spec_1_0.INFERNALIST). Source: vaal.tools/release-1-0/infernalist,
-- tooltips at level 13 (Requires Level 52): Pyromantic Pact (Gingerhair 6:21), the Covenants (Apollo Play 0:19, Hax 8:00).
-- Summon Demon Magus (Vassal of K'Tash) is the gem from the poe2db sweep above.
local INFERNALIST = " (Preview, Infernalist ascendancy: "
local notChannelledSpell = { { type = "SkillType", skillType = SkillType.Channel, neg = true }, { type = "SkillType", skillType = SkillType.Spell } }

-- Pyromantic Pact: Archmage in Fire. Level 13: Non-Channelling Spells Gain 4% of Damage as extra Fire Damage per 100
-- current Mana and cost an additional 6.8% of maximum Mana, both doubled while you have High Mana. 6.8% at level 13 is
-- Archmage's cost at level 13, so Archmage's level curve (8% at level 1, -0.1% per level) is used. No reservation was shown.
-- Current Mana is taken to be unreserved maximum Mana.
do
	local levels, setLevels = { }, { }
	for level = 1, 40 do
		levels[level] = { levelRequirement = levelRequirement[level] }
		setLevels[level] = { 800 - 10 * (level - 1), statInterpolation = { 1 }, actorLevel = actorLevel[level] }
	end
	local function buff(name, value, ...)
		return mod(name, "BASE", value, 0, 0, { type = "GlobalEffect", effectType = "Buff" }, notChannelledSpell[1], notChannelledSpell[2], ...)
	end
	skills["PyromanticPactPlayer"] = {
		name = "Pyromantic Pact",
		baseTypeName = "Pyromantic Pact",
		color = 3,
		description = "Causes your Non-Channelling Spells to cost additional Mana based on your maximum Mana and deal extra Fire damage based on your current Mana, both doubled while you have High Mana." .. INFERNALIST .. "granted by Pyromantic Pact. Level 13: Non-Channelling Spells Gain 4% of Damage as extra Fire Damage for each 100 current Mana you have and cost an additional 6.8% of your maximum Mana; doubled while \"Do you have High Mana?\" is checked in the Configuration tab. Current Mana is taken as unreserved maximum Mana; other levels follow Archmage's curve.)",
		skillTypes = { [SkillType.OngoingSkill] = true, [SkillType.Buff] = true, [SkillType.Persistent] = true, [SkillType.Fire] = true, [SkillType.AttackInPlace] = true, },
		castTime = 1,
		qualityStats = { },
		altQualityStats = { },
		levels = levels,
		statSets = {
			[1] = {
				label = "Pyromantic Pact",
				incrementalEffectiveness = 0.054999999701977,
				statDescriptionScope = "skill_stat_descriptions",
				statMap = {
					["pyromantic_pact_max_mana_permyriad_to_add_to_non_channelled_spell_mana_cost"] = {
						buff("ManaCostNoMult", nil, { type = "PercentStat", stat = "Mana", percent = 1 }),
						buff("ManaCostNoMult", nil, { type = "PercentStat", stat = "Mana", percent = 1 }, { type = "Condition", var = "HighMana" }),
						div = 100,
					},
					["pyromantic_pact_all_damage_%_to_gain_as_fire_to_grant_to_non_channelling_spells_per_100_current_mana"] = {
						buff("DamageGainAsFire", nil, { type = "PerStat", stat = "ManaUnreserved", div = 100 }),
						buff("DamageGainAsFire", nil, { type = "PerStat", stat = "ManaUnreserved", div = 100 }, { type = "Condition", var = "HighMana" }),
					},
				},
				baseFlags = { },
				constantStats = {
					{ "pyromantic_pact_all_damage_%_to_gain_as_fire_to_grant_to_non_channelling_spells_per_100_current_mana", 4 },
				},
				stats = {
					"pyromantic_pact_max_mana_permyriad_to_add_to_non_channelled_spell_mana_cost",
					"base_deal_no_damage",
				},
				levels = setLevels,
			},
		},
	}
end

-- Infernal Covenant: one Covenant per choice. Level 13 numbers; the level curves are unknown, so every level uses them.
-- The Covenant Buff is applied while "Are you within your Covenant?" is checked. Costs (percentages of maximum Mana,
-- Life or Energy Shield), recovery on kill, Tribute of Beidat, the Bloatfly Swarms and Souls are not modelled.
local covenantTypes = { SkillType.Spell, SkillType.Area, SkillType.Duration, SkillType.Cooldown, SkillType.Buff }
local function inCovenant(name, modType, value, flags)
	return mod(name, modType, value, flags or 0, 0, { type = "GlobalEffect", effectType = "Buff" }, { type = "Condition", var = "InCovenant" })
end
for _, def in ipairs({
	{ "CovenantOfBeidatPlayer", "Covenant of Beidat", { SkillType.Physical }, 30,
		"Forms a Covenant of Beidat, draining your Mana while active and sacrificing all your Undead Minions on Cast to grant you Tribute of Beidat. You and Allies deal more Spell Damage and recover Mana on Kill while within the Covenant.",
		"Cost 25% Mana and 5% Mana per second, Cooldown 30.00s, Cast Time 0.60s. Sacrifices your Undead Minions when Cast to grant Tribute of Beidat for 13.6 seconds per Undead Minion Sacrificed; Covenant Buff grants 11% more Spell Damage and Recover 1% of maximum Mana on Kill; radius 4 metres, duration 8 seconds, Limit 1. Only the more Spell Damage is modelled.",
		inCovenant("Damage", "MORE", 11, ModFlag.Spell) },
	{ "CovenantOfGhorrPlayer", "Covenant of Ghorr", { SkillType.Minion, SkillType.CreatesMinion }, 15,
		"Forms a Covenant of Ghorr that drains your Life while active to create a Swarm of Withering Bloatflies every few seconds. You and Allies deal more Damage over Time and recover Life on Kill while within the Covenant.",
		"Cost 5% Life per second, Cooldown 15.00s, Cast Time 0.60s. Spawns a Swarm every 2 seconds (Cooldown Recovery Rate also applies), Swarm duration 6 seconds; Covenant Buff grants 11% more Damage over Time and Recover 1% of maximum Life on Kill; radius 4 metres, duration 10 seconds, Limit 1. Only the more Damage over Time is modelled.",
		inCovenant("Damage", "MORE", 11, ModFlag.Dot) },
	{ "CovenantOfKTashPlayer", "Covenant of K'Tash", { }, 15,
		"Forms a Covenant of K'Tash that drains your Energy Shield and interrupts its Recharge while active. You and Allies deal more Minion Damage and recover Energy Shield on Kill while within the Covenant. All allied Minions within the Covenant gain a Soul when Allies within it Kill.",
		"Cost 5% Energy Shield per second, Cooldown 15.00s, Cast Time 0.60s. Covenant Buff grants a Soul to all Minions within the Covenant on Kill, 11% more Minion Damage and Recover 1% of maximum Energy Shield on Kill; radius 4 metres, duration 10 seconds, Limit 1. Only the more Minion Damage is modelled.",
		inCovenant("MinionModifier", "LIST", { mod = mod("Damage", "MORE", 11) }) },
}) do
	local types = { }
	for _, skillType in ipairs(covenantTypes) do
		table.insert(types, skillType)
	end
	for _, skillType in ipairs(def[3]) do
		table.insert(types, skillType)
	end
	ascendancySkill({
		id = def[1], name = def[2], color = 3, weaponTypes = nil, castTime = 0.6, types = types,
		description = def[5] .. INFERNALIST .. "granted by an Infernal Covenant option. Level 13: " .. def[6] .. ")",
		spec = { mana = 0, cooldown = def[4] },
		statSets = { statSet(def[2], { }, nil, { }, { }, { def[7] }) },
	})
end

------------------------------------------------------------------- p12/classes: official 1.0 notes, name-only new skills
-- New skills the official English 1.0.0 notes (pathofexile2.com/community/post/683, "New Class" and "Other New Skills")
-- list that no tooltip, footage or game-file entry has shown. Like Gladiator's Prowess above: a gem with one numberless
-- stat set, disabled with a "Preview:" reason. Eviscerate is the Chinese notes' 剔骨 (poe2db guessed "Exsanguinate"); the
-- other four are not in the Chinese notes at all.
for _, def in ipairs({
	{ "EvisceratePlayer", "Eviscerate", 4, { }, "New Class: The Duelist" },
	{ "SkewerPlayer", "Skewer", 4, { }, "New Class: The Duelist" },
	{ "VipersBitePlayer", "Viper's Bite", 4, { }, "New Class: The Shadow" },
	{ "WeaversTrapPlayer", "Weaver's Trap", 4, { }, "New Class: The Shadow" },
	{ "SpiritsOfSoleraiPlayer", "Spirits of Solerai", 3, { SkillType.Persistent }, "Other New Skills: a new Sorceress Persistent Skill" },
}) do
	previewSkill({
		id = def[1], name = def[2], color = def[3], weaponTypes = nil, types = def[4],
		description = "(Preview: named only in the official 1.0 patch notes (" .. def[5] .. "). What it does has not been shown.)",
		spec = { mana = 0 },
		statSets = { unknownStatSet(def[2], { }) },
	})
	skills[def[1]].skillTypes[SkillType.Attack] = nil
end

------------------------------------------------------- 1.0 official notes (package p12/uniq-a): reworked unique skills
-- Skills granted by reworked uniques in the official English 1.0 notes (Aerisvane's Wings to Infernoclasp) that the
-- translated notes left out. The notes give only descriptions, so each is a numberless stub like the rework skills above.
-- Guillotine (p13/uniqgap): poe2db.tw/us/Guillotine shows a level 13 tooltip (Requires Level 52, 92 Str, Any Martial
-- Weapon): Attack, AoE, Melee, Slam, Physical, Duration; Cooldown 10.00s; Attack Speed 50% of base; Attack Damage 423%;
-- Culling Strike; Can't be Evaded; Inflicts Bleeding on Hit; impact radius 2.2 metres; fall delay 2.5 seconds; 5% chance
-- per enemy Power to gain Executioner for 20 seconds on Killing Blow. Quality: 0-20% more Bleeding Magnitude. Other levels
-- follow the shared attack damage curve (gemLevels). The fall delay and Executioner chance are not modelled.
ascendancySkill({
	id = "GuillotinePlayer", name = "Guillotine", color = 1, weaponTypes = nil, fromItem = true, attack = true,
	types = { SkillType.Melee, SkillType.Slam, SkillType.Area, SkillType.Physical, SkillType.Duration, SkillType.Cooldown },
	description = "Manifest the Executioner's guillotine to Slam your target after a short delay, dealing immense Bleeding damage and Culling enemies if their life is low enough. (Preview, granted by Apron of Emiran. poe2db level 13: Attack Damage 423%, Attack Speed 50% of base, Cooldown 10 seconds, Culling Strike, Can't be Evaded, Inflicts Bleeding on Hit, impact radius 2.2 metres, 2.5 second fall delay, 5% chance per enemy Power to gain Executioner for 20 seconds on Killing Blow. Other levels follow the shared attack damage curve; the delay and the Executioner chance are not modelled.)",
	spec = { damage = 4.23, mana = 0, cooldown = 10, attackSpeed = -50 },
	statSets = {
		statSet("Guillotine", { attack = true, melee = true, area = true }, nil, {
			{ "active_skill_base_area_of_effect_radius", 22 },
		}, { "is_area_damage" }, {
			flag("CanCull"),
			flag("CannotBeEvaded"),
			mod("BleedChance", "BASE", 100),
		}),
	},
})
uniqueReworkSkill("OakswornFlamePlayer", "Oaksworn Flame", 1, { "Fire", "Area" }, "Ashrend", "Creates Volcanic Oaksworn roots around you. Standing over them grants a powerful Fire damage boost.")
uniqueReworkSkill("BeetleSwarmPlayer", "Beetle Swarm", 2, { "Persistent", "Physical", "Area", "Minion", "CreatesMinion" }, "Beetlebite", "Passively spawns beetles around you, and more from nearby corpses. The beetles run towards your enemies, exploding and Breaking significant amounts of Armour. poe2db level 19 (p13/uniqgap): Maximum 10 Beetles, 2 seconds between summoning Beetles, 0.9 seconds between Corpse consumptions, 2 Beetles per Corpse consumed, Cooldown Recovery Rate modifiers also apply to both; the explosion's damage and Armour Break were not shown")
uniqueReworkSkill("StormCasterPlayer", "Storm Caster", 3, { "Persistent", "Lightning", "Cold", "Area", "Storm" }, "Byrnabas", "Creates a Lightning Tornado or Cold Tornado periodically sweeping through enemies.")
-- Blessing of Lunaris (p13/uniqgap): poe2db.tw/us/Blessing_of_Lunaris, level 19 (the level The Everlasting Gaze grants,
-- poe2db's "Deferred" item): Spell, Buff, AoE, Trigger, Cold, Duration; Cost 240 Energy Shield; Cooldown 20.00s. The Buff
-- grants 51% of Spell damage Gained as extra Cold damage for 10 seconds; while it is active your Cold Spells call down
-- Moonbeams on Hit: Cooldown 2.50s, Instant, Critical Hit Chance 12%, 273 to 409 Cold Damage, 100% more Freeze Buildup,
-- radius 2.4 metres, on the target Hit and up to 4 others within 6 metres. Only level 19 was shown: the Buff keeps 51% at
-- every level and the Moonbeam follows the Radiance spell curve (normalised to level 19), as for Frostflame.
do
local moonbeamSet = statSet("Moonbeam", { spell = true, hit = true, area = true }, nil, { }, { "spell_minimum_base_cold_damage", "spell_maximum_base_cold_damage" }, {
	skill("hitTimeOverride", 2.5),
	mod("EnemyFreezeBuildup", "MORE", 100),
})
for gemLevel, entry in ipairs(moonbeamSet.levels) do
	entry[1] = roundTo(273 * radianceSpellCurve[gemLevel] / radianceSpellCurve[19], 0)
	entry[2] = roundTo(409 * radianceSpellCurve[gemLevel] / radianceSpellCurve[19], 0)
	entry.statInterpolation = { 1, 1 }
end
local blessingOfLunaris = ascendancySkill({
	id = "BlessingOfLunarisPlayer", name = "Blessing of Lunaris", color = 3, weaponTypes = nil, fromItem = true,
	types = { SkillType.Spell, SkillType.Buff, SkillType.Area, SkillType.Cold, SkillType.Duration, SkillType.Cooldown, SkillType.Damage },
	description = "Offer your Energy Shield to Lunaris to receive a blessing, gaining bonus Cold damage for yourself. While the Buff is active, your Cold Spells call down Moonbeams on Hit. (Preview, granted by The Everlasting Gaze at level 19: Cost 240 Energy Shield, Cooldown 20 seconds; the Buff grants 51% of Spell damage Gained as extra Cold damage for 10 seconds. Moonbeam: Cooldown 2.5 seconds, 273 to 409 Cold Damage, 12% Critical Hit Chance, 100% more Freeze Buildup, hits the target and up to 4 others. Moonbeam DPS is one hit per cooldown. The Buff is applied as always active; its uptime and the Energy Shield cost are not modelled. Only level 19 was shown.)",
	spec = { mana = 0, cooldown = 20 },
	statSets = {
		statSet("Blessing of Lunaris", { }, nil, { }, { }, {
			mod("DamageGainAsCold", "BASE", 51, ModFlag.Spell, 0, { type = "GlobalEffect", effectType = "Buff", effectName = "Blessing of Lunaris" }),
		}),
		moonbeamSet,
	},
})
for _, entry in ipairs(blessingOfLunaris.levels) do
	entry.critChance = 12
end
end
-- Arctic Tomb (p13/uniqgap): "for up to 10 Maximum stages. Each stage grants you 10% more Armour" (official notes). The
-- stage count is the "# of Arctic Tomb stages" config. The icy blast when Hit has no numbers.
ascendancySkill({
	id = "ArcticTombPlayer", name = "Arctic Tomb", color = 3, weaponTypes = nil, fromItem = true,
	types = { SkillType.Buff, SkillType.Cold, SkillType.Area },
	description = "Shield yourself with a frozen barrier of up to 10 stages. Each stage grants you 10% more Armour. When you are Hit the barrier is destroyed, dealing an icy blast around you. (Preview, 1.0 patch notes, granted by Icetomb. The stages are the '# of Arctic Tomb stages' Configuration input; the icy blast has no published numbers.)",
	spec = { mana = 0 },
	statSets = {
		statSet("Arctic Tomb", { }, nil, { }, { }, {
			mod("Armour", "MORE", 10, 0, 0, { type = "Multiplier", var = "ArcticTombStage", limit = 10 }, { type = "GlobalEffect", effectType = "Buff", effectName = "Arctic Tomb" }),
		}),
		unknownStatSet("Icy Blast", { spell = true, area = true }),
	},
})
uniqueReworkSkill("WarmthPlayer", "Warmth", 3, { "Aura", "Buff", "Persistent", "Area" }, "Igniferis", "A free Persistent Aura that grants Life Regeneration, Life Recoup, Mana Recoup and Recoup Speed to you and nearby Allies.")

------------------------------------------------- 1.0 official notes (package p12/uniq-b): unique rework skills
-- Skills granted by reworked uniques in the official 1.0 notes (pathofexile2.com post 683) that the branch lacked. The
-- notes only describe them, so like the rework skills above they are numberless previewUnknown stubs.
-- Geyser (p13/uniqgap): poe2db.tw/us/Geyser, level 19 (the level Keelhaul grants, poe2db's "Deferred" item): Spell, AoE,
-- Trigger, Sustained, Cold, Duration; Cast Time 0.80s; Critical Hit Chance 13%; 35 to 52 Cold Damage; pulses every 0.15
-- seconds; 100% more Chill Magnitude; 100% more Freeze Buildup; radius 1.2 metres; duration 6 seconds. DPS is an enemy
-- standing in one geyser. Only level 19 was shown: other levels follow the Radiance spell curve (normalised to level 19).
do
local geyserSet = statSet("Geyser", { spell = true, hit = true, area = true, duration = true }, nil, { }, { "spell_minimum_base_cold_damage", "spell_maximum_base_cold_damage" }, {
	skill("hitTimeOverride", 0.15),
	mod("EnemyChillMagnitude", "MORE", 100),
	mod("EnemyFreezeBuildup", "MORE", 100),
})
for gemLevel, entry in ipairs(geyserSet.levels) do
	entry[1] = roundTo(35 * radianceSpellCurve[gemLevel] / radianceSpellCurve[19], 0)
	entry[2] = roundTo(52 * radianceSpellCurve[gemLevel] / radianceSpellCurve[19], 0)
	entry.statInterpolation = { 1, 1 }
end
local geyser = ascendancySkill({
	id = "GeyserPlayer", name = "Geyser", color = 3, weaponTypes = nil, fromItem = true, castTime = 0.8,
	types = { SkillType.Spell, SkillType.Cold, SkillType.Area, SkillType.Triggered, SkillType.Sustained, SkillType.Duration, SkillType.Damage },
	description = "Create a geyser of water out of the ground that rapidly hits enemies with freezing Cold damage. (Preview, granted by Keelhaul at level 19 and Triggered when you use a Flask: 35 to 52 Cold Damage, 13% Critical Hit Chance, pulses every 0.15 seconds for 6 seconds, 100% more Chill Magnitude and Freeze Buildup. DPS is an enemy standing in one geyser; how often you use Flasks is not modelled. Only level 19 was shown.)",
	spec = { mana = 0 },
	statSets = { geyserSet },
})
for _, entry in ipairs(geyser.levels) do
	entry.critChance = 13
end
end
uniqueReworkSkill("SelfSacrificePlayer", "Self Sacrifice", 3, { "Buff" }, "Ligurium Talisman", "Sacrifice your Life to Regenerate more of it back as Energy Shield.")
uniqueReworkSkill("SirensScalesPlayer", "Siren's Scales", 3, { "Buff", "Persistent" }, "Nightscale", "A persistent Buff which, while active, drains Mana and reduces Physical and Cold Damage taken.")
uniqueReworkSkill("PowerLeylinesPlayer", "Power Leylines", 3, { "Buff", "Persistent" }, "Powertread", "Lets you see powerful Leylines on the ground, which grant you Power Charges while you stand on them.")
uniqueReworkSkill("EmpowerMedallionPlayer", "Empower Medallion", 3, { "Buff" }, "Rondel of Fragility", "Grants a stacking Buff that increases the effect of Modifiers on this Amulet.")
uniqueReworkSkill("DancingMiragesPlayer", "Dancing Mirages", 2, { "Movement", "Travel" }, "The Dancing Mirage", "Retrace your steps, teleporting to your past location and gaining 10 Tailwind stacks.")
uniqueReworkSkill("StoneWardPlayer", "Stone Ward", 1, { "Buff", "Persistent", "Guard" }, "Titanrot Cataphract", "Builds up stone when you prevent damage. After building up enough, forms the stone into your own suit of armour, granting you Guard for a duration.")

------------------------------------------------------------------- p12/sup-a: official 1.0.0 notes, new support gems
-- New supports of the official English notes (pathofexile2.com/community/post/683) that the branch lacked. The poe2db
-- translation had mapped Bloodthirst ("Bloodvigour"), Excision ("Excise"), Imminent Doom ("Impending Doom") and Pinned
-- ("Pin") onto existing gems with similar names; the official notes list them as new gems beside those. Beguiling
-- Shades and Skitterbots were not in the translation. Name only: { id, name, color, requireSkillTypes, note }
for _, def in ipairs({
	{ "SupportBeguilingShadesPreviewPlayer", "Beguiling Shades", 3, { SkillType.Attack }, nil },
	{ "SupportBloodthirstPreviewPlayer", "Bloodthirst", 1, ANY_SKILL, "\"Bloodvigour\" in the poe2db translation, which vaal.tools linked to the legacy 0.5 Bloodlust (30% more Melee Physical Damage against Bleeding enemies); whether Bloodthirst works the same is unknown" },
	{ "SupportExcisionPreviewPlayer", "Excision", 3, ANY_SKILL, "\"Excise\" in the poe2db translation, an existing gem that the notes retire" },
	{ "SupportImminentDoomPreviewPlayer", "Imminent Doom", 3, ANY_SKILL, "\"Impending Doom\" in the poe2db translation, an existing gem that the notes change" },
	{ "SupportPinnedPreviewPlayer", "Pinned", 2, HITS, "\"Pin\" in the poe2db translation, the name the notes give Pin I" },
	{ "SupportSkitterbotsPreviewPlayer", "Skitterbots", 3, ANY_SKILL, nil },
}) do
	newSupport({
		id = def[1], name = def[2], color = def[3], requireSkillTypes = def[4],
		description = "(1.0 patch notes: new support gem" .. (def[5] and ("; " .. def[5]) or "") .. NO_TOOLTIP,
	})
end

------------------------------------------------------------------- p13/asctree: official 1.0.0 notes, ascendancy gaps
-- Infernalist: the Infernal Hound's Command: Instability explosion (ExileCon 2026 Day 1 tooltip at level 20, via
-- vaal.tools/release-1-0: "Deals 1632 to 2447 Fire Damage", "Explosion radius is 1.9 metres", Cast Time 1.00s).
-- Only the level 20 numbers are known, so they are fixed values that do not scale with the Hound's level.
skills["InfernalHoundInstabilityMinion"] = {
	name = "Instability",
	hidden = true,
	icon = "Art/2DArt/SkillIcons/WitchSummonInfernalFamiliar.dds",
	description = "Charge at a target, leap at it and explode, dealing a large amount of Fire damage.",
	skillTypes = { [SkillType.Area] = true, [SkillType.Spell] = true, [SkillType.Fire] = true, [SkillType.Damage] = true, },
	castTime = 1,
	qualityStats = { },
	altQualityStats = { },
	levels = {
		[1] = { levelRequirement = 0, },
	},
	statSets = {
		[1] = {
			label = "Instability",
			incrementalEffectiveness = 0.054999999701977,
			statDescriptionScope = "skill_stat_descriptions",
			baseFlags = {
				spell = true,
				area = true,
			},
			constantStats = {
				{ "active_skill_base_area_of_effect_radius", 19 },
			},
			stats = {
				"spell_minimum_base_fire_damage",
				"spell_maximum_base_fire_damage",
				"is_area_damage",
				"is_commandable_skill",
				"base_skill_show_average_damage_instead_of_dps",
			},
			notMinionStat = {
				"spell_minimum_base_fire_damage",
				"spell_maximum_base_fire_damage",
			},
			levels = {
				[1] = { 1632, 2447, statInterpolation = { 1, 1, }, actorLevel = 1, },
			},
		},
	}
}

end
