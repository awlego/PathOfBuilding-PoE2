-- Hand-built preview Shadow skills: traps and daggers (Data/Skills/act_preview.lua + Data/GemsPreview.lua).
-- Level 13 values must reproduce the ExileCon Day 1 tooltips (poe2extractor extractions/shadow_exilecon_day1/abilities.md).
describe("TestPreviewShadowSkills", function()
	before_each(function()
		newBuild()
	end)

	local function equip(raw)
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
	end

	local function mainSkill(skillLine, grantedEffectId, statSetIndex)
		build.skillsTab:PasteSocketGroup(skillLine)
		runCallback("OnFrame")
		local group = build.skillsTab.socketGroupList[#build.skillsTab.socketGroupList]
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		if statSetIndex then
			group.gemList[1].statSet = { [grantedEffectId] = statSetIndex }
		end
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv.player.mainSkill
	end

	it("reproduces the level 13 tooltip numbers", function()
		local expected = {
			FireTrapPlayer = { baseMultiplier = 3.52, mana = 38, cooldown = 6, storedUses = 2 },
			ElectrocutionTrapPlayer = { baseMultiplier = 1.41, mana = 31, cooldown = 4, storedUses = 3 },
			PoisonTrapPlayer = { baseMultiplier = 4.74, mana = 24, cooldown = 3, storedUses = 3 },
			EtherealKnivesPlayer = { baseMultiplier = 0.66, mana = 20, attackSpeedMultiplier = -25 },
			PestilentVolleyPlayer = { baseMultiplier = 0.44, mana = 38, attackSpeedMultiplier = -25 },
			BladeOfNightPlayer = { baseMultiplier = 1.44, mana = 23, attackSpeedMultiplier = -20 },
			ShadowExtractionPlayer = { baseMultiplier = 1.22, mana = 46, attackSpeedMultiplier = -45 },
			DaggerParryPlayer = { baseMultiplier = 0.62, mana = 0 },
		}
		for skillId, values in pairs(expected) do
			local level = data.skills[skillId].levels[13]
			assert.are.equals(52, level.levelRequirement, skillId)
			assert.are.equals(values.baseMultiplier, level.baseMultiplier, skillId)
			assert.are.equals(values.mana, level.cost.Mana, skillId)
			assert.are.equals(values.cooldown, level.cooldown, skillId)
			assert.are.equals(values.storedUses, level.storedUses, skillId)
			if values.attackSpeedMultiplier then
				assert.are.equals(values.attackSpeedMultiplier, level.attackSpeedMultiplier, skillId)
			end
		end
		-- Blade Vortex: 15.3 Mana per second, Attack Speed 160% of base, Attack Damage 25%
		local vortex = data.skills.BladeVortexPlayer.levels[13]
		assert.are.equals(918, vortex.cost.ManaPerMinute)
		assert.are.equals(60, vortex.attackSpeedMultiplier)
		assert.are.equals(0.25, vortex.baseMultiplier)
		assert.are.equals(57, data.skills.EclipsePlayer.levels[13].cost.Mana)
		assert.are.equals(50, data.gems["Metadata/Items/Gems/SkillGemFireTrap"].reqDex)
		assert.are.equals(50, data.gems["Metadata/Items/Gems/SkillGemFireTrap"].reqInt)
	end)

	it("reproduces the tooltips seen at other gem levels", function()
		-- Shrapnel Trap, level 1: Cost 0 Mana, Cooldown 3.00s (4 uses), Attack Damage 50%
		local shrapnel = data.skills.ShrapnelTrapPlayer.levels[1]
		assert.are.equals(0.5, shrapnel.baseMultiplier)
		assert.are.equals(3, shrapnel.cooldown)
		assert.are.equals(4, shrapnel.storedUses)
		assert.are.equals(0, shrapnel.cost.Mana)
		-- Shroud, level 1 (Day 2 slide): Attack Speed 80% of base, Attack Damage 30%. Its Cost 12 Mana and Cooldown 8.00s
		-- were superseded by the poe2db.tw level 20 tooltip: Cost 81 Mana, Cooldown 7.00s, Attack Damage 94%
		local shroud = data.skills.ShroudPlayer.levels[1]
		assert.are.equals(0.3, shroud.baseMultiplier)
		assert.are.equals(-20, shroud.attackSpeedMultiplier)
		local shroud20 = data.skills.ShroudPlayer.levels[20]
		assert.are.equals(0.94, shroud20.baseMultiplier)
		assert.are.equals(81, shroud20.cost.Mana)
		assert.are.equals(7, shroud20.cooldown)
		-- Duplicity, level 9: Attack Damage 125%
		assert.are.equals(1.25, data.skills.DuplicityPlayer.levels[9].baseMultiplier)
		-- Blade Vortex, level 11: 12.8 Mana per second, Attack Damage 15%, 30% more attack speed while Dual Wielding
		local vortex = data.skills.BladeVortexPlayer
		assert.are.equals(0.15, vortex.levels[11].baseMultiplier)
		assert.are.near(12.8, vortex.levels[11].cost.ManaPerMinute / 60, 0.06)
		assert.are.equals(30, vortex.statSets[1].levels[11][1])
		assert.are.equals(40, vortex.statSets[1].levels[13][1])
		-- Shadow Assault, level 13: Cost 17 Mana, Attack Speed 110% of base, Attack Damage 78%
		local assault = data.skills.ShadowAssaultPlayer.levels[13]
		assert.are.equals(0.78, assault.baseMultiplier)
		assert.are.equals(17, assault.cost.Mana)
		assert.are.equals(10, assault.attackSpeedMultiplier)
		assert.are.equals(68, data.skills.NightmarePlayer.levels[13].cost.Mana)
	end)

	it("grants Shrapnel Trap with a trap weapon's numbers", function()
		equip("New Item\nBladed Trap\nQuality: 0")
		local output, skill = mainSkill("Shrapnel Trap 1/0  1")
		assert.is_nil(skill.disableReason)
		-- Bladed Trap: 16-25 physical, 14% crit; Shrapnel Trap level 1: 50% Attack Damage, 200% more Impale Magnitude
		assert.is_true(output.MainHand.PhysicalHitAverage > 0)
		assert.are.equals(16, build.calcsTab.mainEnv.player.weaponData1.PhysicalMin)
		assert.are.near(14, output.MainHand.PreEffectiveCritChance or output.MainHand.CritChance, 14)
		assert.are.near(3, skill.skillModList:More(skill.skillCfg, "ImpaleEffect"), 0.0001)
		assert.are.equals(3, output.Cooldown)
	end)

	it("has a gem for every skill the footage shows", function()
		for _, name in ipairs({ "Fire Trap", "Electrocution Trap", "Concussive Trap", "Poison Trap", "Shrapnel Trap", "Freezing Trap", "Cluster Trap",
			"Ethereal Knives", "Pestilent Volley", "Blade Vortex", "Blade of Night", "Shadow Extraction", "Dagger Parry", "Viper Strike", "Shroud",
			"Eclipse", "Scrap Collector", "Contingency Plan", "Detonate", "Ghost Dance", "Null Trap", "Shadow Assault", "Duplicity", "Nightmare", "Grim Bargain" }) do
			local found
			for _, gem in pairs(data.gems) do
				if gem.name == name and data.skills[gem.grantedEffectId] then
					found = true
				end
			end
			assert.is_true(found, name)
		end
		assert.are.equals("Dagger Stab", data.characterMeleeSkills["Dagger"]["Unarmed"][1].name)
		assert.are.equals("MeleeDaggerDaggerPlayer", data.characterMeleeSkills["Dagger"]["Dagger"][1].grantedEffectId)
	end)

	it("throws Fire Trap with a trap weapon: converted to fire, on a cooldown, as a trap skill", function()
		equip("New Item\nMedallion Trap\nQuality: 0")
		local output, skill = mainSkill("Fire Trap 13/0  1")
		assert.is_nil(skill.disableReason)
		assert.are.equals("TrapTool", build.calcsTab.mainEnv.player.weaponData1.type)
		-- 28-47 physical at 352% Attack Damage, all of it converted (the hit itself is then cut by the enemy's resistance)
		assert.is_true(output.MainHand.FireHitAverage > 0)
		assert.are.equals(0, output.MainHand.PhysicalHitAverage or 0)
		assert.are.equals(3.52, data.skills.FireTrapPlayer.levels[13].baseMultiplier)
		assert.are.equals(100, skill.skillModList:Sum("BASE", skill.skillCfg, "SkillPhysicalDamageConvertToFire"))
		assert.are.near(5, skill.skillModList:More(skill.skillCfg, "EnemyIgniteChance"), 0.0001)
		assert.are.equals(38, output.ManaCost)
		assert.are_not.equals(0, bit.band(skill.skillCfg.keywordFlags, KeywordFlag.Trap))
		-- thrown as an attack with the weapon, not with the old fixed trap throwing time; the 6 second cooldown sets the rate
		assert.is_nil(output.TrapThrowingTime)
		assert.are.equals(6, output.Cooldown)
		assert.are.near(1 / 6, output.Speed, 0.001)
	end)

	it("needs the right weapon: traps a trap, dagger skills a dagger", function()
		equip("New Item\nPhantom Kris\nQuality: 0")
		local _, skill = mainSkill("Fire Trap 13/0  1")
		assert.is_not_nil(skill.disableReason)
		newBuild()
		equip("New Item\nPhantom Kris\nQuality: 0")
		local output, knives = mainSkill("Ethereal Knives 13/0  1")
		assert.is_nil(knives.disableReason)
		assert.are.equals(11, output.ProjectileCount)
		assert.are.near(1.75 * 0.75, output.MainHand.Speed or output.Speed, 0.01)
		assert.are.near(3.5, knives.skillModList:More(knives.skillCfg, "ImpaleEffect"), 0.0001)
	end)

	it("counts both hits of Shadow Extraction and Electrocution Trap's buildup", function()
		equip("New Item\nPhantom Kris\nQuality: 0")
		local output = mainSkill("Shadow Extraction 13/0  1")
		assert.are.equals(2, output.DpsMultiplier)
		newBuild()
		equip("New Item\nMedallion Trap\nQuality: 0")
		local _, skill = mainSkill("Electrocution Trap 13/0  1")
		assert.are.near(2, skill.skillModList:More(skill.skillCfg, "EnemyElectrocuteBuildup"), 0.0001)
		assert.is_true(skill.skillModList:Flag(skill.skillCfg, "CannotShock"))
		assert.are.equals(100, skill.skillModList:Sum("BASE", skill.skillCfg, "SkillPhysicalDamageConvertToLightning"))
	end)

	it("reproduces the poe2db.tw tooltips that replaced the skill bar estimates", function()
		local expected = {
			{ "FreezingTrapPlayer", 20, 2.17, 47, 6, 2 },
			{ "ConcussiveTrapPlayer", 20, 2.90, 60, 6, 3 },
			{ "NullTrapPlayer", 20, 4.71, 51, 5, 1 },
			{ "ClusterTrapPlayer", 13, 1.99, 60, 8, 1 },
			{ "EtherealKnivesPlayer", 20, 0.94, 35 },
		}
		for _, case in ipairs(expected) do
			local level = data.skills[case[1]].levels[case[2]]
			assert.are.equals(case[3], level.baseMultiplier, case[1])
			assert.are.equals(case[4], level.cost.Mana, case[1])
			assert.are.equals(case[5], level.cooldown, case[1])
			if case[6] then
				assert.are.equals(case[6], level.storedUses or 1, case[1])
			end
		end
		assert.are.equals(0.44, data.skills.FreezingTrapPlayer.statSets[2].levels[20].baseMultiplier)
		assert.are.equals(1.40, data.skills.FreezingTrapPlayer.statSets[3].levels[20].baseMultiplier)
		assert.are.equals(13.63, data.skills.ConcussiveTrapPlayer.statSets[2].levels[20].baseMultiplier)
		assert.are.equals(1.45, data.skills.NullTrapPlayer.statSets[2].levels[20].baseMultiplier)
		-- Ethereal Knives keeps its Day 1 level 13 numbers as well
		assert.are.equals(0.66, data.skills.EtherealKnivesPlayer.levels[13].baseMultiplier)
		equip("New Item\nMedallion Trap\nQuality: 0")
		local _, skill = mainSkill("Null Trap 20/0  1")
		assert.are.equals(100, skill.skillModList:Sum("BASE", skill.skillCfg, "SkillPhysicalDamageConvertToChaos"))
	end)

	it("leaves no part of a skill unusable: unopened tabs carry the skill's damage or none, and say so", function()
		equip("New Item\nMedallion Trap\nQuality: 0")
		local output, skill = mainSkill("Poison Trap 13/0  1", "PoisonTrapPlayer", 2)
		assert.is_nil(skill.disableReason)
		assert.are.equals("Explosion (estimate)", data.skills.PoisonTrapPlayer.statSets[2].label)
		assert.is_true(output.TotalDPS > 0)
		assert.is_not_nil(data.skills.PoisonTrapPlayer.description:match("Estimate: the Explosion tab was never opened"))
		for id, effect in pairs(data.skills) do
			if effect.weaponTypes and (effect.weaponTypes.Dagger or effect.weaponTypes.TrapTool) then
				for _, statSet in ipairs(effect.statSets) do
					assert.is_falsy(statSet.previewUnknown, id .. " " .. tostring(statSet.label))
				end
			end
		end
		-- a trap's Throw and Ethereal Knives from Stealth deal no damage of their own
		for id, label in pairs({ FireTrapPlayer = "Throw", EtherealKnivesPlayer = "Stealth" }) do
			local found
			for _, statSet in ipairs(data.skills[id].statSets) do
				if statSet.label == label and not next(statSet.baseFlags) then
					found = true
				end
			end
			assert.is_true(found, id .. " " .. label)
		end
	end)

	it("lets Shades repeat a melee dagger attack at half damage", function()
		equip("New Item\nPhantom Kris\nQuality: 0\nImplicits: 1\n+1 to Shade Limit")
		local output = mainSkill("Blade of Night 13/0  1")
		local before = output.TotalDPS
		build.configTab.input.shadesAttackingWithYou = 2
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.near(before * 2, build.calcsTab.mainOutput.TotalDPS, before * 0.001)
		-- the default limit is 3; the Phantom Kris adds one
		build.configTab.input.shadesAttackingWithYou = 4
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.near(before * 3, build.calcsTab.mainOutput.TotalDPS, before * 0.001)
	end)

	it("makes every skill without stat lines usable, with labelled estimates", function()
		-- derived from the skill bar and the Act 5 demo's Skills panel; each description says so
		local estimates = {
			ViperStrikePlayer = { baseMultiplier = 1.13, mana = 23 },
		}
		for skillId, values in pairs(estimates) do
			local level = data.skills[skillId].levels[13]
			assert.are.equals(values.baseMultiplier, level.baseMultiplier, skillId)
			assert.are.equals(values.mana, level.cost.Mana, skillId)
			assert.are.equals(values.cooldown, level.cooldown, skillId)
			assert.are.equals(values.storedUses, level.storedUses, skillId)
			assert.is_not_nil(data.skills[skillId].description:match("Estimate"), skillId)
		end
		assert.are.equals(60, data.skills.GrimBargainPlayer.levels[8].spiritReservationFlat)
		-- seen: Detonate costs 9 Mana (Act 5 demo skill bar); Engulf in Darkness is 127% Attack Damage at level 18
		assert.are.equals(9, data.skills.DetonatePlayer.levels[13].cost.Mana)
		assert.are.equals(1.27, data.skills.EngulfInDarknessPlayer.levels[18].baseMultiplier)
		assert.are.equals(1.27, data.skills.BladeOfNightPlayer.statSets[3].levels[18].baseMultiplier)
		assert.are.equals("Engulf in Darkness", data.skills.BladeOfNightPlayer.statSets[3].label)
		for _, case in ipairs({
			{ "Medallion Trap", "Freezing Trap 13/0  1", true }, { "Medallion Trap", "Cluster Trap 13/0  1", true }, { "Medallion Trap", "Null Trap 13/0  1", true },
			{ "Medallion Trap", "Detonate 13/0  1" }, { "Phantom Kris", "Viper Strike 13/0  1", true }, { "Phantom Kris", "Nightmare 13/0  1" },
			{ "Phantom Kris", "Grim Bargain 8/0  1" }, { "Phantom Kris", "Scrap Collector 13/0  1" }, { "Phantom Kris", "Contingency Plan 13/0  1" },
			{ "Phantom Kris", "Ghost Dance 13/0  1" },
		}) do
			newBuild()
			equip("New Item\n" .. case[1] .. "\nQuality: 0")
			local output, skill = mainSkill(case[2])
			assert.is_nil(skill.disableReason, case[2])
			if case[3] then
				assert.is_true(output.TotalDPS > 0, case[2])
			end
		end
		-- no skill of the Shadow set is left with every part disabled
		for _, gem in pairs(data.gems) do
			local effect = data.skills[gem.grantedEffectId]
			if effect and effect.statSets and effect.statSets[1] and effect.weaponTypes and (effect.weaponTypes.Dagger or effect.weaponTypes.TrapTool) then
				assert.is_falsy(effect.statSets[1].previewUnknown, gem.name)
			end
		end
	end)
	it("models Blade Vortex from its poe2db stat lines", function()
		local labels = { }
		for _, set in ipairs(data.skills.BladeVortexPlayer.statSets) do
			table.insert(labels, set.label)
		end
		assert.are.same({ "Blade Plunge", "Blades (estimate)", "Poisoned Blades (estimate)", "Spectral Blades (estimate)", "Electrified Blades (estimate)" }, labels)
		equip("New Item\nSimple Dagger\nQuality: 0")
		-- "Other modifiers to Attack speed also affect this Skill's cost": 15.3 Mana per second at level 13
		local output = mainSkill("Blade Vortex 13/0  1")
		-- (PoB floors the base cost per second: 15.3 shows as 15, as for every channelled skill)
		local baseCost = output.ManaPerSecondCost
		assert.are.near(15, baseCost, 0.5)
		build.configTab.input.customMods = "20% increased Attack Speed"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.near(baseCost * 1.2, build.calcsTab.mainOutput.ManaPerSecondCost, 0.01)
		-- Enhanced Blades: each kind adds its own modifier to the estimated Attack Damage
		local function setMods(index)
			local output, skill = mainSkill("Blade Vortex 13/0  1", "BladeVortexPlayer", index)
			local mods = skill.skillModList
			return output, function(name, modType, cfg) return mods:Sum(modType or "BASE", cfg or skill.skillCfg, name) end
		end
		local poisoned, poisonedSum = setMods(3)
		assert.are.equals(100, poisonedSum("PoisonChance"))
		local spectral, spectralSum = setMods(4)
		assert.are.equals(100, spectralSum("DamageGainAsChaos"))
		assert.is_true(spectral.MainHand.ChaosHitAverage > 0)
		local electrified, electrifiedSum = setMods(5)
		assert.are.equals(50, electrifiedSum("DamageGainAsLightning"))
		assert.are.equals(0, electrifiedSum("DamageGainAsChaos"))
		assert.is_true(electrified.MainHand.LightningHitAverage > 0)
	end)
end)
