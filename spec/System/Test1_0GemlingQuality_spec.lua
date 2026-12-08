describe("Test1_0GemlingQuality", function()
	before_each(function()
		newBuild()
	end)

	teardown(function()
		-- newBuild() takes care of resetting everything in setup()
	end)

	local function altStats(skillId)
		local grantedEffect = data.skills[skillId]
		assert.is_not_nil(grantedEffect, skillId)
		local statSet = grantedEffect.statSets[1]
		local base = calcLib.buildSkillInstanceStats({ level = 20, quality = 20 }, grantedEffect, statSet)
		local alt = calcLib.buildSkillInstanceStats({ level = 20, quality = 20 }, grantedEffect, statSet, true)
		return base, alt
	end

	local function allocateAdvancedThaumaturgy()
		build.spec:SelectClass(build.spec.tree.classNameMap.Mercenary)
		build.spec:SelectAscendClass(build.spec.tree.ascendNameMap["Gemling Legionnaire"].ascendClassId)
		local node = build.spec.nodes[14429]
		node.alloc = true
		build.spec.allocNodes[node.id] = node
		build.buildFlag = true
		runCallback("OnFrame")
	end

	it("gives each updated skill its 1.0 quality effect at 20% quality", function()
		local expected = {
			ContagionPlayer = { ["active_skill_area_of_effect_+%_final"] = 20 },
			BoneshatterPlayer = { ["active_skill_area_of_effect_+%_final"] = 20 },
			StormWavePlayer = { ["active_skill_area_of_effect_+%_final"] = 20 },
			SparkPlayer = { ["base_number_of_projectiles"] = 3 },
			ExplosiveSpearPlayer = { ["active_skill_base_all_damage_%_to_gain_as_fire"] = 25 },
			GlacialLancePlayer = { ["active_skill_base_all_damage_%_to_gain_as_cold"] = 25 },
			ClusterGrenadePlayer = { ["non_skill_base_all_damage_%_to_gain_as_cold"] = 10, ["non_skill_base_all_damage_%_to_gain_as_lightning"] = 10 },
			FrostboltPlayer = { ["spell_skill_%_chance_to_fire_8_additional_projectiles_in_nova"] = 10 },
			HammerOfTheGodsPlayer = { ["chance_to_not_consume_glory_%"] = 20 },
			RollingSlamPlayer = { ["active_skill_area_of_effect_+%_final"] = 20 },
			SnapPlayer = { ["base_cooldown_speed_+%"] = 40 },
			MetaCastOnDodgePlayer = { ["cast_on_dodge_dodge_roll_distance_granted_+"] = 5 },
			EmberFusilladePlayer = { ["active_skill_damage_+%_final"] = -25 },
			SummonSkeletalClericsPlayer = { ["minion_damage_taken_+%"] = -20 },
			FrostWallPlayer = { ["ice_crystal_maximum_life_+%"] = 100 },
			SuperchargedSlamPlayer = { ["active_skill_hit_damage_stun_multiplier_+%_final"] = 100 },
			FlickerStrikePlayer = { ["gem_quality_damage_+%_final_vs_full_life_enemies"] = 30 },
			BerserkPlayer = { ["berserk_maximum_rage_granted_+"] = 5 },
			WhirlingSlashPlayer = { ["windstorm_gain_all_damage_%_as_corresponding_element_if_empowered"] = 15 },
		}
		for skillId, stats in pairs(expected) do
			local base, alt = altStats(skillId)
			for stat, value in pairs(stats) do
				assert.are.equals(value, alt[stat] - (base[stat] or 0), skillId .. " " .. stat)
			end
		end
	end)

	it("removes the replaced 0.5 quality effects", function()
		local _, alt = altStats("FrostboltPlayer")
		assert.is_nil(alt["active_skill_projectile_speed_+%_final"])
		_, alt = altStats("DespairPlayer")
		assert.is_nil(alt["base_mana_cost_-%"])
	end)

	it("applies the extra area of effect in the calculation", function()
		build.skillsTab:PasteSocketGroup("Contagion 20/20  1")
		runCallback("OnFrame")
		local without = build.calcsTab.mainOutput.AreaOfEffectMod
		allocateAdvancedThaumaturgy()
		assert.are.near(without * 1.2, build.calcsTab.mainOutput.AreaOfEffectMod, 0.0001)
	end)

	it("applies the extra projectiles from Spark in the calculation", function()
		build.skillsTab:PasteSocketGroup("Spark 20/20  1")
		runCallback("OnFrame")
		local without = build.calcsTab.mainOutput.ProjectileCount
		allocateAdvancedThaumaturgy()
		assert.are.equals(without + 3, build.calcsTab.mainOutput.ProjectileCount)
	end)

	it("treats the ring projectile chance as expected extra projectiles", function()
		build.skillsTab:PasteSocketGroup("Frostbolt 20/20  1")
		runCallback("OnFrame")
		local without = build.calcsTab.mainOutput.ProjectileCount
		allocateAdvancedThaumaturgy()
		assert.are.near(without + 0.8, build.calcsTab.mainOutput.ProjectileCount, 0.0001)
	end)
end)
