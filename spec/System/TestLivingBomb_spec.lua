-- Living Bomb is a Tier 3 skill gem (poe2db.tw/us/Living_Bomb; changed in the official 1.0 notes), so it must be
-- selectable in the gem list rather than flagged as an item-granted skill.
describe("TestLivingBomb", function()
	before_each(function()
		newBuild()
	end)

	it("is a selectable skill gem", function()
		local gem = data.gems["Metadata/Items/Gems/SkillGemLivingBombPlayer"]
		assert.is_not_nil(gem)
		assert.are.equals("Living Bomb", gem.name)
		assert.are.equals(3, gem.Tier)
		assert.is_falsy(gem.grantedEffect.fromItem)
		assert.is_falsy(gem.grantedEffect.fromTree)
	end)

	it("deals its level 20 base Fire damage as an average hit", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		build.configTab.input.customMods = "+300 to Intelligence"
		build.configTab:BuildModList()
		build.skillsTab:PasteSocketGroup("Living Bomb 20/0  1")
		runCallback("OnFrame")
		build.mainSocketGroup = 1
		build.buildFlag = true
		runCallback("OnFrame")

		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("Living Bomb", skill.activeEffect.grantedEffect.name)
		assert.are.equals(20, skill.activeEffect.level)
		assert.is_truthy(skill.skillData.showAverage)
		-- 481-721 Fire at level 20 (average 601), before enemy resistance and crit
		assert.are.equals(481, skill.skillData.FireMin)
		assert.are.equals(721, skill.skillData.FireMax)
		local output = build.calcsTab.mainOutput
		assert.is_true(output.AverageHit > 0)
		assert.are.equals(15, math.floor(output.Duration))
	end)
end)
