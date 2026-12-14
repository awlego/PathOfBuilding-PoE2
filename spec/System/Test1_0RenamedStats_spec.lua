describe("1.0 stats the client renamed", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function equip(base)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. base)
		build.itemsTab:AddDisplayItem()
	end

	-- the skill's more Damage multiplier; hit damage itself is not linear in it once the enemy's Armour applies
	local function hit(out)
		local skill = build.calcsTab.mainEnv.player.mainSkill
		return skill.skillModList:More(skill.skillCfg, "Damage")
	end

	local function mapped(skillId, stat)
		local skill = data.skills[skillId]
		assert.is_not_nil(skill, skillId)
		for _, statSet in ipairs(skill.statSets) do
			local carries = false
			for _, entry in ipairs(statSet.constantStats or { }) do
				carries = carries or entry[1] == stat
			end
			for _, name in ipairs(statSet.stats or { }) do
				carries = carries or name == stat
			end
			if carries then
				return (statSet.statMap and statSet.statMap[stat]) or data.skillStatMap[stat]
			end
		end
		error(skillId .. " does not carry " .. stat)
	end

	it("maps the renamed stats of each skill", function()
		for _, pair in ipairs({
			{ "SupportFreshClipPlayer", "support_damage_+%_final_per_crossbow_bolt_reloaded_in_past_8_seconds" },
			{ "SupportFreshClipPlayerTwo", "support_damage_+%_final_per_crossbow_bolt_reloaded_in_past_4_seconds" },
			{ "SupportBrutalityPlayer", "non_skill_base_all_damage_%_to_gain_as_physical" },
			{ "SupportMusterPlayer", "support_undead_minion_damage_+%_final_per_different_persistent_undead_minion" },
			{ "SupportMarkForDeathPlayer", "marked_enemy_armour_break_taken_+%" },
			{ "SupportCrazedMinionsPlayer", "support_crazed_minions_minion_damage_+%_final_if_revived_recently" },
			{ "SupportPracticalMagicPlayer", "support_stunning_magic_grant_spell_damage_+%_final_buff_on_heavy_stunning" },
			{ "SupportThrillOfTheKillPlayer", "support_thrill_of_the_kill_buff_grant_%_added_lightning_damage" },
			{ "SupportThrillOfTheKillPlayerTwo", "support_thrill_of_the_kill_buff_shock_chance_+%" },
			{ "SupportCullingStrikePlayerTwo", "support_culling_strike_threshold_+%_on_cull_for_seconds_from_code" },
			{ "SupportAdhesiveGrenadesPlayerTwo", "grenade_hit_damage_+%_final_per_500_ms_stopped_up_to_cap" },
			{ "SupportPinPlayerTwo", "pinned_enemies_have_enemy_critical_strike_chance_+%_against_self" },
			{ "SupportColdExposurePlayer", "support_apply_exposure_for_X_ms_on_freeze" },
			{ "RakePlayer", "base_additional_damage_from_distance_+%_final" },
			{ "SpearfieldPlayer", "hazard_damage_+%_final_for_first_500_ms_when_not_killed_by_self" },
			{ "IncendiaryShotPlayer", "active_skill_faster_burn_%_final" },
			{ "BoneshatterPlayer", "cannot_heavy_stun" },
			{ "BarragePlayer", "base_osm_duration" },
			{ "DreadBannerPlayer", "base_skill_buff_ailment_threshold_+%_final_to_apply" },
			{ "DreadBannerPlayer", "base_skill_buff_additional_maximum_all_elemental_resistances_%_to_apply" },
			{ "PinnacleOfPowerPlayer", "elemental_power_buff_base_duration_ms" },
		}) do
			assert.is_not_nil(mapped(pair[1], pair[2]), pair[1] .. " " .. pair[2])
		end
	end)

	it("applies Enfeeble to Unique enemies too", function()
		local map = mapped("EnfeeblePlayer", "base_skill_buff_damage_+%_final_to_apply")
		for _, tag in ipairs(map[1]) do
			assert.are_not.equal("Condition", tag.type)
		end
	end)

	it("counts bolts reloaded in 8 seconds for Fresh Clip and in 4 seconds for Rapid Clip", function()
		equip("Extravagant Crossbow\nAdds 2000 to 3000 Physical Damage")
		build.skillsTab:PasteSocketGroup("Armour Piercing Rounds 20/0  1\nFresh Clip 1/0  1")
		build.configTab.input.multiplierBoltsReloadedPer8Seconds = 0
		local base = hit(rebuild())
		assert.is_true(base > 0)
		build.configTab.input.multiplierBoltsReloadedPer8Seconds = 10
		assert.are.near(1.10, hit(rebuild()) / base, 0.002)
		build.configTab.input.multiplierBoltsReloadedPer8Seconds = nil
		assert.is_true(hit(rebuild()) > base)

		newBuild()
		equip("Extravagant Crossbow\nAdds 2000 to 3000 Physical Damage")
		build.skillsTab:PasteSocketGroup("Armour Piercing Rounds 20/0  1\nRapid Clip 1/0  1")
		build.configTab.input.multiplierBoltsReloadedPer4Seconds = 0
		base = hit(rebuild())
		build.configTab.input.multiplierBoltsReloadedPer4Seconds = 10
		assert.are.near(1.20, hit(rebuild()) / base, 0.002)
	end)

	it("makes Brutality gain Damage as extra Physical Damage", function()
		equip("Marauding Mace")
		build.skillsTab:PasteSocketGroup("Boneshatter 20/0  1")
		local base = rebuild().MainHand.PhysicalHitAverage
		newBuild()
		equip("Marauding Mace")
		build.skillsTab:PasteSocketGroup("Boneshatter 20/0  1\nBrutality I 1/0  1")
		assert.are.near(1.25, rebuild().MainHand.PhysicalHitAverage / base, 0.005)
	end)

	it("grants Thrill of the Kill's Lightning Damage from either tier while the buff is active", function()
		build.skillsTab:PasteSocketGroup("Spark 20/0  1\nThrill of the Kill I 1/0  1")
		local base = rebuild().LightningHitAverage
		assert.is_true(base > 0)
		build.configTab.input.thrillOfTheKillIIBuffActive = true
		assert.are.near(1.25, rebuild().LightningHitAverage / base, 0.005)
	end)

	it("grants Practical Magic's Spell Damage after a Heavy Stun", function()
		build.skillsTab:PasteSocketGroup("Spark 20/0  1\nPractical Magic 1/0  1")
		local base = rebuild().AverageDamage
		build.configTab.input.practicalMagicHeavyStunRecently = true
		assert.are.near(1.15, rebuild().AverageDamage / base, 0.002)
	end)

	it("scales Adhesive Grenades II by the seconds stationary, up to its cap", function()
		equip("Extravagant Crossbow\nAdds 2000 to 3000 Physical Damage")
		build.skillsTab:PasteSocketGroup("Explosive Grenade 20/0  1\nAdhesive Grenades II 1/0  1")
		local base = hit(rebuild())
		assert.is_true(base > 0)
		build.configTab.input.multiplierGrenadeStationarySeconds = 2
		assert.are.near(1.20, hit(rebuild()) / base, 0.002)
		build.configTab.input.multiplierGrenadeStationarySeconds = 10
		assert.are.near(1.40, hit(rebuild()) / base, 0.002)
	end)

	it("counts only Undead Minion types for Muster", function()
		build.skillsTab:PasteSocketGroup("skillId:SummonSkeletalWarriorsPlayer Skeletal Warrior Minion 20/0  1\nMuster 1/0  1")
		build.skillsTab:PasteSocketGroup("Skeletal Arsonist 20/0  1")
		rebuild()
		assert.are.equal(2, build.calcsTab.mainEnv.modDB.multipliers["PersistentUndeadMinionTypes"])
	end)
end)
