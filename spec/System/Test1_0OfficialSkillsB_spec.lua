describe("Official 1.0 notes: Mace, Occult, Primal, Spear, Quarterstaff, Kalguuran, Spirit and item skills", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv.player.mainSkill
	end

	local function levelStat(skillId, statSetIndex, stat, level)
		local statSet = data.skills[skillId].statSets[statSetIndex]
		for i, name in ipairs(statSet.stats) do
			if name == stat then
				return statSet.levels[level][i]
			end
		end
	end

	local function constStat(skillId, statSetIndex, stat)
		for _, entry in ipairs(data.skills[skillId].statSets[statSetIndex].constantStats or { }) do
			if entry[1] == stat then
				return entry[2]
			end
		end
	end

	it("gives Sunder 100% base attack speed and 0.7 s of Added Attack Time", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Sunder 20/0  1")
		local out, skill = rebuild()
		assert.are.equals(0, skill.skillData.attackSpeedMultiplier)
		local weaponTime = 1 / build.calcsTab.mainEnv.player.weaponData1.AttackRate
		assert.are.near(weaponTime + 0.7, out.Time, 0.0001)
	end)

	it("turns Total Attack Time into Added Attack Time for Leap Slam, Pounce, Rake and Whirling Assault", function()
		for _, id in ipairs({ "LeapSlamPlayer", "WolfPouncePlayer", "RakePlayer", "WhirlingAssaultPlayer", "VaultingImpactPlayer", "GatheringStormPlayer" }) do
			assert.is_nil(constStat(id, 1, "total_attack_time_+_ms"), id)
		end
		assert.are.equals(650, constStat("LeapSlamPlayer", 1, "additional_weapon_base_attack_time_ms"))
		assert.are.equals(350, constStat("WolfPouncePlayer", 1, "additional_weapon_base_attack_time_ms"))
		assert.are.equals(1500, constStat("WhirlingAssaultPlayer", 1, "additional_weapon_base_attack_time_ms"))
	end)

	it("puts Essence Drain at 16.5 DPS at level 3 and 2368.1 at level 30", function()
		assert.are.near(16.5, levelStat("EssenceDrainPlayer", 2, "base_chaos_damage_to_deal_per_minute", 3) / 60, 0.01)
		assert.are.near(454.8, levelStat("EssenceDrainPlayer", 2, "base_chaos_damage_to_deal_per_minute", 20) / 60, 0.01)
		assert.are.near(2368.1, levelStat("EssenceDrainPlayer", 2, "base_chaos_damage_to_deal_per_minute", 30) / 60, 0.01)
	end)

	it("makes Contagion and Profane Ritual inflict Decay", function()
		build.skillsTab:PasteSocketGroup("Contagion 20/0  1")
		local out, skill = rebuild()
		assert.are.equals(47, skill.skillData.decay)
		assert.is_true(out.DecayDPS > 0)

		newBuild()
		build.skillsTab:PasteSocketGroup("Profane Ritual 20/0  1")
		_, skill = rebuild()
		assert.are.near(326.1, skill.skillData.decay, 0.001)
	end)

	it("lets Hexblast detonate early for 65% less damage", function()
		build.skillsTab:PasteSocketGroup("Hexblast 20/0  1")
		local out = rebuild()
		local full = out.AverageHit
		build.configTab.input.hexblastCurseLessThanHalfExpired = true
		out = rebuild()
		assert.are.near(full * 0.35, out.AverageHit, full * 0.001)
	end)

	it("applies the curse and minion command changes", function()
		assert.are.equals(8000, levelStat("EnfeeblePlayer", 1, "base_skill_effect_duration", 3))
		assert.are.equals(9000, levelStat("EnfeeblePlayer", 1, "base_skill_effect_duration", 20))
		assert.are.equals(8400, levelStat("VulnerabilityPlayer", 1, "base_skill_effect_duration", 7))
		assert.are.equals(3, data.skills.ShatteringRoarSkeletalBruteMinion.levels[1].cooldown)
		assert.are.equals(6, data.skills.IceArmourSkeletonMageMinion.levels[1].cooldown)
		assert.are.equals(4, data.skills.GasShotSkeletonSniperMinion.levels[1].cooldown)
	end)

	it("scales the Spear and Quarterstaff skill damage to the official endpoints", function()
		assert.are.equals(8.17, data.skills.ExplosiveSpearPlayer.statSets[3].levels[20].baseMultiplier)
		assert.are.equals(7.55, data.skills.GlacialLancePlayer.statSets[2].levels[20].baseMultiplier)
		assert.are.equals(3.14, data.skills.GlacialLancePlayer.statSets[2].levels[7].baseMultiplier)
		assert.are.equals(5.31, data.skills.StormLancePlayer.statSets[4].levels[20].baseMultiplier)
		assert.are.equals(3.98, data.skills.WindSerpentsFuryPlayer.statSets[2].levels[20].baseMultiplier)
		assert.are.equals(345, levelStat("GlacialCascadePlayer", 2, "active_skill_consume_enemy_freeze_to_gain_damage_against_unique_+%_final", 20))
		assert.are.equals(250, levelStat("GlacialCascadePlayer", 2, "active_skill_consume_enemy_freeze_to_gain_damage_against_non_unique_+%_final", 1))
	end)

	it("makes Whirlwind Lance's Whirlwind a projectile hit and Gale Force a non-melee attack", function()
		local flags = data.skills.WhirlwindLancePlayer.statSets[2].baseFlags
		assert.is_true(flags.projectile)
		assert.is_nil(flags.melee)
		assert.is_nil(data.skills.TriggeredWindDancerPlayer.statSets[1].baseFlags.melee)
		assert.is_nil(data.skills.TriggeredWindDancerPlayer.skillTypes[SkillType.Melee])
	end)

	it("gives Parry 65-171% across levels 1-20", function()
		assert.are.equals(0.65, data.skills.ParryPlayer.levels[1].baseMultiplier)
		assert.are.equals(1.71, data.skills.ParryPlayer.levels[20].baseMultiplier)
		assert.are.equals(40, #data.skills.ParryPlayer.statSets[1].levels)
	end)

	it("applies the Kalguuran and Volcano numbers", function()
		assert.are.equals(2.4, data.skills.SkyfallPlayer.castTime)
		assert.are.equals(1, data.skills.GrimPillarsPlayer.castTime)
		assert.are.equals(74, levelStat("GrimPillarsPlayer", 1, "spell_minimum_base_cold_damage", 20))
		assert.are.equals(129, levelStat("VolcanoPlayer", 1, "spell_minimum_base_fire_damage", 20))
		assert.are.equals(194, levelStat("VolcanoPlayer", 1, "spell_maximum_base_fire_damage", 20))
		assert.are.equals(3, levelStat("VolcanoPlayer", 1, "volcano_base_number_of_geysers_allowed", 20))
	end)
end)
