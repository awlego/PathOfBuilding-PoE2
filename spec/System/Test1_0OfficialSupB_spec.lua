-- Official 1.0 patch notes, support gems Corrupting Cry to Perfection (package sup-b)
describe("Test1_0OfficialSupB", function()
	before_each(function()
		newBuild()
	end)

	local function findGem(name)
		for _, gem in pairs(data.gems) do
			if gem.name == name then
				return gem
			end
		end
	end

	local function equipItem(raw)
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
	end

	local function mainSkillFor(skillLine)
		build.skillsTab:PasteSocketGroup(skillLine)
		runCallback("OnFrame")
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainEnv.player.mainSkill
	end

	local function selectGranted(grantedId)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		for index, activeSkill in ipairs(group.displaySkillList) do
			if activeSkill.activeEffect.grantedEffect.id == grantedId then
				group.mainActiveSkill = index
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainEnv.player.mainSkill
	end

	local function setConfig(values)
		for var, value in pairs(values) do
			build.configTab.input[var] = value
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	it("uses the official names", function()
		for _, name in ipairs({ "Inferno", "Tectonic Ground", "Burst Nova", "Overamplification", "Charged Sparks",
			"Polar Sparks", "Ancestral Crescendo", "Charge Inhibitor", "Fresh Clip", "Rapid Clip" }) do
			local gem = findGem(name)
			assert.is_not_nil(gem, name)
			assert.is_true(gem.grantedEffect.support, name)
		end
		assert.are.equals("SupportElementalArmamentPlayerThree", data.gems[data.gemForBaseName["elemental conflux support"]].grantedEffectId)
		assert.are.equals("Inferno", findGem("Inferno").gemFamily)
	end)

	it("retires the gems the notes say can no longer be obtained", function()
		for _, name in ipairs({ "Crackling Barrier", "Excise", "Execrate", "Fire Penetration I", "Fire Penetration II",
			"Incision", "Inexorable Critical I", "Inexorable Critical II", "Lightning Penetration", "Overreach" }) do
			assert.is_true(findGem(name).grantedEffect.legacy, name)
		end
	end)

	it("pastes Elemental Conflux as the active skill and 'Elemental Conflux Support' as the support", function()
		build.skillsTab:PasteSocketGroup("Elemental Conflux 20/0  1\nElemental Conflux Support 1/0  1")
		runCallback("OnFrame")
		local group = build.skillsTab.socketGroupList[#build.skillsTab.socketGroupList]
		assert.are.equals("ElementalConfluxPlayer", group.gemList[1].gemData.grantedEffectId)
		assert.are.equals("SupportElementalArmamentPlayerThree", group.gemList[2].gemData.grantedEffectId)
	end)

	it("gives Elemental Conflux 20% more Elemental Attack damage and 5% more per Elemental Ailment", function()
		equipItem("New Item\nWooden Club\nQuality: 0")
		local skill = mainSkillFor("Boneshatter 20/0  1\nElemental Conflux Support 1/0  1")
		local function more(stat)
			local s = build.calcsTab.mainEnv.player.mainSkill
			local cfg = copyTable(s.skillCfg, true)
			cfg.keywordFlags = bit.bor(cfg.keywordFlags or 0, KeywordFlag.Attack)
			return s.skillModList:More(cfg, stat)
		end
		assert.are.near(1.2, more("ElementalDamage"), 1e-9)
		assert.are.near(1, more("Damage"), 1e-9)
		assert.is_true(skill.skillModList:Flag(skill.skillCfg, "CannotIgnite"))
		setConfig({ conditionEnemyShocked = true, conditionEnemyIgnited = true })
		assert.are.near(1.1, more("Damage"), 1e-9)
	end)

	it("gives Creeping Chill a Cold DoT of 9.7 to 469.6 per second at levels 1 to 20", function()
		local chill = data.skills["TriggeredCreepingChillPlayer"].statSets[1]
		assert.are.equals(582, chill.levels[1][1])
		assert.are.equals(28176, chill.levels[20][1])
		mainSkillFor("Frost Wall 20/0  1\nCreeping Chill 1/0  1")
		local skill = selectGranted("TriggeredCreepingChillPlayer")
		assert.are.equals("TriggeredCreepingChillPlayer", skill.activeEffect.grantedEffect.id)
		assert.are.equals(20, skill.activeEffect.level)
		assert.is_true(build.calcsTab.mainOutput.TotalDot > 0)
	end)

	it("stops Profane Decay and the Int-based Elemental Discharge dealing damage", function()
		assert.is_true(data.skills["TriggeredDecayingHexPlayer"].statSets[1].previewUnknown)
		assert.is_true(data.skills["TriggeredElementalDischargePlayer"].statSets[1].previewUnknown)
	end)

	it("sets the 1.0 gem tiers", function()
		assert.are.equals(5, findGem("Heightened Curse").Tier)
		assert.are.equals(2, findGem("Hex Bloom").Tier)
		assert.are.equals(3, findGem("Persistent Ground I").Tier)
	end)

	it("gives Expanse 100% increased Area of Effect in the Increased Area of Effect family", function()
		local expanse = data.skills["SupportExpansePlayer"]
		assert.is_truthy(isValueInArray(expanse.gemFamily, "IncreasedAreaOfEffect"))
		assert.are.same({ "base_skill_area_of_effect_+%", 100 }, expanse.statSets[1].constantStats[2])
	end)

	it("gives Medved's Felling 5% increased Attack Speed per 5 Rage", function()
		equipItem("New Item\nWooden Club\nQuality: 0")
		local skill = mainSkillFor("Boneshatter 20/0  1\nMedved's Felling 1/0  1")
		local cfg = copyTable(skill.skillCfg, true)
		local base = skill.skillModList:Sum("INC", cfg, "Speed")
		setConfig({ multiplierRage = 20 })
		skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals(base + 20, skill.skillModList:Sum("INC", skill.skillCfg, "Speed"))
	end)
end)
