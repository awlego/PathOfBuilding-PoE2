-- Official 1.0 patch notes: general Skill Changes plus Bow, Crossbow and Elemental skill changes
describe("1.0 official skill changes (general, bow, crossbow, elemental)", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv.player.mainSkill
	end

	local function equip(base)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. base)
		build.itemsTab:AddDisplayItem()
	end

	local function constant(statSet, name)
		for _, entry in ipairs(statSet.constantStats or { }) do
			if entry[1] == name then
				return entry[2]
			end
		end
	end

	it("replaces Total Attack Time with Added Attack Time and gives Escape Shot a 0.5 s minimum use time", function()
		-- the other affected skills are covered with their own sections of the notes
		for _, id in ipairs({ "EscapeShotPlayer", "SpiralVolleyPlayer", "PlasmaBlastPlayer", "RollingSlamPlayer", "BloodiedBladePlayer", "SandScourPlayer", "WhirlingBladesPlayer" }) do
			for _, statSet in ipairs(data.skills[id].statSets) do
				assert.is_nil(constant(statSet, "total_attack_time_+_ms"), "Total Attack Time left on " .. id)
			end
		end
		local escape = data.skills.EscapeShotPlayer.statSets[1]
		assert.are.equals(400, constant(escape, "additional_weapon_base_attack_time_ms"))
		assert.are.equals(500, constant(escape, "skill_minimum_use_time_ms"))

		equip("Crude Bow")
		build.skillsTab:PasteSocketGroup("Escape Shot 20/0  1")
		local out = rebuild()
		local rate = build.calcsTab.mainEnv.player.weaponData1.AttackRate
		-- the 0.4 s is added to the weapon's base attack time before attack speed modifiers apply
		assert.are.near(1 / (1 / rate + 0.4), out.Speed, 0.01)

		build.configTab.input.customMods = "1000% increased Attack Speed"
		out = rebuild()
		assert.are.near(2, out.Speed, 0.001)
	end)

	it("applies the 1.0 bow skill numbers", function()
		assert.are.equals(2.45, data.skills.EscapeShotIceFragmentPlayer.levels[20].baseMultiplier)
		assert.are.equals(20, constant(data.skills.ElectrocutingArrowPlayer.statSets[1], "electrocuting_arrow_%_damage_gained_as_extra_lightning_on_debuffed_target"))
		assert.are.equals(7, data.skills.IceShotPlayer.statSets[2].levels[20][1])
		assert.is_nil(data.skills.LightningArrowPlayer.levels[20].attackSpeedMultiplier)
		assert.are.equals(4000, constant(data.skills.PoisonBurstArrowPlayer.statSets[2], "base_skill_effect_duration"))
		local spiral = data.skills.SpiralVolleyPlayer.statSets[1]
		assert.are.equals(60, constant(spiral, "spiral_volley_damage_+%_final_per_frenzy_charge_consumed"))
		assert.are.equals(2, constant(spiral, "spiral_volley_X_chains_per_frenzy_charge_consumed"))
		assert.are.equals(-10, data.skills.StormcallerArrowPlayer.levels[20].attackSpeedMultiplier)
		assert.are.equals(1.1, data.skills.StormcallerArrowPlayer.statSets[2].levels[3].baseMultiplier)
		assert.are.equals(3.67, data.skills.StormcallerArrowPlayer.statSets[2].levels[20].baseMultiplier)
		assert.are.equals(0.89, data.skills.ToxicDomainPlayer.statSets[2].levels[13].baseMultiplier)
		assert.are.equals(1.38, data.skills.ToxicDomainPlayer.statSets[2].levels[20].baseMultiplier)
		-- 81.67 Life per second at level 20 = 4800 + 100 per minute
		assert.are.equals(4800, data.skills.ToxicDomainPlayer.statSets[1].levels[20][1])
		assert.are.equals(16, data.skills.ToxicGrowthPlayer.levels[5].cost.Mana)
		assert.are.equals(64, data.skills.ToxicGrowthPlayer.levels[20].cost.Mana)
		assert.are.equals(4, constant(data.skills.ToxicGrowthPlayer.statSets[1], "base_number_of_projectiles"))
		assert.are.equals(12, constant(data.skills.ToxicGrowthPlayer.statSets[1], "number_of_poisonbloom_arrow_bloom_allowed"))
		assert.are.equals(12000, constant(data.skills.VineArrowPlayer.statSets[2], "base_skill_effect_duration"))
		assert.are.equals(-33, data.skills.VineArrowPlayer.statSets[2].levels[20][4])
	end)

	it("applies the 1.0 crossbow skill numbers", function()
		assert.are.equals(0.13, data.skills.IncendiaryShotPlayer.levels[3].baseMultiplier)
		assert.are.equals(0.4, data.skills.IncendiaryShotPlayer.levels[20].baseMultiplier)
		assert.are.equals(200, constant(data.skills.IncendiaryShotPlayer.statSets[1], "faster_burn_%_final"))
		assert.are.equals(15000, constant(data.skills.HighVelocityRoundsPlayer.statSets[2], "base_skill_effect_duration"))
		assert.are.equals(10000, constant(data.skills.IceShardsPlayer.statSets[2], "base_skill_effect_duration"))
		assert.are.equals(2000, constant(data.skills.PlasmaBlastPlayer.statSets[1], "additional_weapon_base_attack_time_ms"))
	end)

	it("applies the 1.0 elemental skill numbers", function()
		local arc = data.skills.ArcPlayer.statSets[1]
		assert.are.same({ 3, 59 }, { arc.levels[5][1], arc.levels[5][2] })
		assert.are.same({ 31, 585 }, { arc.levels[20][1], arc.levels[20][2] })
		assert.are.equals(100, constant(arc, "arc_damage_+%_final_from_infusion_consumption"))
		assert.are.equals(119, data.skills.BallLightningPlayer.statSets[1].levels[20][2])
		assert.are.equals(500, constant(data.skills.BallLightningPlayer.statSets[1], "active_skill_shock_chance_+%_final"))
		assert.are.equals(2.4, data.skills.CometPlayer.castTime)
		assert.is_nil(constant(data.skills.CometPlayer.statSets[1], "total_cast_time_+_ms"))
		assert.are.equals(8400, data.skills.ElementalWeaknessPlayer.statSets[1].levels[7][1])
		assert.are.equals(9000, data.skills.TemporalChainsPlayer.statSets[1].levels[20][1])
		for _, id in ipairs({ "FlameblastPlayer", "EyeOfWinterPlayer", "SnapPlayer", "LightningConduitPlayer" }) do
			assert.is_nil(data.skills[id].levels[20].cooldown, id)
			assert.is_nil(data.skills[id].skillTypes[SkillType.Cooldown], id)
		end
		local eye = data.skills.EyeOfWinterPlayer
		assert.are.equals(2, eye.castTime)
		assert.are.same({ 22, 32 }, { eye.statSets[1].levels[20][1], eye.statSets[1].levels[20][2] })
		assert.are.equals(400, constant(eye.statSets[1], "eye_of_winter_first_hit_damage_+%_final"))
		assert.are.same({ 266, 399 }, { data.skills.FireballPlayer.statSets[1].levels[20][1], data.skills.FireballPlayer.statSets[1].levels[20][2] })
		assert.are.equals(1, data.skills.FrostWallPlayer.levels[20].storedUses)
		assert.are.equals(3, data.skills.FrostWallPlayer.levels[20].cooldown)
		assert.are.equals(12084, data.skills.IncineratePlayer.statSets[1].levels[20][3])
		assert.are.equals(2.4, data.skills.LightningConduitPlayer.castTime)
		assert.are.same({ 133, 398 }, { data.skills.LightningConduitPlayer.statSets[1].levels[20][1], data.skills.LightningConduitPlayer.statSets[1].levels[20][2] })
		assert.are.equals(6000, constant(data.skills.LightningWarpPlayer.statSets[1], "base_skill_effect_duration"))
		assert.are.equals(0.75, data.skills.SnapPlayer.castTime)
	end)

	it("gives Firestorm 100% more damage when Fire Infused", function()
		build.skillsTab:PasteSocketGroup("Firestorm 20/0  1")
		local plain = rebuild().AverageHit
		build.configTab.input.firestormFireInfused = true
		local infused = rebuild().AverageHit
		assert.is_true(plain > 0)
		assert.are.near(plain * 2, infused, plain * 0.01)
	end)
end)
