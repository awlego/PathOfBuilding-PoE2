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
end)
