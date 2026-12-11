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

	it("computes Molten Blast's Armour Break from 50% of its Ignite damage", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace\nAdds 50 to 100 Fire Damage")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Molten Blast 20/0  1")
		local out = rebuild()
		assert.is_true((out.IgniteDPS or 0) > 0)
		assert.are.near(out.IgniteDPS * 0.5, out.IgniteArmourBreakPerSecond, 0.01)
	end)

	it("adds Leap Slam's Attack Time by the distance travelled", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Leap Slam 20/0  1")
		local function time(percent)
			build.configTab.input.leapDistanceTravelledPercent = percent
			return 1 / rebuild().Speed
		end
		local none = time(0)
		assert.are.near(none + 0.25, time(50), 0.001)
		assert.are.near(none + 0.5, time(100), 0.001)
	end)

	it("gives Flicker Strike's extra strikes the client's 185% more Attack Speed", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Flicker Strike 20/0  1")
		rebuild()
		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.near(2.85, skill.skillModList:More(skill.skillCfg, "Speed"), 0.0001)
	end)

	it("needs both hands for Cyclone: two Swords or one Two Handed Sword", function()
		local function disabled()
			rebuild()
			local effect = build.calcsTab.mainEnv.player.mainSkill.activeEffect
			return (effect.statSetCalcs or effect.statSet).skillFlags.disable
		end
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nShortsword")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Cyclone 20/0  1")
		assert.is_true(disabled())
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nShortsword")
		build.itemsTab:AddDisplayItem()
		assert.is_falsy(disabled())
	end)

	it("deals a share of the enemy's Blood Loss with Herald of Blood and Rending Dash", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nShortsword")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Rending Dash 20/0  1")
		assert.is_nil(rebuild().BloodLossDamage)
		build.configTab.input.enemyBloodLoss = 1000
		-- "Lose Life equal to 50% of consumed Blood Loss" at level 20, once per use
		local out = rebuild()
		assert.are.near(500 * out.Speed, out.BloodLossDamage, 0.001)
	end)

	it("reports Haemorrhage's Ruptured Bleeding per Hit", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nShortsword")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Haemorrhage 20/0  1")
		local out = rebuild()
		assert.is_true(out.MainHand.PhysicalHitAverage > 0)
		assert.are.near(out.MainHand.PhysicalHitAverage * 2, out.RupturedBleeding, 0.01)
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
