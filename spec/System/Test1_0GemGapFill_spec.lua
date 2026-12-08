-- 1.0 patch notes, gem gap-fill round two: gems the export lacks (Break Endurance, Break Posture, Dreamer's Knell,
-- Arctic Spark) and the newly calculated Charge Inhibitor, Perfection and Tasalio's Rhythm values
-- (Data/Skills/act_preview.lua "1.0 patch notes: gem gap-fill (round two)", Data/Skills/sup_dex.lua).
describe("Test1_0GemGapFill", function()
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

	local function equipClub()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWooden Club\nQuality: 0")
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

	local function setConfig(values)
		for var, value in pairs(values) do
			build.configTab.input[var] = value
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	it("has the support gems the notes bring back or rename", function()
		for _, name in ipairs({ "Break Endurance", "Break Posture", "Dreamer's Knell", "Arctic Spark" }) do
			local gem = findGem(name)
			assert.is_not_nil(gem, name)
			assert.is_true(gem.grantedEffect.support, name)
			assert.is_falsy(gem.grantedEffect.legacy, name)
		end
		assert.is_true(findGem("Dreamer's Knell").grantedEffect.isLineage)
		assert.are.equals("Armour Break", findGem("Break Endurance").gemFamily)
	end)

	it("scales Dreamer's Knell's Small Bell from 40% to 125% at level 20", function()
		local bell = data.skills["TriggeredDreamersKnellPlayer"]
		assert.are.equals(0.40, bell.levels[1].baseMultiplier)
		assert.are.equals(1.25, bell.levels[20].baseMultiplier)
		for level = 2, 40 do
			assert.is_true(bell.levels[level].baseMultiplier >= bell.levels[level - 1].baseMultiplier, level)
		end
		assert.are.same({ "TriggeredDreamersKnellPlayer" }, { findGem("Dreamer's Knell").additionalGrantedEffectId1 })
	end)

	it("calculates the Small Bell at the Supported Skill's level", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
		mainSkillFor("Tempest Bell 15/0  1\nDreamer's Knell 1/0  1")
		local bell
		for _, activeSkill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if activeSkill.activeEffect.grantedEffect.id == "TriggeredDreamersKnellPlayer" then
				bell = activeSkill
			end
		end
		assert.is_not_nil(bell)
		assert.are.equals(15, bell.activeEffect.level)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		for index, activeSkill in ipairs(group.displaySkillList) do
			if activeSkill.activeEffect.grantedEffect.id == "TriggeredDreamersKnellPlayer" then
				group.mainActiveSkill = index
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("TriggeredDreamersKnellPlayer", mainSkill.activeEffect.grantedEffect.id)
		assert.is_true(build.calcsTab.mainOutput.AverageDamage > 0)
	end)

	it("gives Charge Inhibitor 15% more Damage only while you have a Charge", function()
		local skill = mainSkillFor("Spark 20/0  1\nCharge Inhibitor 1/0  1")
		assert.are.equals(1, skill.skillModList:More(skill.skillCfg, "Damage"))
		setConfig({ usePowerCharges = true })
		skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.near(1.15, skill.skillModList:More(skill.skillCfg, "Damage"), 1e-9)
	end)

	it("gives Perfection 8% more Damage per stack, up to 3", function()
		equipClub()
		local skill = mainSkillFor("Perfect Strike 20/0  1\nPerfection 1/0  1")
		local base = skill.skillModList:More(skill.skillCfg, "Damage")
		setConfig({ multiplierPerfection = 5 })
		skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.near(base * 1.24, skill.skillModList:More(skill.skillCfg, "Damage"), 1e-9)
	end)

	it("gives Tasalio's Rhythm 15% more Damage per stack, up to 3", function()
		equipClub()
		local skill = mainSkillFor("Perfect Strike 20/0  1\nTasalio's Rhythm 1/0  1")
		local base = skill.skillModList:More(skill.skillCfg, "Damage")
		setConfig({ multiplierTasaliosRhythm = 2 })
		skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.near(base * 1.30, skill.skillModList:More(skill.skillCfg, "Damage"), 1e-9)
		setConfig({ multiplierTasaliosRhythm = 4 })
		skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.near(base * 1.45, skill.skillModList:More(skill.skillCfg, "Damage"), 1e-9)
	end)

	it("limits Rakiata's Flow to Empowered Spells and Attacks", function()
		local flow = data.skills["SupportRakiatasFlowPlayer"]
		assert.are.same({ SkillType.Spell, SkillType.Attack }, flow.requireSkillTypes)
		local skill = mainSkillFor("Spark 20/0  1\nRakiata's Flow 1/0  1")
		local supported = false
		for _, effect in ipairs(skill.effectList) do
			supported = supported or effect.grantedEffect.id == "SupportRakiatasFlowPlayer"
		end
		assert.is_true(supported)
		local function invertChance()
			local s = build.calcsTab.mainEnv.player.mainSkill
			return s.skillModList:Sum("CHANCE", s.skillCfg, "HitsInvertEleResChance")
		end
		assert.are.equals(0, invertChance())
		setConfig({ conditionEmpowered = true })
		assert.are.equals(1, invertChance())
	end)
end)
