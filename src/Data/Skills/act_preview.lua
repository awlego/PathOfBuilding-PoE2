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

end
