describe("Mountain's Teachings", function()
	before_each(function()
		newBuild()
	end)

	local wayOfTheMountain = "100% Surpassing chance per enemy Power to gain Mountain's Teachings on Immobilising an enemy, up to a maximum of 30\nLose a Mountain's Teaching when you are Hit, or when you use or Sustain an Attack that benefits from Mountain's Teachings"

	local function parse(line)
		local list, extra = modLib.parseMod(line)
		assert.is_nil(extra)
		return list
	end

	local function rebuild(enabled, uptime, enemyPhysicalDamage)
		build.configTab.input.customMods = wayOfTheMountain .. "\n+2000 to maximum Life\n+3000 to Armour"
		build.configTab.input.conditionMountainsTeachings = enabled
		build.configTab.input.mountainsTeachingsUptime = uptime
		build.configTab.input.enemyIsBoss = "None"
		build.configTab.input.enemyPhysicalDamage = enemyPhysicalDamage
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	it("parses Way of the Mountain and the hand wraps line", function()
		local mods = parse("100% Surpassing chance per enemy Power to gain Mountain's Teachings on Immobilising an enemy, up to a maximum of 30")
		assert.are.same("MountainsTeachingsChance", mods[1].name)
		assert.are.equals(100, mods[1].value)
		assert.are.same("MountainsTeachingsStacksMax", mods[2].name)
		assert.are.equals(30, mods[2].value)
		assert.are.same("CanGainMountainsTeachings", mods[3].name)
		assert.are.equals(0, #parse("Lose a Mountain's Teaching when you are Hit, or when you use or Sustain an Attack that benefits from Mountain's Teachings"))
		assert.are.equals(30, parse("30% Surpassing chance per enemy Power to gain Mountain's Teachings on Immobilising an enemy if you have the Way of the Mountain Ascendancy Passive Skill")[1].value)
	end)

	it("grants more Attack damage and Stun Threshold, scaled by uptime", function()
		build.skillsTab:PasteSocketGroup("Falling Thunder 20/0  1")
		local off, env = rebuild(false)
		local skill = env.player.mainSkill
		assert.are.equals(1, skill.skillModList:More(skill.skillCfg, "Damage"))
		local baseStun = off.StunThreshold

		local on, env = rebuild(true)
		skill = env.player.mainSkill
		assert.are.equals(1.15, skill.skillModList:More(skill.skillCfg, "Damage"))
		assert.are.near(baseStun * 1.5, on.StunThreshold, 1)
		assert.are.equals(30, on.MountainsTeachingsStacksMax)

		local half, env = rebuild(true, 50)
		assert.are.near(baseStun * 1.25, half.StunThreshold, 1)
	end)

	it("reduces small Hits only", function()
		local off = rebuild(false, nil, 100)
		local on = rebuild(true, nil, 100)
		assert.is_true(on.SmallHitApplies)
		assert.are.near(off.totalTakenHit * 0.6, on.totalTakenHit, 0.01)
		assert.is_true(on.TotalEHP > off.TotalEHP)

		-- A Hit larger than 30% of maximum Life is unaffected
		local bigOff = rebuild(false, nil, 100000)
		local bigOn = rebuild(true, nil, 100000)
		assert.is_false(bigOn.SmallHitApplies)
		assert.are.near(bigOff.totalTakenHit, bigOn.totalTakenHit, 0.01)
	end)
end)
