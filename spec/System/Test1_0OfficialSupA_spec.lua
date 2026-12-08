-- Official 1.0.0 patch notes (pathofexile2.com/community/post/683), Support Gem Changes up to Corrosion (package p12/sup-a)
describe("Test1_0OfficialSupA", function()
	before_each(function()
		newBuild()
	end)

	local function mainSkill()
		return build.calcsTab.mainEnv.player.mainSkill
	end

	local function paste(text, activeSkill)
		build.skillsTab:PasteSocketGroup(text)
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		if activeSkill then
			build.skillsTab.socketGroupList[build.mainSocketGroup].mainActiveSkill = activeSkill
		end
		runCallback("OnFrame")
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function findGem(name)
		for _, gem in pairs(data.gems) do
			if gem.name == name then
				return gem
			end
		end
	end

	local function constant(id, statName)
		for _, stat in ipairs(data.skills[id].statSets[1].constantStats or { }) do
			if stat[1] == statName then
				return stat[2]
			end
		end
	end

	local hitSpellCfg = { flags = bit.bor(ModFlag.Hit, ModFlag.Spell) }

	it("uses the official names of renamed support gems", function()
		for _, name in ipairs({ "Surprise Attack", "Blinding Potency", "Find Weakness", "Measured Ammo Conservation", "Master's Will",
			"Pure Brutality", "Malignant Growth" }) do
			assert.is_not_nil(findGem(name), name)
		end
		for _, name in ipairs({ "Ambush", "Blind Efficacy", "Brute Force", "Bidding III", "Ammo Conservation III" }) do
			assert.is_nil(findGem(name), name)
		end
		assert.are.equals(35, constant("SupportAmmoConservationPlayerThree", "crossbow_attack_%_chance_to_not_consume_ammo"))
	end)

	it("hides the gems that can no longer be obtained", function()
		for _, id in ipairs({ "SupportAlignmentPlayer", "SupportAlignmentPlayerTwo", "SupportAlignmentPlayerThree", "SupportBarbsPlayerThree",
			"SupportBloodlustPlayer", "SupportExcisePlayer" }) do
			assert.is_true(data.skills[id].legacy, id)
		end
	end)

	it("Chaos Attunement gains 20% as Chaos with no less non-Chaos damage", function()
		paste("Fireball 20/0  1")
		local base = mainSkill().skillModList:More(hitSpellCfg, "FireDamage")
		newBuild()
		paste("Fireball 20/0  1\nChaos Attunement 1/0  1")
		local skillModList = mainSkill().skillModList
		assert.are.near(base, skillModList:More(hitSpellCfg, "FireDamage"), 1e-6)
		assert.are.equals(20, constant("SupportAddedChaosDamagePlayer", "non_skill_base_all_damage_%_to_gain_as_chaos"))
	end)

	it("Chain I's less damage applies to Chains only", function()
		paste("Spark 20/0  1\nChain I 1/0  1")
		local first = mainSkill().skillModList:More(hitSpellCfg, "Damage")
		build.configTab.input.skillChainCount = 1
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local chained = mainSkill().skillModList:More(hitSpellCfg, "Damage")
		assert.are.near(0.7, chained / first, 1e-6)
	end)

	it("Find Weakness enables the Critical Weakness option", function()
		paste("Fireball 20/0  1\nFind Weakness 1/0  1")
		assert.is_true(build.calcsTab.mainEnv.player.modDB:Flag(nil, "ApplyCriticalWeakness"))
	end)

	it("Adhesive Grenades II deals 10% more damage per stationary second, up to 40%", function()
		local grenade = data.skills.SupportAdhesiveGrenadesPlayerTwo
		assert.are.equals(10, constant("SupportAdhesiveGrenadesPlayerTwo", "support_sticky_grenade_damage_+%_final_per_second_stationary"))
		assert.is_nil(constant("SupportAdhesiveGrenadesPlayer", "support_sticky_grenade_damage_+%_final"))
		assert.is_not_nil(grenade.statSets[1].statMap["support_sticky_grenade_damage_+%_final_per_second_stationary"])
	end)

	it("Battershout's explosion has flat Physical damage and 5% Critical Hit Chance", function()
		local explosion = data.skills.TriggeredBattershoutExplosionPlayer
		assert.are.same({ 215, 322 }, { explosion.statSets[1].levels[20][1], explosion.statSets[1].levels[20][2] })
		assert.are.equals(5, explosion.levels[20].critChance)
		paste("Infernal Cry 20/0  1\nBattershout 1/0  1")
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		for index, activeSkill in ipairs(group.displaySkillList) do
			if activeSkill.activeEffect.grantedEffect.id == "TriggeredBattershoutExplosionPlayer" then
				group.mainActiveSkill = index
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.equals("TriggeredBattershoutExplosionPlayer", mainSkill().activeEffect.grantedEffect.id)
		assert.are.equals(20, mainSkill().activeEffect.level)
		assert.is_true(build.calcsTab.mainOutput.AverageHit > 0)
	end)

	it("Catalysing Discharge has a 0.5 second cooldown and 25% more damage at level 1", function()
		local discharge = data.skills.TriggeredCatalysingDischargePlayer
		assert.are.equals(0.5, discharge.levels[1].cooldown)
		assert.are.same({ 9, 12 }, { discharge.statSets[2].levels[1][1], discharge.statSets[2].levels[1][2] })
	end)

	it("Combo Finisher II requires 8 Combo and Cold Exposure triggers on Freeze", function()
		assert.are.equals(8, constant("SupportComboFinisherPlayerTwo", "support_combo_finisher_required_number_of_combo_stacks"))
		assert.are.equals(6000, constant("SupportComboFinisherPlayerTwo", "base_combo_stacks_decay_delay_ms"))
		assert.are.equals(8000, constant("SupportColdExposurePlayer", "inflict_exposure_for_x_ms_on_freeze"))
		assert.is_nil(constant("SupportAstralProjectionPlayer", "support_astral_projection_aoe_+%_final"))
		assert.are.equals(40, constant("SupportArcaneSurgePlayer", "support_arcane_surge_gain_buff_on_%_of_maximum_mana_use_threshold"))
		assert.are.equals(6000, constant("ArbitersReachWardPlayer", "support_mothers_ward_base_duration_ms"))
	end)
end)
