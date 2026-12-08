describe("Official 1.0 notes: support gems Persistent Ground II ... Xibaqua's Rending", function()
	local function gemByEffect(id)
		for _, gem in pairs(data.gems) do
			if gem.grantedEffectId == id then
				return gem
			end
		end
	end

	local function constant(skill, stat)
		for _, entry in ipairs(data.skills[skill].statSets[1].constantStats) do
			if entry[1] == stat then
				return entry[2]
			end
		end
	end

	it("uses the official names", function()
		local renames = {
			SupportRapidAttacksPlayerThree = "Frantic Rapid Attacks",
			SupportSwiftAfflictionPlayerThree = "Acute Affliction",
		}
		for id, name in pairs(renames) do
			assert.are.equals(name, data.skills[id].name, id)
			assert.are.equals(name, gemByEffect(id).name, id)
		end
	end)

	it("retires the gems that can no longer be obtained", function()
		for _, id in ipairs({ "SupportReinforcedTotemsPlayer", "SupportReinforcedTotemsPlayerTwo", "SupportSyzygyPlayer", "SupportRapidAttacksPlayerThree" }) do
			assert.is_true(data.skills[id].legacy, id)
		end
	end)

	it("moves Raging Cry into the Enraged Warcry family", function()
		assert.are.equals("EnragedWarcry", data.skills.SupportRagingCryPlayer.gemFamily[1])
		assert.are.equals(gemByEffect("SupportEnragedWarcryPlayer").gemFamily, gemByEffect("SupportRagingCryPlayer").gemFamily)
	end)

	it("applies the numeric changes", function()
		assert.are.equals(-35, constant("SupportSlamAftershocksPlayer", "aftershock_damage_+%_final_from_support_dual_cascade_aftershocks"))
	end)

	it("scales Stomping Ground shockwaves with the parent gem level", function()
		local shockwave = data.skills.StompingGroundShockwavePlayer
		assert.are.equals(40, #shockwave.levels)
		assert.is_nil(constant("StompingGroundShockwavePlayer", "active_skill_has_%_standard_scaling_attack_damage"))
		assert.are.equals(0.50, shockwave.statSets[1].levels[1].baseMultiplier)
		assert.are.equals(1.56, shockwave.statSets[1].levels[20].baseMultiplier)
	end)
end)
