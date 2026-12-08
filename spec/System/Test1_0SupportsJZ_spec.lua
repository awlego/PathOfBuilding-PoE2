describe("1.0 support gem changes (Jagged Ground ... Xibaqua's Rending)", function()
	before_each(function()
		newBuild()
	end)

	local function gemByEffect(id)
		for _, gem in pairs(data.gems) do
			if gem.grantedEffectId == id then
				return gem
			end
		end
	end

	local function mainOutput(socketGroup)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nRazor Quarterstaff")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup(socketGroup)
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("renames gems and keeps their ids", function()
		local renames = {
			SupportJaggedGroundPlayerTwo = "Fractured Ground",
			SupportOverchargePlayer = "Overamplify",
			SupportPinPlayer = "Pin",
			SupportNovaProjectilesTwoPlayer = "Projectile Burst",
			SupportProjectileAccelerationPlayerTwo = "Phasing",
			SupportProjectileDecelerationPlayer = "Heavy Projectiles I",
			SupportProjectileDecelerationPlayerTwo = "Heavy Projectiles II",
			SupportRefractionPlayerThree = "Subjugation",
			SupportInterludePlayerTwo = "Remnant Resonance",
			SupportStunPlayerThree = "Relentless Stun",
			SupportSwiftAfflictionPlayerThree = "Acute Affliction",
			SupportThrillOfTheKillPlayer = "Thrill of the Kill I",
			SupportUpheavalPlayerTwo = "Seismic Upheaval",
			SupportProfanityPlayerTwo = "Pervasive Profanity",
			SupportRapidCastingPlayerThree = "Fluctuating Rapid Casting",
		}
		for id, name in pairs(renames) do
			assert.are.equals(name, data.skills[id].name, id)
			assert.are.equals(name, gemByEffect(id).name, id)
		end
	end)

	it("applies the numeric data changes", function()
		assert.are.equals(4, data.skills.SupportNovaProjectilesTwoPlayer.levels[1].cooldown)
		assert.are.equals(1, gemByEffect("SupportRearmPlayer").Tier)
		assert.are.equals(5, gemByEffect("SupportInterludePlayerTwo").Tier)
		local function constant(skill, stat)
			for _, entry in ipairs(data.skills[skill].statSets[1].constantStats) do
				if entry[1] == stat then
					return entry[2]
				end
			end
		end
		assert.are.equals(8000, constant("SupportJaggedGroundPlayer", "support_jagged_ground_base_duration_ms"))
		assert.are.equals(30, constant("SupportPotentExposurePlayer", "exposure_effect_+%") )
		assert.are.equals(25, constant("SupportStormfirePlayer", "support_stormfire_targets_shocked_by_this_take_%_of_damage_from_ignite_as_lightning_damage"))
		assert.are.equals(4, constant("SupportStoicismPlayer", "support_no_fear_damage_+%_final_per_second_up_to_30%"))
		assert.are.equals(5, constant("SupportStoicismPlayerTwo", "support_no_fear_damage_+%_final_per_second_up_to_30%"))
		assert.are.equals(40, constant("SupportVoltPlayer", "support_static_charge_maximum_charge"))
		-- Poison Spores explosion scales 38%..110% over gem levels 1..20
		local levels = data.skills.TriggeredPoisonSporesPustule.statSets[2].levels
		assert.are.equals(0.38, levels[1].baseMultiplier)
		assert.are.equals(1.1, levels[20].baseMultiplier)
		assert.are.equals(1, data.skills.TriggeredPoisonSporesPustule.levels[7].cooldown)
	end)

	it("Rapid Attacks II grants 20% increased attack speed", function()
		local base = mainOutput("Quarterstaff Strike 20/0  1").Speed
		newBuild()
		local supported = mainOutput("Quarterstaff Strike 20/0  1\nRapid Attacks II 1/0  1").Speed
		assert.is_true(base > 0)
		assert.is_true(math.abs(supported / base - 1.2) < 0.001)
	end)

	it("Supercritical grants 75% increased Critical Damage Bonus", function()
		local base = mainOutput("Spark 20/0  1").CritMultiplier
		newBuild()
		local supported = mainOutput("Spark 20/0  1\nSupercritical 1/0  1").CritMultiplier
		assert.is_true(math.abs((supported - base) - 0.75) < 0.001)
	end)

	it("Heavy Projectiles I makes Projectiles deal 10% more damage", function()
		local base = mainOutput("Spark 20/0  1").AverageHit
		newBuild()
		local supported = mainOutput("Spark 20/0  1\nHeavy Projectiles I 1/0  1").AverageHit
		assert.is_true(math.abs(supported / base - 1.1) < 0.01)
	end)
end)
