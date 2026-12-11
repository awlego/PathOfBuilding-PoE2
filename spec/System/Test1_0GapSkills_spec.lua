describe("Official 1.0 notes, round 2: skill and support gaps", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv.player.mainSkill
	end

	local function selectStatSet(index)
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		local srcInstance = group.displaySkillList[1].activeEffect.srcInstance
		srcInstance.statSetCalcs = index
		srcInstance.statSet = index
	end

	it("gives inherently triggered skills without a cost table no Cost, so added costs skip them", function()
		for _, id in ipairs({ "TriggeredManaFlarePlayer", "TriggeredCatalysingDischargePlayer", "TriggeredElementalDischargePlayer" }) do
			assert.is_nil(data.skills[id].levels[1].cost, id)
		end
		build.configTab.input.customMods = "+10 to Total Mana Cost of Skills"
		build.skillsTab:PasteSocketGroup("Spark 20/0  1\nCatalysing Elements 1/0  1")
		local out = rebuild()
		assert.is_true(out.ManaHasCost)
		local discharge
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.activeEffect.grantedEffect.id == "TriggeredCatalysingDischargePlayer" then
				discharge = skill
			end
		end
		assert.is_not_nil(discharge)
		local env = build.calcsTab.calcs.initEnv(build, "CALCS")
		for _, skill in ipairs(env.player.activeSkillList) do
			if skill.activeEffect.grantedEffect.id == "TriggeredCatalysingDischargePlayer" then
				env.player.mainSkill = skill
			end
		end
		build.calcsTab.calcs.perform(env)
		assert.is_falsy(env.player.output.ManaHasCost)
	end)

	it("gives Companions their own 15 second Revive timer", function()
		build.skillsTab:PasteSocketGroup("Tamed Companion 20/0  1")
		local output = rebuild()
		assert.are.equals(15, output.MinionRevivalSpeed)
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Skeletal Warrior 20/0  1")
		output = rebuild()
		assert.are.equals(7.5, output.MinionRevivalSpeed)
	end)

	it("reads Shattering Roar's stat set row from the Skeletal Brute gem's level", function()
		build.skillsTab:PasteSocketGroup("Skeletal Brute 13/0  1")
		local _, skill = rebuild()
		local roar
		for _, minionSkill in ipairs(skill.minion.activeSkillList) do
			if minionSkill.activeEffect.grantedEffect.id == "ShatteringRoarSkeletalBruteMinion" then
				roar = minionSkill
			end
		end
		assert.is_truthy(roar)
		assert.are.equals(13, roar.activeEffect.statSetLevel)
		local stats = calcLib.buildSkillInstanceStats(roar.activeEffect, roar.activeEffect.grantedEffect, roar.activeEffect.grantedEffect.statSets[1])
		-- the row of gem level 13, not level 1
		assert.are.equals(data.skills.ShatteringRoarSkeletalBruteMinion.statSets[1].levels[13][1], stats.secondary_minimum_base_cold_damage)
	end)

	it("scales only a Spectre's base Attack damage by level, and its added damage by its power", function()
		build.skillsTab:PasteSocketGroup("Spectre: Quadrilla 20/0  1")
		local _, skill = rebuild()
		local minion = skill.minion
		local minionData = data.minions["Metadata/Monsters/Quadrilla/Quadrilla"]
		local damage = math.floor(data.monsterAllyDamageTable[minion.level]) * minionData.damage
		assert.are.equals(math.floor(damage * (1 - minionData.damageSpread)), minion.weaponData1.PhysicalMin)
		-- only the server-side 25% more is left as an all-damage multiplier
		assert.are.near(0.25, minion.hiddenDamageFixup, 0.0001)
		-- "Quadrillas gain 100% more added damage"
		local minionSkill = minion.mainSkill or minion.activeSkillList[1]
		assert.are.near(2, minionSkill.skillModList:More(minionSkill.skillCfg, "AddedDamage"), 0.0001)
	end)

end)
