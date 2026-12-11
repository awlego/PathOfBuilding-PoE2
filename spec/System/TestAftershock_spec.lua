describe("TestAftershock", function()
	before_each(function()
		newBuild()
	end)

	local function output(gems, mods)
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup(gems)
		if mods then
			build.configTab.input.customMods = mods
			build.configTab:BuildModList()
		end
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("adds the expected Aftershocks of a Slam to its DPS", function()
		local base = output("Rolling Slam 20/0  1")
		local support = output("Rolling Slam 20/0  1\nAftershock I 1/0  1")
		assert.are.equals(25, support.AftershockChance)
		assert.is_true(math.abs(support.TotalDPS / base.TotalDPS - 1.25) < 1e-6)
	end)

	it("counts tree chance for Slams and lets it surpass 100%", function()
		local base = output("Rolling Slam 20/0  1")
		local tree = output("Rolling Slam 20/0  1", "150% Surpassing chance for Slam Skills you use yourself to cause an Aftershock")
		assert.are.equals(150, tree.AftershockChance)
		assert.is_true(math.abs(tree.TotalDPS / base.TotalDPS - 2.5) < 1e-6)
	end)

	it("scales Aftershock III's chance with attack time", function()
		local support = output("Rolling Slam 20/0  1\nAftershock III 1/0  1")
		local quarters = math.floor(1 / support.Speed / 0.25 + 1e-9)
		assert.is_true(quarters >= 1)
		assert.is_true(math.abs(support.AftershockChance - 15 * (1 + 0.15 * quarters)) < 1e-6)
	end)

	it("does not apply to skills that are not Slams", function()
		local strike = output("Mace Strike 20/0  1", "150% Surpassing chance for Slam Skills you use yourself to cause an Aftershock")
		assert.is_nil(strike.AftershockChance)
	end)
end)
