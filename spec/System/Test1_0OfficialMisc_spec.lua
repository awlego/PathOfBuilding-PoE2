describe("Test1_0OfficialMisc", function()
	before_each(function()
		newBuild()
	end)

	it("gives the dual mace default attack a 130% base attack speed and alternating hits", function()
		local skill = data.skills.MeleeMaceMacePlayer
		for level, levelData in ipairs(skill.levels) do
			assert.are.equals(30, levelData.attackSpeedMultiplier, "level " .. level)
		end
		local statSet = skill.statSets[1]
		for _, stat in ipairs(statSet.stats) do
			assert.are_not.equals("skill_double_hits_when_dual_wielding", stat)
		end
		for _, stat in ipairs(statSet.constantStats) do
			assert.are_not.equals("active_skill_attack_speed_+%_final_while_dual_wielding", stat[1])
		end
	end)

	it("gives Flicker Strike's additional strikes 185% more attack speed", function()
		local mod = data.skills.FlickerStrikePlayer.statSets[1].baseMods[1]
		assert.are.equals("Speed", mod.name)
		assert.are.equals(185, mod.value)
	end)

	it("stops Culmination supporting the skills of Minions", function()
		assert.True(data.skills.SupportCulminationPlayer.ignoreMinionTypes)
		assert.True(data.skills.SupportCulminationPlayerTwo.ignoreMinionTypes)
	end)

	it("parses the belt's collected-Infusion damage lines", function()
		for _, element in ipairs({ "Fire", "Cold", "Lightning" }) do
			local modList, extra = modLib.parseMod("37% increased " .. element .. " Damage if you've collected a " .. element .. " Infusion in the last 8 seconds")
			assert.is_nil(extra, element)
			assert.are.equals(element .. "Damage", modList[1].name)
			assert.are.equals("INC", modList[1].type)
			assert.are.equals(37, modList[1].value)
			assert.are.equals("Collected" .. element .. "InfusionRecently", modList[1][1].var)
		end
	end)
end)
