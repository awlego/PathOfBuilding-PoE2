-- 1.0 patch notes, second pass (package fixtu)
describe("1.0 fixes (fixtu)", function()
	before_each(function()
		newBuild()
		-- ModCache.lua still holds the 0.5 mapping of these lines; it is regenerated after the 1.0 packages are merged
		for _, line in ipairs({ "30% of Mana Recovery from Flasks also applies to Life" }) do
			modLib.parseModCache[line] = nil
		end
	end)

	it("applies Wellspring's share of Mana Flask recovery to Life", function()
		build.skillsTab:PasteSocketGroup("Ball Lightning 1/0  1")
		build.itemsTab:CreateDisplayItemFromRaw([[
			Test Flask
			Ultimate Mana Flask
			Effect is not removed when Unreserved Mana is Filled
		]])
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Flask 2"]:SetSelItemId(build.itemsTab.items[1].id)
		build.itemsTab.slots["Flask 2"].active = true
		build.configTab.input.customMods = "30% of Mana Recovery from Flasks also applies to Life"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")

		local output = build.calcsTab.calcsOutput
		assert.are.equals(30, build.calcsTab.calcsEnv.player.modDB:Sum("BASE", nil, "ManaFlaskRecoveryAppliesToLife"))
		assert.is_true(output.ManaRecovery > 0)
		assert.are.near(output.ManaRecovery * 0.30, output.LifeRecovery, 0.01)
	end)

	local function parse(line)
		modLib.parseModCache[line] = nil
		return modLib.parseMod(line)
	end

	it("knows the tree's additional Aftershock chance lines (display only)", function()
		for _, line in ipairs({
			"20% chance for Mace Slam Skills you use yourself to cause an additional Aftershock",
			"15% chance for Shapeshift Slam Skills you use yourself to cause an additional Aftershock",
			"25% chance for Slam Skills you use yourself to cause an additional Aftershock",
			"5% chance for Slam Skills to cause an additional Aftershock",
			"Slams have 20% chance to cause an additional Aftershock",
		}) do
			local mods, extra = parse(line)
			assert.are.same({}, mods, line)
			assert.is_nil(extra, line)
		end
	end)

	it("reads 'within 2 metres' as the old Close Range condition", function()
		local mods, extra = parse("15% increased Melee Damage with Hits within 2 metres")
		assert.is_nil(extra)
		assert.are.equals("Damage", mods[1].name)
		assert.are.same({ type = "Condition", var = "AtCloseRange" }, mods[1][1])

		mods, extra = parse("3% increased Attack Speed per Enemy within 2 metres")
		assert.is_nil(extra)
		assert.are.same({ type = "Condition", var = "AtCloseRange" }, mods[1][1])
		assert.are.same({ type = "Multiplier", var = "NearbyEnemies" }, mods[1][2])

		mods, extra = parse("16% increased Accuracy Rating within 2 metres")
		assert.is_nil(extra)
		assert.are.equals("AccuracyVsEnemy", mods[1].name)

		-- "against enemies within N metres" keeps its distance check
		mods = parse("30% increased Stun Buildup against enemies within 2 metres")
		assert.are.equals("MultiplierThreshold", mods[1][1].type)
	end)
end)
