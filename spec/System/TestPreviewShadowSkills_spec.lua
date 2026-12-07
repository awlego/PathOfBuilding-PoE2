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
		-- Blade Vortex: 15.3 Mana per second, Attack Speed 160% of base, Attack Damage 16% (World Tour; Day 1 read 25%)
		local vortex = data.skills.BladeVortexPlayer.levels[13]
		assert.are.equals(918, vortex.cost.ManaPerMinute)
		assert.are.equals(60, vortex.attackSpeedMultiplier)
		assert.are.equals(0.16, vortex.baseMultiplier)
		assert.are.equals(65, data.skills.EclipsePlayer.levels[13].cost.Mana)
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
		-- Duplicity: 162% at level 13 (World Tour). The Day 2 level 9 slide's 125% was an earlier build.
		assert.are.equals(1.62, data.skills.DuplicityPlayer.levels[13].baseMultiplier)
		-- Blade Vortex, level 11 (Day 1): 12.8 Mana per second, Attack Damage 15%, 30% more attack speed while Dual Wielding;
		-- the World Tour level 13 tooltip's 16% and 30% sit on the same curve
		local vortex = data.skills.BladeVortexPlayer
		assert.are.near(0.15, vortex.levels[11].baseMultiplier, 0.01)
		assert.are.near(12.8, vortex.levels[11].cost.ManaPerMinute / 60, 0.06)
		assert.are.equals(30, vortex.statSets[1].levels[11][1])
		assert.are.equals(30, vortex.statSets[1].levels[13][1])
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

	it("grants Shrapnel Trap from an equipped trap's implicit", function()
		build.characterLevel = 30
		build.characterLevelAutoMode = false
		build.controls.characterLevel:SetText(30)
		equip("New Item\nBladed Trap\nQuality: 0\nImplicits: 1\nGrants Skill: Shrapnel Trap")
		local group = build.skillsTab.socketGroupList[1]
		assert.is_not_nil(group)
		assert.are.equals("Default Attack", group.source)
		assert.are.equals("Weapon 1", group.slot)
		assert.are.equals("ShrapnelTrapPlayer", group.gemList[1].skillId)
		build.mainSocketGroup = 1
		build.buildFlag = true
		runCallback("OnFrame")
		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("ShrapnelTrapPlayer", skill.activeEffect.grantedEffect.id)
		assert.is_nil(skill.disableReason)
		-- levels with the character, like other weapon-granted skills
		assert.are.equals(8, skill.activeEffect.level)
		assert.is_true(build.calcsTab.mainOutput.MainHand.PhysicalHitAverage > 0)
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
		assert.are.equals("Explosion", data.skills.PoisonTrapPlayer.statSets[2].label)
		assert.is_true(output.AverageDamage > 0)
		-- a tab no footage has opened is still labelled and described as an estimate
		assert.are.equals("Blades (estimate)", data.skills.BladeVortexPlayer.statSets[2].label)
		assert.is_not_nil(data.skills.BladeVortexPlayer.description:match("Estimate: the Blades, Poisoned Blades, Spectral Blades, Electrified Blades tabs were never opened"))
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
		assert.are.equals(60, data.skills.GrimBargainPlayer.levels[8].spiritReservationFlat)
		-- seen: Detonate costs 12 Mana at level 13 (World Tour); Engulf in Darkness is 127% Attack Damage at level 18
		-- (amulet), which its steep level curve from 94% at level 13 reproduces to within 1%
		assert.are.equals(12, data.skills.DetonatePlayer.levels[13].cost.Mana)
		assert.are.near(1.27, data.skills.EngulfInDarknessPlayer.levels[18].baseMultiplier, 0.015)
		assert.are.near(1.27, data.skills.BladeOfNightPlayer.statSets[3].levels[18].baseMultiplier, 0.015)
		assert.are.equals("Engulf in Darkness", data.skills.BladeOfNightPlayer.statSets[3].label)
		for _, case in ipairs({
			{ "Medallion Trap", "Freezing Trap 13/0  1", true }, { "Medallion Trap", "Cluster Trap 13/0  1", true }, { "Medallion Trap", "Null Trap 13/0  1", true },
			{ "Medallion Trap", "Detonate 13/0  1" }, { "Phantom Kris", "Viper Strike 13/0  1", true }, { "Phantom Kris", "Nightmare 13/0  1" },
			{ "Phantom Kris", "Grim Bargain 8/0  1" }, { "Phantom Kris", "Scrap Collector 13/0  1" }, { "Medallion Trap", "Contingency Plan 13/0  1" },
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

	-- poe2extractor extractions/lumdoun_shadow_worldtour: every Shadow gem at level 13, every tab
	it("reproduces the World Tour level 13 tooltips", function()
		local function level13(id) return data.skills[id].levels[13] end
		local function setAt(id, label, level)
			for _, set in ipairs(data.skills[id].statSets) do
				if set.label == label then return set.levels[level or 13].baseMultiplier end
			end
		end
		for id, values in pairs({
			ShroudPlayer = { 0.66, 45, 7.4 }, FreezingTrapPlayer = { 1.41, 26, 6 }, ViperStrikePlayer = { 1.64, 22 },
			ConcussiveTrapPlayer = { 1.88, 33, 6 }, NullTrapPlayer = { 3.05, 29, 5 }, DuplicityPlayer = { 1.62, 0 },
			ContingencyPlanPlayer = { nil, 57, 50 }, WhispersOfTheDamnedPlayer = { nil, 56, 6 }, WhirlingBladesPlayer = { 0.65, 40 },
			EclipsePlayer = { nil, 65 }, DetonatePlayer = { nil, 12 },
		}) do
			assert.are.equals(values[1], level13(id).baseMultiplier, id)
			assert.are.equals(values[2], level13(id).cost.Mana, id)
			assert.are.equals(values[3], level13(id).cooldown, id)
		end
		assert.are.equals(0.32, setAt("FreezingTrapPlayer", "Small Explosions"))
		assert.are.equals(1.00, setAt("FreezingTrapPlayer", "Ice Fragments"))
		assert.are.equals(7.38, setAt("ConcussiveTrapPlayer", "Icy Blast (Frozen target)"))
		assert.are.equals(0.59, setAt("ViperStrikePlayer", "Virulent Burst"))
		assert.are.equals(0.94, setAt("BladeOfNightPlayer", "Engulf in Darkness"))
		assert.are.equals(0.94, setAt("DuplicityPlayer", "Engulf in Darkness"))
		assert.are.equals(5.48, setAt("PestilentVolleyPlayer", "Explosion (detonated Gas Cloud)"))
		assert.are.equals(4.73, setAt("PoisonTrapPlayer", "Explosion"))
		assert.are.equals(1.77, setAt("ShadowAssaultPlayer", "Dashing Shade"))
		assert.are.equals(1.77, setAt("ShadowExtractionPlayer", "Backstab"))
		assert.are.equals(0.94, setAt("ClusterTrapPlayer", "Bombs"))
		-- Shroud's cooldown falls with level: 8.00s at 1, 7.40s at 13, 7.00s at 20
		assert.are.equals(8, data.skills.ShroudPlayer.levels[1].cooldown)
		assert.are.equals(7, data.skills.ShroudPlayer.levels[20].cooldown)
		-- trap Hits and Engulf in Darkness grow 1.54 times from level 13 to 20, which joins these tooltips to poe2db's
		assert.are.near(2.17, data.skills.FreezingTrapPlayer.levels[20].baseMultiplier, 0.005)
		assert.are.near(2.90, data.skills.ConcussiveTrapPlayer.levels[20].baseMultiplier, 0.005)
		assert.are.near(1.45, setAt("NullTrapPlayer", "Engulf in Darkness", 20), 0.005)
		-- the two new gems exist, with the tooltips' requirements
		assert.are.equals("Whirling Blades", data.gems["Metadata/Items/Gems/SkillGemWhirlingBlades"].name)
		assert.are.equals("Dagger", data.gems["Metadata/Items/Gems/SkillGemWhirlingBlades"].weaponRequirements)
		assert.are.equals(50, data.gems["Metadata/Items/Gems/SkillGemWhispersOfTheDamned"].reqDex)
		assert.are.equals(50, data.gems["Metadata/Items/Gems/SkillGemViperStrike"].reqInt)
	end)

	it("calculates the World Tour parts and the two new skills", function()
		equip("New Item\nPhantom Kris\nQuality: 0")
		-- Whirling Blades: 20 Projectiles, Impale, +0.60s added Attack Time
		local output, skill = mainSkill("Whirling Blades 13/0  1")
		assert.is_nil(skill.disableReason)
		assert.is_true(output.TotalDPS > 0)
		assert.are.equals(20, output.ProjectileCount)
		assert.are.equals(100, skill.skillModList:Sum("BASE", skill.skillCfg, "ImpaleChance"))
		local whirlingSpeed = output.Speed
		-- Viper Strike Poisons with 100% more Magnitude; Virulent Burst with 200% more
		output, skill = mainSkill("Viper Strike 13/0  1")
		assert.are.equals(100, skill.skillModList:Sum("BASE", skill.skillCfg, "PoisonChance"))
		assert.are.equals(2, skill.skillModList:More({ keywordFlags = KeywordFlag.Poison }, "AilmentMagnitude"))
		output, skill = mainSkill("Viper Strike 13/0  1", "ViperStrikePlayer", 2)
		assert.is_true(output.TotalDPS > 0)
		-- Whispers of the Damned: Empowered Attacks Gain 42% of Damage as extra Chaos Damage
		newBuild()
		equip("New Item\nPhantom Kris\nQuality: 0")
		output = mainSkill("Ethereal Knives 13/0  1")
		local knives = build.mainSocketGroup
		build.skillsTab:PasteSocketGroup("Whispers of the Damned 13/0  1")
		build.mainSocketGroup = knives
		build.buildFlag = true
		runCallback("OnFrame")
		local plain = build.calcsTab.mainOutput.MainHand.ChaosHitAverage or 0
		build.configTab.input.conditionEmpowered = true
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.is_true((build.calcsTab.mainOutput.MainHand.ChaosHitAverage or 0) > plain)
		-- Contingency Plan: Empowered Traps deal 22% more damage
		newBuild()
		equip("New Item\nMedallion Trap\nQuality: 0")
		output = mainSkill("Fire Trap 13/0  1")
		local trap, before = build.mainSocketGroup, output.AverageDamage
		build.skillsTab:PasteSocketGroup("Contingency Plan 13/0  1")
		build.mainSocketGroup = trap
		build.configTab.input.conditionEmpowered = true
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.near(before * 1.22, build.calcsTab.mainOutput.AverageDamage, before * 0.001)
		-- Pestilent Volley's detonated Gas Cloud and Cluster Trap's bombs are calculated
		newBuild()
		equip("New Item\nPhantom Kris\nQuality: 0")
		output = mainSkill("Pestilent Volley 13/0  1", "PestilentVolleyPlayer", 3)
		assert.is_true(output.MainHand.FireHitAverage > 0)
		newBuild()
		equip("New Item\nMedallion Trap\nQuality: 0")
		output = mainSkill("Cluster Trap 13/0  1", "ClusterTrapPlayer", 2)
		assert.is_true(output.AverageDamage > 0)
		-- Phantom Kris: 1.75 attacks per second, plus 0.60s
		assert.are.near(1 / (1 / 1.75 + 0.6), whirlingSpeed, 0.01)
	end)
end)
