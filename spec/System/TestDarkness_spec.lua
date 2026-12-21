-- Darkness (1.0): an Ambush (an Attack made from Stealth) spends all of your Darkness, and deals 2% more Damage per
-- Darkness spent. Base Maximum Darkness is 30
describe("TestDarkness", function()
	before_each(function()
		newBuild()
		build.characterLevelAutoMode = false
		build.characterLevel = 90
	end)

	local function recalc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	local function equip(base, skills)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. base)
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup(skills)
		build.mainSocketGroup = #build.skillsTab.socketGroupList
	end

	local function with(mods, input)
		-- flat Damage keeps rounding out of the comparisons, and Fire as enemy Armour is not linear
		build.configTab.input.customMods = "Adds 1000 to 1000 Fire Damage to Attacks\n" .. (mods or "")
		for _, var in ipairs({ "conditionAmbushing", "darknessSpent", "conditionEclipseActive", "multiplierDarknessSpentRecently" }) do
			build.configTab.input[var] = input and input[var]
		end
		return recalc()
	end

	it("leaves builds with no use for Darkness alone", function()
		equip("Plated Mace", "Rolling Slam 20/0  1")
		local output = with()
		assert.is_nil(output.MaximumDarkness)
		assert.is_nil(output.DarknessMoreDamage)
	end)

	it("adds to Maximum Darkness", function()
		equip("Plated Mace", "Rolling Slam 20/0  1")
		local output = with("+5 to Maximum Darkness\n+3 to Maximum Darkness")
		assert.are.equals(38, output.MaximumDarkness)
		assert.are.equals(38, output.DarknessSpent)
		-- not Ambushing: no Damage from it
		assert.is_nil(output.DarknessMoreDamage)
	end)

	it("deals 2% more Damage per Darkness spent by an Ambush", function()
		equip("Plated Mace", "Rolling Slam 20/0  1")
		local base = with().AverageDamage
		local output = with(nil, { conditionAmbushing = true })
		assert.are.equals(30, output.MaximumDarkness)
		assert.are.equals(60, output.DarknessMoreDamage)
		assert.are.near(base * 1.6, output.AverageDamage, base * 0.005)

		output = with("+10 to Maximum Darkness", { conditionAmbushing = true })
		assert.are.near(base * 1.8, output.AverageDamage, base * 0.005)

		-- the Darkness option is how much you have; it cannot go over the maximum, and can be none
		output = with(nil, { conditionAmbushing = true, darknessSpent = 10 })
		assert.are.near(base * 1.2, output.AverageDamage, base * 0.005)
		output = with(nil, { conditionAmbushing = true, darknessSpent = 99 })
		assert.are.near(base * 1.6, output.AverageDamage, base * 0.005)
		output = with(nil, { conditionAmbushing = true, darknessSpent = 0 })
		assert.are.near(base, output.AverageDamage, base * 0.005)
	end)

	it("counts as consuming an increased amount of Darkness", function()
		equip("Plated Mace", "Rolling Slam 20/0  1")
		local base = with().AverageDamage
		local output = with("Skills that consume Darkness count as consuming 50% increased amount of Darkness", { conditionAmbushing = true })
		assert.are.equals(90, output.DarknessMoreDamage)
		assert.are.near(base * 1.9, output.AverageDamage, base * 0.005)
	end)

	it("Ambushes at Maximum Darkness while Eclipse is active", function()
		equip("Plated Mace", "Rolling Slam 20/0  1")
		local base = with().AverageDamage
		local output = with(nil, { conditionEclipseActive = true, darknessSpent = 5 })
		assert.are.near(base * 1.6, output.AverageDamage, base * 0.005)
	end)

	it("Dark Torture spends Darkness to Ambush, with 30% less effect of Darkness", function()
		equip("Plated Mace", "Rolling Slam 20/0  1\nDark Torture 1/0  1")
		-- not enough Darkness to pay for it
		local output = with(nil, { darknessSpent = 29 })
		assert.is_nil(output.DarknessMoreDamage)
		local base = output.AverageDamage
		output = with()
		assert.are.near(30 * 0.7 * 2, output.DarknessMoreDamage, 0.001)
		assert.are.near(base * 1.42, output.AverageDamage, base * 0.005)
	end)

	it("Whirling Blades throws a knife per Darkness spent when Ambushing", function()
		equip("Glass Shank", "Whirling Blades 20/0  1")
		local count = with().ProjectileCount
		assert.are.equals(count + 30, with(nil, { conditionAmbushing = true }).ProjectileCount)
		assert.are.equals(count + 12, with(nil, { conditionAmbushing = true, darknessSpent = 12 }).ProjectileCount)
	end)

	it("Cloak of Darkness turns Darkness spent into Guard", function()
		equip("Plated Mace", "Rolling Slam 20/0  1")
		build.skillsTab:PasteSocketGroup("Cloak of Darkness 20/0  1")
		local output = with()
		assert.are.equals(0, output.sharedGuardAbsorb or 0)
		output = with(nil, { conditionAmbushing = true })
		-- level 20: 22 Guard per Darkness consumed
		assert.are.equals(22 * 30, output.sharedGuardAbsorb)
	end)

	it("Grim Bargain makes Darkness more powerful", function()
		equip("Plated Mace", "Rolling Slam 20/0  1")
		build.skillsTab:PasteSocketGroup("Grim Bargain 1/0  1")
		local output = with(nil, { conditionAmbushing = true })
		-- level 1: 3% increased amount of Darkness consumed
		assert.are.near(30 * 1.03 * 2, output.DarknessMoreDamage, 0.001)
	end)

	it("scales Chaos Damage with Darkness spent in the last 8 seconds, up to the limit", function()
		equip("Plated Mace", "Rolling Slam 20/0  1")
		local line = "1% Increased Chaos Damage per Darkness spent in the last 8 seconds up to 30%"
		local _, env = with(line, { multiplierDarknessSpentRecently = 12 })
		assert.are.equals(12, env.player.modDB:Sum("INC", nil, "ChaosDamage"))
		_, env = with(line, { multiplierDarknessSpentRecently = 50 })
		assert.are.equals(30, env.player.modDB:Sum("INC", nil, "ChaosDamage"))
	end)

	it("reports Darkness regeneration", function()
		equip("Plated Mace", "Rolling Slam 20/0  1")
		local output = with("Regenerate 3 Darkness per second")
		assert.are.equals(3, output.DarknessRegen)
		assert.are.equals(30, output.MaximumDarkness)
	end)
end)
