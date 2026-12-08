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

	it("gives Explosive Concoction a Mini Flasks stat set at 80-327% with a 1.4 metre radius", function()
		local statSet = data.skills.ExplosiveConcoctionPlayer.statSets[2]
		assert.are.equals("Mini Flasks", statSet.label)
		assert.are.equals(0.8, statSet.levels[1].baseMultiplier)
		assert.are.equals(3.27, statSet.levels[20].baseMultiplier)
		assert.is_true(statSet.levels[21].baseMultiplier > 3.27)
		local radius
		for _, stat in ipairs(statSet.constantStats) do
			if stat[1] == "active_skill_base_area_of_effect_radius" then
				radius = stat[2]
			end
		end
		assert.are.equals(14, radius)
		-- same base Fire damage as the main flask
		assert.are.same(data.skills.ExplosiveConcoctionPlayer.statSets[1].levels[20][1], statSet.levels[20][1])
	end)

	it("renames Soulrend to Soul Rend and lists its Decay part as unknown", function()
		assert.are.equals("Soul Rend", data.skills.SoulrendPlayer.name)
		assert.are.equals("Soul Rend", data.gems["Metadata/Items/Gems/SkillGemSoulrend"].name)
		assert.are.equals("Grants Skill: Level (1-20) Soul Rend", data.itemBases["Rending Staff"].implicit)
		assert.is_true(data.skills.SoulrendPlayer.statSets[3].previewUnknown)
	end)

	it("makes Shields grant Parry and Raise Shield at Level (1-20)", function()
		assert.are.equals("Grants Skill: Level (1-20) Parry", data.itemBases["Hardwood Targe"].implicit)
		assert.are.equals("Grants Skill: Level (1-20) Raise Shield", data.itemBases["Splintered Tower Shield"].implicit)
		for name, base in pairs(data.itemBases) do
			if base.implicit then
				assert.is_nil(base.implicit:match("Grants Skill: Parry"), name)
				assert.is_nil(base.implicit:match("Grants Skill: Raise Shield"), name)
			end
		end
	end)

	it("computes Molten Blast's Armour Break from 50% of its Ignite damage", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace\nAdds 50 to 100 Fire Damage")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Molten Blast 20/0  1")
		local out = rebuild()
		assert.is_true((out.IgniteDPS or 0) > 0)
		assert.are.near(out.IgniteDPS * 0.5, out.IgniteArmourBreakPerSecond, 0.01)
	end)

	it("keeps Hammer of the Gods' Hammerfall duration unscalable", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Hammer of the Gods 20/0  1")
		build.configTab.input.customMods = "100% increased Skill Effect Duration"
		local out, skill = rebuild()
		assert.is_truthy(skill.skillData.durationUnscalable)
		assert.are.equals(1, out.DurationMod)
		assert.are.near(2.5, out.Duration, 0.04)
	end)

	it("gives inherently triggered 0-cost skills no Cost, so added costs skip them", function()
		for _, id in ipairs({ "TriggeredManaFlarePlayer", "TriggeredBattershoutExplosionPlayer", "TriggeredElementalDischargePlayer", "IronWardNovaPlayer", "TriggeredPoisonSporesPustule" }) do
			assert.is_nil(data.skills[id].levels[1].cost, id)
		end
		-- "The Soaring Midnight skill now has a base cost of 0, meaning it can scale with base costs from other sources"
		assert.are.equals(0, data.skills.NightfallSoaringMidnightPlayer.levels[1].cost.Mana)
		build.configTab.input.customMods = "+10 to Total Mana Cost of Skills"
		build.skillsTab:PasteSocketGroup("Incinerate 20/0  1") -- fuel-only, no Cost
		local out = rebuild()
		assert.is_falsy(out.ManaHasCost)
		build.skillsTab:PasteSocketGroup("Spark 20/0  1")
		build.mainSocketGroup = 2
		out = rebuild()
		assert.is_true(out.ManaHasCost)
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

	it("gives Overgrown Plant skills their 'when wet' bonuses from a config option", function()
		build.skillsTab:PasteSocketGroup("Thrashing Vines 20/0  1")
		local _, skill = rebuild()
		local damageMore = skill.skillModList:More(skill.skillCfg, "Damage")
		local areaMore = skill.skillModList:More(skill.skillCfg, "AreaOfEffect")
		build.configTab.input.conditionOvergrown = true
		_, skill = rebuild()
		assert.are.near(damageMore * 1.5, skill.skillModList:More(skill.skillCfg, "Damage"), 0.0001)
		assert.are.near(areaMore * 1.5, skill.skillModList:More(skill.skillCfg, "AreaOfEffect"), 0.0001)
	end)

	it("calculates Arctic Armour's burst of ice as a 164-246 Cold Hit at level 20", function()
		build.skillsTab:PasteSocketGroup("Arctic Armour 20/0  1")
		local out, skill = rebuild()
		assert.are.equals(164, skill.skillData.ColdMin)
		assert.are.equals(246, skill.skillData.ColdMax)
		assert.is_true((out.AverageHit or 0) > 0)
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

	it("adds up to 0.5 s to Leap Slam's attack time by distance, 50% by default", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Leap Slam 20/0  1")
		local out = rebuild()
		local weaponTime = 1 / build.calcsTab.mainEnv.player.weaponData1.AttackRate
		local average = out.Time
		build.configTab.input.leapDistanceTravelledPercent = 100
		out = rebuild()
		local full = out.Time
		build.configTab.input.leapDistanceTravelledPercent = 0
		out = rebuild()
		local none = out.Time
		assert.are.near(0.5, full - none, 0.001)
		assert.are.near(0.25, average - none, 0.001)
		assert.are.near(weaponTime + 0.65, none, 0.001)
	end)
end)
