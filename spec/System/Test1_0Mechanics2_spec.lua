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

	it("lets Freeze and Pin be Consumed once, twice or three times by enemy rarity", function()
		build.configTab.input.enemyIsBoss = "None"
		local output = slamWithMods("")
		assert.are.equals(1, output.FreezeConsumeLimit)
		assert.are.equals(1, output.PinConsumeLimit)
		build.configTab.input.conditionEnemyRareOrUnique = true
		output = rebuild()
		assert.are.equals(2, output.FreezeConsumeLimit)
		build.configTab.input.enemyIsBoss = "Boss"
		output = rebuild()
		assert.are.equals(3, output.FreezeConsumeLimit)
		assert.are.equals(3, output.PinConsumeLimit)
	end)

	it("gives Frostfire 25% more Ignite plus 25% more per Freeze Consumed", function()
		build.configTab.input.enemyIsBoss = "None"
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1\nFrostfire 1/0  1")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local cfg = { keywordFlags = KeywordFlag.Ignite }
		local skillModList = build.calcsTab.mainEnv.player.mainSkill.skillModList
		local notFrozen = skillModList:More(cfg, "AilmentMagnitude")
		build.configTab.input.conditionEnemyFrozen = true
		local _, env = rebuild()
		skillModList = env.player.mainSkill.skillModList
		-- Normal enemy: one Freeze to Consume
		assert.are.near(notFrozen * 1.25 * 1.25, skillModList:More(cfg, "AilmentMagnitude"), 0.01)
		build.configTab.input.enemyIsBoss = "Boss"
		_, env = rebuild()
		skillModList = env.player.mainSkill.skillModList
		-- Unique enemy: three Freezes to Consume
		assert.are.near(notFrozen * 1.25 * 1.75, skillModList:More(cfg, "AilmentMagnitude"), 0.01)
	end)
	it("counts flask passive bonuses as up after a recent Flask use without an active Flask", function()
		local _, env = slamWithMods("10% increased Attack Speed during any Flask Effect\n30% increased Life Regeneration rate during Effect of any Life Flask")
		assert.are.equals(0, env.player.modDB:Sum("INC", nil, "LifeRegen"))
		local speedBefore = env.player.modDB:Sum("INC", { flags = ModFlag.Attack }, "Speed")
		build.configTab.input.conditionUsedLifeFlaskRecently = true
		_, env = rebuild()
		assert.are.equals(speedBefore + 10, env.player.modDB:Sum("INC", { flags = ModFlag.Attack }, "Speed"))
		assert.are.equals(30, env.player.modDB:Sum("INC", nil, "LifeRegen"))
	end)

	it("splashes the Poisoned-target Impale explosion onto other nearby enemies", function()
		build.configTab.input.impaleRemovedByOtherHits = true
		build.configTab.input.conditionEnemyPoisoned = true
		local output, env = slamWithMods("50% chance to Impale Enemies on Hit")
		assert.is_true(output.ImpaleDPS > 0)
		assert.is_nil(output.ImpaleExplosionSplashDPS)
		-- the nearby-enemies config is offered once the explosion applies
		assert.is_truthy(env.multipliersUsed["NearbyEnemies"])
		build.configTab.input.multiplierNearbyEnemies = 3
		output = rebuild()
		-- the Poison eruption is 20% of the stored damage: a sixth of the Impale damage; two enemies besides the target take it
		assert.are.near(output.ImpaleDPS * 0.2 / 1.2 * 2, output.ImpaleExplosionSplashDPS, 0.01)
	end)

	it("charges the skill cost each time a Totem uses the skill", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Shockwave Totem 20/0  1")
		local output = rebuild()
		assert.is_true(output.ManaCost > 0)
		assert.are.near(output.ManaCost * output.Speed * output.TotemsSummoned, output.ManaPerSecondCost, 0.01)
		build.configTab.input.TotemsSummoned = 3
		local three = rebuild()
		assert.are.equals(3, three.TotemsSummoned)
		assert.are.near(three.ManaCost * three.Speed * 3, three.ManaPerSecondCost, 0.01)
	end)
end)
