-- 1.0 patch notes: Player Changes / Monster Changes (core mechanics)
describe("1.0 core mechanics", function()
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

	it("uses the 1.0 ailment and Impale constants", function()
		assert.are.equals(4, data.misc.PoisonDurationBase)
		assert.are.equals(5, data.misc.IgniteDurationBase)
		assert.are.near(0.30, data.misc.BleedPercentBase, 1e-9)
		assert.are.equals(8, data.misc.BleedDurationBase)
		assert.are.equals(20, data.gameConstants["ImpaleMaximumStacks"])
		assert.are.equals(15, data.misc.CompanionRevivalTimeBase)
	end)

	it("adds Critical Weakness after the Hit's percentage Critical Hit Chance modifiers", function()
		local mods = "Inflicts Critical Weakness on Hit\n100% increased Critical Hit Chance"
		local before = slamWithMods(mods).PreEffectiveCritChance
		build.configTab.input.conditionEnemyCriticalWeakness = true
		local output = rebuild()
		-- default 10 stacks of +1%, not doubled by the 100% increased
		assert.are.near(before + 10, output.PreEffectiveCritChance, 0.01)
		build.configTab.input.enemyCriticalWeaknessStacks = 25
		output = rebuild()
		assert.are.near(before + 10, output.PreEffectiveCritChance, 0.01)
		build.configTab.input.enemyCriticalWeaknessStacks = 4
		output = rebuild()
		assert.are.near(before + 4, output.PreEffectiveCritChance, 0.01)
	end)

	it("makes Withered increase Damage over Time taken", function()
		local _, env = slamWithMods("100% chance to inflict Withered for 2 seconds on Hit")
		build.configTab.input.multiplierWitheredStackCount = 10
		_, env = rebuild()
		local enemyDB = env.enemyDB
		assert.are.equals(50, enemyDB:Sum("INC", nil, "DamageTakenOverTime"))
		assert.are.equals(0, enemyDB:Sum("INC", { flags = ModFlag.Hit }, "ChaosDamageTaken"))
	end)

	it("gives Fully Broken Armour 25% increased and Sundered Armour an additional 25% increased Physical Damage taken", function()
		slamWithMods("Break Armour equal to 10% of Hit damage dealt")
		build.configTab.input.conditionEnemyArmourBroken = true
		local _, env = rebuild()
		local hitCfg = { flags = ModFlag.Hit }
		assert.are.equals(25, env.enemyDB:Sum("INC", hitCfg, "PhysicalDamageTaken"))
		assert.are.equals(1, env.enemyDB:More(hitCfg, "PhysicalDamageTaken"))
		build.configTab.input.conditionEnemySunderedArmour = true
		_, env = rebuild()
		assert.are.equals(50, env.enemyDB:Sum("INC", hitCfg, "PhysicalDamageTaken"))
		assert.are.equals(1, env.enemyDB:More(hitCfg, "PhysicalDamageTaken"))
	end)

	it("lets only Hits that cannot Impale remove Impale", function()
		-- Only Critical Hits Impale, so non-Critical Hits release the stored damage
		local output = slamWithMods("Critical Hits inflict Impale\n+20% to Critical Hit Chance")
		local mh = output.MainHand or output
		assert.is_true((output.ImpaleDPS or 0) > 0)
		local partial = mh.ImpaleModifier
		build.configTab.input.impaleRemovedByOtherHits = true
		output = rebuild()
		mh = output.MainHand or output
		local full = mh.ImpaleModifier
		local crit = mh.CritChance / 100
		assert.are.near((full - 1) * (1 - crit), partial - 1, 0.0001)
	end)

	it("explodes for the stored damage when Impale is removed from a Poisoned enemy", function()
		build.configTab.input.impaleRemovedByOtherHits = true
		local output = slamWithMods("50% chance to Impale Enemies on Hit")
		local base = (output.MainHand or output).ImpaleModifier - 1
		assert.is_true(base > 0)
		build.configTab.input.conditionEnemyPoisoned = true
		output = rebuild()
		assert.are.near(base * 2, (output.MainHand or output).ImpaleModifier - 1, 0.0001)
	end)

	it("has six Charm slots", function()
		assert.is_not_nil(build.itemsTab.slots["Charm 6"])
	end)
end)
