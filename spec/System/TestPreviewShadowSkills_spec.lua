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
			ConcussiveTrapPlayer = { baseMultiplier = 1.88, mana = 33, cooldown = 6, storedUses = 3 },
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

	it("has a gem for every skill the footage shows", function()
		for _, name in ipairs({ "Fire Trap", "Electrocution Trap", "Concussive Trap", "Poison Trap", "Shrapnel Trap", "Freezing Trap", "Cluster Trap",
			"Ethereal Knives", "Pestilent Volley", "Blade Vortex", "Blade of Night", "Shadow Extraction", "Dagger Parry", "Viper Strike", "Shroud",
			"Eclipse", "Scrap Collector", "Contingency Plan", "Detonate", "Ghost Dance" }) do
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

	it("lists the parts no tooltip showed, disabled with a reason", function()
		equip("New Item\nMedallion Trap\nQuality: 0")
		local _, skill = mainSkill("Concussive Trap 13/0  1", "ConcussiveTrapPlayer", 2)
		assert.is_not_nil(skill.disableReason:match("^Preview: Icy Blast"))
		newBuild()
		equip("New Item\nMedallion Trap\nQuality: 0")
		_, skill = mainSkill("Freezing Trap 13/0  1")
		assert.is_not_nil(skill.disableReason:match("^Preview"))
		for id, label in pairs({ EtherealKnivesPlayer = "Stealth", PoisonTrapPlayer = "Explosion", ShadowExtractionPlayer = "Backstab", BladeOfNightPlayer = "Ambushing" }) do
			local found
			for _, statSet in ipairs(data.skills[id].statSets) do
				if statSet.label == label and statSet.previewUnknown then
					found = true
				end
			end
			assert.is_true(found, id .. " " .. label)
		end
	end)
end)
