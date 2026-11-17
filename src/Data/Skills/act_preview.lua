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
		}, { "is_area_damage", "base_lightning_damage_can_electrocute", "never_shock" }),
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
		}, { "is_area_damage" }, { mod("PoisonChance", "BASE", 100) }),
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
		}, { "is_area_damage" }, { mod("ImpaleChance", "BASE", 100) }),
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
	description = "Channel to periodically Extract Impales from targets in a large radius around you, creating blades that are pulled into orbit around you. These blades disintegrate after Hitting enemies a fixed number of times, but continue orbiting if you stop Channelling. Your weapon also orbits you as a blade while Channelling, but returns to your hand when you stop. (Preview: the Extraction Hits one Impaled target per Attack time and cannot Impale. Blades: radius 0.7 metres, orbit radius 1.5 metres, one orbit every 0.67 seconds, maximum 50 non-weapon blades, which disintegrate after 5 Hits. Enhanced Blades: blades Extracted from Poisoned targets Poison on Hit with 500% more Magnitude; Spectral blades Gain 100% of damage as Chaos; Electrified blades Gain 50% as Lightning; 100% more damage for each additional Impale Extracted to create them. No tooltip gives the blades a damage of their own, so they are not calculated. Attack Damage was seen as 15% at level 11 and 25% at level 13, and the Dual Wielding speed as 30% and 40%: other levels continue that straight line.)",
	spec = { damage = 0.25, manaPerSecond = 15.3, attackSpeed = 60 },
	statSets = {
		statSet("Extraction", { attack = true, area = true }, nil, {
			{ "active_skill_base_area_of_effect_radius", 60 },
		}, { "active_skill_attack_speed_+%_final_while_dual_wielding", "is_area_damage" }),
		unknownStatSet("Blades", { attack = true, area = true }),
		unknownStatSet("Enhanced Blades", { attack = true, area = true }),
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

end
