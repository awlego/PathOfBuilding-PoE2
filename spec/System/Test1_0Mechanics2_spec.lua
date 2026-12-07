-- 1.0 patch notes: mechanics left "not modelled" by the first pass
describe("1.0 mechanics, second pass", function()
	before_each(function()
		newBuild()
	end)

	local function slamWithMods(mods)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Rolling Slam 20/0  1")
		build.configTab.input.customMods = mods
		build.configTab:BuildModList()
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	it("doubles Life loss while the enemy has Corrupted Blood", function()
		local before = slamWithMods("Adds 1000 to 2000 Lightning Damage to Attacks").TotalDPS
		build.configTab.input.enemyCorruptedBloodPercent = 25
		local output, env = rebuild()
		-- 25% of Life as Corrupted Blood: 75% of Life left to deal, so 1/0.75 = 1.333x
		assert.are.near(4 / 3, env.enemyDB:More(nil, "DamageTaken"), 0.005)
		assert.is_true(output.TotalDPS > before * 1.3)
		assert.is_true(env.enemyDB:Flag(nil, "Condition:CorruptedBlood"))
		build.configTab.input.enemyCorruptedBloodPercent = 80
		output, env = rebuild()
		-- capped at half of maximum Life, which is a full doubling
		assert.are.near(2, env.enemyDB:More(nil, "DamageTaken"), 0.005)
	end)
end)
